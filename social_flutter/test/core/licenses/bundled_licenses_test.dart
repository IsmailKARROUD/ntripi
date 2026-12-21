// About → Licences must list what the app ships outside its pub packages,
// which Flutter cannot find by itself: the NSFW pre-check's model (Apache-2.0,
// with what Ntripi changed — its §4(b)) and, on the web, ONNX Runtime Web (MIT).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/licenses/bundled_licenses.dart';

Future<List<LicenseEntry>> _registered() async {
  LicenseRegistry.reset();
  registerBundledLicenses();
  return LicenseRegistry.licenses.toList();
}

String _text(LicenseEntry entry) =>
    entry.paragraphs.map((p) => p.text).join('\n');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(LicenseRegistry.reset);

  test('the model is listed with its licence and what was changed', () async {
    final entries = await _registered();
    final model = entries.singleWhere(
        (e) => e.packages.contains('Marqo/nsfw-image-detection-384'));
    final text = _text(model);
    expect(text, contains('Apache License'));
    expect(text, contains('Version 2.0'));
    expect(text, contains('0c26ec22111b83f106d72a55f611ec35962bcb65'),
        reason: 'the revision the committed files were converted from');
    expect(text, contains('Modified by Ntripi'));
  });

  test('ONNX Runtime Web is listed only where it ships — the web', () async {
    final entries = await _registered();
    expect(entries.where((e) => e.packages.contains('onnxruntime-web')),
        kIsWeb ? hasLength(1) : isEmpty);
    // Its text is the MIT licence the vendored files are under.
    final mit = File(kOnnxRuntimeWebLicenseAsset).readAsStringSync();
    expect(mit, startsWith('MIT License'));
    expect(mit, contains('Copyright (c) Microsoft Corporation'));
  });
}
