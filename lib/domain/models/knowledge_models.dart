import 'dart:convert';

enum AppLanguage {
  bilingual,
  hindi,
  english;

  String get shortLabel {
    switch (this) {
      case AppLanguage.bilingual:
        return 'हिन्दी / EN';
      case AppLanguage.hindi:
        return 'हिन्दी';
      case AppLanguage.english:
        return 'EN';
    }
  }

  String get fullLabel {
    switch (this) {
      case AppLanguage.bilingual:
        return 'हिन्दी / English';
      case AppLanguage.hindi:
        return 'हिन्दी';
      case AppLanguage.english:
        return 'English';
    }
  }

  static AppLanguage fromStorage(String? raw) {
    switch (raw) {
      case 'hindi':
        return AppLanguage.hindi;
      case 'english':
        return AppLanguage.english;
      case 'bilingual':
      default:
        return AppLanguage.bilingual;
    }
  }
}

String _pickSingle(String en, String hi, AppLanguage lang) {
  if (lang == AppLanguage.hindi) {
    return hi.isNotEmpty ? hi : en;
  }
  return en;
}

String _joinInline(String en, String hi, AppLanguage lang, {String sep = ' / '}) {
  if (lang == AppLanguage.english) return en;
  if (lang == AppLanguage.hindi) return hi.isNotEmpty ? hi : en;
  if (hi.isEmpty || hi == en) return en;
  return '$hi$sep$en';
}

String _joinProse(String en, String hi, AppLanguage lang) {
  if (lang == AppLanguage.english) return en;
  if (lang == AppLanguage.hindi) return hi.isNotEmpty ? hi : en;
  if (hi.isEmpty || hi == en) return en;
  if (en.isEmpty) return hi;
  return '$hi\n\n$en';
}

class KnowledgeEntry {
  const KnowledgeEntry({
    required this.id,
    required this.title,
    this.titleHi = '',
    required this.script,
    this.scriptHi = '',
    required this.tradition,
    this.traditionHi = '',
    required this.type,
    this.typeHi = '',
    required this.domain,
    this.domainHi = '',
    required this.author,
    this.authorHi = '',
    required this.era,
    this.eraHi = '',
    required this.yearSort,
    this.sourceRef = '',
    this.sourceRefHi = '',
    required this.rigor,
    required this.featured,
    required this.summary,
    this.summaryHi = '',
    this.verse = '',
    this.verseTrans = '',
    this.verseTransHi = '',
    this.classicalInsight = '',
    this.classicalInsightHi = '',
    this.modernLink = '',
    this.modernLinkHi = '',
    this.rigorNote = '',
    this.rigorNoteHi = '',
    this.takeaways = const [],
    this.takeawaysHi = const [],
    this.related = const [],
    this.labType,
    this.pageCount = 1,
    this.wordCount = 0,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String titleHi;
  final String script;
  final String scriptHi;
  final String tradition;
  final String traditionHi;
  final String type;
  final String typeHi;
  final String domain;
  final String domainHi;
  final String author;
  final String authorHi;
  final String era;
  final String eraHi;
  final int yearSort;
  final String sourceRef;
  final String sourceRefHi;
  final String rigor;
  final bool featured;
  final String summary;
  final String summaryHi;
  final String verse;
  final String verseTrans;
  final String verseTransHi;
  final String classicalInsight;
  final String classicalInsightHi;
  final String modernLink;
  final String modernLinkHi;
  final String rigorNote;
  final String rigorNoteHi;
  final List<String> takeaways;
  final List<String> takeawaysHi;
  final List<String> related;
  final String? labType;
  final int pageCount;
  final int wordCount;
  final bool isCustom;

  String displayTitle(AppLanguage lang) =>
      _joinInline(title, titleHi, lang, sep: ' · ');

  String primaryTitle(AppLanguage lang) => _pickSingle(title, titleHi, lang);

  String? secondaryTitle(AppLanguage lang) {
    if (lang != AppLanguage.bilingual) return null;
    if (titleHi.isEmpty || titleHi == title) return null;
    return title;
  }

  String displayScript(AppLanguage lang) => _pickSingle(script, scriptHi, lang);
  String displayAuthor(AppLanguage lang) => _pickSingle(author, authorHi, lang);
  String displayEra(AppLanguage lang) => _pickSingle(era, eraHi, lang);
  String displaySourceRef(AppLanguage lang) =>
      _pickSingle(sourceRef, sourceRefHi, lang);

  String displaySummary(AppLanguage lang) => _joinProse(summary, summaryHi, lang);

  String cardSummary(AppLanguage lang) {
    if (lang == AppLanguage.english) return summary;
    if (lang == AppLanguage.hindi) return summaryHi.isNotEmpty ? summaryHi : summary;
    if (summaryHi.isNotEmpty && summary.isNotEmpty && summaryHi != summary) {
      return '$summaryHi\n$summary';
    }
    return summaryHi.isNotEmpty ? summaryHi : summary;
  }

  String displayVerseTrans(AppLanguage lang) =>
      _joinProse(verseTrans, verseTransHi, lang);

  String displayClassicalInsight(AppLanguage lang) =>
      _joinProse(classicalInsight, classicalInsightHi, lang);

  String displayModernLink(AppLanguage lang) =>
      _joinProse(modernLink, modernLinkHi, lang);

  String displayRigorNote(AppLanguage lang) =>
      _joinProse(rigorNote, rigorNoteHi, lang);

  List<String> displayTakeaways(AppLanguage lang) {
    if (lang == AppLanguage.english) return takeaways;
    if (lang == AppLanguage.hindi) {
      return takeawaysHi.isNotEmpty ? takeawaysHi : takeaways;
    }
    if (takeawaysHi.isEmpty) return takeaways;
    final len = takeaways.length > takeawaysHi.length
        ? takeaways.length
        : takeawaysHi.length;
    final merged = <String>[];
    for (var i = 0; i < len; i++) {
      final hi = i < takeawaysHi.length ? takeawaysHi[i] : '';
      final en = i < takeaways.length ? takeaways[i] : '';
      if (hi.isNotEmpty && en.isNotEmpty && hi != en) {
        merged.add('$hi\n$en');
      } else {
        merged.add(hi.isNotEmpty ? hi : en);
      }
    }
    return merged;
  }

  String displayDomain(AppLanguage lang) => _joinInline(domain, domainHi, lang);
  String displayType(AppLanguage lang) => _joinInline(type, typeHi, lang);
  String displayTradition(AppLanguage lang) =>
      _joinInline(tradition, traditionHi, lang);

  String get artworkAsset {
    switch (domain) {
      case 'Cosmology & Physics':
        return 'assets/images/cosmology.jpg';
      case 'Mathematics & Computation':
        return 'assets/images/mathematics.jpg';
      case 'Consciousness & Mind':
        return 'assets/images/consciousness.jpg';
      case 'Medicine & Biology':
        return 'assets/images/medicine.jpg';
      case 'Linguistics & Logic':
        return 'assets/images/linguistics.jpg';
      case 'Acoustics & Architecture':
        return 'assets/images/architecture.jpg';
      default:
        return 'assets/images/systems.jpg';
    }
  }

  factory KnowledgeEntry.fromJson(Map<String, dynamic> json, {bool isCustom = false}) {
    return KnowledgeEntry(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      titleHi: (json['titleHi'] ?? '').toString(),
      script: (json['script'] ?? '').toString(),
      scriptHi: (json['scriptHi'] ?? '').toString(),
      tradition: (json['tradition'] ?? 'Bridge').toString(),
      traditionHi: (json['traditionHi'] ?? '').toString(),
      type: (json['type'] ?? 'Book').toString(),
      typeHi: (json['typeHi'] ?? '').toString(),
      domain: (json['domain'] ?? 'Systems & Strategy').toString(),
      domainHi: (json['domainHi'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      authorHi: (json['authorHi'] ?? '').toString(),
      era: (json['era'] ?? '').toString(),
      eraHi: (json['eraHi'] ?? '').toString(),
      yearSort: (json['yearSort'] is num) ? (json['yearSort'] as num).toInt() : 0,
      sourceRef: (json['sourceRef'] ?? '').toString(),
      sourceRefHi: (json['sourceRefHi'] ?? '').toString(),
      rigor: (json['rigor'] ?? 'Parallel').toString(),
      featured: json['featured'] == true,
      summary: (json['summary'] ?? '').toString(),
      summaryHi: (json['summaryHi'] ?? '').toString(),
      verse: (json['verse'] ?? '').toString(),
      verseTrans: (json['verseTrans'] ?? '').toString(),
      verseTransHi: (json['verseTransHi'] ?? '').toString(),
      classicalInsight: (json['classicalInsight'] ?? '').toString(),
      classicalInsightHi: (json['classicalInsightHi'] ?? '').toString(),
      modernLink: (json['modernLink'] ?? '').toString(),
      modernLinkHi: (json['modernLinkHi'] ?? '').toString(),
      rigorNote: (json['rigorNote'] ?? '').toString(),
      rigorNoteHi: (json['rigorNoteHi'] ?? '').toString(),
      takeaways: (json['takeaways'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      takeawaysHi: (json['takeawaysHi'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      related: (json['related'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      labType: json['labType']?.toString(),
      pageCount: (json['pageCount'] is num) ? (json['pageCount'] as num).toInt() : 1,
      wordCount: (json['wordCount'] is num) ? (json['wordCount'] as num).toInt() : 0,
      isCustom: isCustom || json['isCustom'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        if (titleHi.isNotEmpty) 'titleHi': titleHi,
        'script': script,
        if (scriptHi.isNotEmpty) 'scriptHi': scriptHi,
        'tradition': tradition,
        if (traditionHi.isNotEmpty) 'traditionHi': traditionHi,
        'type': type,
        if (typeHi.isNotEmpty) 'typeHi': typeHi,
        'domain': domain,
        if (domainHi.isNotEmpty) 'domainHi': domainHi,
        'author': author,
        if (authorHi.isNotEmpty) 'authorHi': authorHi,
        'era': era,
        if (eraHi.isNotEmpty) 'eraHi': eraHi,
        'yearSort': yearSort,
        if (sourceRef.isNotEmpty) 'sourceRef': sourceRef,
        if (sourceRefHi.isNotEmpty) 'sourceRefHi': sourceRefHi,
        'rigor': rigor,
        'featured': featured,
        'summary': summary,
        if (summaryHi.isNotEmpty) 'summaryHi': summaryHi,
        'verse': verse,
        'verseTrans': verseTrans,
        if (verseTransHi.isNotEmpty) 'verseTransHi': verseTransHi,
        'classicalInsight': classicalInsight,
        if (classicalInsightHi.isNotEmpty)
          'classicalInsightHi': classicalInsightHi,
        'modernLink': modernLink,
        if (modernLinkHi.isNotEmpty) 'modernLinkHi': modernLinkHi,
        'rigorNote': rigorNote,
        if (rigorNoteHi.isNotEmpty) 'rigorNoteHi': rigorNoteHi,
        'takeaways': takeaways,
        if (takeawaysHi.isNotEmpty) 'takeawaysHi': takeawaysHi,
        'related': related,
        'labType': labType,
        'pageCount': pageCount,
        'wordCount': wordCount,
        'isCustom': isCustom,
      };
}

class FolioChapterMeta {
  const FolioChapterMeta({
    required this.index,
    required this.heading,
    required this.headingHi,
  });

  final int index;
  final String heading;
  final String headingHi;

  String displayHeading(AppLanguage lang) => _pickSingle(heading, headingHi, lang);

  factory FolioChapterMeta.fromJson(Map<String, dynamic> json) => FolioChapterMeta(
        index: (json['index'] is num) ? (json['index'] as num).toInt() : 0,
        heading: (json['heading'] ?? '').toString(),
        headingHi: (json['headingHi'] ?? '').toString(),
      );
}

class FolioPageContent {
  const FolioPageContent({
    required this.chapterIndex,
    required this.heading,
    required this.headingHi,
    required this.body,
    required this.bodyHi,
    this.verse = '',
    this.verseTrans = '',
    this.verseTransHi = '',
  });

  final int chapterIndex;
  final String heading;
  final String headingHi;
  final String body;
  final String bodyHi;
  final String verse;
  final String verseTrans;
  final String verseTransHi;

  String displayHeading(AppLanguage lang) =>
      _joinInline(heading, headingHi, lang, sep: ' · ');

  String displayBody(AppLanguage lang) => _joinProse(body, bodyHi, lang);

  String displayVerseTrans(AppLanguage lang) =>
      _joinProse(verseTrans, verseTransHi, lang);

  factory FolioPageContent.fromJson(Map<String, dynamic> json) => FolioPageContent(
        chapterIndex: (json['chapterIndex'] is num)
            ? (json['chapterIndex'] as num).toInt()
            : 0,
        heading: (json['heading'] ?? '').toString(),
        headingHi: (json['headingHi'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
        bodyHi: (json['bodyHi'] ?? '').toString(),
        verse: (json['verse'] ?? '').toString(),
        verseTrans: (json['verseTrans'] ?? '').toString(),
        verseTransHi: (json['verseTransHi'] ?? '').toString(),
      );
}

class FolioSourceRef {
  const FolioSourceRef({required this.label, this.url = ''});
  final String label;
  final String url;

  factory FolioSourceRef.fromJson(Map<String, dynamic> json) => FolioSourceRef(
        label: (json['label'] ?? '').toString(),
        url: (json['url'] ?? '').toString(),
      );
}

class FolioMonograph {
  const FolioMonograph({
    required this.id,
    required this.wordCount,
    required this.pageCount,
    required this.chapterCount,
    required this.chapters,
    required this.pages,
    required this.sources,
  });

  final String id;
  final int wordCount;
  final int pageCount;
  final int chapterCount;
  final List<FolioChapterMeta> chapters;
  final List<FolioPageContent> pages;
  final List<FolioSourceRef> sources;

  factory FolioMonograph.fromRawJson(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return FolioMonograph(
      id: (map['id'] ?? '').toString(),
      wordCount: (map['wordCount'] is num) ? (map['wordCount'] as num).toInt() : 0,
      pageCount: (map['pageCount'] is num) ? (map['pageCount'] as num).toInt() : 0,
      chapterCount:
          (map['chapterCount'] is num) ? (map['chapterCount'] as num).toInt() : 0,
      chapters: (map['chapters'] as List<dynamic>? ?? [])
          .map((e) => FolioChapterMeta.fromJson(e as Map<String, dynamic>))
          .toList(),
      pages: (map['pages'] as List<dynamic>? ?? [])
          .map((e) => FolioPageContent.fromJson(e as Map<String, dynamic>))
          .toList(),
      sources: (map['sources'] as List<dynamic>? ?? [])
          .map((e) => FolioSourceRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ConceptBridge {
  const ConceptBridge({
    required this.id,
    required this.sanskrit,
    required this.term,
    this.termHi = '',
    required this.gloss,
    this.glossHi = '',
    required this.modern,
    this.modernHi = '',
    required this.source,
    this.sourceHi = '',
    required this.rigor,
    required this.vedicDesc,
    this.vedicDescHi = '',
    required this.modernDesc,
    this.modernDescHi = '',
    required this.limit,
    this.limitHi = '',
  });

  final String id;
  final String sanskrit;
  final String term;
  final String termHi;
  final String gloss;
  final String glossHi;
  final String modern;
  final String modernHi;
  final String source;
  final String sourceHi;
  final String rigor;
  final String vedicDesc;
  final String vedicDescHi;
  final String modernDesc;
  final String modernDescHi;
  final String limit;
  final String limitHi;

  String displayTerm(AppLanguage lang) => _joinInline(term, termHi, lang, sep: ' · ');
  String displayGloss(AppLanguage lang) => _joinInline(gloss, glossHi, lang, sep: ' · ');
  String displayModern(AppLanguage lang) => _joinInline(modern, modernHi, lang, sep: ' · ');
  String displaySource(AppLanguage lang) => _pickSingle(source, sourceHi, lang);
  String displayVedicDesc(AppLanguage lang) => _joinProse(vedicDesc, vedicDescHi, lang);
  String displayModernDesc(AppLanguage lang) => _joinProse(modernDesc, modernDescHi, lang);
  String displayLimit(AppLanguage lang) => _joinProse(limit, limitHi, lang);

  factory ConceptBridge.fromJson(Map<String, dynamic> json) {
    return ConceptBridge(
      id: (json['id'] ?? '').toString(),
      sanskrit: (json['sanskrit'] ?? '').toString(),
      term: (json['term'] ?? '').toString(),
      termHi: (json['termHi'] ?? '').toString(),
      gloss: (json['gloss'] ?? '').toString(),
      glossHi: (json['glossHi'] ?? '').toString(),
      modern: (json['modern'] ?? '').toString(),
      modernHi: (json['modernHi'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      sourceHi: (json['sourceHi'] ?? '').toString(),
      rigor: (json['rigor'] ?? 'Parallel').toString(),
      vedicDesc: (json['vedicDesc'] ?? '').toString(),
      vedicDescHi: (json['vedicDescHi'] ?? '').toString(),
      modernDesc: (json['modernDesc'] ?? '').toString(),
      modernDescHi: (json['modernDescHi'] ?? '').toString(),
      limit: (json['limit'] ?? '').toString(),
      limitHi: (json['limitHi'] ?? '').toString(),
    );
  }
}

class GuidedPath {
  const GuidedPath({
    required this.id,
    required this.title,
    this.titleHi = '',
    required this.duration,
    this.durationHi = '',
    required this.desc,
    this.descHi = '',
    required this.ids,
  });

  final String id;
  final String title;
  final String titleHi;
  final String duration;
  final String durationHi;
  final String desc;
  final String descHi;
  final List<String> ids;

  String displayTitle(AppLanguage lang) =>
      _joinInline(title, titleHi, lang, sep: ' · ');
  String displayDuration(AppLanguage lang) =>
      _joinInline(duration, durationHi, lang, sep: ' · ');
  String displayDesc(AppLanguage lang) => _joinProse(desc, descHi, lang);

  factory GuidedPath.fromJson(Map<String, dynamic> json) {
    return GuidedPath(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      titleHi: (json['titleHi'] ?? '').toString(),
      duration: (json['duration'] ?? '').toString(),
      durationHi: (json['durationHi'] ?? '').toString(),
      desc: (json['desc'] ?? '').toString(),
      descHi: (json['descHi'] ?? '').toString(),
      ids: (json['ids'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    );
  }
}

class ArchiveBundle {
  const ArchiveBundle({
    required this.entries,
    required this.bridges,
    required this.paths,
  });

  final List<KnowledgeEntry> entries;
  final List<ConceptBridge> bridges;
  final List<GuidedPath> paths;

  factory ArchiveBundle.fromRawJson(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return ArchiveBundle(
      entries: (map['entries'] as List<dynamic>)
          .map((e) => KnowledgeEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      bridges: (map['bridges'] as List<dynamic>)
          .map((e) => ConceptBridge.fromJson(e as Map<String, dynamic>))
          .toList(),
      paths: (map['paths'] as List<dynamic>)
          .map((e) => GuidedPath.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PillarMeta {
  const PillarMeta({
    required this.domain,
    required this.titleHi,
    required this.sanskrit,
    required this.tagline,
    required this.taglineHi,
    required this.asset,
  });

  final String domain;
  final String titleHi;
  final String sanskrit;
  final String tagline;
  final String taglineHi;
  final String asset;

  String displayDomain(AppLanguage lang) => _joinInline(domain, titleHi, lang);
  String displayTagline(AppLanguage lang) {
    if (lang == AppLanguage.english) return tagline;
    if (lang == AppLanguage.hindi) return taglineHi;
    return '$taglineHi · $tagline';
  }
}

const kPillars = <PillarMeta>[
  PillarMeta(
    domain: 'Cosmology & Physics',
    titleHi: 'ब्रह्माण्ड व भौतिकी',
    sanskrit: 'ब्रह्माण्ड',
    tagline: 'Nāsadīya · Relativity · Noether · Quantum',
    taglineHi: 'नासदीय · सापेक्षता · नोदर · क्वांटम',
    asset: 'assets/images/cosmology.jpg',
  ),
  PillarMeta(
    domain: 'Mathematics & Computation',
    titleHi: 'गणित व संगणना',
    sanskrit: 'गणित',
    tagline: 'Śulba · Zero · Piṅgala · Kerala Series',
    taglineHi: 'शुल्ब · शून्य · पिङ्गल · केरल श्रेणी',
    asset: 'assets/images/mathematics.jpg',
  ),
  PillarMeta(
    domain: 'Consciousness & Mind',
    titleHi: 'चेतना व मन',
    sanskrit: 'चेतना',
    tagline: 'Māṇḍūkya · Kaṭha · Yoga · Predictive Brain',
    taglineHi: 'माण्डूक्य · कठ · योग · पूर्वानुमानी मस्तिष्क',
    asset: 'assets/images/consciousness.jpg',
  ),
  PillarMeta(
    domain: 'Medicine & Biology',
    titleHi: 'आयुर्वेद व जीवविज्ञान',
    sanskrit: 'आयुर्वेद',
    tagline: 'Caraka · Suśruta · Circadian · Vagal HRV',
    taglineHi: 'चरक · सुश्रुत · जैव-घड़ी · वेगस एचआरवी',
    asset: 'assets/images/medicine.jpg',
  ),
  PillarMeta(
    domain: 'Linguistics & Logic',
    titleHi: 'व्याकरण व तर्कशास्त्र',
    sanskrit: 'तर्क-व्याकरण',
    tagline: 'Pāṇini · Sphoṭa · Nyāya · Attention AI',
    taglineHi: 'पाणिनि · स्फोट · न्याय · अटेंशन एआई',
    asset: 'assets/images/linguistics.jpg',
  ),
  PillarMeta(
    domain: 'Acoustics & Architecture',
    titleHi: 'स्थापत्य, धातु व नाद',
    sanskrit: 'स्थापत्य-नाद',
    tagline: 'Stepwells · Iron Pillar · Wootz · Nāṭyaśāstra',
    taglineHi: 'वाव · लौह स्तंभ · वुट्ज़ · नाट्यशास्त्र',
    asset: 'assets/images/architecture.jpg',
  ),
  PillarMeta(
    domain: 'Systems & Strategy',
    titleHi: 'नीति व प्रणाली विज्ञान',
    sanskrit: 'नीति-तन्त्र',
    tagline: 'Gītā · Arthaśāstra · Meadows · Agency',
    taglineHi: 'गीता · अर्थशास्त्र · मीडोज़ · प्रणाली सोच',
    asset: 'assets/images/systems.jpg',
  ),
];
