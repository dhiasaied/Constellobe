import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/hole.dart';
import '../../domain/piece.dart';
import '../../domain/stack.dart';
import '../../state/bag_controller.dart';
import '../../state/stack_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/finish_picker.dart';
import '../../widgets/screen_frame.dart';
import '../../widgets/spin_viewer.dart';
import '../shell/shell_controller.dart';

/// One design, up close.
class PieceScreen extends StatefulWidget {
  const PieceScreen(
      {super.key, required this.piece, this.finish = Finish.silver});
  final Piece piece;
  final Finish finish;

  @override
  State<PieceScreen> createState() => _PieceScreenState();
}

class _PieceScreenState extends State<PieceScreen> {
  late Finish _finish = widget.finish;

  void _tryOn(Hole hole) {
    context.read<StackController>().tryOn(hole, Pick(widget.piece, _finish));
    context.read<ShellController>().go(ShellTab.ear);
  }

  void _add() {
    HapticFeedback.mediumImpact();
    context.read<BagController>().add(Pick(widget.piece, _finish));
    final shell = context.read<ShellController>();
    showNote(context, '${widget.piece.name} added to your box.',
        action: 'Open box', onAction: () => shell.go(ShellTab.box));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.piece;
    final c = context.palette;
    Widget fact(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
                width: 84, child: Text(label, style: context.type.bodySmall)),
            Expanded(child: Text(value, style: context.type.titleSmall)),
          ]),
        );
    final viewer = ClipRRect(
        borderRadius: lobe(30), child: SpinViewer(piece: p, finish: _finish));
    final details =
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(p.name, style: context.type.displaySmall),
      const SizedBox(height: Gap.s),
      Text(p.story, style: context.type.bodyLarge),
      const SizedBox(height: Gap.l),
      Sheet(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(children: [
          Expanded(child: Text(_finish.label, style: context.type.titleMedium)),
          FinishPicker(
              value: _finish, onChanged: (f) => setState(() => _finish = f)),
        ]),
      ),
      const SectionTitle('Try it on', detail: 'Pick a place on the ear.'),
      Wrap(spacing: Gap.s, runSpacing: Gap.s, children: [
        for (final h in Hole.values)
          if (p.holes.contains(h))
            ChoicePill(label: h.label, selected: false, onTap: () => _tryOn(h)),
      ]),
      const SectionTitle('Details'),
      Sheet(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(children: [
          fact('Material', _finish.detail),
          Divider(color: c.line),
          fact('Size', p.size),
          Divider(color: c.line),
          fact('Closure', p.closure),
          Divider(color: c.line),
          fact('Sold as', 'A pair'),
        ]),
      ),
    ]);
    return ScreenFrame(
      title: p.kind.label,
      bottom: Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RollingMoney(p.priceIn(_finish))),
                Text('A pair', style: context.type.bodySmall),
              ]),
        ),
        const SizedBox(width: Gap.m),
        FilledButton(onPressed: _add, child: const Text('Add to box')),
      ]),
      child: LayoutBuilder(
        builder: (_, box) => box.maxWidth < 640
            ? ScreenScroll(
                child: Column(children: [
                AspectRatio(aspectRatio: 1.12, child: viewer),
                const SizedBox(height: Gap.xl),
                details,
              ]))
            : PageBody(
                maxWidth: 1112,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                  child: Row(children: [
                    Expanded(
                        child: Center(
                            child: AspectRatio(aspectRatio: 1, child: viewer))),
                    const SizedBox(width: Gap.xl),
                    Expanded(
                        child: SingleChildScrollView(
                            padding:
                                const EdgeInsets.symmetric(vertical: Gap.l),
                            child: details)),
                  ]),
                ),
              ),
      ),
    );
  }
}
