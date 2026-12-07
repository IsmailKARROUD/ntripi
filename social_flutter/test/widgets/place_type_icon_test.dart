// test/widgets/place_type_icon_test.dart — PlaceTypeIcon, the one way a place
// type's glyph is drawn.
//
// Pray is raised palms (Font Awesome's hands-holding), never a church: the type
// covers church, mosque, temple, synagogue and shrine. Font Awesome's glyph is
// wider than tall and fills its em box, so it is fitted into the middle 20 of
// 24 px, where Material draws its own icons, and centred in either direction.
// The other ten keep the Material icons they always had.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:ntripi/features/itineraries/domain/stop.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/place_type_icon.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget icon, {
  TextDirection direction = TextDirection.ltr,
}) =>
    tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: Center(child: icon)),
      ),
    ));

Finder get _palms => find.byIcon(FontAwesomeIcons.handsHolding.data);

/// The palms as painted: FittedBox's scale included.
Rect _palmsRect(WidgetTester tester) => tester.getRect(find.descendant(
    of: find.byType(PlaceTypeIcon), matching: find.byType(RichText)));

void _expectInLiveAreaCentred(WidgetTester tester, double size) {
  final square = tester.getRect(find.byType(PlaceTypeIcon));
  expect(square.size, Size(size, size));
  final palms = _palmsRect(tester);
  final live = size * 20 / 24;
  expect(palms.width, lessThanOrEqualTo(live + 0.01));
  expect(palms.height, lessThanOrEqualTo(live + 0.01));
  // Fitted, not merely inside: its longer side spans the live area.
  expect(math.max(palms.width, palms.height), moreOrLessEquals(live, epsilon: 0.01));
  expect(palms.center.dx, moreOrLessEquals(square.center.dx, epsilon: 0.01));
  expect(palms.center.dy, moreOrLessEquals(square.center.dy, epsilon: 0.01));
}

void main() {
  testWidgets(
      'Given Pray, When drawn, Then it is raised palms and not a church',
      (tester) async {
    await _pump(tester, const PlaceTypeIcon(PlaceType.pray, size: 18));

    expect(_palms, findsOneWidget);
    expect(find.byIcon(Icons.church), findsNothing);
  });

  testWidgets(
      'Given Pray, When drawn left to right, Then the palms fill the live area '
      'of their square, centred', (tester) async {
    await _pump(tester, const PlaceTypeIcon(PlaceType.pray, size: 24));

    _expectInLiveAreaCentred(tester, 24);
  });

  testWidgets(
      'Given Pray in Arabic (right to left), When drawn, Then the palms stay '
      'centred', (tester) async {
    await _pump(tester, const PlaceTypeIcon(PlaceType.pray, size: 18),
        direction: TextDirection.rtl);

    _expectInLiveAreaCentred(tester, 18);
  });

  testWidgets(
      'Given no size or color, When drawn, Then it takes the ambient IconTheme, '
      'as an Icon does', (tester) async {
    const tint = Color(0xFF123456);
    await _pump(
      tester,
      const IconTheme(
        data: IconThemeData(size: 16, color: tint),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlaceTypeIcon(PlaceType.pray),
            PlaceTypeIcon(PlaceType.sleep),
          ],
        ),
      ),
    );

    final pray = find.widgetWithIcon(PlaceTypeIcon, FontAwesomeIcons.handsHolding.data);
    expect(tester.getSize(pray), const Size(16, 16));
    final palmsText = tester.widget<RichText>(
        find.descendant(of: pray, matching: find.byType(RichText)));
    expect(palmsText.text.style!.color, tint);

    expect(tester.getSize(find.byIcon(Icons.hotel)), const Size(16, 16));
    final bedText = tester.widget<RichText>(find.descendant(
        of: find.byIcon(Icons.hotel), matching: find.byType(RichText)));
    expect(bedText.text.style!.color, tint);
  });

  testWidgets(
      'Given the other ten types, When drawn, Then each keeps the Material '
      'icon it always had', (tester) async {
    const material = {
      PlaceType.eatDrink: Icons.restaurant,
      PlaceType.sleep: Icons.hotel,
      PlaceType.learnSee: Icons.museum,
      PlaceType.buy: Icons.shopping_bag_outlined,
      PlaceType.playWatch: Icons.sports,
      PlaceType.nature: Icons.park_outlined,
      PlaceType.transport: Icons.directions_transit,
      PlaceType.healBathe: Icons.spa_outlined,
      PlaceType.entertainment: Icons.theater_comedy_outlined,
      PlaceType.sight: Icons.photo_camera_outlined,
    };
    // A new type fails here until it is given a glyph and listed.
    expect({...material.keys, PlaceType.pray}, PlaceType.values.toSet());

    for (final MapEntry(key: type, value: icon) in material.entries) {
      await _pump(tester, PlaceTypeIcon(type, size: 18, color: Colors.green));

      final drawn = tester.widget<Icon>(find.byIcon(icon));
      expect(drawn.size, 18, reason: '$type');
      expect(drawn.color, Colors.green, reason: '$type');
      expect(_palms, findsNothing, reason: '$type');
    }
  });
}
