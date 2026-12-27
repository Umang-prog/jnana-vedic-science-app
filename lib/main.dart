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
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: JnanaColors.obsidian,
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
    Future<void>.delayed(const Duration(milliseconds: 1150), () {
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
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 520),
        child: _showSplash || _store.isLoading
            ? const _CinematicSplash(key: ValueKey('splash'))
            : _MainShell(key: const ValueKey('shell'), store: _store),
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
          Center(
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
                    fontFamily: 'serif',
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3.4,
                    color: JnanaColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'VEDIC & MODERN SCIENCE ARCHIVE',
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 2.2,
                    color: JnanaColors.gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({super.key, required this.store});
  final ArchiveStore store;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tabIndex = 0;
  String _selectedDomain = 'All';

  void _jumpToTab(int idx) {
    HapticFeedback.selectionClick();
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
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final pages = [
          CosmosView(
            store: widget.store,
            onSelectDomain: _openDomain,
            onJumpTab: _jumpToTab,
          ),
          LibraryView(
            store: widget.store,
            initialDomain: _selectedDomain,
            onOpenLabs: () => _jumpToTab(2),
          ),
          LabsView(store: widget.store),
          BridgesView(
            store: widget.store,
            onOpenLabs: () => _jumpToTab(2),
          ),
          SanctuaryView(
            store: widget.store,
            onOpenLabs: () => _jumpToTab(2),
          ),
        ];

        return Scaffold(
          extendBody: true,
          backgroundColor: JnanaColors.obsidian,
          body: IndexedStack(index: _tabIndex, children: pages),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    height: 66,
                    decoration: BoxDecoration(
                      color: JnanaColors.surfaceGlass,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: JnanaColors.gold.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? JnanaColors.goldSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
