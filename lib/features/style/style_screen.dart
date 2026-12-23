import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../state/stack_controller.dart';
import '../../state/theme_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/ear_stage.dart';
import '../../widgets/screen_frame.dart';
import 'color_mixer.dart';

/// Recolor the whole app: ready palettes, or four colors of your own.
class StyleScreen extends StatefulWidget {
  const StyleScreen({super.key});

  @override
  State<StyleScreen> createState() => _StyleScreenState();
}

class _StyleScreenState extends State<StyleScreen> {
  ColorRole _role = ColorRole.backdrop;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final stack = context.watch<StackController>();
    return ScreenFrame(
      title: 'Style',
      child: ScreenScroll(
        maxWidth: 760,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Sheet(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              EarThumb(
                  portrait: stack.portrait,
                  stack: stack.stack,
                  width: 104,
                  height: 116),
              const SizedBox(width: Gap.l),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(theme.name, style: context.type.headlineSmall),
                      const SizedBox(height: Gap.xs),
                      Text('Every screen follows these colors.',
                          style: context.type.bodySmall),
                      TextButton(
                          style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerLeft),
                          onPressed: theme.isDefault ? null : theme.reset,
                          child: const Text('Reset to Petal')),
                    ]),
              ),
            ]),
          ),
          const SectionTitle('Palettes'),
          LayoutBuilder(builder: (_, box) {
            final columns = box.maxWidth < 560 ? 4 : 8;
            final width = (box.maxWidth - Gap.s * (columns - 1)) / columns;
            return Wrap(spacing: Gap.s, runSpacing: Gap.s, children: [
              for (final p in ThemeChoice.presets)
                SizedBox(
                  width: width.floorToDouble(),
                  child: _PresetTile(p, selected: p == theme.choice, onTap: () {
                    HapticFeedback.selectionClick();
                    theme.use(p);
                  }),
                ),
            ]);
          }),
          const SectionTitle('Mix your own',
              detail: 'Text and buttons adjust themselves to stay readable.'),
          LayoutBuilder(builder: (_, box) {
            final columns = box.maxWidth < 480 ? 2 : 4;
            final width = (box.maxWidth - Gap.s * (columns - 1)) / columns;
            return Wrap(spacing: Gap.s, runSpacing: Gap.s, children: [
              for (final r in ColorRole.values)
                SizedBox(
                  width: width.floorToDouble(),
                  child: _RoleTile(r, theme.of(r),
                      selected: r == _role,
                      onTap: () => setState(() => _role = r)),
                ),
            ]);
          }),
          const SizedBox(height: Gap.m),
          Sheet(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_role.label, style: context.type.titleLarge),
              Text(_role.detail, style: context.type.bodySmall),
              const SizedBox(height: Gap.m),
              ColorMixer(
                  key: ValueKey(_role),
                  color: theme.of(_role),
                  onChanged: (color) => theme.preview(_role, color),
                  onDone: theme.save),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile(this.preset, {required this.selected, required this.onTap});
  final ThemeChoice preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    return Pressable(
      onTap: onTap,
      selected: selected,
      label: '${preset.name} palette',
      color: c.card,
      border: selected ? c.accent : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 7),
        child: Column(children: [
          ClipRRect(
            borderRadius: lobe(13),
            child: SizedBox(
              height: 60,
              child: Stack(fit: StackFit.expand, children: [
                ColoredBox(color: preset.backdrop),
                Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(height: 20, color: preset.page)),
                Center(
                    child: Container(
                        width: 26,
                        height: 34,
                        decoration: BoxDecoration(
                            color: preset.ink, borderRadius: lobe(13)))),
                Align(
                    alignment: const Alignment(.62, .5),
                    child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                            color: preset.accent, shape: BoxShape.circle))),
              ]),
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(preset.name!, style: context.type.labelSmall)),
        ]),
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile(this.role, this.color,
      {required this.selected, required this.onTap});
  final ColorRole role;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    return Pressable(
      onTap: onTap,
      selected: selected,
      label: '${role.label} color, ${color.hex}',
      color: c.card,
      border: selected ? c.accent : null,
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Row(children: [
          Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: color,
                  borderRadius: lobe(12),
                  border: Border.all(color: c.line, width: 1.4))),
          const SizedBox(width: Gap.s),
          Expanded(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(role.label, style: context.type.titleSmall))),
        ]),
      ),
    );
  }
}
