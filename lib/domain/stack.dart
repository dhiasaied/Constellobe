import 'package:flutter/foundation.dart';

import 'catalog.dart';
import 'hole.dart';
import 'piece.dart';

/// A piece in a finish: what sits in one hole, or on one line of the bag.
@immutable
class Pick {
  const Pick(this.piece, this.finish);
  final Piece piece;
  final Finish finish;

  int get price => piece.priceIn(finish);
  String get key => '${piece.id}:${finish.name}';

  static Pick? parse(Object? key) {
    if (key is! String) return null;
    final parts = key.split(':');
    final piece = Catalog.find(parts.first);
    final finish = Finish.values.asNameMap()[parts.last];
    return piece == null || finish == null ? null : Pick(piece, finish);
  }

  @override
  bool operator ==(Object other) => other is Pick && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

/// An immutable ear stack: at most one pick per hole.
@immutable
class EarStack {
  const EarStack([this._picks = const {}]);

  final Map<Hole, Pick> _picks;

  Pick? operator [](Hole hole) => _picks[hole];
  bool get isEmpty => _picks.isEmpty;
  int get pairs => _picks.length;
  int get total => _picks.values.fold(0, (sum, p) => sum + p.price);

  /// Picks from the top of the ear down.
  List<Pick> get picks => [
        for (final h in Hole.values)
          if (_picks[h] != null) _picks[h]!
      ];

  EarStack wear(Hole hole, Pick pick) {
    assert(pick.piece.holes.contains(hole));
    return EarStack({..._picks, hole: pick});
  }

  EarStack without(Hole hole) => EarStack({..._picks}..remove(hole));

  Map<String, String> toJson() =>
      {for (final e in _picks.entries) e.key.name: e.value.key};

  /// Skips anything the current catalogue no longer knows or allows.
  factory EarStack.fromJson(Object? json) {
    if (json is! Map) return const EarStack();
    final picks = <Hole, Pick>{};
    for (final hole in Hole.values) {
      final pick = Pick.parse(json[hole.name]);
      if (pick != null && pick.piece.holes.contains(hole)) picks[hole] = pick;
    }
    return EarStack(picks);
  }

  @override
  bool operator ==(Object other) =>
      other is EarStack && mapEquals(other._picks, _picks);
  @override
  int get hashCode => Object.hashAll([for (final h in Hole.values) _picks[h]]);
}
