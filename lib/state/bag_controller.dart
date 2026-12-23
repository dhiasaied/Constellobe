import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/app_store.dart';
import '../domain/delivery.dart';
import '../domain/order.dart';
import '../domain/stack.dart';

class BagController extends ChangeNotifier {
  BagController(this._store)
      : _lines = _store.readList('bag', BagLine.fromJson);

  final AppStore _store;
  final List<BagLine> _lines;

  List<BagLine> get lines => List.unmodifiable(_lines);
  bool get isEmpty => _lines.isEmpty;
  int get count => _lines.fold(0, (s, l) => s + l.quantity);
  int get subtotal => _lines.fold(0, (s, l) => s + l.total);
  bool get shipsFree => subtotal >= Shipping.freeFrom;
  int get untilFree => max(0, Shipping.freeFrom - subtotal);

  void addStack(EarStack stack) => _addAll(stack.picks);
  void add(Pick pick) => _addAll([pick]);

  void setQuantity(Pick pick, int quantity) {
    final i = _lines.indexWhere((l) => l.pick == pick);
    if (i < 0) return;
    if (quantity < 1) {
      _lines.removeAt(i);
    } else {
      _lines[i] = BagLine(pick, min(quantity, BagLine.maxQuantity));
    }
    _changed();
  }

  void remove(Pick pick) => setQuantity(pick, 0);

  void clear() {
    _lines.clear();
    _changed();
  }

  void _addAll(Iterable<Pick> picks) {
    for (final pick in picks) {
      final i = _lines.indexWhere((l) => l.pick == pick);
      if (i < 0) {
        _lines.add(BagLine(pick, 1));
      } else {
        _lines[i] =
            BagLine(pick, min(_lines[i].quantity + 1, BagLine.maxQuantity));
      }
    }
    _changed();
  }

  void _changed() {
    _store.write('bag', [for (final l in _lines) l.toJson()]);
    notifyListeners();
  }
}
