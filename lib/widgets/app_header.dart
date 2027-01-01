import 'dart:math';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/mode_store.dart';
import '../screens/account_screen.dart';
import '../screens/detail_screen.dart';
import '../theme.dart';
import 'wordmark.dart';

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
    final compact = MediaQuery.of(context).size.width < 410;
    return SafeArea(
      bottom: false,
      child: Container(
        height: 58,
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
        color: MewColors.bg,
        child: Row(
          children: [
            GestureDetector(
              onTap: onLogoTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/splash-icon.png',
                    width: compact ? 24 : 30,
                    height: compact ? 24 : 30,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: compact ? 6 : 9),
                  MewWordmark(size: compact ? 16 : 20),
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
                  borderRadius: BorderRadius.circular(compact ? 10 : 12),
                  border: Border.all(color: MewColors.borderStrong.withValues(alpha: 0.14)),
                ),
                child: Icon(Icons.shuffle_rounded, size: compact ? 17 : 19, color: Colors.white),
              ),
            ),
            SizedBox(width: compact ? 5 : 8),
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountScreen())),
              child: Container(
                width: compact ? 36 : 40,
                height: compact ? 36 : 40,
                decoration: BoxDecoration(
                  color: const Color(0x08FFFFFF),
                  borderRadius: BorderRadius.circular(compact ? 10 : 12),
                  border: Border.all(color: MewColors.borderStrong.withValues(alpha: 0.14)),
                ),
                child: Icon(Icons.person_outline_rounded, size: compact ? 18 : 20, color: Colors.white),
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
