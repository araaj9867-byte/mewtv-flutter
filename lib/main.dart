import 'package:flutter/material.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/releases_schedule_screen.dart';
import 'screens/series_manga_screen.dart';
import 'services/library_store.dart';
import 'services/mode_store.dart';
import 'theme.dart';
import 'widgets/app_header.dart';
import 'widgets/update_prompt.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([ModeStore.init(), LibraryStore.init()]);
  runApp(const MewTvApp());
}

class MewTvApp extends StatelessWidget {
  const MewTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MewTV',
      debugShowCheckedModeBanner: false,
      theme: buildMewTheme(),
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    SeriesMangaScreen(),
    ExploreScreen(),
    ReleasesScheduleScreen(),
    LibraryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppMode>(
      valueListenable: ModeStore.mode,
      builder: (_, mode, __) {
        final isAnime = mode == AppMode.anime;
        return Scaffold(
          backgroundColor: MewColors.bg,
          body: Stack(
            children: [
              Column(
                children: [
                  AppHeader(onLogoTap: () => setState(() => _index = 0)),
                  Expanded(
                    child: IndexedStack(index: _index, children: _screens),
                  ),
                ],
              ),
              const UpdateOverlay(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: MewColors.bg,
              border: Border(top: BorderSide(color: MewColors.border)),
            ),
            child: NavigationBar(
              height: 62,
              backgroundColor: MewColors.bg,
              indicatorColor: const Color(0x1AFFFFFF),
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                NavigationDestination(icon: const Icon(Icons.movie_outlined), selectedIcon: const Icon(Icons.movie), label: isAnime ? 'Anime' : 'Home'),
                NavigationDestination(icon: const Icon(Icons.live_tv_outlined), selectedIcon: const Icon(Icons.live_tv), label: isAnime ? 'Manga' : 'Series'),
                const NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
                NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: isAnime ? 'Schedule' : 'Releases'),
                const NavigationDestination(icon: Icon(Icons.video_library_outlined), selectedIcon: Icon(Icons.video_library), label: 'Library'),
              ],
            ),
          ),
        );
      },
    );
  }
}
