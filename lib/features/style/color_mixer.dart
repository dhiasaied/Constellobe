import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/palette.dart';
import '../../core/theme.dart';

/// Three strips of solid paint chips and a hex box, kept in step.
class ColorMixer extends StatefulWidget {
  const ColorMixer(
      {super.key,
      required this.color,
      required this.onChanged,
      required this.onDone});
  final Color color;

  /// Called continuously while dragging.
  final ValueChanged<Color> onChanged;

  /// Called once the color has settled.
  final VoidCallback onDone;

  @override
  State<ColorMixer> createState() => _ColorMixerState();
}

class _ColorMixerState extends State<ColorMixer> {
  late HSVColor _hsv = HSVColor.fromColor(widget.color);
  late final _hex = TextEditingController(text: widget.color.hex);
  final _hexFocus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _hexFocus.addListener(() {
      if (!_hexFocus.hasFocus) _submitHex();
    });
  }

  @override
  void didUpdateWidget(ColorMixer old) {
    super.didUpdateWidget(old);
    // Follow palettes, but keep the hue when our own greys lose it.
    if (widget.color.argb32 != _hsv.toColor().argb32) {
      _hsv = HSVColor.fromColor(widget.color);
      _hex.text = widget.color.hex;
      _error = null;
    }
  }

  @override
  void dispose() {
    _hex.dispose();
    _hexFocus.dispose();
    super.dispose();
  }

  void _set(HSVColor hsv) {
    setState(() {
      _hsv = hsv;
      _hex.text = hsv.toColor().hex;
      _error = null;
    });
    widget.onChanged(hsv.toColor());
  }

  void _submitHex() {
    final color = parseHex(_hex.text);
    if (color == null) {
      setState(() => _error = 'Use six digits, like #F0A8B6.');
    } else if (color.argb32 != _hsv.toColor().argb32) {
      _set(HSVColor.fromColor(color));
      widget.onDone();
    } else {
      setState(() => _error = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    String percent(double v) => '${(v * 100).round()}%';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ChipStrip(
          label: 'Hue',
          value: _hsv.hue / 360,
          describe: (v) => '${(v * 360).round()} degrees',
          chips: [
            for (var i = 0; i < 24; i++)
              HSVColor.fromAHSV(1, (i + .5) * 15, .72, .92).toColor()
          ],
          onChanged: (v) => _set(_hsv.withHue(v * 359.9)),
          onDone: widget.onDone),
      ChipStrip(
          label: 'Strength',
          value: _hsv.saturation,
          describe: percent,
          chips: [
            for (var i = 0; i < 12; i++)
              _hsv.withSaturation((i + .5) / 12).toColor()
          ],
          onChanged: (v) => _set(_hsv.withSaturation(v)),
          onDone: widget.onDone),
      ChipStrip(
          label: 'Brightness',
          value: _hsv.value,
          describe: percent,
          chips: [
            for (var i = 0; i < 12; i++) _hsv.withValue((i + .5) / 12).toColor()
          ],
          onChanged: (v) => _set(_hsv.withValue(v)),
          onDone: widget.onDone),
      const SizedBox(height: Gap.m),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 56,
          height: 54,
          decoration: BoxDecoration(
              color: _hsv.toColor(),
              borderRadius: lobe(16),
              border: Border.all(color: context.palette.line, width: 1.4)),
        ),
        const SizedBox(width: Gap.m),
        Expanded(
          child: TextField(
            controller: _hex,
            focusNode: _hexFocus,
            decoration:
                InputDecoration(labelText: 'Hex code', errorText: _error),
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
              LengthLimitingTextInputFormatter(7),
            ],
            onSubmitted: (_) => _submitHex(),
          ),
        ),
      ]),
    ]);
  }
}

/// A slider made of solid chips. The page never steals its drags.
class ChipStrip extends StatelessWidget {
  const ChipStrip(
      {super.key,
      required this.label,
      required this.value,
      required this.describe,
      required this.chips,
      required this.onChanged,
      required this.onDone});
  final String label;
  final double value;
  final String Function(double) describe;
  final List<Color> chips;
  final ValueChanged<double> onChanged;
  final VoidCallback onDone;

  static const _height = 48.0;

  @override
  Widget build(BuildContext context) {
    double step(double by) => (value + by).clamp(0.0, 1.0);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: Gap.s),
      ExcludeSemantics(
        child: Row(children: [
          Expanded(child: Text(label, style: context.type.titleSmall)),
          Text(describe(value), style: context.type.bodySmall),
        ]),
      ),
      Semantics(
        slider: true,
        label: label,
        value: describe(value),
        increasedValue: describe(step(.05)),
        decreasedValue: describe(step(-.05)),
        onIncrease: () {
          onChanged(step(.05));
          onDone();
        },
        onDecrease: () {
          onChanged(step(-.05));
          onDone();
        },
        child: LayoutBuilder(builder: (context, box) {
          void move(Offset p) =>
              onChanged((p.dx / box.maxWidth).clamp(0.0, 1.0));
          return RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(
                _EagerPan.new,
                (r) => r
                  ..onDown = ((d) => move(d.localPosition))
                  ..onUpdate = ((d) => move(d.localPosition))
                  ..onEnd = ((_) => onDone())
                  ..onCancel = onDone,
              ),
            },
            child: CustomPaint(
                size: Size(box.maxWidth, _height),
                painter: _ChipPainter(
                    value, chips, context.palette.text, context.palette.card)),
          );
        }),
      ),
    ]);
  }
}

/// Wins the gesture on touch, so the surrounding page never steals the drag.
class _EagerPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _ChipPainter extends CustomPainter {
  _ChipPainter(this.value, this.chips, this.ring, this.gap);
  final double value;
  final List<Color> chips;
  final Color ring, gap;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / chips.length;
    final at = (value * chips.length).floor().clamp(0, chips.length - 1);
    for (final (i, color) in chips.indexed) {
      if (i == at) continue;
      canvas.drawRRect(lobe(6).toRRect(Rect.fromLTWH(i * w + 1, 11, w - 2, 26)),
          Paint()..color = color);
    }
    final chosen = Rect.fromCenter(
        center: Offset((at + .5) * w, size.height / 2),
        width: w.clamp(20, 40),
        height: 44);
    canvas
      ..drawRRect(lobe(10).toRRect(chosen), Paint()..color = ring)
      ..drawRRect(lobe(8).toRRect(chosen.deflate(2.4)), Paint()..color = gap)
      ..drawRRect(
          lobe(7).toRRect(chosen.deflate(4.4)), Paint()..color = chips[at]);
  }

  @override
  bool shouldRepaint(_ChipPainter old) => true;
}
