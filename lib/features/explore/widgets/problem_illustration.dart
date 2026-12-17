import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/explore_models.dart';

/// Shared crisp flat-vector illustration used identically on Screen 010 problem
/// tiles and Screen 011's Problem Introduction hero card. Supports muted grey
/// rendering (`desaturated = true`) when a tile is completed on Screen 010.
class ProblemIllustration extends StatelessWidget {
  const ProblemIllustration({
    super.key,
    required this.style,
    this.desaturated = false,
  });

  final ProblemArtStyle style;
  final bool desaturated;

  static const ColorFilter _greyMatrix = ColorFilter.matrix([
    0.26,
    0.56,
    0.14,
    0,
    18,
    0.26,
    0.56,
    0.14,
    0,
    18,
    0.26,
    0.56,
    0.14,
    0,
    22,
    0,
    0,
    0,
    0.72,
    0,
  ]);

  @override
  Widget build(BuildContext context) {
    final child = ClipRect(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 150,
          height: 96,
          child: CustomPaint(
            size: const Size(150, 96),
            painter: _ProblemScenePainter(style: style),
          ),
        ),
      ),
    );
    if (!desaturated) return child;
    return ColorFiltered(colorFilter: _greyMatrix, child: child);
  }
}

class _ProblemScenePainter extends CustomPainter {
  _ProblemScenePainter({required this.style});

  final ProblemArtStyle style;

  static const Color _navy = Color(0xFF1F3878);
  static const Color _navyDark = Color(0xFF152447);
  static const Color _coral = Color(0xFFED6D58);
  static const Color _blueSoft = Color(0xFFDCE7FA);
  static const Color _sky = Color(0xFF7CA4DE);
  static const Color _teal = Color(0xFF5FC3C9);
  static const Color _green = Color(0xFF4FB37B);
  static const Color _skin = Color(0xFFEBC0A4);
  static const Color _hairDark = Color(0xFF23273A);
  static const Color _desk = Color(0xFFD5B48E);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..style = PaintingStyle.fill;

    // Soft rounded cloud halo behind each scene
    p.color = _blueSoft.withValues(alpha: 0.72);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.52),
        width: w * 0.76,
        height: h * 0.78,
      ),
      p,
    );

    switch (style) {
      case ProblemArtStyle.signpostDesk:
        _drawDesk(canvas, w, h);
        _drawPlant(canvas, Offset(w * 0.22, h * 0.78), 0.72);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.50, h * 0.52),
          woman: true,
          coatColor: _navy,
        );
        // Thought bubble with crossroads signpost
        final bc = Offset(w * 0.74, h * 0.30);
        p.color = const Color(0xFFEEF4FC);
        canvas.drawOval(
          Rect.fromCenter(center: bc, width: w * 0.28, height: h * 0.34),
          p,
        );
        final lineP = Paint()
          ..color = _navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        canvas.drawOval(
          Rect.fromCenter(center: bc, width: w * 0.28, height: h * 0.34),
          lineP,
        );
        canvas.drawLine(
          bc + const Offset(0, -10),
          bc + const Offset(0, 12),
          lineP,
        );
        canvas.drawLine(
          bc + const Offset(-8, -4),
          bc + const Offset(6, -4),
          lineP,
        );
        canvas.drawLine(
          bc + const Offset(-6, 3),
          bc + const Offset(8, 3),
          lineP,
        );
        canvas.drawCircle(bc + const Offset(-14, 18), 3, p);
        canvas.drawCircle(bc + const Offset(-20, 23), 2, p);

      case ProblemArtStyle.calmBreathing:
        _drawDesk(canvas, w, h);
        _drawPlant(canvas, Offset(w * 0.21, h * 0.76), 0.85);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.52, h * 0.54),
          woman: true,
          coatColor: _navy,
          eyesClosed: true,
        );
        // Tea mug on right & calm blue breathing waves
        p.color = const Color(0xFFE6C86E);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.71, h * 0.69, 14, 12),
            const Radius.circular(3),
          ),
          p,
        );
        final waveP = Paint()
          ..color = _sky
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final y = h * (0.28 + i * 0.08);
          final wp = Path()
            ..moveTo(w * 0.67, y)
            ..quadraticBezierTo(w * 0.73, y - 4, w * 0.79, y)
            ..quadraticBezierTo(w * 0.84, y + 4, w * 0.88, y);
          canvas.drawPath(wp, waveP);
        }

      case ProblemArtStyle.teamCommunication:
        // Conference table + 3 teammates + ellipsis speech bubble
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.25, h * 0.56),
          woman: false,
          coatColor: _sky,
        );
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.76, h * 0.58),
          woman: false,
          coatColor: _navyDark,
        );
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.50, h * 0.44),
          woman: false,
          coatColor: const Color(0xFF8AA8D6),
        );
        p.color = _desk;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.75, w * 0.68, h * 0.12),
            const Radius.circular(5),
          ),
          p,
        );
        // Speech bubble with three dots
        p.color = Colors.white;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.74, h * 0.24),
            width: w * 0.22,
            height: h * 0.20,
          ),
          p,
        );
        p.color = _navy;
        for (var i = -1; i <= 1; i++) {
          canvas.drawCircle(Offset(w * 0.74 + i * 6.0, h * 0.24), 1.8, p);
        }

      case ProblemArtStyle.confidenceGrowth:
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.46, h * 0.58),
          woman: true,
          coatColor: _navy,
          handsOnHips: true,
        );
        // Rising confidence arrow on right
        final arrowP = Paint()
          ..color = _sky
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final ap = Path()
          ..moveTo(w * 0.65, h * 0.42)
          ..lineTo(w * 0.72, h * 0.34)
          ..lineTo(w * 0.77, h * 0.38)
          ..lineTo(w * 0.85, h * 0.25);
        canvas.drawPath(ap, arrowP);
        canvas.drawLine(
          Offset(w * 0.79, h * 0.25),
          Offset(w * 0.85, h * 0.25),
          arrowP,
        );
        canvas.drawLine(
          Offset(w * 0.85, h * 0.25),
          Offset(w * 0.85, h * 0.32),
          arrowP,
        );

      case ProblemArtStyle.timeManagement:
        _drawDesk(canvas, w, h);
        _drawPlant(canvas, Offset(w * 0.22, h * 0.77), 0.68);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.50, h * 0.56),
          woman: false,
          coatColor: const Color(0xFF9CB7E2),
        );
        // Wall clock top-left + calendar top-right
        final cc = Offset(w * 0.22, h * 0.28);
        p.color = Colors.white;
        canvas.drawCircle(cc, 14, p);
        final cp = Paint()
          ..color = _navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        canvas.drawCircle(cc, 14, cp);
        canvas.drawLine(cc, cc + const Offset(0, -7), cp);
        canvas.drawLine(cc, cc + const Offset(5, 3), cp);
        p.color = Colors.white;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.72, h * 0.17, 26, 22),
            const Radius.circular(3),
          ),
          p,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.72, h * 0.17, 26, 22),
            const Radius.circular(3),
          ),
          cp,
        );

      case ProblemArtStyle.interviewPrep:
        _drawDesk(canvas, w, h);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.30, h * 0.56),
          woman: false,
          coatColor: const Color(0xFF8AA8D6),
        );
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.72, h * 0.56),
          woman: false,
          coatColor: _navyDark,
        );

      case ProblemArtStyle.deepFocus:
        _drawDesk(canvas, w, h);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.44, h * 0.52),
          woman: false,
          coatColor: _navy,
          headphones: true,
        );
        // Open laptop foreground right
        p.color = const Color(0xFFC8D3E6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.54, h * 0.56, 36, 24),
            const Radius.circular(4),
          ),
          p,
        );

      case ProblemArtStyle.habitTracker:
        // Wall Habit Tracker card + character checking box
        p.color = Colors.white;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.50, h * 0.15, w * 0.34, h * 0.52),
            const Radius.circular(6),
          ),
          p,
        );
        final borderP = Paint()
          ..color = const Color(0xFF9EB0CF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.50, h * 0.15, w * 0.34, h * 0.52),
            const Radius.circular(6),
          ),
          borderP,
        );
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            final box = Rect.fromLTWH(
              w * 0.54 + c * 14.0,
              h * 0.28 + r * 12.0,
              9,
              9,
            );
            if (r == 0 || (r == 1 && c == 0)) {
              p.color = _navy;
              canvas.drawRect(box, p);
            } else {
              canvas.drawRect(box, borderP);
            }
          }
        }
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.32, h * 0.55),
          woman: true,
          coatColor: _sky,
        );
        _drawPlant(canvas, Offset(w * 0.80, h * 0.78), 0.72);

      case ProblemArtStyle.feedbackTalk:
        _drawDesk(canvas, w, h);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.34, h * 0.56),
          woman: true,
          coatColor: _navy,
        );
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.68, h * 0.56),
          woman: false,
          coatColor: _teal,
        );
        // Two overlapping chat bubbles above
        p.color = _coral;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.38, h * 0.20, 22, 14),
            const Radius.circular(6),
          ),
          p,
        );
        p.color = _navy;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.52, h * 0.26, 22, 14),
            const Radius.circular(6),
          ),
          p,
        );

      case ProblemArtStyle.boundariesShield:
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.42, h * 0.56),
          woman: true,
          coatColor: _navy,
        );
        // Shield badge beside her
        final sc = Offset(w * 0.72, h * 0.46);
        final shield = Path()
          ..moveTo(sc.dx, sc.dy - 18)
          ..lineTo(sc.dx + 16, sc.dy - 12)
          ..lineTo(sc.dx + 14, sc.dy + 6)
          ..quadraticBezierTo(sc.dx, sc.dy + 20, sc.dx, sc.dy + 20)
          ..quadraticBezierTo(sc.dx, sc.dy + 20, sc.dx - 14, sc.dy + 6)
          ..lineTo(sc.dx - 16, sc.dy - 12)
          ..close();
        p.color = _teal;
        canvas.drawPath(shield, p);
        final checkP = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          sc + const Offset(-6, 1),
          sc + const Offset(-1, 6),
          checkP,
        );
        canvas.drawLine(
          sc + const Offset(-1, 6),
          sc + const Offset(7, -4),
          checkP,
        );

      case ProblemArtStyle.clientMeetingPrep:
        // Professional with headset at desk + laptop call + 3-line focus card
        _drawDesk(canvas, w, h);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.36, h * 0.54),
          woman: true,
          coatColor: _navy,
          headphones: true,
        );
        // Laptop call screen on desk right
        p.color = _navyDark;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.52, h * 0.53, 36, 22),
            const Radius.circular(4),
          ),
          p,
        );
        p.color = _teal;
        canvas.drawCircle(Offset(w * 0.64, h * 0.64), 5, p);
        // 3-line client focus cue card floating upper right
        p.color = Colors.white;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.60, h * 0.14, 42, 32),
            const Radius.circular(6),
          ),
          p,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.60, h * 0.14, 42, 32),
            const Radius.circular(6),
          ),
          Paint()
            ..color = _navy
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        for (var i = 0; i < 3; i++) {
          p.color = i == 0 ? _coral : _sky;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.635, h * (0.19 + i * 0.08), 30, 3.2),
              const Radius.circular(2),
            ),
            p,
          );
        }

      case ProblemArtStyle.seniorPresentation:
        // Presentation board + confident speaker + senior executive audience
        p.color = Colors.white;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.14, 52, 36),
            const Radius.circular(6),
          ),
          p,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.14, 52, 36),
            const Radius.circular(6),
          ),
          Paint()
            ..color = _navy
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7,
        );
        // Decision chart bars on board
        p.color = _sky;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.21, h * 0.34, 7, 11),
            const Radius.circular(2),
          ),
          p,
        );
        p.color = _navy;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.29, h * 0.27, 7, 18),
            const Radius.circular(2),
          ),
          p,
        );
        p.color = _coral;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.37, h * 0.21, 7, 24),
            const Radius.circular(2),
          ),
          p,
        );
        // Speaker + senior table listeners
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.56, h * 0.52),
          woman: false,
          coatColor: _navy,
        );
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.78, h * 0.58),
          woman: true,
          coatColor: _navyDark,
        );
        p.color = _desk;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.44, h * 0.76, w * 0.46, 10),
            const Radius.circular(4),
          ),
          p,
        );

      case ProblemArtStyle.promotionLadder:
        // Ascending next-level staircase + milestone star + achiever
        for (var i = 0; i < 3; i++) {
          p.color = i == 2 ? _navy : (i == 1 ? _sky : const Color(0xFFB5CCE8));
          const stepW = 22.0;
          final stepH = 14.0 + i * 12.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                w * (0.46 + i * 0.14),
                h * 0.78 - stepH,
                stepW,
                stepH,
              ),
              const Radius.circular(4),
            ),
            p,
          );
        }
        p.color = _coral;
        canvas.drawCircle(Offset(w * 0.80, h * 0.22), 10, p);
        p.color = Colors.white;
        canvas.drawCircle(Offset(w * 0.80, h * 0.22), 4.2, p);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.29, h * 0.56),
          woman: true,
          coatColor: _navy,
        );
        p.color = _desk;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.15, h * 0.77, w * 0.72, 8),
            const Radius.circular(4),
          ),
          p,
        );

      case ProblemArtStyle.performanceAppraisal:
        // Appraisal scorecard clipboard with green checkmarks + rating marker
        _drawDesk(canvas, w, h);
        _drawSeatedCharacter(
          canvas,
          Offset(w * 0.34, h * 0.55),
          woman: false,
          coatColor: _navy,
        );
        p.color = Colors.white;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.55, h * 0.18, 46, 54),
            const Radius.circular(7),
          ),
          p,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.55, h * 0.18, 46, 54),
            const Radius.circular(7),
          ),
          Paint()
            ..color = _navy
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        for (var i = 0; i < 3; i++) {
          final ry = h * (0.28 + i * 0.14);
          p.color = _green;
          canvas.drawCircle(Offset(w * 0.61, ry), 3.4, p);
          p.color = _sky;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.66, ry - 2, 23, 3.8),
              const Radius.circular(2),
            ),
            p,
          );
        }
        p.color = _coral;
        canvas.drawCircle(Offset(w * 0.78, h * 0.20), 6.5, p);
    }
  }

  void _drawDesk(Canvas canvas, double w, double h) {
    final p = Paint()..style = PaintingStyle.fill;
    p.color = _desk;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.78, w * 0.72, h * 0.10),
        const Radius.circular(4),
      ),
      p,
    );
  }

  void _drawPlant(Canvas canvas, Offset base, double scale) {
    final p = Paint()..style = PaintingStyle.fill;
    final leaves = <(double angle, double ry)>[
      (-0.35, 14 * scale),
      (0.0, 18 * scale),
      (0.38, 13 * scale),
    ];
    for (final leaf in leaves) {
      canvas.save();
      canvas.translate(base.dx, base.dy - 14 * scale);
      canvas.rotate(leaf.$1);
      p.color = _green;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -leaf.$2 * 0.5),
          width: 9 * scale,
          height: leaf.$2,
        ),
        p,
      );
      canvas.restore();
    }
    p.color = const Color(0xFFC87D55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          base.dx - 9 * scale,
          base.dy - 14 * scale,
          18 * scale,
          16 * scale,
        ),
        const Radius.circular(3),
      ),
      p,
    );
  }

  void _drawSeatedCharacter(
    Canvas canvas,
    Offset center, {
    required bool woman,
    required Color coatColor,
    bool eyesClosed = false,
    bool handsOnHips = false,
    bool headphones = false,
  }) {
    final p = Paint()..style = PaintingStyle.fill;

    // Torso
    p.color = coatColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(0, 18),
          width: 34,
          height: 30,
        ),
        const Radius.circular(11),
      ),
      p,
    );

    if (woman) {
      p.color = _coral;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - 7, center.dy + 4)
          ..lineTo(center.dx + 7, center.dy + 4)
          ..lineTo(center.dx + 5, center.dy + 28)
          ..lineTo(center.dx - 5, center.dy + 28)
          ..close(),
        p,
      );
    }

    if (handsOnHips) {
      final armP = Paint()
        ..color = coatColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - 16, center.dy + 9)
          ..lineTo(center.dx - 24, center.dy + 20)
          ..lineTo(center.dx - 14, center.dy + 28),
        armP,
      );
      canvas.drawPath(
        Path()
          ..moveTo(center.dx + 16, center.dy + 9)
          ..lineTo(center.dx + 24, center.dy + 20)
          ..lineTo(center.dx + 14, center.dy + 28),
        armP,
      );
    }

    // Head & Hair
    final hc = center + const Offset(0, -10);
    p.color = _hairDark;
    canvas.drawCircle(hc + const Offset(0, 1), woman ? 14.5 : 12.5, p);

    p.color = _skin;
    canvas.drawCircle(hc, 11, p);

    p.color = _hairDark;
    canvas.drawArc(
      Rect.fromCircle(center: hc + const Offset(0, -2), radius: 11.5),
      math.pi * 0.92,
      math.pi * 1.16,
      true,
      p,
    );

    if (headphones) {
      final hp = Paint()
        ..color = _navyDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8;
      canvas.drawArc(
        Rect.fromCircle(center: hc, radius: 13.5),
        math.pi,
        math.pi,
        false,
        hp,
      );
      p.color = _navyDark;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: hc + const Offset(-13, 1),
            width: 5,
            height: 10,
          ),
          const Radius.circular(2),
        ),
        p,
      );
    }

    // Subtle facial features
    final lineP = Paint()
      ..color = _navyDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    if (eyesClosed) {
      canvas.drawLine(
        hc + const Offset(-5, -1),
        hc + const Offset(-2, -1),
        lineP,
      );
      canvas.drawLine(
        hc + const Offset(2, -1),
        hc + const Offset(5, -1),
        lineP,
      );
    } else {
      p.color = _navyDark;
      canvas.drawCircle(hc + const Offset(-3.5, -1), 1.2, p);
      canvas.drawCircle(hc + const Offset(3.5, -1), 1.2, p);
      if (woman) {
        canvas.drawCircle(hc + const Offset(-3.5, -1), 3.2, lineP);
        canvas.drawCircle(hc + const Offset(3.5, -1), 3.2, lineP);
      }
    }
    canvas.drawArc(
      Rect.fromCenter(center: hc + const Offset(0, 3), width: 6, height: 3),
      0.1,
      math.pi - 0.2,
      false,
      lineP,
    );
  }

  @override
  bool shouldRepaint(covariant _ProblemScenePainter oldDelegate) =>
      oldDelegate.style != style;
}
