import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../providers/fitness_progress_provider.dart';
import '../widgets/shared/body_scaffold.dart';
import 'active_exercise_screen.dart';
import 'rest_timer_screen.dart';
import 'ai_workout_summary_screen.dart';

/// Program Session Screen — The session orchestrator.
///
/// Manages the full workout flow:
///   Countdown → Exercise 1 → Rest → Exercise 2 → Rest → ... → Summary
///
/// This is the screen that "Start Program" navigates to.
/// It does NOT render exercises itself; it pushes child screens
/// and uses callbacks to advance through the program.
class ProgramSessionScreen extends StatefulWidget {
  final FitnessProgram program;

  const ProgramSessionScreen({
    super.key,
    required this.program,
  });

  @override
  State<ProgramSessionScreen> createState() => _ProgramSessionScreenState();
}

enum _SessionPhase { countdown, exercise, rest, completed }

class _ProgramSessionScreenState extends State<ProgramSessionScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  _SessionPhase _phase = _SessionPhase.countdown;
  int _countdownValue = 3;
  Timer? _countdownTimer;
  final Stopwatch _sessionStopwatch = Stopwatch();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  // ─── COLORS ────────────────────────────────────────────────────
  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    _sessionStopwatch.start();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _fadeController.dispose();
    _sessionStopwatch.stop();
    super.dispose();
  }

  // ─── COUNTDOWN ──────────────────────────────────────────────────
  void _startCountdown() {
    setState(() {
      _phase = _SessionPhase.countdown;
      _countdownValue = 3;
    });
    _fadeController.forward(from: 0);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdownValue <= 1) {
        t.cancel();
        _startCurrentExercise();
      } else {
        setState(() => _countdownValue--);
      }
    });
  }

  // ─── START EXERCISE ─────────────────────────────────────────────
  void _startCurrentExercise() {
    if (!mounted) return;
    setState(() => _phase = _SessionPhase.exercise);

    final exercise = widget.program.exercises[_currentIndex];

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ActiveExerciseScreen(
          exercise: exercise,
          exerciseIndex: _currentIndex,
          totalExercises: widget.program.exerciseCount,
          programName: widget.program.name,
          onExerciseComplete: _onExerciseComplete,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  int _estimateDurationMinutes(String label) {
    final digits = RegExp(r'\d+').firstMatch(label)?.group(0);
    final parsed = int.tryParse(digits ?? '');
    if (parsed == null || parsed <= 0) return 1;
    return parsed;
  }

  // ─── EXERCISE COMPLETED ─────────────────────────────────────────
  void _onExerciseComplete() {
    if (!mounted) return;
    // Pop the active exercise screen
    Navigator.pop(context);

    final isLast = _currentIndex >= widget.program.exerciseCount - 1;

    if (isLast) {
      _finishSession();
    } else {
      _showRestTimer();
    }
  }

  // ─── REST TIMER ─────────────────────────────────────────────────
  void _showRestTimer() {
    if (!mounted) return;
    setState(() => _phase = _SessionPhase.rest);

    final completedExercise = widget.program.exercises[_currentIndex];
    final nextExercise = widget.program.exercises[_currentIndex + 1];

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => RestTimerScreen(
          programName: widget.program.name,
          currentExerciseIndex: _currentIndex + 1,
          totalExercises: widget.program.exerciseCount,
          completedExerciseName: completedExercise.name,
          nextExerciseName: nextExercise.name,
          nextExerciseStructure: nextExercise.durationLabel,
          restSeconds: 20,
          onRestComplete: _onRestComplete,
          onSkipRest: _onRestComplete,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  // ─── REST COMPLETE → NEXT EXERCISE ──────────────────────────────
  void _onRestComplete() {
    if (!mounted) return;
    Navigator.pop(context); // pop rest timer

    setState(() => _currentIndex++);
    _startCountdown(); // countdown before next exercise
  }

  // ─── SESSION FINISHED ───────────────────────────────────────────
  void _finishSession() {
    _sessionStopwatch.stop();
    setState(() => _phase = _SessionPhase.completed);

    final elapsed = _sessionStopwatch.elapsed;
    final durationLabel = elapsed.inMinutes > 0
        ? '${elapsed.inMinutes} min ${elapsed.inSeconds % 60}s'
        : '${elapsed.inSeconds}s';

    final estimatedMinutes = elapsed.inMinutes > 0
        ? elapsed.inMinutes
        : _estimateDurationMinutes(widget.program.totalDuration);

    context.read<FitnessProgressProvider>().recordProgramSession(
          program: widget.program,
          durationMinutes: estimatedMinutes,
        );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AIWorkoutSummaryScreen(
          program: widget.program,
          completedCount: widget.program.exerciseCount,
          durationLabel: durationLabel,
        ),
      ),
    );
  }

  // ─── BUILD ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // This screen is only visible during countdown phase.
    // During exercise/rest phases, child screens are pushed on top.
    return BodyScaffold(
      child: SafeArea(
        child: _phase == _SessionPhase.countdown
            ? _buildCountdownView()
            : _buildWaitingView(),
      ),
    );
  }

  Widget _buildCountdownView() {
    final exercise = widget.program.exercises[_currentIndex];
    return FadeTransition(
      opacity: _fadeAnim,
      child: Column(
        children: [
          const SizedBox(height: 24),

          // Session progress
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.program.name,
                  style: AppTypography.labelMedium.copyWith(
                    color: _textSecondary.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${_currentIndex + 1} / ${widget.program.exerciseCount}',
                  style: AppTypography.labelSmall.copyWith(
                    color: _textSecondary.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal, vertical: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: _currentIndex / widget.program.exerciseCount,
                backgroundColor: BodyColors.surfaceHigh,
                valueColor: AlwaysStoppedAnimation<Color>(
                    BodyColors.accentPrimary.withValues(alpha: 0.6)),
                minHeight: 3,
              ),
            ),
          ),

          const Spacer(flex: 2),

          // "Get ready" label
          Text(
            'GET READY',
            style: AppTypography.labelSmall.copyWith(
              color: BodyColors.accentPrimary.withValues(alpha: 0.5),
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),

          // Big countdown number
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Text(
              '$_countdownValue',
              key: ValueKey(_countdownValue),
              style: AppTypography.displayLarge.copyWith(
                color: _textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 96,
                height: 1,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Upcoming exercise info
          Text(
            exercise.icon,
            style: const TextStyle(fontSize: 40),
          ),
          const SizedBox(height: 12),
          Text(
            exercise.name,
            style: AppTypography.headlineLarge.copyWith(
              color: _textPrimary.withValues(alpha: 0.9),
              fontWeight: FontWeight.w700,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            exercise.durationLabel,
            style: AppTypography.bodyMedium.copyWith(
              color: _textSecondary.withValues(alpha: 0.45),
              fontSize: 14,
            ),
          ),

          const Spacer(flex: 3),

          // Cancel session
          GestureDetector(
            onTap: () => _showCancelDialog(),
            child: Text(
              'Cancel Session',
              style: AppTypography.labelMedium.copyWith(
                color: _textSecondary.withValues(alpha: 0.3),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildWaitingView() {
    // Shown briefly while navigating to exercise/rest screens
    return const Center(
      child: CircularProgressIndicator(
        color: BodyColors.accentPrimary,
        strokeWidth: 2,
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1A1F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        ),
        title: Text(
          'End session?',
          style: AppTypography.titleSmall.copyWith(
            color: _textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Your progress for this session will not be saved.',
          style: AppTypography.bodySmall.copyWith(
            color: _textSecondary.withValues(alpha: 0.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Continue',
              style: TextStyle(color: BodyColors.accentPrimary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // close dialog
              Navigator.pop(context); // close session
            },
            child: Text(
              'End',
              style: TextStyle(
                  color: BodyColors.error.withValues(alpha: 0.8)),
            ),
          ),
        ],
      ),
    );
  }
}
