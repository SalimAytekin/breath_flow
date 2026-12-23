import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/analytics/analytics_service.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// Tanıtımın bir sayfası. Üst yarıda ya gerçek bir görsel ([art]) ya da canlı
/// bir bileşen ([visual]) durur; altında kısa başlık, bir cümle ve en çok üç
/// madde. Metin her zaman Flutter tarafından çizilir (çeviri için).
@immutable
class EvIntroPage {
  final AssetSlot? art;
  final WidgetBuilder? visual;

  /// Verilirse [visual] ekrana ve üst boşluğa göre bu yükseklikte ve karartılmadan çizilir;
  /// metin görselin altında başlar (kurulum fotoğrafı: kişi ve telefon bütün kalır).
  final double Function(Size screen, double top)? visualHeight;
  final String overline;
  final String title;
  final String body;
  final List<(IconData, String)> points;

  const EvIntroPage({this.art, this.visual, this.visualHeight, required this.overline, required this.title, required this.body, this.points = const []})
      : assert(art != null || visual != null);
}

/// Son sayfadaki ek eylem (ör. "1 dakikalık nefese başla").
@immutable
class EvIntroCta {
  final String label;
  final IconData? icon;
  final void Function(BuildContext context) onTap;
  const EvIntroCta({required this.label, required this.onTap, this.icon});
}

@immutable
class EvIntroSpec {
  final String id;
  final Color accent;
  final List<EvIntroPage> pages;
  final EvIntroCta? cta;
  const EvIntroSpec({required this.id, required this.accent, required this.pages, this.cta});
}

/// Ekranlara ilk girişte bir kez gösterilen, atlanabilir tanıtımlar.
abstract final class EvIntro {
  /// Metinler ciddi biçimde değişirse artırılır; herkes tanıtımı yeniden görür.
  static const version = 1;
  static String key(String id) => 'ev_intro_seen_v${version}_$id';

  static bool _showing = false;

  static Future<bool> seen(String id) async => (await SharedPreferences.getInstance()).getBool(key(id)) ?? false;

  /// Daha önce görülmediyse tanıtımı açar. Görüldü bilgisi açılırken yazılır:
  /// uygulama yarıda kapansa da aynı tanıtım ikinci kez çıkmaz.
  static Future<void> maybeShow(BuildContext context, EvIntroSpec spec) async {
    if (_showing) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(key(spec.id)) ?? false) return;
    if (!context.mounted) return;
    _showing = true;
    try {
      await prefs.setBool(key(spec.id), true);
      if (!context.mounted) return;
      final cta = await Navigator.of(context).push<bool>(_route(spec));
      if (cta == true && context.mounted) spec.cta?.onTap(context);
    } finally {
      _showing = false;
    }
  }

  /// Yardım olarak yeniden açar (görüldü bilgisine bakmadan).
  static Future<void> show(BuildContext context, EvIntroSpec spec) async {
    if (_showing) return;
    _showing = true;
    try {
      final cta = await Navigator.of(context).push<bool>(_route(spec));
      if (cta == true && context.mounted) spec.cta?.onTap(context);
    } finally {
      _showing = false;
    }
  }

  static PageRouteBuilder<bool> _route(EvIntroSpec spec) => PageRouteBuilder<bool>(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => Theme(data: EvenlyTheme.dark, child: EvIntroScreen(spec: spec)),
        transitionsBuilder: (_, a, __, child) {
          final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: c,
            child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(c), child: child),
          );
        },
      );
}

class EvIntroScreen extends StatefulWidget {
  final EvIntroSpec spec;
  const EvIntroScreen({super.key, required this.spec});

  @override
  State<EvIntroScreen> createState() => _EvIntroScreenState();
}

class _EvIntroScreenState extends State<EvIntroScreen> {
  final _pager = PageController();
  int _page = 0;
  bool _ended = false;

  EvIntroSpec get _spec => widget.spec;
  bool get _last => _page == _spec.pages.length - 1;

  @override
  void initState() {
    super.initState();
    _logStep(0);
  }

  @override
  void dispose() {
    if (!_ended) _log('intro_end', {'action': 'back'});
    _pager.dispose();
    super.dispose();
  }

  void _log(String name, Map<String, Object> p) =>
      AnalyticsService.instance.logEvent(name, {'intro': _spec.id, 'step': _page + 1, 'of': _spec.pages.length, ...p});

  void _logStep(int i) => AnalyticsService.instance.logEvent('intro_step', {'intro': _spec.id, 'step': i + 1, 'of': _spec.pages.length});

  void _close(String action, {bool cta = false}) {
    if (_ended) return;
    _ended = true;
    _log('intro_end', {'action': action});
    Navigator.of(context).pop(cta);
  }

  void _next() {
    if (_last) return _close('done');
    if (MediaQuery.disableAnimationsOf(context)) {
      _pager.jumpToPage(_pager.page!.round() + 1);
    } else {
      _pager.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    }
  }

  EvButtonKind get _kind {
    if (_spec.accent == EvenlyColors.breath) return EvButtonKind.breath;
    if (_spec.accent == EvenlyColors.coach) return EvButtonKind.coach;
    return EvButtonKind.primary;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final cta = _spec.cta;
    return Scaffold(
      backgroundColor: EvenlyColors.background,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pager,
            itemCount: _spec.pages.length,
            onPageChanged: (i) {
              setState(() => _page = i);
              _logStep(i);
            },
            itemBuilder: (_, i) => _IntroPageView(page: _spec.pages[i], accent: _spec.accent, active: i == _page),
          ),
          // Atla
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 6, 10, 0),
                child: _GlassButton(label: 'ev.intro.skip'.tr(), onTap: () => _close('skip')),
              ),
            ),
          ),
          // Alt: sayfa göstergesi + düğmeler
          Positioned(
            left: EvenlySpace.page,
            right: EvenlySpace.page,
            bottom: bottom + 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_spec.pages.length > 1) ...[
                  _Dots(count: _spec.pages.length, index: _page, color: _spec.accent),
                  const SizedBox(height: 18),
                ],
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _last && cta != null
                      ? Column(
                          key: const ValueKey('cta'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            EvButton(cta.label, icon: cta.icon, kind: _kind, onPressed: () => _close('cta', cta: true)),
                            const SizedBox(height: 6),
                            EvButton('ev.intro.later'.tr(), kind: EvButtonKind.ghost, onPressed: () => _close('done')),
                          ],
                        )
                      : EvButton(
                          key: ValueKey(_last),
                          _last ? 'ev.intro.start'.tr() : 'ev.intro.next'.tr(),
                          icon: _last ? null : Icons.arrow_forward_rounded,
                          kind: _kind,
                          onPressed: _next,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroPageView extends StatelessWidget {
  final EvIntroPage page;
  final Color accent;
  final bool active;
  const _IntroPageView({required this.page, required this.accent, required this.active});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // Fotoğraf zemine erir; metin onun söndüğü yerde başlar, düğmelere yaklaşmaz.
        final clear = page.visualHeight?.call(c.biggest, MediaQuery.paddingOf(context).top);
        final artH = clear ?? (c.maxHeight * (page.points.length >= 3 ? 0.52 : 0.58)).clamp(220.0, 620.0);
        final foot = 134 + MediaQuery.paddingOf(context).bottom;
        const base = EvenlyColors.background;
        return Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: artH,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  page.visual != null
                      ? page.visual!(context)
                      : ClipRect(child: _KenBurns(active: active, focal: page.art!.focal, child: EvArt(page.art!, fallback: accent))),
                  // Kurulum fotoğrafı karartılmaz.
                  if (clear == null) Positioned.fill(
                    bottom: -1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.16, 0.5, 0.74, 0.9, 1],
                          colors: [
                            for (final a in const [0.5, 0.0, 0.0, 0.5, 0.92, 1.0]) base.withValues(alpha: a),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              bottom: foot,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(GlassSpace.page + 4, clear == null ? artH * 0.84 : artH + 4, GlassSpace.page + 4, 12),
                child: _Reveal(
                  active: active,
                  children: [
                    Text(page.title, style: GlassType.hero.copyWith(fontSize: clear != null && c.maxHeight < 700 ? 24 : 30)),
                    const SizedBox(height: 10),
                    Text(page.body, style: GlassType.body.copyWith(fontSize: 16)),
                    if (page.points.isNotEmpty) const SizedBox(height: 18),
                    for (final (icon, text) in page.points)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Icon(icon, size: 24, color: accent),
                            const SizedBox(width: 14),
                            Expanded(child: Text(text, style: GlassType.strong(15))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Görsel üzerinde çok yavaş yakınlaşma: sabit fotoğrafa canlılık katar.
class _KenBurns extends StatefulWidget {
  final Widget child;
  final bool active;
  final Alignment focal;
  const _KenBurns({required this.child, required this.active, required this.focal});

  @override
  State<_KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<_KenBurns> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 14));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_KenBurns old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.active && !still) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.scale(
          scale: 1.0 + 0.07 * Curves.easeInOut.transform(_c.value),
          alignment: widget.focal,
          child: child,
        ),
        child: widget.child,
      );
}

/// Sayfa görünür olduğunda metin satırları sırayla, hafifçe yukarı kayarak gelir.
class _Reveal extends StatefulWidget {
  final bool active;
  final List<Widget> children;
  const _Reveal({required this.active, required this.children});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  bool _started = false;

  void _play() => MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward(from: 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && widget.active) _play();
    _started = true;
  }

  @override
  void didUpdateWidget(_Reveal old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _play();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.children.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < n; i++)
          AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              final start = (i / n) * 0.5;
              final t = Curves.easeOutCubic.transform(((_c.value - start) / 0.5).clamp(0.0, 1.0));
              return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child));
            },
            child: widget.children[i],
          ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;
  final Color color;
  const _Dots({required this.count, required this.index, required this.color});

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${index + 1} / $count',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == index ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == index ? color : EvenlyColors.textFaint.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      );
}

/// Görselin üstünde okunabilen yarı saydam "Atla" düğmesi.
class _GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _GlassButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: EvenlyColors.background.withValues(alpha: 0.45),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Text(label, style: EvenlyText.caption.copyWith(color: EvenlyColors.text)),
          ),
        ),
      );
}
