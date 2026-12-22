import 'package:flutter/material.dart';

import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart' show EvEntranceScope;

export '../theme/evenly_theme.dart';
export 'evenly_nav_bar.dart';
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

/// Sekmeler canlı kalır (kaydırma ve durum korunur) ama görünmeyenlerin
/// animasyonları durur: arkadaki sekme kare üretip pil harcamaz.
class EvenlyTabStack extends StatelessWidget {
  final int index;
  final List<Widget> children;
  const EvenlyTabStack({super.key, required this.index, required this.children});

  @override
  Widget build(BuildContext context) => IndexedStack(
        index: index,
        children: [for (final (i, c) in children.indexed) TickerMode(enabled: i == index, child: c)],
      );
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
