import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/noise.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/theme/app_colors.dart';

/// Shared cache for the optional GLSL smoke fragment program.
abstract final class SmokeShaderCache {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _loading;

  static ui.FragmentProgram? get program => _program;

  static Future<ui.FragmentProgram?> preload() {
    if (_program != null) return SynchronousFuture(_program);
    return _loading ??=
        ui.FragmentProgram.fromAsset(AppAssets.smokeRibbonsShader)
            .then<ui.FragmentProgram?>((prog) {
              _program = prog;
              return prog;
            })
            .catchError((Object _) {
              return null;
            });
  }
}

/// Lightweight, zero-lag renderer for the flared 3D ribbons (Phases B -> C)
/// and the persistent gently flowing ribbons (Phases D -> G + ambient loop).
///
/// Uses 14 quadratic-interpolated spine samples and 2 crisp passes per ribbon
/// with zero `MaskFilter.blur` passes for smooth 60–120 fps performance.
class SmokeRibbonsLayer extends StatefulWidget {
  const SmokeRibbonsLayer({
    super.key,
    required this.compassCenter,
    required this.compassRadius,
    required this.ribbonProgress,
    required this.ribbonMorph,
    required this.ambientSmokeOpacity,
    required this.ambientDriftPhase,
    this.lowCostFallback = false,
    this.useShader = false,
  });

  final Offset compassCenter;
  final double compassRadius;
  final double ribbonProgress;
  final double ribbonMorph;
  final double ambientSmokeOpacity;
  final double ambientDriftPhase;
  final bool lowCostFallback;
  final bool useShader;

  @override
  State<SmokeRibbonsLayer> createState() => _SmokeRibbonsLayerState();
}

class _SmokeRibbonsLayerState extends State<SmokeRibbonsLayer> {
  ui.FragmentProgram? _program;

  @override
  void initState() {
    super.initState();
    _program = SmokeShaderCache.program;
    if (_program == null && widget.useShader && !widget.lowCostFallback) {
      SmokeShaderCache.preload().then((prog) {
        if (mounted && prog != null) {
          setState(() => _program = prog);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: SmokeRibbonsPainter(
          compassCenter: widget.compassCenter,
          compassRadius: widget.compassRadius,
          ribbonProgress: widget.ribbonProgress,
          ribbonMorph: widget.ribbonMorph,
          ambientSmokeOpacity: widget.ambientSmokeOpacity,
          ambientDriftPhase: widget.ambientDriftPhase,
          lowCost: widget.lowCostFallback,
          program: (widget.useShader && !widget.lowCostFallback)
              ? _program
              : null,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class SmokeRibbonsPainter extends CustomPainter {
  SmokeRibbonsPainter({
    required this.compassCenter,
    required this.compassRadius,
    required this.ribbonProgress,
    required this.ribbonMorph,
    required this.ambientSmokeOpacity,
    required this.ambientDriftPhase,
    this.lowCost = false,
    this.program,
  });

  final Offset compassCenter;
  final double compassRadius;
  final double ribbonProgress;
  final double ribbonMorph;
  final double ambientSmokeOpacity;
  final double ambientDriftPhase;
  final bool lowCost;
  final ui.FragmentProgram? program;

  // 14 samples + quadraticBezierTo gives C1-smooth curves at <40% vertex cost.
  static const int _samples = 14;
  final Float32List _spineX = Float32List(_samples);
  final Float32List _spineY = Float32List(_samples);
  final Float32List _normX = Float32List(_samples);
  final Float32List _normY = Float32List(_samples);
  final Float32List _signedW = Float32List(_samples);
  final Float32List _edgeAX = Float32List(_samples);
  final Float32List _edgeAY = Float32List(_samples);
  final Float32List _edgeBX = Float32List(_samples);
  final Float32List _edgeBY = Float32List(_samples);
  final Path _stripPath = Path();

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _shaderPaint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    if (ribbonProgress <= 0.001 && ambientSmokeOpacity <= 0.001) return;

    if (program != null) {
      final shader = program!.fragmentShader();
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, compassCenter.dx)
        ..setFloat(3, compassCenter.dy)
        ..setFloat(4, compassRadius)
        ..setFloat(5, ribbonProgress)
        ..setFloat(6, ribbonMorph)
        ..setFloat(7, ambientSmokeOpacity)
        ..setFloat(8, ambientDriftPhase * math.pi * 2.0);
      _shaderPaint.shader = shader;
      canvas.drawRect(Offset.zero & size, _shaderPaint);
      return;
    }

    _paintPersistentFlaredRibbons(canvas, size);

    final introAlpha = (1.0 - (ribbonMorph * 0.85)).clamp(0.0, 1.0);
    if (ribbonProgress > 0.001 && introAlpha > 0.03) {
      _paintDefinedFlaredRibbon(
        canvas: canvas,
        start: Offset(compassCenter.dx - compassRadius * 0.56, -24),
        ctrl1: Offset(
          compassCenter.dx + compassRadius * 0.05,
          compassCenter.dy - compassRadius * 1.48,
        ),
        ctrl2: Offset(
          compassCenter.dx - compassRadius * 1.38,
          compassCenter.dy - compassRadius * 0.36,
        ),
        end: Offset(
          compassCenter.dx - compassRadius * 0.42,
          compassCenter.dy + compassRadius * 0.78,
        ),
        progress: ((ribbonProgress - 0.00) / 0.86).clamp(0.0, 1.0),
        waveSeed: 1.4,
        waveFreq: 6.0,
        waveAmp: 0.22,
        twistFreq: 4.4,
        twistPhase: 0.3,
        maxHalfWidthMult: 0.20,
        bodyColor: AppColors.coralRed,
        sheenColor: AppColors.white,
        alpha: introAlpha,
      );

      _paintDefinedFlaredRibbon(
        canvas: canvas,
        start: Offset(-24, compassCenter.dy + compassRadius * 0.46),
        ctrl1: Offset(
          compassCenter.dx - compassRadius * 1.18,
          compassCenter.dy + compassRadius * 0.68,
        ),
        ctrl2: Offset(
          compassCenter.dx - compassRadius * 0.36,
          compassCenter.dy + compassRadius * 1.12,
        ),
        end: Offset(
          compassCenter.dx + compassRadius * 0.40,
          compassCenter.dy + compassRadius * 0.62,
        ),
        progress: ((ribbonProgress - 0.06) / 0.86).clamp(0.0, 1.0),
        waveSeed: 3.8,
        waveFreq: 5.4,
        waveAmp: 0.18,
        twistFreq: 4.8,
        twistPhase: 1.1,
        maxHalfWidthMult: 0.19,
        bodyColor: AppColors.coralRed,
        sheenColor: AppColors.white,
        alpha: introAlpha,
      );

      _paintDefinedFlaredRibbon(
        canvas: canvas,
        start: Offset(size.width + 24, compassCenter.dy - compassRadius * 0.54),
        ctrl1: Offset(
          compassCenter.dx + compassRadius * 1.16,
          compassCenter.dy - compassRadius * 0.78,
        ),
        ctrl2: Offset(
          compassCenter.dx + compassRadius * 0.34,
          compassCenter.dy - compassRadius * 1.14,
        ),
        end: Offset(
          compassCenter.dx - compassRadius * 0.36,
          compassCenter.dy - compassRadius * 0.56,
        ),
        progress: ((ribbonProgress - 0.12) / 0.86).clamp(0.0, 1.0),
        waveSeed: 6.1,
        waveFreq: 5.6,
        waveAmp: 0.18,
        twistFreq: 4.6,
        twistPhase: -0.6,
        maxHalfWidthMult: 0.19,
        bodyColor: AppColors.lightBlue,
        sheenColor: AppColors.white,
        alpha: introAlpha,
      );

      _paintDefinedFlaredRibbon(
        canvas: canvas,
        start: Offset(
          compassCenter.dx + compassRadius * 0.64,
          compassCenter.dy + compassRadius * 2.40,
        ),
        ctrl1: Offset(
          compassCenter.dx + compassRadius * 0.32,
          compassCenter.dy + compassRadius * 1.48,
        ),
        ctrl2: Offset(
          compassCenter.dx + compassRadius * 1.24,
          compassCenter.dy + compassRadius * 0.34,
        ),
        end: Offset(
          compassCenter.dx + compassRadius * 0.44,
          compassCenter.dy - compassRadius * 0.52,
        ),
        progress: ((ribbonProgress - 0.18) / 0.82).clamp(0.0, 1.0),
        waveSeed: 8.4,
        waveFreq: 6.0,
        waveAmp: 0.21,
        twistFreq: 4.5,
        twistPhase: 0.8,
        maxHalfWidthMult: 0.20,
        bodyColor: AppColors.lightBlue,
        sheenColor: AppColors.white,
        alpha: introAlpha,
      );
    }
  }

  void _paintPersistentFlaredRibbons(Canvas canvas, Size size) {
    if (ambientSmokeOpacity <= 0.005) return;

    final a = ambientSmokeOpacity;
    final phase = ambientDriftPhase * math.pi * 2.0;
    final waveA = math.sin(phase) * compassRadius * 0.065;
    final waveB = math.cos(phase) * compassRadius * 0.065;

    _paintDefinedFlaredRibbon(
      canvas: canvas,
      start: Offset(
        compassCenter.dx - compassRadius * 1.65,
        compassCenter.dy - compassRadius * 0.45 + waveA,
      ),
      ctrl1: Offset(
        compassCenter.dx - compassRadius * 1.38,
        compassCenter.dy - compassRadius * 1.18 - waveB * 0.6,
      ),
      ctrl2: Offset(
        compassCenter.dx - compassRadius * 0.65,
        compassCenter.dy - compassRadius * 1.48 + waveA * 0.5,
      ),
      end: Offset(
        compassCenter.dx + compassRadius * 0.25,
        compassCenter.dy - compassRadius * 1.05 - waveB * 0.4,
      ),
      progress: 1.0,
      waveSeed: 2.1,
      waveFreq: 4.5,
      waveAmp: 0.08,
      twistFreq: 3.4,
      twistPhase: 0.5 + math.sin(phase) * 0.35,
      maxHalfWidthMult: 0.22,
      bodyColor: AppColors.coralRed,
      sheenColor: AppColors.white,
      alpha: 0.86 * a,
      morphToRing: false,
    );

    _paintDefinedFlaredRibbon(
      canvas: canvas,
      start: Offset(-12, compassCenter.dy + compassRadius * 0.68 - waveB),
      ctrl1: Offset(
        compassCenter.dx - compassRadius * 1.28,
        compassCenter.dy + compassRadius * 0.92 + waveA * 0.6,
      ),
      ctrl2: Offset(
        compassCenter.dx - compassRadius * 1.08,
        compassCenter.dy + compassRadius * 1.24 - waveB * 0.5,
      ),
      end: Offset(
        compassCenter.dx - compassRadius * 0.22,
        compassCenter.dy + compassRadius * 1.10 + waveA * 0.3,
      ),
      progress: 1.0,
      waveSeed: 4.4,
      waveFreq: 4.2,
      waveAmp: 0.07,
      twistFreq: 3.2,
      twistPhase: 1.3 + math.cos(phase) * 0.35,
      maxHalfWidthMult: 0.18,
      bodyColor: AppColors.coralRed,
      sheenColor: AppColors.white,
      alpha: 0.78 * a,
      morphToRing: false,
    );

    _paintDefinedFlaredRibbon(
      canvas: canvas,
      start: Offset(
        compassCenter.dx - compassRadius * 0.30,
        compassCenter.dy + compassRadius * 1.15 - waveA * 0.5,
      ),
      ctrl1: Offset(
        compassCenter.dx + compassRadius * 0.55,
        compassCenter.dy + compassRadius * 1.48 + waveB * 0.5,
      ),
      ctrl2: Offset(
        compassCenter.dx + compassRadius * 1.38,
        compassCenter.dy + compassRadius * 1.12 - waveA * 0.6,
      ),
      end: Offset(
        size.width + 12,
        compassCenter.dy + compassRadius * 0.38 + waveB,
      ),
      progress: 1.0,
      waveSeed: 6.7,
      waveFreq: 4.6,
      waveAmp: 0.08,
      twistFreq: 3.5,
      twistPhase: -0.4 + math.sin(phase) * 0.35,
      maxHalfWidthMult: 0.22,
      bodyColor: AppColors.lightBlue,
      sheenColor: AppColors.white,
      alpha: 0.88 * a,
      morphToRing: false,
    );

    _paintDefinedFlaredRibbon(
      canvas: canvas,
      start: Offset(
        compassCenter.dx + compassRadius * 0.35,
        compassCenter.dy - compassRadius * 1.08 + waveB * 0.4,
      ),
      ctrl1: Offset(
        compassCenter.dx + compassRadius * 1.05,
        compassCenter.dy - compassRadius * 1.24 - waveA * 0.5,
      ),
      ctrl2: Offset(
        compassCenter.dx + compassRadius * 1.35,
        compassCenter.dy - compassRadius * 0.78 + waveB * 0.6,
      ),
      end: Offset(
        size.width + 12,
        compassCenter.dy - compassRadius * 0.52 - waveA,
      ),
      progress: 1.0,
      waveSeed: 9.0,
      waveFreq: 4.2,
      waveAmp: 0.07,
      twistFreq: 3.1,
      twistPhase: 0.9 + math.cos(phase) * 0.35,
      maxHalfWidthMult: 0.18,
      bodyColor: AppColors.lightBlue,
      sheenColor: AppColors.white,
      alpha: 0.78 * a,
      morphToRing: false,
    );
  }

  void _paintDefinedFlaredRibbon({
    required Canvas canvas,
    required Offset start,
    required Offset ctrl1,
    required Offset ctrl2,
    required Offset end,
    required double progress,
    required double waveSeed,
    required double waveFreq,
    required double waveAmp,
    required double twistFreq,
    required double twistPhase,
    required double maxHalfWidthMult,
    required Color bodyColor,
    required Color sheenColor,
    required double alpha,
    bool morphToRing = true,
  }) {
    if (progress <= 0.01) return;

    final drift = ambientDriftPhase * math.pi * 2.0;
    final flowPhase = progress * 2.0 + math.sin(drift) * 0.65;

    for (var i = 0; i < _samples; i++) {
      final u = (i / (_samples - 1)) * progress;
      final inv = 1.0 - u;
      final bx =
          inv * inv * inv * start.dx +
          3 * inv * inv * u * ctrl1.dx +
          3 * inv * u * u * ctrl2.dx +
          u * u * u * end.dx;
      final by =
          inv * inv * inv * start.dy +
          3 * inv * inv * u * ctrl1.dy +
          3 * inv * u * u * ctrl2.dy +
          u * u * u * end.dy;

      final n = DeterministicNoise.fbm2D(u * 2.4 + waveSeed, flowPhase * 0.45);
      final wave =
          (math.sin(u * waveFreq + waveSeed - flowPhase * 0.5) * 0.62 +
              n * 0.52) *
          compassRadius *
          waveAmp;

      var px = bx + wave;
      var py = by + wave * 0.48;

      if (morphToRing && ribbonMorph > 0.001 && u > 0.25) {
        final targetAngle = math.atan2(
          py - compassCenter.dy,
          px - compassCenter.dx,
        );
        final ringX =
            compassCenter.dx + math.cos(targetAngle) * compassRadius * 1.08;
        final ringY =
            compassCenter.dy + math.sin(targetAngle) * compassRadius * 1.08;
        final blend = ribbonMorph * ((u - 0.25) / 0.75);
        px = px + (ringX - px) * blend;
        py = py + (ringY - py) * blend;
      }

      _spineX[i] = px;
      _spineY[i] = py;
    }

    for (var i = 0; i < _samples; i++) {
      final prev = i == 0 ? 0 : i - 1;
      final next = i == _samples - 1 ? _samples - 1 : i + 1;
      final tx = _spineX[next] - _spineX[prev];
      final ty = _spineY[next] - _spineY[prev];
      final len = math.max(math.sqrt(tx * tx + ty * ty), 0.001);
      _normX[i] = -ty / len;
      _normY[i] = tx / len;

      final u = i / (_samples - 1);
      final flare = math.sin(u * math.pi) * (0.55 + 0.45 * u);
      final twist = math.cos(u * twistFreq + twistPhase);
      final signedTwist = twist >= 0
          ? (0.22 + 0.78 * twist)
          : (-0.22 + 0.78 * twist);
      _signedW[i] = compassRadius * maxHalfWidthMult * flare * signedTwist;
    }

    final tailPt = Offset(_spineX[0], _spineY[0]);
    final headPt = Offset(_spineX[_samples - 1], _spineY[_samples - 1]);

    // Pass 1: Well-defined rich satin ribbon body.
    _drawSilkStrip(
      canvas: canvas,
      widthScale: 0.98,
      bias: 0.12,
      shader: ui.Gradient.linear(
        tailPt,
        headPt,
        <Color>[
          bodyColor.withValues(alpha: 0.08 * alpha),
          bodyColor.withValues(alpha: 0.78 * alpha),
          bodyColor.withValues(alpha: 0.90 * alpha),
          bodyColor.withValues(alpha: 0.16 * alpha),
        ],
        const <double>[0.0, 0.35, 0.78, 1.0],
      ),
    );

    if (!lowCost) {
      // Pass 2: Satin fold highlight for 3D ribbon definition.
      _drawSilkStrip(
        canvas: canvas,
        widthScale: 0.40,
        bias: 0.48,
        shader: ui.Gradient.linear(
          tailPt,
          headPt,
          <Color>[
            sheenColor.withValues(alpha: 0.0),
            sheenColor.withValues(alpha: 0.30 * alpha),
            sheenColor.withValues(alpha: 0.42 * alpha),
            sheenColor.withValues(alpha: 0.0),
          ],
          const <double>[0.10, 0.45, 0.75, 1.0],
        ),
      );
    }
  }

  void _drawSilkStrip({
    required Canvas canvas,
    required double widthScale,
    required double bias,
    required Shader shader,
  }) {
    for (var i = 0; i < _samples; i++) {
      final w = _signedW[i];
      final offA = w * (bias + widthScale);
      final offB = w * (bias - widthScale);
      _edgeAX[i] = _spineX[i] + _normX[i] * offA;
      _edgeAY[i] = _spineY[i] + _normY[i] * offA;
      _edgeBX[i] = _spineX[i] + _normX[i] * offB;
      _edgeBY[i] = _spineY[i] + _normY[i] * offB;
    }

    _stripPath.reset();
    _stripPath.moveTo(_edgeAX[0], _edgeAY[0]);
    for (var i = 0; i < _samples - 1; i++) {
      final midX = (_edgeAX[i] + _edgeAX[i + 1]) * 0.5;
      final midY = (_edgeAY[i] + _edgeAY[i + 1]) * 0.5;
      _stripPath.quadraticBezierTo(_edgeAX[i], _edgeAY[i], midX, midY);
    }
    _stripPath.lineTo(_edgeAX[_samples - 1], _edgeAY[_samples - 1]);
    _stripPath.lineTo(_edgeBX[_samples - 1], _edgeBY[_samples - 1]);
    for (var i = _samples - 1; i > 0; i--) {
      final midX = (_edgeBX[i] + _edgeBX[i - 1]) * 0.5;
      final midY = (_edgeBY[i] + _edgeBY[i - 1]) * 0.5;
      _stripPath.quadraticBezierTo(_edgeBX[i], _edgeBY[i], midX, midY);
    }
    _stripPath.lineTo(_edgeBX[0], _edgeBY[0]);
    _stripPath.close();

    _fillPaint.shader = shader;
    canvas.drawPath(_stripPath, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant SmokeRibbonsPainter oldDelegate) {
    return oldDelegate.compassCenter != compassCenter ||
        oldDelegate.compassRadius != compassRadius ||
        oldDelegate.ribbonProgress != ribbonProgress ||
        oldDelegate.ribbonMorph != ribbonMorph ||
        oldDelegate.ambientSmokeOpacity != ambientSmokeOpacity ||
        oldDelegate.ambientDriftPhase != ambientDriftPhase ||
        oldDelegate.lowCost != lowCost ||
        oldDelegate.program != program;
  }
}
