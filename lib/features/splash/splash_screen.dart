import 'package:flutter/material.dart';

import '../../art/brand_mark.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../shell/app_shell.dart';

/// Draws the house constellation, then opens the app. A tap skips it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1700));
  bool _left = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.isAnimating || _left) return;
    if (reduceMotion(context)) {
      _draw.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _open());
    } else {
      _draw.forward().whenComplete(_open);
    }
  }

  void _open() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
        transitionDuration: Motion.slow,
        pageBuilder: (_, __, ___) => const AppShell(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child)));
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    return Scaffold(
      backgroundColor: c.backdrop,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _open,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(Gap.xl),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedBuilder(
                    animation: _draw,
                    builder: (_, __) => BrandMark(
                        size: 210,
                        ear: c.onBackdrop,
                        stars: c.backdrop,
                        progress: Curves.easeInOut
                            .transform((_draw.value / .75).clamp(0, 1)))),
                const SizedBox(height: Gap.l),
                Text('Constellobe',
                    style: context.type.displaySmall!
                        .copyWith(fontSize: 42, color: c.onBackdrop)),
                const SizedBox(height: Gap.xs),
                Text('Jewelry for every place on your ear',
                    style: context.type.titleMedium!
                        .copyWith(color: c.onBackdrop)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
