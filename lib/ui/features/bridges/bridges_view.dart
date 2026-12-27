import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class BridgesView extends StatefulWidget {
  const BridgesView({super.key, required this.store, required this.onOpenLabs});
  final ArchiveStore store;
  final VoidCallback onOpenLabs;

  @override
  State<BridgesView> createState() => _BridgesViewState();
}

class _BridgesViewState extends State<BridgesView> {
  int _mode = 0; // 0 = Concept Bridges, 1 = Case Studies
  int _selectedBridge = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bridges = widget.store.bridges;
    final cases = widget.store.caseStudies;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 118),
        children: [
          Text(
            _mode == 0 ? 'सेतु · SEMANTIC LEXICON' : 'प्रयोग · EMPIRICAL DOSSIERS',
            style: textTheme.labelSmall?.copyWith(color: JnanaColors.gold, letterSpacing: 1.5),
          ),
          Text(_mode == 0 ? 'Concept Bridges' : 'Case Studies', style: textTheme.headlineMedium),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text('Bridges (${bridges.length})')),
              ButtonSegment(value: 1, label: Text('Cases (${cases.length})')),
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
          const SizedBox(height: 18),
          if (_mode == 0 && bridges.isNotEmpty)
            _buildBridgeExplorer(context, bridges)
          else
            _buildCaseList(context, cases),
        ],
      ),
    );
  }

  Widget _buildBridgeExplorer(BuildContext context, List<ConceptBridge> bridges) {
    final b = bridges[_selectedBridge.clamp(0, bridges.length - 1)];
    final rig = JnanaColors.rigorStyle(b.rigor);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                label: Text('${item.term} · ${item.sanskrit}', style: const TextStyle(fontSize: 12.5)),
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
          child: Container(
            key: ValueKey(b.id),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: JnanaColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: JnanaColors.border),
            ),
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
                            b.source.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              color: JnanaColors.gold,
                              letterSpacing: 0.9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('${b.term}  ${b.sanskrit}', style: textTheme.displaySmall?.copyWith(fontSize: 28)),
                        ],
                      ),
                    ),
                    PillBadge(label: rig.$3, background: rig.$1, foreground: rig.$2),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${b.gloss}  ↔  ${b.modern}',
                  style: textTheme.bodyMedium?.copyWith(color: JnanaColors.textPrimary),
                ),
                const SizedBox(height: 18),
                _BridgeBlock(
                  label: 'VEDIC MEANING',
                  accent: JnanaColors.gold,
                  text: b.vedicDesc,
                ),
                const SizedBox(height: 12),
                _BridgeBlock(
                  label: 'MODERN SCIENCE COUNTERPART',
                  accent: JnanaColors.teal,
                  text: b.modernDesc,
                ),
                const SizedBox(height: 12),
                _BridgeBlock(
                  label: 'EPISTEMIC BOUNDARY',
                  accent: JnanaColors.saffron,
                  text: b.limit,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCaseList(BuildContext context, List<KnowledgeEntry> cases) {
    return Column(
      children: [
        for (final c in cases)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InkWell(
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
                        height: 118,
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
                                  colors: [Color(0x30090C11), Color(0xEE11161F)],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              top: 12,
                              child: PillBadge(
                                label: JnanaColors.rigorStyle(c.rigor).$3,
                                background: JnanaColors.rigorStyle(c.rigor).$1,
                                foreground: JnanaColors.rigorStyle(c.rigor).$2,
                              ),
                            ),
                            Positioned(
                              right: 14,
                              top: 15,
                              child: Text(
                                c.era,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: JnanaColors.gold,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              right: 14,
                              bottom: 10,
                              child: Text(
                                c.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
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
                              c.summary,
                              maxLines: 3,
                              style: const TextStyle(fontSize: 13, height: 1.48, color: JnanaColors.textMuted),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.verse,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: JnanaColors.teal,
                              ),
                            ),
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
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.9, color: accent),
          ),
          const SizedBox(height: 5),
          RichProseText(
            text,
            style: const TextStyle(fontSize: 13.5, height: 1.5, color: JnanaColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
