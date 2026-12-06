import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../theme/evenly_theme.dart';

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
        gradient: RadialGradient(
          center: const Alignment(-0.9, -1.1),
          radius: 1.3,
          colors: [glow.withValues(alpha: 0.10), EvenlyColors.background],
        ),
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
  const EvTopBar({super.key, required this.title, this.overline, this.onProfile, this.trailing});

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
                if (overline != null) Text(overline!.toUpperCase(), style: EvenlyText.overline, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (overline != null) const SizedBox(height: 4),
                Text(title, style: EvenlyText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (onProfile != null) EvProfileButton(onTap: onProfile!),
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
          decoration: BoxDecoration(
            color: EvenlyColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: EvenlyColors.line),
          ),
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
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: gradient == null ? color : null,
          gradient: gradient,
          borderRadius: br,
          border: Border.all(color: borderColor ?? EvenlyColors.lineSoft),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: br,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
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
        Flexible(
          child: Text(label,
              style: EvenlyText.button.copyWith(color: fg), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ),
      ],
    );
    return Opacity(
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
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EvenlyText.caption.copyWith(color: selected ? EvenlyColors.text : EvenlyColors.textBody)),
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
            child: Text(label,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: EvenlyText.small.copyWith(color: color, fontWeight: FontWeight.w800)),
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
  const EvSectionHeader(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, EvenlySpace.section, EvenlySpace.page, 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: EvenlyText.heading, maxLines: 1, overflow: TextOverflow.ellipsis)),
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
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        color: color,
        backgroundColor: EvenlyColors.surfaceHigh,
      ),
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
  const EvPage(
      {super.key, this.title, required this.child, this.bottom, this.glow = EvenlyColors.move, this.actions, this.showBack = true});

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
                      Expanded(
                        child: Text(title ?? '', style: EvenlyText.subheading, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      ...?actions,
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
        bottomNavigationBar: bottom == null
            ? null
            : Container(
                decoration: const BoxDecoration(
                  color: EvenlyColors.background,
                  border: Border(top: BorderSide(color: EvenlyColors.lineSoft)),
                ),
                padding: EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 12 + MediaQuery.of(context).padding.bottom),
                child: bottom,
              ),
      ),
    );
  }
}

String evLang(BuildContext context) => context.locale.languageCode;

/// İçeriği hafif yukarı kayarak ve belirerek getirir. [delay] milisaniye.
/// Sistemde "animasyonları azalt" açıksa doğrudan gösterir.
class EvFadeIn extends StatefulWidget {
  final Widget child;
  final int delay;
  final double offset;
  const EvFadeIn({super.key, required this.child, this.delay = 0, this.offset = 16});

  @override
  State<EvFadeIn> createState() => _EvFadeInState();
}

class _EvFadeInState extends State<EvFadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _c.value = 1;
    } else if (widget.delay <= 0) {
      _c.forward();
    } else {
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: _a.value,
        child: Transform.translate(offset: Offset(0, widget.offset * (1 - _a.value)), child: child),
      ),
    );
  }
}
