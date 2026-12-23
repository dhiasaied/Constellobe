part of 'stack_screen.dart';

/// Undo, clear, surprise, sitter and save, in one labelled row.
class _Tools extends StatelessWidget {
  const _Tools();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StackController>();
    final looks = context.watch<LooksController>();
    final saved = looks.savedAs(s.stack, s.portrait);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xs),
      child: Row(children: [
        _Tool(Glyph.undo, 'Undo', s.canUndo ? s.undo : null),
        _Tool(Glyph.trash, 'Clear', s.stack.isEmpty ? null : s.clear),
        _Tool(Glyph.shuffle, 'Surprise', () {
          HapticFeedback.lightImpact();
          s.surprise();
        }),
        _Tool(Glyph.person, 'Portrait', () => showSitterSheet(context)),
        _Tool(
            Glyph.heart,
            saved == null ? 'Save' : 'Saved',
            s.stack.isEmpty
                ? null
                : saved == null
                    ? () => saveLook(context, s.stack, s.portrait)
                    : () => looks.remove(saved),
            filled: saved != null,
            label: saved == null ? 'Save this look' : 'Remove saved look'),
      ]),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool(this.glyph, this.text, this.onTap,
      {this.filled = false, this.label});
  final Glyph glyph;
  final String text;
  final VoidCallback? onTap;
  final bool filled;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final ink = onTap == null
        ? Color.lerp(c.page, c.text, .42)!
        : filled
            ? c.accent
            : c.text;
    return Expanded(
      child: Pressable(
        onTap: onTap,
        label: label ?? text,
        radius: 14,
        child: SizedBox(
          height: 50,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            GlyphIcon(glyph, size: 22, color: ink, filled: filled),
            const SizedBox(height: 3),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(text,
                    maxLines: 1,
                    style: context.type.labelSmall!.copyWith(
                        color: onTap == null ? ink : c.text, height: 1.1))),
          ]),
        ),
      ),
    );
  }
}

class _HoleRow extends StatelessWidget {
  const _HoleRow();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StackController>();
    final c = context.palette;
    return Row(children: [
      for (final h in Hole.values) ...[
        if (h != Hole.values.first) const SizedBox(width: Gap.s),
        Expanded(
          child: Pressable(
            onTap: () {
              HapticFeedback.selectionClick();
              s.select(h);
            },
            selected: h == s.active,
            label: '${h.label}, ${s.stack[h]?.piece.name ?? 'empty'}',
            color: h == s.active ? c.primary : c.card,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 9),
              child: Column(children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration:
                      BoxDecoration(color: c.tile, shape: BoxShape.circle),
                  child: AnimatedSwitcher(
                    duration: Motion.quick,
                    child: s.stack[h] == null
                        ? GlyphIcon(Glyph.plus,
                            key: const ValueKey('empty'),
                            size: 18,
                            color: c.text)
                        : Image.asset(
                            s.stack[h]!.piece.soloAsset(s.stack[h]!.finish),
                            key: ValueKey(s.stack[h]!.key),
                            width: 34,
                            height: 34,
                            cacheWidth: 140,
                            filterQuality: FilterQuality.medium),
                  ),
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(h.label,
                      maxLines: 1,
                      style: context.type.labelSmall!.copyWith(
                          color: h == s.active ? c.onPrimary : c.text)),
                ),
              ]),
            ),
          ),
        ),
      ],
    ]);
  }
}

class _ActivePiece extends StatelessWidget {
  const _ActivePiece();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StackController>();
    final pick = s.current;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(pick?.piece.name ?? 'Choose a piece',
              style: context.type.titleLarge),
          Text(
              pick == null
                  ? 'for the ${s.active.label.toLowerCase()}'
                  : '${money(pick.price)} a pair, ${pick.finish.label.toLowerCase()}',
              style: context.type.bodySmall),
        ]),
      ),
      const SizedBox(width: Gap.s),
      FinishPicker(value: s.finish, onChanged: s.setFinish),
    ]);
  }
}

class _PieceStrip extends StatelessWidget {
  const _PieceStrip();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StackController>();
    final options = Catalog.forHole(s.active);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 96 + 42 * scale,
      child: ListView.separated(
        key: PageStorageKey(s.active),
        scrollDirection: Axis.horizontal,
        // On phones the strip runs to the edge of the screen.
        clipBehavior:
            MediaQuery.sizeOf(context).width < 640 ? Clip.none : Clip.hardEdge,
        itemCount: options.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: Gap.s),
        itemBuilder: (_, i) => i == 0
            ? _PieceTile(
                selected: s.current == null, onTap: () => s.choose(null))
            : _PieceTile(
                piece: options[i - 1],
                finish: s.finish,
                selected: s.current?.piece == options[i - 1],
                onTap: () => s.choose(options[i - 1])),
      ),
    );
  }
}

class _PieceTile extends StatelessWidget {
  const _PieceTile(
      {this.piece,
      this.finish = Finish.silver,
      required this.selected,
      required this.onTap});

  /// Null leaves the place empty.
  final Piece? piece;
  final Finish finish;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final p = piece;
    return SizedBox(
      width: 112,
      child: Pressable(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        selected: selected,
        label: p == null
            ? 'Leave empty'
            : '${p.name}, ${money(p.priceIn(finish))}',
        color: c.card,
        border: selected ? c.accent : null,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ColoredBox(
              color: c.tile,
              child: p == null
                  ? Center(
                      child: GlyphIcon(Glyph.slash, size: 26, color: c.text))
                  : Padding(
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(p.pairAsset(finish),
                          cacheWidth: 280,
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.medium)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 5, 7, 7),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(p?.name ?? 'Leave empty',
                      maxLines: 1, style: context.type.labelSmall)),
              Text(p == null ? 'Nothing here' : money(p.priceIn(finish)),
                  maxLines: 1,
                  style: context.type.labelSmall!.copyWith(
                      color: c.textSoft, fontWeight: FontWeight.w500)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The running total and the one button that takes everything.
class _TakeBar extends StatelessWidget {
  const _TakeBar();

  @override
  Widget build(BuildContext context) {
    final stack = context.select<StackController, _Totals>(
        (s) => (total: s.stack.total, pairs: s.stack.pairs));
    return Row(children: [
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                  fit: BoxFit.scaleDown, child: RollingMoney(stack.total)),
              Text(pairs(stack.pairs),
                  maxLines: 1, style: context.type.bodySmall),
            ]),
      ),
      const SizedBox(width: Gap.m),
      FilledButton(
        onPressed: stack.pairs == 0
            ? null
            : () {
                HapticFeedback.mediumImpact();
                context
                    .read<BagController>()
                    .addStack(context.read<StackController>().stack);
                context.read<ShellController>().go(ShellTab.box);
              },
        child: const Text('Box the whole stack'),
      ),
    ]);
  }
}

typedef _Totals = ({int total, int pairs});
