import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/app_store.dart';
import '../domain/catalog.dart';
import '../domain/hole.dart';
import '../domain/look.dart';
import '../domain/piece.dart';
import '../domain/portrait.dart';
import '../domain/stack.dart';

/// The stack being built on the home screen.
class StackController extends ChangeNotifier {
  StackController(this._store, {Random? random})
      : _random = random ?? Random() {
    final saved = _store.read('stack');
    if (saved is Map) {
      _stack = EarStack.fromJson(saved['stack']);
      _portrait = Portrait.fromJson(saved['portrait']);
      _finish = Finish.values.asNameMap()[saved['finish']] ?? Finish.silver;
    }
  }

  final AppStore _store;
  final Random _random;
  final _history = <EarStack>[];

  EarStack _stack = const EarStack();
  Hole _active = Hole.helix;
  Portrait _portrait = Portrait.wren;
  Finish _finish = Finish.silver;

  EarStack get stack => _stack;
  Hole get active => _active;
  Portrait get portrait => _portrait;
  bool get canUndo => _history.isNotEmpty;
  Pick? get current => _stack[_active];

  /// The finish of the active piece, or the one the next piece will get.
  Finish get finish => current?.finish ?? _finish;

  void select(Hole hole) {
    if (hole == _active) return;
    _active = hole;
    notifyListeners();
  }

  void setPortrait(Portrait portrait) {
    if (portrait == _portrait) return;
    _portrait = portrait;
    _changed();
  }

  void setFinish(Finish finish) {
    _finish = finish;
    final pick = current;
    if (pick != null && pick.finish != finish) {
      _replace(_stack.wear(_active, Pick(pick.piece, finish)));
    } else {
      _changed();
    }
  }

  /// Puts [piece] in the active hole; null leaves the hole empty.
  void choose(Piece? piece) => _replace(piece == null
      ? _stack.without(_active)
      : _stack.wear(_active, Pick(piece, finish)));

  void tryOn(Hole hole, Pick pick) {
    _active = hole;
    _finish = pick.finish;
    _replace(_stack.wear(hole, pick));
  }

  void wearLook(Look look) {
    _portrait = look.portrait;
    _replace(look.stack);
  }

  void surprise() {
    var next = const EarStack();
    for (final hole in Hole.values) {
      final options = Catalog.forHole(hole)
          .where((p) => !next.picks.any((w) => w.piece == p))
          .toList();
      next = next.wear(
          hole, Pick(options[_random.nextInt(options.length)], finish));
    }
    _replace(next);
  }

  void clear() => _replace(const EarStack());

  void undo() {
    if (_history.isEmpty) return;
    _stack = _history.removeLast();
    _changed();
  }

  void _replace(EarStack next) {
    if (next != _stack) {
      _history.add(_stack);
      if (_history.length > 30) _history.removeAt(0);
      _stack = next;
    }
    _changed();
  }

  void _changed() {
    _store.write('stack', {
      'stack': _stack.toJson(),
      'portrait': _portrait.toJson(),
      'finish': _finish.name
    });
    notifyListeners();
  }
}
