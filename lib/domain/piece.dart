import 'hole.dart';

enum PieceKind {
  stud('Studs'),
  hoop('Hoops'),
  drop('Drops'),
  cuff('Cuffs');

  const PieceKind(this.label);
  final String label;
}

enum Finish {
  silver('Polished silver', 'Sterling silver, mirror polished', 0),
  vermeil('Gold vermeil', '18k gold over sterling silver', 12),
  smoke('Smoked silver', 'Sterling silver, darkened by hand', 6);

  const Finish(this.label, this.detail, this.surcharge);
  final String label;
  final String detail;

  /// Added to the price of a pair, in whole dollars.
  final int surcharge;
}

/// One design in the range. Every piece is sold as a pair.
class Piece {
  const Piece({
    required this.id,
    required this.name,
    required this.kind,
    required this.price,
    required this.size,
    required this.closure,
    required this.story,
    required this.holes,
  });

  final String id;
  final String name;
  final PieceKind kind;

  /// Price of a pair in polished silver, in whole dollars.
  final int price;
  final String size;
  final String closure;
  final String story;
  final Set<Hole> holes;

  int priceIn(Finish finish) => price + finish.surcharge;

  /// Drops and hoops hang from the lobe, so they sway when touched.
  bool swaysIn(Hole hole) =>
      hole != Hole.helix && (kind == PieceKind.hoop || kind == PieceKind.drop);

  /// Rings close around the rim of the helix; studs sit on it.
  bool wrapsHelix(Hole hole) =>
      hole == Hole.helix && (kind == PieceKind.hoop || kind == PieceKind.cuff);

  String wornAsset(Hole hole, Finish finish) =>
      'assets/pieces/${id}_${wrapsHelix(hole) ? 'helix' : 'worn'}_${finish.name}.webp';
  String pairAsset(Finish finish) =>
      'assets/pieces/${id}_pair_${finish.name}.webp';

  /// A full turn as a sheet of six by four frames.
  String spinAsset(Finish finish) =>
      'assets/pieces/${id}_spin_${finish.name}.webp';
  String soloAsset(Finish finish) =>
      'assets/pieces/${id}_solo_${finish.name}.webp';
}
