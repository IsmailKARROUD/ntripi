// test/widgets/google_map_embed_test.dart — a Google map is a still picture
// that whatever holds it can tap.
//
// GoogleMapEmbed takes no gesture of its own: it sits in scrolling screens, and
// the screen decides what a tap on it opens. Until 2026-12-07 it ignored
// pointers, and an ignored box is never hit, so the trip page's GestureDetector
// around its map never heard a tap. It absorbs them now: hit, yet deaf.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/google_map_embed.dart';

import '../support/fake_webview_platform.dart';

final _url = Uri.parse(
    'https://api.ntripi.test/embed/point?lat=48.85&lng=2.35&language=en');

void main() {
  late FakeWebViewPlatform webViews;
  setUpAll(() => webViews = useFakeWebViewPlatform());
  setUp(() {
    webViews.loaded.clear();
    webViews.pointers.clear();
  });

  testWidgets('a plain GestureDetector around the map hears a tap',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          // deferToChild, the default: it answers only a tap on a hit child.
          child: GestureDetector(
            onTap: () => taps++,
            child: GoogleMapEmbed(url: _url),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(webViews.loaded, [_url]);

    await tester.tap(find.byType(GoogleMapEmbed));

    expect(taps, 1);
    // …and the map itself got nothing: it is still display-only.
    expect(webViews.pointers, isEmpty);
  });

  testWidgets('a drag on the map still scrolls the page around it',
      (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(
          controller: scroll,
          children: [
            GoogleMapEmbed(url: _url),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(GoogleMapEmbed), const Offset(0, -150));
    await tester.pumpAndSettle();

    expect(scroll.offset, greaterThan(0));
    expect(webViews.pointers, isEmpty);
  });
}
