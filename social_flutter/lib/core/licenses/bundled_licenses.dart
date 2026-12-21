// Licences of what the app ships outside its pub packages — which Flutter's
// licence page (About → Licences) lists by itself: the NSFW pre-check's model,
// and on the web the runtime that runs it (web/nsfw/ort/). A new bundled model,
// font or vendored script gets its entry here, with its text in assets/licenses/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The NSFW pre-check's model: Apache-2.0, with what Ntripi changed (§4(b)).
const String kNsfwModelLicenseAsset =
    'assets/licenses/marqo-nsfw-image-detection-384.txt';

/// ONNX Runtime Web, which only the web build ships: MIT.
const String kOnnxRuntimeWebLicenseAsset = 'assets/licenses/onnxruntime-web.txt';

/// Adds the entries to [LicenseRegistry]; call once, before runApp. The texts
/// are read only when the licence page asks for them.
void registerBundledLicenses() {
  LicenseRegistry.addLicense(() => _entry(
      const ['Marqo/nsfw-image-detection-384'], kNsfwModelLicenseAsset));
  if (kIsWeb) {
    LicenseRegistry.addLicense(
        () => _entry(const ['onnxruntime-web'], kOnnxRuntimeWebLicenseAsset));
  }
}

Stream<LicenseEntry> _entry(List<String> packages, String asset) async* {
  yield LicenseEntryWithLineBreaks(packages, await rootBundle.loadString(asset));
}
