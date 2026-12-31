import 'package:flutter/material.dart';
import '../models/media.dart';
import '../services/library_store.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _tab = 0; // 0 = Watchlist, 1 = History

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w >= 700 ? 5 : w >= 520 ? 4 : 3;
    final cardW = (w - 32 - (cols - 1) * 10) / cols;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Row(
            children: [
              _TabChip(label: 'Watchlist', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
              const SizedBox(width: 8),
              _TabChip(label: 'Continue Watching', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<List<MediaItem>>(
            valueListenable: _tab == 0 ? LibraryStore.watchlist : LibraryStore.history,
            builder: (_, items, __) {
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    _tab == 0 ? 'Your watchlist is empty.\nTap + on any movie or anime to save it.' : 'No watch history yet.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MewColors.muted, fontSize: 13.5, height: 1.5),
                  ),
                );
              }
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

class _TabChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? Colors.white : MewColors.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? Colors.white : MewColors.border),
        ),
        child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: active ? Colors.black : MewColors.textDim)),
      ),
    );
  }
}
