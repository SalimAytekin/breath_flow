# Evenly Cam — tasarım sistemi

Kod: `lib/evenly/glass/` (tek giriş: `evenly_glass.dart`). Bugün, Body, Mind
ve alt menü bunu kullanır; diğer ekranlar sırayla geçecek. Güncel görüntüler:
`docs/review/liquid_glass_v2/`.

## İlkeler

1. **Işık sol üstten gelir.** Zemin, kenar yansıması ve dolgu aynı yönü izler.
2. **Tek ana eylem mint.** Kehribar yalnız Premium ve testler içindir.
3. **Cam sessizdir.** Neon, dış parlama, hareketli yansıma yok.
4. **Hareket bir şey anlatır ve biter.** Bugün'de sürekli çalışan animasyon yok.

## Cam nasıl çiziliyor

Camın gövdesi boyanmış bir renk değil, arkasındaki zemindir. Onu cam yapan:

1. **Kenar (`paintEdge`)**: tek piksellik, yönlü yansıma. Sol üst köşede en güçlü,
   sağ altta (ışığın çıktığı yer) ikinci, diğer iki köşede en zayıf.
2. **İç ışık (`paintRim`)**: kenarın içinde yumuşayan bant, camın kalınlığı. Ortası saydam kalır.
3. **Işık düşüşü (`sheenOf`)**: sol üstten giren hafif ton; mint ve kehribar kartların rengi buradan gelir.
4. **İki katmanlı gölge (`paintShadow`)**: dar temas gölgesi ve yumuşak uzak gölge.
5. **Zemin**: koyu yeşil üzerinde odak dışı ışık kümeleri; aralarında koyu alan kalır.

Hiçbiri bulanıklık değildir, hepsi durağan degradedir. Alt menü ek olarak
arkasını bulanıklaştırır, rengini korur ve parlaklığını bastırır. Seçili sekme
yeşil camdır; ışık alt kenarında toplanır. Gerçek kırılma (lens bükülmesi)
yoktur: özel gölgelendirici ister ve Android'de Impeller kapalıyken çalışmaz.

## Mind'ın atmosferi

Aynı cam, aynı yazı ve boşluklar; farkı ışık ve sahnedir (`mind_scene.dart`).

- Üstte kartsız, kenardan kenara doğa fotoğrafı (`MindAtmosphere`). Fotoğraf düz
  zemin rengine erir, ışıklar ikisinin üstüne çizilir: ek yeri ve ek katman yok.
- Sahne önerilen ihtiyaca göre değişir (`MindScenes`): orman, dere, okyanus.
- Tek büyük eylem amberdir ve o nefesin ritminde açılıp kapanır (`BreathOrb`);
  bir dakika sonra durulur, "hareketi azalt" açıksa hiç oynamaz.
- Cam yalnız dokunulan küçük yüzeylerde ve karışım listesinde. Nefes, ses ve
  favoriler kutusuz fotoğraf; ihtiyaçlar küçük ışık küreleri.
- Kişisel bölümler (son yapılanlar, favoriler, karışımlar) yalnız doluysa görünür.
- Amber düğme seansı önerilen süre ve sesle doğrudan başlatır; altındaki küçük
  cam düğme süre ve ses ayarını açar. İlk nefeste ve kilitli egzersizde düğme
  hazırlık ekranına gider: güvenlik notu ve erişim kontrolü atlanmaz.
- Seçili ihtiyaç ince amber halkalıdır ve öneriyi, sahneyi değiştirir.
- Karışım silme ⋮ menüsündedir ve aynı satırda geri alınabilir (`withMixUndo`).
- Sayfa, menünün altına inen bir gece sahnesiyle biter (uyku). Buradaki
  `ShaderMask` ekrandaki tek ek katmandır.

## İlerleme

Sayfa dört soruyu sırayla cevaplar: güçleniyor muyum, düzenli miyim, bütün vücudum
çalışıyor mu, kilom nereye gidiyor. Hesaplar `domain/strength.dart`'tadır; ekran kendi
hesabını yapmaz.

- En üstte en çok gelişen hareket (`HeroGain`): ilk günün en iyi seti ile son üç
  antrenmanın en iyi seti. En az üç kayıt ve bir hafta gerekir; yoksa fark yazılmaz,
  yapılan en iyi set gösterilir. Kişi adın hemen altında başlar (`PlayerPicture.stillTop`).
- Hareket satırı "8 → 14 kg" yazar; dokununca `MoveScreen`: ağırlık ve tekrar ayrı
  çizilir, bütün setler görünür, amber set o güne kadarki en iyisidir.
- İlk antrenmandan önce (`ProgressPreview`): sayfanın soruları örnek sayılarla durur.
  Örnekler "Örnek" etiketlidir, soluktur ve ekran okuyucuya okunmaz. Kilo ve ilk fotoğraf
  hemen başlatılabilir; başlatılınca örneğin yerine kişinin kendi kaydı gelir.
- Gelişim fotoğrafları (`progress/photos/`): İlerleme'nin son grubunda bir satır. Ayda bir
  yeter; bir ay dolmadan çekim düğmesi öne çıkmaz. Çekimde kişi uzaktadır: sayı büyük
  yazılır ve söylenir, aynı duruşun son fotoğrafı üstte soluk durur. Örnek duruşlar
  uygulamanın kendi stüdyo kareleridir. "Yalnız bu telefonda" yazısı hep görünür.
- Kaslar (`MuscleGrid`) yalnız yapılan seti gösterir, hedef çizgisi yoktur: planına uyan
  kişi geride görünmesin (YAPILACAKLAR İ10).
- Kilo kartında büyük sayı son tartıdır; çizgi ve haftalık değişim ortalamadan gelir.
- Set kaydı olmayan kullanıcıda hareket ve kas bölümü hiç görünmez.

### Çayır

`progress_meadow.dart` ve `progress_growth.dart`. İstatistik kartı yoktur.

- Her sap bir hafta, her yaprak çifti bir antrenman, kesik çizgi haftalık hedef,
  uçtaki ışık tutturulan hafta. Nefesler toprağın altındaki amber halkalardır;
  hedefe sayılmadıkları için sap uzatmazlar.
- Varsayılan son 8 hafta; 12 ve 26 yalnız gösterecek geçmiş varsa sunulur. Sayılar
  `BodyProgress.inWeek` / `mindInWeek` ile gelir; ekran kendi hesabını yapmaz.
  Boş hafta boş görünür, uyarı rengi almaz.
- Dokunma ve yatay sürükleme haftayı seçer; seçili hafta ışık sütunundadır, kalan
  saplar geri çekilir. Ekran okuyucuda haftalar artır/azalt ile gezilir.
- Yeni antrenmanda bu haftanın sapı kaldığı boydan uzar (1,5 sn, bir kez).
  "Hareketi azalt" açıksa son hâl doğrudan gelir.
- İşaretlerin anlamı ilk iki açılışta açıktır; çayıra bir kez dokunan kullanıcıda bir
  sonraki açılıştan, dokunmayanda üçüncü açılıştan itibaren tarih satırının ucundaki
  bilgi simgesine (`MeadowGuide`) geçer. Karar yalnız sekme açılırken verilir: ekrana
  bakarken kapanmaz. Haftalık hedef satırı her zaman yazar.
- Hiç antrenman yokken çayır yerine tek filiz (`ProgressSprout`) çizilir.
- Kaslar beden üstünde gösterilir (`MuscleMap`): çok çalışan daha parlak; dokununca kas anlatılır. Çizim kaynağı `tool/anatomy/build.py`.
- Takvim haftası (bütün antrenmanlar) ile yolculuk haftası (yalnız plan seansları,
  takvimden bağımsız) farklı sayılardır; ikisine birden "bu hafta" denmez.
- Kontrol testi: her ölçüm bir sütun, kesik çizgi başlangıç. Kaydırma çubuğuna
  benzeyen yatay çizgi ve topuz kullanılmaz. Gerileyen test de aynı açıklıkla görünür.
- `EvTrendChart`: altta tarihler, üstte seçili ölçümün tarihi ve değeri.
- Rozetler kendi simgeleriyle dizilir; dokunulanın adı ve koşulu üstte okunur.

## Yapı taşları

| Bileşen | Ne için |
|---|---|
| `GlassAtmosphere` | Ekran zemini: koyu yeşil geçiş ve iki yumuşak ışık |
| `GlassPanel` | Cam yüzey; ton: `clear`, `mint`, `amber`, `dark` |
| `GlassPhotoCard` | Fotoğraflı ana kart; fotoğraf cama erir, metin fotoğrafa binmez |
| `GlassButton` | `primary` (mint), `amber`, `quiet` (cam) |
| `GlassIconButton`, `GlassPlayBadge`, `GlassFavoriteIcon` | Yuvarlak düğme, oynat rozeti, favori |
| `GlassTrack`, `GlassMeta` | İlerleme çizgisi, "17 dk · …" satırı |
| `GlassGroup`, `GlassRow`, `GlassThumb` | Aynı türden öğeler tek yüzeyde satır satır; her birine kart açılmaz |
| `GlassChoiceRail` | Kaydırılan seçim şeridi; seçim alt menüdeki gibi kayar |
| `GlassLink`, `GlassHeader`, `GlassSection` | Metin bağlantısı, sekme başlığı, bölüm başlığı |
| `GlassReveal`, `GlassCheckPainter` | Bir kez oynayan değer animasyonu, çizilen onay işareti |
| `EvenlyNavBar` | Yüzen alt menü |

Renk, boşluk ve yazı stilleri `glass_tokens.dart` içindedir; ekranlarda elle
renk yazılmaz. Kaydırılan her sekme alt boşluğuna `glassBottomInset(context)` ekler.

## Hareket ve titreşim

| An | Hareket | Titreşim |
|---|---|---|
| Cam yüzeye / düğmeye basma | 110 ms hafif küçülme, 260 ms dönüş | Yalnız ana düğmelerde hafif |
| Sekme değişimi | Seçim uzayarak akar, 420 ms | Seçim (aynı sekmede yok) |
| Gün tamamlanması | Daire dolar, onay işareti çizilir, 620 ms | Orta, bir kez |
| Yolculuk ilerlemesi | Çizgi dolar, 900 ms | Yok |
| Favori | Ekleyince küçük büyüme; çıkarınca hareket yok | Seçim |

Ekran örtülüyken (seans açıkken) değişen değer bekler, ekran görününce oynar.
Sistemde "hareketi azalt" açıksa son hâl doğrudan gösterilir. Ekran geçişleri
mevcut `EvPageRoute` ile aynıdır.

## Performans

- Gerçek bulanıklık (`BackdropFilter`) **yalnız alt menüde**, tek tane: altından
  içerik geçen tek yüzey odur. Diğer yüzeylerin altındaki zemin zaten yumuşak
  bir geçiş olduğundan bulanıklık görünür fark yaratmaz.
- `ShaderMask` yok; fotoğraf geçişi ek katman açmayan çarpma karışımıyla yapılır.
- Görünmeyen sekmelerin animasyonları durur (`EvenlyTabStack`).

| Kademe | Ne zaman | Fark |
|---|---|---|
| `full` | Varsayılan | Menüde bulanıklık |
| `lite` | 4 veya daha az çekirdek ya da ölçülen yavaş kareler | Bulanıklık yok, daha dolu yüzey |
| `solid` | Sistemde yüksek kontrast açık | Opak yüzey, belirgin kenar |

Yavaşlık kararı `FrameJudge`: ilk 90 kare sayılmaz; 120 karelik iki ardışık
pencerede karelerin %20'den fazlası 16,7 ms'yi aşarsa `lite` seçilir ve cihazda
saklanır. Eşikler **gerçek cihazda ayarlanmadı**; ilk cihaz ölçümünde gözden
geçirilmeli.

## Erişilebilirlik

- Metin kontrastı en az 4,5:1. Testler bunu tahmini renkle değil, çizilmiş ekranın
  piksellerinden ölçer (`glass_contrast.dart`); menü bembeyaz içerik üstünde de sınanır.
- Dokunma hedefleri menüde en az 48 dp.
- 320 dp genişlik ve 1,4 yazı ölçeğinde dört dilde metin kesilmez, kelime bölünmez.
