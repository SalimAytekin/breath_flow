import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoTextThemeData, CupertinoTheme, CupertinoThemeData;
import 'package:flutter/material.dart';

import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import 'evenly_widgets.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Uygulamanın ortak alt penceresi ve onay penceresi. Duraklatma paneliyle aynı
/// biçim: kenarlardan ayrık, yuvarlatılmış, opak koyu yüzey (metin camda durmaz).
///
/// Dışarı dokunma, aşağı çekme ve geri tuşu "seçim yapılmadı" (null) demektir.
Future<T?> showEvSheet<T>(BuildContext context, {String? title, String? subtitle, required WidgetBuilder builder, EdgeInsets? padding}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: const Color(0xB8060A08),
      builder: (c) => EvSheet(title: title, subtitle: subtitle, padding: padding, child: builder(c)),
    );

class EvSheet extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget child;
  final EdgeInsets? padding;
  const EvSheet({super.key, this.title, this.subtitle, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final m = MediaQuery.of(context);
    return Theme(
      data: EvenlyTheme.dark,
      // Panelin çevresindeki boşluk da "dışarısı"dır: dokununca seçimsiz kapanır.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => Navigator.maybePop(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(10, m.padding.top + 24, 10, 10 + (m.viewInsets.bottom > 0 ? m.viewInsets.bottom : m.padding.bottom)),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Material(
                type: MaterialType.transparency,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: () {},
                  child: DecoratedBox(
                    decoration: evPanelDecoration,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            margin: const EdgeInsets.only(top: 10, bottom: 8),
                            decoration: BoxDecoration(color: const Color(0x4DEDF5EF), borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                        if (title != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(header: true, namesRoute: true, child: WordText(title!, style: GlassType.cardTitle)),
                                if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: GlassType.soft)],
                              ],
                            ),
                          ),
                        Flexible(child: Padding(padding: padding ?? const EdgeInsets.fromLTRB(20, 0, 20, 18), child: child)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pencerelerin opak yüzeyi.
final evPanelDecoration = BoxDecoration(
  borderRadius: BorderRadius.circular(30),
  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF21352B), Color(0xFF16251D)]),
  border: Border.all(color: const Color(0x2EEDF7F0)),
);

/// Pencere içindeki seçim satırı: isteğe bağlı simge, ad, açıklama ve onay işareti.
class EvSheetOption extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onTap;
  const EvSheetOption({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.selected = false,
    this.color = EvenlyColors.text,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: color == EvenlyColors.text ? GlassColors.textSoft : color),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WordText(title, style: EvenlyText.bodyStrong.copyWith(color: color)),
                    if (subtitle != null) Text(subtitle!, style: GlassType.soft),
                  ],
                ),
              ),
              if (trailing != null) trailing! else if (selected) const Icon(Icons.check_circle_rounded, color: GlassColors.mint, size: 24),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Kısa onay penceresi. true = [action], false = [cancel], null = dışarı dokunma/geri.
/// Geri alınamaz eylemlerde ([danger]) ana düğme mercandır ve altta durur.
Future<bool?> showEvConfirm(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  String? cancel,
  bool danger = false,
  bool useRootNavigator = true,
}) => showDialog<bool>(
  context: context,
  useRootNavigator: useRootNavigator,
  barrierColor: const Color(0xB8060A08),
  builder: (c) {
    final no = cancel ?? 'ev.common.cancel'.tr();
    return EvDialog(
      title: title,
      body: body == null ? null : Text(body, style: GlassType.body),
      actions:
          danger
              ? [
                EvButton(no, kind: EvButtonKind.secondary, onPressed: () => Navigator.pop(c, false)),
                EvTextButton(action, color: EvenlyColors.danger, onPressed: () => Navigator.pop(c, true)),
              ]
              : [EvButton(action, onPressed: () => Navigator.pop(c, true)), EvTextButton(no, onPressed: () => Navigator.pop(c, false))],
    );
  },
);

/// Onay ve kısa giriş pencerelerinin gövdesi; düğmeler alt alta, tam genişlikte.
class EvDialog extends StatelessWidget {
  final String title;
  final Widget? body;
  final List<Widget> actions;
  const EvDialog({super.key, required this.title, this.body, required this.actions});

  @override
  Widget build(BuildContext context) => Theme(
    data: EvenlyTheme.dark,
    child: Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DecoratedBox(
          decoration: evPanelDecoration,
          // Uzun metin kayar, düğmeler hep görünür.
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Text(title, style: GlassType.cardTitle), if (body != null) ...[const SizedBox(height: 10), body!]],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(height: 4), a],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Saat seçimi: çevirmeli tekerlek, uygulamanın kendi penceresinde. Vazgeçilirse null.
Future<TimeOfDay?> showEvTimePicker(
  BuildContext context, {
  required String title,
  required TimeOfDay initial,
  required String action,
  EvButtonKind kind = EvButtonKind.primary,
}) {
  var picked = initial;
  return showEvSheet<TimeOfDay>(
    context,
    title: title,
    builder:
        (c) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SizedBox(
                height: 190,
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    brightness: Brightness.dark,
                    textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: GlassType.strong(24)),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: true,
                    initialDateTime: DateTime(2020, 1, 1, initial.hour, initial.minute),
                    onDateTimeChanged: (d) => picked = TimeOfDay.fromDateTime(d),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            EvButton(action, kind: kind, onPressed: () => Navigator.pop(c, picked)),
          ],
        ),
  );
}

/// Tarih seçimi: sistemin takvimi, uygulamanın renkleriyle.
Future<DateTime?> showEvDatePicker(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  Locale? locale,
}) => showDatePicker(
  context: context,
  initialDate: initial,
  firstDate: first,
  lastDate: last,
  locale: locale,
  builder:
      (_, child) => Theme(
        data: EvenlyTheme.dark.copyWith(
          colorScheme: EvenlyTheme.dark.colorScheme.copyWith(
            primary: GlassColors.mint,
            onPrimary: GlassColors.onMint,
            surface: GlassColors.solid,
            onSurface: EvenlyColors.text,
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: GlassColors.solid,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          ),
        ),
        // Takvim hücreleri sabit ölçülü: dar ekranda büyük yazı gün sayılarını keser.
        child: MediaQuery.withClampedTextScaling(maxScaleFactor: switch (MediaQuery.sizeOf(context).width) { < 340 => 1.0, < 400 => 1.15, _ => 1.5 }, child: child!),
      ),
);
