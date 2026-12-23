import 'delivery.dart';
import 'stack.dart';

class BagLine {
  const BagLine(this.pick, this.quantity);
  final Pick pick;
  final int quantity;
  int get total => pick.price * quantity;

  Map<String, Object> toJson() => {'pick': pick.key, 'quantity': quantity};

  static BagLine? fromJson(Object? json) {
    if (json is! Map) return null;
    final pick = Pick.parse(json['pick']), q = json['quantity'];
    return pick == null || q is! int || q < 1 || q > maxQuantity
        ? null
        : BagLine(pick, q);
  }

  static const maxQuantity = 9;
}

enum OrderStage {
  placed('Order placed', 'We have your order.'),
  polishing('Polished and boxed', 'Each pair goes into its own gift box.'),
  shipped('On its way', 'The parcel has left the studio.'),
  delivered('Delivered', 'Enjoy your new stack.');

  const OrderStage(this.label, this.detail);
  final String label;
  final String detail;
}

class Order {
  const Order({
    required this.number,
    required this.placedAt,
    required this.lines,
    required this.shipping,
    required this.name,
    required this.address,
    this.giftNote = '',
  });

  final String number;
  final DateTime placedAt;
  final List<BagLine> lines;
  final Shipping shipping;
  final String name;
  final String address;
  final String giftNote;

  int get subtotal => lines.fold(0, (s, l) => s + l.total);
  int get fee => shipping.feeFor(subtotal);
  int get total => subtotal + fee;
  int get pairCount => lines.fold(0, (s, l) => s + l.quantity);

  /// There is no courier feed, so progress is estimated from the time passed.
  OrderStage stageAt(DateTime now) {
    final hours = now.difference(placedAt).inHours;
    if (hours >= shipping.maxDays * 24) return OrderStage.delivered;
    if (hours >= shipping.minDays * 12) return OrderStage.shipped;
    if (hours >= 2) return OrderStage.polishing;
    return OrderStage.placed;
  }

  Map<String, Object> toJson() => {
        'number': number,
        'placedAt': placedAt.toIso8601String(),
        'lines': [for (final l in lines) l.toJson()],
        'shipping': shipping.name,
        'name': name,
        'address': address,
        'giftNote': giftNote,
      };

  static Order? fromJson(Object? json) {
    if (json is! Map) return null;
    final at = DateTime.tryParse('${json['placedAt']}');
    final raw = json['lines'];
    final lines = [
      if (raw is List)
        for (final l in raw)
          if (BagLine.fromJson(l) case final line?) line
    ];
    if (at == null || lines.isEmpty) return null;
    return Order(
      number: '${json['number']}',
      placedAt: at,
      lines: lines,
      shipping:
          Shipping.values.asNameMap()[json['shipping']] ?? Shipping.standard,
      name: '${json['name'] ?? ''}',
      address: '${json['address'] ?? ''}',
      giftNote: '${json['giftNote'] ?? ''}',
    );
  }
}
