import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/api_service.dart';
import '../services/mode_store.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';
import 'detail_screen.dart';
import 'watch_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<HomeData>? _future;
  AppMode? _loadedMode;
  final _heroCtrl = PageController();
  int _heroIdx = 0;

  @override
  void initState() {
    super.initState();
    ModeStore.mode.addListener(_onModeChanged);
    _load();
  }

  @override
  void dispose() {
    ModeStore.mode.removeListener(_onModeChanged);
    _heroCtrl.dispose();
    super.dispose();
  }

  void _onModeChanged() {
    if (_loadedMode != ModeStore.mode.value) _load();
  }

  void _load() {
    _loadedMode = ModeStore.mode.value;
    setState(() {
      _heroIdx = 0;
      _future = ApiService.home();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HomeData>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (snap.hasError || !snap.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Failed to load feed', style: TextStyle(color: MewColors.muted)),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: _load, child: const Text('Retry')),
              ],
            ),
          );
        }
        final data = snap.data!;
        return RefreshIndicator(
          color: Colors.white,
          backgroundColor: MewColors.card,
          onRefresh: () async => _load(),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              if (data.hero.isNotEmpty) _buildHero(context, data.hero),
              if (data.trending.isNotEmpty) _buildRankedRow('Trending Today', 'Most watched right now', data.trending),
              ...data.rows.map(_buildRow),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHero(BuildContext context, List<MediaItem> slides) {
    final w = MediaQuery.of(context).size.width;
    final h = (MediaQuery.of(context).size.height * 0.56).clamp(380.0, 540.0);
    return SizedBox(
      height: h,
      width: w,
      child: Stack(
        children: [
          PageView.builder(
            controller: _heroCtrl,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _heroIdx = i),
            itemBuilder: (context, i) {
              final s = slides[i];
              final img = s.backdropUrl ?? s.posterUrl;
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (img != null)
                    CachedNetworkImage(imageUrl: img, fit: BoxFit.cover, fadeInDuration: Duration.zero),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66000000), Colors.transparent, Color(0xCC000000), MewColors.bg],
                        stops: [0.0, 0.35, 0.78, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 26,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          [if (s.releaseYear != null) '${s.releaseYear}', s.formatBadge, if (s.rating > 0) '★ ${s.rating.toStringAsFixed(1)}'].join('  ·  '),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: MewColors.textDim),
                        ),
                        if (s.overview.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(s.overview, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: MewColors.muted)),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => WatchScreen(item: s))),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded, size: 20),
                              label: const Text('Watch Now', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(slugOrId: s.routeKey, preview: s))),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: MewColors.borderStrong),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              ),
                              child: const Text('Details', style: TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                slides.length,
                (i) => Container(
                  width: i == _heroIdx ? 18 : 6,
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _heroIdx ? Colors.white : MewColors.faint,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankedRow(String title, String subtitle, List<MediaItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: MewColors.muted)),
            ],
          ),
        ),
        SizedBox(
          height: 202,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length > 10 ? 10 : items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => RankedCard(item: items[i], rank: i + 1),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(HomeRow row) {
    if (row.items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(row.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
              if (row.subtitle.isNotEmpty) Text(row.subtitle, style: const TextStyle(fontSize: 12, color: MewColors.muted)),
            ],
          ),
        ),
        SizedBox(
          height: row.landscape ? 156 : 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: row.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => row.landscape ? LandscapeCard(item: row.items[i]) : PosterCard(item: row.items[i]),
          ),
        ),
      ],
    );
  }
}
