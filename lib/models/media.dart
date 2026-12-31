class MediaItem {
  final String id;
  final String? slug;
  final String title;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final String contentType; // 'movie' | 'tv'
  final int? releaseYear;
  final double rating;
  final List<String> genres;
  final String? format;
  final String? status;
  final int? anilistId;
  final int? episodes;

  const MediaItem({
    required this.id,
    this.slug,
    required this.title,
    this.overview = '',
    this.posterUrl,
    this.backdropUrl,
    this.contentType = 'movie',
    this.releaseYear,
    this.rating = 0,
    this.genres = const [],
    this.format,
    this.status,
    this.anilistId,
    this.episodes,
  });

  String get routeKey => slug ?? '$contentType-$id';

  String get formatBadge => (format ?? (contentType == 'movie' ? 'MOVIE' : 'TV')).replaceAll('_', ' ').toUpperCase();

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'overview': overview,
        'posterUrl': posterUrl,
        'backdropUrl': backdropUrl,
        'contentType': contentType,
        'releaseYear': releaseYear,
        'rating': rating,
        'genres': genres,
        'format': format,
        'status': status,
        'anilistId': anilistId,
        'episodes': episodes,
      };

  factory MediaItem.fromJson(Map<String, dynamic> j) => MediaItem(
        id: '${j['id'] ?? ''}',
        slug: j['slug'] as String?,
        title: (j['title'] ?? 'Untitled') as String,
        overview: (j['overview'] ?? '') as String,
        posterUrl: j['posterUrl'] as String?,
        backdropUrl: (j['backdropUrl'] ?? j['bannerUrl']) as String?,
        contentType: (j['contentType'] ?? 'movie') as String,
        releaseYear: (j['releaseYear'] as num?)?.toInt(),
        rating: (j['rating'] as num?)?.toDouble() ?? 0,
        genres: (j['genres'] as List?)?.map((e) => '$e').toList() ?? const [],
        format: j['format'] as String?,
        status: j['status'] as String?,
        anilistId: (j['anilistId'] as num?)?.toInt(),
        episodes: (j['episodes'] ?? j['subEpisodes'] as num?) is num
            ? ((j['episodes'] ?? j['subEpisodes']) as num).toInt()
            : null,
      );
}

class HomeRow {
  final String key;
  final String title;
  final String subtitle;
  final bool landscape;
  final List<MediaItem> items;

  const HomeRow({
    required this.key,
    required this.title,
    this.subtitle = '',
    this.landscape = false,
    required this.items,
  });
}

class HomeData {
  final List<MediaItem> hero;
  final List<MediaItem> trending;
  final List<HomeRow> rows;

  const HomeData({required this.hero, required this.trending, required this.rows});
}

class CastMember {
  final String name;
  final String character;
  final String? profileUrl;

  const CastMember({required this.name, required this.character, this.profileUrl});
}

class EpisodeItem {
  final String id;
  final int episodeNumber;
  final int seasonNumber;
  final String name;
  final String overview;
  final String? stillUrl;
  final String? duration;

  const EpisodeItem({
    required this.id,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.name,
    this.overview = '',
    this.stillUrl,
    this.duration,
  });
}

class SeasonItem {
  final int seasonNumber;
  final String name;
  final int episodeCount;
  final List<EpisodeItem> episodes;

  const SeasonItem({
    required this.seasonNumber,
    required this.name,
    required this.episodeCount,
    this.episodes = const [],
  });
}

class MediaDetail {
  final MediaItem item;
  final String? tagline;
  final int? runtimeMinutes;
  final String? trailerKey;
  final List<String> studios;
  final List<CastMember> cast;
  final List<MediaItem> similar;
  final List<SeasonItem> seasons;
  final SeasonItem? firstSeason;

  const MediaDetail({
    required this.item,
    this.tagline,
    this.runtimeMinutes,
    this.trailerKey,
    this.studios = const [],
    this.cast = const [],
    this.similar = const [],
    this.seasons = const [],
    this.firstSeason,
  });
}

class AiringItem {
  final String id;
  final int airingAt;
  final int episode;
  final MediaItem media;

  const AiringItem({required this.id, required this.airingAt, required this.episode, required this.media});
}

class AppVersionInfo {
  final String latest;
  final String minRequired;
  final String? message;
  final String? androidUrl;
  final String? iosUrl;

  const AppVersionInfo({
    required this.latest,
    required this.minRequired,
    this.message,
    this.androidUrl,
    this.iosUrl,
  });

  factory AppVersionInfo.fromJson(Map<String, dynamic> j) => AppVersionInfo(
        latest: (j['latest'] ?? '1.0.0') as String,
        minRequired: (j['minRequired'] ?? '1.0.0') as String,
        message: j['message'] as String?,
        androidUrl: j['androidUrl'] as String?,
        iosUrl: j['iosUrl'] as String?,
      );
}
