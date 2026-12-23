import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../core/theme.dart';
import '../domain/piece.dart';

/// Three metal discs, one flat color and one flat highlight each.
class FinishPicker extends StatelessWidget {
  const FinishPicker({super.key, required this.value, required this.onChanged});
  final Finish value;
  final ValueChanged<Finish> onChanged;

  static const _metal = {
    Finish.silver: (Color(0xFFB9BEC6), Color(0xFFF2F4F6)),
    Finish.vermeil: (Color(0xFFD0A044), Color(0xFFF3D99A)),
    Finish.smoke: (Color(0xFF45444B), Color(0xFF85848D)),
  };

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (final f in Finish.values)
          Tooltip(
            message: f.label,
            excludeFromSemantics: true,
            child: Semantics(
              button: true,
              selected: f == value,
              label: '${f.label}, ${f.detail}'
                  '${f.surcharge == 0 ? '' : ', adds \$${f.surcharge}'}',
              excludeSemantics: true,
              onTap: () => onChanged(f),
              child: InkResponse(
                onTap: () => onChanged(f),
                radius: 26,
                child: SizedBox.square(
                  dimension: 46,
                  child: Center(
                    child: AnimatedContainer(
                      duration: Motion.quick,
                      width: 36,
                      height: 36,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              width: 2.4,
                              color: f == value
                                  ? context.palette.accent
                                  : Colors.transparent)),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: _metal[f]!.$1),
                        child: Align(
                          alignment: const Alignment(-.35, -.45),
                          child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _metal[f]!.$2)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]);
}
