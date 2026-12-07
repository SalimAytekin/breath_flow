import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
  const MindNeedCard({super.key, required this.need, this.width = 150, this.height = 178});

  @override
  State<MindNeedCard> createState() => _MindNeedCardState();
}

class _MindNeedCardState extends State<MindNeedCard> with SingleTickerProviderStateMixin {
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: AnimatedBuilder(
                        animation: _c,
                        builder: (_, __) {
                          final t = Curves.easeInOut.transform(_c.value);
                          return Center(
                            child: Container(
                              width: 26 + 26 * t,
                              height: 26 + 26 * t,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: n.tint.withValues(alpha: 0.18 + 0.22 * t),
                                border: Border.all(color: n.tint.withValues(alpha: 0.7), width: 1.5),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Spacer(),
                    Text(label, style: EvenlyText.subheading, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(sub, style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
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
    final h = 150 + MediaQuery.textScalerOf(context).scale(14) * 3;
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
