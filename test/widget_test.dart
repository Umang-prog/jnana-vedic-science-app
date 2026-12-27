import 'package:flutter_test/flutter_test.dart';
import 'package:jnana_app/data/repositories/archive_repository.dart';
import 'package:jnana_app/main.dart';
import 'package:jnana_app/ui/core/theme/jnana_theme.dart';
import 'package:jnana_app/ui/features/reader/folio_reader_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Corpus loads 108 entries, 14 bridges, and 7 paths cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ArchiveStore();
    await store.init();

    expect(store.isLoading, isFalse);
    expect(store.allEntries.length, 108);
    expect(store.bridges.length, 14);
    expect(store.paths.length, 7);
    expect(store.caseStudies.length, 18);
    expect(store.cheatCodes.length, 18);
  });

  testWidgets('All 5 tabs & FolioReader fit 360x780 Android screen with 1.2x text scale without overflow', (tester) async {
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
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    // Tap through all 5 navigation tabs
    for (final label in ['Library', 'Labs', 'Bridges', 'Saved', 'Cosmos']) {
      await tester.tap(find.text(label).last);
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull, reason: 'Overflow on tab: $label');
    }

    // Open a FolioReaderScreen and toggle Parchment reading mode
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
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    await tester.runAsync(store.toggleParchmentMode);
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.parchmentMode, isTrue);
    expect(tester.takeException(), isNull);
  });
}
