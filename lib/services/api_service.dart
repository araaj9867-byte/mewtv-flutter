import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media.dart';
import 'anime_service.dart';
import 'mode_store.dart';
import 'tmdb_service.dart';

class ApiService {
  static const embedBase = 'https://goembed.site';

  static Future<HomeData> home() =>
      ModeStore.mode.value == AppMode.anime ? AnimeService.fetchHome() : TmdbService.fetchHome();

  static Future<MediaDetail> detail(String slugOrId) =>
      ModeStore.mode.value == AppMode.anime ? AnimeService.fetchDetail(slugOrId) : TmdbService.fetchDetail(slugOrId);

  static Future<SeasonItem> season(String id, int n) => TmdbService.fetchSeason(id, n);

  static Future<List<MediaItem>> search(String q) =>
      ModeStore.mode.value == AppMode.anime ? AnimeService.search(q) : TmdbService.search(q);

  static String embedUrl({
    required MediaItem item,
    int season = 1,
    int episode = 1,
    String animeServer = 'anixo',
    String track = 'sub',
  }) {
    if (ModeStore.mode.value == AppMode.anime) {
      final host = animeServer == 'vidcloud' ? 'https://vidcloud.sbs' : 'https://anixo.buzz';
      final id = item.anilistId ?? item.id;
      return '$host/embed/ani/$id/$episode?track=$track&autoSkip=1&autoPlay=1&autoNext=1';
    }
    if (item.contentType == 'tv') {
      return '$embedBase/tv/${item.id}/$season/$episode?autoNext=1';
    }
    return '$embedBase/movie/${item.id}';
  }

  static Future<AppVersionInfo> checkVersion() async {
    final uri = Uri.parse('$embedBase/app/version.json?t=${DateTime.now().millisecondsSinceEpoch}');
    final res = await http.get(uri, headers: {'Accept': 'application/json', 'Cache-Control': 'no-cache'}).timeout(const Duration(seconds: 8));
    if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('Version ${res.statusCode}');
    return AppVersionInfo.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}
