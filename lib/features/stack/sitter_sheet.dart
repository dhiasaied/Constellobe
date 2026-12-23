import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../art/icons.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/portrait.dart';
import '../../domain/stack.dart';
import '../../state/stack_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/ear_stage.dart';

/// Make the portrait look like you: hair, hair color and skin tone.
Future<void> showSitterSheet(BuildContext context) {
  final c = context.palette;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: c.page,
    elevation: 0,
    barrierColor: const Color(0x59000000),
    constraints: BoxConstraints(
        maxWidth: 560, maxHeight: MediaQuery.sizeOf(context).height * .92),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => const _SitterSheet(),
  );
}

class _SitterSheet extends StatelessWidget {
  const _SitterSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StackController>();
    final p = s.portrait;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Expanded(
                    child: Text('Make it look like you',
                        style: context.type.headlineSmall)),
                IconAction(Glyph.close,
                    tooltip: 'Close', onTap: () => Navigator.of(context).pop()),
              ]),
              const SizedBox(height: Gap.s),
              Row(children: [
                for (final e in Portrait.sitters.entries) ...[
                  if (e.value != Portrait.wren) const SizedBox(width: Gap.s),
                  Expanded(
                    child: Pressable(
                      onTap: () => s.setPortrait(e.value),
                      selected: p == e.value,
                      label: '${e.key}, ${e.value.description}',
                      border: p == e.value ? context.palette.accent : null,
                      child: LayoutBuilder(
                          builder: (_, box) => EarThumb(
                              portrait: e.value,
                              stack: const EarStack(),
                              width: box.maxWidth,
                              height: 118)),
                    ),
                  ),
                ],
              ]),
              const SectionTitle('Hair'),
              Wrap(spacing: Gap.s, runSpacing: Gap.s, children: [
                for (final h in HairStyle.values)
                  ChoicePill(
                      label: h.label,
                      selected: p.style == h,
                      onTap: () => s.setPortrait(p.copyWith(style: h))),
              ]),
              const SizedBox(height: Gap.m),
              Wrap(children: [
                for (final h in HairTone.values)
                  _Tone(h.color, '${h.label} hair', p.hair == h,
                      () => s.setPortrait(p.copyWith(hair: h))),
              ]),
              const SectionTitle('Skin'),
              Wrap(children: [
                for (final k in Skin.values)
                  _Tone(k.color, '${k.label} skin', p.skin == k,
                      () => s.setPortrait(p.copyWith(skin: k))),
              ]),
            ]),
      ),
    );
  }
}

class _Tone extends StatelessWidget {
  const _Tone(this.color, this.label, this.selected, this.onTap);
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        selected: selected,
        label: label,
        radius: 16,
        border: selected ? context.palette.accent : null,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: color, borderRadius: lobe(12))),
        ),
      );
}
