import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../widgets/shared/body_scaffold.dart';

/// Active Exercise Screen — Guided exercise execution for non-AI exercises.
///
/// Shows exercise name, animated timer ring (time-based) or rep counter,
/// simple how-to cues, and a "Done" / "Complete" action.
/// Used by the session orchestrator for all exercises that don't use camera.
class ActiveExerciseScreen extends StatefulWidget {
  final FitnessExercise exercise;
  final int exerciseIndex;
  final int totalExercises;
  final String programName;
  final VoidCallback onExerciseComplete;

  const ActiveExerciseScreen({
    super.key,
    required this.exercise,
    required this.exerciseIndex,
    required this.totalExercises,
    required this.programName,
    required this.onExerciseComplete,
  });

  @override
  State<ActiveExerciseScreen> createState() => _ActiveExerciseScreenState();
}

class _ActiveExerciseScreenState extends State<ActiveExerciseScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ringController;
  Timer? _timer;

  late final bool _isTimeBased;
  late int _totalSeconds;
  late int _remainingSeconds;
  int _repsDone = 0;
  late int _targetReps;
  bool _isCompleted = false;

  // ─── COLORS ────────────────────────────────────────────────────
  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);

  @override
  void initState() {
    super.initState();
    _parseExerciseDuration();

    _ringController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _isTimeBased ? _totalSeconds : 120),
    );

    // Auto-start after a short delay
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _startExercise();
    });
  }

  void _parseExerciseDuration() {
    final label = widget.exercise.durationLabel.toLowerCase().trim();

    // "60 sn", "45 sn", "30 sn" → time-based
    if (label.contains('sn') || label.contains('sec')) {
      _isTimeBased = true;
      _totalSeconds = int.tryParse(label.replaceAll(RegExp(r'[^0-9]'), '')) ?? 30;
      _remainingSeconds = _totalSeconds;
      _targetReps = 0;
    }
    // "10 tekrar", "12 tekrar", "10 reps" → rep-based
    else if (label.contains('tekrar') || label.contains('rep')) {
      _isTimeBased = false;
      _targetReps = int.tryParse(label.replaceAll(RegExp(r'[^0-9]'), '')) ?? 10;
      _totalSeconds = 0;
      _remainingSeconds = 0;
    }
    // "60 sn" format or fallback
    else {
      final num = int.tryParse(label.replaceAll(RegExp(r'[^0-9]'), ''));
      if (num != null && num >= 20) {
        _isTimeBased = true;
        _totalSeconds = num;
        _remainingSeconds = num;
        _targetReps = 0;
      } else {
        _isTimeBased = false;
        _targetReps = num ?? 10;
        _totalSeconds = 0;
        _remainingSeconds = 0;
      }
    }
  }

  void _startExercise() {
    if (_isTimeBased) {
      _ringController.forward();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_remainingSeconds <= 1) {
          t.cancel();
          _completeExercise();
        } else {
          setState(() => _remainingSeconds--);
        }
      });
    }
    // Rep-based: user taps to count reps, no auto-timer
  }

  void _addRep() {
    if (_isCompleted) return;
    setState(() {
      _repsDone++;
      if (_repsDone >= _targetReps) {
        _completeExercise();
      }
    });
  }

  void _completeExercise() {
    _timer?.cancel();
    setState(() {
      _isCompleted = true;
    });

    // Brief celebration delay then callback
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) widget.onExerciseComplete();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ringController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return BodyScaffold(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ─── SESSION HEADER ─────────────────────────────
              _buildSessionHeader(),

              const Spacer(flex: 2),

              // ─── MAIN VISUAL ────────────────────────────────
              if (_isTimeBased) _buildTimerRing() else _buildRepCounter(),

              const SizedBox(height: 16),

              // ─── EXERCISE NAME + CUE ────────────────────────
              Text(
                widget.exercise.name,
                style: AppTypography.headlineLarge.copyWith(
                  color: _textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _getSimpleCue(),
                style: AppTypography.bodyMedium.copyWith(
                  color: _textSecondary.withValues(alpha: 0.5),
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 2),

              // ─── MUSCLE GROUP CHIP ──────────────────────────
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: BodyColors.surfaceOverlay.withValues(alpha: 0.5),
                  borderRadius:
                      BorderRadius.circular(AppSpacing.radiusRound),
                  border: Border.all(color: BodyColors.mutedBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fitness_center_rounded,
                        size: 14,
                        color: _textSecondary.withValues(alpha: 0.4)),
                    const SizedBox(width: 6),
                    Text(
                      widget.exercise.muscleGroup,
                      style: AppTypography.labelSmall.copyWith(
                        color: _textSecondary.withValues(alpha: 0.55),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              // ─── ACTION BUTTON ──────────────────────────────
              if (!_isTimeBased && !_isCompleted) ...[
                // Rep-based: tap to count
                GestureDetector(
                  onTap: _addRep,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: BodyGradients.primaryButton,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: BodyColors.accentShadow,
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: _textPrimary, size: 36),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap for each rep',
                  style: AppTypography.labelSmall.copyWith(
                    color: _textSecondary.withValues(alpha: 0.35),
                    fontSize: 11,
                  ),
                ),
              ] else if (_isCompleted) ...[
                Icon(Icons.check_circle_rounded,
                    size: 48,
                    color: BodyColors.accentPrimary.withValues(alpha: 0.7)),
                const SizedBox(height: 8),
                Text(
                  'Done!',
                  style: AppTypography.titleSmall.copyWith(
                    color: BodyColors.accentPrimary.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ] else ...[
                // Time-based: manual skip
                GestureDetector(
                  onTap: _completeExercise,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: BodyColors.surfaceHigh.withValues(alpha: 0.5),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusRound),
                      border: Border.all(color: BodyColors.mutedBorder),
                    ),
                    child: Text(
                      'Complete Early',
                      style: AppTypography.labelMedium.copyWith(
                        color: _textSecondary.withValues(alpha: 0.6),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ─── SESSION HEADER ──────────────────────────────────────────
  Widget _buildSessionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.programName,
              style: AppTypography.labelMedium.copyWith(
                color: _textSecondary.withValues(alpha: 0.5),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Exercise ${widget.exerciseIndex + 1} of ${widget.totalExercises}',
              style: AppTypography.labelSmall.copyWith(
                color: _textSecondary.withValues(alpha: 0.35),
                fontSize: 11,
              ),
            ),
          ],
        ),
        // Progress dots
        Row(
          children: List.generate(widget.totalExercises, (i) {
            final isActive = i == widget.exerciseIndex;
            final isDone = i < widget.exerciseIndex;
            return Container(
              width: isActive ? 18 : 6,
              height: 6,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                color: isDone
                    ? BodyColors.accentPrimary.withValues(alpha: 0.6)
                    : isActive
                        ? BodyColors.accentPrimary
                        : BodyColors.surfaceHigh,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ─── TIMER RING (time-based) ─────────────────────────────────
  Widget _buildTimerRing() {
    return SizedBox(
      width: 200,
      height: 200,
      child: AnimatedBuilder(
        animation: _ringController,
        builder: (_, __) => CustomPaint(
          painter: _ExerciseRingPainter(
            progress: _ringController.value,
            color: BodyColors.accentPrimary,
          ),
          child: Center(
            child: Text(
              _formattedTime,
              style: AppTypography.displayLarge.copyWith(
                color: _textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 42,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── REP COUNTER (rep-based) ─────────────────────────────────
  Widget _buildRepCounter() {
    final progress = _targetReps > 0 ? _repsDone / _targetReps : 0.0;
    return SizedBox(
      width: 200,
      height: 200,
      child: CustomPaint(
        painter: _ExerciseRingPainter(
          progress: progress,
          color: BodyColors.accentPrimary,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_repsDone',
                style: AppTypography.displayLarge.copyWith(
                  color: _textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 52,
                ),
              ),
              Text(
                '/ $_targetReps',
                style: AppTypography.bodyMedium.copyWith(
                  color: _textSecondary.withValues(alpha: 0.45),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── SIMPLE CUE TEXT ─────────────────────────────────────────
  String _getSimpleCue() {
    switch (widget.exercise.id) {
      case 'chin_tuck':
        return 'Pull your chin straight back.\nHold 3 seconds, release slowly.';
      case 'wall_angels':
        return 'Stand flat against a wall.\nSlide arms up and down slowly.';
      case 'thoracic_extension':
        return 'Hands behind head, lean back gently.\nFeel your upper back open.';
      case 'cat_cow':
        return 'On all fours — arch up, then dip down.\nMove with your breath.';
      case 'bird_dog':
        return 'Extend opposite arm and leg.\nKeep your core tight and stable.';
      case 'march_in_place':
        return 'Lift knees high, swing arms.\nKeep a steady, comfortable pace.';
      case 'glute_bridge':
        return 'Lie on your back, push hips up.\nSqueeze your glutes at the top.';
      case 'kneeling_plank':
        return 'Knees on the ground, arms straight.\nKeep your body in a straight line.';
      case 'sit_to_stand':
        return 'Sit back slowly, stand up strong.\nPush through your heels.';
      case 'wall_push_up':
        return 'Hands on wall, shoulder width apart.\nLower slowly, push back.';
      default:
        return 'Follow the movement at your own pace.\nFocus on control and form.';
    }
  }
}

// ═══════════════════════════════════════════════════════════════════
// RING PAINTER
// ═══════════════════════════════════════════════════════════════════

class _ExerciseRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _ExerciseRingPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;

    // Background ring
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ExerciseRingPainter old) =>
      old.progress != progress || old.color != color;
}
