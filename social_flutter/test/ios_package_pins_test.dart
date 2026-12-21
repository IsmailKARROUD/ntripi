// The iOS app's Swift packages are pinned in two committed files, the
// workspace's Package.resolved and the project's. Xcode and flutter each write
// the copy of the workspace they open, so the two can part, and a pin can
// outlive the plugins it was resolved for. On 2026-12-11 a pub get without the
// lockfile fetched firebase_core 4.15.2, the iOS build that followed wrote its
// Firebase 12.19.3 into the project's copy, and 9bc654a committed it, while
// pubspec.lock's firebase_core 4.13.0 asks for exactly 12.17.0: every iOS
// build then rewrote the file. This holds the two copies to each other, and
// their Firebase pin to the version the Firebase plugins the app resolves ask
// for.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _swiftpm = 'xcshareddata/swiftpm/Package.resolved';

const _pinFiles = [
  'ios/Runner.xcworkspace/$_swiftpm',
  'ios/Runner.xcodeproj/project.xcworkspace/$_swiftpm',
];

/// The plugins that pin the Firebase iOS SDK with `exact:`.
const _firebasePlugins = ['firebase_core', 'firebase_messaging'];

/// Each package [path] pins, by identity: its version (or branch) and revision.
Map<String, String> _pins(String path) {
  final resolved =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final pin in (resolved['pins'] as List).cast<Map<String, dynamic>>())
      pin['identity'] as String: _stateOf(pin['state'] as Map<String, dynamic>),
  };
}

String _stateOf(Map<String, dynamic> state) =>
    '${state['version'] ?? state['branch']} (${state['revision']})';

/// [path] inside the copy of [package] that pubspec.lock resolves, found
/// through the package config pub get writes from it.
String _inPackage(String package, String path) {
  final config = File('.dart_tool/package_config.json');
  final packages = (jsonDecode(config.readAsStringSync())
      as Map<String, dynamic>)['packages'] as List;
  final rootUri = packages
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == package)['rootUri'] as String;
  // rootUri is relative to the config for a path package, absolute if hosted.
  return config.absolute.uri
      .resolve(rootUri.endsWith('/') ? rootUri : '$rootUri/')
      .resolve(path)
      .toFilePath();
}

/// The Firebase iOS SDK version [plugin]'s Swift package asks for.
String _firebaseSdkVersionAskedBy(String plugin) {
  final manifest = File(_inPackage(plugin, 'ios/$plugin/Package.swift'))
      .readAsStringSync();
  expect(manifest, contains('exact: firebaseSdkVersion'),
      reason: "$plugin's Package.swift no longer pins the Firebase SDK exactly");
  final version = RegExp(r'let firebaseSdkVersion: Version = "([^"]+)"')
      .firstMatch(manifest)
      ?.group(1);
  expect(version, isNotNull,
      reason: "$plugin's Package.swift no longer names firebaseSdkVersion");
  return version!;
}

void main() {
  test(
      "Given the workspace's and the project's Package.resolved, "
      'When their pins are compared, '
      'Then both pin every package at the same version', () {
    expect(_pins(_pinFiles[1]), _pins(_pinFiles[0]),
        reason: 'commit both Package.resolved files together, '
            'as one iOS build resolved them');
  });

  test(
      'Given the Firebase plugins pubspec.lock resolves, '
      'When each Package.resolved is read, '
      'Then it pins the Firebase iOS SDK those plugins ask for', () {
    for (final plugin in _firebasePlugins) {
      final asked = _firebaseSdkVersionAskedBy(plugin);
      for (final path in _pinFiles) {
        final pinned = _pins(path)['firebase-ios-sdk'];
        expect(pinned, startsWith('$asked '),
            reason: '$path pins firebase-ios-sdk $pinned, but $plugin asks '
                'for exactly $asked: build for iOS and commit what it '
                'resolves');
      }
    }
  });
}
