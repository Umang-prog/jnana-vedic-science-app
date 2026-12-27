import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/l10n/jnana_strings.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/fluid_motion.dart';
import '../../core/widgets/language_pill.dart';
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
    final lang = store.language;
    final titleCtrl = TextEditingController();
    final titleHiCtrl = TextEditingController();
    final scriptCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final eraCtrl = TextEditingController();
    final sourceCtrl = TextEditingController();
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
                  Text(
                    JnanaStrings.addFolioBtn(lang),
                    style: Theme.of(ctx).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    JnanaStrings.t(
                      lang,
                      'अपना व्यक्तिगत शास्त्र, शोध पत्र, सूत्र या टिप्पणी डिवाइस पर सहेजें।',
                      'Save your own scripture, book, paper, or mental-model cheat code on-device.',
                    ),
                    style: const TextStyle(fontSize: 12.5, color: JnanaColors.textMuted),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'शीर्षक *', 'Title *'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleHiCtrl,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'हिन्दी शीर्षक (वैकल्पिक)', 'Hindi Title (Optional)'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: scriptCtrl,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'संस्कृत / उपशीर्षक', 'Sanskrit / Subtitle'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: tradition,
                          decoration: InputDecoration(
                            labelText: JnanaStrings.t(lang, 'परंपरा', 'Tradition'),
                          ),
                          items: [
                            DropdownMenuItem(value: 'Vedic', child: Text(JnanaStrings.traditionLabel(lang, 'Vedic'))),
                            DropdownMenuItem(value: 'Modern Science', child: Text(JnanaStrings.traditionLabel(lang, 'Modern Science'))),
                            DropdownMenuItem(value: 'Bridge', child: Text(JnanaStrings.traditionLabel(lang, 'Bridge'))),
                          ],
                          onChanged: (v) => setSheet(() => tradition = v ?? 'Bridge'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: InputDecoration(
                            labelText: JnanaStrings.t(lang, 'प्रकार', 'Type'),
                          ),
                          items: [
                            for (final t in ['Scripture', 'Treatise', 'Book', 'Case Study', 'Cheat Code'])
                              DropdownMenuItem(value: t, child: Text(JnanaStrings.typeLabel(lang, t))),
                          ],
                          onChanged: (v) => setSheet(() => type = v ?? 'Book'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: domain,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'विषय क्षेत्र', 'Domain'),
                    ),
                    items: [
                      for (final p in kPillars)
                        DropdownMenuItem(value: p.domain, child: Text(p.displayDomain(lang))),
                    ],
                    onChanged: (v) => setSheet(() => domain = v ?? 'Cosmology & Physics'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: authorCtrl,
                          decoration: InputDecoration(
                            labelText: JnanaStrings.t(lang, 'रचनाकार / ऋषि', 'Author / Ṛṣi'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: eraCtrl,
                          decoration: InputDecoration(
                            labelText: JnanaStrings.t(lang, 'कालखंड', 'Era'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sourceCtrl,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'प्रामाणिक स्रोत (पुस्तक / मण्डल / शोध पत्र)', 'Verified Citation / Reference'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: summaryCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'सारांश *', 'Summary *'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: verseCtrl,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'श्लोक / सूत्र / नियम', 'Verse / Formula / Cheat Code'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bridgeCtrl,
                    decoration: InputDecoration(
                      labelText: JnanaStrings.t(lang, 'वैदिक ↔ आधुनिक विज्ञान सेतु', 'Vedic ↔ Modern Bridge Note'),
                    ),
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
                          titleHi: titleHiCtrl.text,
                          script: scriptCtrl.text,
                          tradition: tradition,
                          type: type,
                          domain: domain,
                          author: authorCtrl.text,
                          era: eraCtrl.text,
                          sourceRef: sourceCtrl.text,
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
                      label: Text(JnanaStrings.t(lang, 'सहेजें', 'Save Folio')),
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
    final lang = store.language;
    final pct = (store.coverageFraction * 100).round();
    final saved = store.bookmarkedEntries;

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, JnanaLayout.bottomNavClearance(context)),
        children: [
          FluidEntrance(
            offsetY: 10,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        JnanaStrings.sanctuaryOverline(lang),
                        style: textTheme.labelSmall?.copyWith(color: JnanaColors.gold, letterSpacing: 1.4),
                      ),
                      Text(
                        JnanaStrings.navSanctuary(lang),
                        style: textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: JnanaStrings.exportJsonBtn(lang),
                  style: IconButton.styleFrom(side: const BorderSide(color: JnanaColors.border)),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: store.exportPersonalJson()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          JnanaStrings.t(lang, 'व्यक्तिगत संग्रह कॉपी हो गया', 'Personal Sanctuary JSON copied'),
                        ),
                      ),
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
                  label: Text(JnanaStrings.t(lang, 'जोड़ें', 'Add')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Primary Language & Reading Preferences Card
          FluidEntrance(
            delayIndex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: JnanaColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: JnanaColors.goldLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    JnanaStrings.appLanguageHeading(lang),
                    style: textTheme.titleMedium?.copyWith(color: JnanaColors.gold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    JnanaStrings.t(
                      lang,
                      'द्विभाषी (हिन्दी + English) मुख्य भाषा है। पूर्ण हिन्दी मोड चुनने पर संपूर्ण ऐप एवं अध्याय केवल हिन्दी में खुलेंगे।',
                      'Bilingual (हिन्दी / EN) is active as primary default. Switch anytime to pure हिन्दी or English.',
                    ),
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  LanguagePillBar(store: store, compact: false),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              JnanaStrings.manuscriptTheme(lang),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              JnanaStrings.manuscriptThemeSub(lang),
                              style: const TextStyle(fontSize: 11.5, color: JnanaColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: store.parchmentMode,
                        activeThumbColor: JnanaColors.gold,
                        onChanged: (_) => store.toggleParchmentMode(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Progress Summary Card with Animated Coverage Ring
          FluidEntrance(
            delayIndex: 2,
            child: Container(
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
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: store.coverageFraction),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutQuart,
                      builder: (_, val, _) => Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: val,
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
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Wrap(
                      spacing: 18,
                      runSpacing: 10,
                      children: [
                        _MiniMetric('${saved.length}', JnanaStrings.filterSaved(lang)),
                        _MiniMetric('${store.readIds.length}', JnanaStrings.t(lang, 'पठित', 'Studied')),
                        _MiniMetric('${store.customEntries.length}', JnanaStrings.t(lang, 'निजी', 'Custom')),
                        _MiniMetric('${store.allEntries.length}', JnanaStrings.t(lang, 'कुल', 'Total')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          Text(
            '${store.paths.length} ${JnanaStrings.guidedPathsOverline(lang)}',
            style: textTheme.headlineSmall?.copyWith(fontSize: 18.5),
          ),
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
                            label: p.displayDuration(lang),
                            background: JnanaColors.goldSoft,
                            foreground: JnanaColors.gold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${p.ids.where(store.readIds.contains).length}/${p.ids.length} ${JnanaStrings.t(lang, 'पठित', 'read')}',
                          style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 11.5, color: JnanaColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(p.displayTitle(lang), style: textTheme.titleLarge?.copyWith(fontSize: 17.5)),
                    const SizedBox(height: 4),
                    Text(p.displayDesc(lang), style: textTheme.bodyMedium?.copyWith(fontSize: 12.5)),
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
                                  '${store.readIds.contains(id) ? '✓ ' : ''}${store.byId(id)!.primaryTitle(lang).split('—').first.trim()}',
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
          Text(
            '${JnanaStrings.savedFoliosHeading(lang)} (${saved.length})',
            style: textTheme.headlineSmall?.copyWith(fontSize: 18.5),
          ),
          const SizedBox(height: 12),
          if (saved.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: JnanaColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: JnanaColors.border),
              ),
              child: Text(
                JnanaStrings.t(
                  lang,
                  'किसी भी शास्त्र, पुस्तक या सूत्र को सहेजने के लिए बुकमार्क आइकन दबाएँ।',
                  'Bookmark any scripture, book, case study, or cheat code to collect it here.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: JnanaColors.textMuted, fontSize: 13),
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
                    e.displayTitle(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: JnanaFonts.display,
                      fontFamilyFallback: JnanaFonts.displayFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 15.5,
                    ),
                  ),
                  subtitle: Text(
                    '${e.displayType(lang)} · ${e.displayEra(lang)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: JnanaColors.textMuted),
                  ),
                  trailing: e.isCustom
                      ? IconButton(
                          tooltip: JnanaStrings.t(lang, 'निजी अध्याय हटाएँ', 'Delete custom folio'),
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
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: JnanaColors.textMuted),
        ),
      ],
    );
  }
}
