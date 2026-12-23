import 'package:flutter/material.dart';

import '../art/icons.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../domain/delivery.dart';

/// A pressable surface in the house shape. Everything that can be tapped and
/// is not a plain button is built on it.
class Pressable extends StatefulWidget {
  const Pressable(
      {super.key,
      required this.onTap,
      required this.child,
      this.label,
      this.selected,
      this.color,
      this.border,
      this.radius = 18});
  final VoidCallback? onTap;
  final Widget child;

  /// Replaces the text of [child] for screen readers.
  final String? label;
  final bool? selected;
  final Color? color;
  final Color? border;
  final double radius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
        borderRadius: lobe(widget.radius),
        side: BorderSide(color: widget.border ?? Colors.transparent, width: 2));
    final surface = Semantics(
      button: true,
      enabled: widget.onTap != null,
      selected: widget.selected,
      label: widget.label,
      onTap: widget.onTap,
      excludeSemantics: widget.label != null,
      child: AnimatedScale(
        scale: _down && !reduceMotion(context) ? .96 : 1,
        duration: Motion.quick,
        curve: Curves.easeOut,
        child: Material(
          color: widget.color ?? Colors.transparent,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: (v) => setState(() => _down = v),
              customBorder: shape,
              child: widget.child),
        ),
      ),
    );
    // Without a label of its own, the texts inside are read as one.
    return widget.label == null ? MergeSemantics(child: surface) : surface;
  }
}

/// An icon with a tooltip and a 48 px target.
class IconAction extends StatelessWidget {
  const IconAction(this.glyph,
      {super.key,
      required this.tooltip,
      required this.onTap,
      this.filled = false,
      this.color});
  final Glyph glyph;
  final String tooltip;
  final VoidCallback? onTap;
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      padding: EdgeInsets.zero,
      icon: GlyphIcon(glyph,
          filled: filled, color: onTap == null ? c.line : color ?? c.text),
    );
  }
}

/// One choice out of a few, as a pill in the house shape.
class ChoicePill extends StatelessWidget {
  const ChoicePill(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap,
      this.glyph});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Glyph? glyph;

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final ink = selected ? c.onPrimary : c.text;
    return Pressable(
      onTap: onTap,
      selected: selected,
      radius: 14,
      color: selected ? c.primary : c.card,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46, minWidth: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (glyph != null) ...[
                  GlyphIcon(glyph!, size: 19, color: ink),
                  const SizedBox(width: Gap.s),
                ],
                Text(label,
                    style: context.type.titleSmall!.copyWith(color: ink)),
              ]),
        ),
      ),
    );
  }
}

/// Keeps long lines and forms readable on wide windows.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.maxWidth = 1080});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth), child: child));
}

/// A solid sheet holding one group of content.
class Sheet extends StatelessWidget {
  const Sheet(
      {super.key,
      required this.child,
      this.color,
      this.padding = const EdgeInsets.all(Gap.l)});
  final Widget child;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
      color: color ?? context.palette.card,
      borderRadius: lobe(22),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child));
}

/// Digits roll to the new amount.
class RollingMoney extends StatelessWidget {
  const RollingMoney(this.amount, {super.key, this.style});
  final int amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: amount.toDouble()),
        duration: reduceMotion(context) ? Duration.zero : Motion.slow,
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(money(v.round()),
            maxLines: 1,
            semanticsLabel: money(amount),
            style: style ?? context.type.headlineSmall),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.detail});
  final String text;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.m),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(
              header: true,
              child: Text(text, style: context.type.headlineSmall)),
          if (detail != null) ...[
            const SizedBox(height: Gap.xs),
            Text(detail!, style: context.type.bodySmall),
          ],
        ]),
      );
}

/// What a screen shows when it has nothing yet: a picture and a way forward.
class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.art,
      required this.title,
      required this.message,
      required this.action,
      required this.onAction});
  final Widget art;
  final String title, message, action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => PageBody(
        maxWidth: 420,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.xl),
          child: Column(children: [
            ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260), child: art),
            const SizedBox(height: Gap.l),
            Text(title,
                textAlign: TextAlign.center,
                style: context.type.headlineMedium),
            const SizedBox(height: Gap.s),
            Text(message,
                textAlign: TextAlign.center, style: context.type.bodyMedium),
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: onAction, child: Text(action)),
          ]),
        ),
      );
}

/// Minus, count, plus.
class Stepper3 extends StatelessWidget {
  const Stepper3(
      {super.key,
      required this.value,
      required this.name,
      required this.onLess,
      required this.onMore});
  final int value;
  final String name;
  final VoidCallback? onLess, onMore;

  @override
  Widget build(BuildContext context) => Material(
        color: context.palette.page,
        borderRadius: lobe(14),
        clipBehavior: Clip.antiAlias,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconAction(Glyph.minus, tooltip: 'One less $name', onTap: onLess),
          SizedBox(
              width: 22,
              child: Text('$value',
                  textAlign: TextAlign.center,
                  semanticsLabel: 'Quantity $value',
                  style: context.type.titleSmall)),
          IconAction(Glyph.plus, tooltip: 'One more $name', onTap: onMore),
        ]),
      );
}

void showNote(BuildContext context, String message,
    {String? action, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      // Clear of the button bar, so a note never takes a tap meant for it.
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      duration: const Duration(seconds: 4),
      action: action == null
          ? null
          : SnackBarAction(label: action, onPressed: onAction!),
    ));
}
