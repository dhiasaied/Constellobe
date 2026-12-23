import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../art/icons.dart';
import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/catalog.dart';
import '../../domain/delivery.dart';
import '../../domain/hole.dart';
import '../../domain/piece.dart';
import '../../state/bag_controller.dart';
import '../../state/looks_controller.dart';
import '../../state/stack_controller.dart';
import '../../widgets/common.dart';
import '../../widgets/ear_stage.dart';
import '../../widgets/finish_picker.dart';
import '../../widgets/screen_frame.dart';
import '../looks/save_look_dialog.dart';
import '../shell/shell_controller.dart';
import 'sitter_sheet.dart';

part 'stack_controls.dart';

/// Home: pick a place on the ear, pick a piece, take the whole stack.
class StackScreen extends StatelessWidget {
  const StackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StackController>();
    final stage = ClipRRect(
      borderRadius: lobe(30),
      child: EarStage(
          portrait: s.portrait,
          stack: s.stack,
          active: s.active,
          onHole: (h) {
            HapticFeedback.selectionClick();
            s.select(h);
          }),
    );
    const controls = [
      _HoleRow(),
      SizedBox(height: Gap.m),
      _ActivePiece(),
      SizedBox(height: Gap.s),
      _PieceStrip(),
    ];
    return ScreenFrame(
      title: 'Constellobe',
      bottom: const _TakeBar(),
      child: LayoutBuilder(builder: (context, box) {
        if (box.maxWidth < 640) {
          return ScreenScroll(
              child: Column(children: [
            // The lowest strip of the portrait is only neck.
            ClipRRect(
                borderRadius: lobe(30),
                child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: .92,
                    child: stage)),
            const _Tools(),
            ...controls,
          ]));
        }
        return PageBody(
          maxWidth: 1112,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.l),
            child: Row(children: [
              Expanded(flex: 6, child: Center(child: stage)),
              const SizedBox(width: Gap.xl),
              const Expanded(
                flex: 5,
                child: Center(
                  child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(vertical: Gap.l),
                      child: Column(children: [
                        ...controls,
                        SizedBox(height: Gap.m),
                        _Tools(),
                      ])),
                ),
              ),
            ]),
          ),
        );
      }),
    );
  }
}
