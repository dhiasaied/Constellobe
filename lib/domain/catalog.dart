import 'hole.dart';
import 'piece.dart';

/// The Constellobe range.
abstract final class Catalog {
  static const _lobes = {Hole.upper, Hole.second, Hole.first};
  static const _all = {Hole.helix, ..._lobes};

  static const pieces = <Piece>[
    Piece(
      id: 'twin',
      name: 'Twin Cuffs',
      kind: PieceKind.cuff,
      price: 56,
      size: '9 mm across',
      closure: 'Slides on, no piercing needed',
      story: 'Two bands joined at the back, so one cuff looks like a pair.',
      holes: {Hole.helix},
    ),
    Piece(
      id: 'wave',
      name: 'Tide Cuffs',
      kind: PieceKind.cuff,
      price: 44,
      size: '9 mm across',
      closure: 'Slides on, no piercing needed',
      story: 'A single wire bent into a slow wave along the rim of the ear.',
      holes: {Hole.helix},
    ),
    Piece(
      id: 'plumb',
      name: 'Plumb Drops',
      kind: PieceKind.drop,
      price: 52,
      size: '18 mm long',
      closure: 'Post with butterfly back',
      story: 'A slim bar on a loose link. It always hangs straight.',
      holes: {Hole.second, Hole.first},
    ),
    Piece(
      id: 'chain',
      name: 'Tether Drops',
      kind: PieceKind.drop,
      price: 58,
      size: '18 mm long',
      closure: 'Post with butterfly back',
      story: 'Seven cable links between two beads, with plenty of movement.',
      holes: {Hole.second, Hole.first},
    ),
    Piece(
      id: 'pearl',
      name: 'Pearl Drops',
      kind: PieceKind.drop,
      price: 68,
      size: '11 mm long',
      closure: 'Post with butterfly back',
      story: 'A freshwater pearl held under a small domed cap.',
      holes: {Hole.second, Hole.first},
    ),
    Piece(
      id: 'rope',
      name: 'Rope Hoops',
      kind: PieceKind.hoop,
      price: 62,
      size: '15 mm across',
      closure: 'Hinged click closure',
      story: 'Two wires twisted by hand, then closed into a hoop.',
      holes: _all,
    ),
    Piece(
      id: 'halo',
      name: 'Halo Hoops',
      kind: PieceKind.hoop,
      price: 48,
      size: '15 mm across',
      closure: 'Hinged click closure',
      story: 'A full, rounded hoop with nothing on it but light.',
      holes: _all,
    ),
    Piece(
      id: 'slim',
      name: 'Thread Hoops',
      kind: PieceKind.hoop,
      price: 38,
      size: '12 mm across',
      closure: 'Seamless twist closure',
      story: 'The thin one. Made to sit beside something louder.',
      holes: _all,
    ),
    Piece(
      id: 'beaded',
      name: 'Dew Hoops',
      kind: PieceKind.hoop,
      price: 64,
      size: '14 mm across',
      closure: 'Hinged click closure',
      story: 'Small solid beads set shoulder to shoulder all the way round.',
      holes: _all,
    ),
    Piece(
      id: 'bead',
      name: 'Bead Studs',
      kind: PieceKind.stud,
      price: 34,
      size: '4 mm across',
      closure: 'Post with butterfly back',
      story: 'A plain silver bead. The piece most stacks start with.',
      holes: _all,
    ),
    Piece(
      id: 'star',
      name: 'Polaris Studs',
      kind: PieceKind.stud,
      price: 42,
      size: '7 mm across',
      closure: 'Post with butterfly back',
      story: 'Eight cut points that catch the light one at a time.',
      holes: _all,
    ),
    Piece(
      id: 'moon',
      name: 'Moon Studs',
      kind: PieceKind.stud,
      price: 40,
      size: '6 mm across',
      closure: 'Post with butterfly back',
      story: 'A shallow dome in a fine rim, hammered very lightly.',
      holes: _lobes,
    ),
    Piece(
      id: 'stone',
      name: 'Glint Studs',
      kind: PieceKind.stud,
      price: 46,
      size: '5 mm across',
      closure: 'Post with butterfly back',
      story: 'A white topaz held by four beads in a round setting.',
      holes: _all,
    ),
  ];

  static final _byId = {for (final p in pieces) p.id: p};

  static Piece? find(String? id) => _byId[id];

  static List<Piece> forHole(Hole hole) =>
      pieces.where((p) => p.holes.contains(hole)).toList(growable: false);
}
