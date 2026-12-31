import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media.dart';

class LibraryStore {
  static const _watchlistKey = 'mewtv_watchlist_v1';
  static const _historyKey = 'mewtv_history_v1';

  static final ValueNotifier<List<MediaItem>> watchlist = ValueNotifier([]);
  static final ValueNotifier<List<MediaItem>> history = ValueNotifier([]);

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wl = prefs.getString(_watchlistKey);
      if (wl != null) {
        final list = (jsonDecode(wl) as List).map((e) => MediaItem.fromJson(e as Map<String, dynamic>)).toList();
        watchlist.value = list;
      }
      final hs = prefs.getString(_historyKey);
      if (hs != null) {
        final list = (jsonDecode(hs) as List).map((e) => MediaItem.fromJson(e as Map<String, dynamic>)).toList();
        history.value = list;
      }
    } catch (_) {}
  }

  static bool isSaved(String id) => watchlist.value.any((e) => e.id == id);

  static Future<void> toggleWatchlist(MediaItem item) async {
    final next = [...watchlist.value];
    final idx = next.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      next.removeAt(idx);
    } else {
      next.insert(0, item);
    }
    watchlist.value = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_watchlistKey, jsonEncode(next.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  static Future<void> recordWatch(MediaItem item) async {
    final next = [item, ...history.value.where((e) => e.id != item.id)].take(30).toList();
    history.value = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_historyKey, jsonEncode(next.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }
}
