// test/support/fake_webview_platform.dart — a WebView platform for widget
// tests, so a test can build a Google map (GoogleMapEmbed).
//
// No WebView platform registers under test, so a WebViewController cannot even
// be created. This one draws an empty box where the web view would be, keeps
// every address it is asked to load, and records every pointer that reaches
// the box — which turns "the map takes no gesture" into an exact assertion.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// The web views a test built, and what reached them.
class FakeWebViewPlatform extends WebViewPlatform {
  /// Every address a web view was asked to load, in order.
  final loaded = <Uri>[];

  /// Every pointer that went down on a web view.
  final pointers = <PointerDownEvent>[];

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) =>
      _FakeController(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) =>
      _FakeNavigationDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) =>
      _FakeWebViewWidget(params, this);
}

/// Installs a [FakeWebViewPlatform] and returns it. It stays installed for the
/// rest of the test file: the platform cannot be unset, and every test file
/// runs in an isolate of its own.
FakeWebViewPlatform useFakeWebViewPlatform() {
  final platform = FakeWebViewPlatform();
  WebViewPlatform.instance = platform;
  return platform;
}

class _FakeController extends PlatformWebViewController {
  _FakeController(super.params, this._platform) : super.implementation();

  final FakeWebViewPlatform _platform;
  _FakeNavigationDelegate? _delegate;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {
    _delegate = handler as _FakeNavigationDelegate;
  }

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    _platform.loaded.add(params.uri);
    // The page loads at once — after the caller's initState, as a real one
    // would — so a loader over the map gives way and pumpAndSettle can settle.
    scheduleMicrotask(
        () => _delegate?._onPageFinished?.call(params.uri.toString()));
  }
}

class _FakeNavigationDelegate extends PlatformNavigationDelegate {
  _FakeNavigationDelegate(super.params) : super.implementation();

  PageEventCallback? _onPageFinished;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    _onPageFinished = onPageFinished;
  }
}

class _FakeWebViewWidget extends PlatformWebViewWidget {
  _FakeWebViewWidget(super.params, this._platform) : super.implementation();

  final FakeWebViewPlatform _platform;

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _platform.pointers.add,
        child: const SizedBox.expand(),
      );
}
