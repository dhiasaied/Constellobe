import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../art/icons.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/delivery.dart';
import '../../state/bag_controller.dart';
import '../../state/orders_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/gift_box.dart';
import '../../widgets/screen_frame.dart';
import '../shell/shell_controller.dart';
import 'confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _postcode = TextEditingController();
  final _note = TextEditingController();
  Shipping _shipping = Shipping.standard;
  bool _placed = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _street, _city, _postcode, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  void _place() {
    final bag = context.read<BagController>();
    if (_placed || bag.isEmpty || !_form.currentState!.validate()) return;
    _placed = true;
    HapticFeedback.mediumImpact();
    final order = context.read<OrdersController>().place(
          lines: bag.lines,
          shipping: _shipping,
          name: _name.text,
          address:
              '${_street.text.trim()}, ${_postcode.text.trim()} ${_city.text.trim()}',
          giftNote: _note.text,
        );
    context.read<ShellController>()
      ..go(ShellTab.box)
      ..push(ConfirmationScreen(order: order));
    bag.clear();
  }

  String? Function(String?) _need(String message) =>
      (v) => (v ?? '').trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<BagController>();
    final now = context.read<OrdersController>().clock();
    final text = Theme.of(context).textTheme;
    if (bag.isEmpty) {
      return ScreenFrame(
        title: 'Checkout',
        child: ScreenScroll(
          child: EmptyState(
              art: const GiftBox(),
              title: 'Your box is empty',
              message: 'Add a pair or a whole stack, then come back.',
              action: 'Build a stack',
              onAction: () => context.read<ShellController>().go(ShellTab.ear)),
        ),
      );
    }
    final fee = _shipping.feeFor(bag.subtotal);
    Widget field(TextEditingController c, String label,
            {String? Function(String?)? check,
            TextInputType? type,
            List<String>? autofill,
            int? max,
            bool last = false}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: c,
            decoration: InputDecoration(labelText: label),
            validator: check,
            keyboardType: type,
            autofillHints: autofill,
            maxLength: max,
            textCapitalization: type == null
                ? TextCapitalization.words
                : TextCapitalization.none,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            textInputAction: last ? TextInputAction.done : TextInputAction.next,
          ),
        );
    Widget amount(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(children: [
            Expanded(child: Text(label, style: text.bodyMedium)),
            const SizedBox(width: 12),
            Text(value, style: text.bodyMedium),
          ]),
        );
    return ScreenFrame(
      title: 'Checkout',
      bottom: Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RollingMoney(bag.subtotal + fee)),
                Text('Paid on delivery', style: text.bodySmall),
              ]),
        ),
        const SizedBox(width: Gap.m),
        FilledButton(onPressed: _place, child: const Text('Place order')),
      ]),
      child: Form(
        key: _form,
        child: ScreenScroll(
          maxWidth: 560,
          child: AutofillGroup(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionTitle('Where should it go?'),
                  field(_name, 'Full name',
                      check: _need('Enter the name for the parcel.'),
                      autofill: [AutofillHints.name]),
                  field(_phone, 'Phone',
                      type: TextInputType.phone,
                      autofill: [AutofillHints.telephoneNumber],
                      check: (v) => RegExp(r'\d').allMatches(v ?? '').length < 8
                          ? 'Enter a phone number with at least 8 digits.'
                          : null),
                  field(_street, 'Street and number',
                      check: _need('Enter the street and number.'),
                      autofill: [AutofillHints.streetAddressLine1]),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        flex: 2,
                        child: field(_postcode, 'Postcode',
                            type: TextInputType.streetAddress,
                            check: _need('Enter the postcode.'),
                            autofill: [AutofillHints.postalCode])),
                    const SizedBox(width: Gap.m),
                    Expanded(
                        flex: 3,
                        child: field(_city, 'City',
                            check: _need('Enter the city.'),
                            autofill: [AutofillHints.addressCity])),
                  ]),
                  field(_note, 'Gift note (optional)', max: 120, last: true),
                  const SectionTitle('How fast?'),
                  for (final s in Shipping.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gap.s),
                      child: _ShippingChoice(
                          shipping: s,
                          fee: s.feeFor(bag.subtotal),
                          window: s.window(now),
                          selected: s == _shipping,
                          onTap: () => setState(() => _shipping = s)),
                    ),
                  const SectionTitle('Your order'),
                  Sheet(
                    child: Column(children: [
                      for (final l in bag.lines)
                        amount(
                            l.quantity == 1
                                ? '${l.pick.piece.name}, ${l.pick.finish.label.toLowerCase()}'
                                : '${l.quantity} × ${l.pick.piece.name}, ${l.pick.finish.label.toLowerCase()}',
                            money(l.total)),
                      amount('${_shipping.label} shipping',
                          fee == 0 ? 'Free' : money(fee)),
                      const Divider(height: 18),
                      Row(children: [
                        Expanded(child: Text('Total', style: text.titleMedium)),
                        RollingMoney(bag.subtotal + fee,
                            style: text.titleMedium),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: Gap.m),
                  Text(
                      'You pay on delivery. This version has no online payment, and orders stay on this device.',
                      style: text.bodySmall),
                ]),
          ),
        ),
      ),
    );
  }
}

class _ShippingChoice extends StatelessWidget {
  const _ShippingChoice(
      {required this.shipping,
      required this.fee,
      required this.window,
      required this.selected,
      required this.onTap});
  final Shipping shipping;
  final int fee;
  final String window;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    return Pressable(
      onTap: onTap,
      selected: selected,
      color: c.card,
      border: selected ? c.accent : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          SizedBox(
              width: 24,
              child: selected
                  ? GlyphIcon(Glyph.check, color: c.accent)
                  : GlyphIcon(Glyph.van, color: c.textSoft)),
          const SizedBox(width: Gap.m),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(shipping.label, style: context.type.titleMedium),
              Text('Arrives $window', style: context.type.bodySmall),
            ]),
          ),
          Text(fee == 0 ? 'Free' : money(fee), style: context.type.titleSmall),
        ]),
      ),
    );
  }
}
