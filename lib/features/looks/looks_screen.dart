import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../art/icons.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/delivery.dart';
import '../../domain/look.dart';
import '../../state/bag_controller.dart';
import '../../state/looks_controller.dart';
import '../../state/stack_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/ear_stage.dart';
import '../../widgets/screen_frame.dart';
import '../shell/shell_controller.dart';

/// Whole stacks to wear in one tap: yours first, then ours.
class LooksScreen extends StatelessWidget {
  const LooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mine = context.watch<LooksController>().looks;
    Widget grid(List<Look> looks, {bool own = false}) =>
        LayoutBuilder(builder: (_, box) {
          final columns = (box.maxWidth / 340).floor().clamp(1, 3);
          final width = (box.maxWidth - Gap.m * (columns - 1)) / columns;
          return Wrap(spacing: Gap.m, runSpacing: Gap.m, children: [
            for (final l in looks)
              SizedBox(
                  key: ValueKey(l.id),
                  width: width.floorToDouble(),
                  child: _LookCard(l, own: own)),
          ]);
        });
    return ScreenFrame(
      title: 'Looks',
      child: ScreenScroll(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (mine.isEmpty)
            Sheet(
              color: context.palette.tile,
              child: Row(children: [
                GlyphIcon(Glyph.heart, size: 30, color: context.palette.text),
                const SizedBox(width: Gap.m),
                Expanded(
                    child: Text('Stacks you save on the Ear tab are kept here.',
                        style: context.type.titleSmall)),
              ]),
            )
          else ...[
            const SectionTitle('Yours'),
            grid(mine, own: true),
          ],
          const SectionTitle('From the studio',
              detail: 'Four constellations to start from.'),
          grid(Look.studio),
        ]),
      ),
    );
  }
}

class _LookCard extends StatelessWidget {
  const _LookCard(this.look, {required this.own});
  final Look look;
  final bool own;

  void _delete(BuildContext context) {
    final looks = context.read<LooksController>();
    final at = looks.remove(look);
    showNote(context, '“${look.name}” deleted.',
        action: 'Undo', onAction: () => looks.insert(at, look));
  }

  @override
  Widget build(BuildContext context) {
    final picks = look.stack.picks;
    final shell = context.read<ShellController>();
    return Sheet(
      padding: const EdgeInsets.all(10),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(
            alignment: Alignment.topCenter,
            child: EarThumb(
                portrait: look.portrait,
                stack: look.stack,
                width: 124,
                height: 172),
          ),
          const SizedBox(width: Gap.m),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Padding(
                      padding: const EdgeInsets.only(top: Gap.xs),
                      child: Text(look.name, style: context.type.titleLarge)),
                ),
                if (own)
                  IconAction(Glyph.trash,
                      tooltip: 'Delete ${look.name}',
                      onTap: () => _delete(context)),
              ]),
              const SizedBox(height: 3),
              Text(picks.map((p) => p.piece.name).join(', '),
                  style: context.type.bodySmall),
              const SizedBox(height: Gap.s),
              const Spacer(),
              Text(money(look.stack.total), style: context.type.titleMedium),
              const SizedBox(height: Gap.xs),
              Row(children: [
                Expanded(
                  child: FilledButton(
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(48, 48)),
                      onPressed: () {
                        context.read<StackController>().wearLook(look);
                        shell.go(ShellTab.ear);
                      },
                      child: const FittedBox(child: Text('Try it on'))),
                ),
                const SizedBox(width: Gap.xs),
                IconAction(Glyph.box, tooltip: 'Add ${look.name} to box',
                    onTap: () {
                  context.read<BagController>().addStack(look.stack);
                  showNote(context, '${look.name} added to your box.',
                      action: 'Open box',
                      onAction: () => shell.go(ShellTab.box));
                }),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
