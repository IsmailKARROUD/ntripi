// The phones' NSFW model in an isolate of its own, on LiteRT's XNNPACK
// delegate. The interpreter and its delegate are created, run and closed in that
// isolate only, never shared: flutter_litert's IsolateInterpreter runs an
// interpreter made on another isolate, which crashed with delegates (its 0.1.0)
// and which flutter_litert never does itself, and a run that throws there never
// answers, stalling every later scan behind it.
//
// The protocol is flutter_litert's own: IsolateWorkerBase and IsolateRpcClient
// on this side, serveIsolateRpc in the isolate. Every request gets an answer, a
// failure included, and requests are served one at a time in the order sent, so
// scans asked for at once queue. Native only: nsfw_precheck_io.dart imports it.

import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_litert/native.dart';

import 'package:ntripi/core/moderation/nsfw_model_spec.dart';

/// The model as the worker isolate holds it: LiteRT on a phone, a fake in a
/// test.
abstract interface class NsfwEngine {
  /// Whether XNNPACK runs the model, rather than LiteRT's plain kernels.
  bool get accelerated;

  /// One probability per label, for one `[1, size, size, 3]` input.
  Float32List run(Float32List input);

  /// Frees the native model.
  void close();
}

/// Builds the engine inside the worker isolate; throws when the model cannot
/// run there.
typedef NsfwEngineLoader = NsfwEngine Function(
    Uint8List model, int inputSize, int classCount);

/// LiteRT on the XNNPACK delegate, on flutter_litert's default thread count
/// (the phone's cores, at most 4): what the phones run.
NsfwEngine loadLitertEngine(Uint8List model, int inputSize, int classCount) {
  final (options, delegate) =
      InterpreterFactory.create(const PerformanceConfig.xnnpack());
  Interpreter? interpreter;
  try {
    interpreter = Interpreter.fromBuffer(model, options: options);
    final input = interpreter.getInputTensor(0);
    final output = interpreter.getOutputTensor(0);
    // A file and manifest from different conversions would be fed or read wrongly: off instead.
    if (!listEquals(input.shape, [1, inputSize, inputSize, 3]) ||
        input.type != TensorType.float32 ||
        !listEquals(output.shape, [1, classCount]) ||
        output.type != TensorType.float32) {
      throw StateError('the model (${input.shape} → ${output.shape}) does not '
          'match its manifest');
    }
    return _LitertEngine(interpreter, delegate, classCount);
  } catch (_) {
    interpreter?.close();
    delegate?.delete();
    rethrow;
  } finally {
    // The interpreter keeps what it needs from the options; only the delegate must outlive it.
    options.delete();
  }
}

final class _LitertEngine implements NsfwEngine {
  _LitertEngine(this._interpreter, this._delegate, this._classCount);

  final Interpreter _interpreter;
  // Held so the delegate lives exactly as long as the interpreter running on it.
  final Delegate? _delegate;
  final int _classCount;

  @override
  bool get accelerated => _delegate != null && _interpreter.hasActiveDelegate;

  @override
  Float32List run(Float32List input) {
    final output = Float32List(_classCount);
    _interpreter.run(input, output);
    return output;
  }

  @override
  void close() {
    _interpreter.close();
    _delegate?.delete();
  }
}

/// This side of the model's isolate. [start] answers once the model has loaded
/// there, and [run] scores one input. Once the isolate has ended, [isGone] is
/// true and every scan fails at once.
class NsfwWorker extends IsolateWorkerBase {
  NsfwWorker._();

  bool _accelerated = false;
  bool _gone = false;

  /// Whether XNNPACK took the model; false means LiteRT's plain kernels,
  /// several times slower.
  bool get accelerated => _accelerated;

  /// The isolate has ended: the pre-check is off for the session.
  bool get isGone => _gone;

  @override
  String? get workerDisposeOp => 'dispose';

  /// Spawns the isolate and loads [model] there with [loadEngine]; throws, and
  /// leaves no isolate behind, when the model cannot run.
  static Future<NsfwWorker> start(
    Uint8List model,
    NsfwModelSpec spec, {
    NsfwEngineLoader loadEngine = loadLitertEngine,
  }) async {
    final worker = NsfwWorker._();
    try {
      await worker.initWorker(
        // onExit posts null to the same port: _onMessage reads it as the isolate's end.
        (port) => Isolate.spawn(_serveNsfwModel, (port, loadEngine),
            onExit: port, debugName: 'nsfw-precheck'),
        onResponse: worker._onMessage,
        markReady: false,
      );
      final accelerated = await worker.sendRequestUnchecked<Object?>('load', {
        'model': TransferableTypedData.fromList([model]),
        'size': spec.inputSize,
        'classes': spec.classCount,
      });
      worker._accelerated = accelerated == true;
      worker.markInitialized();
      return worker;
    } catch (_) {
      await worker.dispose();
      rethrow;
    }
  }

  /// One probability per label for [input]; throws when the model cannot
  /// answer.
  Future<Float32List> run(Float32List input) async {
    final result = await sendRequest<Object?>('run', {'input': input});
    if (result is! Float32List) {
      throw StateError('the model answered ${result.runtimeType}');
    }
    return result;
  }

  void _onMessage(Object? message) {
    if (message is Map) {
      rpc.handleResponse(message);
      return;
    }
    // Only the isolate's end posts anything else: fail the scans waiting, take no more.
    _gone = true;
    unawaited(dispose());
  }
}

@pragma('vm:entry-point')
void _serveNsfwModel((SendPort, NsfwEngineLoader) args) {
  final (mainSendPort, loadEngine) = args;
  final receivePort = ReceivePort();
  mainSendPort.send(receivePort.sendPort);
  NsfwEngine? engine;
  serveIsolateRpc(
    mainSendPort: mainSendPort,
    receivePort: receivePort,
    handlers: {
      'load': (message) async {
        final model = (message['model'] as TransferableTypedData)
            .materialize()
            .asUint8List();
        final loaded = loadEngine(
            model, message['size'] as int, message['classes'] as int);
        engine = loaded;
        return loaded.accelerated;
      },
      // The run is synchronous, so its answer leaves before the next request is read.
      'run': (message) async =>
          (engine ?? (throw StateError('the model is not loaded')))
              .run(message['input'] as Float32List),
    },
    onDispose: () async => engine?.close(),
  );
}
