import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../art/icons.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/delivery.dart';
import '../../state/bag_controller.dart';
import '../box/box_screen.dart';
import '../looks/looks_screen.dart';
import '../pieces/pieces_screen.dart';
import '../stack/stack_screen.dart';
import '../style/style_screen.dart';
import 'shell_controller.dart';

/// Navigation on every screen: a bar on phones, a rail when there is width.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = context.read<ShellController>();
    final rail = MediaQuery.sizeOf(context).width >= 720;
    final pages = Navigator(
        key: shell.pages,
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const _Tabs()));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !shell.back()) SystemNavigator.pop();
      },
      child: Scaffold(
        body: rail
            ? Row(children: [
                const _NavBar(vertical: true),
                Expanded(child: pages)
              ])
            : pages,
        bottomNavigationBar: rail ? null : const _NavBar(vertical: false),
      ),
    );
  }
}

/// Keeps every visited tab alive, so scroll positions and choices survive.
class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> with SingleTickerProviderStateMixin {
  late final _enter =
      AnimationController(vsync: this, duration: Motion.normal, value: 1);
  final _visited = <ShellTab>{};
  ShellTab? _last;

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.select<ShellController, ShellTab>((s) => s.tab);
    if (_last != null && _last != tab && !reduceMotion(context)) {
      _enter.forward(from: 0);
    }
    _last = tab;
    _visited.add(tab);
    return ColoredBox(
      color: context.palette.page,
      child: AnimatedBuilder(
        animation: _enter,
        builder: (_, child) {
          final t = Curves.easeOutCubic.transform(_enter.value);
          return Opacity(
              opacity: t,
              child: Transform.translate(
                  offset: Offset(0, 14 * (1 - t)), child: child));
        },
        child: IndexedStack(index: tab.index, children: [
          for (final t in ShellTab.values)
            if (!_visited.contains(t))
              const SizedBox.shrink()
            else
              TickerMode(
                  enabled: t == tab,
                  child: switch (t) {
                    ShellTab.ear => const StackScreen(),
                    ShellTab.pieces => const PiecesScreen(),
                    ShellTab.looks => const LooksScreen(),
                    ShellTab.box => const BoxScreen(),
                    ShellTab.style => const StyleScreen(),
                  }),
        ]),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.vertical});
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final tab = context.select<ShellController, ShellTab>((s) => s.tab);
    final count = context.select<BagController, int>((b) => b.count);
    final items = [
      for (final t in ShellTab.values)
        _NavItem(
            tab: t, selected: t == tab, count: t == ShellTab.box ? count : 0)
    ];
    return Material(
      color: c.primary,
      child: SafeArea(
        top: vertical,
        right: false,
        left: vertical,
        child: vertical
            ? SizedBox(
                width: 84,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: Gap.s),
                    child: Column(children: [
                      for (final i in items)
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: SizedBox(width: 72, height: 62, child: i)),
                    ]),
                  ),
                ),
              )
            : SizedBox(
                height: 72,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Row(
                      children: [for (final i in items) Expanded(child: i)]),
                )),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.tab, required this.selected, required this.count});
  final ShellTab tab;
  final bool selected;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final ink = selected ? c.onBackdrop : c.onPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: tab == ShellTab.box
          ? 'Box, ${pairs(count).toLowerCase()}'
          : tab.label,
      excludeSemantics: true,
      onTap: () => context.read<ShellController>().go(tab),
      child: InkResponse(
        radius: 40,
        onTap: () {
          HapticFeedback.selectionClick();
          context.read<ShellController>().go(tab);
        },
        child: AnimatedContainer(
          duration: Motion.normal,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
              color: selected ? c.backdrop : c.primary, borderRadius: lobe(18)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Stack(clipBehavior: Clip.none, children: [
              GlyphIcon(tab.glyph, size: 25, color: ink),
              if (count > 0)
                Positioned(
                  left: 15,
                  top: -7,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(count),
                    tween: Tween(begin: 1.5, end: 1),
                    duration: Motion.slow,
                    curve: Curves.easeOutBack,
                    builder: (_, s, child) =>
                        Transform.scale(scale: s, child: child),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 19),
                      height: 19,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(10)),
                      child: Text('$count',
                          textScaler: TextScaler.noScaling,
                          style: context.type.labelSmall!
                              .copyWith(color: c.onAccent, height: 1)),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 2),
            Text(tab.label,
                maxLines: 1,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.15),
                style: context.type.labelSmall!.copyWith(color: ink)),
          ]),
        ),
      ),
    );
  }
}
