import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../art/brand_mark.dart';
import '../art/icons.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../features/orders/orders_screen.dart';
import '../features/shell/shell_controller.dart';
import 'common.dart';

/// The header every screen shares: the mark or a way back, the title, and the
/// way to your orders.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame(
      {super.key, required this.title, required this.child, this.bottom});
  final String title;
  final Widget child;

  /// Stays in reach under the content.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final nested = !(ModalRoute.of(context)?.isFirst ?? true);
    return Material(
      color: c.page,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: 60,
            child: Row(children: [
              const SizedBox(width: Gap.s),
              if (nested)
                IconAction(Glyph.back,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).maybePop())
              else
                const SizedBox(
                    width: 48, child: Center(child: BrandMark(size: 38))),
              const SizedBox(width: Gap.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(title,
                          maxLines: 1, style: context.type.headlineSmall)),
                ),
              ),
              if (title != OrdersScreen.title)
                IconAction(Glyph.van,
                    tooltip: 'Your orders',
                    onTap: () => context
                        .read<ShellController>()
                        .push(const OrdersScreen()))
              else
                const SizedBox(width: 48),
              const SizedBox(width: Gap.s),
            ]),
          ),
          Expanded(child: child),
          if (bottom != null)
            DecoratedBox(
              decoration: BoxDecoration(
                  color: c.page,
                  border: Border(top: BorderSide(color: c.line))),
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: PageBody(maxWidth: 1080, child: bottom!)),
            ),
        ]),
      ),
    );
  }
}

/// Scrolling content with the shared margins.
class ScreenScroll extends StatelessWidget {
  const ScreenScroll({super.key, required this.child, this.maxWidth = 1080});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: PageBody(maxWidth: maxWidth, child: child));
}
