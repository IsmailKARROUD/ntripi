// The NSFW model's files, its manifest and its README tell one story: the
// README names the source, the pinned revision, each file's size and SHA-256,
// and those are the committed files' — so a file replaced without a re-run of
// tool/nsfw_model/convert_nsfw_model.py, or a README left describing the last
// model, fails here instead of misleading the next reader.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = jsonDecode(
          File('assets/models/nsfw_vit_tiny_384.json').readAsStringSync())
      as Map<String, dynamic>;
  final files = (manifest['files'] as Map).cast<String, dynamic>();
  final readme = File('assets/models/README.md').readAsStringSync();

  test('the app bundles the model and its manifest, and nothing older', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('   - assets/models/nsfw_vit_tiny_384.tflite\n'));
    expect(pubspec, contains('   - assets/models/nsfw_vit_tiny_384.json\n'));
    expect(pubspec.contains('nsfw_mobilenet'), isFalse);
    expect(File('assets/models/nsfw_mobilenet.tflite').existsSync(), isFalse);
  });

  test('the manifest describes the committed files', () {
    for (final MapEntry(key: path, value: entry) in files.entries) {
      final bytes = File(path).readAsBytesSync();
      expect(bytes.length, (entry as Map)['bytes'], reason: path);
      expect(sha256.convert(bytes).toString(), entry['sha256'], reason: path);
    }
  });

  test("the README's sizes and SHA-256s are the committed files'", () {
    final rows = RegExp(
            r'^\| `([^`]+)` \| [^|]+ \| ([\d,]+) \| `([0-9a-f]{64})` \|$',
            multiLine: true)
        .allMatches(readme)
        .toList();
    expect(rows.map((r) => r.group(1)).toSet(), files.keys.toSet(),
        reason: 'the README lists every model file, and only those');
    for (final row in rows) {
      final entry = files[row.group(1)] as Map;
      expect(int.parse(row.group(2)!.replaceAll(',', '')), entry['bytes'],
          reason: '${row.group(1)}: the README gives another size');
      expect(row.group(3), entry['sha256'],
          reason: '${row.group(1)}: the README names another file');
    }
  });

  test('the README credits the source the files were converted from', () {
    expect(readme, contains(manifest['source'] as String));
    expect(readme, contains(manifest['revision'] as String));
    expect(readme, contains('Apache-2.0'));
    expect(readme.contains('GantMan'), isFalse,
        reason: 'the GantMan model is no longer in the app');
  });
}
