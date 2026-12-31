import 'dart:math';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/mode_store.dart';
import '../screens/detail_screen.dart';
import '../theme.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onLogoTap;

  const AppHeader({super.key, this.onLogoTap});

  Future<void> _openRandom(BuildContext context) async {
    try {
      final home = await ApiService.home();
      final pool = home.trending.isNotEmpty ? home.trending : (home.rows.isNotEmpty ? home.rows.first.items : []);
      if (pool.isEmpty || !context.mounted) return;
      final pick = pool[Random().nextInt(pool.length)];
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(slugOrId: pick.routeKey, preview: pick)));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.width < 400;
    return SafeArea(
      bottom: false,
      child: Container(
        height: 56,
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
        color: MewColors.bg,
        child: Row(
          children: [
            GestureDetector(
              onTap: onLogoTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: compact ? 26 : 30,
                    height: compact ? 26 : 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.play_arrow_rounded, color: Colors.black, size: compact ? 18 : 20),
                  ),
                  SizedBox(width: compact ? 6 : 8),
                  Text(
                    'MewTV',
                    style: TextStyle(
                      fontSize: compact ? 17 : 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ValueListenableBuilder<AppMode>(
              valueListenable: ModeStore.mode,
              builder: (_, mode, __) {
                return Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: const Color(0x0DFFFFFF),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: MewColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ModePill(label: 'Movies', active: mode == AppMode.movies, compact: compact, onTap: () => ModeStore.setMode(AppMode.movies)),
                      _ModePill(label: 'Anime', active: mode == AppMode.anime, compact: compact, onTap: () => ModeStore.setMode(AppMode.anime)),
                    ],
                  ),
                );
              },
            ),
            SizedBox(width: compact ? 6 : 8),
            GestureDetector(
              onTap: () => _openRandom(context),
              child: Container(
                width: compact ? 36 : 40,
                height: compact ? 36 : 40,
                decoration: BoxDecoration(
                  color: const Color(0x08FFFFFF),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: MewColors.border),
                ),
                child: Icon(Icons.shuffle_rounded, size: compact ? 17 : 19, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  const _ModePill({required this.label, required this.active, required this.compact, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 5 : 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: compact ? 11 : 12,
            fontWeight: FontWeight.w800,
            color: active ? Colors.black : MewColors.muted,
          ),
        ),
      ),
    );
  }
}
