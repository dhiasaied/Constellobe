// Renders the screens, and the app icon, to build/screens for a visual check.
// Run with: flutter test tool/screens_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:constellobe/art/brand_mark.dart';
import 'package:constellobe/core/palette.dart';
import 'package:constellobe/domain/catalog.dart';
import 'package:constellobe/domain/look.dart';
import 'package:constellobe/domain/order.dart';
import 'package:constellobe/domain/piece.dart';
import 'package:constellobe/features/checkout/checkout_screen.dart';
import 'package:constellobe/features/checkout/confirmation_screen.dart';
import 'package:constellobe/features/orders/orders_screen.dart';
import 'package:constellobe/features/pieces/piece_screen.dart';
import 'package:constellobe/features/shell/shell_controller.dart';
import 'package:constellobe/state/orders_controller.dart';
import 'package:constellobe/state/stack_controller.dart';
import 'package:constellobe/state/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support.dart';

const _bag =
    '[{"pick":"twin:silver","quantity":1},{"pick":"bead:vermeil","quantity":1},{"pick":"rope:silver","quantity":2},{"pick":"plumb:silver","quantity":1}]';
const _saved = {
  'bag': _bag,
  'orders':
      '[{"number":"CL-482913","placedAt":"2026-12-21T09:00:00","lines":$_bag,"shipping":"standard","name":"Ada","address":"4 Quay Street, 1000 Tunis"}]',
};

Future<void> _shot(WidgetTester t, String name) async {
  // Image decoding needs real time.
  for (var i = 0; i < 2; i++) {
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate().toList()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pumpAndSettle();
  }
  await t.runAsync(() async {
    final layer = t.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = t.view.physicalSize;
    final image = await layer.toImage(Offset.zero & size,
        pixelRatio: size.width > 700 ? 1 : 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('build/screens')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadFonts);

  testWidgets('tabs', (t) async {
    await pumpApp(t, saved: _saved);
    final shell = read<ShellController>(t);
    await _shot(t, 'ear-empty');
    read<StackController>(t).wearLook(Look.studio[0]);
    for (final tab in ShellTab.values) {
      shell.go(tab);
      await t.pumpAndSettle();
      await _shot(t, tab.name);
    }
  });

  testWidgets('pages', (t) async {
    await pumpApp(t, saved: _saved);
    final shell = read<ShellController>(t);
    final order =
        Order.fromJson(read<OrdersController>(t).orders.first.toJson())!;
    for (final (name, page) in [
      ('piece', PieceScreen(piece: Catalog.find('rope')!)),
      ('checkout', const CheckoutScreen()),
      ('confirmation', ConfirmationScreen(order: order)),
      ('orders', const OrdersScreen()),
    ]) {
      shell.push(page);
      await t.pumpAndSettle();
      await _shot(t, name);
    }
    shell.go(ShellTab.ear);
    await t.pumpAndSettle();
    await t.tap(find.text('Portrait'));
    await t.pumpAndSettle();
    await _shot(t, 'portrait');
  });

  testWidgets('palettes', (t) async {
    await pumpApp(t, saved: _saved);
    for (final (i, look, name) in [
      (1, 1, 'lagoon'),
      (2, 2, 'citron'),
      (6, 3, 'nightjar'),
    ]) {
      read<ThemeController>(t).use(ThemeChoice.presets[i]);
      read<StackController>(t).wearLook(Look.studio[look]);
      await t.pumpAndSettle();
      await _shot(t, 'ear-$name');
    }
  });

  testWidgets('wide', (t) async {
    await pumpApp(t, size: const Size(1280, 800), saved: _saved);
    read<StackController>(t).wearLook(Look.studio[2]);
    await t.pumpAndSettle();
    await _shot(t, 'wide-ear');
    read<ShellController>(t).push(
        PieceScreen(piece: Catalog.find('star')!, finish: Finish.vermeil));
    await t.pumpAndSettle();
    await _shot(t, 'wide-piece');
  });

  testWidgets('icon', (t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(512, 512);
    addTearDown(t.view.reset);
    const c = ThemeChoice(Color(0xFFFAE9EB), Color(0xFFF0A8B6),
        Color(0xFF0E3A30), Color(0xFFD23A1E));
    await t.pumpWidget(ColoredBox(
        color: c.backdrop,
        child: Center(child: BrandMark(size: 350, ear: c.ink, stars: c.page))));
    await _shot(t, 'icon');
  });
}
