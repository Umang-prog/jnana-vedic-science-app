import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/jnana_theme.dart';

/// Subtle GPU-accelerated celestial astrolabe & golden dust particle overlay.
class CelestialAstrolabePainter extends CustomPainter {
  CelestialAstrolabePainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.72;
    final cy = size.height * 0.44;
    final maxR = math.min(size.width, size.height) * 0.56;
    final angle = progress * math.pi * 2;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = JnanaColors.gold.withValues(alpha: 0.10);

    for (final factor in [0.42, 0.68, 0.94]) {
      canvas.drawCircle(Offset(cx, cy), maxR * factor, ringPaint);
    }

    // Orbiting luminous nodes
    final nodes = [
      (0.42, 0.0, 1.0, JnanaColors.gold, 2.2),
      (0.68, 2.1, -1.0, JnanaColors.teal, 1.9),
      (0.94, 4.0, 0.6, JnanaColors.saffron, 1.7),
    ];
    for (final n in nodes) {
      final a = n.$2 + angle * n.$3;
      final p = Offset(cx + math.cos(a) * maxR * n.$1, cy + math.sin(a) * maxR * n.$1);
      canvas.drawCircle(
        p,
        n.$5 * 2.8,
        Paint()..color = n.$4.withValues(alpha: 0.12),
      );
      canvas.drawCircle(p, n.$5, Paint()..color = n.$4.withValues(alpha: 0.85));
    }

    // Subtle floating dust motes
    final motePaint = Paint()..color = JnanaColors.gold.withValues(alpha: 0.14);
    for (var i = 0; i < 12; i++) {
      final x = ((i * 73.0 + progress * 18.0) % size.width);
      final y = ((i * 41.0 + math.sin(angle + i) * 10.0) % size.height);
      final r = (i % 3 == 0) ? 1.2 : 0.8;
      canvas.drawCircle(Offset(x, y), r, motePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CelestialAstrolabePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Interactive 24-hour Tridoṣa + Circadian Solar Rhythm radial wheel.
class SolarClockPainter extends CustomPainter {
  SolarClockPainter(this.selectedHour);
  final double selectedHour;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.42;

    // Draw 6 four-hour Tridosha arcs starting at 06:00 (top-right / standard clock shifted)
    final segments = <(double startH, Color color, String label)>[
      (6, JnanaColors.sage, 'K'),
      (10, JnanaColors.gold, 'P'),
      (14, JnanaColors.teal, 'V'),
      (18, JnanaColors.sage, 'K'),
      (22, JnanaColors.gold, 'P'),
      (2, JnanaColors.teal, 'V'),
    ];

    final rect = Rect.fromCircle(center: center, radius: radius);
    for (final seg in segments) {
      final startAngle = ((seg.$1 - 6) / 24) * 2 * math.pi - math.pi / 2;
      final sweep = (4 / 24) * 2 * math.pi - 0.05;
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..color = seg.$2.withValues(alpha: 0.72);
      canvas.drawArc(rect, startAngle, sweep, false, p);
    }

    // Inner hairline circle
    canvas.drawCircle(
      center,
      radius - 20,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = JnanaColors.border,
    );

    // Selected hour hand
    final handAngle = ((selectedHour - 6) / 24) * 2 * math.pi - math.pi / 2;
    final tip = Offset(
      center.dx + math.cos(handAngle) * (radius + 6),
      center.dy + math.sin(handAngle) * (radius + 6),
    );
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = JnanaColors.textPrimary,
    );
    canvas.drawCircle(tip, 6, Paint()..color = JnanaColors.gold);
    canvas.drawCircle(center, 5, Paint()..color = JnanaColors.gold);
  }

  @override
  bool shouldRepaint(covariant SolarClockPainter oldDelegate) =>
      oldDelegate.selectedHour != selectedHour;
}
