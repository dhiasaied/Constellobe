import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app remembers, kept on the device as small JSON documents.
class AppStore {
  AppStore(this._prefs);
  final SharedPreferences _prefs;

  static Future<AppStore> open() async =>
      AppStore(await SharedPreferences.getInstance());

  /// Returns null when the entry is missing or unreadable.
  Object? read(String key) {
    final raw = _prefs.getString('constellobe.$key');
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  void write(String key, Object value) =>
      _prefs.setString('constellobe.$key', jsonEncode(value));

  List<T> readList<T>(String key, T? Function(Object?) parse) {
    final raw = read(key);
    return [
      if (raw is List)
        for (final item in raw)
          if (parse(item) case final value?) value
    ];
  }
}
