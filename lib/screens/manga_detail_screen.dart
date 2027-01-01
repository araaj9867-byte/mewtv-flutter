import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/media.dart';
import '../services/anime_service.dart';
import '../services/library_store.dart';
import '../theme.dart';
import '../widgets/poster_card.dart';

class MangaDetailScreen extends StatefulWidget {
  final String id;
  final MediaItem? preview;

  const MangaDetailScreen({super.key, required this.id, this.preview});

  @override
  State<MangaDetailScreen> createState() => _MangaDetailScreenState();
}

class _MangaDetailScreenState extends State<MangaDetailScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = AnimeService.fetchMangaDetail(int.tryParse(widget.id) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MewColors.bg,
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          final m = snap.data;
          final item = widget.preview;
          final title = (m?['title'] as Map?)?['english'] ?? (m?['title'] as Map?)?['romaji'] ?? item?.title ?? 'Manga';
          final cover = (m?['coverImage'] as Map?)?['extraLarge'] ?? (m?['coverImage'] as Map?)?['large'] ?? item?.posterUrl;
          final banner = m?['bannerImage'] as String? ?? cover;
          final desc = '${m?['description'] ?? item?.overview ?? ''}'.replaceAll(RegExp(r'<[^>]*>'), '').trim();
          final chapters = m?['chapters'];
          final volumes = m?['volumes'];
          final status = m?['status'];
          final genres = ((m?['genres'] as List?) ?? item?.genres ?? const []).map((e) => '$e').toList();

          final recs = (((m?['recommendations'] as Map?)?['nodes'] as List?) ?? const [])
              .whereType<Map>()
              .map((n) => n['mediaRecommendation'])
              .whereType<Map<String, dynamic>>()
              .map((r) => MediaItem(
                    id: '${r['id']}',
                    slug: '${r['id']}',
                    title: '${(r['title'] as Map?)?['english'] ?? (r['title'] as Map?)?['romaji'] ?? 'Manga'}',
                    posterUrl: ((r['coverImage'] as Map?)?['extraLarge'] ?? (r['coverImage'] as Map?)?['large']) as String?,
                    contentType: 'manga',
                    format: '${r['format'] ?? 'MANGA'}',
                    rating: ((r['averageScore'] as num?)?.toDouble() ?? 0) / 10.0,
                  ))
              .toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: MewColors.bg,
                leading: IconButton(
                  icon: const CircleAvatar(backgroundColor: Color(0x99000000), child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20)),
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
                      Text('$title', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(
                        [
                          if (status != null) '$status',
                          if (chapters != null) '$chapters Chapters',
                          if (volumes != null) '$volumes Volumes',
                        ].join('  ·  '),
                        style: const TextStyle(fontSize: 12.5, color: MewColors.muted, fontWeight: FontWeight.w600),
                      ),
                      if (genres.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: genres
                              .take(5)
                              .map((g) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: MewColors.card, borderRadius: BorderRadius.circular(999), border: Border.all(color: MewColors.border)),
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
                              onPressed: () => launchUrl(
                                Uri.parse('https://mangadex.org/search?q=${Uri.encodeComponent('$title')}'),
                                mode: LaunchMode.externalApplication,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                              ),
                              icon: const Icon(Icons.menu_book_rounded, size: 19),
                              label: const Text('Read on MangaDex', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                          if (item != null) ...[
                            const SizedBox(width: 10),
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
                        ],
                      ),
                      if (desc.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(desc, style: const TextStyle(fontSize: 13.5, height: 1.5, color: MewColors.textDim)),
                      ],
                      if (recs.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('Recommended Manga', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 194,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: recs.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (_, i) => PosterCard(item: recs[i], width: 128),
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
