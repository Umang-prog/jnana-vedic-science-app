import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/l10n/jnana_strings.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/celestial_painter.dart';
import '../../core/widgets/fluid_motion.dart';
import '../../core/widgets/language_pill.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class CosmosView extends StatefulWidget {
  const CosmosView({
    super.key,
    required this.store,
    required this.onSelectDomain,
    required this.onJumpTab,
    this.scrollController,
  });

  final ArchiveStore store;
  final ValueChanged<String> onSelectDomain;
  final ValueChanged<int> onJumpTab;
  final ScrollController? scrollController;

  @override
  State<CosmosView> createState() => _CosmosViewState();
}

class _CosmosViewState extends State<CosmosView> with SingleTickerProviderStateMixin {
  late final AnimationController _orbitCtrl;
  late final PageController _spotlightCtrl;
  double _spotlightPage = 0;
  String _eraFilter = 'all';

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 38),
    )..repeat();
    _spotlightCtrl = PageController(viewportFraction: 0.85)
      ..addListener(() {
        setState(() => _spotlightPage = _spotlightCtrl.page ?? 0);
      });
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    _spotlightCtrl.dispose();
    super.dispose();
  }

  void _openSurprise() {
    final list = widget.store.allEntries;
    if (list.isEmpty) return;
    final pick = list[math.Random().nextInt(list.length)];
    openFolioReader(
      context,
      widget.store,
      pick,
      onOpenLabs: () => widget.onJumpTab(2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final store = widget.store;
    final lang = store.language;
    final featured = store.featuredEntries;
    final hPad = JnanaLayout.horizontalPadding(context);
    final compact = JnanaLayout.isCompact(context);
    final topPad = MediaQuery.paddingOf(context).top;

    final timeline = store.allEntries
        .where((e) => e.type != 'Cheat Code')
        .where((e) {
          if (_eraFilter == 'bce') return e.yearSort < 0;
          if (_eraFilter == 'ce') return e.yearSort >= 0 && e.yearSort < 1750;
          if (_eraFilter == 'modern') return e.yearSort >= 1750;
          return true;
        })
        .toList()
      ..sort((a, b) => a.yearSort.compareTo(b.yearSort));

    final scriptureCount = store.allEntries.where((e) => e.type == 'Scripture').length;
    final booksCount = store.allEntries.where((e) => e.type == 'Treatise' || e.type == 'Book').length;

    return CustomScrollView(
      controller: widget.scrollController,
      slivers: [
        // Adaptive Full-Bleed Cinematic Hero Header
        SliverToBoxAdapter(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: topPad + (compact ? 355 : 386),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/hero_cosmos.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.38, 0),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x99080B10),
                          Color(0x40080B10),
                          Color(0xCC080B10),
                          JnanaColors.obsidian,
                        ],
                        stops: [0.0, 0.34, 0.80, 1.0],
                      ),
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xE0080B10),
                          Color(0x66080B10),
                          Color(0x00080B10),
                        ],
                        stops: [0.0, 0.58, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _orbitCtrl,
                    builder: (_, _) => CustomPaint(
                      painter: CelestialAstrolabePainter(_orbitCtrl.value),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 22),
                    child: FluidEntrance(
                      offsetY: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/images/app_icon.jpg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  JnanaStrings.brandHeader(lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: JnanaFonts.display,
                                    fontFamilyFallback: JnanaFonts.displayFallback,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.2,
                                    color: JnanaColors.textPrimary,
                                  ),
                                ),
                              ),
                              LanguagePillBar(store: store, compact: true),
                              const SizedBox(width: 6),
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black.withValues(alpha: 0.45),
                                  minimumSize: const Size(36, 36),
                                  padding: EdgeInsets.zero,
                                ),
                                onPressed: _openSurprise,
                                tooltip: JnanaStrings.t(lang, 'आकस्मिक अध्याय', 'Surprise Folio'),
                                icon: const Icon(
                                  Icons.shuffle_rounded,
                                  size: 18,
                                  color: JnanaColors.gold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: compact ? 28 : 42),
                          Text(
                            JnanaStrings.cosmosOverline(lang),
                            style: textTheme.labelSmall?.copyWith(
                              color: JnanaColors.gold,
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Text(
                              JnanaStrings.heroHeadline(lang),
                              key: ValueKey('hero-${lang.name}'),
                              style: compact
                                  ? textTheme.headlineMedium?.copyWith(
                                      fontSize: lang == AppLanguage.bilingual ? 22.5 : 27,
                                      height: 1.24,
                                    )
                                  : textTheme.displaySmall?.copyWith(
                                      fontSize: lang == AppLanguage.bilingual ? 28 : 34,
                                      height: 1.2,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Text(
                              JnanaStrings.cosmosSubtitle(lang),
                              style: textTheme.bodyMedium?.copyWith(
                                color: JnanaColors.textPrimary.withValues(alpha: 0.86),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: JnanaColors.gold,
                                  foregroundColor: const Color(0xFF141008),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                                onPressed: () => widget.onJumpTab(1),
                                icon: const Icon(Icons.menu_book_rounded, size: 18),
                                label: Text(
                                  JnanaStrings.t(lang, 'ग्रंथालय खोलें', 'Enter Library'),
                                ),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: JnanaColors.textPrimary,
                                  side: const BorderSide(color: JnanaColors.goldLine),
                                  backgroundColor: Colors.black.withValues(alpha: 0.34),
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                                ),
                                onPressed: () => widget.onJumpTab(2),
                                icon: const Icon(Icons.science_rounded, size: 18),
                                label: Text(
                                  JnanaStrings.t(lang, '6 प्रयोगशालाएँ', '6 Live Labs'),
                                ),
                              ),
                            ],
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

        // Architectural 4-Column Metrics Ledger
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
            child: FluidEntrance(
              delayIndex: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: JnanaColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: JnanaColors.border, width: 0.7),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      _StatCell('$scriptureCount', JnanaStrings.t(lang, 'शास्त्र', 'Scriptures')),
                      const VerticalDivider(width: 1, thickness: 0.6, color: JnanaColors.border),
                      _StatCell('$booksCount', JnanaStrings.t(lang, 'ग्रंथ/पुस्तकें', 'Books')),
                      const VerticalDivider(width: 1, thickness: 0.6, color: JnanaColors.border),
                      _StatCell('${store.caseStudies.length}', JnanaStrings.statCases(lang)),
                      const VerticalDivider(width: 1, thickness: 0.6, color: JnanaColors.border),
                      _StatCell('${store.allEntries.length}', JnanaStrings.statVerifiedSources(lang)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Featured Cinematic Carousel
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    JnanaStrings.featuredOverline(lang),
                    style: textTheme.headlineSmall?.copyWith(fontSize: 19),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onJumpTab(1),
                  child: Text(
                    '${JnanaStrings.exploreAll(lang)} →',
                    style: const TextStyle(color: JnanaColors.gold),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: compact ? 294 : 276,
            child: PageView.builder(
              controller: _spotlightCtrl,
              itemCount: featured.length,
              itemBuilder: (context, i) {
                final e = featured[i];
                final dist = (_spotlightPage - i).abs().clamp(0.0, 1.0);
                final scale = 1.0 - (dist * 0.055);
                final rigor = JnanaColors.rigorStyle(e.rigor);
                return Transform.scale(
                  scale: scale,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FluidTapScale(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => openFolioReader(
                        context,
                        store,
                        e,
                        heroTag: 'spot-${e.id}',
                        onOpenLabs: () => widget.onJumpTab(2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Hero(
                              tag: 'spot-${e.id}',
                              child: Image.asset(e.artworkAsset, fit: BoxFit.cover),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x28080B10),
                                    Color(0xBC080B10),
                                    Color(0xF2080B10),
                                  ],
                                  stops: [0.0, 0.48, 1.0],
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.14),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      PillBadge(
                                        label: e.displayTradition(lang),
                                        background: JnanaColors.traditionBg(e.tradition),
                                        foreground: JnanaColors.traditionFg(e.tradition),
                                      ),
                                      PillBadge(
                                        label: JnanaStrings.rigorLabel(lang, e.rigor),
                                        background: rigor.$1,
                                        foreground: rigor.$2,
                                      ),
                                      if (e.pageCount > 1)
                                        PillBadge(
                                          label: JnanaStrings.pagesBadge(lang, e.pageCount),
                                          background: Colors.black.withValues(alpha: 0.52),
                                          foreground: JnanaColors.gold,
                                        ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    e.displayEra(lang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: JnanaFonts.mono,
                                      fontSize: 11,
                                      color: JnanaColors.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    e.displayTitle(lang),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge?.copyWith(fontSize: 17.5),
                                  ),
                                  const SizedBox(height: 5),
                                  RichProseText(
                                    e.cardSummary(lang),
                                    maxLines: 3,
                                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Carousel Progress Dots
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < math.min(featured.length, 10); i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 5,
                    width: (_spotlightPage.round() == i) ? 18 : 5,
                    decoration: BoxDecoration(
                      color: (_spotlightPage.round() == i) ? JnanaColors.gold : JnanaColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Seven Pillars Visual Story Shelf
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 26, hPad, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  JnanaStrings.pillarsOverline(lang),
                  style: textTheme.headlineSmall?.copyWith(fontSize: 19),
                ),
                const SizedBox(height: 2),
                Text(
                  JnanaStrings.pillarsSubtitle(lang),
                  style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 184,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              scrollDirection: Axis.horizontal,
              itemCount: kPillars.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final p = kPillars[i];
                final count = store.countForDomain(p.domain);
                return SizedBox(
                  width: 164,
                  child: FluidTapScale(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => widget.onSelectDomain(p.domain),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(p.asset, fit: BoxFit.cover),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x20080B10), Color(0xEB080B10)],
                                stops: [0.18, 1.0],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.58),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontFamily: JnanaFonts.mono,
                                        color: JnanaColors.gold,
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  p.sanskrit,
                                  style: const TextStyle(
                                    fontFamily: JnanaFonts.devanagari,
                                    fontSize: 12,
                                    color: JnanaColors.gold,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  p.displayDomain(lang),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: JnanaFonts.display,
                                    fontFamilyFallback: JnanaFonts.displayFallback,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.18,
                                    color: JnanaColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Chrono-Arc Timeline
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 26, hPad, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  JnanaStrings.timelineOverline(lang),
                  style: textTheme.headlineSmall?.copyWith(fontSize: 19),
                ),
                const SizedBox(height: 4),
                Text(JnanaStrings.timelineSubtitle(lang), style: textTheme.bodyMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final chip in [
                      ('all', JnanaStrings.t(lang, 'सभी युग', 'All Eras')),
                      ('bce', JnanaStrings.t(lang, 'ईसा पूर्व', 'BCE')),
                      ('ce', JnanaStrings.t(lang, '1–1750 ई.', '1–1750 CE')),
                      ('modern', JnanaStrings.t(lang, 'आधुनिक', 'Modern')),
                    ])
                      ChoiceChip(
                        label: Text(chip.$2, style: const TextStyle(fontSize: 12)),
                        selected: _eraFilter == chip.$1,
                        selectedColor: JnanaColors.goldSoft,
                        backgroundColor: JnanaColors.surface,
                        side: BorderSide(
                          color: _eraFilter == chip.$1 ? JnanaColors.gold : JnanaColors.border,
                        ),
                        onSelected: (_) => setState(() => _eraFilter = chip.$1),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 186,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              scrollDirection: Axis.horizontal,
              itemCount: timeline.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final e = timeline[i];
                return SizedBox(
                  width: 236,
                  child: FluidTapScale(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => openFolioReader(
                      context,
                      store,
                      e,
                      onOpenLabs: () => widget.onJumpTab(2),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: JnanaColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: JnanaColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.displayEra(lang),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: JnanaFonts.mono,
                                    fontSize: 11,
                                    color: JnanaColors.gold,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  e.displayType(lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: JnanaColors.traditionFg(e.tradition),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            e.displayTitle(lang),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: JnanaFonts.display,
                              fontFamilyFallback: JnanaFonts.displayFallback,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                              color: JnanaColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            e.displayDomain(lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: JnanaColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: JnanaLayout.bottomNavClearance(context)),
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: JnanaFonts.display,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: JnanaColors.gold,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(fontSize: 10.5, color: JnanaColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
