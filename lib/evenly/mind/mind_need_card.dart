import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../models/sound_item.dart';
import '../access/evenly_access.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_player_screen.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';

/// İhtiyacın nefes ayar ekranını açar (sesi ve süresi hazır).
void openMindNeed(BuildContext context, MindMood m) {
  final e = m.exercise;
  if (e == null) return;
  Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: e, mood: m, initialMinutes: MindCatalog.moodMinutes)));
}

/// İhtiyaçla birlikte çalacak ses: önerilen ses, erişim varsa (yoksa sessiz).
SoundItem? mindNeedSound(MindMood m, {required bool premium}) {
  final s = m.sound;
  return s != null && (!s.isPremium || premium) ? s : null;
}

/// Seansı önerilen süre ve sesle hemen başlatır.
///
/// İki durumda önce ayar ekranı açılır: hiç nefes seansı yapmamış kullanıcı
/// (nasıl yapıldığını ve "başın dönerse ara ver" uyarısını orada görür) ve
/// üyelik gerektiren nefes (erişim kararı o ekranın kuralında kalır).
void startMindNeed(BuildContext context, MindMood m) {
  final e = m.exercise;
  if (e == null) return;
  final premium = context.read<EvenlyAccess>().isPremium;
  final first = context.read<BodyProgress>().mindSessions == 0;
  if (first || (e.isPremium && !premium)) return openMindNeed(context, m);
  Navigator.of(
    context,
  ).push(EvPageRoute(builder: (_) => BreathPlayerScreen(exercise: e, minutes: MindCatalog.moodMinutes, sound: mindNeedSound(m, premium: premium))));
}

/// İhtiyaçlar: kart değil, küçük ışık küreleri. Seçilen, üstteki öneriyi
/// değiştirir. Telefonda beşi birden görünür; dar ekranda ya da büyük yazıda
/// yatay kayar.
class MindNeedRow extends StatelessWidget {
  final List<MindMood> needs;
  final String selected;
  final ValueChanged<MindMood> onPick;
  const MindNeedRow({super.key, required this.needs, required this.selected, required this.onPick});

  static const _orb = 60.0, _side = 14.0, _gap = 12.0;
  static TextStyle get _style => GlassType.strong(12).copyWith(height: 1.3, letterSpacing: 0);

  @override
  Widget build(BuildContext context) {
    // Her öğe kendi en uzun kelimesi kadar geniş; aralık hepsinde aynı. Eşit
    // bölünmüş sütunlarda uzun iki kelime yan yana birbirine değiyordu.
    final widths = [
      for (final n in needs) math.max(_orb, glassWordWidth(context, [n.labelKey.tr()], _style)).ceilToDouble(),
    ];
    final need = widths.fold(0.0, (a, w) => a + w);
    return LayoutBuilder(
      builder: (context, c) {
        final free = c.maxWidth - _side * 2 - need;
        final gap = math.max(_gap, free / (needs.length - 1));
        final fits = free >= _gap * (needs.length - 1);
        final row = Padding(
          padding: EdgeInsets.symmetric(horizontal: fits ? _side : GlassSpace.page),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, n) in needs.indexed) ...[
                if (i > 0) SizedBox(width: gap),
                SizedBox(width: widths[i], child: _NeedOrb(need: n, size: _orb, style: _style, selected: n.id == selected, onTap: () => onPick(n))),
              ],
            ],
          ),
        );
        return fits ? row : SingleChildScrollView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, child: row);
      },
    );
  }
}

class _NeedOrb extends StatelessWidget {
  final MindMood need;
  final double size;
  final TextStyle style;
  final bool selected;
  final VoidCallback onTap;
  const _NeedOrb({required this.need, required this.size, required this.style, required this.selected, required this.onTap});

  /// Özel ihtiyaç görseli; yoksa o nefesin görseli.
  static AssetSlot _slot(MindMood n) {
    final own = EvenlyAssets.need(n.id);
    if (EvenlyAssets.has(own)) return own;
    final e = n.exercise;
    return e == null ? own : EvenlyAssets.breath(e.imagePath);
  }

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(size / 2);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '${need.labelKey.tr()}. ${need.subtitleKey.tr()}',
      excludeSemantics: true,
      onTap: onTap,
      child: EvPressable(
        scale: 0.95,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            children: [
              SizedBox.square(
                dimension: size,
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    ClipOval(
                      // Işığın kendisi küreyi doldursun: görselin boş kenarları dışarıda kalır.
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Transform.scale(scale: 1.35, child: EvArt(_slot(need), fallback: need.tint, fallbackIcon: need.icon)),
                          // Farklı renkli ışıkları aynı sıcak tona yaklaştırır.
                          const DecoratedBox(decoration: BoxDecoration(color: Color(0xFFE6D6BE), backgroundBlendMode: BlendMode.multiply)),
                        ],
                      ),
                    ),
                    GlassPhotoEdge(radius: br),
                    // Seçili: küreden hafif ayrık ince amber halka.
                    Positioned.fill(
                      left: -4,
                      top: -4,
                      right: -4,
                      bottom: -4,
                      child: AnimatedOpacity(
                        opacity: selected ? 1 : 0,
                        duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 220),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.fromBorderSide(BorderSide(color: GlassColors.amber, width: 1.6)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              Text(need.labelKey.tr(), style: selected ? style : style.copyWith(color: GlassColors.textBody), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
