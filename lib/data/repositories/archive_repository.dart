import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/knowledge_models.dart';

class ArchiveStore extends ChangeNotifier {
  static const _kBookmarksKey = 'jnana_bookmarks_v3';
  static const _kReadKey = 'jnana_read_v3';
  static const _kCustomKey = 'jnana_custom_v3';
  static const _kParchmentKey = 'jnana_parchment_v3';
  static const _kLangKey = 'jnana_lang_v4';

  bool isLoading = true;
  bool parchmentMode = false;
  AppLanguage language = AppLanguage.bilingual;
  List<KnowledgeEntry> _baseEntries = [];
  List<KnowledgeEntry> _customEntries = [];
  List<ConceptBridge> bridges = [];
  List<GuidedPath> paths = [];
  final Map<String, FolioMonograph> _monographCache = {};
  Set<String> bookmarks = {
    'rigveda-nasadiya',
    'panini-ashtadhyayi',
    'case-iron-pillar',
    'noether-theorem',
  };
  Set<String> readIds = {};

  SharedPreferences? _prefs;

  List<KnowledgeEntry> get allEntries => [..._customEntries, ..._baseEntries];
  List<KnowledgeEntry> get customEntries => List.unmodifiable(_customEntries);
  List<KnowledgeEntry> get featuredEntries =>
      allEntries.where((e) => e.featured).toList();
  List<KnowledgeEntry> get caseStudies =>
      allEntries.where((e) => e.type == 'Case Study').toList();
  List<KnowledgeEntry> get cheatCodes =>
      allEntries.where((e) => e.type == 'Cheat Code').toList();
  List<KnowledgeEntry> get bookmarkedEntries =>
      allEntries.where((e) => bookmarks.contains(e.id)).toList();

  double get coverageFraction =>
      allEntries.isEmpty ? 0 : readIds.length / allEntries.length;

  Future<void> init() async {
    try {
      final raw = await rootBundle.loadString('assets/data/jnana_corpus.json');
      final bundle = ArchiveBundle.fromRawJson(raw);
      _baseEntries = bundle.entries;
      bridges = bundle.bridges;
      paths = bundle.paths;
    } catch (e) {
      debugPrint('Failed loading corpus: $e');
    }

    try {
      _prefs = await SharedPreferences.getInstance();
      parchmentMode = _prefs?.getBool(_kParchmentKey) ?? false;
      language = AppLanguage.fromStorage(_prefs?.getString(_kLangKey));
      final savedBm = _prefs?.getStringList(_kBookmarksKey);
      if (savedBm != null) bookmarks = savedBm.toSet();
      final savedRead = _prefs?.getStringList(_kReadKey);
      if (savedRead != null) readIds = savedRead.toSet();
      final savedCustom = _prefs?.getString(_kCustomKey);
      if (savedCustom != null && savedCustom.isNotEmpty) {
        final decoded = jsonDecode(savedCustom) as List<dynamic>;
        _customEntries = decoded
            .map((e) => KnowledgeEntry.fromJson(e as Map<String, dynamic>, isCustom: true))
            .toList();
      }
    } catch (e) {
      debugPrint('Prefs load skipped: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  Future<FolioMonograph?> loadMonograph(String id) async {
    final cached = _monographCache[id];
    if (cached != null) return cached;
    try {
      final raw = await rootBundle.loadString('assets/data/folios/$id.json');
      final monograph = FolioMonograph.fromRawJson(raw);
      _monographCache[id] = monograph;
      return monograph;
    } catch (_) {
      return null;
    }
  }

  KnowledgeEntry? byId(String id) {
    for (final e in allEntries) {
      if (e.id == id) return e;
    }
    return null;
  }

  int countForDomain(String domain) =>
      allEntries.where((e) => e.domain == domain).length;

  Future<void> setLanguage(AppLanguage lang) async {
    if (language == lang) return;
    language = lang;
    notifyListeners();
    await _prefs?.setString(_kLangKey, lang.name);
  }

  Future<void> cycleLanguage() async {
    final next = switch (language) {
      AppLanguage.bilingual => AppLanguage.hindi,
      AppLanguage.hindi => AppLanguage.english,
      AppLanguage.english => AppLanguage.bilingual,
    };
    await setLanguage(next);
  }

  Future<void> toggleParchmentMode() async {
    parchmentMode = !parchmentMode;
    notifyListeners();
    await _prefs?.setBool(_kParchmentKey, parchmentMode);
  }

  Future<bool> toggleBookmark(String id) async {
    final added = !bookmarks.contains(id);
    if (added) {
      bookmarks.add(id);
    } else {
      bookmarks.remove(id);
    }
    notifyListeners();
    await _prefs?.setStringList(_kBookmarksKey, bookmarks.toList());
    return added;
  }

  Future<bool> toggleRead(String id) async {
    final done = !readIds.contains(id);
    if (done) {
      readIds.add(id);
    } else {
      readIds.remove(id);
    }
    notifyListeners();
    await _prefs?.setStringList(_kReadKey, readIds.toList());
    return done;
  }

  Future<KnowledgeEntry> addCustomEntry({
    required String title,
    String titleHi = '',
    required String script,
    required String tradition,
    required String type,
    required String domain,
    required String author,
    required String era,
    String sourceRef = '',
    required String summary,
    required String verse,
    required String modernLink,
  }) async {
    final entry = KnowledgeEntry(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      titleHi: titleHi.trim(),
      script: script.trim(),
      tradition: tradition,
      type: type,
      domain: domain,
      author: author.trim().isEmpty ? 'Personal Archive' : author.trim(),
      authorHi: author.trim().isEmpty ? 'व्यक्तिगत संग्रह' : author.trim(),
      era: era.trim().isEmpty ? 'Custom' : era.trim(),
      eraHi: era.trim().isEmpty ? 'निजी' : era.trim(),
      yearSort: DateTime.now().year,
      sourceRef: sourceRef.trim().isEmpty ? 'User Personal Entry' : sourceRef.trim(),
      sourceRefHi: sourceRef.trim().isEmpty ? 'व्यक्तिगत प्रविष्टि' : sourceRef.trim(),
      rigor: 'Parallel',
      featured: false,
      summary: summary.trim(),
      verse: verse.trim(),
      classicalInsight: summary.trim(),
      modernLink: modernLink.trim(),
      rigorNote: 'Personal folio stored locally on your device.',
      rigorNoteHi: 'यह व्यक्तिगत फ़ोलियो आपके डिवाइस पर स्थानीय रूप से सहेजा गया है।',
      isCustom: true,
    );
    _customEntries.insert(0, entry);
    bookmarks.add(entry.id);
    notifyListeners();
    await _persistCustom();
    await _prefs?.setStringList(_kBookmarksKey, bookmarks.toList());
    return entry;
  }

  Future<void> deleteCustomEntry(String id) async {
    _customEntries.removeWhere((e) => e.id == id);
    bookmarks.remove(id);
    readIds.remove(id);
    notifyListeners();
    await _persistCustom();
    await _prefs?.setStringList(_kBookmarksKey, bookmarks.toList());
    await _prefs?.setStringList(_kReadKey, readIds.toList());
  }

  Future<void> _persistCustom() async {
    await _prefs?.setString(
      _kCustomKey,
      jsonEncode(_customEntries.map((e) => e.toJson()).toList()),
    );
  }

  String exportPersonalJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'exportedAt': DateTime.now().toIso8601String(),
      'language': language.name,
      'bookmarks': bookmarks.toList(),
      'completed': readIds.toList(),
      'customEntries': _customEntries.map((e) => e.toJson()).toList(),
    });
  }
}
