import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/celestial_painter.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class CosmosView extends StatefulWidget {
  const CosmosView({
    super.key,
    required this.store,
    required this.onSelectDomain,
    required this.onJumpTab,
  });

  final ArchiveStore store;
  final ValueChanged<String> onSelectDomain;
  final ValueChanged<int> onJumpTab;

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
    _spotlightCtrl = PageController(viewportFraction: 0.84)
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
    final featured = store.featuredEntries;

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

    return CustomScrollView(
      slivers: [
        // Dramatic Full-Bleed Cinematic Hero Header
        SliverToBoxAdapter(
          child: SizedBox(
            height: 410,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/hero_cosmos.jpg',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0.35, 0),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x99090C11),
                        Color(0x44090C11),
                        Color(0xCC090C11),
                        JnanaColors.obsidian,
                      ],
                      stops: [0.0, 0.34, 0.78, 1.0],
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xDD090C11),
                        Color(0x66090C11),
                        Color(0x00090C11),
                      ],
                      stops: [0.0, 0.56, 1.0],
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _orbitCtrl,
                  builder: (_, _) => CustomPaint(
                    painter: CelestialAstrolabePainter(_orbitCtrl.value),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                            const SizedBox(width: 10),
                            const Text(
                              'JÑĀNA  ·  ज्ञान',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.6,
                                color: JnanaColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withValues(alpha: 0.45),
                              ),
                              onPressed: _openSurprise,
                              tooltip: 'Surprise Folio',
                              icon: const Icon(
                                Icons.shuffle_rounded,
                                size: 19,
                                color: JnanaColors.gold,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          'VEDA · VIJÑĀNA · ANANTA',
                          style: textTheme.labelSmall?.copyWith(
                            color: JnanaColors.gold,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Infinite archive of\nVedic & modern science.',
                          style: textTheme.displaySmall,
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Text(
                            '72 curated scriptures, treatises, scientific breakthroughs, case studies, and interactive labs — grounded in scholarly rigor.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: JnanaColors.textPrimary.withValues(alpha: 0.8),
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
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              ),
                              onPressed: () => widget.onJumpTab(1),
                              icon: const Icon(Icons.menu_book_rounded, size: 18),
                              label: const Text('Enter Library'),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: JnanaColors.textPrimary,
                                side: const BorderSide(color: JnanaColors.goldLine),
                                backgroundColor: Colors.black.withValues(alpha: 0.3),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              onPressed: () => widget.onJumpTab(2),
                              icon: const Icon(Icons.science_rounded, size: 18),
                              label: const Text('Live Labs'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Compact Metrics Strip
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
            child: Row(
              children: [
                _StatCell('${store.allEntries.where((e) => e.type == 'Scripture').length}', 'Scriptures'),
                _StatCell('${store.allEntries.where((e) => e.type == 'Treatise' || e.type == 'Book').length}', 'Books'),
                _StatCell('${store.caseStudies.length}', 'Cases'),
                _StatCell('${store.cheatCodes.length}', 'Cheat Codes'),
              ],
            ),
          ),
        ),

        // Featured Cinematic Carousel
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Featured Syntheses', style: textTheme.headlineSmall),
                TextButton(
                  onPressed: () => widget.onJumpTab(1),
                  child: const Text('See all →', style: TextStyle(color: JnanaColors.gold)),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 238,
            child: PageView.builder(
              controller: _spotlightCtrl,
              itemCount: featured.length,
              itemBuilder: (context, i) {
                final e = featured[i];
                final dist = (_spotlightPage - i).abs().clamp(0.0, 1.0);
                final scale = 1.0 - (dist * 0.06);
                final rigor = JnanaColors.rigorStyle(e.rigor);
                return Transform.scale(
                  scale: scale,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => openFolioReader(
                        context,
                        store,
                        e,
                        heroTag: 'spot-${e.id}',
                        onOpenLabs: () => widget.onJumpTab(2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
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
                                    Color(0x28090C11),
                                    Color(0xB8090C11),
                                    Color(0xF0090C11),
                                  ],
                                  stops: [0.0, 0.52, 1.0],
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.14),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      PillBadge(
                                        label: e.tradition,
                                        background: JnanaColors.traditionBg(e.tradition),
                                        foreground: JnanaColors.traditionFg(e.tradition),
                                      ),
                                      const SizedBox(width: 6),
                                      PillBadge(
                                        label: rigor.$3,
                                        background: rigor.$1,
                                        foreground: rigor.$2,
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    e.era,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11.5,
                                      color: JnanaColors.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    e.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 5),
                                  RichProseText(
                                    e.summary,
                                    maxLines: 2,
                                    style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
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

        // Seven Pillars Visual Story Shelf
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            child: Text('Seven Pillars of Inquiry', style: textTheme.headlineSmall),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 176,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: kPillars.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final p = kPillars[i];
                final count = store.countForDomain(p.domain);
                return SizedBox(
                  width: 158,
                  child: InkWell(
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
                                colors: [Color(0x22090C11), Color(0xE8090C11)],
                                stops: [0.2, 1.0],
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
                                      color: Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontFamily: 'monospace',
                                        color: JnanaColors.gold,
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  p.sanskrit,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: JnanaColors.gold,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  p.domain,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'serif',
                                    fontSize: 14,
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
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Chrono-Arc of Discovery', style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('From 1500 BCE hymns to 21st-century science.', style: textTheme.bodyMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final chip in [('all', 'All Eras'), ('bce', 'BCE'), ('ce', '1–1750 CE'), ('modern', 'Modern')])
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
            height: 152,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: timeline.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final e = timeline[i];
                return SizedBox(
                  width: 224,
                  child: InkWell(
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
                                  e.era,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11.5,
                                    color: JnanaColors.gold,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                e.type,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: JnanaColors.traditionFg(e.tradition),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            e.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: JnanaColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            e.domain,
                            style: const TextStyle(fontSize: 11.5, color: JnanaColors.textMuted),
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
        const SliverToBoxAdapter(child: SizedBox(height: 116)),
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
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: JnanaColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: JnanaColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'serif',
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: JnanaColors.gold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: JnanaColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
