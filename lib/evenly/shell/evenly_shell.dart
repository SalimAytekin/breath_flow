import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart' show EvEntranceScope;

export '../theme/evenly_theme.dart';
export '../today/today_tab.dart';
export '../progress/progress_tab.dart';
export '../mind/mind_tab.dart';
export '../../features/body/ui/body_tab.dart';

/// Sekmeler arası geçiş ve profil açma, her sekmeden erişilebilir.
class EvenlyShellScope extends InheritedWidget {
  final int currentTab;
  final void Function(int index) goTab;
  final VoidCallback openProfile;

  const EvenlyShellScope({
    super.key,
    required this.currentTab,
    required this.goTab,
    required this.openProfile,
    required super.child,
  });

  static EvenlyShellScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EvenlyShellScope>();

  @override
  bool updateShouldNotify(EvenlyShellScope old) => old.currentTab != currentTab;
}

/// Sekme sırası (UX V2): Today, Body, Mind, Progress. AI Koç ayrı bir sekme
/// değil; kamera desteği uygun seans kartında ve önizlemede sunulur.
///
/// Sekme indeksi hiçbir yerde kalıcı saklanmaz; eski adlarla gelen hedefler
/// (analitik, bağlantı) [byName] ile çözülür. Eski "coach" hedefi Body'ye gider.
abstract final class EvenlyTabs {
  static const today = 0;
  static const body = 1;
  static const mind = 2;
  static const progress = 3;

  /// Analitikte ve bağlantılarda kullanılan sekme adları (indeks sırasıyla).
  static const names = ['today', 'body', 'mind', 'progress'];

  /// Ada göre sekme; eski "coach" Body'ye (kamera desteği hareketlerde) taşındı.
  static int? byName(String name) => switch (name) {
        'today' => today,
        'body' || 'coach' => body,
        'mind' => mind,
        'progress' => progress,
        _ => null,
      };
}

class EvenlyNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const EvenlyNavBar({super.key, required this.currentIndex, required this.onTap});

  static const _items = [
    (Icons.wb_sunny_outlined, Icons.wb_sunny_rounded, 'ev.nav.today', EvenlyColors.move),
    (Icons.directions_run_outlined, Icons.directions_run_rounded, 'ev.nav.body', EvenlyColors.move),
    (Icons.spa_outlined, Icons.spa_rounded, 'ev.nav.mind', EvenlyColors.breath),
    (Icons.insights_outlined, Icons.insights_rounded, 'ev.nav.progress', EvenlyColors.move),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1B1916),
        border: Border(top: BorderSide(color: EvenlyColors.lineSoft)),
      ),
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: EvenlySpace.navHeight,
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(child: _NavItem(item: _items[i], selected: i == currentIndex, onTap: () => onTap(i))),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final (IconData, IconData, String, Color) item;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, activeIcon, key, accent) = item;
    final color = selected ? accent : EvenlyColors.textFaint;
    return Semantics(
      selected: selected,
      button: true,
      label: key.tr(),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(selected ? activeIcon : icon, color: color, size: 23),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  key.tr(),
                  maxLines: 1,
                  style: EvenlyText.small.copyWith(
                    fontSize: 11,
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profil ekranı sekme olarak tasarlandığı için itildiğinde geri düğmesi ekler.
class PushedProfile extends StatelessWidget {
  final Widget child;
  const PushedProfile({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Material(
              color: Colors.transparent,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, color: EvenlyColors.text),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sekme her yeniden görünür olduğunda içindeki [EvFadeIn] girişlerini yeniden
/// oynatır (sekmeler IndexedStack'te canlı kaldığı için durum korunur).
class EvTabEntrance extends StatefulWidget {
  final int tab;
  final Widget child;
  const EvTabEntrance({super.key, required this.tab, required this.child});

  @override
  State<EvTabEntrance> createState() => _EvTabEntranceState();
}

class _EvTabEntranceState extends State<EvTabEntrance> {
  final ValueNotifier<int> _replay = ValueNotifier(0);
  int? _last;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cur = EvenlyShellScope.maybeOf(context)?.currentTab;
    // İlk görünüşte EvFadeIn zaten oynar; sonraki dönüşlerde yeniden.
    if (_last != null && cur == widget.tab && _last != widget.tab) _replay.value++;
    _last = cur;
  }

  @override
  void dispose() {
    _replay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EvEntranceScope(replay: _replay, child: widget.child);
}
