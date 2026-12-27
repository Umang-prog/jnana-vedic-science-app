import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class SanctuaryView extends StatelessWidget {
  const SanctuaryView({
    super.key,
    required this.store,
    required this.onOpenLabs,
    this.scrollController,
  });

  final ArchiveStore store;
  final VoidCallback onOpenLabs;
  final ScrollController? scrollController;

  void _openAddCustomSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final scriptCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final eraCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();
    final verseCtrl = TextEditingController();
    final bridgeCtrl = TextEditingController();
    String tradition = 'Bridge';
    String type = 'Book';
    String domain = 'Cosmology & Physics';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: JnanaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add to Infinite Archive', style: Theme.of(ctx).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  const Text(
                    'Save your own scripture, book, paper, or mental-model cheat code on-device.',
                    style: TextStyle(fontSize: 12.5, color: JnanaColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *')),
                  const SizedBox(height: 10),
                  TextField(controller: scriptCtrl, decoration: const InputDecoration(labelText: 'Sanskrit / Subtitle')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: tradition,
                          decoration: const InputDecoration(labelText: 'Tradition'),
                          items: const [
                            DropdownMenuItem(value: 'Vedic', child: Text('Vedic')),
                            DropdownMenuItem(value: 'Modern Science', child: Text('Modern')),
                            DropdownMenuItem(value: 'Bridge', child: Text('Bridge')),
                          ],
                          onChanged: (v) => setSheet(() => tradition = v ?? 'Bridge'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: const [
                            DropdownMenuItem(value: 'Scripture', child: Text('Scripture')),
                            DropdownMenuItem(value: 'Treatise', child: Text('Treatise')),
                            DropdownMenuItem(value: 'Book', child: Text('Book')),
                            DropdownMenuItem(value: 'Case Study', child: Text('Case Study')),
                            DropdownMenuItem(value: 'Cheat Code', child: Text('Cheat Code')),
                          ],
                          onChanged: (v) => setSheet(() => type = v ?? 'Book'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: domain,
                    decoration: const InputDecoration(labelText: 'Domain'),
                    items: const [
                      DropdownMenuItem(value: 'Cosmology & Physics', child: Text('Cosmology & Physics')),
                      DropdownMenuItem(value: 'Mathematics & Computation', child: Text('Mathematics & Computation')),
                      DropdownMenuItem(value: 'Consciousness & Mind', child: Text('Consciousness & Mind')),
                      DropdownMenuItem(value: 'Medicine & Biology', child: Text('Medicine & Biology')),
                      DropdownMenuItem(value: 'Linguistics & Logic', child: Text('Linguistics & Logic')),
                      DropdownMenuItem(value: 'Acoustics & Architecture', child: Text('Acoustics & Architecture')),
                      DropdownMenuItem(value: 'Systems & Strategy', child: Text('Systems & Strategy')),
                    ],
                    onChanged: (v) => setSheet(() => domain = v ?? 'Cosmology & Physics'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: authorCtrl, decoration: const InputDecoration(labelText: 'Author / Ṛṣi'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: eraCtrl, decoration: const InputDecoration(labelText: 'Era'))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: summaryCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Summary *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: verseCtrl,
                    decoration: const InputDecoration(labelText: 'Verse / Formula / Cheat Code'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bridgeCtrl,
                    decoration: const InputDecoration(labelText: 'Vedic ↔ Modern Bridge Note'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: JnanaColors.gold,
                        foregroundColor: const Color(0xFF141008),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty || summaryCtrl.text.trim().isEmpty) return;
                        final created = await store.addCustomEntry(
                          title: titleCtrl.text,
                          script: scriptCtrl.text,
                          tradition: tradition,
                          type: type,
                          domain: domain,
                          author: authorCtrl.text,
                          era: eraCtrl.text,
                          summary: summaryCtrl.text,
                          verse: verseCtrl.text,
                          modernLink: bridgeCtrl.text,
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          openFolioReader(context, store, created, onOpenLabs: onOpenLabs);
                        }
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Save Folio'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = JnanaLayout.horizontalPadding(context);
    final pct = (store.coverageFraction * 100).round();
    final saved = store.bookmarkedEntries;

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, JnanaLayout.bottomNavClearance(context)),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'अध्ययन · PERSONAL READING ROOM',
                      style: textTheme.labelSmall?.copyWith(color: JnanaColors.gold, letterSpacing: 1.5),
                    ),
                    Text('Sanctuary', style: textTheme.headlineMedium),
                  ],
                ),
              ),
              IconButton.outlined(
                tooltip: 'Copy personal archive JSON',
                style: IconButton.styleFrom(side: const BorderSide(color: JnanaColors.border)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: store.exportPersonalJson()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Personal Sanctuary JSON copied')),
                  );
                },
                icon: const Icon(Icons.ios_share_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: JnanaColors.goldSoft,
                  foregroundColor: JnanaColors.gold,
                  side: const BorderSide(color: JnanaColors.goldLine),
                ),
                onPressed: () => _openAddCustomSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Progress Summary Card with Circular Coverage Indicator
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: JnanaColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: JnanaColors.border),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: store.coverageFraction,
                        strokeWidth: 6,
                        backgroundColor: JnanaColors.surfaceRaised,
                        valueColor: const AlwaysStoppedAnimation(JnanaColors.gold),
                      ),
                      Center(
                        child: Text(
                          '$pct%',
                          style: const TextStyle(
                            fontFamily: JnanaFonts.mono,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: JnanaColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      _MiniMetric('${saved.length}', 'Saved'),
                      _MiniMetric('${store.readIds.length}', 'Completed'),
                      _MiniMetric('${store.customEntries.length}', 'Custom'),
                      _MiniMetric('${store.allEntries.length}', 'Total'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),
          Text('${store.paths.length} Guided Reading Paths', style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          for (final p in store.paths)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: JnanaColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: JnanaColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: PillBadge(
                            label: p.duration,
                            background: JnanaColors.goldSoft,
                            foreground: JnanaColors.gold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${p.ids.where(store.readIds.contains).length}/${p.ids.length} read',
                          style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 11.5, color: JnanaColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(p.title, style: textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(p.desc, style: textTheme.bodyMedium?.copyWith(fontSize: 12.5)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final id in p.ids)
                          if (store.byId(id) != null)
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => openFolioReader(
                                context,
                                store,
                                store.byId(id)!,
                                onOpenLabs: onOpenLabs,
                              ),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.sizeOf(context).width - 80,
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: store.readIds.contains(id)
                                      ? JnanaColors.sageSoft
                                      : JnanaColors.obsidian,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: store.readIds.contains(id)
                                        ? JnanaColors.sage
                                        : JnanaColors.border,
                                  ),
                                ),
                                child: Text(
                                  '${store.readIds.contains(id) ? '✓ ' : ''}${store.byId(id)!.title.split('—').first.trim()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5, color: JnanaColors.textPrimary),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 20),
          Text('Bookmarked Folios (${saved.length})', style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (saved.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: JnanaColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: JnanaColors.border),
              ),
              child: const Text(
                'Bookmark any scripture, book, case study, or cheat code to collect it here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: JnanaColors.textMuted, fontSize: 13),
              ),
            )
          else
            for (final e in saved)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: JnanaColors.border),
                  ),
                  tileColor: JnanaColors.surface,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(e.artworkAsset, width: 46, height: 46, fit: BoxFit.cover),
                  ),
                  title: Text(
                    e.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: JnanaFonts.display,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    '${e.type} · ${e.era}',
                    style: const TextStyle(fontSize: 12, color: JnanaColors.textMuted),
                  ),
                  trailing: e.isCustom
                      ? IconButton(
                          tooltip: 'Delete custom folio',
                          icon: const Icon(Icons.delete_outline_rounded, size: 19, color: JnanaColors.saffron),
                          onPressed: () => store.deleteCustomEntry(e.id),
                        )
                      : const Icon(Icons.chevron_right_rounded, color: JnanaColors.gold),
                  onTap: () => openFolioReader(context, store, e, onOpenLabs: onOpenLabs),
                ),
              ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: JnanaFonts.display,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: JnanaColors.textPrimary,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11.5, color: JnanaColors.textMuted)),
      ],
    );
  }
}
