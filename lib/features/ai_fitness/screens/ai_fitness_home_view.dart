import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../data/fitness_content.dart';
import '../models/fitness_exercise.dart';
import '../providers/fitness_progress_provider.dart';
import '../providers/user_goal_provider.dart';
import '../widgets/shared/body_scaffold.dart';
import 'fitness_onboarding_screen.dart';
import 'ai_program_detail_screen.dart';
import 'form_check_entry_screen.dart';

bool _globalIsOnboardingOpen = false;

/// Beden Modu — Ana Sayfa (Lovable.dev Glassmorphism Tasarımı)
class AIFitnessHomeView extends StatefulWidget {
  const AIFitnessHomeView({super.key});

  @override
  State<AIFitnessHomeView> createState() => _AIFitnessHomeViewState();
}

class _AIFitnessHomeViewState extends State<AIFitnessHomeView>
    with SingleTickerProviderStateMixin {
  int _selectedFilterIndex = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<_FilterChip> _filters = const [
    _FilterChip(label: 'Tümü', icon: Icons.grid_view_outlined),
    _FilterChip(label: '5 dk', icon: Icons.timer_outlined),
    _FilterChip(label: '10 dk', icon: Icons.timer_outlined),
    _FilterChip(label: 'Mobilite', icon: Icons.accessibility_new_outlined),
    _FilterChip(label: 'Postür', icon: Icons.self_improvement_outlined),
    _FilterChip(label: 'Güç', icon: Icons.fitness_center_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = context.read<UserGoalProvider>();
        provider.load().then((_) {
          if (mounted && !provider.onboardingDone) {
            _openOnboardingModal();
          }
        });
      }
    });
  }

  void _openOnboardingModal() {
    if (_globalIsOnboardingOpen) return;
    _globalIsOnboardingOpen = true;

    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FitnessOnboardingScreen(
          onComplete: () {}, 
        ),
      ),
    ).then((_) {
      if (mounted) {
        _globalIsOnboardingOpen = false;
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserGoalProvider, FitnessProgressProvider>(
      builder: (context, goalProvider, progressProvider, _) {
        if (!goalProvider.isLoaded || !progressProvider.isLoaded) {
          return const Center(
            child: CircularProgressIndicator(color: BodyColors.accentPrimary),
          );
        }

        if (!goalProvider.onboardingDone) {
          // If the modal was dismissed but onboarding isn't done, show a fallback.
          return BodyScaffold(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: BodyColors.textSecondary.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          size: 48,
                          color: BodyColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Profil Bekleniyor',
                        textAlign: TextAlign.center,
                        style: AppTypography.displayMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _openOnboardingModal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BodyColors.accentPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Kurulumu Tamamla',
                            style: AppTypography.labelLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final hour = DateTime.now().hour;
        final todayProgram = FitnessContent.getPersonalizedRecommendation(
          goal: goalProvider.goal,
          level: goalProvider.fitnessLevel,
          limitation: goalProvider.limitation,
          durationMinutes: goalProvider.durationMinutes,
        );
        final continueProgram = progressProvider.activeProgram;
        final recommended = FitnessContent.getRecommendedList(
          goalProvider.goal,
          limit: 4,
          preferredLevel: goalProvider.fitnessLevel,
          limitation: goalProvider.limitation,
          preferredDuration: goalProvider.durationMinutes,
        );

        return BodyScaffold(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.topSafe(context) + 8),
                ),

                // ─── GREETING ────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _GreetingSection(hour: hour),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ─── HERO CARD (öne çıkan antrenman) ─────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _HeroWorkoutCard(
                      program: todayProgram,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AIProgramDetailScreen(program: todayProgram),
                        ),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // ─── CONTINUE PROGRAM (aktif program varsa) ──────────
                if (continueProgram != null) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageHorizontal),
                      child: _ActiveProgramCard(
                        program: continueProgram,
                        completed: progressProvider
                            .getCompletedSessions(continueProgram.id),
                        total: progressProvider.getTotalSessions(
                          continueProgram.id,
                          fallback: continueProgram.weekCount > 0
                              ? continueProgram.weekCount
                              : 1,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AIProgramDetailScreen(program: continueProgram),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],

                // ─── FILTER CHIPS ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: _FilterChipsRow(
                    filters: _filters,
                    selectedIndex: _selectedFilterIndex,
                    onSelected: (i) => setState(() => _selectedFilterIndex = i),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ─── SECTION: FOR YOU ─────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _SectionHeader(
                      label: 'SENİN İÇİN ÖNERİLEN',
                      accentColor: const Color(0xFFFBBF24),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),
                SliverToBoxAdapter(
                  child: _HorizontalProgramRow(
                    programs: recommended,
                    onTap: (p) => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AIProgramDetailScreen(program: p)),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ─── AI FORM CHECK BANNER ─────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _AIFormCheckCard(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const FormCheckEntryScreen()),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ─── WEEKLY STATS ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _SectionHeader(
                      label: 'BU HAFTA',
                      accentColor: BodyColors.accentPrimary,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _WeeklyStatsRow(
                      workouts: progressProvider.weeklyWorkouts,
                      minutes: progressProvider.weeklyMinutes,
                      streak: progressProvider.streakDays,
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: SizedBox(
                      height: AppSpacing.bottomSafe(context) + 32),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GREETING SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _GreetingSection extends StatelessWidget {
  final int hour;
  const _GreetingSection({required this.hour});

  String get _greeting {
    if (hour < 12) return 'Günaydın 👋';
    if (hour < 18) return 'İyi günler 👋';
    return 'İyi akşamlar 👋';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greeting,
          style: AppTypography.displayMedium.copyWith(
            color: const Color(0xFFF2F2F7),
            fontWeight: FontWeight.w700,
            fontSize: 28,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          'Sana özel programlarla hareket et, nefes al, dengeni bul. Bugün senin günün.',
          style: AppTypography.bodyMedium.copyWith(
            color: BodyColors.accentPrimary.withOpacity(0.9),
            fontWeight: FontWeight.w500,
            fontSize: 14,
            height: 1.4,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// HERO WORKOUT CARD
// ─────────────────────────────────────────────────────────────────────────────

class _HeroWorkoutCard extends StatelessWidget {
  final FitnessProgram program;
  final VoidCallback onTap;

  const _HeroWorkoutCard({required this.program, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            image: program.imageUrl != null
                ? DecorationImage(
                    image: AssetImage(program.imageUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
            gradient: program.imageUrl == null
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      BodyColors.accentPrimary.withValues(alpha: 0.18),
                      const Color(0xFF00C9A7).withValues(alpha: 0.06),
                      BodyColors.surface.withValues(alpha: 0.8),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  )
                : null,
            border: Border.all(
              color: BodyColors.accentPrimary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Container(
            decoration: program.imageUrl != null
                ? BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.9),
                      ],
                      stops: const [0.3, 1.0],
                    ),
                  )
                : null,
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: BodyColors.accentPrimary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: BodyColors.accentPrimary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flash_on_rounded,
                        color: BodyColors.accentPrimary,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'SANA ÖZEL SEÇİLDİ',
                        style: AppTypography.labelSmall.copyWith(
                          color: BodyColors.accentPrimary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  program.name,
                  style: AppTypography.headlineLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    fontSize: 22,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.timer_outlined, color: Colors.white.withValues(alpha: 0.8), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      program.totalDuration,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Icon(Icons.fitness_center_outlined, color: Colors.white.withValues(alpha: 0.8), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      program.difficulty.name,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    // Start icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: BodyColors.accentPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ACTIVE PROGRAM CARD (Progress tracking)
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveProgramCard extends StatelessWidget {
  final FitnessProgram program;
  final int completed;
  final int total;
  final VoidCallback onTap;

  const _ActiveProgramCard({
    required this.program,
    required this.completed,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              image: program.imageUrl != null
                  ? DecorationImage(
                      image: AssetImage(program.imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: program.imageUrl == null ? Colors.white.withValues(alpha: 0.04) : null,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: program.imageUrl != null
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          BodyColors.surface.withValues(alpha: 0.95),
                          BodyColors.surface.withValues(alpha: 0.6),
                        ],
                      ),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AKTİF PROGRAMIN',
                          style: AppTypography.labelSmall.copyWith(
                            color: const Color(0xFFFBBF24).withValues(alpha: 0.8),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          program.name,
                          style: AppTypography.titleLarge.copyWith(
                            color: BodyColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    // Resume button
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00C9A7), Color(0xFF009E84)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: BodyColors.accentPrimary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'Devam Et',
                        style: AppTypography.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Progress info
                Row(
                  children: [
                    Text(
                      '$completed / $total oturum tamamlandı',
                      style: AppTypography.bodySmall.copyWith(
                        color: BodyColors.textSecondary.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: AppTypography.labelSmall.copyWith(
                        color: BodyColors.accentPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Progress bar
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00C9A7), Color(0xFF4DDEC8)],
                        ),
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [
                          BoxShadow(
                            color: BodyColors.accentPrimary.withValues(alpha: 0.5),
                            blurRadius: 6,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FILTER CHIPS ROW
// ─────────────────────────────────────────────────────────────────────────────

class _FilterChip {
  final String label;
  final IconData icon;
  const _FilterChip({required this.label, required this.icon});
}

class _FilterChipsRow extends StatelessWidget {
  final List<_FilterChip> filters;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _FilterChipsRow({
    required this.filters,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isSelected = i == selectedIndex;
          final chip = filters[i];
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFF00C9A7), Color(0xFF009E84)],
                      )
                    : null,
                color: isSelected
                    ? null
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? BodyColors.accentPrimary.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.12),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: BodyColors.accentPrimary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    chip.icon,
                    size: 14,
                    color: isSelected
                        ? Colors.white
                        : BodyColors.textSecondary.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    chip.label,
                    style: AppTypography.labelMedium.copyWith(
                      color: isSelected
                          ? Colors.white
                          : BodyColors.textSecondary.withValues(alpha: 0.8),
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SECTION HEADER
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final Color accentColor;

  const _SectionHeader({required this.label, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.5),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: accentColor.withValues(alpha: 0.85),
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HORIZONTAL PROGRAM ROW
// ─────────────────────────────────────────────────────────────────────────────

class _HorizontalProgramRow extends StatelessWidget {
  final List<FitnessProgram> programs;
  final void Function(FitnessProgram) onTap;

  const _HorizontalProgramRow({required this.programs, required this.onTap});

  Color _categoryAccent(FitnessCategory cat) {
    switch (cat) {
      case FitnessCategory.fatBurn:
        return const Color(0xFFFF6B6B);
      case FitnessCategory.muscle:
        return const Color(0xFF00C9A7);
      case FitnessCategory.posture:
        return const Color(0xFFFBBF24);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        itemCount: programs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = programs[i];
          final accent = _categoryAccent(p.category);
          return GestureDetector(
            onTap: () => onTap(p),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 140,
                decoration: BoxDecoration(
                  image: p.imageUrl != null
                      ? DecorationImage(
                          image: AssetImage(p.imageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: p.imageUrl == null ? Colors.white.withValues(alpha: 0.04) : null,
                  border: Border.all(
                    color: p.imageUrl != null ? Colors.transparent : accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Container(
                  decoration: p.imageUrl != null
                      ? BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.85),
                            ],
                            stops: const [0.4, 1.0],
                          ),
                        )
                      : null,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (p.imageUrl == null) ...[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.15),
                            border: Border.all(color: accent.withValues(alpha: 0.3)),
                          ),
                          child: Center(
                            child: Text(p.icon, style: const TextStyle(fontSize: 20)),
                          ),
                        ),
                        const Spacer(),
                      ],
                      if (p.imageUrl != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5D4037).withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            p.difficulty.name,
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFFFFBCAA),
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (p.imageUrl != null) const SizedBox(height: 8),
                      Text(
                        p.name,
                        style: AppTypography.titleSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.totalDuration,
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (p.imageUrl == null) ...[
                        const Spacer(),
                        Row(
                          children: [
                            Icon(Icons.timer_outlined,
                                size: 11,
                                color: BodyColors.textSecondary.withValues(alpha: 0.6)),
                            const SizedBox(width: 3),
                            Text(
                              p.totalDuration,
                              style: AppTypography.labelSmall.copyWith(
                                color: BodyColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ]
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AI FORM CHECK BANNER
// ─────────────────────────────────────────────────────────────────────────────

class _AIFormCheckCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AIFormCheckCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF9B8EC4).withValues(alpha: 0.18),
                  BodyColors.surface.withValues(alpha: 0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF9B8EC4).withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9B8EC4).withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Skeleton icon
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF9B8EC4).withValues(alpha: 0.25),
                          const Color(0xFF9B8EC4).withValues(alpha: 0.05),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFF9B8EC4).withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Center(
                      child: Text('🤸', style: TextStyle(fontSize: 28)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'KAMERA',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSmall.copyWith(
                                  color: const Color(0xFF9B8EC4),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF9B8EC4)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'YAKINDA',
                                style: AppTypography.labelSmall.copyWith(
                                  color: const Color(0xFF9B8EC4),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kamerayla Form Kontrolü',
                          style: AppTypography.titleMedium.copyWith(
                            color: BodyColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hazırlanıyor: doğruluğu test edilen egzersizlerde açılacak',
                          style: AppTypography.bodySmall.copyWith(
                            color: BodyColors.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: const Color(0xFF9B8EC4).withValues(alpha: 0.7),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WEEKLY STATS ROW (3 glass cards)
// ─────────────────────────────────────────────────────────────────────────────

class _WeeklyStatsRow extends StatelessWidget {
  final int workouts;
  final int minutes;
  final int streak;

  const _WeeklyStatsRow({
    required this.workouts,
    required this.minutes,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _GlassStatCard(
            icon: Icons.fitness_center_rounded,
            value: '$workouts',
            label: 'Antrenman',
            accentColor: BodyColors.accentPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _GlassStatCard(
            icon: Icons.timer_rounded,
            value: '$minutes',
            label: 'Dakika',
            accentColor: const Color(0xFFFBBF24),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _GlassStatCard(
            icon: Icons.local_fire_department_rounded,
            value: '$streak',
            label: 'Gün Serisi',
            accentColor: const Color(0xFFFF6B6B),
          ),
        ),
      ],
    );
  }
}

class _GlassStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color accentColor;

  const _GlassStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 16),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: AppTypography.displaySmall.copyWith(
                  color: BodyColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 26,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  color: BodyColors.textSecondary.withValues(alpha: 0.65),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
