import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/l10n/jnana_strings.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/fluid_motion.dart';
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
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, animation, _) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutQuart);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: FolioReaderScreen(
              store: store,
              entry: entry,
              heroTag: heroTag,
              onOpenLabs: onOpenLabs,
            ),
          ),
        );
      },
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
  late final PageController _pageCtrl;
  FolioMonograph? _monograph;
  bool _loadingMonograph = true;
  bool _bookMode = true;
  int _currentPage = 0;
  double _scrollProgress = 0.0;
  double _fontScale = 1.0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _scrollCtrl.addListener(_onScroll);
    _fetchMonograph();
  }

  Future<void> _fetchMonograph() async {
    final loaded = await widget.store.loadMonograph(widget.entry.id);
    if (!mounted) return;
    setState(() {
      _monograph = loaded;
      _loadingMonograph = false;
    });
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_scrollCtrl.offset / max).clamp(0.0, 1.0);
    if ((next - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = next);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _jumpToPage(int page) {
    final total = _monograph?.pages.length ?? 1;
    final target = page.clamp(0, total - 1);
    HapticFeedback.selectionClick();
    if (_bookMode && _pageCtrl.hasClients) {
      _pageCtrl.animateToPage(
        target,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      setState(() => _currentPage = target);
    }
  }

  int _estimateMinutes(KnowledgeEntry e, AppLanguage lang) {
    if (_monograph != null && _monograph!.wordCount > 0) {
      return (_monograph!.wordCount / 165).ceil().clamp(6, 40);
    }
    final words =
        '${e.displaySummary(lang)} ${e.displayClassicalInsight(lang)} ${e.displayModernLink(lang)} ${e.displayRigorNote(lang)} ${e.displayTakeaways(lang).join(' ')}'
            .split(RegExp(r'\s+'))
            .length;
    return (words / 135).ceil().clamp(2, 12);
  }

  void _openChaptersSheet(BuildContext context, AppLanguage lang, Color bg, Color surface, Color border, Color ink, Color gold, Color muted) {
    final monograph = _monograph;
    if (monograph == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, sheetCtrl) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.menu_book_rounded, size: 19, color: gold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${JnanaStrings.chaptersTitle(lang)} (${monograph.chapters.length})',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(color: ink),
                      ),
                    ),
                    Text(
                      JnanaStrings.pagesBadge(lang, monograph.pages.length),
                      style: TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12, color: gold),
                    ),
                  ],
                ),
              ),
              Divider(color: border, height: 1),
              Expanded(
                child: ListView.separated(
                  controller: sheetCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: monograph.chapters.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, idx) {
                    final ch = monograph.chapters[idx];
                    final startPage = monograph.pages.indexWhere((p) => p.chapterIndex == ch.index);
                    final active = startPage >= 0 &&
                        _currentPage >= startPage &&
                        (idx + 1 >= monograph.chapters.length ||
                            _currentPage <
                                monograph.pages.indexWhere(
                                    (p) => p.chapterIndex == monograph.chapters[idx + 1].index));
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: active ? gold : border),
                      ),
                      tileColor: active ? gold.withValues(alpha: 0.12) : bg,
                      leading: CircleAvatar(
                        radius: 14,
                        backgroundColor: active ? gold : surface,
                        foregroundColor: active ? const Color(0xFF141008) : gold,
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(
                        ch.displayHeading(lang),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: ink,
                        ),
                      ),
                      trailing: Text(
                        '${startPage + 1}',
                        style: TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12, color: muted),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        if (startPage >= 0) {
                          if (!_bookMode) {
                            setState(() => _bookMode = true);
                            WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToPage(startPage));
                          } else {
                            _jumpToPage(startPage);
                          }
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
        final relatedEntries = entry.related.map(store.byId).whereType<KnowledgeEntry>().toList();

        final monograph = _monograph;
        final useBookPages = _bookMode && monograph != null && monograph.pages.isNotEmpty;
        final totalPages = monograph?.pages.length ?? 1;
        final progressVal = useBookPages
            ? ((_currentPage + 1) / totalPages).clamp(0.0, 1.0)
            : _scrollProgress;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          color: bg,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: useBookPages
                ? AppBar(
                    backgroundColor: bg,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.arrow_back_rounded, color: ink),
                    ),
                    titleSpacing: 0,
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.primaryTitle(lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: JnanaFonts.display,
                            fontFamilyFallback: JnanaFonts.displayFallback,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                        Text(
                          JnanaStrings.bookPageLabel(lang, _currentPage + 1, totalPages),
                          style: TextStyle(
                            fontFamily: JnanaFonts.mono,
                            fontSize: 10.5,
                            color: gold,
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      IconButton(
                        tooltip: JnanaStrings.chaptersTitle(lang),
                        onPressed: () => _openChaptersSheet(context, lang, bg, surface, border, ink, gold, muted),
                        icon: Icon(Icons.toc_rounded, size: 21, color: ink),
                      ),
                      IconButton(
                        tooltip: JnanaStrings.t(lang, 'सतत स्क्रॉल मोड', 'Scroll Mode'),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _bookMode = false);
                        },
                        icon: Icon(Icons.view_day_outlined, size: 19, color: muted),
                      ),
                      IconButton(
                        tooltip: paper
                            ? JnanaStrings.t(lang, 'रात्रि थीम', 'Obsidian Night')
                            : JnanaStrings.t(lang, 'ताड़पत्र थीम', 'Warm Parchment'),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          store.toggleParchmentMode();
                        },
                        icon: Icon(paper ? Icons.dark_mode_rounded : Icons.light_mode_rounded, size: 19, color: gold),
                      ),
                      IconButton(
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          final added = await store.toggleBookmark(entry.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? JnanaStrings.t(lang, 'संग्रह में सहेजा गया', 'Saved to Sanctuary')
                                      : JnanaStrings.t(lang, 'संग्रह से हटाया गया', 'Removed from Sanctuary'),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        icon: Icon(
                          isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          color: isSaved ? gold : ink,
                          size: 20,
                        ),
                      ),
                    ],
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: progressVal),
                        duration: const Duration(milliseconds: 220),
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 2.5,
                          backgroundColor: border.withValues(alpha: 0.35),
                          valueColor: AlwaysStoppedAnimation(gold),
                        ),
                      ),
                    ),
                  )
                : null,
            body: useBookPages
                ? PageView.builder(
                    controller: _pageCtrl,
                    itemCount: totalPages,
                    onPageChanged: (idx) {
                      setState(() => _currentPage = idx);
                      HapticFeedback.selectionClick();
                    },
                    itemBuilder: (context, pageIdx) {
                      final page = monograph.pages[pageIdx];
                      final isFirst = pageIdx == 0;
                      final isLast = pageIdx == totalPages - 1;
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isFirst) ...[
                              _buildCoverHeader(context, entry, lang, rigor, mins, paper, surface, border, ink, muted, gold, teal, store),
                              const SizedBox(height: 16),
                            ],
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${JnanaStrings.t(lang, 'अध्याय', 'CHAPTER')} ${page.chapterIndex + 1} · ${page.displayHeading(lang)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: gold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: JnanaStrings.t(lang, 'फ़ॉन्ट आकार', 'Text size'),
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _fontScale = _fontScale >= 1.18 ? 0.94 : _fontScale + 0.12;
                                    });
                                  },
                                  icon: Icon(Icons.format_size_rounded, size: 18, color: muted),
                                ),
                              ],
                            ),
                            Divider(color: border.withValues(alpha: 0.5), height: 14),
                            if (page.verse.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              _VersePanel(
                                lang: lang,
                                verse: page.verse,
                                verseTrans: page.displayVerseTrans(lang),
                                gold: gold,
                                ink: ink,
                                muted: muted,
                                paper: paper,
                                fontScale: _fontScale,
                              ),
                              const SizedBox(height: 16),
                            ],
                            RichProseText(
                              page.displayBody(lang),
                              codeForeground: gold,
                              codeBackground: gold.withValues(alpha: 0.14),
                              style: TextStyle(
                                fontFamily: JnanaFonts.sans,
                                fontFamilyFallback: JnanaFonts.sansFallback,
                                fontSize: 15.4 * _fontScale,
                                height: 1.72,
                                color: ink,
                              ),
                            ),
                            if (isLast) ...[
                              const SizedBox(height: 22),
                              _buildTailSections(
                                context,
                                entry,
                                monograph,
                                relatedEntries,
                                lang,
                                surface,
                                border,
                                ink,
                                muted,
                                gold,
                                teal,
                                store,
                              ),
                            ],
                            const SizedBox(height: 18),
                            Center(
                              child: Text(
                                '— ${JnanaStrings.bookPageLabel(lang, pageIdx + 1, totalPages)} —',
                                style: TextStyle(
                                  fontFamily: JnanaFonts.mono,
                                  fontSize: 11,
                                  color: muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : _buildContinuousScrollReader(
                    context,
                    entry,
                    monograph,
                    relatedEntries,
                    lang,
                    rigor,
                    mins,
                    hPad,
                    paper,
                    bg,
                    surface,
                    border,
                    ink,
                    muted,
                    gold,
                    teal,
                    isSaved,
                    progressVal,
                    store,
                  ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(top: BorderSide(color: border)),
                ),
                child: useBookPages
                    ? Row(
                        children: [
                          IconButton.outlined(
                            style: IconButton.styleFrom(
                              foregroundColor: ink,
                              side: BorderSide(color: border),
                              visualDensity: VisualDensity.compact,
                            ),
                            tooltip: JnanaStrings.t(lang, 'पिछला पृष्ठ', 'Previous Page'),
                            onPressed: _currentPage > 0 ? () => _jumpToPage(_currentPage - 1) : null,
                            icon: const Icon(Icons.chevron_left_rounded, size: 22),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _openChaptersSheet(context, lang, bg, surface, border, ink, gold, muted),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: border),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.menu_book_rounded, size: 15, color: gold),
                                      const SizedBox(width: 6),
                                      Text(
                                        JnanaStrings.bookPageLabel(lang, _currentPage + 1, totalPages),
                                        style: TextStyle(
                                          fontFamily: JnanaFonts.mono,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.outlined(
                            style: IconButton.styleFrom(
                              foregroundColor: isRead ? JnanaColors.sage : ink,
                              side: BorderSide(color: isRead ? JnanaColors.sage : border),
                              visualDensity: VisualDensity.compact,
                            ),
                            tooltip: isRead ? JnanaStrings.markedComplete(lang) : JnanaStrings.markComplete(lang),
                            onPressed: () async {
                              HapticFeedback.mediumImpact();
                              final done = await store.toggleRead(entry.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      done
                                          ? JnanaStrings.markedComplete(lang)
                                          : JnanaStrings.t(lang, 'अपठित चिह्नित', 'Marked unread'),
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            icon: Icon(
                              isRead ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 6),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: const Color(0xFF141008),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              minimumSize: const Size(44, 38),
                            ),
                            onPressed: _currentPage < totalPages - 1
                                ? () => _jumpToPage(_currentPage + 1)
                                : null,
                            child: const Icon(Icons.chevron_right_rounded, size: 22),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isRead ? JnanaColors.sage : ink,
                                side: BorderSide(color: isRead ? JnanaColors.sage : border),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () async {
                                HapticFeedback.mediumImpact();
                                final done = await store.toggleRead(entry.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        done
                                            ? JnanaStrings.markedComplete(lang)
                                            : JnanaStrings.t(lang, 'अपठित चिह्नित', 'Marked unread'),
                                      ),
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
                                isRead ? JnanaStrings.markedComplete(lang) : JnanaStrings.markComplete(lang),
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
                                      '${entry.displayTitle(lang)} (${entry.displayEra(lang)})\n${entry.displaySourceRef(lang)}\n${entry.displaySummary(lang)}\n${entry.verse}\n${entry.displayModernLink(lang)}',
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
                                backgroundColor: gold,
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
          ),
        );
      },
    );
  }

  Widget _buildCoverHeader(
    BuildContext context,
    KnowledgeEntry entry,
    AppLanguage lang,
    (Color, Color, String) rigor,
    int mins,
    bool paper,
    Color surface,
    Color border,
    Color ink,
    Color muted,
    Color gold,
    Color teal,
    ArchiveStore store,
  ) {
    return FluidEntrance(
      offsetY: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 158,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: widget.heroTag ?? 'folio-${entry.id}',
                    child: Image.asset(entry.artworkAsset, fit: BoxFit.cover),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0x30080B10),
                          const Color(0xCC080B10),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        PillBadge(
                          label: entry.displayTradition(lang),
                          background: JnanaColors.traditionBg(entry.tradition),
                          foreground: JnanaColors.traditionFg(entry.tradition),
                        ),
                        PillBadge(
                          label: entry.displayType(lang),
                          background: Colors.black.withValues(alpha: 0.56),
                          foreground: JnanaColors.textPrimary,
                        ),
                        PillBadge(
                          label: JnanaStrings.rigorLabel(lang, entry.rigor),
                          background: rigor.$1,
                          foreground: rigor.$2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            entry.primaryTitle(lang),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: ink),
          ),
          if (entry.secondaryTitle(lang) != null) ...[
            const SizedBox(height: 3),
            Text(
              entry.secondaryTitle(lang)!,
              style: TextStyle(
                fontFamily: JnanaFonts.display,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: ink.withValues(alpha: 0.76),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            '${entry.displayScript(lang).isNotEmpty ? '${entry.displayScript(lang)} · ' : ''}${entry.displayEra(lang)} · ${JnanaStrings.readTimeLabel(lang, mins)}',
            style: TextStyle(fontSize: 12.5, color: muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${entry.displayAuthor(lang)}  ·  ${entry.displayDomain(lang)}'.toUpperCase(),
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
          if (entry.displaySourceRef(lang).isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(13),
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
                    child: Icon(Icons.verified_outlined, size: 17, color: teal),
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
                            letterSpacing: 0.9,
                            color: teal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.displaySourceRef(lang),
                          style: TextStyle(
                            fontFamily: JnanaFonts.mono,
                            fontSize: 12,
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
        ],
      ),
    );
  }

  Widget _buildTailSections(
    BuildContext context,
    KnowledgeEntry entry,
    FolioMonograph? monograph,
    List<KnowledgeEntry> relatedEntries,
    AppLanguage lang,
    Color surface,
    Color border,
    Color ink,
    Color muted,
    Color gold,
    Color teal,
    ArchiveStore store,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (monograph != null && monograph.sources.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  JnanaStrings.t(lang, 'ग्रंथ एवं संदर्भ ग्रंथसूची', 'VERIFIED SOURCES & BIBLIOGRAPHY'),
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: teal),
                ),
                const SizedBox(height: 8),
                for (final src in monograph.sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${src.label}${src.url.isNotEmpty ? ' (${src.url})' : ''}',
                      style: TextStyle(fontSize: 12, color: muted, height: 1.42),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (entry.labType != null && widget.onOpenLabs != null) ...[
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
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: gold),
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
          const SizedBox(height: 20),
        ],
        if (relatedEntries.isNotEmpty) ...[
          Text(
            JnanaStrings.relatedTitle(lang),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: muted),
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
    );
  }

  Widget _buildContinuousScrollReader(
    BuildContext context,
    KnowledgeEntry entry,
    FolioMonograph? monograph,
    List<KnowledgeEntry> relatedEntries,
    AppLanguage lang,
    (Color, Color, String) rigor,
    int mins,
    double hPad,
    bool paper,
    Color bg,
    Color surface,
    Color border,
    Color ink,
    Color muted,
    Color gold,
    Color teal,
    bool isSaved,
    double progressVal,
    ArchiveStore store,
  ) {
    final summary = entry.displaySummary(lang);
    final verseTrans = entry.displayVerseTrans(lang);
    final classicalInsight = entry.displayClassicalInsight(lang);
    final modernLink = entry.displayModernLink(lang);
    final rigorNote = entry.displayRigorNote(lang);
    final takeaways = entry.displayTakeaways(lang);

    return CustomScrollView(
      controller: _scrollCtrl,
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          stretch: true,
          backgroundColor: bg,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.56)),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 20, color: JnanaColors.textPrimary),
            ),
          ),
          actions: [
            if (monograph != null && monograph.pages.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.56)),
                  tooltip: JnanaStrings.t(lang, 'पृष्ठ मोड़ पुस्तक मोड', 'Paginated Book Mode'),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() => _bookMode = true);
                  },
                  icon: const Icon(Icons.menu_book_rounded, size: 19, color: JnanaColors.gold),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.56)),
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
                style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.56)),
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
                style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.56)),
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
              value: progressVal,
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
                  child: Image.asset(entry.artworkAsset, fit: BoxFit.cover),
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
                            background: paper ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.12),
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
                        entry.primaryTitle(lang),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: ink),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.displayScript(lang).isNotEmpty ? '${entry.displayScript(lang)} · ' : ''}${entry.displayEra(lang)} · ${JnanaStrings.readTimeLabel(lang, mins)}',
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
                children: [
                  Expanded(
                    child: Text(
                      '${entry.displayAuthor(lang)}  ·  ${entry.displayDomain(lang)}'.toUpperCase(),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: gold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  LanguagePillBar(store: store, compact: true),
                ],
              ),
              const SizedBox(height: 14),
              if (_loadingMonograph)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: gold,
                    backgroundColor: border,
                  ),
                ),
              if (monograph != null && monograph.pages.isNotEmpty) ...[
                for (final page in monograph.pages) ...[
                  Text(
                    '${JnanaStrings.t(lang, 'अध्याय', 'CHAPTER')} ${page.chapterIndex + 1} · ${page.displayHeading(lang)}',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: gold),
                  ),
                  const SizedBox(height: 6),
                  if (page.verse.isNotEmpty) ...[
                    _VersePanel(
                      lang: lang,
                      verse: page.verse,
                      verseTrans: page.displayVerseTrans(lang),
                      gold: gold,
                      ink: ink,
                      muted: muted,
                      paper: paper,
                      fontScale: _fontScale,
                    ),
                    const SizedBox(height: 12),
                  ],
                  RichProseText(
                    page.displayBody(lang),
                    codeForeground: gold,
                    codeBackground: gold.withValues(alpha: 0.14),
                    style: TextStyle(
                      fontFamily: JnanaFonts.sans,
                      fontFamilyFallback: JnanaFonts.sansFallback,
                      fontSize: 15 * _fontScale,
                      height: 1.68,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ] else ...[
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
                if (entry.verse.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _VersePanel(
                    lang: lang,
                    verse: entry.verse,
                    verseTrans: verseTrans,
                    gold: gold,
                    ink: ink,
                    muted: muted,
                    paper: paper,
                    fontScale: _fontScale,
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
                  body: modernLink,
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
                            child: Icon(Icons.auto_awesome_rounded, size: 13, color: gold),
                          ),
                          Expanded(
                            child: RichProseText(
                              t,
                              codeForeground: gold,
                              style: TextStyle(color: ink.withValues(alpha: 0.92), fontSize: 14 * _fontScale, height: 1.56),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
              const SizedBox(height: 12),
              _buildTailSections(
                context,
                entry,
                monograph,
                relatedEntries,
                lang,
                surface,
                border,
                ink,
                muted,
                gold,
                teal,
                store,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VersePanel extends StatelessWidget {
  const _VersePanel({
    required this.lang,
    required this.verse,
    required this.verseTrans,
    required this.gold,
    required this.ink,
    required this.muted,
    required this.paper,
    required this.fontScale,
  });

  final AppLanguage lang;
  final String verse;
  final String verseTrans;
  final Color gold;
  final Color ink;
  final Color muted;
  final bool paper;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: paper ? 0.06 : 0.08),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        border: Border(left: BorderSide(color: gold, width: 2.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            JnanaStrings.primaryVerseTitle(lang),
            style: TextStyle(fontSize: 10, color: gold, fontWeight: FontWeight.w700, letterSpacing: 1.3),
          ),
          const SizedBox(height: 8),
          Text(
            verse,
            style: TextStyle(
              fontFamily: JnanaFonts.display,
              fontFamilyFallback: JnanaFonts.displayFallback,
              fontSize: 19 * fontScale,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: ink,
            ),
          ),
          if (verseTrans.isNotEmpty) ...[
            const SizedBox(height: 8),
            RichProseText(
              verseTrans,
              codeForeground: gold,
              style: TextStyle(fontSize: 13.5 * fontScale, fontStyle: FontStyle.italic, color: muted, height: 1.58),
            ),
          ],
        ],
      ),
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
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: tinted ? accent.withValues(alpha: 0.06) : Colors.transparent,
        border: Border(
          left: BorderSide(color: accent.withValues(alpha: 0.8), width: 2.0),
          bottom: BorderSide(color: border.withValues(alpha: 0.6), width: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: accent),
          ),
          const SizedBox(height: 7),
          RichProseText(
            body,
            codeForeground: accent,
            style: TextStyle(fontSize: 14.5 * fontScale, height: 1.66, color: ink.withValues(alpha: 0.94)),
          ),
        ],
      ),
    );
  }
}
