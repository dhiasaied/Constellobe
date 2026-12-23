import 'dart:io';

import 'package:constellobe/app.dart';
import 'package:constellobe/data/app_store.dart';
import 'package:constellobe/features/shell/app_shell.dart';
import 'package:constellobe/features/shell/shell_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final testNow = DateTime(2026, 12, 23, 10);

Future<AppStore> openStore([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(
      {for (final e in values.entries) 'constellobe.${e.key}': e.value});
  return AppStore.open();
}

Future<void> loadFonts() async {
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('assets/fonts/$name.ttf').readAsBytesSync());
  final body = FontLoader('AlbertSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    body.addFont(read('AlbertSans-$w'));
  }
  await Future.wait([
    body.load(),
    (FontLoader('YesevaOne')..addFont(read('YesevaOne-Regular'))).load(),
  ]);
}

/// Opens the app on [tab], with [page] on top when given.
Future<void> pumpApp(WidgetTester t,
    {Size size = const Size(390, 844),
    ShellTab tab = ShellTab.ear,
    Widget? page,
    Widget home = const AppShell(),
    Map<String, Object> saved = const {},
    double textScale = 1}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  final shell = ShellController(tab);
  await t.pumpWidget(ConstellobeApp(
      key: UniqueKey(),
      store: await openStore(saved),
      shell: shell,
      clock: () => testNow,
      home: home));
  await t.pumpAndSettle();
  if (page != null) {
    shell.push(page);
    await t.pumpAndSettle();
  }
}

T read<T>(WidgetTester t) => t.element(find.byType(AppShell)).read<T>();

Finder label(Pattern text) => find.bySemanticsLabel(text);

/// A destination in the navigation bar.
Finder nav(ShellTab tab) =>
    label(RegExp('^${tab == ShellTab.box ? 'Box, .*' : tab.label}\$'));
