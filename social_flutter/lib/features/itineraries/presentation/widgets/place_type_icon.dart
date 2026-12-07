// widgets/place_type_icon.dart — the one way a place type's glyph is drawn.
//
// Ten types are Material icons. Pray is raised palms (🤲 — Font Awesome's
// hands-holding, the closest it has to the dua gesture): the type covers
// church, mosque, temple, synagogue and shrine, so no one faith's building may
// stand for it. Font Awesome's glyph is wider than tall and fills its whole em
// box, which a plain Icon draws off-centre — font_awesome_flutter wraps it in
// FaIconData to stop exactly that — so it is fitted into the square Material
// draws its own icons in. PlaceType carries no IconData for the same reason:
// there is nothing to hand to an Icon by mistake.

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:ntripi/features/itineraries/domain/stop.dart';

class PlaceTypeIcon extends StatelessWidget {
  final PlaceType type;

  /// As [Icon.size]: the ambient [IconTheme]'s when null.
  final double? size;

  /// As [Icon.color]: the ambient [IconTheme]'s when null.
  final Color? color;

  const PlaceTypeIcon(this.type, {super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) => switch (type) {
        PlaceType.eatDrink => _material(Icons.restaurant),
        PlaceType.sleep => _material(Icons.hotel),
        PlaceType.pray => _raisedPalms(context),
        PlaceType.learnSee => _material(Icons.museum),
        PlaceType.buy => _material(Icons.shopping_bag_outlined),
        PlaceType.playWatch => _material(Icons.sports),
        PlaceType.nature => _material(Icons.park_outlined),
        PlaceType.transport => _material(Icons.directions_transit),
        PlaceType.healBathe => _material(Icons.spa_outlined),
        PlaceType.entertainment => _material(Icons.theater_comedy_outlined),
        PlaceType.sight => _material(Icons.photo_camera_outlined),
      };

  Widget _material(IconData icon) => Icon(icon, size: size, color: color);

  Widget _raisedPalms(BuildContext context) {
    final side = size ?? IconTheme.of(context).size ?? kDefaultFontSize;
    return SizedBox.square(
      dimension: side,
      // Material draws its icons in the middle 20 of 24 px.
      child: Padding(
        padding: EdgeInsets.all(side / 12),
        child: FittedBox(
          child: FaIcon(FontAwesomeIcons.handsHolding, color: color),
        ),
      ),
    );
  }
}
