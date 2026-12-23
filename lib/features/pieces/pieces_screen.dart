import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/palette.dart';
import '../../core/theme.dart';
import '../../domain/catalog.dart';
import '../../domain/delivery.dart';
import '../../domain/hole.dart';
import '../../domain/piece.dart';
import '../../widgets/common.dart';
import '../../widgets/finish_picker.dart';
import '../../widgets/gift_box.dart';
import '../../widgets/screen_frame.dart';
import '../shell/shell_controller.dart';
import 'piece_screen.dart';

/// The whole range, by kind and by place on the ear.
class PiecesScreen extends StatefulWidget {
  const PiecesScreen({super.key});

  @override
  State<PiecesScreen> createState() => _PiecesScreenState();
}

class _PiecesScreenState extends State<PiecesScreen> {
  PieceKind? _kind;
  Hole? _hole;
  Finish _finish = Finish.silver;

  @override
  Widget build(BuildContext context) {
    final shown = Catalog.pieces
        .where((p) =>
            (_kind == null || p.kind == _kind) &&
            (_hole == null || p.holes.contains(_hole)))
        .toList();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget pills(List<Widget> items) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Gap.l),
          child: Row(children: [
            for (final w in items)
              Padding(padding: const EdgeInsets.only(right: Gap.s), child: w)
          ]),
        );
    return ScreenFrame(
      title: 'Pieces',
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: PageBody(
            maxWidth: 1112,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: Gap.xs),
              pills([
                ChoicePill(
                    label: 'All',
                    selected: _kind == null,
                    onTap: () => setState(() => _kind = null)),
                for (final k in PieceKind.values)
                  ChoicePill(
                      label: k.label,
                      selected: _kind == k,
                      onTap: () => setState(() => _kind = k)),
              ]),
              const SizedBox(height: Gap.s),
              pills([
                ChoicePill(
                    label: 'Anywhere',
                    selected: _hole == null,
                    onTap: () => setState(() => _hole = null)),
                for (final h in Hole.values)
                  ChoicePill(
                      label: h.label,
                      selected: _hole == h,
                      onTap: () => setState(() => _hole = h)),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                child: Row(children: [
                  Expanded(
                      child: Text(
                          shown.length == 1
                              ? '1 design'
                              : '${shown.length} designs',
                          style: context.type.titleLarge)),
                  FinishPicker(
                      value: _finish,
                      onChanged: (f) => setState(() => _finish = f)),
                ]),
              ),
            ]),
          ),
        ),
        if (shown.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.l),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                  art: const GiftBox(),
                  title: 'Nothing fits there',
                  message: 'No piece of this kind can be worn in that place.',
                  action: 'Show all pieces',
                  onAction: () => setState(() => _kind = _hole = null)),
            ),
          )
        else
          SliverLayoutBuilder(builder: (context, box) {
            final side =
                ((box.crossAxisExtent - 1080) / 2).clamp(16.0, double.infinity);
            return SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 0, side, 28),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: Gap.m,
                    crossAxisSpacing: Gap.m,
                    mainAxisExtent: 156 + 58 * scale),
                itemCount: shown.length,
                itemBuilder: (_, i) => _PieceCard(shown[i], _finish),
              ),
            );
          }),
      ]),
    );
  }
}

class _PieceCard extends StatelessWidget {
  const _PieceCard(this.piece, this.finish);
  final Piece piece;
  final Finish finish;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    return Pressable(
      onTap: () => context
          .read<ShellController>()
          .push(PieceScreen(piece: piece, finish: finish)),
      color: c.card,
      radius: 22,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: ColoredBox(
            color: c.tile,
            child: Padding(
              padding: const EdgeInsets.all(Gap.s),
              child: ExcludeSemantics(
                child: Image.asset(piece.pairAsset(finish),
                    cacheWidth: 460,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(piece.name, style: context.type.titleMedium)),
            Text(money(piece.priceIn(finish)), style: context.type.bodySmall),
          ]),
        ),
      ]),
    );
  }
}
