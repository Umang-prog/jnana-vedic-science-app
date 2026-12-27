import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'data/repositories/archive_repository.dart';
import 'ui/core/theme/jnana_theme.dart';
import 'ui/features/bridges/bridges_view.dart';
import 'ui/features/cosmos/cosmos_view.dart';
import 'ui/features/labs/labs_view.dart';
import 'ui/features/library/library_view.dart';
import 'ui/features/sanctuary/sanctuary_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const JnanaApp());
}

class JnanaApp extends StatefulWidget {
  const JnanaApp({super.key});

  @override
  State<JnanaApp> createState() => _JnanaAppState();
}

class _JnanaAppState extends State<JnanaApp> {
  final _store = ArchiveStore();
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _store.init();
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JÑĀNA · Vedic & Modern Science',
      debugShowCheckedModeBanner: false,
      theme: JnanaTheme.build(),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.22),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _showSplash || _store.isLoading
            ? const _CinematicSplash(key: ValueKey('splash'))
            : MainShell(key: const ValueKey('shell'), store: _store),
      ),
    );
  }
}

class _CinematicSplash extends StatelessWidget {
  const _CinematicSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JnanaColors.obsidian,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/hero_cosmos.jpg',
            fit: BoxFit.cover,
            color: Colors.black.withValues(alpha: 0.72),
            colorBlendMode: BlendMode.darken,
          ),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: JnanaColors.gold.withValues(alpha: 0.28),
                          blurRadius: 34,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset('assets/images/app_icon.jpg', fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'JÑĀNA  ·  ज्ञान',
                    style: TextStyle(
                      fontFamily: JnanaFonts.display,
                      fontFamilyFallback: JnanaFonts.displayFallback,
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3.2,
                      color: JnanaColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'VEDIC & MODERN SCIENCE ARCHIVE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.2,
                      color: JnanaColors.gold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.store});
  final ArchiveStore store;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  String _selectedDomain = 'All';
  late final List<ScrollController> _scrollCtrls = List.generate(5, (_) => ScrollController());

  @override
  void dispose() {
    for (final c in _scrollCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _jumpToTab(int idx) {
    HapticFeedback.selectionClick();
    if (_tabIndex == idx && _scrollCtrls[idx].hasClients) {
      _scrollCtrls[idx].animateTo(
        0,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    setState(() => _tabIndex = idx);
  }

  void _openDomain(String domain) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDomain = domain;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final compact = JnanaLayout.isCompact(context);
    final hMargin = compact ? 10.0 : 16.0;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final pages = [
          CosmosView(
            store: widget.store,
            onSelectDomain: _openDomain,
            onJumpTab: _jumpToTab,
            scrollController: _scrollCtrls[0],
          ),
          LibraryView(
            store: widget.store,
            initialDomain: _selectedDomain,
            onOpenLabs: () => _jumpToTab(2),
            scrollController: _scrollCtrls[1],
          ),
          LabsView(
            store: widget.store,
            scrollController: _scrollCtrls[2],
          ),
          BridgesView(
            store: widget.store,
            onOpenLabs: () => _jumpToTab(2),
            scrollController: _scrollCtrls[3],
          ),
          SanctuaryView(
            store: widget.store,
            onOpenLabs: () => _jumpToTab(2),
            scrollController: _scrollCtrls[4],
          ),
        ];

        return Scaffold(
          extendBody: true,
          backgroundColor: JnanaColors.obsidian,
          body: IndexedStack(index: _tabIndex, children: pages),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(hMargin, 0, hMargin, 10),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        height: 68,
                        decoration: BoxDecoration(
                          color: JnanaColors.surfaceGlass,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: JnanaColors.gold.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Row(
                          children: [
                            _NavPill(
                              icon: Icons.public_rounded,
                              label: 'Cosmos',
                              active: _tabIndex == 0,
                              onTap: () => _jumpToTab(0),
                            ),
                            _NavPill(
                              icon: Icons.menu_book_rounded,
                              label: 'Library',
                              active: _tabIndex == 1,
                              onTap: () => _jumpToTab(1),
                            ),
                            _NavPill(
                              icon: Icons.science_rounded,
                              label: 'Labs',
                              active: _tabIndex == 2,
                              onTap: () => _jumpToTab(2),
                            ),
                            _NavPill(
                              icon: Icons.hub_rounded,
                              label: 'Bridges',
                              active: _tabIndex == 3,
                              onTap: () => _jumpToTab(3),
                            ),
                            _NavPill(
                              icon: Icons.bookmark_rounded,
                              label: 'Saved',
                              active: _tabIndex == 4,
                              onTap: () => _jumpToTab(4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? JnanaColors.gold : JnanaColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: active ? JnanaColors.goldSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
