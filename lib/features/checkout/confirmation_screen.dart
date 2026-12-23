import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/delivery.dart';
import '../../domain/order.dart';
import '../../widgets/common.dart';
import '../../widgets/gift_box.dart';
import '../../widgets/screen_frame.dart';
import '../orders/orders_screen.dart';
import '../shell/shell_controller.dart';

/// The lid comes down on the box, then the wearer can follow it.
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final shell = context.read<ShellController>();
    return ScreenFrame(
      title: 'Thank you',
      child: ScreenScroll(
        maxWidth: 460,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Sheet(
            color: context.palette.tile,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 1900),
                  curve: const Interval(.4, 1, curve: Curves.bounceOut),
                  builder: (_, t, __) => GiftBox(
                      picks: [for (final l in order.lines) l.pick], lid: t),
                ),
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text('Your order is in',
              textAlign: TextAlign.center, style: context.type.displaySmall),
          const SizedBox(height: Gap.s),
          Text(
              'Order ${order.number} arrives ${order.shipping.window(order.placedAt)}. '
              'Pay ${money(order.total)} on delivery.',
              textAlign: TextAlign.center,
              style: context.type.bodyLarge),
          const SizedBox(height: Gap.xl),
          FilledButton(
              onPressed: () => shell
                ..go(ShellTab.box)
                ..push(const OrdersScreen()),
              child: const Text('Follow the order')),
          const SizedBox(height: Gap.m),
          OutlinedButton(
              onPressed: () => shell.go(ShellTab.ear),
              child: const Text('Build another stack')),
        ]),
      ),
    );
  }
}
