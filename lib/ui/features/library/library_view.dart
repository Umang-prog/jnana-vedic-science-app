import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class LibraryView extends StatefulWidget {
  const LibraryView({
    super.key,
    required this.store,
    required this.initialDomain,
    required this.onOpenLabs,
  });

  final ArchiveStore store;
  final String initialDomain;
  final VoidCallback onOpenLabs;

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _type = 'All';
  String _tradition = 'All';
  late String _domain;

  @override
  void initState() {
    super.initState();
    _domain = widget.initialDomain;
  }

  @override
  void didUpdateWidget(covariant LibraryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDomain != oldWidget.initialDomain) {
      setState(() => _domain = widget.initialDomain);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDomainFilter() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: JnanaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter Archive', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 14),
              const Text('DOMAIN', style: TextStyle(fontSize: 11, color: JnanaColors.gold, letterSpacing: 1)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in ['All', ...kPillars.map((p) => p.domain)])
                    ChoiceChip(
                      label: Text(d, style: const TextStyle(fontSize: 12)),
                      selected: _domain == d,
                      selectedColor: JnanaColors.goldSoft,
                      onSelected: (_) {
                        setState(() => _domain = d);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('TRADITION', style: TextStyle(fontSize: 11, color: JnanaColors.teal, letterSpacing: 1)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in ['All', 'Vedic', 'Modern Science', 'Bridge'])
                    ChoiceChip(
                      label: Text(t, style: const TextStyle(fontSize: 12)),
                      selected: _tradition == t,
                      selectedColor: JnanaColors.tealSoft,
                      onSelected: (_) {
                        setState(() => _tradition = t);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final store = widget.store;
    final q = _query.trim().toLowerCase();

    final list = store.allEntries.where((e) {
      if (_type != 'All' && e.type != _type) return false;
      if (_tradition != 'All' && e.tradition != _tradition) return false;
      if (_domain != 'All' && e.domain != _domain) return false;
      if (q.isNotEmpty) {
        final hay =
            '${e.title} ${e.script} ${e.author} ${e.summary} ${e.domain} ${e.verse} ${e.modernLink}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ग्रंथागार · MASTER CATALOG',
                              style: textTheme.labelSmall?.copyWith(
                                color: JnanaColors.gold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text('Library', style: textTheme.headlineMedium),
                          ],
                        ),
                      ),
                      Text(
                        '${list.length} folios',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          color: JnanaColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: 'Search scriptures, scientists, formulas…',
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(Icons.close_rounded, size: 18),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: (_domain != 'All' || _tradition != 'All')
                              ? JnanaColors.goldSoft
                              : JnanaColors.surface,
                          foregroundColor: (_domain != 'All' || _tradition != 'All')
                              ? JnanaColors.gold
                              : JnanaColors.textPrimary,
                          padding: const EdgeInsets.all(13),
                          side: BorderSide(
                            color: (_domain != 'All' || _tradition != 'All')
                                ? JnanaColors.gold
                                : JnanaColors.border,
                          ),
                        ),
                        onPressed: _openDomainFilter,
                        icon: const Icon(Icons.tune_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final t in ['All', 'Scripture', 'Treatise', 'Book', 'Case Study', 'Cheat Code'])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(t, style: const TextStyle(fontSize: 12)),
                              selected: _type == t,
                              selectedColor: JnanaColors.goldSoft,
                              backgroundColor: JnanaColors.surface,
                              side: BorderSide(
                                color: _type == t ? JnanaColors.gold : JnanaColors.border,
                              ),
                              onSelected: (_) => setState(() => _type = t),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_domain != 'All' || _tradition != 'All') ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (_domain != 'All')
                          InputChip(
                            label: Text(_domain, style: const TextStyle(fontSize: 11.5)),
                            onDeleted: () => setState(() => _domain = 'All'),
                          ),
                        if (_tradition != 'All')
                          InputChip(
                            label: Text(_tradition, style: const TextStyle(fontSize: 11.5)),
                            onDeleted: () => setState(() => _tradition = 'All'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (list.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Icon(Icons.menu_book_outlined, size: 42, color: JnanaColors.textMuted),
                    const SizedBox(height: 12),
                    Text('No matching folios', style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {
                          _query = '';
                          _type = 'All';
                          _tradition = 'All';
                          _domain = 'All';
                        });
                      },
                      child: const Text('Reset filters', style: TextStyle(color: JnanaColors.gold)),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 116),
              sliver: SliverList.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _LibraryFolioTile(
                  entry: list[i],
                  isSaved: store.bookmarks.contains(list[i].id),
                  isRead: store.readIds.contains(list[i].id),
                  onTap: () => openFolioReader(
                    context,
                    store,
                    list[i],
                    heroTag: 'lib-${list[i].id}',
                    onOpenLabs: widget.onOpenLabs,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LibraryFolioTile extends StatelessWidget {
  const _LibraryFolioTile({
    required this.entry,
    required this.isSaved,
    required this.isRead,
    required this.onTap,
  });

  final KnowledgeEntry entry;
  final bool isSaved;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rigor = JnanaColors.rigorStyle(entry.rigor);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: JnanaColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: JnanaColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              height: 128,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'lib-${entry.id}',
                    child: Image.asset(entry.artworkAsset, fit: BoxFit.cover),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0x00090C11), Color(0xAA11161F)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PillBadge(
                          label: entry.type,
                          background: JnanaColors.traditionBg(entry.tradition),
                          foreground: JnanaColors.traditionFg(entry.tradition),
                        ),
                        const Spacer(),
                        if (isRead)
                          const Icon(Icons.check_circle_rounded, size: 15, color: JnanaColors.sage),
                        if (isSaved) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.bookmark_rounded, size: 15, color: JnanaColors.gold),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: JnanaColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    RichProseText(
                      entry.summary,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12, height: 1.4, color: JnanaColors.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          entry.era,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: JnanaColors.gold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          rigor.$3,
                          style: TextStyle(fontSize: 11, color: rigor.$2, fontWeight: FontWeight.w600),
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
    );
  }
}
