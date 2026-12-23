import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../art/icons.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/delivery.dart';
import '../../domain/order.dart';
import '../../state/bag_controller.dart';
import '../../state/orders_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/gift_box.dart';
import '../../widgets/screen_frame.dart';
import '../checkout/checkout_screen.dart';
import '../shell/shell_controller.dart';

/// The gift box being filled: what is inside, shipping and the subtotal.
class BoxScreen extends StatelessWidget {
  const BoxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<BagController>();
    final shell = context.read<ShellController>();
    if (bag.isEmpty) {
      return ScreenFrame(
        title: 'Your box',
        child: ScreenScroll(
          child: EmptyState(
              art: const GiftBox(),
              title: 'Nothing in it yet',
              message: 'Build a stack on the ear, or pick a single pair.',
              action: 'Build a stack',
              onAction: () => shell.go(ShellTab.ear)),
        ),
      );
    }
    final art = Sheet(
      color: context.palette.tile,
      padding: const EdgeInsets.all(Gap.s),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 270),
          child: GiftBox(picks: [for (final l in bag.lines) l.pick]),
        ),
      ),
    );
    final lines = Column(children: [
      for (final l in bag.lines)
        Padding(
            key: ValueKey(l.pick.key),
            padding: const EdgeInsets.only(bottom: Gap.s),
            child: _LineCard(l)),
    ]);
    return ScreenFrame(
      title: 'Your box',
      bottom: Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                    fit: BoxFit.scaleDown, child: RollingMoney(bag.subtotal)),
                Text(pairs(bag.count), style: context.type.bodySmall),
              ]),
        ),
        const SizedBox(width: Gap.m),
        FilledButton(
            onPressed: () => shell.push(const CheckoutScreen()),
            child: const Text('Check out')),
      ]),
      child: LayoutBuilder(
        builder: (_, box) => ScreenScroll(
          child: box.maxWidth < 700
              ? Column(children: [
                  art,
                  const SizedBox(height: Gap.m),
                  const _ShippingNote(),
                  const SizedBox(height: Gap.m),
                  lines,
                ])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      flex: 4,
                      child: Column(children: [
                        art,
                        const SizedBox(height: Gap.m),
                        const _ShippingNote(),
                      ])),
                  const SizedBox(width: Gap.l),
                  Expanded(flex: 5, child: lines),
                ]),
        ),
      ),
    );
  }
}

class _ShippingNote extends StatelessWidget {
  const _ShippingNote();

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<BagController>();
    final c = context.palette;
    final now = context.read<OrdersController>().clock();
    return Sheet(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          GlyphIcon(bag.shipsFree ? Glyph.check : Glyph.van,
              color: bag.shipsFree ? c.accent : c.text),
          const SizedBox(width: Gap.m),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  bag.shipsFree
                      ? 'Free shipping unlocked'
                      : '${money(bag.untilFree)} away from free shipping',
                  style: context.type.titleSmall),
              Text('Arrives ${Shipping.standard.window(now)}',
                  style: context.type.bodySmall),
            ]),
          ),
        ]),
        const SizedBox(height: Gap.m),
        ClipRRect(
          borderRadius: lobe(6),
          child: SizedBox(
            height: 10,
            child: ColoredBox(
              color: c.line,
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                    end: (bag.subtotal / Shipping.freeFrom).clamp(0.0, 1.0)),
                duration: reduceMotion(context) ? Duration.zero : Motion.slow,
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: v,
                    child: ColoredBox(color: c.accent)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard(this.line);
  final BagLine line;

  @override
  Widget build(BuildContext context) {
    final bag = context.read<BagController>();
    final p = line.pick;
    return Sheet(
      padding: const EdgeInsets.all(10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: lobe(16),
          child: Container(
            width: 84,
            height: 92,
            color: context.palette.tile,
            padding: const EdgeInsets.all(4),
            child: Image.asset(p.piece.pairAsset(p.finish),
                excludeFromSemantics: true,
                cacheWidth: 240,
                filterQuality: FilterQuality.medium),
          ),
        ),
        const SizedBox(width: Gap.m),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.piece.name, style: context.type.titleMedium),
            Text(p.finish.label, style: context.type.bodySmall),
            const SizedBox(height: Gap.s),
            Wrap(
                spacing: Gap.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Stepper3(
                      value: line.quantity,
                      name: p.piece.name,
                      onLess: line.quantity == 1
                          ? null
                          : () => bag.setQuantity(p, line.quantity - 1),
                      onMore: line.quantity == BagLine.maxQuantity
                          ? null
                          : () => bag.setQuantity(p, line.quantity + 1)),
                  Text(money(line.total), style: context.type.titleSmall),
                ]),
          ]),
        ),
        IconAction(Glyph.trash,
            tooltip: 'Remove ${p.piece.name}', onTap: () => bag.remove(p)),
      ]),
    );
  }
}
