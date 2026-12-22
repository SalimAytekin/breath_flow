import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/custom_session.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/access/free_tier.dart';
import 'body_common.dart' show isPremium, showEvenlyPremium;
import 'body_labels.dart';
import 'custom_session_screen.dart';
import 'exercise_media.dart';
import 'session_player_screen.dart';

/// Kendi seansın (2026-12-13 kararı, bkz. FreeTier):
/// - Ücretsiz kullanıcı 1 seans kaydeder; onu sınırsız oynatır ve düzenler.
/// - Silerse yenisini oluşturabilir. İkinci kayıtlı seans premium.
/// - Premium bitince hiçbir seans silinmez: biri "ücretsiz aktif seans"
///   olur (seçilebilir), diğerleri görüntülenir ve silinebilir.
bool canCreateCustomSession(BuildContext context) =>
    isPremium(context) || context.read<BodyProgress>().customSessions.length < FreeTier.customSessions;

/// Bu seans ücretsiz kullanıcıya açık mı (etkin ücretsiz seans).
bool customSessionOpen(BuildContext context, CustomSession s) =>
    isPremium(context) || context.read<BodyProgress>().activeFreeCustom?.id == s.id;

void openCustomSessionEditor(BuildContext context, {CustomSession? session, String? firstExerciseId}) {
  final allowed = session == null ? canCreateCustomSession(context) : customSessionOpen(context, session);
  if (!allowed) {
    showEvenlyPremium(context, source: 'custom_session');
    return;
  }
  Navigator.of(context).push(EvPageRoute(builder: (_) => CustomSessionScreen(initial: session, firstExerciseId: firstExerciseId)));
}

Future<void> playCustomSession(BuildContext context, CustomSession s) async {
  if (!customSessionOpen(context, s)) {
    showEvenlyPremium(context, source: 'custom_session');
    return;
  }
  final built = s.build(context.read<BodyContent>().exercise);
  if (built.items.isEmpty) return;
  final nav = Navigator.of(context);
  await SessionPlayerScreen.beforeStart(context);
  if (!context.mounted) return;
  final coach = await SessionPlayerScreen.wantsCoach(context, built);
  nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: built, coach: coach)));
}

/// Body'deki "Seanslarım": kayıtlı seanslar ve "oluştur" aynı cam yüzeyde.
/// Çok seans varsa ilk üçü görünür, kalanı "Tümü" ile açılır.
class CustomSessionRow extends StatefulWidget {
  const CustomSessionRow({super.key});
  static const collapsed = 3;

  @override
  State<CustomSessionRow> createState() => _CustomSessionRowState();
}

class _CustomSessionRowState extends State<CustomSessionRow> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<BodyProgress>().customSessions;
    final premium = context.watch<EvenlyAccess>().isPremium;
    final more = !_all && sessions.length > CustomSessionRow.collapsed + 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassGroup(
            children: [
              for (final s in more ? sessions.take(CustomSessionRow.collapsed) : sessions) _SessionRow(session: s),
              if (more)
                Align(
                  child: GlassLink('ev.body.allExercises'.tr(args: ['${sessions.length}']), icon: Icons.expand_more_rounded, onTap: () => setState(() => _all = true)),
                ),
              GlassRow(
                leading: DecoratedBox(
                  decoration: BoxDecoration(
                    color: GlassColors.mint.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: GlassColors.mint.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.add_rounded, color: GlassColors.mintText),
                ),
                title: 'ev.custom.create'.tr(),
                subtitle: 'ev.custom.createSub'.tr(),
                onTap: () => openCustomSessionEditor(context),
              ),
            ],
          ),
          // Değer ve ücret koşulu önceden söylenir (sayı ücretsiz katman kuralından gelir).
          if (!premium)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                FreeTier.customSessions == 1 ? 'ev.custom.freeNote1'.tr() : 'ev.custom.freeNote'.tr(args: ['${FreeTier.customSessions}']),
                style: GlassType.soft.copyWith(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final CustomSession session;
  const _SessionRow({required this.session});

  @override
  Widget build(BuildContext context) {
    final content = context.watch<BodyContent>();
    context.watch<BodyProgress>();
    final open = customSessionOpen(context, session);
    final built = session.build(content.exercise);
    final first = built.items.isEmpty ? null : built.items.first.exercise;
    return GlassRow(
      leading:
          first == null
              ? const Icon(Icons.fitness_center_rounded, color: GlassColors.textSoft)
              : GlassThumb(child: ExerciseMedia(exercise: first, height: 52, radius: 0, showLabel: false)),
      title: session.name,
      subtitle: 'ev.custom.summary'.tr(args: ['${built.items.length}', minutesLabel(built.totalMinutes)]),
      trailing: Icon(open ? Icons.play_circle_fill_rounded : Icons.lock_outline_rounded, color: open ? GlassColors.mint : GlassColors.textSoft, size: open ? 34 : 24),
      onTap: () => _actions(context),
    );
  }

  Future<void> _actions(BuildContext context) async {
    final progress = context.read<BodyProgress>();
    final open = customSessionOpen(context, session);
    final canSwitch = !open && progress.canSwitchFreeCustom(DateTime.now());
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: EvenlyColors.surfaceHigh,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(session.name, style: EvenlyText.subheading),
            ),
            if (open) ...[
              ListTile(
                leading: const Icon(Icons.play_arrow_rounded, color: EvenlyColors.move),
                title: Text('ev.custom.start'.tr(), style: EvenlyText.bodyStrong),
                onTap: () => Navigator.pop(c, 'play'),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: EvenlyColors.text),
                title: Text('ev.custom.edit'.tr(), style: EvenlyText.bodyStrong),
                onTap: () => Navigator.pop(c, 'edit'),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('ev.custom.lockedInfo'.tr(), style: EvenlyText.small),
              ),
              if (canSwitch)
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded, color: EvenlyColors.move),
                  title: Text('ev.custom.makeActive'.tr(), style: EvenlyText.bodyStrong),
                  subtitle: Text('ev.custom.makeActiveSub'.tr(), style: EvenlyText.small),
                  onTap: () => Navigator.pop(c, 'activate'),
                ),
              ListTile(
                leading: const Icon(Icons.lock_open_rounded, color: EvenlyColors.move),
                title: Text('ev.pay.cta'.tr(), style: EvenlyText.bodyStrong),
                onTap: () => Navigator.pop(c, 'premium'),
              ),
            ],
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: EvenlyColors.danger),
              title: Text('ev.custom.delete'.tr(), style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.danger)),
              onTap: () => Navigator.pop(c, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'play':
        playCustomSession(context, session);
      case 'activate':
        await progress.chooseFreeCustom(session.id);
      case 'premium':
        showEvenlyPremium(context, source: 'custom_session');
      case 'edit':
        openCustomSessionEditor(context, session: session);
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            backgroundColor: EvenlyColors.surfaceHigh,
            title: Text('ev.custom.deleteTitle'.tr(), style: EvenlyText.subheading),
            content: Text('ev.custom.deleteBody'.tr(args: [session.name]), style: EvenlyText.body),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text('ev.common.cancel'.tr())),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: Text('ev.custom.delete'.tr(), style: const TextStyle(color: EvenlyColors.danger)),
              ),
            ],
          ),
        );
        if (ok == true && context.mounted) await context.read<BodyProgress>().deleteCustomSession(session.id);
    }
  }
}

/// Hareket detayından: kayıtlı bir seansa ekle ya da yeni seans başlat.
Future<void> addExerciseToSession(BuildContext context, String exerciseId) async {
  final progress = context.read<BodyProgress>();
  final content = context.read<BodyContent>();
  final sessions = progress.customSessions;
  final pick = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: EvenlyColors.surfaceHigh,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: Text('ev.custom.addToSession'.tr(), style: EvenlyText.subheading)),
          ListTile(
            leading: const Icon(Icons.add_rounded, color: EvenlyColors.move),
            title: Text('ev.custom.addToNew'.tr(), style: EvenlyText.bodyStrong),
            onTap: () => Navigator.pop(c, ''),
          ),
          for (final s in sessions)
            ListTile(
              enabled: s.items.length < CustomSession.maxItems && s.items.every((i) => i.exerciseId != exerciseId),
              leading: const Icon(Icons.playlist_add_rounded),
              title: Text(s.name, style: EvenlyText.bodyStrong),
              subtitle: s.items.any((i) => i.exerciseId == exerciseId) ? Text('ev.custom.inSession'.tr(), style: EvenlyText.small) : null,
              onTap: () => Navigator.pop(c, s.id),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (pick == null || !context.mounted) return;
  if (pick.isEmpty) return openCustomSessionEditor(context, firstExerciseId: exerciseId);
  final s = progress.customSession(pick);
  final e = content.exercise(exerciseId);
  if (s == null || e == null) return;
  if (!customSessionOpen(context, s)) {
    showEvenlyPremium(context, source: 'custom_session');
    return;
  }
  await progress.saveCustomSession(CustomSession(
    id: s.id,
    name: s.name,
    items: [...s.items, CustomItem.of(e)],
    restSeconds: s.restSeconds,
    updatedAt: DateTime.now(),
  ));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ev.custom.added'.tr(args: [s.name]))));
  }
}
