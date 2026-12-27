import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/l10n/jnana_strings.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/fluid_motion.dart';
import '../../core/widgets/language_pill.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class BridgesView extends StatefulWidget {
  const BridgesView({
    super.key,
    required this.store,
    required this.onOpenLabs,
    this.scrollController,
  });

  final ArchiveStore store;
  final VoidCallback onOpenLabs;
  final ScrollController? scrollController;

  @override
  State<BridgesView> createState() => _BridgesViewState();
}

class _BridgesViewState extends State<BridgesView> {
  int _mode = 0; // 0 = Concept Bridges, 1 = Case Studies
  int _selectedBridge = 0;
  String _rigorFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = JnanaLayout.horizontalPadding(context);
    final store = widget.store;
    final lang = store.language;
    final bridges = store.bridges;
    final allCases = store.caseStudies;
    final cases = _rigorFilter == 'All'
        ? allCases
        : allCases.where((c) => c.rigor == _rigorFilter).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, JnanaLayout.bottomNavClearance(context)),
        children: [
          FluidEntrance(
            offsetY: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _mode == 0
                                ? JnanaStrings.bridgesOverline(lang)
                                : JnanaStrings.t(lang, 'प्रकरण अध्ययन डोज़ियर', 'EMPIRICAL DOSSIERS'),
                            style: textTheme.labelSmall?.copyWith(color: JnanaColors.gold, letterSpacing: 1.3),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _mode == 0
                                ? JnanaStrings.bridgesTitle(lang)
                                : JnanaStrings.t(lang, 'प्रमाणित प्रकरण अध्ययन', 'Verified Case Studies'),
                            style: textTheme.headlineMedium?.copyWith(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    LanguagePillBar(store: store, compact: true),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                      value: 0,
                      label: Text(
                        '${JnanaStrings.t(lang, 'ज्ञान-सेतु', 'Bridges')} (${bridges.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text(
                        '${JnanaStrings.t(lang, 'प्रकरण', 'Cases')} (${allCases.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  selected: {_mode},
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) return JnanaColors.goldSoft;
                      return JnanaColors.surface;
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) return JnanaColors.gold;
                      return JnanaColors.textMuted;
                    }),
                  ),
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            child: (_mode == 0 && bridges.isNotEmpty)
                ? _buildBridgeExplorer(context, bridges, lang)
                : _buildCaseList(context, cases, lang),
          ),
        ],
      ),
    );
  }

  Widget _buildBridgeExplorer(BuildContext context, List<ConceptBridge> bridges, AppLanguage lang) {
    final b = bridges[_selectedBridge.clamp(0, bridges.length - 1)];
    final rig = JnanaColors.rigorStyle(b.rigor);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      key: const ValueKey('mode-bridges'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          JnanaStrings.bridgesSubtitle(lang),
          style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: bridges.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final item = bridges[i];
              final sel = i == _selectedBridge;
              return ChoiceChip(
                label: Text(
                  '${item.displayTerm(lang)} · ${item.sanskrit}',
                  style: const TextStyle(fontSize: 12),
                ),
                selected: sel,
                selectedColor: JnanaColors.goldSoft,
                backgroundColor: JnanaColors.surface,
                side: BorderSide(color: sel ? JnanaColors.gold : JnanaColors.border),
                onSelected: (_) => setState(() => _selectedBridge = i),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: Container(
            key: ValueKey('${b.id}-${lang.name}'),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: JnanaColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: JnanaColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PillBadge(
                      label: JnanaStrings.rigorLabel(lang, b.rigor),
                      background: rig.$1,
                      foreground: rig.$2,
                    ),
                    Text(
                      b.displaySource(lang).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: JnanaColors.gold,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${b.displayTerm(lang)}  ${b.sanskrit}',
                  style: textTheme.displaySmall?.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 6),
                Text(
                  '${b.displayGloss(lang)}  ↔  ${b.displayModern(lang)}',
                  style: textTheme.bodyMedium?.copyWith(color: JnanaColors.textPrimary),
                ),
                const SizedBox(height: 18),
                _BridgeBlock(
                  label: JnanaStrings.classicalSourceLabel(lang),
                  accent: JnanaColors.gold,
                  text: b.displayVedicDesc(lang),
                ),
                const SizedBox(height: 12),
                _BridgeBlock(
                  label: JnanaStrings.modernModelLabel(lang),
                  accent: JnanaColors.teal,
                  text: b.displayModernDesc(lang),
                ),
                const SizedBox(height: 12),
                _BridgeBlock(
                  label: JnanaStrings.boundaryNoteLabel(lang),
                  accent: JnanaColors.saffron,
                  text: b.displayLimit(lang),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCaseList(BuildContext context, List<KnowledgeEntry> cases, AppLanguage lang) {
    return Column(
      key: const ValueKey('mode-cases'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final opt in [
              ('All', JnanaStrings.filterAll(lang)),
              ('Verified', JnanaStrings.rigorLabel(lang, 'Verified')),
              ('Parallel', JnanaStrings.rigorLabel(lang, 'Parallel')),
              ('Caution', JnanaStrings.rigorLabel(lang, 'Caution')),
            ])
              ChoiceChip(
                label: Text(opt.$2, style: const TextStyle(fontSize: 12)),
                selected: _rigorFilter == opt.$1,
                selectedColor: JnanaColors.goldSoft,
                backgroundColor: JnanaColors.surface,
                side: BorderSide(
                  color: _rigorFilter == opt.$1 ? JnanaColors.gold : JnanaColors.border,
                ),
                onSelected: (_) => setState(() => _rigorFilter = opt.$1),
              ),
          ],
        ),
        const SizedBox(height: 14),
        for (final c in cases)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: FluidTapScale(
              borderRadius: BorderRadius.circular(20),
              onTap: () => openFolioReader(
                context,
                widget.store,
                c,
                heroTag: 'case-${c.id}',
                onOpenLabs: widget.onOpenLabs,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: JnanaColors.surface,
                    border: Border.all(color: JnanaColors.border),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 136,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Hero(
                              tag: 'case-${c.id}',
                              child: Image.asset(c.artworkAsset, fit: BoxFit.cover),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0x30080B10), Color(0xF010151F)],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              top: 12,
                              right: 14,
                              child: Row(
                                children: [
                                  PillBadge(
                                    label: JnanaStrings.rigorLabel(lang, c.rigor),
                                    background: JnanaColors.rigorStyle(c.rigor).$1,
                                    foreground: JnanaColors.rigorStyle(c.rigor).$2,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      c.displayEra(lang),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontFamily: JnanaFonts.mono,
                                        fontSize: 10.5,
                                        color: JnanaColors.gold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: 14,
                              right: 14,
                              bottom: 10,
                              child: Text(
                                c.displayTitle(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichProseText(
                              c.cardSummary(lang),
                              maxLines: 3,
                              style: const TextStyle(fontSize: 13, height: 1.48, color: JnanaColors.textMuted),
                            ),
                            if (c.displaySourceRef(lang).isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                c.displaySourceRef(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: JnanaFonts.mono,
                                  fontSize: 11,
                                  color: JnanaColors.teal,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BridgeBlock extends StatelessWidget {
  const _BridgeBlock({required this.label, required this.accent, required this.text});
  final String label;
  final Color accent;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: accent),
          ),
          const SizedBox(height: 5),
          RichProseText(
            text,
            codeForeground: accent,
            style: const TextStyle(fontSize: 13.5, height: 1.52, color: JnanaColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
