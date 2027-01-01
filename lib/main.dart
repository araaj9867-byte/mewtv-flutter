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
import 'widgets/gliding_bottom_bar.dart';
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
          bottomNavigationBar: GlidingBottomBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            items: [
              MewTabItem(icon: Icons.movie_outlined, activeIcon: Icons.movie, label: isAnime ? 'Anime' : 'Home'),
              MewTabItem(icon: Icons.live_tv_outlined, activeIcon: Icons.live_tv, label: isAnime ? 'Manga' : 'Series'),
              const MewTabItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Explore'),
              MewTabItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month, label: isAnime ? 'Schedule' : 'Releases'),
              const MewTabItem(icon: Icons.video_library_outlined, activeIcon: Icons.video_library, label: 'Library'),
            ],
          ),
        );
      },
    );
  }
}
