import 'dart:async';
import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/api_service.dart';
import '../services/mode_store.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  Future<List<MediaItem>>? _searchFuture;
  AppMode? _mode;

  static const _movieGenres = ['Action', 'Sci-Fi', 'Thriller', 'Comedy', 'Horror', 'Drama', 'Romance', 'Mystery'];
  static const _animeGenres = ['Action', 'Fantasy', 'Romance', 'Comedy', 'Sci-Fi', 'Horror', 'Isekai', 'Mystery'];

  @override
  void initState() {
    super.initState();
    _mode = ModeStore.mode.value;
    ModeStore.mode.addListener(_onMode);
  }

  @override
  void dispose() {
    ModeStore.mode.removeListener(_onMode);
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onMode() {
    if (_mode != ModeStore.mode.value) {
      _mode = ModeStore.mode.value;
      if (_query.length >= 2) {
        setState(() => _searchFuture = ApiService.search(_query));
      } else {
        setState(() {});
      }
    }
  }

  void _onChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final q = val.trim();
      setState(() {
        _query = q;
        _searchFuture = q.length >= 2 ? ApiService.search(q) : null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAnime = _mode == AppMode.anime;
    final genres = isAnime ? _animeGenres : _movieGenres;
    final w = MediaQuery.of(context).size.width;
    final cols = w >= 700 ? 5 : w >= 520 ? 4 : 3;
    final cardW = (w - 32 - (cols - 1) * 10) / cols;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: TextField(
            controller: _ctrl,
            onChanged: _onChanged,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: isAnime ? 'Search anime…' : 'Search movies, TV shows, genres…',
              hintStyle: const TextStyle(color: MewColors.muted),
              prefixIcon: const Icon(Icons.search_rounded, color: MewColors.muted, size: 20),
              suffixIcon: _ctrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: MewColors.muted, size: 18),
                      onPressed: () {
                        _ctrl.clear();
                        _onChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: MewColors.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: MewColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: MewColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: MewColors.borderStrong)),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: genres.map((g) {
              final on = _query.toLowerCase() == g.toLowerCase();
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    final next = on ? '' : g;
                    _ctrl.text = next;
                    _onChanged(next);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    decoration: BoxDecoration(
                      color: on ? Colors.white : MewColors.card,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: on ? Colors.white : MewColors.border),
                    ),
                    child: Text(g, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.black : MewColors.textDim)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: _searchFuture == null
              ? Center(
                  child: Text(
                    isAnime ? 'Type to search anime or pick a genre above.' : 'Type to search movies & TV or pick a genre.',
                    style: const TextStyle(color: MewColors.muted, fontSize: 13),
                  ),
                )
              : FutureBuilder<List<MediaItem>>(
                  future: _searchFuture,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    final items = snap.data ?? const [];
                    if (items.isEmpty) {
                      return const Center(child: Text('No results found.', style: TextStyle(color: MewColors.muted)));
                    }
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
}
