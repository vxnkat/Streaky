import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streak/app/theme/app_tokens.dart';
import 'package:streak/core/widgets/streaky_logo.dart';
import 'package:streak/features/habits/data/habit.dart';
import 'package:streak/features/settings/state/settings_controller.dart';

/// XP, level and rank worked out from the habits you have already checked.
/// Every completed check-in is worth [perCheck] XP.
class HunterStats {
  const HunterStats({
    required this.xp,
    required this.level,
    required this.floorXp,
    required this.nextXp,
    required this.bestStreak,
  });

  static const perCheck = 10;
  static const _scale = 40;

  final int xp;
  final int level;
  final int floorXp;
  final int nextXp;
  final int bestStreak;

  double get progress =>
      ((xp - floorXp) / math.max(1, nextXp - floorXp)).clamp(0.0, 1.0).toDouble();

  String get rank => level >= 40
      ? 'S'
      : level >= 25
          ? 'A'
          : level >= 15
              ? 'B'
              : level >= 10
                  ? 'C'
                  : level >= 5
                      ? 'D'
                      : 'E';

  static String? _sig;
  static HunterStats? _cached;

  /// Cheap to call on every rebuild: the result is reused until the number of
  /// habits, completions or today's done count changes.
  static HunterStats of(Iterable<Habit> habits, {int salt = 0}) {
    var count = 0;
    var total = 0;
    for (final habit in habits) {
      count++;
      total += habit.completions.length;
    }
    final sig = '$count:$total:$salt';
    final hit = _cached;
    if (hit != null && sig == _sig) return hit;

    var xp = 0;
    var best = 0;
    for (final habit in habits) {
      for (final entry in habit.completions.values) {
        final day = entry.day;
        if (day != null && habit.isCompletedOn(day)) xp += perCheck;
      }
      if (!habit.isArchived) best = math.max(best, habit.currentStreak);
    }
    final level = 1 + math.sqrt(xp / _scale).floor();
    final result = HunterStats(
      xp: xp,
      level: level,
      floorXp: _scale * (level - 1) * (level - 1),
      nextXp: _scale * level * level,
      bestStreak: best,
    );
    _sig = sig;
    _cached = result;
    return result;
  }
}

class HunterCard extends StatelessWidget {
  const HunterCard({
    super.key,
    required this.habits,
    required this.done,
    required this.total,
  });

  final List<Habit> habits;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final muted = context.tokens.muted;
    final settings = context.watch<SettingsController>();
    final stats = HunterStats.of(habits, salt: done);
    final name = settings.profileName.trim().isEmpty
        ? 'Hunter'
        : settings.profileName.trim();
    final ratio = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0).toDouble();

    final card = Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              scheme.primary.withValues(alpha: 0.26),
              scheme.surfaceContainerHigh,
            ),
            scheme.surfaceContainer,
          ],
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.16),
            blurRadius: 26,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(photo: settings.profilePhoto, color: scheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TODAY',
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Pill(text: 'RANK ${stats.rank}', color: scheme.primary),
                        _Pill(text: 'LV ${stats.level}', color: scheme.primary),
                        if (stats.bestStreak > 0)
                          _Pill(
                            text: '${stats.bestStreak}d STREAK',
                            color: scheme.primary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 60,
                height: 60,
                child: CustomPaint(
                  painter: _GoalRing(
                    ratio: ratio,
                    color: scheme.primary,
                    track: scheme.surfaceContainerHighest,
                  ),
                  child: Center(
                    child: Text(
                      '$done/$total',
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _XpBar(
            progress: stats.progress,
            color: scheme.primary,
            track: scheme.surfaceContainerHighest,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${stats.xp - stats.floorXp} XP',
                style: TextStyle(
                  color: muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${stats.nextXp - stats.floorXp} XP to level ${stats.level + 1}',
                style: TextStyle(
                  color: muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Level up right now.',
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        card,
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.photo, required this.color});

  final String photo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photo.isNotEmpty && File(photo).existsSync();
    return Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.9), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipOval(
        child: hasPhoto
            ? Image.file(File(photo), fit: BoxFit.cover)
            : ColoredBox(
                color: color.withValues(alpha: 0.16),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: StreakyLogo(size: 36),
                ),
              ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.32)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      );
}

class _XpBar extends StatelessWidget {
  const _XpBar({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: track),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: value.clamp(0.02, 1.0).toDouble(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.lerp(color, Colors.white, 0.35)!,
                            color,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.7),
                            blurRadius: 10,
                          ),
                        ],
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

class _GoalRing extends CustomPainter {
  _GoalRing({required this.ratio, required this.color, required this.track});

  final double ratio;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = rect.deflate(4);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(inset, 0, 2 * math.pi, false, base..color = track);
    if (ratio <= 0) return;
    canvas.drawArc(
      inset,
      -math.pi / 2,
      2 * math.pi * ratio,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_GoalRing old) =>
      old.ratio != ratio || old.color != color || old.track != track;
}
