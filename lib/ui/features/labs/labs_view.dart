import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../../core/l10n/jnana_strings.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/celestial_painter.dart';
import '../../core/widgets/fluid_motion.dart';
import '../../core/widgets/language_pill.dart';
import '../../core/widgets/rich_prose.dart';
import '../reader/folio_reader_screen.dart';

class LabsView extends StatefulWidget {
  const LabsView({super.key, required this.store, this.scrollController});
  final ArchiveStore store;
  final ScrollController? scrollController;

  @override
  State<LabsView> createState() => _LabsViewState();
}

class _LabsViewState extends State<LabsView> {
  // Lab 1: Resonance Breath
  Timer? _breathTimer;
  bool _breathActive = false;
  bool _inhaling = true;
  double _remain = 5.5;

  // Lab 2: Tridosha 24h Solar Clock
  double _solarHour = 10.5;

  // Lab 3: Nikhilam
  double _nikA = 96;
  double _nikB = 94;

  // Lab 4: Urdhva-Tiryagbhyam (Any 2-digit numbers)
  double _urdA = 23;
  double _urdB = 47;

  // Lab 5: Pingala Binary
  double _pingala = 42;

  // Lab 6: Sulba sqrt(2) step
  int _sulbaStep = 4;

  @override
  void dispose() {
    _breathTimer?.cancel();
    super.dispose();
  }

  void _toggleBreath() {
    HapticFeedback.lightImpact();
    if (_breathActive) {
      _breathTimer?.cancel();
      setState(() {
        _breathActive = false;
        _remain = 5.5;
        _inhaling = true;
      });
      return;
    }
    setState(() {
      _breathActive = true;
      _inhaling = true;
      _remain = 5.5;
    });
    _breathTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      setState(() {
        _remain = (_remain - 0.1).clamp(0.0, 5.5);
        if (_remain <= 0.05) {
          _inhaling = !_inhaling;
          _remain = 5.5;
          HapticFeedback.selectionClick();
        }
      });
    });
  }

  (String name, String mode, Color color) _solarPhase(double h, AppLanguage lang) {
    if (h >= 6 && h < 10) {
      return (
        JnanaStrings.t(lang, 'कफ प्रभात', 'Kapha Dawn'),
        JnanaStrings.t(lang, 'सौम्य प्रारंभ · प्रातः धूप · जलयोजन', 'Calm build · sunlight · hydration'),
        JnanaColors.sage
      );
    }
    if (h >= 10 && h < 14) {
      return (
        JnanaStrings.t(lang, 'पित्त मध्याह्न शिखर', 'Pitta Solar Peak'),
        JnanaStrings.t(lang, 'गहन कार्य · मुख्य भोजन · निष्पादन', 'Deep work · main meal · execution'),
        JnanaColors.gold
      );
    }
    if (h >= 14 && h < 18) {
      return (
        JnanaStrings.t(lang, 'वात प्रवाह', 'Vāta Flow'),
        JnanaStrings.t(lang, 'रचनात्मक विचार · संश्लेषण · भ्रमण', 'Creative ideation · synthesis · walk'),
        JnanaColors.teal
      );
    }
    if (h >= 18 && h < 22) {
      return (
        JnanaStrings.t(lang, 'कफ सायं', 'Kapha Dusk'),
        JnanaStrings.t(lang, 'हल्का भोजन · मंद प्रकाश · विश्राम', 'Light dinner · dim light · unwind'),
        JnanaColors.sage
      );
    }
    if (h >= 22 || h < 2) {
      return (
        JnanaStrings.t(lang, 'पित्त रात्रि पुनर्निर्माण', 'Pitta Repair'),
        JnanaStrings.t(lang, 'गहरी ग्लाइम्फैटिक निद्रा · कोशिका मरम्मत', 'Glymphatic sleep · cellular reset'),
        JnanaColors.gold
      );
    }
    return (
      JnanaStrings.t(lang, 'वात ब्राह्म-स्वप्न', 'Vāta Dream'),
      JnanaStrings.t(lang, 'अवचेतन स्मृति समेकन · उषाकाल पूर्व', 'REM memory weaving · pre-dawn'),
      JnanaColors.teal
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = JnanaLayout.horizontalPadding(context);
    final store = widget.store;
    final lang = store.language;
    final cheats = store.cheatCodes;

    // Nikhilam calc
    final a = _nikA.round();
    final b = _nikB.round();
    final da = a - 100;
    final db = b - 100;
    final left = a + db;
    final right = da * db;

    // Urdhva-Tiryagbhyam (ab * cd)
    final ua = _urdA.round();
    final ub = _urdB.round();
    final a1 = ua ~/ 10;
    final a0 = ua % 10;
    final b1 = ub ~/ 10;
    final b0 = ub % 10;
    final uLeft = a1 * b1;
    final uCross = a1 * b0 + a0 * b1;
    final uRight = a0 * b0;

    // Pingala binary calc
    final pv = _pingala.round();
    final bin = pv.toRadixString(2).padLeft(8, '0');
    final meter = bin.split('').map((c) => c == '0' ? 'ल' : 'ग').join('·');
    final meterEn = bin.split('').map((c) => c == '0' ? 'L' : 'G').join('·');
    final skt = bin.split('').map((c) => c == '0' ? 'लघु' : 'गुरु').join(' · ');

    // Sulba sqrt(2) steps
    final sulbaVals = <(String label, double value)>[
      ('1', 1.0),
      ('1 + 1/3', 1 + 1 / 3),
      ('1 + 1/3 + 1/(3·4)', 1 + 1 / 3 + 1 / 12),
      ('… − 1/(3·4·34)', 1 + 1 / 3 + 1 / 12 - 1 / 408),
    ];
    final currentSulba = sulbaVals[_sulbaStep - 1];
    final err = (currentSulba.$2 - math.sqrt2).abs();

    final phase = _solarPhase(_solarHour, lang);

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, JnanaLayout.bottomNavClearance(context)),
        children: [
          FluidEntrance(
            offsetY: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            JnanaStrings.labsOverline(lang),
                            style: textTheme.labelSmall?.copyWith(color: JnanaColors.gold, letterSpacing: 1.3),
                          ),
                          Text(
                            JnanaStrings.t(lang, 'सूत्र व जीवंत प्रयोगशालाएँ', 'Cheat Codes & Labs'),
                            style: textTheme.headlineMedium?.copyWith(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    LanguagePillBar(store: store, compact: true),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  JnanaStrings.t(
                    lang,
                    'वैदिक गणित व प्राणायाम प्रयोगों को प्रत्यक्ष जांचें और मुख्य सूत्र कॉपी करें।',
                    'Test Vedic algorithms & physiological rhythms live, then copy any distilled cheat code.',
                  ),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // LAB 1: Resonance Breath Orb
          FluidEntrance(
            delayIndex: 1,
            child: _LabCard(
              badge: JnanaStrings.t(lang, 'श्वसन प्रयोग', 'LIVE BREATH LAB'),
              badgeBg: JnanaColors.sageSoft,
              badgeFg: JnanaColors.sage,
              title: JnanaStrings.t(lang, 'समलय प्राणायाम (0.09 हर्ट्ज़ हृदय-लय)', 'Coherent Prāṇāyāma Orb'),
              subtitle: JnanaStrings.t(
                lang,
                '5.5 सेकंड नासिका पूरक · 5.5 सेकंड शांत रेचक (~5.5 श्वास/मिनट लय)।',
                '5.5s nasal inhale · 5.5s smooth exhale (~5.5 bpm HRV resonance).',
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: Center(
                      child: AnimatedScale(
                        scale: !_breathActive ? 0.92 : (_inhaling ? 1.18 : 0.72),
                        duration: Duration(milliseconds: _breathActive ? 5400 : 400),
                        curve: Curves.easeInOutSine,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: JnanaColors.teal.withValues(alpha: _breathActive ? 0.36 : 0.14),
                                blurRadius: _breathActive ? 22 : 10,
                                spreadRadius: _breathActive ? 4 : 0,
                              ),
                            ],
                            gradient: RadialGradient(
                              colors: [
                                JnanaColors.teal.withValues(alpha: 0.48),
                                JnanaColors.teal.withValues(alpha: 0.08),
                              ],
                            ),
                            border: Border.all(color: JnanaColors.teal, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _remain.toStringAsFixed(1),
                            style: const TextStyle(
                              fontFamily: JnanaFonts.mono,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: JnanaColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          !_breathActive
                              ? JnanaStrings.t(lang, 'लय के लिए तैयार', 'Ready to sync')
                              : (_inhaling
                                  ? JnanaStrings.t(lang, 'धीरे श्वास भरें (पूरक)', 'Inhale softly')
                                  : JnanaStrings.t(lang, 'पूर्ण श्वास छोड़ें (रेचक)', 'Exhale completely')),
                          style: textTheme.titleLarge?.copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          !_breathActive
                              ? JnanaStrings.t(
                                  lang,
                                  '3 मिनट में वेगस तंत्रिका शांत होती है।',
                                  'Activates vagal parasympathetic calm within 3 minutes.',
                                )
                              : (_inhaling
                                  ? JnanaStrings.t(lang, 'पसलियों और उदर में सहज विस्तार होने दें।', 'Breathe gently into your ribs & belly.')
                                  : JnanaStrings.t(lang, 'कंधों और जबड़े को शिथिल करें।', 'Drop your jaw and shoulders.')),
                          style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _breathActive ? JnanaColors.surfaceRaised : JnanaColors.teal,
                            foregroundColor: _breathActive ? JnanaColors.textPrimary : const Color(0xFF071616),
                          ),
                          onPressed: _toggleBreath,
                          icon: Icon(_breathActive ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 18),
                          label: Text(
                            _breathActive
                                ? JnanaStrings.t(lang, 'रोकें', 'Stop Pacer')
                                : JnanaStrings.t(lang, 'प्रारंभ करें', 'Start Pacer'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // LAB 2: Tridosha 24h Solar Clock
          FluidEntrance(
            delayIndex: 2,
            child: _LabCard(
              badge: JnanaStrings.t(lang, 'जैव-घड़ी प्रयोग', 'CIRCADIAN LAB'),
              badgeBg: JnanaColors.goldSoft,
              badgeFg: JnanaColors.gold,
              title: JnanaStrings.t(lang, 'त्रिदोष × 24-घंटे जैविक सौर चक्र', 'Tridoṣa × Circadian Solar Wheel'),
              subtitle: JnanaStrings.t(
                lang,
                'स्लाइडर चलाकर आयुर्वेदिक कालखंड और आधुनिक जैविक घड़ी देखें।',
                'Slide across 24 hours to align Āyurvedic blocks with biology.',
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: CustomPaint(painter: SolarClockPainter(_solarHour)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_solarHour.floor().toString().padLeft(2, '0')}:${((_solarHour % 1) * 60).round().toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontFamily: JnanaFonts.mono,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: JnanaColors.gold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              phase.$1,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: phase.$3),
                            ),
                            const SizedBox(height: 4),
                            Text(phase.$2, style: textTheme.bodyMedium?.copyWith(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _solarHour,
                    min: 0,
                    max: 23.9,
                    divisions: 48,
                    activeColor: phase.$3,
                    onChanged: (v) => setState(() => _solarHour = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // LAB 3: Urdhva-Tiryagbhyam General Convolution Lab
          _LabCard(
            badge: JnanaStrings.t(lang, 'कनवल्शन गणित', 'CONVOLUTION MATH LAB'),
            badgeBg: JnanaColors.saffronSoft,
            badgeFg: JnanaColors.saffron,
            title: JnanaStrings.t(lang, 'ऊर्ध्व-तिर्यग्भ्याम् गुणन (2-अंक)', 'Ūrdhva-Tiryagbhyām (Any 2-Digit)'),
            subtitle: JnanaStrings.t(
              lang,
              'ऊर्ध्व व तिर्यक् बहुपद गुणन: (10क+ख)(10ग+घ)।',
              'Vertical + crosswise polynomial convolution: (10a+b)(10c+d).',
            ),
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
                            '${JnanaStrings.t(lang, 'प्रथम संख्या', 'A')} = $ua',
                            style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12),
                          ),
                          Slider(
                            value: _urdA,
                            min: 11,
                            max: 99,
                            divisions: 88,
                            activeColor: JnanaColors.saffron,
                            onChanged: (v) => setState(() => _urdA = v),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${JnanaStrings.t(lang, 'द्वितीय संख्या', 'B')} = $ub',
                            style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12),
                          ),
                          Slider(
                            value: _urdB,
                            min: 11,
                            max: 99,
                            divisions: 88,
                            activeColor: JnanaColors.gold,
                            onChanged: (v) => setState(() => _urdB = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: JnanaColors.obsidian,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JnanaColors.border),
                  ),
                  child: Text(
                    '${JnanaStrings.t(lang, 'सैकड़ा', '100s')} ($a1×$b1) = ${uLeft * 100}\n'
                    '${JnanaStrings.t(lang, 'दहाई', '10s')} ($a1×$b0 + $a0×$b1) = $uCross × 10 = ${uCross * 10}\n'
                    '${JnanaStrings.t(lang, 'इकाई', '1s')} ($a0×$b0) = $uRight\n'
                    '${JnanaStrings.t(lang, 'कुल योग', 'Total')}: $ua × $ub = ${ua * ub}',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 4: Nikhilam Fast Multiplier
          _LabCard(
            badge: JnanaStrings.t(lang, 'वैदिक गणित प्रयोग', 'VEDIC MATH LAB'),
            badgeBg: JnanaColors.goldSoft,
            badgeFg: JnanaColors.gold,
            title: JnanaStrings.t(lang, 'निखिलम् आधार-100 तीव्र गुणन', 'Nikhilam Base-100 Multiplier'),
            subtitle: JnanaStrings.t(
              lang,
              '100 के निकट संख्याओं का 2 सेकंड में विचलन विधि से गुणन।',
              'Multiply numbers near 100 in 2 seconds using deviations.',
            ),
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
                            '${JnanaStrings.t(lang, 'क', 'A')} = $a  (${da >= 0 ? '+$da' : '$da'})',
                            style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12),
                          ),
                          Slider(
                            value: _nikA,
                            min: 85,
                            max: 115,
                            divisions: 30,
                            activeColor: JnanaColors.gold,
                            onChanged: (v) => setState(() => _nikA = v),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${JnanaStrings.t(lang, 'ख', 'B')} = $b  (${db >= 0 ? '+$db' : '$db'})',
                            style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12),
                          ),
                          Slider(
                            value: _nikB,
                            min: 85,
                            max: 115,
                            divisions: 30,
                            activeColor: JnanaColors.teal,
                            onChanged: (v) => setState(() => _nikB = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: JnanaColors.obsidian,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JnanaColors.border),
                  ),
                  child: Text(
                    '${JnanaStrings.t(lang, 'बायाँ भाग', 'Left')}: ($a ${db >= 0 ? '+' : '−'} ${db.abs()}) × 100 = ${left * 100}\n'
                    '${JnanaStrings.t(lang, 'दायाँ भाग', 'Right')}: (${da >= 0 ? '+$da' : '$da'}) × (${db >= 0 ? '+$db' : '$db'}) = $right\n'
                    '${JnanaStrings.t(lang, 'परिणाम', 'Result')}: $a × $b = ${a * b}',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 5: Pingala Binary Decoder
          _LabCard(
            badge: JnanaStrings.t(lang, 'संगणना व छंद विज्ञान', 'COMPUTER SCIENCE LAB'),
            badgeBg: JnanaColors.tealSoft,
            badgeFg: JnanaColors.teal,
            title: JnanaStrings.t(lang, 'पिंगल छन्दःशास्त्र द्विआधारी प्रणाली', 'Piṅgala Binary ↔ Chandas Meter'),
            subtitle: JnanaStrings.t(
              lang,
              'लघु (0 · ल) और गुरु (1 · ग) का 2,200 वर्ष प्राचीन प्रस्तार संयोजन।',
              '2,200-year-old Laghu (0 · L) / Guru (1 · G) bit encoding.',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Slider(
                  value: _pingala,
                  min: 0,
                  max: 255,
                  divisions: 255,
                  activeColor: JnanaColors.teal,
                  onChanged: (v) => setState(() => _pingala = v),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: JnanaColors.obsidian,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JnanaColors.border),
                  ),
                  child: Text(
                    '${JnanaStrings.t(lang, 'प्रस्तार क्रमांक', 'Index')}: $pv / 255\n'
                    '${JnanaStrings.t(lang, 'द्विआधारी कोड', 'Binary')}: $bin\n'
                    '${JnanaStrings.t(lang, 'छन्द संकेत', 'Chandas')}: ${lang == AppLanguage.english ? meterEn : meter}\n'
                    '${JnanaStrings.t(lang, 'संस्कृत रूप', 'Sanskrit')}: $skt',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 6: Sulba sqrt(2) Convergence
          _LabCard(
            badge: JnanaStrings.t(lang, 'ज्यामिति प्रयोग · ~800 ई.पू.', 'GEOMETRY LAB · ~800 BCE'),
            badgeBg: JnanaColors.saffronSoft,
            badgeFg: JnanaColors.saffron,
            title: JnanaStrings.t(lang, 'बौधायन शुल्बसूत्र √2 श्रेणी', 'Baudhāyana Śulba √2 Series'),
            subtitle: JnanaStrings.t(
              lang,
              'चौथे पद पर त्रुटि घटकर मात्र 0.00015% रह जाती है।',
              'Watch unit-fraction error collapse to 0.00015%.',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (var s = 1; s <= 4; s++)
                      ChoiceChip(
                        label: Text('${JnanaStrings.t(lang, 'पद', 'Step')} $s', style: const TextStyle(fontSize: 12)),
                        selected: _sulbaStep == s,
                        selectedColor: JnanaColors.saffronSoft,
                        onSelected: (_) => setState(() => _sulbaStep = s),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: JnanaColors.obsidian,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JnanaColors.border),
                  ),
                  child: Text(
                    '${JnanaStrings.t(lang, 'श्रेणी', 'Series')}: ${currentSulba.$1}\n'
                    '${JnanaStrings.t(lang, 'सन्निकट मान', 'Approx')}: ${currentSulba.$2.toStringAsFixed(9)}\n'
                    '${JnanaStrings.t(lang, 'सटीक मान', 'Exact')}: ${math.sqrt2.toStringAsFixed(9)}\n'
                    '${JnanaStrings.t(lang, 'त्रुटि', 'Error')}: ${err.toStringAsFixed(7)} (${((err / math.sqrt2) * 100).toStringAsFixed(4)}%)',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          Text(
            '${cheats.length} ${JnanaStrings.t(lang, 'व्यावहारिक सूत्र व कुंजियाँ', 'Actionable Cheat Codes')}',
            style: textTheme.headlineSmall?.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 12),
          for (final ch in cheats)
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
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: PillBadge(
                              label: ch.displayDomain(lang),
                              background: JnanaColors.traditionBg(ch.tradition),
                              foreground: JnanaColors.traditionFg(ch.tradition),
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: '${ch.displayTitle(lang)}\n${ch.verse}\n— ${ch.displaySummary(lang)}',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  JnanaStrings.t(lang, 'सूत्र कॉपी हो गया', 'Cheat code copied'),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 17, color: JnanaColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(ch.displayTitle(lang), style: textTheme.titleLarge?.copyWith(fontSize: 17.5)),
                    const SizedBox(height: 6),
                    RichProseText(ch.cardSummary(lang), style: textTheme.bodyMedium?.copyWith(fontSize: 13)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: JnanaColors.goldSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: const Border(left: BorderSide(color: JnanaColors.gold, width: 3)),
                      ),
                      child: Text(
                        ch.verse,
                        style: const TextStyle(
                          fontFamily: JnanaFonts.mono,
                          fontSize: 12,
                          color: JnanaColors.textPrimary,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => openFolioReader(context, store, ch),
                        child: Text(
                          '${JnanaStrings.t(lang, 'पूर्ण विधि पढ़ें', 'Read full protocol')} →',
                          style: const TextStyle(color: JnanaColors.gold, fontSize: 12.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LabCard extends StatelessWidget {
  const _LabCard({
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JnanaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JnanaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PillBadge(label: badge, background: badgeBg, foreground: badgeFg),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
          const SizedBox(height: 3),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
