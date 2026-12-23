import 'package:flutter/material.dart';

import '../../art/icons.dart';

enum ShellTab {
  ear('Ear', Glyph.ear),
  pieces('Pieces', Glyph.hoop),
  looks('Looks', Glyph.heart),
  box('Box', Glyph.box),
  style('Style', Glyph.palette);

  const ShellTab(this.label, this.glyph);
  final String label;
  final Glyph glyph;
}

/// Where the wearer is. Pages open above the tabs while the navigation bar
/// stays in place.
class ShellController extends ChangeNotifier {
  ShellController([this._tab = ShellTab.ear]);
  final pages = GlobalKey<NavigatorState>();
  final notes = GlobalKey<ScaffoldMessengerState>();
  ShellTab _tab;

  ShellTab get tab => _tab;

  void go(ShellTab tab) {
    notes.currentState?.clearSnackBars();
    pages.currentState?.popUntil((r) => r.isFirst);
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  void push(Widget page) =>
      pages.currentState!.push(MaterialPageRoute<void>(builder: (_) => page));

  /// Returns false when there is nowhere left to go back to.
  bool back() {
    final nav = pages.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return true;
    }
    if (_tab == ShellTab.ear) return false;
    go(ShellTab.ear);
    return true;
  }
}
