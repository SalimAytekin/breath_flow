import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart' show evReduceMotion;

/// Duraklatma ve ağrı pencereleri.
///
/// Duraklatma: üstte "Devam et", altta "Ağrı hissediyorum" ve bitir hep görünür;
/// yalnız aradaki seçenekler (sığmazsa) kayar. Bitirmek aynı pencerede kısa bir onay ister.
/// Geri tuşu ve dışarı dokunma antrenmanı sürdürmez; yalnız "Devam et" sürdürür.
/// "Hareket zor geldi" ağırlıklı harekette aynı pencerede seçeneklerini açar.
/// Ağrı: hareket durmuştur, hiçbir seçenek ona devam ettirmez. Ciddi belirtiler
/// üstte ve hep görünür; acil yönlendirme yalnız o seçilince (SafetyStopView) gelir.
enum PauseAction { resume, easier, lighter, pickLighter, fewer, swap, skipItem, pain, end }

/// "Hareket zor geldi" altındaki bir seçenek.
typedef EaseOption = ({IconData icon, String label, PauseAction action});

/// Güvenlik eylemlerinin yüzeyi: opak, camdan ve öbür seçeneklerden ayrı.
abstract final class SafetyColors {
  static const surface = Color(0xFF2E1C17);
  static const edge = Color(0xFF8A5747);
  static const accent = Color(0xFFF0AC97);
  static const quiet = Color(0xFF15231B);
  static const sheet = Color(0xFF121614);
  static const text = EvenlyColors.text;
}

Future<PauseAction?> showPausePanel(
  BuildContext context, {
  required String exercise,
  required String detail,
  required String endNote,
  bool canEase = false,
  bool canSwap = false,
  List<EaseOption> ease = const [],
  String? note,
  String? skipLabel,
  bool canSkip = true,
}) => _showPanel(
  context,
  (_) => _PausePanel(exercise: exercise, detail: detail, endNote: endNote, canEase: canEase, canSwap: canSwap, ease: ease, note: note, skipLabel: skipLabel, canSkip: canSkip),
  // Antrenman yalnız açık "Devam et" ile sürer: dışarı dokunmak paneli kapatmaz.
  dismissible: false,
);

/// Sonuç: `severe`, `remove`, `alt:<id>`; null = ağrı bildirilmedi, duraklatmaya geri dön.
Future<String?> showPainPanel(BuildContext context, {required List<({String id, String name})> alternatives}) =>
    _showPanel(context, (_) => _PainPanel(alternatives: alternatives));

Future<T?> _showPanel<T>(BuildContext context, WidgetBuilder builder, {bool dismissible = true}) {
  final still = evReduceMotion(context);
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: dismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0xB8060A08),
    transitionDuration: still ? Duration.zero : const Duration(milliseconds: 240),
    pageBuilder:
        (context, _, __) => SafeArea(
          minimum: const EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Material(type: MaterialType.transparency, child: builder(context)),
            ),
          ),
        ),
    transitionBuilder: (context, a, _, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: c,
        child: SlideTransition(position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c), child: child),
      );
    },
  );
}

const _radius = BorderRadius.all(Radius.circular(30));

/// İki pencerenin ortak zemini: opak, alttaki antrenman yazıların arkasından görünmez.
const _panelFill = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  stops: [0, 0.5, 1],
  colors: [Color(0xFF2B4A3A), Color(0xFF1A2F25), Color(0xFF14241C)],
);

class _PausePanel extends StatefulWidget {
  final String exercise;
  final String detail;
  final String endNote;
  final bool canEase;
  final bool canSwap;

  /// Ağırlıklı harekette "zor geldi" seçenekleri; boşsa hareket doğrudan kolayına geçer.
  final List<EaseOption> ease;

  /// Antrenman neden durdu (kendiliğinden durduysa).
  final String? note;

  /// Atlanan şey hareketin kendisi değilse adı (deneme seti).
  final String? skipLabel;
  final bool canSkip;
  const _PausePanel({
    required this.exercise,
    required this.detail,
    required this.endNote,
    required this.canEase,
    required this.canSwap,
    this.ease = const [],
    this.note,
    this.skipLabel,
    this.canSkip = true,
  });

  @override
  State<_PausePanel> createState() => _PausePanelState();
}

class _PausePanelState extends State<_PausePanel> {
  bool _confirm = false, _ease = false;

  /// Onaydaki "bitir" ilk düğmeyle aynı yere denk gelir: çift dokunuş onay
  /// sayılmasın diye çok kısa bir süre sonra dinlemeye başlar.
  Timer? _arm;

  @override
  void dispose() {
    _arm?.cancel();
    super.dispose();
  }

  void _askEnd() {
    _arm?.cancel();
    _arm = Timer(const Duration(milliseconds: 400), () {});
    setState(() => _confirm = true);
  }

  void _end() {
    if (!(_arm?.isActive ?? false)) _pick(PauseAction.end);
  }

  void _pick(PauseAction a) => Navigator.pop(context, a);

  @override
  Widget build(BuildContext context) {
    final body = _confirm ? _confirmBody(context) : (_ease ? _easeBody() : _options(context));
    return PopScope(
      // Geri tuşu antrenmanı başlatmaz: ikinci sayfadayken seçeneklere döner, yoksa panel açık kalır.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _confirm = _ease = false);
      },
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: (_confirm ? 'ev.player.endTitle' : (_ease ? 'ev.player.tooHard' : 'ev.player.paused')).tr(),
        child: GlassQualityBuilder(
          builder:
              (context, q) => DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: _radius,
                  gradient: _panelFill,
                ),
                child: CustomPaint(
                  painter: GlassPainter(radius: _radius, quality: q),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
                    child:
                        evReduceMotion(context)
                            ? body
                            : AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.bottomCenter,
                              child: body,
                            ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _options(BuildContext context) {
    final rows = [
      if (widget.ease.isNotEmpty)
        (Icons.south_rounded, 'ev.player.tooHard'.tr(), () => setState(() => _ease = true))
      else if (widget.canEase)
        (Icons.south_rounded, 'ev.player.tooHard'.tr(), () => _pick(PauseAction.easier)),
      if (widget.canSwap) (Icons.swap_horiz_rounded, 'ev.swap.title'.tr(), () => _pick(PauseAction.swap)),
      if (widget.canSkip) (Icons.skip_next_rounded, widget.skipLabel ?? 'ev.player.skipExercise'.tr(), () => _pick(PauseAction.skipItem)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ev.player.paused'.tr(), style: GlassType.greeting.copyWith(fontSize: 22)),
              const SizedBox(height: 2),
              Text('${widget.exercise} · ${widget.detail}', style: GlassType.soft, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (widget.note != null) ...[
                const SizedBox(height: 8),
                Text(widget.note!, style: GlassType.strong(16).copyWith(color: GlassColors.amber, height: 1.3)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassButton('ev.player.resume'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _pick(PauseAction.resume)),
        const SizedBox(height: 6),
        Flexible(child: _Scroll(child: _Rows([for (final (icon, label, f) in rows) _Row(icon: icon, label: label, onTap: f)]))),
        const _Line(),
        _Row(icon: Icons.healing_outlined, label: 'ev.pain.button'.tr(), tint: SafetyColors.accent, onTap: () => _pick(PauseAction.pain)),
        const SizedBox(height: 2),
        _TextAction('ev.player.end'.tr(), onTap: _askEnd),
      ],
    );
  }

  /// Hareket zor geldi: önce hafif ağırlık, sonra az tekrar, varsa kolay hareket.
  Widget _easeBody() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ev.player.tooHard'.tr(), style: GlassType.greeting.copyWith(fontSize: 22)),
            const SizedBox(height: 2),
            Text('${widget.exercise} · ${widget.detail}', style: GlassType.soft, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Flexible(child: _Scroll(child: _Rows([for (final o in widget.ease) _Row(icon: o.icon, label: o.label, onTap: () => _pick(o.action))]))),
      const _Line(),
      _TextAction('ev.common.back'.tr(), onTap: () => setState(() => _ease = false)),
    ],
  );

  Widget _confirmBody(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        child: _Scroll(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.player.endTitle'.tr(), style: GlassType.greeting.copyWith(fontSize: 22)),
                const SizedBox(height: 8),
                Text(widget.endNote, style: GlassType.body.copyWith(fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
      GlassButton('ev.player.resume'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _pick(PauseAction.resume)),
      const SizedBox(height: 10),
      GlassButton('ev.player.end'.tr(), kind: GlassButtonKind.quiet, onPressed: _end),
      const SizedBox(height: 10),
    ],
  );
}

/// Ağrı: üstte ciddi belirtiler ve seansı bitiren eylem, altta hareketin yerine
/// ne yapılacağı. Belirti listesi klinik içeriktir; yalnız yerleşimi buradadır.
class _PainPanel extends StatelessWidget {
  final List<({String id, String name})> alternatives;
  const _PainPanel({required this.alternatives});

  @override
  Widget build(BuildContext context) {
    void pick(String v) => Navigator.pop(context, v);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'ev.pain.title'.tr(),
      child: DecoratedBox(
        decoration: const BoxDecoration(borderRadius: _radius, gradient: _panelFill),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
          child: _Scroll(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ev.pain.title'.tr(), style: GlassType.greeting.copyWith(fontSize: 22)),
                      const SizedBox(height: 8),
                      Text('ev.pain.redFlags'.tr(), style: GlassType.body.copyWith(fontSize: 16, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SevereButton('ev.pain.severe'.tr(), onTap: () => pick('severe')),
                if (alternatives.isNotEmpty)
                  Padding(padding: const EdgeInsets.fromLTRB(4, 18, 4, 0), child: Text('ev.pain.instead'.tr(), style: GlassType.soft))
                else
                  const SizedBox(height: 8),
                _Rows([
                  for (final o in alternatives)
                    _Row(
                      icon: Icons.swap_horiz_rounded,
                      label: o.name,
                      onTap: () => pick('alt:${o.id}'),
                    ),
                  _Row(icon: Icons.skip_next_rounded, label: 'ev.pain.remove'.tr(), onTap: () => pick('remove')),
                ]),
                const SizedBox(height: 2),
                _TextAction('ev.pain.notPain'.tr(), onTap: () => Navigator.pop(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sığmayınca kayan bölüm; kaydığı, yanındaki çubuktan anlaşılır.
class _Scroll extends StatefulWidget {
  final Widget child;
  const _Scroll({required this.child});

  @override
  State<_Scroll> createState() => _ScrollState();
}

class _ScrollState extends State<_Scroll> {
  final _c = ScrollController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawScrollbar(
    controller: _c,
    thumbVisibility: true,
    thickness: 3,
    radius: const Radius.circular(2),
    crossAxisMargin: -10,
    thumbColor: const Color(0x99D2D8CE),
    child: SingleChildScrollView(controller: _c, child: widget.child),
  );
}

/// Tek yüzeyde alt alta satırlar, aralarında ince çizgi.
class _Rows extends StatelessWidget {
  final List<Widget> children;
  const _Rows(this.children);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, c) in children.indexed) ...[
        if (i > 0) const _Line(),
        c,
      ],
    ],
  );
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsetsDirectional.only(start: 40), child: SizedBox(height: 1, child: ColoredBox(color: Color(0x24EDF5EF))));
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;

  /// Simge ve yazının yumuşak vurgusu (ağrı).
  final Color? tint;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.label, this.tint, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(14),
      strength: 0.10,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 24, color: tint ?? GlassColors.mintText),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: GlassType.strong(16).copyWith(height: 1.3, color: tint))),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SevereButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SevereButton(this.label, {required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: DecoratedBox(
      decoration: BoxDecoration(color: SafetyColors.quiet, borderRadius: BorderRadius.circular(20)),
      child: GlassTouch(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.stop_circle_outlined, size: 24, color: SafetyColors.accent),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: GlassType.strong(16).copyWith(color: SafetyColors.accent, height: 1.3))),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _TextAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _TextAction(this.label, {required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Center(heightFactor: 1, child: Text(label, textAlign: TextAlign.center, style: GlassType.strong(16))),
      ),
    ),
  );
}
