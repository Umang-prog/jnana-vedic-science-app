import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/l10n/jnana_strings.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/language_pill.dart';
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
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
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

class FolioReaderScreen extends StatefulWidget {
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
  State<FolioReaderScreen> createState() => _FolioReaderScreenState();
}

class _FolioReaderScreenState extends State<FolioReaderScreen> {
  final _scrollCtrl = ScrollController();
  double _progress = 0.0;
  double _fontScale = 1.0;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_scrollCtrl.offset / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() > 0.01) {
      setState(() => _progress = next);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  int _estimateMinutes(KnowledgeEntry e, AppLanguage lang) {
    final words =
        '${e.displaySummary(lang)} ${e.displayClassicalInsight(lang)} ${e.displayModernLink(lang)} ${e.displayRigorNote(lang)} ${e.displayTakeaways(lang).join(' ')}'
            .split(RegExp(r'\s+'))
            .length;
    return (words / 135).ceil().clamp(2, 12);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final store = widget.store;
    final rigor = JnanaColors.rigorStyle(entry.rigor);
    final hPad = JnanaLayout.horizontalPadding(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final lang = store.language;
        final mins = _estimateMinutes(entry, lang);
        final paper = store.parchmentMode;
        final bg = paper ? JnanaColors.parchmentBg : JnanaColors.obsidian;
        final surface = paper ? JnanaColors.parchmentSurface : JnanaColors.surface;
        final border = paper ? JnanaColors.parchmentBorder : JnanaColors.border;
        final ink = paper ? JnanaColors.parchmentText : JnanaColors.textPrimary;
        final muted = paper ? JnanaColors.parchmentMuted : JnanaColors.textMuted;
        final gold = paper ? JnanaColors.parchmentGold : JnanaColors.gold;
        final teal = paper ? JnanaColors.parchmentTeal : JnanaColors.teal;

        final isSaved = store.bookmarks.contains(entry.id);
        final isRead = store.readIds.contains(entry.id);
        final relatedEntries = entry.related
            .map(store.byId)
            .whereType<KnowledgeEntry>()
            .toList();

        final primaryTitle = entry.primaryTitle(lang);
        final secondaryTitle = entry.secondaryTitle(lang);
        final summary = entry.displaySummary(lang);
        final verseTrans = entry.displayVerseTrans(lang);
        final classicalInsight = entry.displayClassicalInsight(lang);
        final modernLink = entry.displayModernLink(lang);
        final rigorNote = entry.displayRigorNote(lang);
        final takeaways = entry.displayTakeaways(lang);

        return Scaffold(
          backgroundColor: bg,
          body: CustomScrollView(
            controller: _scrollCtrl,
            slivers: [
              SliverAppBar(
                expandedHeight: 292,
                pinned: true,
                stretch: true,
                backgroundColor: bg,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.56),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: JnanaColors.textPrimary),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.56),
                      ),
                      tooltip: JnanaStrings.t(lang, 'फ़ॉन्ट आकार', 'Text size'),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _fontScale = _fontScale >= 1.18 ? 0.94 : _fontScale + 0.12;
                        });
                      },
                      icon: const Icon(Icons.format_size_rounded, size: 19, color: JnanaColors.textPrimary),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.56),
                      ),
                      tooltip: paper
                          ? JnanaStrings.t(lang, 'रात्रि थीम', 'Obsidian Night')
                          : JnanaStrings.t(lang, 'ताड़पत्र थीम', 'Warm Parchment'),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        store.toggleParchmentMode();
                      },
                      icon: Icon(
                        paper ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        size: 19,
                        color: JnanaColors.gold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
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
                                  ? JnanaStrings.t(lang, 'संग्रह में सहेजा गया', 'Saved to Sanctuary')
                                  : JnanaStrings.t(lang, 'संग्रह से हटाया गया', 'Removed from Sanctuary')),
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
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 2.5,
                    backgroundColor: border.withValues(alpha: 0.35),
                    valueColor: AlwaysStoppedAnimation(gold),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: widget.heroTag ?? 'folio-${entry.id}',
                        child: Image.asset(
                          entry.artworkAsset,
                          fit: BoxFit.cover,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0x70080B10),
                              const Color(0x38080B10),
                              bg.withValues(alpha: 0.92),
                              bg,
                            ],
                            stops: const [0.0, 0.35, 0.84, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        left: hPad,
                        right: hPad,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                PillBadge(
                                  label: entry.displayTradition(lang),
                                  background: JnanaColors.traditionBg(entry.tradition),
                                  foreground: paper ? gold : JnanaColors.traditionFg(entry.tradition),
                                ),
                                PillBadge(
                                  label: entry.displayType(lang),
                                  background: paper
                                      ? Colors.black.withValues(alpha: 0.08)
                                      : Colors.white.withValues(alpha: 0.12),
                                  foreground: ink,
                                ),
                                PillBadge(
                                  label: JnanaStrings.rigorLabel(lang, entry.rigor),
                                  background: rigor.$1,
                                  foreground: paper ? ink : rigor.$2,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              primaryTitle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: ink),
                            ),
                            if (secondaryTitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                secondaryTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: JnanaFonts.display,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: ink.withValues(alpha: 0.76),
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              '${entry.script.isNotEmpty ? '${entry.script} · ' : ''}${entry.era} · ~$mins min',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 40),
                sliver: SliverList.list(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            '${entry.author}  ·  ${entry.displayDomain(lang)}'.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: gold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        LanguagePillBar(store: store, compact: true),
                      ],
                    ),
                    const SizedBox(height: 14),
                    RichProseText(
                      summary,
                      codeForeground: gold,
                      codeBackground: gold.withValues(alpha: 0.14),
                      style: TextStyle(
                        fontFamily: JnanaFonts.sans,
                        fontFamilyFallback: JnanaFonts.sansFallback,
                        fontSize: 15.2 * _fontScale,
                        height: 1.68,
                        color: ink,
                      ),
                    ),
                    if (entry.sourceRef.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: teal.withValues(alpha: paper ? 0.08 : 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: teal.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2, right: 10),
                              child: Icon(Icons.verified_outlined, size: 18, color: teal),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    JnanaStrings.sourceCitationTitle(lang),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                      color: teal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry.sourceRef,
                                    style: TextStyle(
                                      fontFamily: JnanaFonts.mono,
                                      fontSize: 12.2 * _fontScale,
                                      height: 1.48,
                                      color: ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (entry.verse.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: gold.withValues(alpha: paper ? 0.09 : 0.14),
                          borderRadius: BorderRadius.circular(18),
                          border: Border(
                            left: BorderSide(color: gold, width: 3.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              JnanaStrings.primaryVerseTitle(lang),
                              style: TextStyle(
                                fontSize: 10.5,
                                color: gold,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.verse,
                              style: TextStyle(
                                fontFamily: JnanaFonts.display,
                                fontFamilyFallback: JnanaFonts.displayFallback,
                                fontSize: 19 * _fontScale,
                                fontWeight: FontWeight.w600,
                                height: 1.48,
                                color: ink,
                              ),
                            ),
                            if (verseTrans.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              RichProseText(
                                verseTrans,
                                codeForeground: gold,
                                style: TextStyle(
                                  fontSize: 13.5 * _fontScale,
                                  fontStyle: FontStyle.italic,
                                  color: muted,
                                  height: 1.54,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _InsightPanel(
                      title: JnanaStrings.classicalInsightTitle(lang),
                      accent: gold,
                      surface: surface,
                      border: border,
                      ink: ink,
                      fontScale: _fontScale,
                      body: classicalInsight.isNotEmpty ? classicalInsight : summary,
                    ),
                    const SizedBox(height: 14),
                    _InsightPanel(
                      title: JnanaStrings.modernLinkTitle(lang),
                      accent: teal,
                      surface: surface,
                      border: border,
                      ink: ink,
                      fontScale: _fontScale,
                      body: modernLink.isNotEmpty
                          ? modernLink
                          : JnanaStrings.t(
                              lang,
                              'आप संग्रह से अपना आधुनिक विज्ञान सेतु जोड़ सकते हैं।',
                              'Add your own cross-epoch bridge notes from Sanctuary.',
                            ),
                    ),
                    if (rigorNote.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _InsightPanel(
                        title: JnanaStrings.epistemicTitle(lang),
                        accent: JnanaColors.saffron,
                        surface: surface,
                        border: border,
                        ink: ink,
                        fontScale: _fontScale,
                        body: rigorNote,
                        tinted: true,
                      ),
                    ],
                    if (takeaways.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Text(
                        JnanaStrings.cheatCodeTitle(lang),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ink),
                      ),
                      const SizedBox(height: 10),
                      for (final t in takeaways)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 5, right: 10),
                                child: Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 13,
                                  color: gold,
                                ),
                              ),
                              Expanded(
                                child: RichProseText(
                                  t,
                                  codeForeground: gold,
                                  style: TextStyle(
                                    color: ink.withValues(alpha: 0.92),
                                    fontSize: 14 * _fontScale,
                                    height: 1.56,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (entry.labType != null && widget.onOpenLabs != null) ...[
                      const SizedBox(height: 18),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onOpenLabs!();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: gold.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: gold.withValues(alpha: 0.45)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.science_rounded, color: gold),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      JnanaStrings.openLabButton(lang),
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: gold,
                                      ),
                                    ),
                                    Text(
                                      JnanaStrings.t(
                                        lang,
                                        'इस सिद्धांत को प्रयोग टैब में प्रत्यक्ष आज़माएँ।',
                                        'Test this principle hands-on inside the Labs tab.',
                                      ),
                                      style: TextStyle(fontSize: 12.5, color: muted),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_rounded, color: gold),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (relatedEntries.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      Text(
                        JnanaStrings.relatedTitle(lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final rel in relatedEntries)
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => openFolioReader(
                                context,
                                store,
                                rel,
                                onOpenLabs: widget.onOpenLabs,
                              ),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.sizeOf(context).width - 48,
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: border),
                                ),
                                child: Text(
                                  '${rel.primaryTitle(lang).split('—').first.trim()} →',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12.5, color: ink),
                                ),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: surface,
                border: Border(top: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isRead ? JnanaColors.sage : ink,
                        side: BorderSide(
                          color: isRead ? JnanaColors.sage : border,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        final done = await store.toggleRead(entry.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(done
                                  ? JnanaStrings.markedComplete(lang)
                                  : JnanaStrings.t(lang, 'अपठित चिह्नित', 'Marked unread')),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        isRead ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                        size: 18,
                      ),
                      label: Text(
                        isRead
                            ? JnanaStrings.markedComplete(lang)
                            : JnanaStrings.markComplete(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    style: IconButton.styleFrom(
                      foregroundColor: ink,
                      side: BorderSide(color: border),
                      padding: const EdgeInsets.all(12),
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${entry.displayTitle(lang)} (${entry.era})\nSource: ${entry.sourceRef}\n$summary\n${entry.verse}\n$modernLink',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            JnanaStrings.t(lang, 'अध्याय सारांश कॉपी हो गया', 'Folio summary copied'),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  ),
                  if (relatedEntries.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: JnanaColors.gold,
                        foregroundColor: const Color(0xFF141008),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      onPressed: () => openFolioReader(
                        context,
                        store,
                        relatedEntries.first,
                        onOpenLabs: widget.onOpenLabs,
                      ),
                      icon: const Icon(Icons.explore_rounded, size: 18),
                      label: Text(JnanaStrings.t(lang, 'अगला', 'Next')),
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
    required this.surface,
    required this.border,
    required this.ink,
    required this.fontScale,
    required this.body,
    this.tinted = false,
  });

  final String title;
  final Color accent;
  final Color surface;
  final Color border;
  final Color ink;
  final double fontScale;
  final String body;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tinted ? accent.withValues(alpha: 0.12) : surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tinted ? accent.withValues(alpha: 0.35) : border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          RichProseText(
            body,
            codeForeground: accent,
            style: TextStyle(
              fontSize: 14 * fontScale,
              height: 1.58,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}
