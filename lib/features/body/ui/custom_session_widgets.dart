import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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

/// Body'deki "Seanslarım" satırı: önce "oluştur" kartı, sonra kayıtlı seanslar.
class CustomSessionRow extends StatelessWidget {
  const CustomSessionRow({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<BodyProgress>().customSessions;
    final premium = context.watch<EvenlyAccess>().isPremium;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final h = 116 * scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
            itemCount: sessions.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => i == 0 ? _CreateCard(wide: sessions.isEmpty) : _SessionCard(session: sessions[i - 1]),
          ),
        ),
        // Değer ve ücret koşulu önceden söylenir (sayı ücretsiz katman kuralından gelir).
        if (!premium)
          Padding(
            padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
            child: Text(
              FreeTier.customSessions == 1 ? 'ev.custom.freeNote1'.tr() : 'ev.custom.freeNote'.tr(args: ['${FreeTier.customSessions}']),
              style: EvenlyText.small,
            ),
          ),
      ],
    );
  }
}

class _CreateCard extends StatelessWidget {
  final bool wide;
  const _CreateCard({required this.wide});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: wide ? MediaQuery.sizeOf(context).width - EvenlySpace.page * 2 : 150,
      child: EvCard(
        onTap: () => openCustomSessionEditor(context),
        color: EvenlyColors.surfaceMove,
        borderColor: EvenlyColors.move.withValues(alpha: 0.35),
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.all(14),
        child: Flex(
          direction: wide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: wide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: EvenlyColors.move.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: const Icon(Icons.add_rounded, color: EvenlyColors.move),
            ),
            if (wide) const SizedBox(width: 12) else const Spacer(),
            Flexible(
              flex: wide ? 1 : 0,
              fit: wide ? FlexFit.tight : FlexFit.loose,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ev.custom.create'.tr(), style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (wide) Text('ev.custom.createSub'.tr(), style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final CustomSession session;
  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final content = context.watch<BodyContent>();
    context.watch<BodyProgress>();
    final open = customSessionOpen(context, session);
    final built = session.build(content.exercise);
    final first = built.items.isEmpty ? null : built.items.first.exercise;
    return SizedBox(
      width: 190,
      child: EvCard(
        onTap: () => _actions(context),
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (first != null) ...[
              SizedBox(width: 54, height: 54, child: ExerciseMedia(exercise: first, height: 54, radius: 12, showLabel: false)),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name, style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  Text(
                    'ev.custom.summary'.tr(args: ['${built.items.length}', minutesLabel(built.totalMinutes)]),
                    style: EvenlyText.small,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Icon(open ? Icons.play_circle_fill_rounded : Icons.lock_outline_rounded, color: open ? EvenlyColors.move : EvenlyColors.textFaint, size: 24),
                ],
              ),
            ),
          ],
        ),
      ),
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
