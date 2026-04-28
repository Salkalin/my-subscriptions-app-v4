import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_subscriptions_app/data/models/app_models.dart';

class LocalStorageService {
  static const _snapshotKey = 'my_subscriptions_snapshot_v1';

  Future<AppSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_snapshotKey);
    if (raw == null || raw.isEmpty) return AppSnapshot.empty();

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return AppSnapshot.fromJson(json);
    } catch (_) {
      return AppSnapshot.empty();
    }
  }

  Future<void> save(AppSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_snapshotKey, jsonEncode(snapshot.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_snapshotKey);
  }
}
