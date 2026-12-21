// The web pre-check's vendored files and its glue must agree, or the
// pre-check is off without a sound: the glue's load failure lands in a catch
// that keeps the upload working.
//
// Regression (2026-11-07): the glue loaded the vendored model the wrong way
// (a graph model read as a layers model), the load threw, and the web let every
// picture through while phones refused it. Since the model moved to ONNX
// Runtime Web the same silence would come from a renamed runtime file, a wrong
// wasm folder or a model that is not the phones'.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

// Read while the file loads, outside any test: expect() would throw there.
String _constant(String glue, String name) {
  final match = RegExp("var $name = '([^']+)';").firstMatch(glue);
  if (match == null) throw StateError('no $name in the glue');
  return match.group(1)!;
}

void main() {
  final glue = File('web/nsfw/nsfw_glue.js').readAsStringSync();
  final ortDir = _constant(glue, 'ORT_DIR');
  final model = _constant(glue, 'MODEL');

  test('the glue loads the vendored runtime and points it at its own folder',
      () {
    expect(glue, contains("loadScript(ORT_DIR + 'ort.wasm.min.js')"));
    expect(glue, contains('ort.env.wasm.wasmPaths = new URL(ORT_DIR'),
        reason: 'without it the runtime looks for its .mjs and .wasm beside '
            'whatever script it guesses it came from');
    for (final file in [
      'ort.wasm.min.js',
      'ort-wasm-simd-threaded.mjs',
      'ort-wasm-simd-threaded.wasm',
    ]) {
      expect(File('web/$ortDir$file').existsSync(), isTrue,
          reason: '$file is not vendored in web/$ortDir');
    }
  });

  test('the runtime files are one release: each names the next it loads', () {
    // ort.wasm.min.js imports the .mjs, which instantiates the .wasm — a
    // half-upgraded folder fails at the first scan.
    expect(File('web/${ortDir}ort.wasm.min.js').readAsStringSync(),
        contains('ort-wasm-simd-threaded.mjs'));
    expect(File('web/${ortDir}ort-wasm-simd-threaded.mjs').readAsStringSync(),
        contains('ort-wasm-simd-threaded.wasm'));
  });

  test("the README's sizes and SHA-256s are the vendored runtime's", () {
    final readme = File('web/nsfw/README.md').readAsStringSync();
    final rows = RegExp(r'^\| `(ort/[^`]+)` \| ([\d,]+) \| `([0-9a-f]{64})` \|$',
            multiLine: true)
        .allMatches(readme)
        .toList();
    expect(rows.map((r) => r.group(1)), {
      'ort/ort.wasm.min.js',
      'ort/ort-wasm-simd-threaded.mjs',
      'ort/ort-wasm-simd-threaded.wasm',
    });
    for (final row in rows) {
      final bytes = File('web/nsfw/${row.group(1)}').readAsBytesSync();
      expect(bytes.length, int.parse(row.group(2)!.replaceAll(',', '')),
          reason: '${row.group(1)} is not the size the README says');
      expect(sha256.convert(bytes).toString(), row.group(3),
          reason: '${row.group(1)} is not the file the README names');
    }
  });

  test('nothing is loaded from another origin', () {
    expect(RegExp('https?://').hasMatch(glue), isFalse,
        reason: 'everything is served same-origin from web/nsfw/');
    expect(File('web/index.html').readAsStringSync(),
        contains('<script src="nsfw/nsfw_glue.js" defer></script>'));
  });

  test('the web model is the one the phones run', () {
    final manifest = jsonDecode(
            File('assets/models/nsfw_vit_tiny_384.json').readAsStringSync())
        as Map<String, dynamic>;
    // The manifest names files from social_flutter/, the glue from the web root.
    final entry = (manifest['files'] as Map)['web/$model'] as Map?;
    expect(entry, isNotNull,
        reason: 'the glue loads web/$model, which the manifest does not list');
    final bytes = File('web/$model').readAsBytesSync();
    expect(sha256.convert(bytes).toString(), entry!['sha256'],
        reason: 'web/$model is not the file the conversion wrote beside the '
            "phones' model");
  });

  test('NSFWJS and TensorFlow.js are gone', () {
    expect(glue.contains('nsfwjs'), isFalse);
    for (final path in [
      'web/nsfw/nsfwjs.min.js',
      'web/nsfw/tf.min.js',
      'web/nsfw/model/model.json',
    ]) {
      expect(File(path).existsSync(), isFalse, reason: '$path is still vendored');
    }
  });
}
