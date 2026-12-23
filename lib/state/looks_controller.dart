import 'package:flutter/foundation.dart';

import '../data/app_store.dart';
import '../domain/look.dart';
import '../domain/portrait.dart';
import '../domain/stack.dart';

/// Stacks the wearer has saved, newest first.
class LooksController extends ChangeNotifier {
  LooksController(this._store, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        _looks = _store.readList('looks', Look.fromJson);

  final AppStore _store;
  final DateTime Function() _clock;
  final List<Look> _looks;

  List<Look> get looks => List.unmodifiable(_looks);

  Look? savedAs(EarStack stack, Portrait portrait) => _looks
      .where((l) => l.stack == stack && l.portrait == portrait)
      .firstOrNull;

  Look save(String name, EarStack stack, Portrait portrait) {
    final trimmed = name.trim();
    final look = Look(
        id: '${_clock().microsecondsSinceEpoch}',
        name: trimmed.isEmpty ? 'My constellation' : trimmed,
        portrait: portrait,
        stack: stack);
    insert(0, look);
    return look;
  }

  /// Removes a look and returns where it was, so it can be put back.
  int remove(Look look) {
    final i = _looks.indexWhere((l) => l.id == look.id);
    if (i >= 0) {
      _looks.removeAt(i);
      _changed();
    }
    return i;
  }

  void insert(int index, Look look) {
    _looks.insert(index.clamp(0, _looks.length), look);
    _changed();
  }

  void _changed() {
    _store.write('looks', [for (final l in _looks) l.toJson()]);
    notifyListeners();
  }
}
