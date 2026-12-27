import 'package:flutter_test/flutter_test.dart';
import 'package:jnana_app/data/repositories/archive_repository.dart';
import 'package:jnana_app/domain/models/knowledge_models.dart';
import 'package:jnana_app/main.dart';
import 'package:jnana_app/ui/core/theme/jnana_theme.dart';
import 'package:jnana_app/ui/features/reader/folio_reader_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Corpus & 108 deep monographs load with Hindi parity & verified sources', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ArchiveStore();
    await store.init();

    expect(store.isLoading, isFalse);
    expect(store.language, AppLanguage.bilingual);
    expect(store.allEntries.length, 108);
    expect(store.bridges.length, 14);
    expect(store.paths.length, 7);
    expect(store.caseStudies.length, 18);
    expect(store.cheatCodes.length, 18);

    for (final e in store.allEntries) {
      expect(e.sourceRef.trim(), isNotEmpty, reason: 'Missing sourceRef on ${e.id}');
      expect(e.titleHi.trim(), isNotEmpty, reason: 'Missing titleHi on ${e.id}');
      expect(e.eraHi.trim(), isNotEmpty, reason: 'Missing eraHi on ${e.id}');
      expect(e.authorHi.trim(), isNotEmpty, reason: 'Missing authorHi on ${e.id}');
      expect(e.summaryHi.trim(), isNotEmpty, reason: 'Missing summaryHi on ${e.id}');
      expect(e.pageCount, greaterThanOrEqualTo(15), reason: 'Too few pages on ${e.id}');
    }

    // Verify lazy-loaded multi-page monograph loading
    final sample = await store.loadMonograph('rigveda-nasadiya');
    expect(sample, isNotNull);
    expect(sample!.pages.length, greaterThanOrEqualTo(18));
    expect(sample.chapters.length, greaterThanOrEqualTo(4));
    expect(sample.pages.first.bodyHi.trim(), isNotEmpty);
    expect(sample.sources, isNotEmpty);

    for (final b in store.bridges) {
      expect(b.termHi.trim(), isNotEmpty, reason: 'Missing termHi on ${b.id}');
      expect(b.sourceHi.trim(), isNotEmpty, reason: 'Missing sourceHi on ${b.id}');
      expect(b.vedicDescHi.trim(), isNotEmpty, reason: 'Missing vedicDescHi on ${b.id}');
      expect(b.modernDescHi.trim(), isNotEmpty, reason: 'Missing modernDescHi on ${b.id}');
    }

    for (final p in store.paths) {
      expect(p.titleHi.trim(), isNotEmpty, reason: 'Missing titleHi on ${p.id}');
      expect(p.descHi.trim(), isNotEmpty, reason: 'Missing descHi on ${p.id}');
    }
  });

  testWidgets('All 5 tabs & paginated FolioReader fit 360x780 in Bilingual & Hindi modes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ArchiveStore();
    await tester.runAsync(store.init);

    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          padding: EdgeInsets.only(top: 32, bottom: 24),
          textScaler: TextScaler.linear(1.2),
        ),
        child: MaterialApp(
          theme: JnanaTheme.build(),
          home: MainShell(store: store),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    // Tap through all 5 tabs in Bilingual (default) mode
    for (final label in ['ग्रंथालय', 'प्रयोग', 'सेतु', 'संग्रह', 'ब्रह्माण्ड']) {
      await tester.tap(find.text(label).last);
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: 'Bilingual overflow on tab: $label');
    }

    // Switch to pure Hindi mode and tap through all 5 tabs
    await tester.runAsync(() => store.setLanguage(AppLanguage.hindi));
    await tester.pump(const Duration(milliseconds: 200));
    expect(store.language, AppLanguage.hindi);
    for (final label in ['ग्रंथालय', 'प्रयोग', 'सेतु', 'संग्रह', 'ब्रह्माण्ड']) {
      await tester.tap(find.text(label).last);
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: 'Hindi overflow on tab: $label');
    }

    // Open a FolioReaderScreen, wait for monograph load, and toggle Parchment mode
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          padding: EdgeInsets.only(top: 32, bottom: 24),
          textScaler: TextScaler.linear(1.15),
        ),
        child: MaterialApp(
          theme: JnanaTheme.build(),
          home: FolioReaderScreen(
            store: store,
            entry: store.allEntries.first,
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await tester.runAsync(store.toggleParchmentMode);
    await tester.pump(const Duration(milliseconds: 300));
    expect(store.parchmentMode, isTrue);
    expect(tester.takeException(), isNull);
  });
}
