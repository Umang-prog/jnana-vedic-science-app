import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../core/theme/jnana_theme.dart';
import '../../core/widgets/celestial_painter.dart';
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

  (String name, String mode, Color color) _solarPhase(double h) {
    if (h >= 6 && h < 10) return ('Kapha Dawn', 'Calm build · sunlight · hydration', JnanaColors.sage);
    if (h >= 10 && h < 14) return ('Pitta Solar Peak', 'Deep work · main meal · execution', JnanaColors.gold);
    if (h >= 14 && h < 18) return ('Vāta Flow', 'Creative ideation · synthesis · walk', JnanaColors.teal);
    if (h >= 18 && h < 22) return ('Kapha Dusk', 'Light dinner · dim light · unwind', JnanaColors.sage);
    if (h >= 22 || h < 2) return ('Pitta Repair', 'Glymphatic sleep · cellular reset', JnanaColors.gold);
    return ('Vāta Dream', 'REM memory weaving · pre-dawn', JnanaColors.teal);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = JnanaLayout.horizontalPadding(context);
    final cheats = widget.store.cheatCodes;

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
    final meter = bin.split('').map((c) => c == '0' ? 'L' : 'G').join('·');
    final skt = bin.split('').map((c) => c == '0' ? 'ल' : 'ग').join(' ');

    // Sulba sqrt(2) steps
    final sulbaVals = <(String label, double value)>[
      ('1', 1.0),
      ('1 + 1/3', 1 + 1 / 3),
      ('1 + 1/3 + 1/(3·4)', 1 + 1 / 3 + 1 / 12),
      ('… − 1/(3·4·34)', 1 + 1 / 3 + 1 / 12 - 1 / 408),
    ];
    final currentSulba = sulbaVals[_sulbaStep - 1];
    final err = (currentSulba.$2 - math.sqrt2).abs();

    final phase = _solarPhase(_solarHour);

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, JnanaLayout.bottomNavClearance(context)),
        children: [
          Text(
            'सूत्र · 6 INTERACTIVE SIMULATORS',
            style: textTheme.labelSmall?.copyWith(color: JnanaColors.gold, letterSpacing: 1.5),
          ),
          Text('Cheat Codes & Labs', style: textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Test Vedic algorithms & physiological rhythms live, then copy any distilled cheat code.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),

          // LAB 1: Resonance Breath Orb
          _LabCard(
            badge: 'LIVE BREATH LAB',
            badgeBg: JnanaColors.sageSoft,
            badgeFg: JnanaColors.sage,
            title: 'Coherent Prāṇāyāma Orb',
            subtitle: '5.5s nasal inhale · 5.5s smooth exhale (~5.5 bpm HRV resonance).',
            child: Row(
              children: [
                SizedBox(
                  width: 98,
                  height: 98,
                  child: Center(
                    child: AnimatedScale(
                      scale: !_breathActive ? 0.92 : (_inhaling ? 1.15 : 0.72),
                      duration: Duration(milliseconds: _breathActive ? 5400 : 400),
                      curve: Curves.easeInOut,
                      child: Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              JnanaColors.teal.withValues(alpha: 0.45),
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
                            ? 'Ready to sync'
                            : (_inhaling ? 'Inhale softly' : 'Exhale completely'),
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        !_breathActive
                            ? 'Activates vagal parasympathetic calm within 3 minutes.'
                            : (_inhaling ? 'Breathe gently into your ribs & belly.' : 'Drop your jaw and shoulders.'),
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
                        label: Text(_breathActive ? 'Stop Pacer' : 'Start Pacer'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 2: Tridosha 24h Solar Clock
          _LabCard(
            badge: 'CIRCADIAN LAB',
            badgeBg: JnanaColors.goldSoft,
            badgeFg: JnanaColors.gold,
            title: 'Tridoṣa × Circadian Solar Wheel',
            subtitle: 'Slide across 24 hours to align Āyurvedic blocks with biology.',
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 104,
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
                            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: phase.$3),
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
          const SizedBox(height: 14),

          // LAB 3: Urdhva-Tiryagbhyam General Convolution Lab
          _LabCard(
            badge: 'CONVOLUTION MATH LAB',
            badgeBg: JnanaColors.saffronSoft,
            badgeFg: JnanaColors.saffron,
            title: 'Ūrdhva-Tiryagbhyām (Any 2-Digit)',
            subtitle: 'Vertical + crosswise polynomial convolution: (10a+b)(10c+d).',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('First = $ua', style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12)),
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
                          Text('Second = $ub', style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12)),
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
                    '100s ($a1×$b1) = ${uLeft * 100}\n'
                    '10s  ($a1×$b0 + $a0×$b1) = $uCross × 10 = ${uCross * 10}\n'
                    '1s   ($a0×$b0) = $uRight\n'
                    'Total: $ua × $ub = ${ua * ub}',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 4: Nikhilam Fast Multiplier
          _LabCard(
            badge: 'VEDIC MATH LAB',
            badgeBg: JnanaColors.goldSoft,
            badgeFg: JnanaColors.gold,
            title: 'Nikhilam Base-100 Multiplier',
            subtitle: 'Multiply numbers near 100 in 2 seconds using deviations.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('A = $a  (${da >= 0 ? '+$da' : '$da'})', style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12)),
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
                          Text('B = $b  (${db >= 0 ? '+$db' : '$db'})', style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12)),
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
                    'Left: ($a ${db >= 0 ? '+' : '−'} ${db.abs()}) × 100 = ${left * 100}\n'
                    'Right: (${da >= 0 ? '+$da' : '$da'}) × (${db >= 0 ? '+$db' : '$db'}) = $right\n'
                    'Result: $a × $b = ${a * b}',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 5: Pingala Binary Decoder
          _LabCard(
            badge: 'COMPUTER SCIENCE LAB',
            badgeBg: JnanaColors.tealSoft,
            badgeFg: JnanaColors.teal,
            title: 'Piṅgala Binary ↔ Chandas Meter',
            subtitle: '2,200-year-old Laghu (0 · L) / Guru (1 · G) bit encoding.',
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
                    'Index: $pv / 255\nBinary: $bin\nChandas: $meter\nSanskrit: $skt',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LAB 6: Sulba sqrt(2) Convergence
          _LabCard(
            badge: 'GEOMETRY LAB · 800 BCE',
            badgeBg: JnanaColors.saffronSoft,
            badgeFg: JnanaColors.saffron,
            title: 'Baudhāyana Śulba √2 Series',
            subtitle: 'Watch unit-fraction error collapse to 0.00015%.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (var s = 1; s <= 4; s++)
                      ChoiceChip(
                        label: Text('Step $s', style: const TextStyle(fontSize: 12)),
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
                    'Series: ${currentSulba.$1}\n'
                    'Approx: ${currentSulba.$2.toStringAsFixed(9)}\n'
                    'Exact : ${math.sqrt2.toStringAsFixed(9)}\n'
                    'Error : ${err.toStringAsFixed(7)} (${((err / math.sqrt2) * 100).toStringAsFixed(4)}%)',
                    style: const TextStyle(fontFamily: JnanaFonts.mono, fontSize: 12.2, height: 1.55, color: JnanaColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          Text('${cheats.length} Actionable Cheat Codes', style: textTheme.headlineSmall),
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
                        PillBadge(
                          label: ch.domain.split('&').first.trim(),
                          background: JnanaColors.traditionBg(ch.tradition),
                          foreground: JnanaColors.traditionFg(ch.tradition),
                        ),
                        const Spacer(),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: '${ch.title}\n${ch.verse}\n— ${ch.summary}'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Cheat code copied')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 17, color: JnanaColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(ch.title, style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    RichProseText(ch.summary, style: textTheme.bodyMedium?.copyWith(fontSize: 13)),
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
                        onPressed: () => openFolioReader(context, widget.store, ch),
                        child: const Text('Read full protocol →', style: TextStyle(color: JnanaColors.gold, fontSize: 12.5)),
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
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 3),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
