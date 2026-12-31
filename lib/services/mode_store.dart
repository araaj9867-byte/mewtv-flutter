import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppMode { movies, anime }

class ModeStore {
  static const _key = 'mewtv_app_mode';
  static final ValueNotifier<AppMode> mode = ValueNotifier(AppMode.movies);

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (saved == 'anime') mode.value = AppMode.anime;
    } catch (_) {}
  }

  static Future<void> setMode(AppMode next) async {
    if (mode.value == next) return;
    mode.value = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, next == AppMode.anime ? 'anime' : 'movies');
    } catch (_) {}
  }
}
