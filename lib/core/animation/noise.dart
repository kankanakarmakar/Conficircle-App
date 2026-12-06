import 'dart:math' as math;
import 'dart:typed_data';

/// Deterministic, pre-computed 2D value noise with zero per-frame allocations.
abstract final class DeterministicNoise {
  static const int _tableSize = 256;
  static const int _mask = _tableSize - 1;

  static final Float64List _values = _buildTable();

  static Float64List _buildTable() {
    final table = Float64List(_tableSize);
    var seed = 0x5F3759DF;
    for (var i = 0; i < _tableSize; i++) {
      // Deterministic LCG for reproducible frame-accurate noise.
      seed = (seed * 1664525 + 1013904223) & 0x7FFFFFFF;
      table[i] = (seed / 0x7FFFFFFF) * 2.0 - 1.0;
    }
    return table;
  }

  static int _hash2(int x, int y) {
    final h = ((x * 374761393) + (y * 668265263)) ^ 0x27D4EB2D;
    return (h ^ (h >> 13)) & _mask;
  }

  static double _fade(double t) => t * t * t * (t * (t * 6.0 - 15.0) + 10.0);

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// Returns smooth deterministic noise in `[-1.0, 1.0]`.
  static double noise2D(double x, double y) {
    final xi = x.floor();
    final yi = y.floor();
    final xf = x - xi;
    final yf = y - yi;

    final u = _fade(xf);
    final v = _fade(yf);

    final v00 = _values[_hash2(xi, yi)];
    final v10 = _values[_hash2(xi + 1, yi)];
    final v01 = _values[_hash2(xi, yi + 1)];
    final v11 = _values[_hash2(xi + 1, yi + 1)];

    return _lerp(_lerp(v00, v10, u), _lerp(v01, v11, u), v);
  }

  /// Two-octave fractal noise for smooth organic ribbon waving.
  static double fbm2D(double x, double y) {
    final n1 = noise2D(x, y) * 0.68;
    final n2 = noise2D(x * 2.07 + 13.7, y * 2.07 - 9.2) * 0.32;
    return n1 + n2;
  }

  /// Smooth periodic wave for infinite low-cost ambient loops (`phase` in `0..1`).
  static double periodicWave(double phase, double seedOffset) {
    final angle = phase * math.pi * 2.0;
    return math.sin(angle + seedOffset) * 0.65 +
        math.cos(angle * 2.0 - seedOffset * 1.3) * 0.35;
  }
}
