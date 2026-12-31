import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/anime_service.dart';
import '../services/mode_store.dart';
import '../services/tmdb_service.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';

class SeriesMangaScreen extends StatefulWidget {
  const SeriesMangaScreen({super.key});

  @override
  State<SeriesMangaScreen> createState() => _SeriesMangaScreenState();
}

class _SeriesMangaScreenState extends State<SeriesMangaScreen> {
  Future<Map<String, List<MediaItem>>>? _future;
  AppMode? _mode;
  String _tab = 'trending';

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
    _tab = 'trending';
    setState(() {
      _future = _mode == AppMode.anime ? AnimeService.fetchMangaHub() : TmdbService.fetchSeriesHub();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAnime = _mode == AppMode.anime;
    final tabs = isAnime
        ? const [('trending', 'Trending'), ('popular', 'Popular'), ('manhwa', 'Manhwa'), ('top', 'Top Rated')]
        : const [('trending', 'Trending'), ('airing', 'On The Air'), ('topRated', 'Top Rated'), ('comedy', 'Comedy')];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Row(
            children: tabs.map((t) {
              final on = _tab == t.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _tab = t.$1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: on ? Colors.white : MewColors.card,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: on ? Colors.white : MewColors.border),
                    ),
                    child: Text(t.$2, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.black : MewColors.textDim)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: FutureBuilder<Map<String, List<MediaItem>>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }
              if (snap.hasError || !snap.hasData) {
                return Center(child: OutlinedButton(onPressed: _load, child: const Text('Retry')));
              }
              final items = snap.data![_tab] ?? const [];
              final w = MediaQuery.of(context).size.width;
              final cols = w >= 700 ? 5 : w >= 520 ? 4 : 3;
              final cardW = (w - 32 - (cols - 1) * 10) / cols;
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.52,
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
}
