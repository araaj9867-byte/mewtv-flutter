import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/media.dart';
import '../screens/detail_screen.dart';
import '../theme.dart';

class PosterCard extends StatelessWidget {
  final MediaItem item;
  final double width;

  const PosterCard({super.key, required this.item, this.width = 136});

  @override
  Widget build(BuildContext context) {
    final h = width * 1.48;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(slugOrId: item.routeKey, preview: item))),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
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
                      top: 7,
                      left: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xC7000000),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: MewColors.border),
                        ),
                        child: Text(
                          item.formatBadge,
                          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
                        ),
                      ),
                    ),
                    if (item.rating > 0)
                      Positioned(
                        bottom: 7,
                        right: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xC7000000), borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            '★ ${item.rating.toStringAsFixed(1)}',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MewColors.text, height: 1.2),
            ),
            if (item.releaseYear != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('${item.releaseYear}', style: const TextStyle(fontSize: 11.5, color: MewColors.muted)),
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

  const LandscapeCard({super.key, required this.item, this.width = 270});

  @override
  Widget build(BuildContext context) {
    final h = width * 9 / 16;
    final img = item.backdropUrl ?? item.posterUrl;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(slugOrId: item.routeKey, preview: item))),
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
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 10),
                  color: const Color(0xB3000000),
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
