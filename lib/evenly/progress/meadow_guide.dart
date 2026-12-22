import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../glass/evenly_glass.dart';
import '../shell/evenly_shell.dart';

/// Çayırın açıklamaları bu açılışta açık mı? Karar yalnız İlerleme sekmesi
/// açılırken verilir: kullanıcı ekrana bakarken açıklamalar kendiliğinden kapanmaz.
///
/// İlk [showings] açılışta açıktır. Kullanıcı çayıra (ya da bilgi simgesine)
/// dokunduysa bir sonraki açılıştan itibaren kapalı gelir. Yalnız bu cihazda tutulur.
class MeadowGuide extends StatefulWidget {
  static const showings = 2;
  static const openingsKey = 'ev_meadow_guide_openings', exploredKey = 'ev_meadow_guide_explored';

  /// Çayır gösteriliyor mu (antrenmanı olmayan kullanıcının açılışı sayılmaz).
  final bool shown;
  final Widget child;
  const MeadowGuide({super.key, required this.shown, required this.child});

  static MeadowGuideModel of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_GuideScope>()!.notifier!;

  @override
  State<MeadowGuide> createState() => _MeadowGuideState();
}

class MeadowGuideModel extends ChangeNotifier {
  bool _open = false;
  bool get open => _open;

  /// Kullanıcının kendi dokunuşu: açılıp kapanma hareketle gösterilir. Açılışta
  /// verilen karar hareketsizdir.
  bool get animate => _animate;
  bool _animate = false;

  void _decide(bool open) {
    _animate = false;
    _open = open;
    notifyListeners();
  }

  void toggle() {
    _animate = true;
    _open = !_open;
    explored();
    notifyListeners();
  }

  /// Bir haftaya dokunuldu ya da çayır sürüklendi.
  Future<void> explored() async => (await SharedPreferences.getInstance()).setBool(MeadowGuide.exploredKey, true);
}

class _GuideScope extends InheritedNotifier<MeadowGuideModel> {
  const _GuideScope({required super.notifier, required super.child});
}

class _MeadowGuideState extends State<MeadowGuide> {
  final _model = MeadowGuideModel();
  bool _viewing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _check();
  }

  @override
  void didUpdateWidget(MeadowGuide old) {
    super.didUpdateWidget(old);
    _check();
  }

  void _check() {
    final tab = EvenlyShellScope.maybeOf(context)?.currentTab;
    final viewing = widget.shown && (tab == null || tab == EvenlyTabs.progress);
    if (viewing && !_viewing) _opened();
    _viewing = viewing;
  }

  Future<void> _opened() async {
    final prefs = await SharedPreferences.getInstance();
    final before = prefs.getInt(MeadowGuide.openingsKey) ?? 0;
    if (before < MeadowGuide.showings) prefs.setInt(MeadowGuide.openingsKey, before + 1);
    if (mounted) _model._decide(before < MeadowGuide.showings && !(prefs.getBool(MeadowGuide.exploredKey) ?? false));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GuideScope(notifier: _model, child: widget.child);
}

/// Açıklamaları yerinde açıp kapatan bilgi simgesi: küçük görünür, 48 dp dokunulur.
class MeadowGuideButton extends StatelessWidget {
  const MeadowGuideButton({super.key});

  static const touch = 48.0;

  @override
  Widget build(BuildContext context) {
    final guide = MeadowGuide.of(context);
    void tap() {
      GlassHaptics.selection();
      guide.toggle();
    }

    return Semantics(
      container: true,
      button: true,
      expanded: guide.open,
      label: 'ev.progress.chartHelp'.tr(),
      onTap: tap,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: touch,
        child: Material(
          type: MaterialType.transparency,
          child: GlassTouch(
            borderRadius: BorderRadius.circular(touch / 2),
            onTap: tap,
            child: Center(
              child: Icon(
                guide.open ? Icons.info_rounded : Icons.info_outline_rounded,
                size: 20,
                color: guide.open ? GlassColors.mintText : GlassType.soft.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
