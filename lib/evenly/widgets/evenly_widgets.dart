import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart' show SizedAssetImage;
import '../glass/evenly_glass.dart';
import '../premium/premium_button.dart';
import 'glass_header.dart';
import '../theme/evenly_theme.dart';
import 'package:breathe_flow/utils/locale_case.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Evenly'nin ortak yapı taşları. Tüm yeni ekranlar bunları kullanır; renk ve
/// ölçüler yalnızca [EvenlyColors] / [EvenlySpace] üzerinden gelir.

/// Sayfa zemininin havası. Hepsi aynı koyu orman ailesinden: [forest] hareket
/// ve hesap ekranları, [ember] nefes ve sesler (alçak amber ışık), [night] uyku.
enum EvMood { forest, ember, night }

/// Durağan zemin: bir kez çizilir, görsel dosyası ve bulanıklık yok.
class EvBackground extends StatelessWidget {
  final Widget child;
  final EvMood mood;
  const EvBackground({super.key, required this.child, this.mood = EvMood.forest});

  @override
  Widget build(BuildContext context) =>
      mood == EvMood.forest
          ? GlassAtmosphere(child: child)
          : Stack(fit: StackFit.expand, children: [RepaintBoundary(child: CustomPaint(painter: _MoodPainter(mood), isComplex: true)), child]);
}

class _MoodPainter extends CustomPainter {
  final EvMood mood;
  const _MoodPainter(this.mood);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final night = mood == EvMood.night;
    canvas.clipRect(r);
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.4, 1],
          colors:
              night
                  ? const [Color(0xFF182536), Color(0xFF111C24), Color(0xFF0C1518)]
                  : const [Color(0xFF1F2A1F), Color(0xFF141F18), Color(0xFF0F1914)],
        ).createShader(r),
    );
    void light(double x, double y, double rx, double ry, double turn, Color c, double alpha) {
      final radius = size.width * rx;
      canvas.save();
      canvas.translate(size.width * x, size.height * y);
      canvas.rotate(turn);
      canvas.scale(1, ry / rx);
      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              for (final k in const [1.0, 0.78, 0.38, 0.1, 0.0]) c.withValues(alpha: alpha * k),
            ],
            stops: const [0, 0.25, 0.55, 0.8, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
      );
      canvas.restore();
    }

    final warm = night ? const Color(0xFF3C5578) : const Color(0xFF7A5630);
    final deep = night ? const Color(0xFF243B52) : GlassColors.glowDeep;
    light(0.05, 0.0, 0.95, 0.55, 0.4, warm, night ? 0.55 : 0.50);
    light(1.0, 0.30, 0.6, 0.5, 0.3, deep, 0.5);
    light(-0.02, 0.55, 0.55, 0.5, 0.8, deep, 0.42);
    light(0.95, 0.88, 0.7, 0.42, -0.3, warm, night ? 0.28 : 0.30);
  }

  @override
  bool shouldRepaint(_MoodPainter old) => old.mood != mood;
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

/// Bir bilgi grubunun yüzeyi. Yalnız gruplama gerektiğinde kullanılır; kart
/// içine kart konmaz. Ton [color]'dan gelir: [EvenlyColors.surfaceBreath] amber,
/// [EvenlyColors.surfaceMove] nane, ötekiler yalın cam.
class EvCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double radius;
  const EvCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = EvenlyColors.surface,
    this.borderColor,
    this.onTap,
    this.radius = EvenlySpace.radiusCard,
  });

  @override
  Widget build(BuildContext context) {
    final tone = switch (color) {
      EvenlyColors.surfaceBreath => GlassTone.amber,
      EvenlyColors.surfaceMove => GlassTone.mint,
      _ => GlassTone.clear,
    };
    final panel = GlassPanel(padding: padding, radius: radius, tone: tone, shadow: false, onTap: onTap, child: child);
    if (borderColor == null) return panel;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), border: Border.all(color: borderColor!)),
      child: panel,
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
    if (kind == EvButtonKind.ghost) return EvTextButton(label, icon: icon, onPressed: onPressed);
    return GlassButton(
      label,
      icon: icon,
      onPressed: onPressed,
      expand: expand,
      kind: switch (kind) {
        EvButtonKind.breath => GlassButtonKind.amber,
        EvButtonKind.secondary => GlassButtonKind.quiet,
        _ => GlassButtonKind.primary,
      },
    );
  }
}

/// Zeminsiz metin düğmesi: ikincil ve vazgeçme eylemleri. En az 48 dp.
class EvTextButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  const EvTextButton(this.label, {super.key, this.icon, this.onPressed, this.color = EvenlyColors.textBody});

  @override
  Widget build(BuildContext context) {
    final off = onPressed == null;
    return Semantics(
      button: true,
      enabled: !off,
      child: Opacity(
        opacity: off ? 0.45 : 1,
        child: GlassTouch(
          borderRadius: BorderRadius.circular(24),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 20, color: color), const SizedBox(width: 8)],
                  Flexible(child: Text(label, textAlign: TextAlign.center, style: EvenlyText.bodyStrong.copyWith(color: color))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seçim hapı: seçili olan nane (ya da [accent]) ışıkla, ötekiler çizgisiz.
class EvChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color accent;
  const EvChip(this.label, {super.key, this.selected = false, this.onTap, this.icon, this.accent = EvenlyColors.move});

  @override
  Widget build(BuildContext context) {
    const br = BorderRadius.all(Radius.circular(21));
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: br,
          color: selected ? accent.withValues(alpha: 0.22) : const Color(0x12EDF5EF),
          border: Border.all(color: selected ? accent.withValues(alpha: 0.85) : const Color(0x14EDF5EF)),
        ),
        child: GlassTouch(
          borderRadius: br,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 17, color: selected ? accent : EvenlyColors.textMuted), const SizedBox(width: 7)],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GlassType.strong(13.5).copyWith(color: selected ? EvenlyColors.text : EvenlyColors.textBody),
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
          Text(label, maxLines: 1, style: GlassType.strong(12).copyWith(color: onColor)),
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
      decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 4)],
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: GlassType.strong(12).copyWith(color: color))),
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
  Widget build(BuildContext context) => GlassSection(title, subtitle: subtitle, action: action, onAction: onAction);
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
      child: LinearProgressIndicator(value: value.clamp(0, 1), minHeight: height, color: color, backgroundColor: GlassColors.trackOff),
    );
  }
}

/// İtilen ekranların iskeleti: geri düğmesi, başlık, içerik ve altta sabit eylem.
///
/// Alt eylemin kutusu ve çizgisi yok; içerik ona doğru yumuşakça söner.
/// [scene]: üstte zemine eriyen isteğe bağlı fotoğraf (içerik onun üstünden kayar).
class EvPage extends StatelessWidget {
  final String? title;
  final Widget child;
  final Widget? bottom;
  final Color glow;
  final EvMood? mood;
  final Widget? scene;
  final List<Widget>? actions;

  /// İçerik üst çubuğun arkasından başlar (tepede görsel olan sayfalar). İçerik
  /// ilk satırını [barHeight] + güvenli alan kadar aşağıdan başlatır.
  final bool behindBar;
  static const barHeight = 56.0;

  /// Geri oku; uygulamanın ilk ekranında (dönülecek sayfa yokken) gizlenir.
  final bool showBack;
  const EvPage({
    super.key,
    this.title,
    required this.child,
    this.bottom,
    this.glow = EvenlyColors.move,
    this.mood,
    this.scene,
    this.actions,
    this.behindBar = false,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final m = mood ?? (glow == EvenlyColors.breath ? EvMood.ember : EvMood.forest);
    final base = m == EvMood.night ? const Color(0xFF0C1518) : const Color(0xFF0F1A15);
    final bar = Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded, color: EvenlyColors.text),
            )
          else
            const SizedBox(width: 8, height: 48),
          const SizedBox(width: 2),
          Expanded(
            child: Semantics(header: true, child: WordText(title ?? '', style: GlassType.strong(17).copyWith(height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis)),
          ),
          ...?actions,
        ],
      ),
    );
    Widget fade(bool top, double h, double alpha) => Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      height: h,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.bottomCenter : Alignment.topCenter,
              end: top ? Alignment.topCenter : Alignment.bottomCenter,
              colors: [base.withValues(alpha: 0), base.withValues(alpha: alpha)],
            ),
          ),
        ),
      ),
    );
    // Alt düğme yoksa liste sistemin gezinme çubuğunun altında bitmez.
    final content = bottom == null ? SafeArea(top: false, left: false, right: false, child: child) : Stack(children: [Positioned.fill(child: child), fade(false, 28, 0.9)]);
    final body =
        behindBar
            ? _BehindBar(
              base: base,
              content: content,
              fade: fade(true, MediaQuery.paddingOf(context).top + barHeight, 0.72),
              bar: SafeArea(bottom: false, child: bar),
            )
            : SafeArea(bottom: false, child: Column(children: [bar, Expanded(child: content)]));
    return Theme(
      data: EvenlyTheme.dark,
      child: EvBackground(
        mood: m,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: scene == null ? body : Stack(fit: StackFit.expand, children: [Positioned(top: 0, left: 0, right: 0, child: scene!), body]),
          bottomNavigationBar:
              bottom == null
                  ? null
                  : ColoredBox(
                    color: base.withValues(alpha: 0.9),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(EvenlySpace.page, 6, EvenlySpace.page, 12 + MediaQuery.of(context).padding.bottom),
                      child: bottom,
                    ),
                  ),
        ),
      ),
    );
  }
}

/// "21 Ara, 18:00"; gün ve ay sırası dilin kendi kuralına göre.
String evDateTime(DateTime d, String locale) => '${DateFormat.MMMd(locale).format(d)}, ${DateFormat('HH:mm').format(d)}';

/// Bir ondalıklı sayı, dilin ayırıcısıyla ("71,5"); tam sayıda ondalık yazılmaz.
String evNumber(double v, String locale) => NumberFormat('0.#', locale).format(v);

/// Arkasından içerik geçen üst çubuk: tepede saydamdır, kaydırdıkça zemin
/// rengine döner; başlıkla altından geçen metin üst üste okunmaz.
class _BehindBar extends StatefulWidget {
  final Widget content, fade, bar;
  final Color base;
  const _BehindBar({required this.content, required this.fade, required this.bar, required this.base});

  @override
  State<_BehindBar> createState() => _BehindBarState();
}

class _BehindBarState extends State<_BehindBar> {
  final _solid = ValueNotifier<double>(0);

  @override
  void dispose() {
    _solid.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollMetrics m) {
    if (m.axis == Axis.vertical) _solid.value = ((m.pixels - 24) / 96).clamp(0.0, 1.0);
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: NotificationListener<ScrollUpdateNotification>(onNotification: (n) => n.depth == 0 && _onScroll(n.metrics), child: widget.content),
      ),
      widget.fade,
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: ValueListenableBuilder<double>(
          valueListenable: _solid,
          builder: (_, v, child) => ColoredBox(color: widget.base.withValues(alpha: 0.96 * v), child: child),
          child: widget.bar,
        ),
      ),
    ],
  );
}

/// Ekranın üstünden zemine eriyen doğa fotoğrafı (dekoratif). Çarpma tonuyla
/// yeşile bağlanır, altı [base] rengine karışır; ek katman açılmaz.
class EvScene extends StatelessWidget {
  final String path;
  final double height;
  final Alignment alignment;

  /// Fotoğrafın üstüne, aynı ton ve sönme maskesiyle çizilen içerik (ör. sessiz video).
  final Widget? overlay;
  const EvScene(this.path, {super.key, this.height = 380, this.alignment = Alignment.topCenter, this.overlay});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      // Fotoğraf saydama söner: altındaki zemin ne olursa olsun kenar görünmez.
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback:
            (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.3, 0.52, 0.7, 0.86, 1],
              colors: [Color(0xFF000000), Color(0xC2000000), Color(0x66000000), Color(0x1F000000), Color(0x00000000)],
            ).createShader(r),
        // 1 px pay: kesirli yükseklikte maskenin dışında ince çizgi kalmasın.
        child: Padding(
          padding: const EdgeInsets.only(bottom: 1),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SizedAssetImage(path, alignment: alignment, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              if (overlay != null) overlay!,
              const DecoratedBox(
                decoration: BoxDecoration(
                  backgroundBlendMode: BlendMode.multiply,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.3, 0.6, 0.9],
                    colors: [Color(0xFF6A766D), Color(0xFF98A399), Color(0xFF8E998F), Color(0xFF4F5E54)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Kaydırılan sayfanın başında sahne fotoğrafı ve fotoğrafın eridiği yerden başlayan metin.
/// [EvPage.behindBar] ile kullanılır.
class EvSceneHeader extends StatelessWidget {
  final String path;
  final double height;
  final Alignment alignment;

  /// Metnin başladığı yer (fotoğraf yüksekliğinin oranı).
  final double textFrom;
  final Widget child;
  const EvSceneHeader(this.path, {super.key, required this.height, this.alignment = Alignment.topCenter, this.textFrom = 0.6, required this.child});

  /// Ekrana göre fotoğraf yüksekliği: küçük ekranda içerik geç kalmaz.
  static double fit(BuildContext context, {double share = 0.4, double max = 380}) => (MediaQuery.sizeOf(context).height * share).clamp(220.0, max);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      EvScene(path, height: height, alignment: alignment),
      Padding(
        padding: EdgeInsets.fromLTRB(EvenlySpace.page, height * textFrom, EvenlySpace.page, 0),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ],
  );
}

/// Tüm metin alanlarının ortak görünümü: koyu cam zemin, ince kenar, odakta nane.
InputDecoration evFieldDecoration({String? hint, IconData? icon, String? label, Widget? suffix}) {
  OutlineInputBorder border(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint,
    labelText: label,
    hintStyle: GlassType.body.copyWith(fontSize: 16, color: GlassColors.textSoft),
    labelStyle: GlassType.body.copyWith(color: GlassColors.textSoft),
    prefixIcon: icon == null ? null : Icon(icon, color: GlassColors.textSoft, size: 22),
    suffixIcon: suffix,
    counterText: '',
    filled: true,
    fillColor: const Color(0x3D0A1410),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(const Color(0x33EDF5EF)),
    enabledBorder: border(const Color(0x33EDF5EF)),
    focusedBorder: border(GlassColors.mint, 1.6),
  );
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
  return [for (final c in children) c is SizedBox && c.child == null ? c : EvFadeIn(delay: EvFadeIn.stagger(n++, step: step, cap: cap), child: c)];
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
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: Duration(milliseconds: _down ? 90 : 160),
        curve: Curves.easeOut,
        child: widget.child,
      ),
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

  /// Sayfa ilk kez çizilince ekranın türünü bildirir (bkz. ScreenTracker).
  static void Function(Route<dynamic> route, Type screen)? onOpened;
  bool _opened = false;

  @override
  Widget buildContent(BuildContext context) {
    final page = super.buildContent(context);
    if (!_opened) {
      _opened = true;
      onOpened?.call(this, page.runtimeType);
    }
    return page;
  }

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
      child: FadeTransition(
        opacity: a,
        child: SlideTransition(position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(a), child: child),
      ),
    );
  }
}
