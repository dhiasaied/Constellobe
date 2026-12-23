import 'package:constellobe/domain/catalog.dart';
import 'package:constellobe/domain/order.dart';
import 'package:constellobe/features/checkout/checkout_screen.dart';
import 'package:constellobe/features/checkout/confirmation_screen.dart';
import 'package:constellobe/features/orders/orders_screen.dart';
import 'package:constellobe/features/pieces/piece_screen.dart';
import 'package:constellobe/features/shell/shell_controller.dart';
import 'package:constellobe/state/orders_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _saved = {
  'stack':
      '{"stack":{"helix":"twin:silver","upper":"star:vermeil","second":"beaded:silver","first":"pearl:smoke"},"portrait":{"style":"bun","skin":"cocoa","hair":"black"},"finish":"silver"}',
  'bag':
      '[{"pick":"twin:silver","quantity":2},{"pick":"star:vermeil","quantity":9}]',
  'looks':
      '[{"id":"1","name":"Saturday in the old town","portrait":{},"stack":{"helix":"twin:silver","upper":"star:vermeil","second":"beaded:silver","first":"pearl:smoke"}}]',
  'orders':
      '[{"number":"CL-100001","placedAt":"2026-12-22T09:00:00","lines":[{"pick":"rope:silver","quantity":2}],"shipping":"standard","name":"Ada","address":"4 Quay Street, 1000 Tunis"}]',
};

/// An overflow anywhere fails these tests by itself.
void main() {
  setUpAll(loadFonts);
  const sizes = {
    'small phone': Size(320, 568),
    'phone': Size(390, 844),
    'landscape': Size(844, 390),
    'tablet': Size(820, 1180),
    'desktop': Size(1440, 900),
  };
  for (final s in sizes.entries) {
    for (final scale in [1.0, 1.4]) {
      testWidgets('${s.key} at text size $scale', (t) async {
        final semantics = t.ensureSemantics();
        for (final saved in [_saved, const <String, Object>{}]) {
          await pumpApp(t, size: s.value, saved: saved, textScale: scale);
          final shell = read<ShellController>(t);
          for (final tab in ShellTab.values) {
            shell.go(tab);
            await t.pumpAndSettle();
          }
          final order = Order.fromJson({
            ...read<OrdersController>(t).orders.firstOrNull?.toJson() ??
                {
                  'number': 'CL-1',
                  'placedAt': '2026-12-22T09:00:00',
                  'lines': [
                    {'pick': 'rope:silver', 'quantity': 1}
                  ],
                }
          })!;
          for (final page in <Widget>[
            PieceScreen(piece: Catalog.pieces.first),
            const CheckoutScreen(),
            ConfirmationScreen(order: order),
            const OrdersScreen(),
          ]) {
            shell.push(page);
            await t.pumpAndSettle();
          }
          shell.go(ShellTab.ear);
          await t.pumpAndSettle();
          final portrait = label('Portrait');
          await t.ensureVisible(portrait);
          await t.tap(portrait);
          await t.pumpAndSettle();
          expect(find.text('Make it look like you'), findsOneWidget);
        }
        semantics.dispose();
      });
    }
  }

  testWidgets('touch targets are at least 44 px', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t, saved: _saved);
    for (final tab in ShellTab.values) {
      read<ShellController>(t).go(tab);
      await t.pumpAndSettle();
      await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });
}
