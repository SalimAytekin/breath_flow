import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';

/// İhtiyacın nefes ayar ekranını açar (sesi ve süresi hazır).
void openMindNeed(BuildContext context, MindMood m) {
  final e = m.exercise;
  if (e == null) return;
  Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: e, mood: m, initialMinutes: MindCatalog.moodMinutes)));
}

/// Bir ihtiyaç kartı: kendi renginde yumuşak degrade ve o nefesin ritminde
/// büyüyüp küçülen bir daire. Simge yerine nefesin kendisi görünür.
class MindNeedCard extends StatefulWidget {
  final MindMood need;
  final double width;
  final double height;
  const MindNeedCard({super.key, required this.need, this.width = 156, this.height = 210});

  @override
  State<MindNeedCard> createState() => _MindNeedCardState();
}

class _MindNeedCardState extends State<MindNeedCard> with SingleTickerProviderStateMixin {
  static AssetSlot _slot(MindMood n) {
    final own = EvenlyAssets.need(n.id);
    if (EvenlyAssets.has(own)) return own;
    final e = n.exercise;
    return e == null ? own : EvenlyAssets.breath(e.imagePath);
  }

  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    final steps = widget.need.exercise?.steps;
    final inhale = (steps == null || steps.isEmpty ? 4 : steps.first.duration).clamp(3, 6);
    _c = AnimationController(vsync: this, duration: Duration(seconds: inhale));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c
        ..stop()
        ..value = 0.6;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.need;
    final label = n.labelKey.tr();
    final sub = n.subtitleKey.tr();
    return Semantics(
      button: true,
      label: '$label. $sub',
      excludeSemantics: true,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
              border: Border.all(color: n.tint.withValues(alpha: 0.3)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [n.tint.withValues(alpha: 0.26), EvenlyColors.surface],
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
              onTap: () => openMindNeed(context, n),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Görsel: özel ihtiyaç görseli ya da nefesin kendi görseli;
                  // üstünde nefes ritminde büyüyüp küçülen halka.
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(EvenlySpace.radiusTile - 1)),
                          child: EvArt(_slot(n), fallback: n.tint, fallbackIcon: n.icon),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, n.tint.withValues(alpha: 0.10), EvenlyColors.surface.withValues(alpha: 0.85)],
                              stops: const [0.4, 0.75, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          width: 34,
                          height: 34,
                          child: AnimatedBuilder(
                            animation: _c,
                            builder: (_, __) {
                              final t = Curves.easeInOut.transform(_c.value);
                              return Center(
                                child: Container(
                                  width: 16 + 18 * t,
                                  height: 16 + 18 * t,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: n.tint.withValues(alpha: 0.25 + 0.25 * t),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: EvenlyText.subheading, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(sub, style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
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

/// Yatay kaydırılan ihtiyaç kartları.
class MindNeedRow extends StatelessWidget {
  final List<MindMood> needs;
  const MindNeedRow({super.key, required this.needs});

  @override
  Widget build(BuildContext context) {
    final h = 160 + MediaQuery.textScalerOf(context).scale(14) * 3.6;
    return SizedBox(
      height: h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
        itemCount: needs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => MindNeedCard(need: needs[i], height: h),
      ),
    );
  }
}
