import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:streak/core/widgets/streaky_logo.dart';
import 'package:streak/core/widgets/streaky_signature.dart';
import 'package:streak/services/notification_service.dart';
import 'package:streak/services/ui_sounds.dart';

const _ink = Color(0xFF04070D);

/// Opening animation: the word "Streaky" is signed in cursive, then the screen
/// fades into the normal start screen. Tap to skip. It plays once per launch.
///
/// Kept deliberately light so the app opens smoothly: no blur filters, the
/// logo is cached as a layer, and only the signature is repainted per frame.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  static bool _played = false;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool _done = SplashGate._played;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    if (_done) return;
    SplashGate._played = true;
    // Let the first frame draw before touching the audio engine.
    Future<void>.delayed(
      const Duration(milliseconds: 250),
      () => UiSounds.play(UiSound.boot, volume: 0.7),
    );
    _controller.forward().whenComplete(_finish);
  }

  void _skip() {
    if (_controller.value < 0.9) {
      _controller.animateTo(1, duration: const Duration(milliseconds: 220));
    }
  }

  void _finish() {
    if (!mounted || _finished) return;
    _finished = true;
    setState(() => _done = true);
    // The 8 AM alarm needs notification permission; ask once the intro is over.
    unawaited(NotificationService().ensureDailyAlarm(askPermission: true));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (!_done)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _skip,
                  child: _SplashFrame(animation: _controller),
                ),
                builder: (context, child) {
                  final fade = Interval(0.92, 1.0, curve: Curves.easeIn)
                      .transform(_controller.value);
                  return Opacity(opacity: 1 - fade, child: child);
                },
              ),
            ),
        ],
      );
}

class _SplashFrame extends StatelessWidget {
  const _SplashFrame({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final signWidth = math.min(screen.width * 0.86, 520.0);
    final signHeight = signWidth * 0.43;
    final logo = math.min(screen.width * 0.2, 96.0);

    return Material(
      color: _ink,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Static background: painted once, never repainted.
          const RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.7, -0.8),
                  radius: 1.25,
                  colors: [Color(0xFF12234A), _ink],
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo: cached layer, only its opacity/scale change.
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: animation,
                    child: StreakyLogo(size: logo),
                    builder: (context, child) {
                      final t = Interval(0.0, 0.3, curve: Curves.easeOutBack)
                          .transform(animation.value);
                      return Opacity(
                        opacity: t.clamp(0.0, 1.0).toDouble(),
                        child: Transform.scale(
                          scale: 0.6 + 0.4 * t,
                          child: child,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: signWidth,
                  height: signHeight,
                  child: RepaintBoundary(
                    child: _Signature(animation: animation),
                  ),
                ),
                const SizedBox(height: 14),
                AnimatedBuilder(
                  animation: animation,
                  builder: (context, _) {
                    final t = Interval(0.74, 0.9, curve: Curves.easeOut)
                        .transform(animation.value);
                    return Opacity(
                      opacity: t,
                      child: const Text(
                        'LEVEL UP YOUR HABITS',
                        style: TextStyle(
                          color: Color(0xFF8FB0FF),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Signature extends StatefulWidget {
  const _Signature({required this.animation});

  final Animation<double> animation;

  @override
  State<_Signature> createState() => _SignatureState();
}

class _SignatureState extends State<_Signature> {
  List<ui.PathMetric>? _metrics;
  Size? _size;
  double _total = 0;

  void _prepare(Size size) {
    if (_size == size) return;
    _size = size;
    final list = StreakySignature.build(size).computeMetrics().toList();
    _metrics = list;
    _total = list.fold<double>(0, (sum, m) => sum + m.length);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          _prepare(box.biggest);
          return CustomPaint(
            size: box.biggest,
            painter: _SignaturePainter(
              animation: widget.animation,
              metrics: _metrics!,
              total: _total,
            ),
          );
        },
      );
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter({
    required this.animation,
    required this.metrics,
    required this.total,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<ui.PathMetric> metrics;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Interval(0.12, 0.8, curve: Curves.easeInOutCubic)
        .transform(animation.value);
    var remaining = total * t;
    if (remaining <= 0) return;

    final shader = const LinearGradient(
      colors: [Color(0xFF8FB0FF), Color(0xFFFFFFFF), Color(0xFFC77DFF)],
    ).createShader(Offset.zero & size);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.026
      ..color = const Color(0xFF4F7CFF).withValues(alpha: 0.22);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.0085
      ..shader = shader;

    Offset? tip;
    for (final metric in metrics) {
      if (remaining <= 0) break;
      final len = math.min(remaining, metric.length);
      final part = metric.extractPath(0, len);
      canvas.drawPath(part, glow);
      canvas.drawPath(part, line);
      tip = metric.getTangentForOffset(len)?.position;
      remaining -= metric.length;
    }

    if (tip != null && t < 1) {
      canvas.drawCircle(
        tip,
        size.width * 0.011,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter old) =>
      old.metrics != metrics || old.total != total;
}
