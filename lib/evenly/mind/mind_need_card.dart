import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';

/// İhtiyacın nefes ayar ekranını açar (sesi ve süresi hazır).
void openMindNeed(BuildContext context, MindMood m) {
  final e = m.exercise;
  if (e == null) return;
  Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: e, mood: m, initialMinutes: MindCatalog.moodMinutes)));
}

/// İhtiyaçlar: kart değil, küçük ışık küreleri. Telefonda beşi birden görünür;
/// dar ekranda ya da büyük yazıda yatay kayar.
class MindNeedRow extends StatelessWidget {
  final List<MindMood> needs;
  const MindNeedRow({super.key, required this.needs});

  static const _orb = 60.0, _side = 10.0;
  static TextStyle get _style => GlassType.strong(12).copyWith(height: 1.25, letterSpacing: 0);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // En uzun kelime sığmalı; yer varsa öğeler eşit dağılır.
        final word = math.max(_orb + 8, glassWordWidth(context, [for (final n in needs) n.labelKey.tr()], _style));
        final even = (c.maxWidth - _side * 2) / needs.length;
        final width = even >= word ? even : word + 6;
        final row = Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final n in needs) SizedBox(width: width, child: _NeedOrb(need: n, size: _orb, style: _style))],
          ),
        );
        return even >= word ? row : SingleChildScrollView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, child: row);
      },
    );
  }
}

class _NeedOrb extends StatelessWidget {
  final MindMood need;
  final double size;
  final TextStyle style;
  const _NeedOrb({required this.need, required this.size, required this.style});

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
    void tap() => openMindNeed(context, need);
    return Semantics(
      button: true,
      label: '${need.labelKey.tr()}. ${need.subtitleKey.tr()}',
      excludeSemantics: true,
      onTap: tap,
      child: EvPressable(
        scale: 0.95,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          child: Column(
            children: [
              SizedBox.square(
                dimension: size,
                child: Stack(
                  fit: StackFit.expand,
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
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Text(need.labelKey.tr(), style: style, textAlign: TextAlign.center)),
            ],
          ),
        ),
      ),
    );
  }
}
