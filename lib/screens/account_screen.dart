import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/library_store.dart';
import '../services/mode_store.dart';
import '../theme.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _version = '1.0.2';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((p) {
      if (mounted) setState(() => _version = p.version);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MewColors.bg,
      appBar: AppBar(
        backgroundColor: MewColors.bg,
        foregroundColor: Colors.white,
        title: const Text('Settings & Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: 'DEFAULT MODE',
            child: ValueListenableBuilder<AppMode>(
              valueListenable: ModeStore.mode,
              builder: (_, mode, __) => Row(
                children: [
                  _Choice(label: 'Movies & TV', active: mode == AppMode.movies, onTap: () => ModeStore.setMode(AppMode.movies)),
                  const SizedBox(width: 8),
                  _Choice(label: 'Anime & Manga', active: mode == AppMode.anime, onTap: () => ModeStore.setMode(AppMode.anime)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'LIBRARY STATS',
            child: Column(
              children: [
                ValueListenableBuilder(
                  valueListenable: LibraryStore.watchlist,
                  builder: (_, list, __) => _InfoRow(label: 'Saved in Watchlist', value: '${list.length} titles'),
                ),
                const Divider(color: MewColors.border, height: 20),
                ValueListenableBuilder(
                  valueListenable: LibraryStore.history,
                  builder: (_, list, __) => _InfoRow(label: 'Watch History', value: '${list.length} titles'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'ABOUT MEWTV',
            child: Column(
              children: [
                _InfoRow(label: 'App Version', value: 'v$_version'),
                const Divider(color: MewColors.border, height: 20),
                const _InfoRow(label: 'Movies Source', value: 'TMDB + GoEmbed 1080p'),
                const Divider(color: MewColors.border, height: 20),
                const _InfoRow(label: 'Anime Source', value: 'AniList + Anixo / VidCloud'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: MewColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: MewColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.9, color: MewColors.muted)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Choice({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : MewColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? Colors.white : MewColors.border),
          ),
          child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: active ? Colors.black : MewColors.textDim)),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: MewColors.textDim)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}
