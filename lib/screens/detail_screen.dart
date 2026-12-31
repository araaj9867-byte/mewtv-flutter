import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/media.dart';
import '../services/api_service.dart';
import '../services/library_store.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';
import 'watch_screen.dart';

class DetailScreen extends StatefulWidget {
  final String slugOrId;
  final MediaItem? preview;

  const DetailScreen({super.key, required this.slugOrId, this.preview});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<MediaDetail> _future;
  int _selectedSeason = 1;
  SeasonItem? _loadedSeason;

  @override
  void initState() {
    super.initState();
    _future = ApiService.detail(widget.slugOrId).then((d) {
      if (d.firstSeason != null) {
        _selectedSeason = d.firstSeason!.seasonNumber;
        _loadedSeason = d.firstSeason;
      }
      return d;
    });
  }

  Future<void> _pickSeason(String id, int seasonNum) async {
    setState(() => _selectedSeason = seasonNum);
    try {
      final s = await ApiService.season(id, seasonNum);
      if (mounted) setState(() => _loadedSeason = s);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MewColors.bg,
      body: FutureBuilder<MediaDetail>(
        future: _future,
        builder: (context, snap) {
          final detail = snap.data;
          final item = detail?.item ?? widget.preview;
          if (item == null && snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          if (item == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load details', style: TextStyle(color: MewColors.muted)),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Go back')),
                ],
              ),
            );
          }

          final banner = item.backdropUrl ?? item.posterUrl;
          final eps = _loadedSeason?.episodes ?? const <EpisodeItem>[];

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: MewColors.bg,
                leading: IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Color(0x99000000),
                    child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (banner != null) CachedNetworkImage(imageUrl: banner, fit: BoxFit.cover, fadeInDuration: Duration.zero),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x44000000), Colors.transparent, MewColors.bg],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(
                        [
                          item.formatBadge,
                          if (item.releaseYear != null) '${item.releaseYear}',
                          if (detail?.runtimeMinutes != null) '${detail!.runtimeMinutes}m',
                          if (item.rating > 0) '★ ${item.rating.toStringAsFixed(1)}',
                        ].join('  ·  '),
                        style: const TextStyle(fontSize: 12.5, color: MewColors.muted, fontWeight: FontWeight.w600),
                      ),
                      if (item.genres.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: item.genres
                              .map((g) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: MewColors.card,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: MewColors.border),
                                    ),
                                    child: Text(g, style: const TextStyle(fontSize: 11, color: MewColors.textDim)),
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => WatchScreen(item: item, season: _selectedSeason, episode: 1, episodes: eps),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded, size: 22),
                              label: const Text('Watch Now', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (detail?.trailerKey != null) ...[
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(Uri.parse('https://www.youtube.com/watch?v=${detail!.trailerKey}'), mode: LaunchMode.externalApplication),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: MewColors.borderStrong),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                              ),
                              icon: const Icon(Icons.smart_display_outlined, size: 18),
                              label: const Text('Trailer', style: TextStyle(fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 8),
                          ],
                          ValueListenableBuilder<List<MediaItem>>(
                            valueListenable: LibraryStore.watchlist,
                            builder: (_, __, ___) {
                              final saved = LibraryStore.isSaved(item.id);
                              return IconButton(
                                onPressed: () => LibraryStore.toggleWatchlist(item),
                                style: IconButton.styleFrom(
                                  backgroundColor: saved ? Colors.white : MewColors.card,
                                  foregroundColor: saved ? Colors.black : Colors.white,
                                  side: const BorderSide(color: MewColors.border),
                                ),
                                icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
                              );
                            },
                          ),
                        ],
                      ),
                      if (item.overview.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(item.overview, style: const TextStyle(fontSize: 13.5, height: 1.5, color: MewColors.textDim)),
                      ],
                      if (detail != null && detail.seasons.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        const Text('Seasons', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: detail.seasons.map((se) {
                              final on = se.seasonNumber == _selectedSeason;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => _pickSeason(item.id, se.seasonNumber),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: on ? Colors.white : MewColors.card,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: on ? Colors.white : MewColors.border),
                                    ),
                                    child: Text(se.name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.black : MewColors.textDim)),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                      if (eps.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('Episodes (${eps.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 10),
                        ...eps.map(
                          (ep) => GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WatchScreen(item: item, season: _selectedSeason, episode: ep.episodeNumber, episodes: eps),
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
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
                                    child: ep.stillUrl != null
                                        ? CachedNetworkImage(imageUrl: ep.stillUrl!, width: 108, height: 62, fit: BoxFit.cover)
                                        : Container(width: 108, height: 62, color: MewColors.surface, child: const Icon(Icons.play_arrow_rounded, color: Colors.white)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${ep.episodeNumber}. ${ep.name}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white),
                                        ),
                                        if (ep.overview.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(ep.overview, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: MewColors.muted)),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (detail != null && detail.similar.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('More Like This', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 240,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: detail.similar.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (_, i) => PosterCard(item: detail.similar[i], width: 128),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
