import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:streak/app/theme/app_palette.dart';
import 'package:streak/core/widgets/streaky_logo.dart';
import 'package:streak/services/notification_service.dart';
import 'package:streak/services/ui_sounds.dart';

/// Streaky's opening animation. It plays once per launch on top of the normal
/// start screen, then fades away to reveal it, so the app opens exactly where
/// it always did (onboarding the first time, the home screen afterwards).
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
    duration: const Duration(milliseconds: 3400),
  );

  bool _done = SplashGate._played;

  @override
  void initState() {
    super.initState();
    if (_done) return;
    SplashGate._played = true;
    UiSounds.play(UiSound.boot, volume: 0.8);
    _controller.forward().whenComplete(_finish);
  }

  void _finish() {
    if (!mounted) return;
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
                builder: (context, _) => _SplashFrame(t: _controller.value),
              ),
            ),
        ],
      );
}

class _SplashFrame extends StatelessWidget {
  const _SplashFrame({required this.t});

  final double t;

  double _seg(double a, double b, [Curve curve = Curves.easeOutCubic]) =>
      Interval(a, b, curve: curve).transform(t);

  @override
  Widget build(BuildContext context) {
    final ring = _seg(0.04, 0.42, Curves.easeInOutCubic);
    final flame = _seg(0.14, 0.52, Curves.easeOutBack);
    final glow = _seg(0.20, 0.60);
    final title = _seg(0.50, 0.72);
    final sub = _seg(0.62, 0.84);
    final fade = _seg(0.90, 1.0, Curves.easeIn);
    final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 6);

    final screen = MediaQuery.sizeOf(context);
    final logo = math.min(screen.width, screen.height) * 0.34;
    final stage = logo * 1.55;

    return Opacity(
      opacity: 1 - fade,
      child: Material(
        color: AppPalette.ink,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 0.85,
                  colors: [
                    Color.lerp(AppPalette.ink, const Color(0xFF2E1259), glow)!,
                    AppPalette.ink,
                  ],
                ),
              ),
            ),
            CustomPaint(painter: _EmberPainter(t)),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: stage,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size.square(stage),
                          painter: _RingPainter(progress: ring, pulse: pulse),
                        ),
                        Transform.scale(
                          scale: 0.55 + 0.45 * flame,
                          child: Opacity(
                            opacity: flame.clamp(0.0, 1.0).toDouble(),
                            child: StreakyLogo(size: logo),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Opacity(
                    opacity: title,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - title)),
                      child: const Text(
                        'STREAKY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 9,
                          shadows: [
                            Shadow(color: Color(0xFFB44CFF), blurRadius: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Opacity(
                    opacity: sub,
                    child: const Text(
                      'LEVEL UP YOUR HABITS',
                      style: TextStyle(
                        color: Color(0xFFC77DFF),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.pulse});

  final double progress;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFC77DFF).withValues(alpha: 0.12),
    );

    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFB44CFF).withValues(alpha: 0.35 + 0.2 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFD9A3FF),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.pulse != pulse;
}

class _EmberPainter extends CustomPainter {
  _EmberPainter(this.t);

  final double t;

  static const _count = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      final seed = (i * 0.6180339887) % 1.0;
      final start = 0.1 + 0.5 * ((i * 0.37) % 1.0);
      final life = (t - start) / 0.5;
      if (life <= 0 || life >= 1) continue;
      final x = size.width * (0.15 + 0.7 * seed) +
          math.sin((life + seed) * 6) * 14;
      final y = size.height * (0.78 - 0.55 * life);
      final alpha = (math.sin(life * math.pi) * 0.7).clamp(0.0, 1.0).toDouble();
      paint.color = const Color(0xFFC77DFF).withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), 1.2 + 2.2 * ((i * 0.53) % 1.0), paint);
    }
  }

  @override
  bool shouldRepaint(_EmberPainter old) => old.t != t;
}
