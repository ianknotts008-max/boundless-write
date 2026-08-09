import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/boundless_logo.dart';

/// Branded launch screen: the Boundless mark writes itself as an endless
/// pen stroke while the engine "boots", then the wordmark settles in.
///
/// Tap anywhere to skip. Honors the platform reduced-motion setting.
class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  final Duration duration;

  const SplashScreen({
    super.key,
    required this.onComplete,
    this.duration = const Duration(seconds: 6),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const List<MapEntry<double, String>> _statusSteps = [
    MapEntry(0.0, 'INITIALIZING ENGINE'),
    MapEntry(0.22, 'CALIBRATING CORE'),
    MapEntry(0.46, 'LOADING DOCUMENT MATRIX'),
    MapEntry(0.72, 'COMPOSING WORKSPACE'),
    MapEntry(0.97, 'READY'),
  ];

  late final AnimationController _master;
  late final AnimationController _ambient;
  late final Animation<double> _trace;
  late final Animation<double> _wordmarkIn;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _taglineIn;
  late final Animation<double> _barIn;
  late final Animation<double> _hintIn;
  late final List<_Mote> _motes;

  bool _started = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _master = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_onStatus);
    _ambient =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();

    _trace = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.03, 0.62, curve: Curves.easeInOutCubic),
    );
    _wordmarkIn = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.56, 0.76, curve: Curves.easeOut),
    );
    _wordmarkSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(_wordmarkIn);
    _taglineIn = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.66, 0.86, curve: Curves.easeOut),
    );
    _barIn = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.02, 0.10, curve: Curves.easeOut),
    );
    _hintIn = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.12, 0.25, curve: Curves.easeOut),
    );

    final rng = math.Random(1207);
    _motes = List.generate(44, (_) => _Mote.random(rng));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final reduceMotion =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduceMotion) {
        _master.duration = const Duration(milliseconds: 900);
      }
      _master.forward();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_done) {
      _done = true;
      widget.onComplete();
    }
  }

  void _skip() {
    if (_done || _master.isCompleted) return;
    _master.stop();
    _master.animateTo(
      1.0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  String _statusFor(double progress) {
    var status = _statusSteps.first.value;
    for (final step in _statusSteps) {
      if (progress >= step.key) {
        status = step.value;
      }
    }
    return status;
  }

  @override
  void dispose() {
    _master.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BoundlessBrand.fieldBottom,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skip,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.0, -0.25),
                  radius: 1.25,
                  colors: [
                    BoundlessBrand.fieldTop,
                    BoundlessBrand.fieldBottom,
                  ],
                ),
              ),
            ),
            AnimatedBuilder(
              animation: Listenable.merge([_ambient, _master]),
              builder: (context, _) {
                return CustomPaint(
                  painter: _ParticleFieldPainter(
                    t: _ambient.value,
                    fadeIn: math.min(1.0, _master.value * 4),
                    motes: _motes,
                  ),
                );
              },
            ),
            SafeArea(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    AnimatedBuilder(
                      animation: _master,
                      builder: (context, _) {
                        final settled = _master.value >= 0.62;
                        return BoundlessLogo(
                          width: 250,
                          progress: _trace.value,
                          tipGlow: !settled,
                          halo: settled
                              ? 0.45 +
                                  0.25 *
                                      math.sin(
                                          math.pi * ((_master.value - 0.62) / 0.38))
                              : 0.30,
                        );
                      },
                    ),
                    const SizedBox(height: 44),
                    FadeTransition(
                      opacity: _wordmarkIn,
                      child: SlideTransition(
                        position: _wordmarkSlide,
                        child: const BoundlessWordmark(size: 27),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: _taglineIn,
                      child: const Text(
                        'UNIVERSAL DOCUMENT ENGINE',
                        style: TextStyle(
                          color: Color(0xD9A78BFA),
                          fontSize: 11,
                          letterSpacing: 4.6,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 72),
                    FadeTransition(
                      opacity: _barIn,
                      child: AnimatedBuilder(
                        animation: _master,
                        builder: (context, _) {
                          return _BootProgress(
                            value: _master.value,
                            status: _statusFor(_master.value),
                          );
                        },
                      ),
                    ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: FadeTransition(
                  opacity: _hintIn,
                  child: const Text(
                    'TAP TO SKIP',
                    style: TextStyle(
                      color: Color(0x59C6CCDE),
                      fontSize: 10,
                      letterSpacing: 3.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status line + slim gradient progress bar.
class _BootProgress extends StatelessWidget {
  final double value;
  final String status;

  const _BootProgress({required this.value, required this.status});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          status,
          style: const TextStyle(
            color: Color(0x80C6CCDE),
            fontSize: 10,
            letterSpacing: 2.8,
          ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          width: 240,
          height: 3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x12FFFFFF),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0).toDouble(),
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BoundlessBrand.violet, BoundlessBrand.blue],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x80A78BFA), blurRadius: 9),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A drifting, twinkling ink mote. All periodic terms use whole cycles
/// per ambient loop so the 8s loop is seamless.
class _Mote {
  final double x;
  final double y;
  final double r;
  final double baseAlpha;
  final double phase;
  final int freq;
  final double driftX;
  final double driftY;
  final double hue;

  _Mote({
    required this.x,
    required this.y,
    required this.r,
    required this.baseAlpha,
    required this.phase,
    required this.freq,
    required this.driftX,
    required this.driftY,
    required this.hue,
  });

  factory _Mote.random(math.Random rng) {
    return _Mote(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      r: 0.7 + rng.nextDouble() * 1.5,
      baseAlpha: 0.10 + rng.nextDouble() * 0.35,
      phase: rng.nextDouble(),
      freq: 1 + rng.nextInt(3),
      driftX: (rng.nextDouble() - 0.5) * 26,
      driftY: (rng.nextDouble() - 0.5) * 18,
      hue: rng.nextDouble(),
    );
  }
}

class _ParticleFieldPainter extends CustomPainter {
  final double t;
  final double fadeIn;
  final List<_Mote> motes;

  _ParticleFieldPainter({
    required this.t,
    required this.fadeIn,
    required this.motes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (fadeIn <= 0) return;
    final paint = Paint();
    for (final mote in motes) {
      final wave = 2 * math.pi * (t * mote.freq + mote.phase);
      final dx = mote.x * size.width + math.sin(wave) * mote.driftX;
      final dy = mote.y * size.height + math.cos(wave) * mote.driftY;
      final twinkle = 0.55 + 0.45 * math.sin(wave * 2);
      final alpha =
          (mote.baseAlpha * twinkle * fadeIn).clamp(0.0, 1.0).toDouble();
      paint.color = Color.lerp(
        BoundlessBrand.violet,
        BoundlessBrand.blue,
        mote.hue,
      )!
          .withAlpha((alpha * 255).round());
      canvas.drawCircle(Offset(dx, dy), mote.r, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticleFieldPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.fadeIn != fadeIn ||
        oldDelegate.motes != motes;
  }
}
