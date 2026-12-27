import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/rich_prose.dart';

Future<void> openFolioReader(
  BuildContext context,
  ArchiveStore store,
  KnowledgeEntry entry, {
  String? heroTag,
  VoidCallback? onOpenLabs,
}) {
  HapticFeedback.selectionClick();
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, animation, _) => FadeTransition(
        opacity: animation,
        child: FolioReaderScreen(
          store: store,
          entry: entry,
          heroTag: heroTag,
          onOpenLabs: onOpenLabs,
        ),
      ),
    ),
  );
}

class FolioReaderScreen extends StatelessWidget {
  const FolioReaderScreen({
    super.key,
    required this.store,
    required this.entry,
    this.heroTag,
    this.onOpenLabs,
  });

  final ArchiveStore store;
  final KnowledgeEntry entry;
  final String? heroTag;
  final VoidCallback? onOpenLabs;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rigor = JnanaColors.rigorStyle(entry.rigor);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final isSaved = store.bookmarks.contains(entry.id);
        final isRead = store.readIds.contains(entry.id);
        final relatedEntries = entry.related
            .map(store.byId)
            .whereType<KnowledgeEntry>()
            .toList();

        return Scaffold(
          backgroundColor: JnanaColors.obsidian,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 270,
                pinned: true,
                stretch: true,
                backgroundColor: JnanaColors.obsidian,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.56),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.56),
                      ),
                      onPressed: () async {
                        HapticFeedback.lightImpact();
                        final added = await store.toggleBookmark(entry.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(added
                                  ? 'Saved to Sanctuary'
                                  : 'Removed from Sanctuary'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: isSaved ? JnanaColors.gold : JnanaColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: heroTag ?? 'folio-${entry.id}',
                        child: Image.asset(
                          entry.artworkAsset,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x66090C11),
                              Color(0x33090C11),
                              Color(0xEE090C11),
                              JnanaColors.obsidian,
                            ],
                            stops: [0.0, 0.35, 0.84, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                PillBadge(
                                  label: entry.tradition,
                                  background: JnanaColors.traditionBg(entry.tradition),
                                  foreground: JnanaColors.traditionFg(entry.tradition),
                                ),
                                PillBadge(
                                  label: entry.type,
                                  background: Colors.white.withValues(alpha: 0.1),
                                  foreground: JnanaColors.textPrimary,
                                ),
                                PillBadge(
                                  label: rigor.$3,
                                  background: rigor.$1,
                                  foreground: rigor.$2,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(entry.title, style: textTheme.headlineMedium),
                            const SizedBox(height: 4),
                            Text(
                              '${entry.script.isNotEmpty ? '${entry.script} · ' : ''}${entry.era}',
                              style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                sliver: SliverList.list(
                  children: [
                    Text(
                      '${entry.author}  ·  ${entry.domain}',
                      style: textTheme.labelSmall?.copyWith(
                        color: JnanaColors.gold,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    RichProseText(
                      entry.summary,
                      style: textTheme.bodyLarge,
                    ),
                    if (entry.verse.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: JnanaColors.goldSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: const Border(
                            left: BorderSide(color: JnanaColors.gold, width: 3.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PRIMARY VERSE · FORMULA · PATTERN',
                              style: textTheme.labelSmall?.copyWith(
                                color: JnanaColors.gold,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.verse,
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 17.5,
                                height: 1.45,
                              ),
                            ),
                            if (entry.verseTrans.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              RichProseText(
                                entry.verseTrans,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _InsightPanel(
                      title: 'CLASSICAL / CORE INSIGHT',
                      accent: JnanaColors.gold,
                      body: entry.classicalInsight.isNotEmpty
                          ? entry.classicalInsight
                          : entry.summary,
                    ),
                    const SizedBox(height: 14),
                    _InsightPanel(
                      title: 'MODERN SCIENCE BRIDGE',
                      accent: JnanaColors.teal,
                      body: entry.modernLink.isNotEmpty
                          ? entry.modernLink
                          : 'Add your own cross-epoch bridge notes from Sanctuary.',
                    ),
                    if (entry.rigorNote.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _InsightPanel(
                        title: 'EPISTEMIC RIGOR CHECK',
                        accent: JnanaColors.saffron,
                        body: entry.rigorNote,
                        tinted: true,
                      ),
                    ],
                    if (entry.takeaways.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text('Key Takeaways & Protocol', style: textTheme.titleLarge),
                      const SizedBox(height: 10),
                      for (final t in entry.takeaways)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 5, right: 10),
                                child: Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 13,
                                  color: JnanaColors.gold,
                                ),
                              ),
                              Expanded(
                                child: RichProseText(
                                  t,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: JnanaColors.textPrimary.withValues(alpha: 0.9),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (entry.labType != null && onOpenLabs != null) ...[
                      const SizedBox(height: 18),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          onOpenLabs!();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: JnanaColors.goldSoft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: JnanaColors.goldLine),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.science_rounded, color: JnanaColors.gold),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Interactive Lab Available',
                                      style: textTheme.titleMedium?.copyWith(
                                        color: JnanaColors.gold,
                                      ),
                                    ),
                                    const Text(
                                      'Test this principle hands-on inside the Labs tab.',
                                      style: TextStyle(fontSize: 12.5, color: JnanaColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_rounded, color: JnanaColors.gold),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (relatedEntries.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      Text(
                        'CONNECTED INFINITE TRAIL',
                        style: textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.2,
                          color: JnanaColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final rel in relatedEntries)
                            ActionChip(
                              backgroundColor: JnanaColors.surface,
                              side: const BorderSide(color: JnanaColors.border),
                              label: Text(
                                '${rel.title.split('—').first.trim()} →',
                                style: const TextStyle(fontSize: 12.5, color: JnanaColors.textPrimary),
                              ),
                              onPressed: () => openFolioReader(
                                context,
                                store,
                                rel,
                                onOpenLabs: onOpenLabs,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: JnanaColors.surface,
                border: Border(top: BorderSide(color: JnanaColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isRead ? JnanaColors.sage : JnanaColors.textPrimary,
                        side: BorderSide(
                          color: isRead ? JnanaColors.sage : JnanaColors.border,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        final done = await store.toggleRead(entry.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(done ? 'Marked completed' : 'Marked unread'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        isRead ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                        size: 18,
                      ),
                      label: Text(isRead ? 'Completed' : 'Mark Read'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: JnanaColors.border),
                      padding: const EdgeInsets.all(12),
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${entry.title} (${entry.era})\n${entry.summary}\n${entry.verse}\nModern Bridge: ${entry.modernLink}',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Folio summary copied')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  ),
                  if (relatedEntries.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: JnanaColors.gold,
                        foregroundColor: const Color(0xFF141008),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onPressed: () => openFolioReader(
                        context,
                        store,
                        relatedEntries.first,
                        onOpenLabs: onOpenLabs,
                      ),
                      icon: const Icon(Icons.explore_rounded, size: 18),
                      label: const Text('Next'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InsightPanel extends StatelessWidget {
  const _InsightPanel({
    required this.title,
    required this.accent,
    required this.body,
    this.tinted = false,
  });

  final String title;
  final Color accent;
  final String body;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tinted ? accent.withValues(alpha: 0.12) : JnanaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tinted ? accent.withValues(alpha: 0.35) : JnanaColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          RichProseText(
            body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.56,
              color: JnanaColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
