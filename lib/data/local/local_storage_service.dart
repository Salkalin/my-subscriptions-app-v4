import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_subscriptions_app/data/models/app_models.dart';

class LocalStorageService {
  static const _snapshotKey = 'my_subscriptions_snapshot_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<AppSnapshot> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(_snapshotKey);

    if (raw == null || raw.isEmpty) {
      return AppSnapshot.empty();
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map<String, dynamic>) {
        return AppSnapshot.empty();
      }

      return AppSnapshot.fromJson(decoded);
    } catch (_) {
      return AppSnapshot.empty();
    }
  }

  Future<void> save(AppSnapshot snapshot) async {
    final prefs = await _instance;
    final jsonString = jsonEncode(snapshot.toJson());

    await prefs.setString(_snapshotKey, jsonString);
  }

  Future<void> clear() async {
    final prefs = await _instance;
    await prefs.remove(_snapshotKey);
  }
}