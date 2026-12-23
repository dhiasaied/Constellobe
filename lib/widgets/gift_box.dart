import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../domain/stack.dart';

/// The box everything ships in, tinted with the wearer's own colors.
class GiftBox extends StatelessWidget {
  const GiftBox({super.key, this.picks = const [], this.lid = 0});

  /// Laid on the cushion; the first four are shown.
  final List<Pick> picks;

  /// From 0, no lid in sight, to 1, closed and tied.
  final double lid;

  static const _art = 560.0;

  Widget _part(String name, Color color) => Image.asset('assets/box/$name.webp',
      width: _art,
      height: _art,
      color: color,
      colorBlendMode: BlendMode.modulate,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium);

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final shown = picks.take(4).toList();
    return Semantics(
      image: true,
      label: lid >= 1
          ? 'A closed gift box tied with a ribbon'
          : picks.isEmpty
              ? 'An open, empty gift box'
              : 'An open gift box holding ${picks.map((p) => p.piece.name).join(', ')}',
      child: AspectRatio(
        aspectRatio: 1.12,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _art,
            height: 500,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                top: -40,
                width: _art,
                height: _art,
                child: Stack(clipBehavior: Clip.none, children: [
                  _part('base', c.backdrop),
                  _part('cushion', c.isDark ? c.backdropDeep : c.primary),
                  // Lays a square grid flat on the tilted cushion.
                  Transform(
                    transform: Matrix4(
                        217 / 200,
                        -83 / 200,
                        0,
                        0, //
                        149 / 200,
                        120 / 200,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                        98,
                        270,
                        0,
                        1),
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(children: [
                        for (final (i, p) in shown.indexed)
                          AnimatedPositioned(
                            key: ValueKey(p.key),
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            left: shown.length == 1 ? 45 : 2 + 98.0 * (i % 2),
                            top: shown.length < 3 ? 48 : 2 + 98.0 * (i ~/ 2),
                            width: shown.length == 1 ? 110 : 98,
                            height: shown.length == 1 ? 110 : 98,
                            child: Image.asset(p.piece.pairAsset(p.finish),
                                filterQuality: FilterQuality.medium),
                          ),
                      ]),
                    ),
                  ),
                  if (lid > 0)
                    Transform.translate(
                      offset: Offset(0, -420 * (1 - lid)),
                      child: Opacity(
                        opacity: (lid * 4).clamp(0, 1),
                        child: Stack(children: [
                          _part('lid', c.backdrop),
                          _part('ribbon', c.accent),
                        ]),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
