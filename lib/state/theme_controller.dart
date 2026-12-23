import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../data/app_store.dart';

enum ColorRole {
  page('Page', 'Behind every screen'),
  backdrop('Backdrop', 'Behind portraits and pieces'),
  ink('Ink', 'Text and main buttons'),
  accent('Accent', 'Selection, counters and ribbon');

  const ColorRole(this.label, this.detail);
  final String label;
  final String detail;
}

class ThemeController extends ChangeNotifier {
  ThemeController(this._store) {
    final saved = _store.read('theme');
    if (saved is Map) {
      final c = [
        for (final role in ColorRole.values) parseHex('${saved[role.name]}')
      ];
      if (!c.contains(null)) {
        _choice = ThemeChoice(c[0]!, c[1]!, c[2]!, c[3]!);
      }
    }
  }

  final AppStore _store;
  ThemeChoice _choice = ThemeChoice.presets.first;

  ThemeChoice get choice => _choice;
  bool get isDefault => _choice == ThemeChoice.presets.first;

  String get name =>
      ThemeChoice.presets.where((p) => p == _choice).firstOrNull?.name ??
      'Your own mix';

  Color of(ColorRole role) => switch (role) {
        ColorRole.page => _choice.page,
        ColorRole.backdrop => _choice.backdrop,
        ColorRole.ink => _choice.ink,
        ColorRole.accent => _choice.accent,
      };

  /// Recolors without saving, so a drag does not write on every move.
  void preview(ColorRole role, Color color) => _show(switch (role) {
        ColorRole.page => _choice.copyWith(page: color),
        ColorRole.backdrop => _choice.copyWith(backdrop: color),
        ColorRole.ink => _choice.copyWith(ink: color),
        ColorRole.accent => _choice.copyWith(accent: color),
      });

  void use(ThemeChoice choice) {
    _show(choice);
    save();
  }

  void save() => _store
      .write('theme', {for (final r in ColorRole.values) r.name: of(r).hex});

  void _show(ThemeChoice choice) {
    if (choice == _choice) return;
    _choice = choice;
    notifyListeners();
  }

  void reset() => use(ThemeChoice.presets.first);
}
