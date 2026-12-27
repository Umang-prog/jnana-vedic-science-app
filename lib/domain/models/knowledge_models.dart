import 'dart:convert';

class KnowledgeEntry {
  const KnowledgeEntry({
    required this.id,
    required this.title,
    required this.script,
    required this.tradition,
    required this.type,
    required this.domain,
    required this.author,
    required this.era,
    required this.yearSort,
    required this.rigor,
    required this.featured,
    required this.summary,
    this.verse = '',
    this.verseTrans = '',
    this.classicalInsight = '',
    this.modernLink = '',
    this.rigorNote = '',
    this.takeaways = const [],
    this.related = const [],
    this.labType,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String script;
  final String tradition;
  final String type;
  final String domain;
  final String author;
  final String era;
  final int yearSort;
  final String rigor;
  final bool featured;
  final String summary;
  final String verse;
  final String verseTrans;
  final String classicalInsight;
  final String modernLink;
  final String rigorNote;
  final List<String> takeaways;
  final List<String> related;
  final String? labType;
  final bool isCustom;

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
      script: (json['script'] ?? '').toString(),
      tradition: (json['tradition'] ?? 'Bridge').toString(),
      type: (json['type'] ?? 'Book').toString(),
      domain: (json['domain'] ?? 'Systems & Strategy').toString(),
      author: (json['author'] ?? '').toString(),
      era: (json['era'] ?? '').toString(),
      yearSort: (json['yearSort'] is num) ? (json['yearSort'] as num).toInt() : 0,
      rigor: (json['rigor'] ?? 'Parallel').toString(),
      featured: json['featured'] == true,
      summary: (json['summary'] ?? '').toString(),
      verse: (json['verse'] ?? '').toString(),
      verseTrans: (json['verseTrans'] ?? '').toString(),
      classicalInsight: (json['classicalInsight'] ?? '').toString(),
      modernLink: (json['modernLink'] ?? '').toString(),
      rigorNote: (json['rigorNote'] ?? '').toString(),
      takeaways: (json['takeaways'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      related: (json['related'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      labType: json['labType']?.toString(),
      isCustom: isCustom || json['isCustom'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'script': script,
        'tradition': tradition,
        'type': type,
        'domain': domain,
        'author': author,
        'era': era,
        'yearSort': yearSort,
        'rigor': rigor,
        'featured': featured,
        'summary': summary,
        'verse': verse,
        'verseTrans': verseTrans,
        'classicalInsight': classicalInsight,
        'modernLink': modernLink,
        'rigorNote': rigorNote,
        'takeaways': takeaways,
        'related': related,
        'labType': labType,
        'isCustom': isCustom,
      };
}

class ConceptBridge {
  const ConceptBridge({
    required this.id,
    required this.sanskrit,
    required this.term,
    required this.gloss,
    required this.modern,
    required this.source,
    required this.rigor,
    required this.vedicDesc,
    required this.modernDesc,
    required this.limit,
  });

  final String id;
  final String sanskrit;
  final String term;
  final String gloss;
  final String modern;
  final String source;
  final String rigor;
  final String vedicDesc;
  final String modernDesc;
  final String limit;

  factory ConceptBridge.fromJson(Map<String, dynamic> json) {
    return ConceptBridge(
      id: (json['id'] ?? '').toString(),
      sanskrit: (json['sanskrit'] ?? '').toString(),
      term: (json['term'] ?? '').toString(),
      gloss: (json['gloss'] ?? '').toString(),
      modern: (json['modern'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      rigor: (json['rigor'] ?? 'Parallel').toString(),
      vedicDesc: (json['vedicDesc'] ?? '').toString(),
      modernDesc: (json['modernDesc'] ?? '').toString(),
      limit: (json['limit'] ?? '').toString(),
    );
  }
}

class GuidedPath {
  const GuidedPath({
    required this.id,
    required this.title,
    required this.duration,
    required this.desc,
    required this.ids,
  });

  final String id;
  final String title;
  final String duration;
  final String desc;
  final List<String> ids;

  factory GuidedPath.fromJson(Map<String, dynamic> json) {
    return GuidedPath(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      duration: (json['duration'] ?? '').toString(),
      desc: (json['desc'] ?? '').toString(),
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
    required this.sanskrit,
    required this.tagline,
    required this.asset,
  });

  final String domain;
  final String sanskrit;
  final String tagline;
  final String asset;
}

const kPillars = <PillarMeta>[
  PillarMeta(
    domain: 'Cosmology & Physics',
    sanskrit: 'ब्रह्माण्ड',
    tagline: 'Nāsadīya · Relativity · Noether · Quantum',
    asset: 'assets/images/cosmology.jpg',
  ),
  PillarMeta(
    domain: 'Mathematics & Computation',
    sanskrit: 'गणित',
    tagline: 'Śulba · Zero · Piṅgala · Kerala Series',
    asset: 'assets/images/mathematics.jpg',
  ),
  PillarMeta(
    domain: 'Consciousness & Mind',
    sanskrit: 'चेतना',
    tagline: 'Māṇḍūkya · Kaṭha · Yoga · Predictive Brain',
    asset: 'assets/images/consciousness.jpg',
  ),
  PillarMeta(
    domain: 'Medicine & Biology',
    sanskrit: 'आयुर्वेद',
    tagline: 'Caraka · Suśruta · Circadian · Vagal HRV',
    asset: 'assets/images/medicine.jpg',
  ),
  PillarMeta(
    domain: 'Linguistics & Logic',
    sanskrit: 'तर्क-व्याकरण',
    tagline: 'Pāṇini · Sphoṭa · Nyāya · Attention AI',
    asset: 'assets/images/linguistics.jpg',
  ),
  PillarMeta(
    domain: 'Acoustics & Architecture',
    sanskrit: 'स्थापत्य-नाद',
    tagline: 'Stepwells · Iron Pillar · Wootz · Nāṭyaśāstra',
    asset: 'assets/images/architecture.jpg',
  ),
  PillarMeta(
    domain: 'Systems & Strategy',
    sanskrit: 'नीति-तन्त्र',
    tagline: 'Gītā · Arthaśāstra · Meadows · Agency',
    asset: 'assets/images/systems.jpg',
  ),
];
