import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Boundless Write brand palette.
abstract class BoundlessBrand {
  static const Color violet = Color(0xFFA78BFA);
  static const Color blue = Color(0xFF6EA8FF);
  static const Color backDeep = Color(0xFF1A1440);
  static const Color inkHighlight = Color(0xFFF5F3FF);
  static const Color fieldTop = Color(0xFF0D0A24);
  static const Color fieldBottom = Color(0xFF050308);
  static const Color text = Color(0xFFEEF0F5);
  static const Color textMuted = Color(0xFF9BA3BC);
  static const Color textFaint = Color(0xFFC6CCDE);
}

/// The Boundless Write mark: a lemniscate ("boundless") drawn as one
/// continuous pen ribbon ("write") that makes a Möbius-style turn over
/// the left tip — narrowing edge-on at two fold cusps and showing its
/// shadowed back face between them, like a page mid-turn — and weaves
/// under-then-over itself at the center crossing.
///
/// [progress] traces the stroke from the center outward (1.0 = the full
/// mark). While tracing, the line disappears where it passes under the
/// already-drawn stroke, and turns over live as it rounds the left tip.
class BoundlessLogo extends StatelessWidget {
  /// Width/height ratio of the mark's bounding box.
  static const double aspect =
      _LogoGeometry.unitHeight / _LogoGeometry.unitWidth;

  final double width;
  final double progress;

  /// Draws a glowing pen tip at the end of a partial trace.
  final bool tipGlow;

  /// Strength (0..1) of the soft halo behind the mark.
  final double halo;

  const BoundlessLogo({
    super.key,
    this.width = 220,
    this.progress = 1.0,
    this.tipGlow = false,
    this.halo = 0.45,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, width * aspect),
      painter: BoundlessLogoPainter(
        progress: progress.clamp(0.0, 1.0).toDouble(),
        tipGlow: tipGlow,
        halo: halo.clamp(0.0, 1.0).toDouble(),
      ),
    );
  }
}

/// The "BOUNDLESS WRITE" wordmark row.
class BoundlessWordmark extends StatelessWidget {
  final double size;

  const BoundlessWordmark({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'BOUNDLESS',
          style: TextStyle(
            color: BoundlessBrand.text,
            fontSize: size,
            fontWeight: FontWeight.w700,
            letterSpacing: size * 0.22,
            shadows: const [
              Shadow(color: Color(0x99A78BFA), blurRadius: 22),
            ],
          ),
        ),
        SizedBox(width: size * 0.5),
        Text(
          'WRITE',
          style: TextStyle(
            color: BoundlessBrand.textMuted,
            fontSize: size,
            fontWeight: FontWeight.w300,
            letterSpacing: size * 0.22,
          ),
        ),
      ],
    );
  }
}

/// Shared sampled geometry of the mark, in unit space (half-span a = 1,
/// y up). Mirrors the reference generator in the branding assets.
class _LogoGeometry {
  static const int samples = 360;
  static const double yScale = 1.30;
  static const double wMax = 0.30;
  static const double nibAngle = math.pi / 4;
  static const double t0 = 1.5 * math.pi;
  static const double weaveD = 0.42;
  static const double gapPad = 0.05;
  // Möbius page-turn: the band turns fully over across the left tip.
  static const double twistStart = 0.60;
  static const double twistEnd = 0.90;
  static const double edgeMin = 0.13;
  static const double pinchPow = 1.5;
  static const double sway = -0.075;

  /// Unit-space extents of the stroked mark (measured numerically).
  static const double unitWidth = 2.32;
  static const double unitHeight = 1.24;

  final List<Offset> pts;
  final List<double> hws;
  final List<double> ths;
  final List<double> phis;
  final int u0; // first omitted under-strand sample
  final int u1; // last omitted under-strand sample
  final int sw1; // back face begins (fold cusp)
  final int sw2; // back face ends (fold cusp)

  _LogoGeometry._(this.pts, this.hws, this.ths, this.phis, this.u0, this.u1,
      this.sw1, this.sw2);

  static _LogoGeometry? _instance;

  static _LogoGeometry get instance => _instance ??= _build();

  static Offset _lemniscate(double t) {
    final s = math.sin(t);
    final c = math.cos(t);
    final d = 1.0 + s * s;
    return Offset(c / d, yScale * s * c / d);
  }

  static double _smoothstep(double x) {
    final v = x.clamp(0.0, 1.0);
    return v * v * (3.0 - 2.0 * v);
  }

  /// Band rotation angle: 0 → 2π across the twist window.
  static double _twist(double u) =>
      2.0 * math.pi * _smoothstep((u - twistStart) / (twistEnd - twistStart));

  static _LogoGeometry _build() {
    final pts = <Offset>[];
    final hws = <double>[];
    final ths = <double>[];
    final phis = <double>[];
    for (var i = 0; i <= samples; i++) {
      final u = i / samples;
      final t = t0 + 2.0 * math.pi * u;
      var p = _lemniscate(t);
      const eps = 1e-4;
      final q = _lemniscate(t + eps);
      final th = math.atan2(q.dy - p.dy, q.dx - p.dx);
      final ph = _twist(u);
      // sway the centerline sideways while the band turns: fold cusps
      final d = sway * math.sin(ph);
      p += Offset(-math.sin(th), math.cos(th)) * d;
      final proj = edgeMin +
          (1.0 - edgeMin) * math.pow(math.cos(ph).abs(), pinchPow).toDouble();
      final nibMod = 0.80 + 0.26 * math.sin(th - nibAngle).abs();
      final w = wMax * proj * nibMod;
      pts.add(p);
      hws.add(w / 2.0);
      ths.add(th);
      phis.add(ph);
    }
    // Back-face window: where the turned band shows its reverse side.
    var sw1 = -1;
    var sw2 = -1;
    for (var i = 0; i < samples; i++) {
      final c0 = math.cos(phis[i]);
      final c1 = math.cos(phis[i + 1]);
      if (c0 >= 0 && c1 < 0) sw1 = i;
      if (c0 < 0 && c1 >= 0) sw2 = i;
    }
    // The over-strand is the first/last weaveD radians of the trace, both
    // of which pass through the center crossing. Omit the under-strand
    // samples that fall inside the widened over-strand band.
    final k = (weaveD / (2.0 * math.pi / samples)).floor();
    final over = <int>[
      for (var i = samples - k; i <= samples; i++) i,
      for (var i = 0; i <= k; i++) i,
    ];
    var u0 = -1;
    var u1 = -1;
    for (var j = samples ~/ 4; j < 3 * samples ~/ 4; j++) {
      var best = double.infinity;
      var bh = 0.0;
      for (final i in over) {
        final d = (pts[j] - pts[i]).distance;
        if (d < best) {
          best = d;
          bh = hws[i];
        }
      }
      if (best < bh + gapPad) {
        if (u0 < 0) u0 = j;
        u1 = j;
      }
    }
    return _LogoGeometry._(pts, hws, ths, phis, u0, u1, sw1, sw2);
  }

  /// Shading toward [BoundlessBrand.backDeep] inside the back window:
  /// darkest in the fold creases, lighter at the apex over the tip.
  double backShade(int i) {
    final v = ((i - sw1) / math.max(1, sw2 - sw1)).clamp(0.0, 1.0);
    return 0.68 - 0.24 * math.sin(math.pi * v);
  }

  /// Gradient color of the front face at sample [i].
  Color frontColor(int i) {
    final f = ((pts[i].dx + 1.0) / 2.0).clamp(0.0, 1.0).toDouble();
    return Color.lerp(BoundlessBrand.violet, BoundlessBrand.blue, f)!;
  }

  /// Fill color at sample [i], honoring the face showing there.
  Color faceColor(int i) {
    final c = frontColor(i);
    if (math.cos(phis[math.min(i, samples)]) < 0) {
      return Color.lerp(c, BoundlessBrand.backDeep, backShade(i))!;
    }
    return c;
  }
}

class BoundlessLogoPainter extends CustomPainter {
  final double progress;
  final bool tipGlow;
  final double halo;

  const BoundlessLogoPainter({
    this.progress = 1.0,
    this.tipGlow = false,
    this.halo = 0.45,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final g = _LogoGeometry.instance;
    final m = math.max(1,
        math.min(_LogoGeometry.samples, (_LogoGeometry.samples * progress).round()));
    final s = math.min(size.width / _LogoGeometry.unitWidth,
        size.height / _LogoGeometry.unitHeight);
    final c = size.center(Offset.zero);

    Offset toPx(Offset u) => Offset(c.dx + u.dx * s, c.dy - u.dy * s);

    Offset edgePt(int i, int side) {
      final n = Offset(-math.sin(g.ths[i]), math.cos(g.ths[i]));
      return toPx(g.pts[i] + n * (g.hws[i] * side));
    }

    Path chain(int i0, int i1) {
      final path = Path();
      for (var i = i0; i <= i1; i++) {
        final p = edgePt(i, 1);
        if (i == i0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      for (var i = i1; i >= i0; i--) {
        final p = edgePt(i, -1);
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      return path;
    }

    final shaderRect = Rect.fromLTWH(c.dx - s, c.dy - s * 0.5, 2 * s, s);
    final ink = Paint()
      ..shader = const LinearGradient(
        colors: [BoundlessBrand.violet, BoundlessBrand.blue],
      ).createShader(shaderRect);

    // Front-face chains, clipped to the trace: center → under-gap,
    // gap → first fold, second fold → end.
    final frontChains = <Path>[
      chain(0, math.min(g.u0, m)),
      if (m > g.u1) chain(g.u1, math.min(g.sw1, m)),
      if (m > g.sw2) chain(g.sw2, m),
    ];

    if (halo > 0) {
      final haloPaint = Paint()
        ..shader = ink.shader
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.16)
        ..color = Colors.white.withAlpha((255 * 0.30 * halo).round());
      for (final p in frontChains) {
        canvas.drawPath(p, haloPaint);
      }
    }

    for (final p in frontChains) {
      canvas.drawPath(p, ink);
    }

    // Back face of the turned band: short shaded quads (the shading
    // varies along the fold, so each segment gets its own color).
    if (m > g.sw1) {
      final backPaint = Paint();
      final last = math.min(g.sw2, m - 1);
      for (var i = g.sw1; i <= last; i++) {
        final quad = Path()
          ..moveTo(edgePt(i, 1).dx, edgePt(i, 1).dy)
          ..lineTo(edgePt(i + 1, 1).dx, edgePt(i + 1, 1).dy)
          ..lineTo(edgePt(i + 1, -1).dx, edgePt(i + 1, -1).dy)
          ..lineTo(edgePt(i, -1).dx, edgePt(i, -1).dy)
          ..close();
        backPaint.color = g.faceColor(i);
        canvas.drawPath(quad, backPaint);
      }
    }

    // Round caps at the trace terminals (both on the front face).
    canvas.drawCircle(toPx(g.pts[0]), g.hws[0] * s, ink);
    final tipVisible = m < g.u0 || m > g.u1;
    if (tipVisible) {
      final capPaint = Paint()..color = g.faceColor(m);
      canvas.drawCircle(toPx(g.pts[m]), g.hws[m] * s, capPaint);
    }

    if (tipGlow && progress < 1.0 && tipVisible) {
      final tip = toPx(g.pts[m]);
      final r = g.hws[m] * s;
      canvas.drawCircle(
        tip,
        r * 2.4,
        Paint()
          ..color = BoundlessBrand.inkHighlight.withAlpha(140)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 1.6),
      );
      canvas.drawCircle(
        tip,
        r * 0.8,
        Paint()..color = BoundlessBrand.inkHighlight,
      );
    }
  }

  @override
  bool shouldRepaint(BoundlessLogoPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.tipGlow != tipGlow ||
        oldDelegate.halo != halo;
  }
}
