import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Kelimeyi ortasından bölmeyen metin. En uzun kelime alana sığıyorsa [Text] ile
/// birebir aynıdır; sığmıyorsa (dar ekran, büyük yazı, uzun Almanca kelime) yalnız
/// bu metin, kelime sığana kadar küçülür.
class WordText extends Text {
  const WordText(super.data, {super.key, super.style, super.textAlign, super.maxLines, super.overflow});
  const WordText.rich(super.textSpan, {super.key, super.style, super.textAlign}) : super.rich();

  /// En uzun kelime, izin verilen kadar küçülünce bu genişliğe sığar mı.
  static bool fits(BuildContext context, String text, TextStyle style, double width) {
    final base = MediaQuery.textScalerOf(context).scale(16) / 16, least = _RenderWords._smallest;
    final p = TextPainter(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: TextScaler.linear(base < least ? base : least),
    )..layout();
    final word = p.minIntrinsicWidth;
    p.dispose();
    return word <= width;
  }

  @override
  Widget build(BuildContext context) {
    final built = super.build(context);
    return built is RichText ? _WordRichText(built) : built;
  }
}

class _WordRichText extends RichText {
  _WordRichText(RichText t)
    : super(
        text: t.text,
        textAlign: t.textAlign,
        textDirection: t.textDirection,
        softWrap: t.softWrap,
        overflow: t.overflow,
        textScaler: t.textScaler,
        maxLines: t.maxLines,
        locale: t.locale,
        strutStyle: t.strutStyle,
        textWidthBasis: t.textWidthBasis,
        textHeightBehavior: t.textHeightBehavior,
      );

  @override
  RenderParagraph createRenderObject(BuildContext context) => _RenderWords(
    text,
    textAlign: textAlign,
    textDirection: textDirection ?? Directionality.of(context),
    softWrap: softWrap,
    overflow: overflow,
    textScaler: textScaler,
    maxLines: maxLines,
    strutStyle: strutStyle,
    textWidthBasis: textWidthBasis,
    textHeightBehavior: textHeightBehavior,
    locale: locale ?? Localizations.maybeLocaleOf(context),
  );
}

class _RenderWords extends RenderParagraph {
  _RenderWords(
    super.text, {
    super.textAlign,
    required super.textDirection,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.strutStyle,
    super.textWidthBasis,
    super.textHeightBehavior,
    super.locale,
  }) : _asked = textScaler;

  /// Tasarımdaki boyun %80'inden fazla küçülmez: okunurluk kelime bütünlüğünden önce gelir.
  static const _smallest = 0.8;

  TextScaler _asked;

  @override
  set textScaler(TextScaler value) {
    if (_asked == value) return;
    _asked = value;
    super.textScaler = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    // Kendi ölçeğini yerleşim sırasında değiştirmek yalnız bu çağrı içinde serbesttir.
    invokeLayoutCallback<BoxConstraints>(_fit);
    super.performLayout();
  }

  void _fit(BoxConstraints constraints) {
    super.textScaler = _asked;
    final room = constraints.maxWidth;
    if (softWrap && maxLines != 1 && room.isFinite && room > 0) {
      final base = _asked.scale(16) / 16;
      final least = base > _smallest ? _smallest / base : 1.0;
      var fit = 1.0;
      // Harf genişliği ölçekle tam doğrusal değildir; ikinci tur yuvarlamayı kapatır.
      for (var i = 0; i < 3 && fit > least; i++) {
        final word = computeMinIntrinsicWidth(double.infinity);
        if (word <= room) break;
        fit = (fit * room / word * 0.995).clamp(least, 1.0);
        super.textScaler = TextScaler.linear(base * fit);
      }
    }
  }
}
