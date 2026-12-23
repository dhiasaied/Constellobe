import 'dart:io';
import 'dart:math';

import 'package:constellobe/core/palette.dart';
import 'package:constellobe/state/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void _check(ThemeChoice choice) {
  final c = Palette.from(choice);
  final why = '${choice.name} ${choice.page.hex} ${choice.backdrop.hex} '
      '${choice.ink.hex} ${choice.accent.hex}';
  for (final layer in [c.page, c.card]) {
    expect(contrast(c.text, layer), greaterThanOrEqualTo(4.5), reason: why);
    expect(contrast(c.textSoft, layer), greaterThanOrEqualTo(4.5), reason: why);
    expect(contrast(c.primary, layer), greaterThanOrEqualTo(3), reason: why);
    expect(contrast(c.accent, layer), greaterThanOrEqualTo(3), reason: why);
  }
  expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5),
      reason: why);
  expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5),
      reason: why);
  expect(contrast(c.onBackdrop, c.backdrop), greaterThanOrEqualTo(4.5),
      reason: why);
  expect(contrast(c.text, c.tile), greaterThanOrEqualTo(4.5), reason: why);
}

void main() {
  test('every palette is legible', () => ThemeChoice.presets.forEach(_check));

  test('any mix stays legible', () {
    final r = Random(7);
    Color any() => Color(0xFF000000 | r.nextInt(0x1000000));
    for (var i = 0; i < 1500; i++) {
      _check(ThemeChoice(any(), any(), any(), any()));
    }
  });

  test('palettes have distinct names and colors', () {
    expect(ThemeChoice.presets.map((p) => p.name).toSet().length, 8);
    expect(ThemeChoice.presets.toSet().length, 8);
  });

  test('a mix is remembered and can be reset', () async {
    final store = await openStore();
    ThemeController(store)
      ..use(ThemeChoice.presets[1])
      ..preview(ColorRole.accent, const Color(0xFF123456))
      ..save();
    final again = ThemeController(store);
    expect(again.of(ColorRole.accent).hex, '#123456');
    expect(again.name, 'Your own mix');
    again.reset();
    expect(again.name, 'Petal');
  });

  test('hex codes', () {
    expect(parseHex('#0E3A30')!.hex, '#0E3A30');
    expect(parseHex('0e3a30')!.hex, '#0E3A30');
    expect(parseHex('#12'), isNull);
  });

  test('the interface uses solid colors only', () {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is File) {
        expect(f.readAsStringSync(), isNot(contains('Gradient')),
            reason: f.path);
      }
    }
  });
}
