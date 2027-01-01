import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/media.dart';
import '../screens/detail_screen.dart';
import '../screens/manga_detail_screen.dart';
import '../theme.dart';

void _openItem(BuildContext context, MediaItem item) {
  final page = item.contentType == 'manga'
      ? MangaDetailScreen(id: item.id, preview: item)
      : DetailScreen(slugOrId: item.routeKey, preview: item);
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

/// 2:3 poster with title + meta inside the artwork (matches MewTV PosterInfoCard).
class PosterCard extends StatelessWidget {
  final MediaItem item;
  final double width;

  const PosterCard({super.key, required this.item, this.width = 140});

  @override
  Widget build(BuildContext context) {
    final h = width * 1.48;
    final meta = [
      if (item.releaseYear != null) '${item.releaseYear}',
      if (item.rating > 0) '★ ${item.rating.toStringAsFixed(1)}',
    ].join('  ·  ');

    return GestureDetector(
      onTap: () => _openItem(context, item),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: width,
          height: h,
          color: MewColors.card,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (item.posterUrl != null)
                CachedNetworkImage(
                  imageUrl: item.posterUrl!,
                  fit: BoxFit.cover,
                  fadeInDuration: Duration.zero,
                  memCacheWidth: (width * 2).toInt(),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: h * 0.52,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xBD000000), Color(0xF5000000)],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xC7000000),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: MewColors.border),
                  ),
                  child: Text(
                    item.formatBadge,
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFE5E5E5), letterSpacing: 0.6),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white, height: 1.18),
                    ),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(meta, maxLines: 1, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: MewColors.muted)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Top-10 style ranked card with big bold rank number overlapping bottom-left.
class RankedCard extends StatelessWidget {
  final MediaItem item;
  final int rank;
  final double width;

  const RankedCard({super.key, required this.item, required this.rank, this.width = 132});

  @override
  Widget build(BuildContext context) {
    final h = width * 1.48;
    return GestureDetector(
      onTap: () => _openItem(context, item),
      child: SizedBox(
        width: width + 22,
        height: h,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: width,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  color: MewColors.card,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (item.posterUrl != null)
                        CachedNetworkImage(
                          imageUrl: item.posterUrl!,
                          fit: BoxFit.cover,
                          fadeInDuration: Duration.zero,
                          memCacheWidth: (width * 2).toInt(),
                          errorWidget: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: h * 0.45,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xD9000000)],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: rank >= 10 ? 48 : 18,
                        right: 8,
                        bottom: 9,
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white, height: 1.15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              bottom: -6,
              child: IgnorePointer(
                child: Stack(
                  children: [
                    Text(
                      '$rank',
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        height: 1,
                        letterSpacing: -3,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 3.5
                          ..color = Colors.black,
                      ),
                    ),
                    Text(
                      '$rank',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        height: 1,
                        letterSpacing: -3,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LandscapeCard extends StatelessWidget {
  final MediaItem item;
  final double width;

  const LandscapeCard({super.key, required this.item, this.width = 276});

  @override
  Widget build(BuildContext context) {
    final h = width * 9 / 16;
    final img = item.backdropUrl ?? item.posterUrl;
    return GestureDetector(
      onTap: () => _openItem(context, item),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: width,
          height: h,
          color: MewColors.card,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (img != null)
                CachedNetworkImage(
                  imageUrl: img,
                  fit: BoxFit.cover,
                  fadeInDuration: Duration.zero,
                  memCacheWidth: (width * 2).toInt(),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 22, 12, 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xD9000000)],
                    ),
                  ),
                  child: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
