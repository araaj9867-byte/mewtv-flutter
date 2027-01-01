import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media.dart';

class AnimeService {
  static const _mewtv = 'https://mewtv.cc';
  static const _anilist = 'https://graphql.anilist.co';

  static Future<Map<String, dynamic>> _get(String path) async {
    final res = await http.get(Uri.parse('$_mewtv$path'), headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 15));
    if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('Anime API ${res.statusCode}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> _gql(String query, [Map<String, dynamic> vars = const {}]) async {
    final res = await http
        .post(
          Uri.parse(_anilist),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'query': query, 'variables': vars}),
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('AniList ${res.statusCode}');
    return (jsonDecode(res.body) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
  }

  static Future<HomeData> fetchHome() async {
    final d = await _get('/api/app/home');
    final hero = ((d['hero'] as List?) ?? const []).whereType<Map<String, dynamic>>().map(MediaItem.fromJson).toList();
    final trending = ((d['trending'] as List?) ?? const []).whereType<Map<String, dynamic>>().map(MediaItem.fromJson).toList();
    final rows = ((d['rows'] as List?) ?? const []).whereType<Map<String, dynamic>>().map((r) {
      final items = ((r['items'] as List?) ?? const []).whereType<Map<String, dynamic>>().map(MediaItem.fromJson).toList();
      return HomeRow(
        key: '${r['key'] ?? r['title']}',
        title: '${r['title'] ?? ''}',
        subtitle: '${r['subtitle'] ?? ''}',
        landscape: r['layout'] == 'landscape',
        items: items,
      );
    }).toList();
    return HomeData(hero: hero, trending: trending, rows: rows);
  }

  static Future<MediaDetail> fetchDetail(String slugOrId) async {
    final d = await _get('/api/app/detail/${Uri.encodeComponent(slugOrId)}');
    final raw = (d['media'] as Map<String, dynamic>?) ?? const {};
    final item = MediaItem.fromJson(raw);

    final cast = ((raw['cast'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((c) => CastMember(
              name: '${c['name'] ?? ''}',
              character: '${c['character'] ?? ''}',
              profileUrl: c['profileUrl'] as String?,
            ))
        .toList();

    final similar = ((raw['similar'] as List?) ?? const []).whereType<Map<String, dynamic>>().map(MediaItem.fromJson).toList();
    SeasonItem? season;
    if (d['season'] is Map<String, dynamic>) {
      final s = d['season'] as Map<String, dynamic>;
      final eps = ((s['episodes'] as List?) ?? const []).whereType<Map<String, dynamic>>().map((e) {
        final n = (e['episodeNumber'] as num?)?.toInt() ?? 1;
        return EpisodeItem(
          id: '${e['id'] ?? n}',
          episodeNumber: n,
          seasonNumber: (e['seasonNumber'] as num?)?.toInt() ?? 1,
          name: '${e['name'] ?? 'Episode $n'}',
          overview: '${e['overview'] ?? ''}',
          stillUrl: e['stillUrl'] as String?,
        );
      }).toList();
      season = SeasonItem(
        seasonNumber: (s['seasonNumber'] as num?)?.toInt() ?? 1,
        name: '${s['name'] ?? 'Episodes'}',
        episodeCount: (s['episodeCount'] as num?)?.toInt() ?? eps.length,
        episodes: eps,
      );
    }

    return MediaDetail(
      item: item,
      runtimeMinutes: (raw['runtimeMinutes'] as num?)?.toInt(),
      studios: ((raw['studios'] as List?) ?? const []).map((e) => '$e').toList(),
      cast: cast,
      similar: similar,
      firstSeason: season,
    );
  }

  static Future<List<MediaItem>> search(String q) async {
    final d = await _get('/api/metadata/search?q=${Uri.encodeComponent(q.trim())}');
    return ((d['results'] as List?) ?? const []).whereType<Map<String, dynamic>>().map(MediaItem.fromJson).toList();
  }

  static MediaItem _mapAl(Map<String, dynamic> m) {
    final t = (m['title'] as Map?) ?? const {};
    final cover = (m['coverImage'] as Map?) ?? const {};
    final isManga = m['type'] == 'MANGA';
    return MediaItem(
      id: '${m['id']}',
      slug: '${m['id']}',
      title: '${t['english'] ?? t['romaji'] ?? t['native'] ?? 'Untitled'}',
      posterUrl: (cover['extraLarge'] ?? cover['large']) as String?,
      backdropUrl: m['bannerImage'] as String?,
      contentType: isManga ? 'manga' : (m['format'] == 'MOVIE' ? 'movie' : 'tv'),
      releaseYear: ((m['startDate'] as Map?)?['year'] as num?)?.toInt(),
      rating: ((m['averageScore'] as num?)?.toDouble() ?? 0) / 10.0,
      genres: ((m['genres'] as List?) ?? const []).map((e) => '$e').toList(),
      format: m['format'] as String?,
      anilistId: (m['id'] as num?)?.toInt(),
      episodes: (m['episodes'] as num?)?.toInt(),
    );
  }

  static const _mediaFields = 'id type format episodes chapters startDate { year } averageScore genres bannerImage coverImage { extraLarge large } title { romaji english native }';

  static Future<Map<String, List<MediaItem>>> fetchMangaHub() async {
    final d = await _gql('''query {
      trending: Page(perPage: 20) { media(type: MANGA, sort: TRENDING_DESC, isAdult: false) { $_mediaFields } }
      popular: Page(perPage: 20) { media(type: MANGA, sort: POPULARITY_DESC, isAdult: false) { $_mediaFields } }
      manhwa: Page(perPage: 20) { media(type: MANGA, countryOfOrigin: "KR", sort: POPULARITY_DESC, isAdult: false) { $_mediaFields } }
      top: Page(perPage: 20) { media(type: MANGA, sort: SCORE_DESC, isAdult: false) { $_mediaFields } }
    }''');
    List<MediaItem> pick(String k) => (((d[k] as Map)['media']) as List).whereType<Map<String, dynamic>>().map(_mapAl).toList();
    return {
      'trending': pick('trending'),
      'popular': pick('popular'),
      'manhwa': pick('manhwa'),
      'top': pick('top'),
    };
  }

  static Future<Map<String, dynamic>> fetchMangaDetail(int id) async {
    final d = await _gql(
      '''query (\$id: Int) {
        Media(id: \$id, type: MANGA) {
          $_mediaFields
          description(asHtml: false)
          volumes
          status
          recommendations(perPage: 10, sort: RATING_DESC) {
            nodes { mediaRecommendation { $_mediaFields } }
          }
        }
      }''',
      {'id': id},
    );
    return (d['Media'] as Map<String, dynamic>?) ?? const {};
  }

  static Future<List<AiringItem>> fetchAiring(int fromSec, int toSec) async {
    final d = await _gql(
      '''query (\$from: Int, \$to: Int) {
        Page(page: 1, perPage: 50) {
          airingSchedules(airingAt_greater: \$from, airingAt_lesser: \$to, sort: TIME) {
            id airingAt episode media { $_mediaFields isAdult }
          }
        }
      }''',
      {'from': fromSec, 'to': toSec},
    );
    final list = ((d['Page'] as Map)['airingSchedules'] as List).whereType<Map<String, dynamic>>();
    return list
        .where((a) => (a['media'] as Map?)?['isAdult'] != true)
        .map((a) => AiringItem(
              id: '${a['id']}',
              airingAt: (a['airingAt'] as num).toInt(),
              episode: (a['episode'] as num).toInt(),
              media: _mapAl(a['media'] as Map<String, dynamic>),
            ))
        .toList();
  }
}
