import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../premium/premium_button.dart';
import '../theme/evenly_theme.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Evenly'nin ortak yapı taşları. Tüm yeni ekranlar bunları kullanır; renk ve
/// ölçüler yalnızca [EvenlyColors] / [EvenlySpace] üzerinden gelir.

/// Sıcak koyu zemin ve çok hafif bir ışık. Arka plan görseli yok, hızlı çizilir.
class EvBackground extends StatelessWidget {
  final Widget child;
  final Color glow;
  const EvBackground({super.key, required this.child, this.glow = EvenlyColors.move});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: EvenlyColors.background,
        gradient: RadialGradient(center: const Alignment(-0.9, -1.1), radius: 1.3, colors: [glow.withValues(alpha: 0.10), EvenlyColors.background]),
      ),
      child: child,
    );
  }
}

/// Sekme üst çubuğu: başlık (ve isteğe bağlı alt başlık) + profil düğmesi.
class EvTopBar extends StatelessWidget {
  final String title;
  final String? overline;
  final VoidCallback? onProfile;
  final Widget? trailing;

  /// Premium olmayan kullanıcıya sağ üstte Premium düğmesi.
  final bool premiumButton;
  const EvTopBar({super.key, required this.title, this.overline, this.onProfile, this.trailing, this.premiumButton = true});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page - 4, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null) Text(overline!.upperIn(context), style: EvenlyText.overline, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (overline != null) const SizedBox(height: 4),
                Text(title, style: EvenlyText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (premiumButton) const EvPremiumButton(),
          if (onProfile != null) ...[const SizedBox(width: 8), EvProfileButton(onTap: onProfile!)],
        ],
      ),
    );
  }
}

class EvProfileButton extends StatelessWidget {
  final VoidCallback onTap;
  const EvProfileButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'ev.nav.profile'.tr(),
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: EvenlyColors.surface, shape: BoxShape.circle, border: Border.all(color: EvenlyColors.line)),
          child: const Icon(Icons.person_outline_rounded, color: EvenlyColors.textBody, size: 22),
        ),
      ),
    );
  }
}

class EvCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double radius;
  final Gradient? gradient;
  const EvCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = EvenlyColors.surface,
    this.borderColor,
    this.onTap,
    this.radius = EvenlySpace.radiusCard,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    final card = Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: gradient == null ? color : null,
          gradient: gradient,
          borderRadius: br,
          border: Border.all(color: borderColor ?? EvenlyColors.lineSoft),
        ),
        child: InkWell(onTap: onTap, borderRadius: br, child: Padding(padding: padding, child: child)),
      ),
    );
    return onTap == null ? card : EvPressable(child: card);
  }
}

enum EvButtonKind { primary, secondary, ghost, coach, breath }

class EvButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EvButtonKind kind;
  final bool expand;
  const EvButton(this.label, {super.key, this.onPressed, this.icon, this.kind = EvButtonKind.primary, this.expand = true});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (kind) {
      EvButtonKind.primary => (EvenlyColors.move, EvenlyColors.onMove, Colors.transparent),
      EvButtonKind.coach => (EvenlyColors.coach, const Color(0xFF111A26), Colors.transparent),
      EvButtonKind.breath => (EvenlyColors.breath, const Color(0xFF261A0E), Colors.transparent),
      EvButtonKind.secondary => (EvenlyColors.surfaceHigh, EvenlyColors.text, EvenlyColors.line),
      EvButtonKind.ghost => (Colors.transparent, EvenlyColors.textBody, Colors.transparent),
    };
    final disabled = onPressed == null;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
        Flexible(child: Text(label, style: EvenlyText.button.copyWith(color: fg), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
      ],
    );
    return EvPressable(
      enabled: !disabled,
      scale: 0.96,
      child: Opacity(
        opacity: disabled ? 0.45 : 1,
        child: Material(
          color: bg,
          shape: StadiumBorder(side: BorderSide(color: border)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: EvenlySpace.buttonHeight),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12), child: Center(widthFactor: 1, heightFactor: 1, child: child)),
            ),
          ),
        ),
      ),
    );
  }
}

class EvChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color accent;
  const EvChip(this.label, {super.key, this.selected = false, this.onTap, this.icon, this.accent = EvenlyColors.move});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: Material(
        color: selected ? accent.withValues(alpha: 0.18) : EvenlyColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? accent : EvenlyColors.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 16, color: selected ? accent : EvenlyColors.textMuted), const SizedBox(width: 6)],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EvenlyText.caption.copyWith(color: selected ? EvenlyColors.text : EvenlyColors.textBody),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Küçük etiket: "Beta · doğrulanmadı", "Premium", "Ücretsiz" vb.
/// Fotoğraf üstünde okunur, dolu etiket (ör. "Premium", "Ücretsiz başla").
class EvPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color onColor;
  final IconData? icon;
  const EvPill(this.label, {super.key, required this.color, required this.onColor, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: onColor), const SizedBox(width: 4)],
          Text(label, maxLines: 1, style: EvenlyText.small.copyWith(color: onColor, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class EvTag extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const EvTag(this.label, {super.key, this.color = EvenlyColors.move, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 4)],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: EvenlyText.small.copyWith(color: color, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class EvSectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? subtitle;
  const EvSectionHeader(this.title, {super.key, this.action, this.onAction, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, EvenlySpace.section, EvenlySpace.page, 12),
      child: Row(
        children: [
          Expanded(
            child: subtitle == null
                ? Text(title, style: EvenlyText.heading, maxLines: 1, overflow: TextOverflow.ellipsis)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: EvenlyText.heading, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(subtitle!, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: EvenlyColors.move, padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Text(action!, style: EvenlyText.caption.copyWith(color: EvenlyColors.move)),
            ),
        ],
      ),
    );
  }
}

/// Bilgi satırı: ikon + metin. Seans özetleri ve kartlarda.
class EvMeta extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final int maxLines;
  const EvMeta(this.icon, this.text, {super.key, this.color = EvenlyColors.textMuted, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Padding(padding: EdgeInsets.only(top: maxLines > 1 ? 2 : 0), child: Icon(icon, size: 15, color: color)),
        const SizedBox(width: 5),
        Flexible(child: Text(text, style: EvenlyText.small.copyWith(color: color), maxLines: maxLines, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

/// İnce ilerleme çubuğu.
class EvProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const EvProgressBar(this.value, {super.key, this.color = EvenlyColors.move, this.height = 6});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(value: value.clamp(0, 1), minHeight: height, color: color, backgroundColor: EvenlyColors.surfaceHigh),
    );
  }
}

/// İtilen ekranlar için geri düğmeli basit iskelet.
class EvPage extends StatelessWidget {
  final String? title;
  final Widget child;
  final Widget? bottom;
  final Color glow;
  final List<Widget>? actions;

  /// Geri oku; uygulamanın ilk ekranında (dönülecek sayfa yokken) gizlenir.
  final bool showBack;
  const EvPage({super.key, this.title, required this.child, this.bottom, this.glow = EvenlyColors.move, this.actions, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        backgroundColor: EvenlyColors.background,
        body: EvBackground(
          glow: glow,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: [
                      if (showBack)
                        IconButton(
                          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded, color: EvenlyColors.text),
                        )
                      else
                        const SizedBox(width: 48, height: 48),
                      Expanded(child: Text(title ?? '', style: EvenlyText.subheading, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ...?actions,
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
        bottomNavigationBar:
            bottom == null
                ? null
                : Container(
                  decoration: const BoxDecoration(color: EvenlyColors.background, border: Border(top: BorderSide(color: EvenlyColors.lineSoft))),
                  padding: EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 12 + MediaQuery.of(context).padding.bottom),
                  child: bottom,
                ),
      ),
    );
  }
}

String evLang(BuildContext context) => context.locale.languageCode;

/// "Animasyonları azalt" açık mı?
bool evReduceMotion(BuildContext context) => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// Altındaki [EvFadeIn]'lerin girişi yeniden oynatması için sinyal (ör. sekme
/// yeniden görünür olunca). Değer her arttığında girişler baştan oynar.
class EvEntranceScope extends InheritedNotifier<ValueNotifier<int>> {
  const EvEntranceScope({super.key, required ValueNotifier<int> replay, required super.child}) : super(notifier: replay);

  static ValueNotifier<int>? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EvEntranceScope>()?.notifier;
}

/// İçeriği hafif yukarı kayarak ve belirerek getirir. [delay] milisaniye.
/// Sistemde "animasyonları azalt" açıksa doğrudan gösterir. Gecikme de aynı
/// denetleyicinin içinde (zamanlayıcı yok), bu yüzden test ve dispose güvenli.
class EvFadeIn extends StatefulWidget {
  final Widget child;
  final int delay;
  final double offset;
  const EvFadeIn({super.key, required this.child, this.delay = 0, this.offset = 16});

  /// Liste öğeleri için kademeli gecikme; uzun listelerde [cap] sonrası beklemez.
  static int stagger(int index, {int step = 60, int cap = 6}) => (index < cap ? index : cap) * step;

  @override
  State<EvFadeIn> createState() => _EvFadeInState();
}

class _EvFadeInState extends State<EvFadeIn> with SingleTickerProviderStateMixin {
  static const _ms = 520;
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: _ms + widget.delay.clamp(0, 2000)));
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Interval(widget.delay.clamp(0, 2000) / (_ms + widget.delay.clamp(0, 2000)), 1, curve: Curves.easeOutCubic),
  );
  ValueNotifier<int>? _replay;
  bool _started = false;

  void _play() {
    if (!mounted) return;
    if (evReduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = EvEntranceScope.maybeOf(context);
    if (r != _replay) {
      _replay?.removeListener(_play);
      _replay = r?..addListener(_play);
    }
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void dispose() {
    _replay?.removeListener(_play);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (_, child) => Opacity(opacity: _a.value, child: Transform.translate(offset: Offset(0, widget.offset * (1 - _a.value)), child: child)),
    );
  }
}

/// Bir listenin öğelerini sırayla getirir (boşluklar sarılmaz).
List<Widget> evStaggered(List<Widget> children, {int step = 60, int cap = 7}) {
  var n = 0;
  return [
    for (final c in children) c is SizedBox && c.child == null ? c : EvFadeIn(delay: EvFadeIn.stagger(n++, step: step, cap: cap), child: c),
  ];
}

/// Basınca hafifçe küçülür (dokunma geri bildirimi). Kaydırma başlarsa ya da
/// dokunma iptal olursa geri döner; içteki InkWell'in dokunmasını engellemez.
class EvPressable extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double scale;
  const EvPressable({super.key, required this.child, this.enabled = true, this.scale = 0.97});

  @override
  State<EvPressable> createState() => _EvPressableState();
}

class _EvPressableState extends State<EvPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || evReduceMotion(context)) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(scale: _down ? widget.scale : 1, duration: Duration(milliseconds: _down ? 90 : 160), curve: Curves.easeOut, child: widget.child),
    );
  }
}

/// Sayının sayarak artması (dakika, kcal, test sonucu).
class EvCountUp extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String Function(int v)? format;
  final TextAlign? textAlign;
  const EvCountUp(this.value, {super.key, this.style, this.format, this.textAlign});

  @override
  Widget build(BuildContext context) {
    final still = evReduceMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? value.toDouble() : 0, end: value.toDouble()),
      duration: still ? Duration.zero : Duration(milliseconds: (400 + value.abs().clamp(0, 60) * 12)),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) {
        final n = v.round();
        return Text(format?.call(n) ?? '$n', style: style, textAlign: textAlign, semanticsLabel: format?.call(value) ?? '$value');
      },
    );
  }
}

/// Evenly sayfa geçişi: yeni sayfa hafif yukarı kayarak belirir, alttaki
/// hafifçe geri çekilir. iOS'ta sistemin kaydırarak geri dönme hareketi
/// korunur; "animasyonları azalt" açıksa geçiş yok.
class EvPageRoute<T> extends MaterialPageRoute<T> {
  EvPageRoute({required super.builder, super.settings, super.fullscreenDialog});

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    if (evReduceMotion(context)) return child;
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return super.buildTransitions(context, animation, secondaryAnimation, child);
    }
    final a = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final back = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic);
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 0.96).animate(back),
      child: FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(a), child: child)),
    );
  }
}
