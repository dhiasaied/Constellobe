import 'catalog.dart';
import 'hole.dart';
import 'piece.dart';
import 'portrait.dart';
import 'stack.dart';

/// A named stack, either from the studio or saved by the wearer.
class Look {
  const Look(
      {required this.id,
      required this.name,
      required this.portrait,
      required this.stack});

  final String id;
  final String name;
  final Portrait portrait;
  final EarStack stack;

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'portrait': portrait.toJson(),
        'stack': stack.toJson()
      };

  static Look? fromJson(Object? json) {
    if (json is! Map) return null;
    final stack = EarStack.fromJson(json['stack']);
    final id = json['id'], name = json['name'];
    if (id is! String || name is! String || stack.isEmpty) return null;
    return Look(
        id: id,
        name: name,
        portrait: Portrait.fromJson(json['portrait']),
        stack: stack);
  }

  static final studio = <Look>[
    _make('first-light', 'First light', Portrait.wren, Finish.silver, {
      Hole.helix: 'twin',
      Hole.upper: 'bead',
      Hole.second: 'rope',
      Hole.first: 'plumb'
    }),
    _make('harbour', 'Harbour', Portrait.noor, Finish.vermeil, {
      Hole.helix: 'halo',
      Hole.upper: 'star',
      Hole.second: 'slim',
      Hole.first: 'pearl'
    }),
    _make('long-weekend', 'Long weekend', Portrait.sylvie, Finish.silver, {
      Hole.helix: 'wave',
      Hole.upper: 'stone',
      Hole.second: 'beaded',
      Hole.first: 'chain'
    }),
    _make('after-dark', 'After dark', Portrait.wren, Finish.smoke,
        {Hole.helix: 'beaded', Hole.upper: 'stone', Hole.first: 'halo'}),
  ];

  static Look _make(String id, String name, Portrait portrait, Finish finish,
      Map<Hole, String> ids) {
    var stack = const EarStack();
    ids.forEach((hole, piece) =>
        stack = stack.wear(hole, Pick(Catalog.find(piece)!, finish)));
    return Look(id: id, name: name, portrait: portrait, stack: stack);
  }
}
