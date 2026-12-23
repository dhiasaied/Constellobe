import 'package:constellobe/domain/catalog.dart';
import 'package:constellobe/domain/hole.dart';
import 'package:constellobe/domain/portrait.dart';
import 'package:constellobe/features/pieces/piece_screen.dart';
import 'package:constellobe/features/shell/app_shell.dart';
import 'package:constellobe/features/shell/shell_controller.dart';
import 'package:constellobe/features/splash/splash_screen.dart';
import 'package:constellobe/state/bag_controller.dart';
import 'package:constellobe/state/looks_controller.dart';
import 'package:constellobe/state/stack_controller.dart';
import 'package:constellobe/state/theme_controller.dart';
import 'package:constellobe/widgets/ear_stage.dart';
import 'package:constellobe/widgets/spin_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('splash leads to the app', (t) async {
    await pumpApp(t, home: const SplashScreen());
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('build a stack, box it, order it and follow it', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t);
    final button = find.widgetWithText(FilledButton, 'Box the whole stack');
    expect(t.widget<FilledButton>(button).onPressed, isNull);
    expect(find.text('No pieces yet'), findsOneWidget);

    Future<void> wear(String hole, String piece) async {
      await tap(t, label(RegExp('^$hole, ')));
      final tile = label(RegExp('^$piece, '));
      if (tile.evaluate().isEmpty) {
        await t.dragUntilVisible(
            tile,
            find.byWidgetPredicate(
                (w) => w is ListView && w.scrollDirection == Axis.horizontal),
            const Offset(-120, 0));
      }
      await tap(t, tile);
    }

    await wear('Helix', 'Twin Cuffs');
    expect(find.text('\$56.00 a pair, polished silver'), findsOneWidget);
    await wear('First lobe', 'Plumb Drops');
    await wear('Second lobe', 'Rope Hoops');
    await wear('Upper lobe', 'Bead Studs');
    expect(find.text('\$204.00'), findsOneWidget);
    expect(find.text('4 pairs'), findsOneWidget);

    await tap(t, button);
    expect(find.text('Your box'), findsOneWidget);
    expect(find.text('Free shipping unlocked'), findsOneWidget);
    expect(find.text('Arrives December 26–28'), findsOneWidget);
    expect(label('Box, 4 pairs'), findsOneWidget);

    await tap(t, find.byTooltip('One more Twin Cuffs'));
    expect(find.text('\$112.00'), findsOneWidget);
    await tap(t, find.byTooltip('Remove Twin Cuffs'));
    expect(find.byTooltip('Remove Twin Cuffs'), findsNothing);

    await tap(t, find.text('Check out'));
    final place = find.text('Place order');
    await tap(t, place);
    expect(find.text('Enter the city.'), findsOneWidget);
    expect(read<BagController>(t).isEmpty, isFalse);

    Future<void> fill(String field, String value) =>
        t.enterText(find.widgetWithText(TextFormField, field), value);
    await fill('Full name', 'Ada Vale');
    await fill('Phone', '20 123 456');
    await fill('Street and number', '4 Quay Street');
    await fill('Postcode', '1000');
    await fill('City', 'Tunis');
    await tap(t, find.text('Express'));
    await tap(t, place);
    expect(find.text('Your order is in'), findsOneWidget);
    expect(find.textContaining('Pay \$162.00 on delivery'), findsOneWidget);
    expect(label('A closed gift box tied with a ribbon'), findsOneWidget);
    expect(read<BagController>(t).isEmpty, isTrue);

    await tap(t, find.text('Follow the order'));
    expect(find.textContaining('4 Quay Street, 1000 Tunis'), findsOneWidget);
    expect(find.text('We have your order.'), findsOneWidget);
    await tap(t, find.byTooltip('Back'));
    expect(find.text('Nothing in it yet'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('tapping the portrait selects the nearest place', (t) async {
    await pumpApp(t);
    final stage = t.getRect(find.byType(EarStage));
    final s = read<StackController>(t);
    for (final h in Hole.values.reversed) {
      await t.tapAt(stage.topLeft +
          Portrait.holes[h]! * (stage.width / Portrait.size.width));
      await t.pumpAndSettle();
      expect(s.active, h);
    }
    await t.tapAt(stage.centerLeft + const Offset(20, 0));
    expect(s.active, Hole.helix);
  });

  testWidgets('undo, clear, surprise and portrait', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t);
    final s = read<StackController>(t);
    await tap(t, label('Surprise'));
    expect(s.stack.pairs, 4);
    await tap(t, label('Clear'));
    expect(s.stack.isEmpty, isTrue);
    await tap(t, label('Undo'));
    expect(s.stack.pairs, 4);
    await tap(t, label('Portrait'));
    await tap(t, find.text('Short curls'));
    await tap(t, label('Pink hair'));
    await tap(t, label('Umber skin'));
    expect(
        s.portrait, const Portrait(HairStyle.crop, Skin.umber, HairTone.pink));
    await tap(t, find.byTooltip('Close'));
    expect(find.text('Make it look like you'), findsNothing);
    semantics.dispose();
  });

  testWidgets('filter pieces, turn one, add it, try it on', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t);
    await tap(t, nav(ShellTab.pieces));
    await tap(t, find.text('Cuffs'));
    expect(find.text('2 designs'), findsOneWidget);
    expect(find.text('Rope Hoops'), findsNothing);
    await tap(t, find.text('First lobe'));
    await tap(t, find.text('Show all pieces'));
    expect(find.text('13 designs'), findsOneWidget);
    await tap(t, find.text('Tide Cuffs'));
    // The navigation bar stays on inner pages.
    expect(nav(ShellTab.looks), findsOneWidget);

    String view() =>
        t.getSemantics(label(RegExp('can be turned around'))).value;
    final before = view();
    await t.drag(find.byType(SpinViewer), const Offset(120, 0));
    await t.pumpAndSettle();
    expect(view(), isNot(before));

    await tap(t, find.text('Add to box'));
    expect(read<BagController>(t).count, 1);
    await tap(t, label('Helix'));
    expect(read<ShellController>(t).tab, ShellTab.ear);
    expect(find.text('\$44.00 a pair, polished silver'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a note never covers the main button', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t, page: PieceScreen(piece: Catalog.pieces.first));
    final add = find.widgetWithText(FilledButton, 'Add to box');
    await tap(t, add);
    final note = find
        .descendant(of: find.byType(SnackBar), matching: find.byType(Material))
        .first;
    expect(t.getRect(note).overlaps(t.getRect(add)), isFalse);
    await t.tap(add);
    await t.pumpAndSettle();
    expect(read<BagController>(t).count, 2);
    read<StackController>(t).surprise();
    await tap(t, nav(ShellTab.ear));
    expect(find.byType(SnackBar), findsNothing);
    await tap(t, find.text('Box the whole stack'));
    expect(read<BagController>(t).count, 6);
    semantics.dispose();
  });

  testWidgets('save a look, delete it, undo, wear it', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t);
    await tap(t, label('Surprise'));
    final s = read<StackController>(t);
    final made = s.stack;
    await tap(t, label('Save this look'));
    await t.enterText(find.byType(TextField), 'Friday');
    await tap(t, find.text('Save look'));
    expect(label('Remove saved look'), findsOneWidget);
    s.clear();
    // Let the note leave, so the next one is the only one.
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await tap(t, nav(ShellTab.looks));
    await tap(t, find.byTooltip('Delete Friday'));
    expect(read<LooksController>(t).looks, isEmpty);
    await tap(t, find.text('Undo').last);
    expect(find.text('Friday'), findsOneWidget);
    await tap(t, find.text('Try it on').first);
    expect(s.stack, made);
    expect(read<ShellController>(t).tab, ShellTab.ear);
    semantics.dispose();
  });

  testWidgets('recolor the app', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t, tab: ShellTab.style);
    final theme = read<ThemeController>(t);
    await tap(t, label('Lagoon palette'));
    expect(theme.name, 'Lagoon');
    await tap(t, label(RegExp('^Page color')));
    final before = theme.choice.page;
    await tap(t, label('Hue'));
    expect(theme.choice.page, isNot(before));
    expect(theme.name, 'Your own mix');
    await tap(t, find.text('Reset to Petal'));
    expect(theme.name, 'Petal');
    semantics.dispose();
  });

  testWidgets('the back button walks home', (t) async {
    await pumpApp(t);
    final shell = read<ShellController>(t);
    await tap(t, find.byTooltip('Your orders'));
    expect(find.text('No orders yet'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('No orders yet'), findsNothing);
    shell.go(ShellTab.looks);
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(shell.tab, ShellTab.ear);
  });

  testWidgets('an empty box offers a way back', (t) async {
    await pumpApp(t, tab: ShellTab.box);
    await tap(t, find.text('Build a stack'));
    expect(read<ShellController>(t).tab, ShellTab.ear);
  });
}
