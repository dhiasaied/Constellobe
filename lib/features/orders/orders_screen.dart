import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../art/brand_mark.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/delivery.dart';
import '../../domain/order.dart';
import '../../state/orders_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/gift_box.dart';
import '../../widgets/screen_frame.dart';
import '../shell/shell_controller.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  static const title = 'Your orders';

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersController>();
    return ScreenFrame(
      title: title,
      child: orders.orders.isEmpty
          ? ScreenScroll(
              child: EmptyState(
                  art: const GiftBox(lid: 1),
                  title: 'No orders yet',
                  message: 'When you place one, you can follow it from here.',
                  action: 'Build a stack',
                  onAction: () =>
                      context.read<ShellController>().go(ShellTab.ear)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              itemCount: orders.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: Gap.m),
              itemBuilder: (_, i) => PageBody(
                  maxWidth: 600,
                  child: _OrderCard(orders.orders[i], orders.clock())),
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order, this.now);
  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final stage = order.stageAt(now);
    final arrival = stage == OrderStage.delivered
        ? 'Delivered to'
        : 'Expected ${order.shipping.window(order.placedAt)}, to';
    return Sheet(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: Text(order.number, style: context.type.headlineSmall)),
          Text(money(order.total), style: context.type.titleMedium),
        ]),
        const SizedBox(height: Gap.xs),
        Text(
            'Placed ${monthName(order.placedAt.month)} ${order.placedAt.day}. '
            '$arrival ${order.address}.',
            style: context.type.bodySmall),
        const SizedBox(height: Gap.m),
        Wrap(spacing: Gap.s, runSpacing: Gap.s, children: [
          for (final l in order.lines)
            Semantics(
              label:
                  '${l.quantity} ${l.pick.piece.name}, ${l.pick.finish.label}',
              excludeSemantics: true,
              child: Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(3),
                decoration:
                    BoxDecoration(color: c.tile, borderRadius: lobe(14)),
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(l.pick.piece.pairAsset(l.pick.finish),
                      cacheWidth: 200, filterQuality: FilterQuality.medium),
                  if (l.quantity > 1)
                    Align(
                        alignment: Alignment.bottomRight,
                        child: Text('×${l.quantity} ',
                            style: context.type.labelSmall)),
                ]),
              ),
            ),
        ]),
        const SizedBox(height: Gap.l),
        Semantics(
          label:
              'Step ${stage.index + 1} of ${OrderStage.values.length}, ${stage.label}',
          child:
              StarSteps(count: OrderStage.values.length, done: stage.index + 1),
        ),
        const SizedBox(height: Gap.s),
        Text(stage.label, style: context.type.titleLarge),
        Text(stage.detail, style: context.type.bodyMedium),
        const SizedBox(height: Gap.s),
        Text('Progress is estimated from the order date.',
            style: context.type.bodySmall),
      ]),
    );
  }
}
