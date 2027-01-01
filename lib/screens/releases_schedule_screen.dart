import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/anime_service.dart';
import '../services/mode_store.dart';
import '../services/tmdb_service.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';
import 'detail_screen.dart';

class ReleasesScheduleScreen extends StatefulWidget {
  const ReleasesScheduleScreen({super.key});

  @override
  State<ReleasesScheduleScreen> createState() => _ReleasesScheduleScreenState();
}

class _ReleasesScheduleScreenState extends State<ReleasesScheduleScreen> {
  AppMode? _mode;
  String _kind = 'upcoming';
  int _dayIdx = 0;
  Future<List<MediaItem>>? _relFuture;
  Future<List<AiringItem>>? _airFuture;

  @override
  void initState() {
    super.initState();
    ModeStore.mode.addListener(_onMode);
    _load();
  }

  @override
  void dispose() {
    ModeStore.mode.removeListener(_onMode);
    super.dispose();
  }

  void _onMode() {
    if (_mode != ModeStore.mode.value) _load();
  }

  void _load() {
    _mode = ModeStore.mode.value;
    if (_mode == AppMode.anime) {
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day).add(Duration(days: _dayIdx));
      final from = day.millisecondsSinceEpoch ~/ 1000;
      setState(() {
        _airFuture = AnimeService.fetchAiring(from - 1, from + 86400);
      });
    } else {
      setState(() {
        _relFuture = TmdbService.fetchReleases(_kind);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAnime = _mode == AppMode.anime;
    if (isAnime) return _buildAnimeSchedule();
    return _buildMoviesReleases(context);
  }

  Widget _buildMoviesReleases(BuildContext context) {
    const kinds = [('upcoming', 'Upcoming'), ('now_playing', 'In Theaters'), ('tv_airing', 'TV On Air')];
    final w = MediaQuery.of(context).size.width;
    final cols = w >= 700 ? 5 : w >= 520 ? 4 : 3;
    final cardW = (w - 32 - (cols - 1) * 10) / cols;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Row(
            children: kinds.map((k) {
              final on = _kind == k.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    _kind = k.$1;
                    _load();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: on ? Colors.white : MewColors.card,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: on ? Colors.white : MewColors.border),
                    ),
                    child: Text(k.$2, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.black : MewColors.textDim)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<MediaItem>>(
            future: _relFuture,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }
              final items = snap.data ?? const [];
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.67,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => PosterCard(item: items[i], width: cardW),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnimeSchedule() {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime.now();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Row(
            children: List.generate(7, (i) {
              final d = today.add(Duration(days: i));
              final on = _dayIdx == i;
              final label = i == 0 ? 'Today' : '${weekdays[d.weekday - 1]} ${d.day}';
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    _dayIdx = i;
                    _load();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: on ? Colors.white : MewColors.card,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: on ? Colors.white : MewColors.border),
                    ),
                    child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.black : MewColors.textDim)),
                  ),
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<AiringItem>>(
            future: _airFuture,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }
              final items = snap.data ?? const [];
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final a = items[i];
                  final dt = DateTime.fromMillisecondsSinceEpoch(a.airingAt * 1000);
                  final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                  return GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(slugOrId: a.media.id, preview: a.media))),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: MewColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: MewColors.border),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: a.media.posterUrl != null
                                ? CachedNetworkImage(imageUrl: a.media.posterUrl!, width: 48, height: 68, fit: BoxFit.cover)
                                : Container(width: 48, height: 68, color: MewColors.surface),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.media.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text('Episode ${a.episode}', style: const TextStyle(fontSize: 12, color: MewColors.muted)),
                              ],
                            ),
                          ),
                          Text(time, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
