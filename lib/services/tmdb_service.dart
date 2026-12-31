import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media.dart';

class TmdbService {
  static const _base = 'https://api.themoviedb.org/3';
  static const _key = '4ef0d7355d9ffb5151e987764708ce96';
  static const _poster = 'https://image.tmdb.org/t/p/w342';
  static const _backdrop = 'https://image.tmdb.org/t/p/w780';
  static const _still = 'https://image.tmdb.org/t/p/w300';
  static const _profile = 'https://image.tmdb.org/t/p/w185';

  static const _movieGenres = {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    27: 'Horror',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Sci-Fi',
    53: 'Thriller',
  };

  static const _genreIds = {
    'action': 28,
    'adventure': 12,
    'animation': 16,
    'comedy': 35,
    'crime': 80,
    'drama': 18,
    'fantasy': 14,
    'horror': 27,
    'mystery': 9648,
    'romance': 10749,
    'sci-fi': 878,
    'thriller': 53,
  };

  static Future<Map<String, dynamic>> _get(String path, [Map<String, String> params = const {}]) async {
    final uri = Uri.parse('$_base$path').replace(queryParameters: {'api_key': _key, 'language': 'en-US', ...params});
    final res = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 12));
    if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('TMDB ${res.statusCode}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static MediaItem _mapItem(Map<String, dynamic> r, [String? forcedType]) {
    final type = forcedType ?? (r['media_type'] == 'tv' || (r['title'] == null && r['name'] != null) ? 'tv' : 'movie');
    final id = '${r['id']}';
    final date = (r['release_date'] ?? r['first_air_date']) as String?;
    final year = date != null && date.length >= 4 ? int.tryParse(date.substring(0, 4)) : null;

    final genres = <String>[];
    if (r['genres'] is List) {
      for (final g in (r['genres'] as List)) {
        if (g is Map && g['name'] != null) genres.add('${g['name']}');
      }
    } else if (r['genre_ids'] is List) {
      for (final gid in (r['genre_ids'] as List)) {
        final name = _movieGenres[(gid as num).toInt()];
        if (name != null) genres.add(name);
      }
    }

    return MediaItem(
      id: id,
      slug: '$type-$id',
      title: (r['title'] ?? r['name'] ?? 'Untitled') as String,
      overview: (r['overview'] ?? '') as String,
      posterUrl: r['poster_path'] != null ? '$_poster${r['poster_path']}' : null,
      backdropUrl: r['backdrop_path'] != null ? '$_backdrop${r['backdrop_path']}' : null,
      contentType: type,
      releaseYear: year,
      rating: ((r['vote_average'] as num?)?.toDouble() ?? 0),
      genres: genres.take(4).toList(),
      format: type == 'tv' ? 'TV' : 'MOVIE',
    );
  }

  static List<MediaItem> _mapResults(Map<String, dynamic> res, [String? forcedType]) {
    final list = (res['results'] as List?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .where((r) => r['media_type'] != 'person' && (r['poster_path'] != null || r['backdrop_path'] != null))
        .map((r) => _mapItem(r, forcedType))
        .toList();
  }

  static Future<HomeData> fetchHome() async {
    final responses = await Future.wait([
      _get('/trending/all/week'),
      _get('/trending/movie/week'),
      _get('/tv/popular'),
      _get('/movie/now_playing'),
      _get('/discover/movie', {'with_original_language': 'hi', 'sort_by': 'popularity.desc'}),
      _get('/movie/top_rated'),
    ]);

    final trending = _mapResults(responses[0]);
    final hero = trending.where((e) => e.backdropUrl != null).take(6).toList();

    return HomeData(
      hero: hero,
      trending: trending,
      rows: [
        HomeRow(key: 'movies', title: 'Trending Movies', subtitle: 'Most watched films this week', items: _mapResults(responses[1], 'movie')),
        HomeRow(key: 'tv', title: 'Popular TV Shows', subtitle: 'Binge-worthy series right now', landscape: true, items: _mapResults(responses[2], 'tv')),
        HomeRow(key: 'now', title: 'In Theaters & New', subtitle: 'Latest cinema releases', items: _mapResults(responses[3], 'movie')),
        HomeRow(key: 'hi', title: 'Hindi & Bollywood', subtitle: 'Popular Indian & Hindi-dubbed hits', items: _mapResults(responses[4], 'movie')),
        HomeRow(key: 'top', title: 'Top Rated Classics', subtitle: 'Highest rated on TMDB', items: _mapResults(responses[5], 'movie')),
      ],
    );
  }

  static Future<SeasonItem> fetchSeason(String tvId, int seasonNum) async {
    final data = await _get('/tv/$tvId/season/$seasonNum');
    final eps = ((data['episodes'] as List?) ?? const []).whereType<Map<String, dynamic>>().map((e) {
      final epNum = (e['episode_number'] as num?)?.toInt() ?? 1;
      return EpisodeItem(
        id: '${e['id'] ?? '$seasonNum-$epNum'}',
        episodeNumber: epNum,
        seasonNumber: (e['season_number'] as num?)?.toInt() ?? seasonNum,
        name: (e['name'] ?? 'Episode $epNum') as String,
        overview: (e['overview'] ?? '') as String,
        stillUrl: e['still_path'] != null ? '$_still${e['still_path']}' : null,
        duration: e['runtime'] != null ? '${e['runtime']}m' : null,
      );
    }).toList();

    return SeasonItem(
      seasonNumber: (data['season_number'] as num?)?.toInt() ?? seasonNum,
      name: (data['name'] ?? 'Season $seasonNum') as String,
      episodeCount: eps.length,
      episodes: eps,
    );
  }

  static Future<MediaDetail> fetchDetail(String slugOrId) async {
    final match = RegExp(r'^(movie|tv)[_-](\d+)$', caseSensitive: false).firstMatch(slugOrId);
    final type = match?.group(1)?.toLowerCase() ?? 'movie';
    final id = match?.group(2) ?? slugOrId.replaceAll(RegExp(r'[^0-9]'), '');

    final raw = await _get('/$type/$id', {'append_to_response': 'credits,similar,videos'});
    final item = _mapItem(raw, type);

    final cast = (((raw['credits'] as Map?)?['cast'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .take(14)
        .map((c) => CastMember(
              name: (c['name'] ?? '') as String,
              character: (c['character'] ?? '') as String,
              profileUrl: c['profile_path'] != null ? '$_profile${c['profile_path']}' : null,
            ))
        .toList();

    final similar = _mapResults((raw['similar'] as Map<String, dynamic>?) ?? const {}, type).take(12).toList();
    final videos = (((raw['videos'] as Map?)?['results'] as List?) ?? const []).whereType<Map<String, dynamic>>();
    final trailer = videos.where((v) => v['site'] == 'YouTube' && v['type'] == 'Trailer').firstOrNull ??
        videos.where((v) => v['site'] == 'YouTube').firstOrNull;

    final seasons = type == 'tv'
        ? ((raw['seasons'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .where((s) => ((s['season_number'] as num?)?.toInt() ?? 0) > 0)
            .map((s) => SeasonItem(
                  seasonNumber: (s['season_number'] as num).toInt(),
                  name: (s['name'] ?? 'Season ${s['season_number']}') as String,
                  episodeCount: (s['episode_count'] as num?)?.toInt() ?? 0,
                ))
            .toList()
        : <SeasonItem>[];

    SeasonItem? firstSeason;
    if (type == 'tv' && seasons.isNotEmpty) {
      try {
        firstSeason = await fetchSeason(id, seasons.first.seasonNumber);
      } catch (_) {}
    }

    final studios = ((raw['production_companies'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((c) => '${c['name'] ?? ''}')
        .where((s) => s.isNotEmpty)
        .take(3)
        .toList();

    return MediaDetail(
      item: item,
      tagline: raw['tagline'] as String?,
      runtimeMinutes: type == 'movie' ? (raw['runtime'] as num?)?.toInt() : null,
      trailerKey: trailer?['key'] as String?,
      studios: studios,
      cast: cast,
      similar: similar,
      seasons: seasons,
      firstSeason: firstSeason,
    );
  }

  static Future<List<MediaItem>> search(String query) async {
    final q = query.trim();
    final gid = _genreIds[q.toLowerCase()];
    if (gid != null) {
      final res = await _get('/discover/movie', {'with_genres': '$gid', 'sort_by': 'popularity.desc'});
      return _mapResults(res, 'movie');
    }
    final res = await _get('/search/multi', {'query': q, 'include_adult': 'false'});
    return _mapResults(res);
  }

  static Future<Map<String, List<MediaItem>>> fetchSeriesHub() async {
    final res = await Future.wait([
      _get('/trending/tv/week'),
      _get('/tv/on_the_air'),
      _get('/tv/top_rated'),
      _get('/discover/tv', {'with_genres': '35', 'sort_by': 'popularity.desc'}),
    ]);
    return {
      'trending': _mapResults(res[0], 'tv'),
      'airing': _mapResults(res[1], 'tv'),
      'topRated': _mapResults(res[2], 'tv'),
      'comedy': _mapResults(res[3], 'tv'),
    };
  }

  static Future<List<MediaItem>> fetchReleases(String kind) async {
    final path = kind == 'upcoming' ? '/movie/upcoming' : kind == 'now_playing' ? '/movie/now_playing' : '/tv/on_the_air';
    final type = kind == 'tv_airing' ? 'tv' : 'movie';
    return _mapResults(await _get(path), type);
  }
}
