import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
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
import 'load_sheet.dart';
import 'session_player_screen.dart';

/// Kendi seansın (2026-12-13 kararı, bkz. FreeTier):
/// - Ücretsiz kullanıcı 1 seans kaydeder; onu sınırsız oynatır ve düzenler.
/// - Silerse yenisini oluşturabilir. İkinci kayıtlı seans premium.
/// - Premium bitince hiçbir seans silinmez: biri "ücretsiz aktif seans"
///   olur (seçilebilir), diğerleri görüntülenir ve silinebilir.
bool canCreateCustomSession(BuildContext context) =>
    isPremium(context) || context.read<BodyProgress>().customSessions.length < FreeTier.customSessions;

/// Bu seans ücretsiz kullanıcıya açık mı (etkin ücretsiz seans).
bool customSessionOpen(BuildContext context, CustomSession s) => isPremium(context) || context.read<BodyProgress>().activeFreeCustom?.id == s.id;

/// Liste dolu mu: yeni kayıt en eskisini sessizce silmesin, kişi kendisi seçsin.
bool customSessionsFull(BuildContext context) {
  final full = context.read<BodyProgress>().customSessions.length >= CustomSession.maxSessions;
  if (full) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('ev.make.full'.tr(args: ['${CustomSession.maxSessions}']))));
  return full;
}

void openCustomSessionEditor(BuildContext context, {CustomSession? session, String? firstExerciseId}) {
  final allowed = session == null ? canCreateCustomSession(context) : customSessionOpen(context, session);
  if (!allowed) {
    showEvenlyPremium(context, source: 'custom_session');
    return;
  }
  if (session == null && customSessionsFull(context)) return;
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
  if (!await SessionPlayerScreen.beforeStart(context, built) || !context.mounted) return;
  await DumbbellAskCard.beforeStart(context, built.items.map((i) => i.exercise));
  if (!context.mounted) return;
  final coach = await SessionPlayerScreen.wantsCoach(context, built);
  nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: built, coach: coach, rules: s.rules)));
}

/// Body'deki "Seanslarım": kayıtlı seanslar ve "oluştur" aynı cam yüzeyde.
/// Çok seans varsa ilk üçü görünür, kalanı "Tümü" ile açılır. [latest]: yeni Body'de yalnız
/// son kayıt ve boş seans oluşturma (K-53).
class CustomSessionRow extends StatefulWidget {
  final bool latest;
  const CustomSessionRow({super.key, this.latest = false});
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
    final shown = widget.latest ? 1 : CustomSessionRow.collapsed;
    final more = !_all && sessions.length > (widget.latest ? 1 : CustomSessionRow.collapsed + 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassGroup(
            children: [
              for (final s in more ? sessions.take(shown) : sessions) _SessionRow(session: s),
              if (more)
                Align(
                  child: GlassLink(
                    'ev.body.allExercises'.tr(args: ['${sessions.length}']),
                    icon: Icons.expand_more_rounded,
                    onTap: () => setState(() => _all = true),
                  ),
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
                title: (widget.latest ? 'ev.make.blank' : 'ev.custom.create').tr(),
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
      subtitle: countText('ev.custom.summary', built.items.length, args: ['${built.items.length}', minutesLabel(built.totalMinutes)]),
      trailing: Icon(
        open ? Icons.play_circle_fill_rounded : Icons.lock_outline_rounded,
        color: open ? GlassColors.mint : GlassColors.textSoft,
        size: open ? 34 : 24,
      ),
      onTap: () => _actions(context),
    );
  }

  Future<void> _actions(BuildContext context) async {
    final progress = context.read<BodyProgress>();
    final open = customSessionOpen(context, session);
    final canSwitch = !open && progress.canSwitchFreeCustom(DateTime.now());
    final choice = await showEvSheet<String>(
      context,
      title: session.name,
      subtitle: open ? null : 'ev.custom.lockedInfo'.tr(),
      builder:
          (c) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (open) ...[
                  EvSheetOption(icon: Icons.play_arrow_rounded, title: 'ev.custom.start'.tr(), onTap: () => Navigator.pop(c, 'play')),
                  EvSheetOption(icon: Icons.edit_outlined, title: 'ev.custom.edit'.tr(), onTap: () => Navigator.pop(c, 'edit')),
                ] else ...[
                  if (canSwitch)
                    EvSheetOption(
                      icon: Icons.swap_horiz_rounded,
                      title: 'ev.custom.makeActive'.tr(),
                      subtitle: 'ev.custom.makeActiveSub'.tr(),
                      onTap: () => Navigator.pop(c, 'activate'),
                    ),
                  EvSheetOption(icon: Icons.lock_open_rounded, title: 'ev.pay.cta'.tr(), onTap: () => Navigator.pop(c, 'premium')),
                ],
                EvSheetOption(
                  icon: Icons.delete_outline_rounded,
                  title: 'ev.custom.delete'.tr(),
                  color: EvenlyColors.danger,
                  onTap: () => Navigator.pop(c, 'delete'),
                ),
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
        final ok = await showEvConfirm(
          context,
          title: 'ev.custom.deleteTitle'.tr(),
          body: 'ev.custom.deleteBody'.tr(args: [session.name]),
          action: 'ev.custom.delete'.tr(),
          danger: true,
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
  final pick = await showEvSheet<String>(
    context,
    title: 'ev.custom.addToSession'.tr(),
    builder:
        (c) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EvSheetOption(icon: Icons.add_rounded, title: 'ev.custom.addToNew'.tr(), onTap: () => Navigator.pop(c, '')),
              for (final s in sessions)
                if (s.items.any((i) => i.exerciseId == exerciseId))
                  EvSheetOption(
                    icon: Icons.check_rounded,
                    title: s.name,
                    subtitle: 'ev.custom.inSession'.tr(),
                    color: GlassColors.textSoft,
                    trailing: const SizedBox.shrink(),
                  )
                else if (s.items.length < CustomSession.maxItems)
                  EvSheetOption(icon: Icons.playlist_add_rounded, title: s.name, onTap: () => Navigator.pop(c, s.id))
                else
                  EvSheetOption(
                    icon: Icons.block_rounded,
                    title: s.name,
                    subtitle: 'ev.custom.maxItems'.tr(args: ['${CustomSession.maxItems}']),
                    color: GlassColors.textSoft,
                    trailing: const SizedBox.shrink(),
                  ),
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
  await progress.saveCustomSession(
    CustomSession(id: s.id, name: s.name, items: CustomSession.added(s.items, CustomItem.of(e)), restSeconds: s.restSeconds, updatedAt: DateTime.now()),
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ev.custom.added'.tr(args: [s.name]))));
  }
}
