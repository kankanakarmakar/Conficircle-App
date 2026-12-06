import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/animation/timeline.dart';
import '../../../../../core/theme/tour_tokens.dart';

/// Screen 005 hero (Quick Tour 4 of 4 — "My Confi"): concentric radial track
/// rings ("Career clarity", "Confidence", "Communication") around a central
/// "My Confi" hub that sweep clockwise into full luminous bands, followed by a
/// radial sparkle burst and subtle continuous star shimmer.
class Screen005Hero extends StatefulWidget {
  const Screen005Hero({
    super.key,
    required this.entranceValue,
    this.idleValue = 0.0,
    this.onCompleteSound,
  });

  final double entranceValue;
  final double idleValue;
  final VoidCallback? onCompleteSound;

  @override
  State<Screen005Hero> createState() => _Screen005HeroState();
}

class _Screen005HeroState extends State<Screen005Hero> {
  bool _sparkleFired = false;

  @override
  void didUpdateWidget(covariant Screen005Hero oldWidget) {
    super.didUpdateWidget(oldWidget);
    final v = widget.entranceValue;
    if (v < 0.15) {
      _sparkleFired = false;
    } else if (!_sparkleFired && v >= 0.68) {
      _sparkleFired = true;
      widget.onCompleteSound?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 8),
      child: CustomPaint(
        size: Size.infinite,
        painter: _MyConfiRingsPainter(
          t: widget.entranceValue.clamp(0.0, 1.0),
          idle: widget.idleValue.clamp(0.0, 1.0),
        ),
      ),
    );
  }
}

class _MyConfiRingsPainter extends CustomPainter {
  _MyConfiRingsPainter({required this.t, required this.idle});

  final double t;
  final double idle;

  static const Color _tealRing = Color(0xFF5FC3C9);
  static const Color _sandRing = Color(0xFFE0C090);
  static const Color _coralRing = Color(0xFFED6D58);
  static const Color _trackDark = Color(0xFF284597);
  static const Color _trackInner = Color(0xFF213B87);
  static const Color _hubFill = Color(0xFF1A3173);

  static const List<
    ({double angle, double radiusFactor, double size, double phase})
  >
  _sparkles = [
    (angle: -2.65, radiusFactor: 0.94, size: 4.8, phase: 0.05),
    (angle: -2.18, radiusFactor: 0.56, size: 3.4, phase: 0.22),
    (angle: -1.78, radiusFactor: 0.99, size: 3.8, phase: 0.37),
    (angle: -1.12, radiusFactor: 0.98, size: 5.2, phase: 0.14),
    (angle: -0.68, radiusFactor: 0.55, size: 3.6, phase: 0.52),
    (angle: -0.32, radiusFactor: 0.94, size: 4.5, phase: 0.68),
    (angle: 0.12, radiusFactor: 0.54, size: 4.2, phase: 0.31),
    (angle: 0.52, radiusFactor: 0.96, size: 5.0, phase: 0.84),
    (angle: 0.92, radiusFactor: 0.57, size: 3.5, phase: 0.45),
    (angle: 1.28, radiusFactor: 0.95, size: 4.4, phase: 0.72),
    (angle: 1.72, radiusFactor: 0.55, size: 4.0, phase: 0.19),
    (angle: 2.15, radiusFactor: 0.97, size: 5.0, phase: 0.61),
    (angle: 2.55, radiusFactor: 0.56, size: 3.4, phase: 0.88),
    (angle: 2.94, radiusFactor: 0.93, size: 4.2, phase: 0.40),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.51);
    final maxR = math.min(size.width * 0.435, size.height * 0.455);
    if (maxR <= 10) return;

    final fadeIn = evalInterval(t, 0.0, 0.14, curve: Curves.easeOutCubic);
    final outerSweepP = evalInterval(
      t,
      0.06,
      0.56,
      curve: Curves.easeInOutCubic,
    );
    final midSweepP = evalInterval(t, 0.14, 0.64, curve: Curves.easeInOutCubic);
    final innerSweepP = evalInterval(
      t,
      0.24,
      0.72,
      curve: Curves.easeInOutCubic,
    );
    final burstP = evalInterval(t, 0.66, 0.98, curve: Curves.easeOutCubic);

    final strokeW = maxR * 0.152;
    final rBezel = maxR * 0.98;
    final rOuter = maxR * 0.845;
    final rMid = maxR * 0.660;
    final rInner = maxR * 0.475;
    final rSpacer = maxR * 0.345;
    final rHub = maxR * 0.255;

    final p = Paint()..style = PaintingStyle.stroke;

    // Subtle outermost framing track & dark concentric grooves
    p
      ..strokeWidth = strokeW * 0.62
      ..color = _trackDark.withValues(alpha: 0.42 * fadeIn);
    canvas.drawCircle(center, rBezel, p);

    p
      ..strokeWidth = strokeW * 0.55
      ..color = _trackInner.withValues(alpha: 0.72 * fadeIn);
    canvas.drawCircle(center, rSpacer, p);

    // Base tracks for the three main focus rings
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..color = _trackDark.withValues(alpha: 0.88 * fadeIn);
    canvas.drawCircle(center, rOuter, trackPaint);
    canvas.drawCircle(center, rMid, trackPaint);
    canvas.drawCircle(center, rInner, trackPaint);

    // Soft celebratory aura once the rings lock
    if (burstP > 0.01) {
      final auraAlpha = 0.14 * math.sin(burstP * math.pi);
      canvas.drawCircle(
        center,
        rOuter + strokeW * 0.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW * 1.4
          ..color = TourColors.white.withValues(alpha: auraAlpha),
      );
    }

    // Active sweeping arcs (clockwise, staggered entry angles matching video)
    _drawRingProgress(
      canvas,
      center: center,
      radius: rOuter,
      strokeWidth: strokeW,
      color: _tealRing,
      startAngle: -math.pi * 0.82,
      progress: outerSweepP,
    );
    _drawRingProgress(
      canvas,
      center: center,
      radius: rMid,
      strokeWidth: strokeW,
      color: _sandRing,
      startAngle: -math.pi * 0.22,
      progress: midSweepP,
    );
    _drawRingProgress(
      canvas,
      center: center,
      radius: rInner,
      strokeWidth: strokeW,
      color: _coralRing,
      startAngle: -math.pi * 0.50,
      progress: innerSweepP,
    );

    // Curved arc titles centered along top of each concentric band
    _drawCurvedRingLabel(
      canvas,
      center: center,
      radius: rOuter,
      text: 'Career clarity',
      fontSize: math.max(10.5, strokeW * 0.54),
      alpha: fadeIn,
      shadowAlpha: 0.16,
    );
    _drawCurvedRingLabel(
      canvas,
      center: center,
      radius: rMid,
      text: 'Confidence',
      fontSize: math.max(10.0, strokeW * 0.52),
      alpha: fadeIn,
      shadowAlpha: 0.26,
    );
    _drawCurvedRingLabel(
      canvas,
      center: center,
      radius: rInner,
      text: 'Communication',
      fontSize: math.max(9.5, strokeW * 0.48),
      alpha: fadeIn,
      shadowAlpha: 0.18,
    );

    // Central "My Confi" medallion hub
    final hubRect = Rect.fromCircle(center: center, radius: rHub);
    canvas.drawCircle(
      center + const Offset(0, 2),
      rHub + 2,
      Paint()..color = const Color(0xFF102052).withValues(alpha: 0.45 * fadeIn),
    );
    canvas.drawCircle(
      center,
      rHub,
      Paint()..color = _hubFill.withValues(alpha: fadeIn),
    );
    canvas.drawCircle(
      center,
      rHub,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = TourColors.white.withValues(alpha: 0.14 * fadeIn),
    );

    final hubText = TextPainter(
      text: TextSpan(
        text: 'My\nConfi',
        style: TextStyle(
          fontFamily: TourTypography.sansFamily,
          fontSize: math.max(15.0, rHub * 0.45),
          fontWeight: FontWeight.w700,
          height: 1.06,
          color: TourColors.white.withValues(alpha: fadeIn),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: hubRect.width);
    hubText.paint(
      canvas,
      Offset(center.dx - hubText.width * 0.5, center.dy - hubText.height * 0.5),
    );

    // Radial sparkle burst + gentle continuous twinkle stars once rings close
    if (t >= 0.64) {
      final reveal = evalInterval(t, 0.64, 0.84, curve: Curves.easeOutBack);
      final outwardBoost = (1.0 - burstP) * 0.04;

      for (final s in _sparkles) {
        final twinkle =
            0.58 + 0.42 * math.sin((idle + s.phase) * math.pi * 2.0);
        final starPos =
            center +
            Offset(
              math.cos(s.angle) * maxR * (s.radiusFactor - outwardBoost),
              math.sin(s.angle) * maxR * (s.radiusFactor - outwardBoost),
            );
        final starAlpha = (reveal * twinkle).clamp(0.0, 1.0);
        _drawFourPointStar(
          canvas,
          center: starPos,
          radius: s.size * (0.7 + 0.3 * reveal),
          color: TourColors.white.withValues(alpha: starAlpha * 0.92),
        );

        // Micro companion sparkle dot offset slightly
        final dotPos =
            center +
            Offset(
              math.cos(s.angle + 0.14) * maxR * (s.radiusFactor + 0.03),
              math.sin(s.angle + 0.14) * maxR * (s.radiusFactor + 0.03),
            );
        canvas.drawCircle(
          dotPos,
          1.6,
          Paint()..color = TourColors.white.withValues(alpha: starAlpha * 0.72),
        );
      }
    }
  }

  void _drawRingProgress(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double strokeWidth,
    required Color color,
    required double startAngle,
    required double progress,
  }) {
    if (progress <= 0.002) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;

    if (progress >= 0.998) {
      canvas.drawCircle(center, radius, paint);
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        math.pi * 2.0 * progress,
        false,
        paint,
      );
    }
  }

  void _drawCurvedRingLabel(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required String text,
    required double fontSize,
    required double alpha,
    required double shadowAlpha,
  }) {
    const letterSpacing = 0.6;
    final style = TextStyle(
      fontFamily: TourTypography.sansFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: TourColors.white.withValues(alpha: 0.96 * alpha),
      shadows: [
        Shadow(
          color: TourColors.inkNavy.withValues(alpha: shadowAlpha * alpha),
          blurRadius: 3,
        ),
      ],
    );

    final glyphs = <TextPainter>[];
    var totalArcLen = 0.0;
    for (var i = 0; i < text.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: text[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      glyphs.add(tp);
      totalArcLen += tp.width + (i < text.length - 1 ? letterSpacing : 0.0);
    }

    final totalAngle = totalArcLen / radius;
    var cursorAngle = -math.pi * 0.5 - totalAngle * 0.5;

    for (var i = 0; i < glyphs.length; i++) {
      final tp = glyphs[i];
      final charHalfAngle = (tp.width * 0.5) / radius;
      final midAngle = cursorAngle + charHalfAngle;

      canvas.save();
      canvas.translate(
        center.dx + math.cos(midAngle) * radius,
        center.dy + math.sin(midAngle) * radius,
      );
      canvas.rotate(midAngle + math.pi * 0.5);
      tp.paint(canvas, Offset(-tp.width * 0.5, -tp.height * 0.5));
      canvas.restore();

      cursorAngle += (tp.width + letterSpacing) / radius;
    }
  }

  void _drawFourPointStar(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final inner = radius * 0.30;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + inner * 0.3,
        center.dy - inner * 0.3,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner * 0.3,
        center.dy + inner * 0.3,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.3,
        center.dy + inner * 0.3,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.3,
        center.dy - inner * 0.3,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MyConfiRingsPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.idle != idle;
}
