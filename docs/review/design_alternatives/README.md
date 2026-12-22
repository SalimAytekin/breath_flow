# Evenly görsel kimlik alternatifleri: Bugün ve Body

Bu klasör, Bugün (Today) ve Body ekranları için üç görsel yön önerisini ve mevcut tasarımı yan yana gösterir. Prototipler gerçek Flutter widget'larıdır, `test/design_prototypes/` altındadır ve uygulamaya bağlı değildir. `lib/` içindeki ekranlar ve tema dosyaları değiştirilmedi.
> **Durum (2026-12-22):** Kullanıcı üç alternatifi inceledi ve hiçbirini uygulamaya almadı. Bu klasör yalnız kayıt olarak duruyor. Impeccable skill'i ve `PRODUCT.md` repodan kaldırıldı.


Etiketler:
- **[G] Gözlem**: Görüntülerde ya da kodda doğrudan görülen şeyler.
- **[T] Tercih**: Tasarım tercihi ya da yorum. Başka biri farklı karar verebilir.
- **[V] Varsayım**: Doğrulanmamış tahmin (efor, kullanıcı tepkisi gibi).

## Görseller

Tüm görseller 412×915 dp boyutunda, 2x ölçekte (824×1830 px) ve Türkçe olarak çekildi. Her ekran için iki durum var:

| Durum | Dosya eki | İçerik |
|---|---|---|
| İlk açılış | `_first` | Onboarding yapılmamış, hiç kayıt yok |
| 5. hafta yolculuk kullanıcısı | `_week5` | Hedefler kas geliştirme ve kilo verme, haftada 3 gün, 13 seans tamamlanmış, hafta 0 ve hafta 4 kontrol noktaları, 2 favori, 1 kendi seansı, Premium yok |

Her görüntünün iki sürümü var: ekran yüksekliği (`*.png`) ve kaydırmanın tamamı (`*_long.png`).

- Mevcut tasarım: `current_today_first.png`, `current_today_week5.png`, `current_body_first.png`, `current_body_week5.png` (+ `_long`)
- A: `A_today_*.png`, `A_body_*.png`
- B: `B_today_*.png`, `B_body_*.png`
- C: `C_today_*.png`, `C_body_*.png`
- **Yan yana karşılaştırma** (Mevcut | A | B | C): `sheets/compare_{today,body}_{first,week5}.png` ve `_long` sürümleri. Uzun tablolar yarım ölçekte.

Yöntem: Görüntüler `RepaintBoundary.toImage` ile alındı. Gerçek fontlar `FontLoader` ile yüklendi (`google_fonts/` içindeki Manrope ve SDK'daki MaterialIcons). `setUpAll` içinde `EvenlyAssets.init()` çağrıldı ve görsellerin önbelleğe alınması `runAsync` ile beklendi. Yeniden üretmek için:

```bash
PROTO_WRITE=1 flutter test test/design_prototypes
```

Karşılaştırma tabloları, PNG'lerden ayrı bir Python/PIL betiğiyle birleştirildi. Bu betik repoda yok; tabloları yeniden üretmek gerekirse istenebilir.

### Yöntem notları
- [G] Impeccable motoru (`scripts/impeccable`) çalıştırılmadı. Skill'in "launcher unavailable" yolu izlendi: bağlam `PRODUCT.md`, önceki inceleme (`docs/review/IMPECCABLE_UI_UX_REVIEW.md`) ve kod doğrudan okunarak toplandı.
- [G] Üç yön (Premium Athletic, Calm Wellness, Modern Health) kullanıcı tarafından adıyla verildiği için rastgele kavram tohumu çekilmedi.
- [G] Platform yerel (Flutter) olduğu için web tabanlı otomatik dedektör kullanılmadı. Değerlendirme görsel incelemeyle yapıldı.
- [G] Selamlama, "Kısa molalar" ve Mind önerisi saate bağlı. Görüntüler 21 Aralık 2026 Pazartesi akşamı alındı: "İyi akşamlar", "Uyumadan önce". Farklı saatte çalıştırınca bu metinler değişir.
- [G] Yolculuk verisinde geçmiş seans kaydı yok, bu yüzden hafta şeridi "0 / 3" gösteriyor. Bu durum dört tasarımda da aynı.
- [G] Prototipler Bugün ekranının yalnız iki ana durumunu kapsıyor: onboarding ve planlı yolculuk. Kontrol noktası günü, yarım kalan seans, dinlenme günü gibi durumlar aynı ana yuvaya oturuyor ama ayrıca çizilmedi.

## Ortak kurallar (üç yönde de korunanlar)
- Veriler aynı ve gerçek uygulama mantığından geliyor: `resolveToday`, `journeyPlan`, `buildJourneySession`, `CoachMessages.today`, `QuickBreaks.pick`, `MindCatalog.suggestionFor`, `bodyCategories`, `FreeTier`.
- Eylemler aynı ve gerçek fonksiyonlara bağlı: Paywall, onboarding, yolculuk seansı, yolculuk haritası, program, seans, Mind, kütüphane, kendi seansını oluşturma, hareket detayı. Tek istisna, A ve B'deki "Tümü (n)" düğmesi: yalnız görsel bir yer tutucu, bir eyleme bağlı değil.
- Premium ve ücretsiz ayrımı aynı. Program etiketi kuralı `ProgramCard` ile aynı. Ücretsiz sürümde 1 kendi seansı notu korunuyor. Fiyat yazılmadı.
- Dört sekme, aynı simgeler, Manrope ve renk anlamları korunuyor: adaçayı yeşili hareket, kehribar nefes ve Mind, soğuk mavi koç.
- F1 düzeltmesi (dile duyarlı büyük harf) prototiplerde de kullanıldı.

---

## A: Premium Athletic

**Felsefe:** Spor markası gibi kendinden emin bir duruş. Ekrana büyük bir fotoğraf ve büyük bir sayı hâkim. "Bugün ne yapacağım?" sorusuna tek ve iddialı bir cevap veriyor.

| Başlık | Karar |
|---|---|
| Kompozisyon / yerleşim | Kenardan kenara fotoğraflı kahraman alanı (ekranın yaklaşık %55'i). Metin fotoğrafın altına taşıyor. Diğer bölümler düz siyah zeminde, kartsız. |
| Tipografi | Manrope 800, büyük başlıklar (38–44), negatif harf aralığı. "05 / 16" büyük, tabular rakam. Düğme etiketleri büyük harf. |
| Görsel hiyerarşi | 1) Fotoğraf + hafta numarası, 2) seans adı, 3) tek ana düğme. Ölçümler skor tablosu gibi. |
| Fotoğraf / illüstrasyon | Fotoğraf baskın. Maskot yok. Body'de programlar tam genişlik fotoğraf levhaları. |
| Kart ihtiyacı | Neredeyse hiç kart yok. Ayrım boşluk ve tipografiyle yapılıyor. |
| Boşluk / hizalama | 24 dp sol kenar çizgisi. Bölümler arasında geniş dikey boşluk. |
| Navigasyon görünümü | Düz siyah bar. Etkin sekmenin üstünde 3 px yeşil çizgi. Etiketler normal yazımda. |
| Düğme tasarımı | Köşe yarıçapı 4, keskin dikdörtgen. Büyük harf etiket ve ok. İkincil düğme çerçeveli. |
| Marka karakteri | Enerjik, iddialı, performans odaklı. |
| Premium hissi | Fotoğrafın kalitesine ve tipografinin cesaretine dayanıyor. Premium düğmesi çerçeveli ve kehribar simgeli. |

**Artıları**
- [G] İlk açılışta "Koçunla tanış" alanı güçlü ve tek bir eylem öne çıkıyor.
- [T] Mağaza ekran görüntülerinde en çok dikkat çeken yön bu olur.
- [G] Hafta numarası ve ilerleme bir bakışta okunuyor.

**Eksileri ve riskleri**
- [G] Büyük harf kullanımı Türkçede İngilizce marka kelimelerini bozuyor: "MİND", "PREMİUM". Bu yüzden prototipte nav ve Premium etiketleri büyük harften çıkarıldı. Bu konu F8 ile bağlantılı.
- [G] Kahraman fotoğrafı ekranın yarısını kaplıyor. 5. hafta görüntüsünde "Kısa molalar" ve Mind ancak kaydırınca görünüyor.
- [T] Evenly'nin fizyoterapi temelli ve "ölçülü hareket" vaadiyle gerilim yaratabilir. Yeni başlayan, yaşlı ya da ağrılı kullanıcıya fazla "spor salonu" gelebilir.
- [V] Her program ve seans için yüksek kaliteli fotoğraf gerekir. Bugünkü kütüphane bunu kısmen karşılıyor.

---

## B: Calm Wellness

**Felsefe:** Sakin, sıcak, yumuşak bir eşlikçi. Kullanıcıya baskı yapmadan "bugün de buradayım" diyor.

| Başlık | Karar |
|---|---|
| Kompozisyon / yerleşim | Ortalanmış selamlama ve tarih, altında hafta noktaları. Yuvarlak tonal paneller. Kahraman fotoğrafı kemer biçimli. |
| Tipografi | Manrope 600–700, orta boy başlıklar. Büyük harf hiç yok. Gövde metni daha geniş satır aralıklı. |
| Görsel hiyerarşi | 1) Selamlama, 2) yolculuk paneli, 3) koç notu (konuşma balonu). Daha yayvan, daha az keskin bir hiyerarşi. |
| Fotoğraf / illüstrasyon | İlk açılışta maskot (koç). Yolculukta kemer fotoğraf. Body kategorileri fotoğraf yerine simgeli. |
| Kart ihtiyacı | Çerçevesiz tonal yüzeyler, yarıçap 24–36. |
| Boşluk / hizalama | Geniş iç boşluk, ortalanmış metin. |
| Navigasyon görünümü | Yüzen hap biçimli bar. Etkin sekme simge ve etiketle tonal hap içinde, diğerleri yalnız simge. |
| Düğme tasarımı | Hap biçimli, içeriğe göre genişlikte. Linkler metin olarak. |
| Marka karakteri | Yumuşak, şefkatli, wellness odaklı. |
| Premium hissi | Sıcak degrade arka plan ve özenli boşluk. Premium, kehribar yıldız simgeli metin düğmesi. |

**Artıları**
- [T] Nefes ve Mind tarafıyla en uyumlu yön bu.
- [G] Koç notu konuşma balonu olunca kişisel bir ton kazanıyor.
- [T] Ağrılı ya da yeni başlayan kullanıcı için en az ürkütücü yön.

**Eksileri ve riskleri**
- [G] Yüzen nav, içeriğin üstüne biniyor. Bugün/5. hafta görüntüsünde koç notu nav'ın altında kalıyor. Gerçek uygulamada alt dolgu gerekir.
- [G] Etkin olmayan sekmelerde etiket yok. Simgeler tek başına anlaşılmayabilir; Mind ve İlerleme simgeleri belirsiz.
- [G] Ortalanmış metin uzun Türkçe ve Almanca başlıklarda iki satıra kırılıyor ("Üst vücut (göğüs, sırt ve kollar)").
- [T] Body ekranında "hareket" enerjisi zayıflıyor. Kas geliştirme hedefli kullanıcıya fazla yumuşak gelebilir.
- [G] Maskot ağırlıklı. Önceki incelemedeki F4/F5 (maskot ve fotoğraf karışımı) riskini artırıyor.
- [T] Wellness kategorisinin varsayılan görünümüne en yakın yön (Calm/Headspace çizgisi), yani ayırt ediciliği en düşük olan.

---

## C: Modern Health

**Felsefe:** Ölçülebilir ilerleme ve klinik netlik. Bir sağlık uygulaması gibi düzenli ama soğuk değil. Fizyoterapist kimliğine en yakın yön.

| Başlık | Karar |
|---|---|
| Kompozisyon / yerleşim | Kartsız modüller, ince ayırıcı çizgiler. Sıra şöyle: yolculuk zaman çizelgesi, sıradaki seans, kontrol noktası tablosu, hafta, kısa molalar, Mind. |
| Tipografi | Manrope 700 başlıklar, tabular rakamlar. "5 / 16 hafta" büyük ama ölçülü. Büyük harf yok. |
| Görsel hiyerarşi | 1) Yolculuk durumu, 2) sıradaki seans ve ana düğme, 3) ölçülen gelişim (8 → 12 tekrar, +4). |
| Fotoğraf / illüstrasyon | Fotoğraflar küçük ve bilgiye eşlik ediyor (96 dp küçük görsel). İlk açılışta tek bir orta boy fotoğraf. |
| Kart ihtiyacı | Yok. Modüller ince çizgilerle ayrılıyor. Yalnız fark değerleri (+4) küçük hap içinde. |
| Boşluk / hizalama | Sıkı ve düzenli bir ızgara. Satırlar sola hizalı, sayılar sağa hizalı. |
| Navigasyon görünümü | Material 3 NavigationBar: etkin sekme tonal hap içinde, tüm etiketler görünür. |
| Düğme tasarımı | Tam genişlik, yarıçap 12, simge ve metin. İkincil eylemler metin link. |
| Marka karakteri | Güvenilir, uzman, sakin bir kararlılık. |
| Premium hissi | Bilgi yoğunluğu ve özenden geliyor. Premium, app bar'da simge düğmesi (en az baskın hali). |

**Artıları**
- [G] Kontrol noktası gelişimi ("Duvar şınavı 8 → 12 tekrar +4") ilk ekranda görünüyor. Evenly'nin ölçme vaadi en açık burada.
- [G] 16 haftalık faz zaman çizelgesi (Temel, Gelişim, Güç) yolculuğun bütününü tek satırda gösteriyor.
- [G] Body ekranında programlar liste halinde ve hepsi görünüyor, taraması kolay.
- [T] Fizyoterapist kimliği ve "ölçülü hareket" vaadiyle en iyi örtüşen yön.

**Eksileri ve riskleri**
- [G] "Gelişim" fazının rengi mavi, bu da "mavi = AI koç / kamera" anlamıyla çakışıyor. Uygulanırsa faz renkleri yeniden düşünülmeli.
- [T] İlk açılışta duygusal çekim en düşük yön bu. Fotoğraf ve tipografi daha cesur olabilir.
- [G] Premium simge düğmesine indiği için keşfedilmesi zorlaşabilir. Bu, gelir açısından bir risk.
- [T] Doğru yapılmazsa "kurumsal sağlık uygulaması" gibi soğuk durabilir.

---

## Mevcut tasarımla ilgili gözlemler (karşılaştırmadan)
- [G] Mevcut Bugün ilk açılışta "SADECE EGZERSİZ YAPMA. DAHA İYİ HAREKET ET." üst başlığı fotoğrafın üstünde düşük kontrastla okunuyor.
- [G] Mevcut Body'de "Seanslarım" programlardan önce geliyor. Üç alternatifte programlar önce geliyor. Bu bir öncelik kararı ve uygulanmadan önce onaylanmalı.
- [G] DE ve ES çeviri dosyalarında yaklaşık 568 metin hâlâ İngilizce (ör. de `summary.title` "Session complete"). Kapsam dışı, mevcut bir sorun.

## Uygulanırsa etkilenecek dosyalar ve tahmini efor [V]

Ortak dosyalar:
- `lib/evenly/theme/evenly_theme.dart`: renkler, yarıçaplar, metin stilleri
- `lib/evenly/widgets/evenly_widgets.dart`: ortak kart, etiket ve düğme bileşenleri
- `lib/evenly/shell/evenly_shell.dart`: `EvenlyNavBar`
- `lib/evenly/today/today_tab.dart`
- `lib/features/body/ui/body_tab.dart`, `body_common.dart` (`ProgramCard`, `ExerciseTile`)
- `lib/features/body/ui/journey_widgets.dart` (`JourneyNextCard`)
- `lib/features/body/ui/custom_session_widgets.dart`, `lib/evenly/mind/mind_tab.dart` (`MindSuggestionCard`), `lib/evenly/premium/premium_button.dart`
- İlgili widget testleri (`test/evenly/screens_layout_test.dart` ve metin aramalı testler)

| Yön | Kapsam | Tahmini efor |
|---|---|---|
| A | Tema + nav + Bugün/Body yeniden yerleşim + yeni fotoğraf ihtiyacı + büyük harf kuralları | 6–9 iş günü + fotoğraf temini |
| B | Tema + yüzen nav (alt dolgu ve erişilebilirlik) + tonal yüzeyler + maskot kullanımı | 5–7 iş günü |
| C | Tema + M3 nav + modül yapısı + zaman çizelgesi ve kontrol noktası tablosu bileşenleri + faz renklerinin ayrıştırılması | 5–8 iş günü |

Notlar:
- Tahminler tek geliştirici ve yalnız Bugün ile Body içindir. Diğer sekmelerin uyarlanması ayrı iş.
- Kod düzeyinde bir dönüşüm olduğu için testlerin güncellenmesi eforun yaklaşık %25'ini alabilir.

## Öneri

**C'yi temel al, A'nın cesaretinden ölçülü alıntılar yap.**

Gerekçe:
1. [G] Evenly'nin farkı ölçme: kontrol noktaları, faz zaman çizelgesi, tekrar artışı. Bunu ilk ekranda en net gösteren yön C.
2. [T] Fizyoterapist kökenli bir ürün için güven, enerjiden daha değerli. C güven veriyor, A enerji veriyor.
3. [T] A'dan iki şey alınabilir: sıradaki seans alanında daha büyük fotoğraf, büyük tabular hafta numarası. B'den bir şey alınabilir: koç notunun konuşma balonu tonu.
4. [G] C'de faz rengi ile koç mavisinin çakışması çözülmeli.
5. [G] C'de Premium simge düğmesi yerine kısa bir metin etiketi düşünülmeli.

Bu bir tercih; karar sizin. Onay gelmeden uygulama ekranlarına dokunulmayacak.
