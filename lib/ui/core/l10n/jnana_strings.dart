import '../../../domain/models/knowledge_models.dart';

class JnanaStrings {
  JnanaStrings._();

  static String t(AppLanguage lang, String hi, String en, {String sep = ' / '}) {
    switch (lang) {
      case AppLanguage.hindi:
        return hi;
      case AppLanguage.english:
        return en;
      case AppLanguage.bilingual:
        if (hi == en) return en;
        return '$hi$sep$en';
    }
  }

  // Navigation tabs
  static String navCosmos(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'ब्रह्माण्ड',
        AppLanguage.english => 'Cosmos',
        AppLanguage.bilingual => 'ब्रह्माण्ड',
      };

  static String navLibrary(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'ग्रंथालय',
        AppLanguage.english => 'Library',
        AppLanguage.bilingual => 'ग्रंथालय',
      };

  static String navLabs(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'प्रयोग',
        AppLanguage.english => 'Labs',
        AppLanguage.bilingual => 'प्रयोग',
      };

  static String navBridges(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'सेतु',
        AppLanguage.english => 'Bridges',
        AppLanguage.bilingual => 'सेतु',
      };

  static String navSanctuary(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'संग्रह',
        AppLanguage.english => 'Sanctuary',
        AppLanguage.bilingual => 'संग्रह',
      };

  static String? navSubLabel(AppLanguage lang, int index) {
    if (lang != AppLanguage.bilingual) return null;
    const subs = ['Cosmos', 'Library', 'Labs', 'Bridges', 'Save'];
    return subs[index];
  }

  // Domain / Tradition / Type / Rigor labels
  static String domainLabel(AppLanguage lang, String domain) {
    for (final p in kPillars) {
      if (p.domain == domain) return p.displayDomain(lang);
    }
    return domain;
  }

  static String traditionLabel(AppLanguage lang, String tradition) {
    const map = {
      'All': 'सभी',
      'Vedic': 'वैदिक-शास्त्रीय',
      'Modern Science': 'आधुनिक विज्ञान',
      'Modern': 'आधुनिक विज्ञान',
      'Bridge': 'सेतु-तुलनात्मक',
    };
    final hi = map[tradition] ?? tradition;
    return t(lang, hi, tradition);
  }

  static String typeLabel(AppLanguage lang, String type) {
    const map = {
      'All': 'सभी',
      'Scripture': 'शास्त्र व सूक्त',
      'Treatise': 'मूल ग्रंथ',
      'Paper': 'शोध पत्र',
      'Book': 'पुस्तक',
      'Case Study': 'प्रकरण अध्ययन',
      'Cheat Code': 'सूत्र व कुंजी',
    };
    final hi = map[type] ?? type;
    return t(lang, hi, type);
  }

  static String rigorLabel(AppLanguage lang, String rigor) {
    const map = {
      'Verified': 'प्रमाणित तथ्य',
      'Established': 'प्रमाणित तथ्य',
      'Parallel': 'सैद्धांतिक समानांतर',
      'Caution': 'दार्शनिक / सीमित प्रमाण',
      'Speculative': 'दार्शनिक परिकल्पना',
    };
    final hi = map[rigor] ?? rigor;
    return t(lang, hi, rigor);
  }

  static String heroHeadline(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'वैदिक और आधुनिक\nविज्ञान का अनंत कोश।',
        AppLanguage.english => 'Infinite archive of\nVedic & modern science.',
        AppLanguage.bilingual => 'वैदिक और आधुनिक विज्ञान का अनंत कोश\nInfinite archive of Vedic & modern science.',
      };

  // Cosmos View
  static String cosmosOverline(AppLanguage lang) => t(
        lang,
        'जीवंत अनंत ज्ञान कोश',
        'LIVING INFINITE KNOWLEDGE ARCHIVE',
      );

  static String cosmosSubtitle(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi =>
          'ऋग्वेद, उपनिषद, आर्यभट और पाणिनि से लेकर क्वांटम क्षेत्र, गॉडेल, क्रिस्पर और प्रयोगात्मक प्रमाण तक — 100% सत्यापित स्रोतों के साथ।',
        AppLanguage.english =>
          'From Ṛgveda, Upaniṣads, Āryabhaṭa, and Pāṇini to Quantum Fields, Gödel, CRISPR, and Empirical Case Studies — with verified primary sources.',
        AppLanguage.bilingual =>
          'ऋग्वेद, उपनिषद, आर्यभट और पाणिनि से क्वांटम भौतिकी, गॉडेल व आधुनिक विज्ञान तक — सत्यापित मूल स्रोतों सहित द्विभाषी ज्ञान-कोश।\nFrom primary Vedic treatises to modern physics, computation & empirical case studies.',
      };

  static String statFolios(AppLanguage lang) => t(lang, 'अध्याय', 'Folios');
  static String statCases(AppLanguage lang) => t(lang, 'प्रकरण', 'Cases');
  static String statCheatCodes(AppLanguage lang) => t(lang, 'सूत्र', 'Codes');
  static String statVerifiedSources(AppLanguage lang) => t(lang, 'सत्यापित', 'Verified');

  static String featuredOverline(AppLanguage lang) =>
      t(lang, 'चयनित शिलालेख व ग्रंथ', 'FEATURED FOLIOS');
  static String exploreAll(AppLanguage lang) => t(lang, 'सभी देखें', 'View All');
  static String openFolio(AppLanguage lang) => t(lang, 'अध्याय पढ़ें', 'Open Folio');

  static String pillarsOverline(AppLanguage lang) =>
      t(lang, 'ज्ञान के सात स्तंभ', 'SEVEN PILLARS OF KNOWLEDGE');
  static String pillarsSubtitle(AppLanguage lang) =>
      t(lang, 'शास्त्रीय और आधुनिक अनुशासन', 'Classical & modern disciplines');

  static String guidedPathsOverline(AppLanguage lang) =>
      t(lang, 'निर्देशित अध्ययन पथ', 'GUIDED READING PATHS');
  static String guidedPathsSubtitle(AppLanguage lang) =>
      t(lang, 'अंतर-विषयक क्रमबद्ध यात्राएँ', 'Curated cross-disciplinary journeys');

  static String timelineOverline(AppLanguage lang) =>
      t(lang, 'विचारों की कालरेखा', 'CHRONOLOGICAL TIMELINE');
  static String timelineSubtitle(AppLanguage lang) =>
      t(lang, '1500 ईसा पूर्व से 2024 ईस्वी तक', '1500 BCE to 2024 CE verified milestones');

  // Library View
  static String libraryTitle(AppLanguage lang) =>
      t(lang, 'अनंत ग्रंथालय', 'The Infinite Library');
  static String searchHint(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi => 'खोजें: पाणिनि, शून्य, नासदीय, लौह स्तंभ, ISBN/DOI...',
        AppLanguage.english => 'Search: Pāṇini, Zero, Nāsadīya, Iron Pillar, DOI...',
        AppLanguage.bilingual => 'खोजें / Search: पाणिनि, Zero, नासदीय, Noether...',
      };
  static String filterAll(AppLanguage lang) => t(lang, 'सभी', 'All');
  static String filterSaved(AppLanguage lang) => t(lang, 'सहेजे गए', 'Saved');
  static String clearFilters(AppLanguage lang) => t(lang, 'रीसेट', 'Clear');
  static String emptyLibraryTitle(AppLanguage lang) =>
      t(lang, 'कोई मेल खाता अध्याय नहीं मिला', 'No matching folios found');
  static String emptyLibraryDesc(AppLanguage lang) =>
      t(lang, 'अन्य कीवर्ड या फ़िल्टर आज़माएँ।', 'Try clearing filters or searching another term.');
  static String entriesCount(AppLanguage lang, int n) => switch (lang) {
        AppLanguage.hindi => '$n सत्यापित अध्याय',
        AppLanguage.english => '$n verified folios',
        AppLanguage.bilingual => '$n अध्याय / folios',
      };

  // Labs View
  static String labsOverline(AppLanguage lang) =>
      t(lang, 'अंतरक्रियात्मक वैज्ञानिक प्रयोगशाला', 'INTERACTIVE KNOWLEDGE LABS');
  static String labsTitle(AppLanguage lang) =>
      t(lang, 'शास्त्र व विज्ञान की 6 जीवंत प्रयोगशालाएँ', '6 Hands-On Classical & Modern Calculators');
  static String labNames(AppLanguage lang, int idx) {
    const hi = [
      'पिंगल द्विआधारी छंद',
      'केरल π श्रेणी अभिसरण',
      'वैदिक त्रिकाल चक्र',
      'नाड़ी-हृदय (HRV) लय',
      'माण्डूक्य चतुष्पाद मानचित्र',
      'नोदर समरूपता व संरक्षण',
    ];
    const en = [
      'Piṅgala Binary',
      'Kerala π Series',
      'Vedic Cosmic Clocks',
      'Prāṇāyāma HRV',
      'Māṇḍūkya Consciousness',
      'Noether Symmetry',
    ];
    return t(lang, hi[idx], en[idx], sep: ' · ');
  }

  // Bridges View
  static String bridgesOverline(AppLanguage lang) =>
      t(lang, 'प्रामाणिक ज्ञान-सेतु', 'AUTHENTIC CONCEPT BRIDGES');
  static String bridgesTitle(AppLanguage lang) =>
      t(lang, 'संस्कृत सिद्धांत व आधुनिक विज्ञान तुलना', 'Sanskrit Concepts vs. Modern Models');
  static String bridgesSubtitle(AppLanguage lang) => switch (lang) {
        AppLanguage.hindi =>
          'प्रत्येक सेतु का स्पष्ट वर्गीकरण: क्या ऐतिहासिक/प्रयोगसिद्ध प्रमाणित है, कहाँ संरचनात्मक समानांतर है, और कहाँ वैज्ञानिक सीमाएँ हैं।',
        AppLanguage.english =>
          'Every bridge separates historically attested facts, structural parallels, and strict scientific boundaries.',
        AppLanguage.bilingual =>
          'ऐतिहासिक तथ्य, सैद्धांतिक समानांतर और वैज्ञानिक सीमाओं का स्पष्ट विश्लेषण।\nClear boundary between attested fact, structural parallel, and limits.',
      };
  static String classicalSourceLabel(AppLanguage lang) =>
      t(lang, 'शास्त्रीय मूल आधार', 'Classical Basis');
  static String modernModelLabel(AppLanguage lang) =>
      t(lang, 'आधुनिक वैज्ञानिक प्रतिरूप', 'Modern Scientific Model');
  static String boundaryNoteLabel(AppLanguage lang) =>
      t(lang, 'वैज्ञानिक सीमा व सावधानी', 'Methodological Boundary');

  // Sanctuary View
  static String sanctuaryOverline(AppLanguage lang) =>
      t(lang, 'व्यक्तिगत अध्ययन कक्ष', 'PERSONAL STUDY SANCTUARY');
  static String sanctuaryTitle(AppLanguage lang) =>
      t(lang, 'आपका ज्ञान संग्रह और प्रगति', 'Your Archive, Bookmarks & Custom Folios');
  static String appLanguageHeading(AppLanguage lang) =>
      t(lang, 'मुख्य भाषा (App Language)', 'Primary App Language');
  static String manuscriptTheme(AppLanguage lang) =>
      t(lang, 'ताड़पत्र दिवस पठन थीम', 'Parchment Day Theme');
  static String manuscriptThemeSub(AppLanguage lang) =>
      t(lang, 'रात्रि वेधशाला व प्रातः ताड़पत्र के बीच स्विच करें', 'Switch between Obsidian Night & Daylight Parchment');
  static String coverageLabel(AppLanguage lang) =>
      t(lang, 'अध्ययन पूर्णता', 'Archive Coverage');
  static String addFolioBtn(AppLanguage lang) =>
      t(lang, 'नया अध्याय जोड़ें', 'Add Custom Folio');
  static String exportJsonBtn(AppLanguage lang) =>
      t(lang, 'JSON निर्यात करें', 'Export Archive JSON');
  static String savedFoliosHeading(AppLanguage lang) =>
      t(lang, 'सहेजे गए अध्याय', 'Saved Bookmarks');
  static String customFoliosHeading(AppLanguage lang) =>
      t(lang, 'आपके निजी अध्याय', 'Personal Folios');

  // Reader Screen
  static String sourceCitationTitle(AppLanguage lang) =>
      t(lang, 'प्रामाणिक मूल स्रोत व संदर्भ', 'VERIFIED PRIMARY SOURCE & CITATION');
  static String primaryVerseTitle(AppLanguage lang) =>
      t(lang, 'मूल संस्कृत / सूत्र उद्धरण', 'PRIMARY INSCRIPTION / FORMULA');
  static String overviewTitle(AppLanguage lang) =>
      t(lang, 'सारांश', 'OVERVIEW');
  static String classicalInsightTitle(AppLanguage lang) =>
      t(lang, 'शास्त्रीय व ऐतिहासिक अंतर्दृष्टि', 'CLASSICAL & HISTORICAL INSIGHT');
  static String modernLinkTitle(AppLanguage lang) =>
      t(lang, 'आधुनिक विज्ञान से संबंध', 'MODERN SCIENTIFIC CORRELATION');
  static String cheatCodeTitle(AppLanguage lang) =>
      t(lang, 'मुख्य सूत्र व त्वरित कुंजी', 'CHEAT CODE & KEY TAKEAWAYS');
  static String epistemicTitle(AppLanguage lang) =>
      t(lang, 'प्रमाणिकता मूल्यांकन', 'EPISTEMIC RIGOR ASSESSMENT');
  static String relatedTitle(AppLanguage lang) =>
      t(lang, 'संबद्ध अध्याय', 'CONNECTED FOLIOS');
  static String markComplete(AppLanguage lang) =>
      t(lang, 'पठित चिह्नित करें', 'Mark Studied');
  static String markedComplete(AppLanguage lang) =>
      t(lang, 'पठित पूर्ण', 'Studied ✓');
  static String openLabButton(AppLanguage lang) =>
      t(lang, 'संबद्ध प्रयोगशाला खोलें', 'Launch Interactive Lab');
}
