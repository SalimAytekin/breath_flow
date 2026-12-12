import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/shell/evenly_shell.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../body/application/body_state.dart';
import '../../body/domain/body_models.dart';
import '../../body/ui/body_common.dart';
import '../../body/ui/body_labels.dart';
import '../application/coach_catalog.dart';
import 'coach_launcher.dart';

/// AI Koç sekmesi. Kamera koçluğu ürünün ana farkı; ama doğrulanmamış bir
/// yetenek çalışıyormuş gibi gösterilmez. Her hareket ve yetenek gerçek
/// durumuyla (Doğrulandı / Beta · doğrulanmadı / Geliştiriliyor) listelenir.
class CoachTab extends StatelessWidget {
  const CoachTab({super.key});

  @override
  Widget build(BuildContext context) {
    return EvTabEntrance(
      tab: EvenlyTabs.coach,
      child: EvBackground(
        glow: EvenlyColors.coach,
        child: SafeArea(
          bottom: false,
          child: ContentGate(
            builder: (content) {
              final catalog = CoachCatalog(content);
              final access = context.watch<CoachAccess>();
              final premium = context.watch<EvenlyAccess>().isPremium;
              // Ekrandaki ada göre sıralı (kimliğe göre sıralıyken "Yana uzanma" gibi
              // hareketler listede bulunamıyordu).
              final lang = evLang(context);
              final ready = [...catalog.validated, ...catalog.beta]..sort((a, b) => a.name.of(lang).toLowerCase().compareTo(b.name.of(lang).toLowerCase()));
              return ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: evStaggered([
                  EvTopBar(overline: 'ev.nav.coach'.tr(), title: 'ev.coach.name'.tr()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                    child: _Hero(premium: premium, remaining: access.remaining, tryable: catalog.tryable),
                  ),
                  EvSectionHeader('ev.coach.howTitle'.tr()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: Column(children: [for (var i = 1; i <= 3; i++) _StepRow(n: i, title: 'ev.coach.how$i'.tr(), sub: 'ev.coach.how${i}Sub'.tr())]),
                  ),
                  EvSectionHeader('ev.coach.capTitle'.tr()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: EvCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Column(children: [for (final cap in CoachCapability.values) _CapabilityRow(cap: cap, status: coachCapabilityStatus[cap]!)]),
                    ),
                  ),
                  EvSectionHeader('ev.coach.exercisesTitle'.tr()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: Column(
                      children: [for (final e in ready) _CoachExerciseRow(exercise: e), for (final e in catalog.inDevelopment) _CoachExerciseRow(exercise: e)],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
                    child: Text('ev.coach.moreSoon'.tr(), style: EvenlyText.small),
                  ),
                  EvSectionHeader('ev.coach.trustTitle'.tr()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: EvCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ev.coach.criteriaTitle'.tr(), style: EvenlyText.subheading),
                          const SizedBox(height: 6),
                          Text('ev.coach.criteriaBody'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                          const SizedBox(height: 12),
                          for (final k in ['c1', 'c2', 'c3', 'c4', 'c5'])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: EvMeta(Icons.check_rounded, 'ev.coach.$k'.tr(), color: EvenlyColors.textBody, maxLines: 3),
                            ),
                          const Divider(color: EvenlyColors.lineSoft, height: 24),
                          EvMeta(Icons.lock_outline_rounded, 'ev.coach.privacyTitle'.tr(), color: EvenlyColors.coach),
                          const SizedBox(height: 6),
                          Text('ev.coach.privacyBody'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                        ],
                      ),
                    ),
                  ),
                ]),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final bool premium;
  final int remaining;
  final List<Exercise> tryable;
  const _Hero({required this.premium, required this.remaining, required this.tryable});

  @override
  Widget build(BuildContext context) {
    final first = tryable.isEmpty ? null : tryable.first;
    return EvPhotoCard(
      slot: EvenlyAssets.coachHero,
      imageHeight: 210,
      color: const Color(0xFF1A1F27),
      borderColor: EvenlyColors.coach.withValues(alpha: 0.3),
      fallback: EvenlyColors.coach,
      fallbackIcon: Icons.center_focus_strong_rounded,
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
      badge: EvTag('ev.camera.betaShort'.tr(), color: EvenlyColors.coach),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.coach.heroTitle'.tr(), style: EvenlyText.title),
          const SizedBox(height: 8),
          Text('ev.coach.heroBody'.tr(), style: EvenlyText.body),
          const SizedBox(height: 18),
          if (first != null) ...[
            EvButton(
              'ev.coach.tryWith'.tr(args: [first.name.of(evLang(context))]),
              kind: EvButtonKind.coach,
              icon: Icons.center_focus_strong_rounded,
              onPressed: () => CoachLauncher.start(context, first),
            ),
            const SizedBox(height: 10),
            Text(
              premium ? 'ev.coach.premiumUnlimited'.tr() : 'ev.coach.trialsLeft'.tr(args: ['$remaining']),
              style: EvenlyText.small.copyWith(color: EvenlyColors.coach),
            ),
          ] else
            Text('ev.coach.notOnDevice'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.coach)),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int n;
  final String title;
  final String sub;
  const _StepRow({required this.n, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: EvenlyColors.coach.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Text('$n', style: EvenlyText.caption.copyWith(color: EvenlyColors.coach, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title, style: EvenlyText.bodyStrong), const SizedBox(height: 2), Text(sub, style: EvenlyText.small)],
            ),
          ),
        ],
      ),
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  final CoachCapability cap;
  final CameraStatus status;
  const _CapabilityRow({required this.cap, required this.status});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.cap.${cap.name}'.tr(), style: EvenlyText.bodyStrong),
                const SizedBox(height: 2),
                Text('ev.capSub.${cap.name}'.tr(), style: EvenlyText.small),
              ],
            ),
          ),
          const SizedBox(width: 10),
          EvTag(status == CameraStatus.beta ? 'ev.camera.betaShort'.tr() : status.label, color: status.color),
        ],
      ),
    );
  }
}

class _CoachExerciseRow extends StatelessWidget {
  final Exercise exercise;
  const _CoachExerciseRow({required this.exercise});

  @override
  Widget build(BuildContext context) {
    final can = CoachLauncher.isAvailable(exercise);
    final s = exercise.camera.status;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EvCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        radius: EvenlySpace.radiusTile,
        onTap: () => openExercise(context, exercise),
        child: Row(
          children: [
            Icon(exercise.category.icon, color: s.color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name.of(evLang(context)), style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  EvTag(s == CameraStatus.beta && !CoachLauncher.platformSupported(exercise) ? 'ev.camera.androidOnly'.tr() : s.label, color: s.color),
                ],
              ),
            ),
            if (can)
              // Yalnız simge: büyük yazı boyutunda hareket adına yer kalsın (cihaz testi 2026-12-06).
              IconButton.filledTonal(
                onPressed: () => CoachLauncher.start(context, exercise),
                tooltip: 'ev.coach.tryShort'.tr(),
                icon: const Icon(Icons.videocam_rounded, color: EvenlyColors.coach),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: EvenlyColors.textFaint),
          ],
        ),
      ),
    );
  }
}
