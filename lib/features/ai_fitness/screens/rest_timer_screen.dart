import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../widgets/shared/body_scaffold.dart';

/// Rest Timer Screen — Calm in-session transition screen.
/// Shows between exercises with a countdown timer, completed exercise info,
/// and upcoming exercise preview.
class RestTimerScreen extends StatefulWidget {
  final String programName;
  final int currentExerciseIndex;
  final int totalExercises;
  final String completedExerciseName;
  final String nextExerciseName;
  final String nextExerciseStructure;
  final int restSeconds;
  final VoidCallback? onRestComplete;
  final VoidCallback? onSkipRest;

  const RestTimerScreen({
    super.key,
    required this.programName,
    required this.currentExerciseIndex,
    required this.totalExercises,
    required this.completedExerciseName,
    required this.nextExerciseName,
    required this.nextExerciseStructure,
    this.restSeconds = 20,
    this.onRestComplete,
    this.onSkipRest,
  });

  @override
  State<RestTimerScreen> createState() => _RestTimerScreenState();
}

class _RestTimerScreenState extends State<RestTimerScreen>
    with SingleTickerProviderStateMixin {
  late int _remainingSeconds;
  Timer? _timer;
  late AnimationController _ringController;

  // ─── COLORS ────────────────────────────────────────────────────
  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);
  static const _cardBase = Color(0xFF1C1A1F);
  static const _cardBorder = Color(0xFF2E2A35);

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.restSeconds;

    _ringController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.restSeconds),
    )..forward();

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) widget.onRestComplete?.call();
        });
      } else {
        setState(() => _remainingSeconds--);
      }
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

              // ─── IN-SESSION HEADER ───────────────────────────
              _buildSessionHeader(),

              const Spacer(flex: 1),

              // ─── MAIN TIMER ──────────────────────────────────
              _buildTimerRing(),

              const SizedBox(height: 12),

              // Supportive note
              Text(
                'Breathe and relax',
                style: AppTypography.bodyMedium.copyWith(
                  color: _textSecondary.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),

              const Spacer(flex: 1),

              // ─── COMPLETED CARD ──────────────────────────────
              _buildCompletedCard(),

              const SizedBox(height: BodySpacing.cardGap),

              // ─── UP NEXT CARD ────────────────────────────────
              _buildUpNextCard(),

              const Spacer(flex: 1),

              // ─── SKIP REST ───────────────────────────────────
              GestureDetector(
                onTap: () {
                  _timer?.cancel();
                  widget.onSkipRest?.call();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: BodyColors.surfaceHigh.withOpacity(0.5),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusRound),
                    border: Border.all(color: BodyColors.mutedBorder),
                  ),
                  child: Text(
                    'Skip Rest',
                    style: AppTypography.labelMedium.copyWith(
                      color: _textSecondary.withOpacity(0.6),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ─── SESSION HEADER ───────────────────────────────────────────
  Widget _buildSessionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.programName,
          style: AppTypography.labelMedium.copyWith(
            color: _textSecondary.withOpacity(0.5),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: _textSecondary.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${widget.currentExerciseIndex} / ${widget.totalExercises}',
          style: AppTypography.labelMedium.copyWith(
            color: BodyColors.accentPrimary.withOpacity(0.7),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ─── TIMER RING ───────────────────────────────────────────────
  Widget _buildTimerRing() {
    return AnimatedBuilder(
      animation: _ringController,
      builder: (_, __) {
        final progress = 1.0 - _ringController.value;
        return SizedBox(
          width: 180,
          height: 180,
          child: CustomPaint(
            painter: _TimerRingPainter(progress),
            child: Center(
              child: Text(
                _formattedTime,
                style: AppTypography.displayLarge.copyWith(
                  color: _textPrimary,
                  fontSize: 44,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── COMPLETED CARD ───────────────────────────────────────────
  Widget _buildCompletedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBase,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: BodyColors.success.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded,
                size: 18, color: BodyColors.success.withOpacity(0.7)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completed',
                  style: AppTypography.labelSmall.copyWith(
                    color: BodyColors.success.withOpacity(0.6),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.completedExerciseName,
                  style: AppTypography.titleSmall.copyWith(
                    color: _textPrimary.withOpacity(0.8),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── UP NEXT CARD ─────────────────────────────────────────────
  Widget _buildUpNextCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BodyColors.accentPrimary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: BodyColors.accentPrimary.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: BodyColors.accentPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.arrow_forward_rounded,
                size: 18, color: BodyColors.accentPrimary.withOpacity(0.7)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UP NEXT',
                  style: AppTypography.labelSmall.copyWith(
                    color: BodyColors.accentPrimary.withOpacity(0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.nextExerciseName,
                  style: AppTypography.titleSmall.copyWith(
                    color: _textPrimary.withOpacity(0.85),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            widget.nextExerciseStructure,
            style: AppTypography.labelMedium.copyWith(
              color: _textSecondary.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// TIMER RING PAINTER
// ═══════════════════════════════════════════════════════════════════
class _TimerRingPainter extends CustomPainter {
  final double progress;
  const _TimerRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 4.0;

    // Background ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF2E2A35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress arc
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        Paint()
          ..color = BodyColors.accentPrimary.withOpacity(0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_TimerRingPainter old) => old.progress != progress;
}
