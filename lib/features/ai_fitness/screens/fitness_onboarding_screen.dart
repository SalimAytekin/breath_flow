import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../providers/user_goal_provider.dart';

/// 5 adımlı Fitness onboarding akışı (Adım 0 = Intro, 1-4 Formlar)
class FitnessOnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const FitnessOnboardingScreen({super.key, required this.onComplete});

  @override
  State<FitnessOnboardingScreen> createState() => _FitnessOnboardingScreenState();
}

class _FitnessOnboardingScreenState extends State<FitnessOnboardingScreen> {
  int _step = 0; // 0: Intro, 1: Hedef, 2: Seviye, 3: Kısıtlama, 4: Süre
  UserGoal? _selectedGoal;
  DifficultyLevel? _selectedLevel;
  PhysicalLimitation? _selectedLimitation;
  int? _selectedDuration;

  // ─── DATA ──────────────────────────────────────────────────────

  final _goals = const [
    _GoalOption(
      goal: UserGoal.fatBurn,
      icon: Icons.local_fire_department_rounded,
      title: 'Kilo Ver & Yağ Yak',
      subtitle: 'Kardiyo ve terleten antrenmanlar',
    ),
    _GoalOption(
      goal: UserGoal.muscle,
      icon: Icons.fitness_center_rounded,
      title: 'Kas Yap & Güçlen',
      subtitle: 'Ekipmanlı veya vücut ağırlığıyla',
    ),
    _GoalOption(
      goal: UserGoal.posture,
      icon: Icons.self_improvement_rounded,
      title: 'Duruşuna Odaklan',
      subtitle: 'Duruş farkındalığı ve hareketlilik',
    ),
  ];

  final _levels = const [
    _LevelOption(
      level: DifficultyLevel.beginner,
      icon: Icons.directions_walk_rounded,
      title: 'Yeni Başlayan',
      subtitle: 'Daha önce düzenli spor yapmadım',
    ),
    _LevelOption(
      level: DifficultyLevel.intermediate,
      icon: Icons.bolt_rounded,
      title: 'Orta Seviye',
      subtitle: 'Haftada birkaç gün hareketliyim',
    ),
    _LevelOption(
      level: DifficultyLevel.advanced,
      icon: Icons.electric_bolt_rounded,
      title: 'İleri Seviye',
      subtitle: 'Sınırlarımı zorlamaya hazırım',
    ),
  ];

  final _limitations = const [
    _LimitationOption(
      limitation: PhysicalLimitation.none,
      icon: Icons.check_circle_outline_rounded,
      title: 'Hiçbir Kısıtlamam Yok',
      subtitle: 'Hareket etmek için hazırım',
    ),
    _LimitationOption(
      limitation: PhysicalLimitation.kneePain,
      icon: Icons.accessibility_new_rounded,
      title: 'Hassas Dizler',
      subtitle: 'Zıplamalı hareketlerden kaçınırım',
    ),
    _LimitationOption(
      limitation: PhysicalLimitation.backPain,
      icon: Icons.airline_seat_recline_normal_rounded,
      title: 'Hassas Bel / Sırt',
      subtitle: 'Destekli antrenman tercih ederim',
    ),
    _LimitationOption(
      limitation: PhysicalLimitation.lowMobility,
      icon: Icons.chair_alt_rounded,
      title: 'Düşük Hareket Kabiliyeti',
      subtitle: 'Yerden kalkmak veya esnemek zorluyor',
    ),
  ];

  final _durations = const [
    _DurationOption(minutes: 5, label: '5 dakika', sub: 'Express rutin'),
    _DurationOption(minutes: 10, label: '10 dakika', sub: 'Standart seans'),
    _DurationOption(minutes: 20, label: '20+ dakika', sub: 'Tam antrenman'),
  ];

  // ─── BUILD ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BodyColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _step > 0 ? IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => setState(() => _step--),
        ) : IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_step > 0) ...[
                _StepIndicator(current: _step - 1, total: 4),
                const SizedBox(height: 24),
              ],
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.05, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _buildCurrentStep(),
                ),
              ),
              const SizedBox(height: 16),
              _buildBottomArea(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0: return _buildIntroStep();
      case 1: return _buildGoalStep();
      case 2: return _buildLevelStep();
      case 3: return _buildLimitationStep();
      case 4: return _buildDurationStep();
      default: return _buildIntroStep();
    }
  }

  // ─── HEADER BUILDER ─────────────────────────────────────────────
  
  Widget _buildHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.displayMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            height: 1.15,
            fontSize: 32,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  // ─── STEP 0 — INTRO ─────────────────────────────────────────────

  Widget _buildIntroStep() {
    return Center(
      key: const ValueKey('intro'),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: BodyColors.accentPrimary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.fitness_center_rounded,
                size: 80,
                color: BodyColors.accentPrimary,
              ),
            ),
            const SizedBox(height: 48),
            Text(
              'Kişisel Programın\nSeni Bekliyor',
              textAlign: TextAlign.center,
              style: AppTypography.displayMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                height: 1.15,
                fontSize: 34,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sana özel egzersizleri ve programları\noluşturabilmemiz için fiziksel hedeflerini belirtmelisin.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── STEP 1 — HEDEF ────────────────────────────────────────────

  Widget _buildGoalStep() {
    return ListView(
      key: const ValueKey('goal'),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader('Sana uygun programı\nhazırlayalım.', 'Önceliğin ne?'),
        const SizedBox(height: 40),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _goals.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (_, i) {
            final g = _goals[i];
            return _SelectionCard(
              icon: g.icon,
              title: g.title,
              subtitle: g.subtitle,
              selected: _selectedGoal == g.goal,
              onTap: () => setState(() => _selectedGoal = g.goal),
            );
          },
        ),
      ],
    );
  }

  // ─── STEP 2 — SEVİYE ───────────────────────────────────────────

  Widget _buildLevelStep() {
    return ListView(
      key: const ValueKey('level'),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader('Fitness geçmişin\nnasıl?', 'Dürüst ol — program sana göre ayarlanır.'),
        const SizedBox(height: 40),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _levels.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (_, i) {
            final l = _levels[i];
            return _SelectionCard(
              icon: l.icon,
              title: l.title,
              subtitle: l.subtitle,
              selected: _selectedLevel == l.level,
              onTap: () => setState(() => _selectedLevel = l.level),
            );
          },
        ),
      ],
    );
  }

  // ─── STEP 3 — KISITLAMA ────────────────────────────────────────

  Widget _buildLimitationStep() {
    return ListView(
      key: const ValueKey('limitation'),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader('Fiziksel bir\nkısıtlaman var mı?', 'Güvenli antrenman için çok önemli.'),
        const SizedBox(height: 40),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _limitations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (_, i) {
            final lim = _limitations[i];
            return _SelectionCard(
              icon: lim.icon,
              title: lim.title,
              subtitle: lim.subtitle,
              selected: _selectedLimitation == lim.limitation,
              onTap: () => setState(() => _selectedLimitation = lim.limitation),
            );
          },
        ),
      ],
    );
  }

  // ─── STEP 4 — SÜRE ─────────────────────────────────────────────

  Widget _buildDurationStep() {
    return ListView(
      key: const ValueKey('duration'),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader('Güne ne kadar\nzaman ayırabilirsin?', 'Süreyi ileride Profil ayarlarından değiştirebilirsin.'),
        const SizedBox(height: 48),
        Row(
          children: _durations.map((d) {
            final selected = _selectedDuration == d.minutes;
            final Color accent = BodyColors.accentPrimary;
            
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDuration = d.minutes),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: selected
                        ? accent.withValues(alpha: 0.12)
                        : BodyColors.surfaceHigh.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: selected
                          ? accent.withValues(alpha: 0.8)
                          : BodyColors.mutedBorder.withValues(alpha: 0.2),
                      width: selected ? 2 : 1,
                    ),
                    boxShadow: selected ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      )
                    ] : null,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        color: selected ? accent : Colors.white.withValues(alpha: 0.6),
                        size: 32,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        d.label,
                        style: AppTypography.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        d.sub,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: selected ? Colors.white.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─── BOTTOM AREA ───────────────────────────────────────────────

  Widget _buildBottomArea(BuildContext context) {
    bool canProceed;
    switch (_step) {
      case 0: canProceed = true; break;
      case 1: canProceed = _selectedGoal != null; break;
      case 2: canProceed = _selectedLevel != null; break;
      case 3: canProceed = _selectedLimitation != null; break;
      case 4: canProceed = _selectedDuration != null; break;
      default: canProceed = false;
    }

    String btnText;
    if (_step == 0) btnText = 'Hedefini Belirle';
    else if (_step < 4) btnText = 'Devam Et';
    else btnText = 'Kendini Dönüştür';

    return Column(
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: canProceed ? 1.0 : 0.3,
          child: GestureDetector(
            onTap: canProceed ? () => _handleContinue(context) : null,
            child: Container(
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BodyColors.accentPrimary, const Color(0xFF009E84)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: BodyColors.accentPrimary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  btnText,
                  style: AppTypography.labelLarge.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_step > 0)
          GestureDetector(
            onTap: () => _skip(context),
            child: Center(
              child: Text(
                'Şimdilik Geç',
                style: AppTypography.labelLarge.copyWith(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ─── ACTIONS ───────────────────────────────────────────────────

  void _handleContinue(BuildContext context) {
    if (_step < 4) {
      setState(() => _step++);
    } else {
      _saveAndComplete(context);
    }
  }

  void _skip(BuildContext context) async {
    final provider = context.read<UserGoalProvider>();
    await provider.setGoal(UserGoal.posture);
    await provider.setFitnessLevel(DifficultyLevel.beginner);
    await provider.setLimitation(PhysicalLimitation.none);
    await provider.setDuration(10);
    await provider.completeOnboarding();
    
    if (!context.mounted) return;
    Navigator.of(context).pop();
    widget.onComplete();
  }

  void _saveAndComplete(BuildContext context) async {
    final provider = context.read<UserGoalProvider>();
    if (_selectedGoal != null) await provider.setGoal(_selectedGoal!);
    if (_selectedLevel != null) await provider.setFitnessLevel(_selectedLevel!);
    if (_selectedLimitation != null) await provider.setLimitation(_selectedLimitation!);
    if (_selectedDuration != null) await provider.setDuration(_selectedDuration!);
    await provider.completeOnboarding();
    
    if (!context.mounted) return;
    Navigator.of(context).pop();
    widget.onComplete();
  }
}

// ─── SHARED SELECTION CARD ─────────────────────────────────────────

class _SelectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _SelectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = BodyColors.accentPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.12)
              : BodyColors.surfaceHigh.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.8)
                : BodyColors.mutedBorder.withValues(alpha: 0.2),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(
              color: accent.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected ? accent.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: selected ? accent : Colors.white70,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleLarge.copyWith(
                      color: Colors.white,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: selected ? Colors.white.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.45),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? accent : Colors.transparent,
                border: Border.all(
                  color: selected ? accent : Colors.white.withValues(alpha: 0.2),
                  width: 2.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 18, color: BodyColors.background)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── STEP INDICATOR ────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _StepIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    final Color accent = BodyColors.accentPrimary;
    
    return Row(
      children: List.generate(total, (i) {
        final active = i <= current;
        final currentStep = i == current;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: currentStep ? 5 : 4,
            margin: EdgeInsets.only(right: i < total - 1 ? 8 : 0),
            decoration: BoxDecoration(
              color: active
                  ? accent
                  : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              boxShadow: active ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.4),
                  blurRadius: 8,
                )
              ] : null,
            ),
          ),
        );
      }),
    );
  }
}

// ─── DATA MODELS ───────────────────────────────────────────────────

class _GoalOption {
  final UserGoal goal;
  final IconData icon;
  final String title;
  final String subtitle;
  const _GoalOption({
    required this.goal,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

class _LevelOption {
  final DifficultyLevel level;
  final IconData icon;
  final String title;
  final String subtitle;
  const _LevelOption({
    required this.level,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

class _LimitationOption {
  final PhysicalLimitation limitation;
  final IconData icon;
  final String title;
  final String subtitle;
  const _LimitationOption({
    required this.limitation,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

class _DurationOption {
  final int minutes;
  final String label;
  final String sub;
  const _DurationOption({
    required this.minutes,
    required this.label,
    required this.sub,
  });
}
