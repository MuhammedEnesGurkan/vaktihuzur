import 'dart:convert';

import 'package:hive_ce/hive.dart';

/// Tiny JSON key-value store on top of a Hive box. Everything persisted
/// (city, settings, alarms, cached times, daily content, favourites) lives here.
class Store {
  Store(this._box);
  final Box<String> _box;

  static Future<Store> open(String name) async => Store(await Hive.openBox<String>(name));

  dynamic read(String key) {
    final s = _box.get(key);
    if (s == null) return null;
    try {
      return jsonDecode(s);
    } catch (_) {
      return null; // corrupt entry -> behave as missing
    }
  }

  Future<void> write(String key, Object? value) => _box.put(key, jsonEncode(value));
  Future<void> remove(String key) => _box.delete(key);
  Iterable<String> get keys => _box.keys.cast<String>();
}
