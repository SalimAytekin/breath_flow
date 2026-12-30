import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart' show EvPressable;

/// Görsel türü. Dekoratif kart görselleri ile öğretici hareket görselleri
/// AYRI tutulur: öğretici görseller hareketi doğru göstermek zorundadır ve
/// fizyoterapist onayı gerektirir; dekoratif görseller yalnızca atmosferdir.
enum AssetKind { decorative, instructional }

/// Bir görsel yuvası: dosya yolu, en/boy oranı ve metin için güvenli alan.
/// Metin, buton ve ilerleme her zaman Flutter tarafından çizilir; görselin
/// içine yazı GÖMÜLMEZ (çeviri ve erişilebilirlik için).
@immutable
class AssetSlot {
  final String id;
  final String path;
  final double aspect; // genişlik / yükseklik
  final AssetKind kind;

  /// Görseldeki kişinin/odağın yeri; `BoxFit.cover` kırpmasında korunur.
  final Alignment focal;

  /// Metnin okunması için görselin üstüne çizilecek karartma yönü.
  final Alignment scrimFrom;

  const AssetSlot(this.id, this.path, {required this.aspect, this.kind = AssetKind.decorative, this.focal = Alignment.centerRight, this.scrimFrom = Alignment.bottomLeft});
}

/// Tüm Evenly görsellerinin TEK kayıt yeri. Dosya adları ve ölçüler
/// `docs/design/ASSET_REQUIREMENTS.md` ile birebir aynıdır. Dosya henüz
/// yoksa bileşenler yer tutucu çizer; görsel eklemek için yalnızca dosyayı
/// doğru yola koymak ve pubspec'te klasörün listelendiğinden emin olmak yeterli.
/// Koç karakterinin pozları: dosya adı `coach_<ad>.webp`.
enum CoachPose {
  /// El sallayarak karşılama (onboarding ilk ekran).
  hello,
  /// Yuvarlak avatar için baş-omuz (koç mesajları).
  avatar,
  /// Kutlama: seans, hafta ya da faz bitti.
  cheer,
  /// Sakin, nefes/dinlenme günü.
  calm,
}

abstract final class EvenlyAssets {
  static const root = 'assets/evenly';

  /// Odak bölgesi sorusunun dönen figürleri (bkz. FigurePack); resim yuvası değildir.
  static const focusMan = '$root/figure/man.fig', focusWoman = '$root/figure/woman.fig';

  // ── dekoratif kartlar ──
  static const todayHero = AssetSlot('today_hero', '$root/cards/today_hero.webp', aspect: 4 / 5, focal: Alignment.topRight);
  static const dailySession = AssetSlot('daily_session', '$root/cards/daily_session.webp', aspect: 16 / 9);
  static const welcomeHero = AssetSlot('welcome_hero', '$root/cards/welcome_hero.webp', aspect: 941 / 1672, focal: Alignment.topCenter);

  // Kamera kurulumu: telefonun yeri ve kişinin açısı (metinle birlikte okunur).
  static const cameraSetupFront = AssetSlot('camera_setup_front', '$root/cards/camera_setup_front.webp', aspect: 1122 / 1402, focal: Alignment.topCenter);
  static const cameraSetupSide = AssetSlot('camera_setup_side', '$root/cards/camera_setup_side.webp', aspect: 1122 / 1402, focal: Alignment.topCenter);
  static const cameraSetupFloor = AssetSlot('camera_setup_floor', '$root/cards/camera_setup_floor.webp', aspect: 1448 / 1086, focal: Alignment.topCenter);
  static const coachTeaser = AssetSlot('coach_teaser', '$root/cards/coach_teaser.webp', aspect: 16 / 9);
  static const mindCard = AssetSlot('mind_card', '$root/cards/mind_card.webp', aspect: 16 / 9);

  /// Mind nefes egzersizlerinin kendi (amber tonlu, kare) görselleri.
  static AssetSlot breath(String path) => AssetSlot('breath:$path', path, aspect: 1, focal: Alignment.center);
  /// Mind ihtiyaç kartı için özel görsel (isteğe bağlı); yoksa ihtiyacın
  /// nefes egzersizinin görseli kullanılır.
  static AssetSlot need(String id) => AssetSlot('need_$id', '$root/cards/need_$id.webp', aspect: 1, focal: Alignment.center);
  static const progressCard = AssetSlot('progress_card', '$root/cards/progress_card.webp', aspect: 16 / 9);
  static const onboardingHero = AssetSlot('onboarding_hero', '$root/cards/onboarding_hero.webp', aspect: 9 / 16, focal: Alignment(0, -0.85)); // kişi üst yarıda

  static AssetSlot program(String id) =>
      AssetSlot('program_$id', '$root/programs/$id.webp', aspect: 25 / 11, focal: Alignment(_programFocal[id] ?? 0.5, 0));

  /// Program görsellerinde kişinin yatay yeri (BoxFit.cover hizası, -1 sol … 1 sağ).
  /// Kare kartta kişi ortada kalsın diye görsellere bakılarak ayarlandı (görsel seti v2, 2026-12).
  static const _programFocal = <String, double>{
    'active_start': 0.36, 'back_scapula': 0.54, 'balance_daily': 0.43, 'barbell_basics': 0.39, 'bodyweight_strength': 0.79,
    'breath_break': 0.54, 'conditioning_base': 0.43, 'conditioning_two': 0.64, 'core_pelvis': 0.5,
    'desk_break': 0.79, 'dumbbell_strength': 1, 'evening_unwind': 0.36, 'flexible_mobile': 0.89,
    'hip_opener': 0.36, 'low_back_hips_break': 0.89, 'lower_body': 0.54, 'morning_opener': 0.64,
    'neck_shoulder_break': 0.43, 'quiet_cardio': 0.36, 'steady_steps': 0.5, 'strength_start': 0.43,
    'tempo_up': 0.54, 'upper_posture': 0.61, 'upright_easy': 0.57,
  };
  static AssetSlot goal(String goal) => AssetSlot('goal_$goal', '$root/goals/$goal.webp', aspect: 1);
  static AssetSlot category(String cat) => AssetSlot('category_$cat', '$root/categories/$cat.webp', aspect: 3 / 2);
  static AssetSlot region(String area) => AssetSlot('region_$area', '$root/regions/$area.webp', aspect: 1, focal: Alignment.center);

  // ── koç karakteri (isteğe bağlı; docs/design/COACH_CHARACTER_PROMPTS.md) ──
  /// Dosya yoksa bileşenler bugünkü simgeleri çizer.
  static AssetSlot coach(CoachPose pose) =>
      AssetSlot('coach_${pose.name}', '$root/brand/coach_${pose.name}.webp', aspect: 1, focal: Alignment.topCenter);

  // ── öğretici hareket görselleri ──
  static AssetSlot exercise(String id) {
    final suffix = wrongFrames.contains(id) && !wrongFrames.contains('${id}_b') ? '_b' : '';
    return AssetSlot('exercise_$id', '$root/exercises/$id$suffix.webp', aspect: 4 / 3, kind: AssetKind.instructional, focal: Alignment.center);
  }

  static const _suffixes = ['', '_b', '_c', '_d'];

  /// Pozu kartın anlattığına uymayan kareler: gösterilmez, doğru karesi varsa o kalır. Yerine
  /// gelecek dosyalar docs/review/YAPILACAKLAR.md'de; yenisi konunca adı buradan silinir.
  static const wrongFrames = {
    'dead_bug', // aynı taraftaki kol ve bacak uzanıyor
    'plank_b', // dizler yerde
    'side_plank', // dizler düz
    'standing_bird_dog_b', // aynı taraftaki kol ve bacak uzanıyor
    'standing_knee_drive_b', // diz yukarıdayken kollar tepede; başlangıç pozu değil
    'wall_plank', // ön kollar değil eller duvarda
    'wall_plank_b', // yalnız ayakta duruyor
  };

  /// Hareketin pozları sırayla: `<id>.webp`, `<id>_b.webp`, `<id>_c.webp`,
  /// `<id>_d.webp`. Sıra bozulursa (ör. `_b` yok) sonrakiler alınmaz.
  static List<String> exerciseFrames(String id) {
    final out = <String>[];
    for (final suffix in _suffixes) {
      if (wrongFrames.contains('$id$suffix')) continue;
      final path = '$root/exercises/$id$suffix.webp';
      if (!has(AssetSlot('exercise_$id$suffix', path, aspect: 4 / 3))) break;
      out.add(path);
    }
    return out;
  }

  /// Karenin kişi ve ekipman maskesi (oynatıcıda zemini boyamak için; tool/exercise_masks.py).
  static AssetSlot exerciseMask(String frame) =>
      AssetSlot('mask_$frame', frame.replaceFirst('/exercises/', '/exercise_masks/'), aspect: 4 / 3);

  static Set<String>? _available;

  /// Uygulama açılışında bir kez çağrılır. Hata olursa tüm görseller yer
  /// tutucu ile gösterilir (uygulama çökmez).
  static Future<void> init([AssetBundle? bundle]) async {
    try {
      final m = await AssetManifest.loadFromAssetBundle(bundle ?? rootBundle);
      _available = m.listAssets().where((a) => a.startsWith(root) || a.startsWith('assets/images/exercises/')).toSet();
    } catch (e) {
      if (kDebugMode) debugPrint('EvenlyAssets.init: $e');
      _available = {};
    }
  }

  @visibleForTesting
  static void debugSetAvailable(Set<String>? paths) => _available = paths;

  static bool has(AssetSlot s) => (_available?.contains(s.path) ?? false) && !_isWrong(s.path);

  static bool _isWrong(String path) => path.startsWith('$root/exercises/') && wrongFrames.contains(path.substring(root.length + 11, path.length - 5));
}

/// Görselin ekranda gerekenden büyük açılmaması için çözme genişliği.
///
/// Görseller çoğunlukla 1440×1080; tam boyda açılınca küçük kartlar da her biri
/// ~6 MB bellek tutar, kaydırırken yeni kartlar açıldıkça akış takılır ve önbellek
/// dolup görseller yeniden açılır. "cover" ile kırpılan bir görsel en çok 2.3:1
/// genişlikte olduğundan (en geniş görsel 1250×550) kutunun genişliği ve
/// yüksekliğin 2.3 katının büyüğü kadar piksel yeterlidir; görsel hiç büyütülmez.
int? decodeWidthFor(double width, double height, double dpr) {
  if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) return null;
  final px = (width > height * 2.3 ? width : height * 2.3) * dpr;
  return px.ceil();
}

/// [Image.asset] ile aynı (cover), ama kutunun boyutunda çözülür.
class SizedAssetImage extends StatelessWidget {
  final String path;
  final Alignment alignment;
  final bool gaplessPlayback;
  final ImageErrorWidgetBuilder? errorBuilder;
  const SizedAssetImage(this.path, {super.key, this.alignment = Alignment.center, this.gaplessPlayback = false, this.errorBuilder});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, c) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        alignment: alignment,
        gaplessPlayback: gaplessPlayback,
        cacheWidth: decodeWidthFor(c.maxWidth, c.maxHeight, dpr),
        errorBuilder: errorBuilder,
      );
    });
  }
}

/// Bir yuvayı çizer: dosya varsa görsel, yoksa [fallback] rengine göre
/// sakin bir degrade. Metin okunurluğu için isteğe bağlı karartma.
class EvArt extends StatelessWidget {
  final AssetSlot slot;
  final Color fallback;
  final IconData? fallbackIcon;
  final bool scrim;
  final BorderRadius? radius;
  const EvArt(this.slot, {super.key, this.fallback = EvenlyColors.move, this.fallbackIcon, this.scrim = false, this.radius});

  @override
  Widget build(BuildContext context) {
    final img = EvenlyAssets.has(slot);
    Widget child = img
        ? SizedAssetImage(slot.path, alignment: slot.focal, errorBuilder: (_, __, ___) => _placeholder())
        : _placeholder();
    if (scrim) {
      child = Stack(fit: StackFit.expand, children: [
        child,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: slot.scrimFrom,
              end: -slot.scrimFrom,
              colors: [EvenlyColors.background.withValues(alpha: 0.85), EvenlyColors.background.withValues(alpha: 0.0)],
            ),
          ),
        ),
      ]);
    }
    return ClipRRect(borderRadius: radius ?? BorderRadius.zero, child: child);
  }

  Widget _placeholder() => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(EvenlyColors.surface, fallback, 0.20)!, EvenlyColors.surface],
          ),
        ),
        child: fallbackIcon == null
            ? const SizedBox.expand()
            : LayoutBuilder(
                builder: (_, c) => Stack(children: [
                  Positioned(
                    right: -c.maxHeight * 0.12,
                    bottom: -c.maxHeight * 0.18,
                    child: Icon(fallbackIcon, size: c.maxHeight * 0.9, color: fallback.withValues(alpha: 0.10)),
                  ),
                ]),
              ),
      );
}

/// Üstte görsel, altta içerik olan kart. Metin görselin üstüne binmez:
/// büyük yazı boyutunda ve çeviride kart yalnız aşağı doğru uzar.
class EvPhotoCard extends StatelessWidget {
  final AssetSlot slot;
  final double imageHeight;
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color? borderColor;
  final Color fallback;
  final IconData? fallbackIcon;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Görselin üstüne (sol üst köşe) konacak küçük öğe, örn. etiket.
  final Widget? badge;

  const EvPhotoCard({
    super.key,
    required this.slot,
    required this.child,
    this.imageHeight = 150,
    this.onTap,
    this.color = EvenlyColors.surface,
    this.borderColor,
    this.fallback = EvenlyColors.move,
    this.fallbackIcon,
    this.padding = const EdgeInsets.all(18),
    this.radius = EvenlySpace.radiusCard,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Material(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: r, side: BorderSide(color: borderColor ?? EvenlyColors.lineSoft)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(child: EvArt(slot, fallback: fallback, fallbackIcon: fallbackIcon)),
                  // görselden içerik zeminine yumuşak geçiş
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                        colors: [color, color.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                  if (badge != null) Positioned(left: 12, top: 12, child: badge!),
                ],
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Fotoğrafın kartın tamamını kapladığı kart; içerik alttaki koyu geçişin üstünde.
/// Sabit boyutlu bir kutuda içerik alta yaslanır; yüksekliği serbest bir yerde
/// kart [topSpace] + içerik kadar uzar.
class EvOverlayCard extends StatelessWidget {
  final AssetSlot slot;
  final Widget child;
  final VoidCallback? onTap;
  final Widget? badge;
  final double topSpace;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color fallback;
  final IconData? fallbackIcon;
  final Color scrimColor;
  final Color? borderColor;
  final String? semanticsLabel;
  const EvOverlayCard({
    super.key,
    required this.slot,
    required this.child,
    this.onTap,
    this.badge,
    this.topSpace = 120,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 14),
    this.radius = EvenlySpace.radiusCard,
    this.fallback = EvenlyColors.move,
    this.fallbackIcon,
    this.scrimColor = const Color(0xFF141210),
    this.borderColor,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Material(
      color: EvenlyColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor!),
      ),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: ExcludeSemantics(child: EvArt(slot, fallback: fallback, fallbackIcon: fallbackIcon))),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.25, 0.55, 0.8, 1.0],
                    colors: [
                      scrimColor.withValues(alpha: 0),
                      scrimColor.withValues(alpha: 0.6),
                      scrimColor.withValues(alpha: 0.9),
                      scrimColor.withValues(alpha: 0.96),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: topSpace).add(padding),
              child: Align(alignment: Alignment.bottomLeft, heightFactor: 1, child: child),
            ),
            if (badge != null) Positioned(top: 12, right: 12, child: badge!),
          ],
        ),
      ),
    );
    if (semanticsLabel != null) {
      card = Semantics(button: onTap != null, label: semanticsLabel, excludeSemantics: true, child: card);
    }
    return onTap == null ? card : EvPressable(child: card);
  }
}
