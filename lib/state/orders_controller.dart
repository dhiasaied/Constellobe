import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/app_store.dart';
import '../domain/delivery.dart';
import '../domain/order.dart';

class OrdersController extends ChangeNotifier {
  OrdersController(this._store, {DateTime Function()? clock, Random? random})
      : clock = clock ?? DateTime.now,
        _random = random ?? Random(),
        _orders = _store.readList('orders', Order.fromJson);

  final AppStore _store;
  final DateTime Function() clock;
  final Random _random;
  final List<Order> _orders;

  /// Newest first.
  List<Order> get orders => List.unmodifiable(_orders);

  Order place({
    required List<BagLine> lines,
    required Shipping shipping,
    required String name,
    required String address,
    String giftNote = '',
  }) {
    final order = Order(
      number: 'CL-${100000 + _random.nextInt(900000)}',
      placedAt: clock(),
      lines: List.of(lines),
      shipping: shipping,
      name: name.trim(),
      address: address.trim(),
      giftNote: giftNote.trim(),
    );
    _orders.insert(0, order);
    _store.write('orders', [for (final o in _orders) o.toJson()]);
    notifyListeners();
    return order;
  }
}
