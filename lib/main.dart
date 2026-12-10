import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/home_page.dart';
import 'pages/mine_page.dart';
import 'pages/tier_board_page.dart';
import 'pages/wall_page.dart';
import 'providers/app_provider.dart';
import 'theme/comic_theme.dart';
import 'widgets/disclaimer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const ModelRoastApp(),
    ),
  );
}

class ModelRoastApp extends StatelessWidget {
  const ModelRoastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI吐槽大会',
      debugShowCheckedModeBanner: false,
      theme: ComicTheme.build(),
      home: const RootShell(),
    );
  }
}

class RootShell extends ConsumerStatefulWidget {
  const RootShell({super.key});

  @override
  ConsumerState<RootShell> createState() => _RootShellState();
}

class _RootShellState extends ConsumerState<RootShell> {
  int _index = 0;

  static const _appBarTitles = ['AI吐槽大会', '吐槽墙', '段位榜', '我的'];
  static const _navTitles = ['锐评', '吐槽墙', '段位榜', '我的'];

  @override
  void initState() {
    super.initState();
    // 免责声明要在首帧之后再弹，否则拿不到 Navigator。
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowDisclaimer());
  }

  void _maybeShowDisclaimer() {
    if (!mounted || ref.read(appProvider).disclaimerAccepted) return;
    showDisclaimerDialog(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_appBarTitles[_index])),
      body: IndexedStack(
        index: _index,
        children: const [
          HomePage(),
          WallPage(),
          TierBoardPage(),
          MinePage(),
        ],
      ),
      floatingActionButton: _index == 1
          ? FloatingActionButton(
              backgroundColor: ComicColors.yellow,
              foregroundColor: ComicColors.ink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: ComicColors.ink, width: 3),
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ComposeRoastPage()),
              ),
              child: const Icon(Icons.edit, size: 28),
            )
          : null,
      bottomNavigationBar: Container(
        key: const Key('bottomNav'),
        decoration: const BoxDecoration(
          color: ComicColors.white,
          border: Border(top: BorderSide(color: ComicColors.ink, width: 3)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              for (var i = 0; i < _navTitles.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _index = i),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _icons[i],
                            color: _index == i
                                ? ComicColors.ink
                                : ComicColors.ink.withValues(alpha: 0.35),
                            size: 26,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _navTitles[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: _index == i
                                  ? ComicColors.ink
                                  : ComicColors.ink.withValues(alpha: 0.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const _icons = [
    Icons.psychology,
    Icons.chat_bubble,
    Icons.leaderboard,
    Icons.person,
  ];
}
