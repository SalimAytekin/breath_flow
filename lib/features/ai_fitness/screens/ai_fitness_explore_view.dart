import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../data/fitness_content.dart';
import '../models/fitness_exercise.dart';
import '../providers/user_goal_provider.dart';
import 'ai_program_detail_screen.dart';
import 'package:breathe_flow/utils/locale_case.dart';

class _ExploreFilter {
  final String label;
  final FitnessCategory? category;
  
  const _ExploreFilter({required this.label, this.category});
}

const List<_ExploreFilter> _exploreFilters = [
  _ExploreFilter(label: 'Önerilenler', category: null),
  _ExploreFilter(label: 'Yağ Yakımı', category: FitnessCategory.fatBurn),
  _ExploreFilter(label: 'Kas Gelişimi', category: FitnessCategory.muscle),
  _ExploreFilter(label: 'Postür & Mobilite', category: FitnessCategory.posture),
];

/// Beden Modu — Keşfet Ekranı
/// Lovable Web 'Discover' Tasarımı: Yatay hap filtreler, 32px Border Radius'lu 2-sütun Grid
class AIFitnessExploreView extends StatefulWidget {
  const AIFitnessExploreView({super.key});

  @override
  State<AIFitnessExploreView> createState() => _AIFitnessExploreViewState();
}

class _AIFitnessExploreViewState extends State<AIFitnessExploreView> {
  int _selectedFilterIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<UserGoalProvider>(
      builder: (context, goalProvider, child) {
        final currentFilter = _exploreFilters[_selectedFilterIndex];
        List<FitnessProgram> programs;

        if (currentFilter.category == null) {
          // Sana Özel / Önerilenler: Onboarding UserGoal'a göre filtrele (Varsayılan olarak en alakalı olanlar 10 tane)
          programs = FitnessContent.getRecommendedList(
            goalProvider.goal,
            limit: 10,
            preferredLevel: goalProvider.fitnessLevel,
            limitation: goalProvider.limitation,
            preferredDuration: goalProvider.durationMinutes,
          );
        } else {
          programs = FitnessContent.getProgramsByCategory(
            currentFilter.category!,
            preferredLevel: goalProvider.fitnessLevel,
            limitation: goalProvider.limitation,
            preferredDuration: goalProvider.durationMinutes,
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.topSafe(context)),
            ),
            
            // ─── BAŞLIK ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keşfet',
                      style: AppTypography.displayLarge.copyWith(
                        color: BodyColors.textPrimary,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        fontSize: 34,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      'Senin için tasarlanmış harika programları bul.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: BodyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── YATAY FİLTRE HAPLARI (PILLS) ─────────────────────────
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  itemCount: _exploreFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final filter = _exploreFilters[index];
                    final isSelected = index == _selectedFilterIndex;
                    
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFilterIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? BodyColors.accentPrimary : BodyColors.surfaceHigh.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(30), // Tam yuvarlak hap
                          border: Border.all(
                            color: isSelected ? BodyColors.accentPrimary : BodyColors.mutedBorder.withValues(alpha: 0.3),
                            width: 1,
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(
                              color: BodyColors.accentPrimary.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ] : null,
                        ),
                        child: Text(
                          filter.label,
                          style: AppTypography.labelLarge.copyWith(
                            color: isSelected ? Colors.white : BodyColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── YATAY GENİŞ (LANDSCAPE) KART DÜZENİ ────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1, // Mobil ekranda yatay genişlik hissi için 1 sütun
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 0,
                  childAspectRatio: 1.7, // Yatay olarak geniş (landscape) kart oranı
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final program = programs[index];
                    // "Önerilenler" seçiliyse ve program kullanıcının hedefleriyle uyuşuyorsa rozet göster
                    final showBadge = (_selectedFilterIndex == 0 && index < 3);
                    return _ProgramGridCard(
                      program: program,
                      isRecommended: showBadge,
                    );
                  },
                  childCount: programs.length,
                ),
              ),
            ),
            
            SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.bottomSafe(context) + 32),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOVABLE.APP STYLE 2-COLUMN GRID CARD (32px radius, Glassmorphism)
// ─────────────────────────────────────────────────────────────────────────────
class _ProgramGridCard extends StatelessWidget {
  final FitnessProgram program;
  final bool isRecommended;
  
  const _ProgramGridCard({required this.program, this.isRecommended = false});

  @override
  Widget build(BuildContext context) {
    final accent = program.categoryColor;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AIProgramDetailScreen(program: program)),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              accent.withValues(alpha: 0.15),
              BodyColors.surface,
              BodyColors.background,
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
          border: Border.all(
            color: accent.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Kart Zemin Karartması (Gerçek görseller geldiğinde daha belirgin olacak)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        BodyColors.background.withValues(alpha: 0.5),
                        BodyColors.background.withValues(alpha: 0.95),
                      ],
                      stops: const [0.3, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
              
              // Dev İkon (Placeholder görsel amaçlı yukarı sağa taşmış)
              Positioned(
                top: 16,
                right: -10,
                child: Text(
                  program.icon,
                  style: TextStyle(
                    fontSize: 80,
                    color: Colors.white.withValues(alpha: 0.10),
                    shadows: [
                      Shadow(color: accent.withValues(alpha: 0.3), blurRadius: 40)
                    ]
                  ),
                ),
              ),

              // Kart İçi İçerikler (Alt Bölge)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isRecommended) ...[
                      // Cam Efektli (Backdrop Blur) Rozet
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: accent.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star_rounded, size: 12, color: accent),
                                const SizedBox(width: 4),
                                Text(
                                  'SANA ÖZEL',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: accent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    
                    Text(
                      program.name,
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      program.totalDuration + ' • ' + program.difficulty.name.upperIn(context),
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

