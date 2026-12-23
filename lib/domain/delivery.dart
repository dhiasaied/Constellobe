/// Shipping rules shared by the bag, the checkout and the orders.
enum Shipping {
  standard('Standard', 6, 3, 5),
  express('Express', 14, 1, 2);

  const Shipping(this.label, this.fee, this.minDays, this.maxDays);
  final String label;
  final int fee;
  final int minDays;
  final int maxDays;

  static const freeFrom = 120;

  /// Standard shipping is free from [freeFrom]; express is always charged.
  int feeFor(int subtotal) =>
      this == standard && subtotal >= freeFrom ? 0 : fee;

  String window(DateTime from) {
    final a = DateTime(from.year, from.month, from.day + minDays);
    final b = DateTime(from.year, from.month, from.day + maxDays);
    return a.month == b.month
        ? '${monthName(a.month)} ${a.day}–${b.day}'
        : '${monthName(a.month)} ${a.day} – ${monthName(b.month)} ${b.day}';
  }
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December'
];

String monthName(int month) => _months[month - 1];

String money(num dollars) => '\$${dollars.toStringAsFixed(2)}';

String pairs(int n) => n == 0
    ? 'No pieces yet'
    : n == 1
        ? '1 pair'
        : '$n pairs';
