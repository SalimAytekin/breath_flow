import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../screens/explore_screen.dart';
import '../../screens/home_screen.dart';
import '../../widgets/global_background.dart';
import '../../providers/app_mode_provider.dart';
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';

/// Mind sekmesi: mevcut Zihin özellikleri olduğu gibi korunur.
/// "Akış" eski Zihin ana sayfası, "Kütüphane" eski Keşfet ekranıdır.
/// Üstteki seçici, kaldırılan Beden/Zihin düğmesinin yerindedir.
class MindTab extends StatefulWidget {
  const MindTab({super.key});

  @override
  State<MindTab> createState() => _MindTabState();
}

class _MindTabState extends State<MindTab> {
  int _view = 0;

  @override
  Widget build(BuildContext context) {
    final scope = EvenlyShellScope.maybeOf(context);
    return GlobalBackground(
      mode: AppMode.mind,
      child: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(index: _view, children: const [HomeScreen(), ExploreScreen()]),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page - 4, 0),
              child: Row(
                children: [
                  const SizedBox(width: 44),
                  Expanded(
                    child: Center(
                      child: _Segmented(
                        labels: ['ev.mind.flow'.tr(), 'ev.mind.library'.tr()],
                        index: _view,
                        onChanged: (i) => setState(() => _view = i),
                      ),
                    ),
                  ),
                  if (scope != null) EvProfileButton(onTap: scope.openProfile) else const SizedBox(width: 44),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const _Segmented({required this.labels, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? EvenlyColors.breath : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labels[i],
                          style: EvenlyText.caption.copyWith(
                            color: i == index ? const Color(0xFF2A1A08) : EvenlyColors.textBody,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
