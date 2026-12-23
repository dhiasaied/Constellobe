import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:constellobe/domain/catalog.dart';
import 'package:constellobe/domain/delivery.dart';
import 'package:constellobe/domain/portrait.dart';
import 'package:constellobe/domain/hole.dart';
import 'package:constellobe/domain/look.dart';
import 'package:constellobe/domain/order.dart';
import 'package:constellobe/domain/piece.dart';
import 'package:constellobe/domain/stack.dart';
import 'package:constellobe/state/bag_controller.dart';
import 'package:constellobe/state/looks_controller.dart';
import 'package:constellobe/state/orders_controller.dart';
import 'package:constellobe/state/stack_controller.dart';

import 'support.dart';

Pick pick(String id, [Finish f = Finish.silver]) => Pick(Catalog.find(id)!, f);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every picture the catalogue can ask for exists', () {
    for (final p in Catalog.pieces) {
      for (final f in Finish.values) {
        for (final path in [
          p.pairAsset(f),
          p.soloAsset(f),
          p.spinAsset(f),
          for (final h in p.holes) p.wornAsset(h, f)
        ]) {
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
    }
    for (final part in ['base', 'cushion', 'lid', 'ribbon']) {
      expect(File('assets/box/$part.webp').existsSync(), isTrue);
    }
    expect(Portrait.holes.keys, containsAll(Hole.values));
  });

  test('a stack adds up and survives saving', () {
    final stack = const EarStack()
        .wear(Hole.helix, pick('twin'))
        .wear(Hole.first, pick('plumb', Finish.vermeil));
    expect(stack.total, 56 + 52 + 12);
    expect(stack.pairs, 2);
    expect(EarStack.fromJson(stack.toJson()), stack);
    expect(stack.without(Hole.helix).total, 64);
  });

  test('unknown or misplaced pieces are dropped when loading', () {
    final stack = EarStack.fromJson({
      'helix': 'plumb:silver',
      'upper': 'gone:silver',
      'second': 'rope:platinum',
      'first': 'bead:smoke',
    });
    expect(stack.picks, [pick('bead', Finish.smoke)]);
  });

  test('studio looks are valid', () {
    for (final l in Look.studio) {
      expect(EarStack.fromJson(l.stack.toJson()), l.stack);
    }
  });

  test('stack controller: finish, undo, surprise, restore', () async {
    final store = await openStore();
    final s = StackController(store, random: Random(4));
    s.choose(Catalog.find('twin'));
    s.setFinish(Finish.vermeil);
    expect(s.current, pick('twin', Finish.vermeil));
    s.undo();
    expect(s.current, pick('twin'));
    s.undo();
    expect(s.stack.isEmpty, isTrue);
    expect(s.canUndo, isFalse);
    for (var i = 0; i < 40; i++) {
      s.surprise();
      expect(s.stack.pairs, 4);
      expect(s.stack.picks.map((p) => p.piece.id).toSet().length, 4);
    }
    s.setPortrait(Portrait.noor);
    final again = StackController(store);
    expect(again.stack, s.stack);
    expect(again.portrait, Portrait.noor);
  });

  test('bag merges equal pairs, keeps finishes apart, caps at nine', () async {
    final store = await openStore();
    final bag = BagController(store);
    bag.add(pick('bead'));
    bag.add(pick('bead'));
    bag.add(pick('bead', Finish.vermeil));
    expect(bag.lines.length, 2);
    expect(bag.count, 3);
    expect(bag.subtotal, 34 * 2 + 46);
    expect(bag.untilFree, 6);
    bag.setQuantity(pick('bead'), 50);
    expect(bag.lines.first.quantity, 9);
    expect(bag.shipsFree, isTrue);
    bag.setQuantity(pick('bead'), 0);
    expect(BagController(store).count, 1);
  });

  test('shipping fees and arrival windows', () {
    expect(Shipping.standard.feeFor(119), 6);
    expect(Shipping.standard.feeFor(120), 0);
    expect(Shipping.express.feeFor(500), 14);
    expect(Shipping.standard.window(DateTime(2026, 12, 23)), 'December 26–28');
    expect(Shipping.standard.window(DateTime(2026, 12, 28)),
        'December 31 – January 2');
  });

  test('orders progress with time and survive saving', () async {
    final store = await openStore();
    final orders = OrdersController(store, clock: () => testNow);
    final order = orders.place(
        lines: [BagLine(pick('rope'), 2)],
        shipping: Shipping.standard,
        name: ' Ada ',
        address: 'Quay 1');
    expect(order.total, 124);
    OrderStage at(int h) => order.stageAt(testNow.add(Duration(hours: h)));
    expect(at(0), OrderStage.placed);
    expect(at(5), OrderStage.polishing);
    expect(at(40), OrderStage.shipped);
    expect(at(121), OrderStage.delivered);
    final loaded = OrdersController(store).orders.single;
    expect(loaded.number, order.number);
    expect(loaded.name, 'Ada');
    expect(loaded.total, 124);
  });

  test('a removed look can be put back where it was', () async {
    final looks = LooksController(await openStore());
    final a = looks.save('A', Look.studio[0].stack, Portrait.wren);
    looks.insert(0, Look.studio[1]);
    expect(looks.remove(a), 1);
    looks.insert(1, a);
    expect(looks.looks.map((l) => l.name), ['Harbour', 'A']);
    expect(looks.savedAs(a.stack, Portrait.wren), a);
    expect(looks.savedAs(a.stack, Portrait.noor), isNull);
  });

  test('unreadable storage falls back to an empty start', () async {
    final store = await openStore(
        {'bag': '{oops', 'stack': '[1]', 'orders': '[{"a":1}]', 'looks': '3'});
    expect(BagController(store).isEmpty, isTrue);
    expect(StackController(store).stack.isEmpty, isTrue);
    expect(OrdersController(store).orders, isEmpty);
    expect(LooksController(store).looks, isEmpty);
  });
}
