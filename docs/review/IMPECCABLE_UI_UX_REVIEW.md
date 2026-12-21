# Evenly – Bağımsız UI/UX Değerlendirmesi (Impeccable critique, native)

Method: design review only (detector not applicable, native platform) · Platform: `adaptive` · Tarih: 2026-12-21 · Dal: `feat/journey` (4f6da50)

> Kanıt kaynağı: Emülatörde yer olmadığından (Evenly kurulamıyor, /data ~549 MB boş) ekranlar **gerçek uygulama widget'larıyla, gerçek font ve görsellerle test ortamında** 412×915 dp (2x) olarak çizildi. Ödeme ekranı için 19 Aralık tarihli gerçek iPhone ekran görüntüsü kullanıldı. Animasyon, geçiş, dokunma hissi ve performans bu yöntemle **görülemez**.
> Görseller: `C:\Users\salim\AppData\Local\Temp\claude\s\805923011046\scratchpad\review\` (tek tek) ve `...\review\sheets\` (karşılaştırma tabloları).

Etiketler: **[G]** = gözlendi (render veya kodla doğrulandı) · **[T]** = tasarım tercihi/yargısı · **[V]** = varsayım, kullanıcı testi ya da gerçek veri gerekir.

---

## 1. Genel izlenim

Evenly'nin ürün mantığı (fizyoterapist kurgulu yolculuk, kontrol testleri, cihazda kalan kamera koçu, yarım seansa devam) kategorisinin üstünde. **Arayüz bunu göstermiyor.** Ekranlar karanlık kart yığınları, hap çipler, 24 px köşeli kutular ve her kartta tekrar eden "BÜYÜK HARF ÜST BAŞLIK + kalın başlık + gri açıklama" kalıbından oluşuyor; aynı iskelet bir meditasyon, yemek ya da finans uygulamasında da kullanılabilirdi. En büyük amatörlük sinyali **dört farklı görsel dilin aynı ekranlarda karışması** ve **renklerin anlam taşımaması.**

En büyük fırsat: Evenly'nin elinde başka kimsede olmayan veri var (eklem açısı, ROM, tempo, kontrol testi değerleri). Kimlik bu "ölçülü hareket" verisinden kurulabilir; stok yaşam tarzı fotoğraflarından değil.

### Design Specificity Verdict
- **LLM değerlendirmesi:** Kategoriyle değiştirilebilir (category-interchangeable). Ürüne özgü tek görsel an yok; özgün olan her şey (kontrol testi, açı ölçümü, fizyoterapist imzası) metinle anlatılıyor, tasarımla gösterilmiyor.
- **Deterministik tarama:** not applicable (native platform).
- **Görsel overlay:** uygulanamaz (Flutter, tarayıcı yok).

### İşe yarayanlar
1. **Özel seans düzenleyici** – net hiyerarşi, set/tekrar adımlayıcıları büyük ve tutarlı, alt CTA tek. Uygulamadaki en profesyonel ekran.
2. **Ses çalar** – tam ekran görsel + tek büyük oynat düğmesi + sade zamanlayıcı; görsel ile işlev iyi dengelenmiş.
3. **Tanıtım sayfaları (UX V2 sonrası)** – tek sayfa, büyük fotoğraf, net başlık, tek CTA.

---

## 2. Design Health Score (Nielsen)

| # | Heuristic | Puan | Ana sorun / sonraki puan |
|---|---|---|---|
| 1 | Sistem durumunun görünürlüğü | 3 | Seans özeti "tamamlandı" ile "yarım" diyor (F2) → 4 |
| 2 | Gerçek dünyayla uyum | 2 | TR büyük harf hatası (F1), "Kamera · Android", "düşük güven", "92%", karışık dil (F6, F12, F8) → 3 |
| 3 | Kontrol ve özgürlük | 3 | Geri/atla/devam iyi; kontrol noktası kartında 3 eşit eylem (F18) |
| 4 | Tutarlılık ve standartlar | 1 | Renk anlamı (F3), "koç" adı (F4), dört görsel dil (F5), 250+ sabit font boyutu (F7) → 2 |
| 5 | Hata önleme | 3 | Boş adla kayıt engelli, onaylar var |
| 6 | Tanıma > hatırlama | 3 | Favoriler, geçmiş, arama mevcut |
| 7 | Esneklik ve verim | 3 | Arama, özel seans, kısa molalar; kütüphane filtreleri ağır (F11) |
| 8 | Estetik ve sade tasarım | 2 | Metin yığınları, rozet gürültüsü, filtre duvarı (F10, F6, F11) → 3 |
| 9 | Hatalardan kurtulma | 2 | Hata ekranları incelenemedi; son mixer çökmesi bu alanın zayıf olduğunu gösterdi |
| 10 | Yardım ve dokümantasyon | 3 | "Nasıl yapılır", tanıtımlar, koç ipucu iyi |
| **Toplam** | | **25/40** | **Acceptable – kullanıcılar memnun olmadan önce ciddi iyileştirme gerekli** |

**Bilişsel yük:** 8 maddeden 4'ü başarısız (tek odak, ≤4 seçenek, gruplama, görsel hiyerarşi) → Kütüphane, Body ve Bugün (ilk açılış) için **yüksek**, diğer ekranlarda orta.

**Duygusal yolculuk (peak-end):** Seansın "zirve" anı olan özet ekranı çelişkili mesaj (F2) ve kalori/"Kilonu gir" notuyla sulandırılmış; nefes özeti ise ekranın %60'ı boş, zayıf bir kapanış. Kullanıcının en çok hatırlayacağı iki an şu an en zayıf iki an.

---

## 3. Bulgular (tamamı)

| ID | P | H | Nerede | Ne yanlış | Düzeltme | Tür |
|---|---|---|---|---|---|---|
| F1 | P1 | 2 | Tüm büyük harf üst başlıklar (31 `toUpperCase()`) | Dart'ın `toUpperCase()` Türkçeyi bilmiyor: render'da **"SADECE EGZERSIZ YAPMA. DAHA IYI HAREKET ET."**, **"HAFTA 5 · GELİŞIM"** görülüyor (doğrusu EGZERSİZ, İYİ, GELİŞİM). Türk kullanıcıya ilk saniyede "çeviri uygulaması" hissi verir | Dile duyarlı büyük harf yardımcısı (tr: i→İ, ı→I) ya da üst başlıkları büyük harf yerine küçük-kalın stil | [G] |
| F2 | P1 | 1 | Seans özeti | Başlık `_counts`'a, yarım kartı `_full`'a bakıyor: aynı ekranda **"Seans tamamlandı"** + **"Yaptığın kısım geçmişine yarım seans olarak kaydedildi"**; yolculukta **"5. hafta tamam! Sırada 6. hafta."** + "yarım seans". Ayrıca "kaldığın yer saklanıyor" notu (satır 386) `resumeKey` kontrolü yapmıyor, kayıt yokken de çıkabilir. *Bu hata benim son commit'imde (4f6da50) geldi.* | Yarım seansta başlık "Seansın bir kısmını yaptın"; hafta mesajı yalnız tam seansta; not için `resumeKey != null` şartı | [G] |
| F3 | P1 | 4 | Tüm uygulama | Amber aynı anda **Premium** (her sekmede sağ üst), **Mind'ın ana CTA'sı**, **kontrol testi**, **uyku kaydet** ve **uyarı** rengi. Yeşil Body CTA'sı, mavi AI koç. Kullanıcı neyin ücretli olduğunu renkten anlayamıyor; Premium düğmesi her ekranda ana eylemle yarışıyor | Renk rolleri: yeşil = eylem/ilerleme (tüm sekmelerde birincil CTA), amber = yalnız Mind içeriği vurgusu, Premium = nötr kontur + küçük altın işaret; uyarı için ayrı ton | [G] (karar [T]) |
| F4 | P1 | 4 | Bugün, Body, onboarding, kütüphane, hareket detayı | "Koç" üç ayrı şey: maskot ("Merhaba, ben Evenly… hareket koçum", "KOÇUN" balonu), kamera özelliği ("AI Hareket Koçu", "AI Koç destekli", "Kamera koçu", "AI KOÇ"), onboarding ("Koçunla tanış"). Kullanıcı kamera koçunu açmadan "koçum benimle konuşuyor" sanabilir veya tersi | Maskot = "Evenly"; kamera = tek ad ("Kamera koçu"); onboarding = "Planını oluştur" | [G] |
| F5 | P1 | 4 | Body, Bugün, Mind, kamera | Dört görsel dil yan yana: foto-gerçekçi AI insanlar (program/tanıtım kartları), gri stüdyo egzersiz fotoğrafları, renkli zeminli düz vektör karakterler (kategori kartları), parlayan 3D objeler (nefes kartları) + karikatür maskot. Body sekmesinde üçü aynı kaydırmada | Tek sanat yönetimi: egzersiz stüdyo fotoğrafları ana dil; kategori kartları aynı stüdyo dilinde ya da tipografik; Mind kendi ikinci dilini (doku/ışık) korur ama Body'ye girmez | [G] (hangi dil [T]) |
| F6 | P2 | 2 | Kütüphane, program, önizleme, hareket detayı | Her satırda **"Kamera · Android"** rozeti: platform jargonu ve tekrar gürültüsü. iOS'ta hareket detayında "Kamera · Android … bu cihazda henüz yok" yazıyor: kullanıcıya sahip olamayacağı özelliği gösteriyor | Rozet yalnız destekleyen cihazda, tek küçük kamera ikonu; açıklama hareket detayında bir kez | [G] |
| F7 | P2 | 4 / a11y | Tema ve tüm ekranlar | `textFaint #8A8176` kart üzerinde **4.22:1**, `surfaceHigh` üzerinde **3.82:1** (AA 4.5 altı) ve bu renk 10–12 sp yazılarda. 9–10 sp yazı 25 yerde. `EvenlyText` dışında 250+ sabit `fontSize` (9'dan 96'ya 25 farklı değer) | textFaint'i ~#A39A8E'ye çek; en küçük yazı 12 sp; tüm metinleri 6–7 rollük tip ölçeğine bağla | [G] |
| F8 | P2 | 2 | Alt menü, geçmiş | "Bugün · **Body** · **Mind** · İlerleme" ve geçmişte "Mind" rozeti: aynı menüde iki dil | Ya bilinçli marka adları (o zaman her dilde aynı ve tüm başlıklarda tutarlı) ya da yerelleştirme | [G] (karar [T]) |
| F9 | P2 | 8 | Bugün (ilk açılış) | Henüz plan yokken 0/3 boş halkalı hafta kartı ekranın en üstünde; büyük kahraman kartında üst başlık fotoğrafın üzerine biniyor; aynı "Koçunla tanış" Body sekmesinde ikinci kez. Gece "İyi geceler" selamı Türkçede vedalaşma ifadesi | İlk açılışta hafta kartını gizle, tek kahraman kartı; Body'deki tekrarı kaldır; gece "İyi akşamlar" | [G] / selam [T] |
| F10 | P2 | 8 | Program detayı | Seans listesinden önce 7 metin bloğu: etiketler, başlık, açıklama, 4'lü istatistik, uzun açıklama, hedef kitle, sorumluluk reddi, **"1 hareket uygun alternatifi olmadığı için çıkarıldı"** (sistem iç mesajı) | Başlık + tek cümle + istatistik; geri kalanı "Program hakkında" açılırına; çıkarma notu yalnız ilgili seansta | [G] |
| F11 | P2 | 7/8 | Hareket kütüphanesi | Sonuçtan önce vücut figürü sırası + 4 çip sırası ≈ 25 seçenek. Beş beyaz manken birbirinden zor ayrılıyor | Arama + tek "Filtrele" düğmesi (alt sayfa), seçili filtreler tek satır çip | [G] |
| F12 | P2 | 2/4 | Kamera sonucu | İstatistik kutuları farklı yüksekliklerde, kaydırmalı (merdiven) diziliyor; TR'de **"92%"** (doğrusu "%92"); "düşük güven" teknik jargon | Eşit ızgara; `NumberFormat.percentPattern(locale)`; "emin değiliz" gibi sade ifade | [G] |
| F13 | P2 | 4/8 | Uyku | "Sağlıklı aralıktasın" ile kırmızımsı **"25 dk eksik"** aynı kartta çelişik sinyal. Ücretsiz kullanıcıda "Uyku içgörüleri" ekranı Uyku merkeziyle neredeyse aynı | Tek ana sinyal (skor ya da hedef); eksik süre nötr renk; içgörüler ekranı ücretsizde ayrı ekran olmasın | [G] |
| F14 | P2 | 4 | Ses kütüphanesi, favoriler | Aynı kartta kilit ve "+" ikonu birlikte; favorilerde kilitli sesler kilitle listeleniyor | Kilitli kartta tek ikon; "+" yalnız erişilebilir seste | [G] |
| F15 | P2 | 1/8 | İlerleme | (a) Kontrol testi sonuçları olan yolculuk kullanıcısına "Gelişimin burada birikecek" boş durumu çıktı, Bugün ise aynı anda "Şınav 8→12" diyor; (b) "0 hafta üst üste" gibi sıfır istatistik; (c) ilerleme içinde kilitli kalori kartı; (d) "2 dakika nefes" ile geçmişteki "1 dk 35 sn" yuvarlama farkı | (a) boş durum kararı yalnız geçmişe değil test sonuçlarına da baksın; (b) sıfırları gizle; (c) upsell'i ilerlemeden çıkar | (a) [V] sentetik veriyle görüldü, gerçek veriyle doğrulanmalı; (b–d) [G] |
| F16 | P3 | 8 | Nefes kurulum | 9 arka plan sesi çipi aynı anda (≤4 kuralı) | "Önerilen: Nehir Akıntısı · Değiştir" tek satır | [G] |
| F17 | P3 | 4 | Mind | "Sesleri karıştır" iki satıra kırılıyor; ihtiyaç kartlarının köşesindeki boş daire ne işe yaradığını söylemiyor | Kısa etiket ("Karıştır"); daireyi kaldır ya da anlamlı ikon | [G] / daire işlevi [V] |
| F18 | P3 | 3 | Bugün – kontrol noktası | 3 eşit ağırlıklı eylem, "Antrenmana geç" kırılıyor; test ekranının %60'ı boş | Tek CTA + tek metin bağlantı ("Sonra"); test ekranında 3 testin önizlemesi | [G] |
| F19 | P3 | 8 | Nefes özeti, seans özeti | Nefes özeti çok boş; seans özetinde zirve anında kalori tahmini + "Kilonu gir" | Özet = başarı + bir anlamlı veri + sonraki adım; kilo isteği ayarlara | [G] / peak-end [T] |
| F20 | P2 | 8 | Ödeme (19 Ara iPhone) | Plan seçimi karşılaştırma tablosunun altında; yıllık kartta "Yılda bir ödenir / Yılda bir kez ₺999,99 ödenir (aylık ≈ ₺83,33)" aynı bilgi üç kez | Planlar ilk ekranda, tablo altta; kartta fiyat + "aylık ≈ ₺83" tek satır | [G] (eski sürüm) |
| F21 | P3 | 8 | Body – Seanslarım | Seans adı "Akşam kuvvet ve esneme s…" kesiliyor | Kart 2 satır ad, meta tek satır | [G] |
| F22 | P3 | 9 | Mixer (boş) | Boş alt sayfa, tek cümle; doğrudan eyleme götürmüyor | "Ses ekle" düğmesi ve 2–3 önerilen karışım | [G] |

---

## 4. Ekran ekran değerlendirme

Puanlar 10 üzerinden: **G** = görsel kalite, **UX** = kullanıcı deneyimi.

### Bugün — G 6 · UX 6 · Öncelik: Yüksek
- **Değerlendirme:** UX V2 ile tek ana görev mantığı doğru kuruldu; yolculuk kartı güçlü. Ama üst kısım hâlâ üç şeyle yarışıyor: Premium hapı, hafta şeridi, kahraman kart.
- **Hatalar:** F1 (EGZERSIZ/IYI, GELİŞIM), F9, F3 (Premium amber), F18.
- **Fark edilmemiş:** Hafta şeridi büyük bir kart kaplıyor ama ilk açılışta sıfır bilgi taşıyor. Kahraman karttaki üst başlık (slogan) fotoğrafın en kalabalık yerine biniyor.
- **Kaldır:** İlk açılışta hafta kartı; kahraman karttaki slogan üst başlığı; Premium hapı (profil/ayarlar ve doğal upsell noktaları yeter).
- **Yeniden tasarla:** Hafta şeridi → başlığın altında tek satır ince ilerleme ("Bu hafta 1/3 ●●○").
- **Öneri:** Apple Fitness+ "Up Next" gibi: üstte selam + tek satır hafta durumu, altında tam genişlik tek kart, sonra kısa molalar. **Fayda:** İlk 3 saniyede "ne yapmalıyım" sorusu tek cevaba iner.

### Body — G 5 · UX 5 · Öncelik: Yüksek
- **Değerlendirme:** Bölüm sırası mantıklı, ama tek kaydırmada üç farklı sanat dili (F5) ve iki ayrı başlangıç kartı var.
- **Hatalar:** F5, F9 (Koçunla tanış tekrarı), F21, F3.
- **Fark edilmemiş:** Kategori kartlarının altı farklı doymuş zemin rengi (turuncu, arduvaz, yeşil, kiremit, mavi, bej) uygulamanın sakin paletini bozuyor; ekranda en çok dikkat çeken yer en az önemli bölüm oluyor.
- **Kaldır:** Kategori kartlarının renkli zeminleri; "Yolculuğuna ek ya da ara verdiğinde" alt başlığı (anlaşılmıyor).
- **Yeniden tasarla:** Kategoriler → 2 sütun sade liste ya da stüdyo fotoğraflı küçük kare.
- **Fayda:** Görsel gürültü azalır, programlar (asıl değer) öne çıkar.

### Hareket kütüphanesi — G 5 · UX 4 · Öncelik: Yüksek
- **Hatalar:** F11, F6.
- **Öneri:** Arama + "Filtrele (2)" düğmesi → alt sayfada 4 grup. Liste satırı: görsel, ad, "Kuvvet · Başlangıç", sağda küçük kamera ikonu. **Fayda:** İlk sonuç ekranın üst yarısına çıkar.

### Program detayı — G 5 · UX 5 · Öncelik: Orta
- **Hatalar:** F10, F6.
- **Öneri:** Tam genişlik kapak görseli + başlık + 4'lü istatistik; "Program hakkında" açılır; seans listesi hemen altında. **Fayda:** Kullanıcı "ne yapacağım"ı okumadan görür.

### Seans önizleme — G 6 · UX 7 · Öncelik: Düşük
- İyi: Kısa/Standart/Uzun seçimi ve bölümlenmiş liste net.
- **Hatalar:** F6 (her satırda rozet). Kalori notu + "Kilonu gir" her önizlemede tekrar ediyor.
- **Öneri:** Kalori satırını tek kısa metne indir ("≈30 kcal").

### Hareket detayı — G 6 · UX 6 · Öncelik: Orta
- **Hatalar:** F6, F4 ("AI Hareket Koçu"). Kahraman görselde baş kırpılmış (kadının başı kadrajın dışında).
- **Öneri:** Kamera kutusu yalnız destekleyen cihazda; görsel odak noktası düzeltilsin.

### Seans özeti — G 6 · UX 4 · Öncelik: **Kritik**
- **Hatalar:** F2 (çelişki), F19.
- **Yeniden tasarla:** Üstte gerçek durum ("Tamamlandı" / "Bir kısmını yaptın"), 3 istatistik, tek "Nasıl geçti?" satırı (3 ikon), rozet varsa küçük. Yarım seans notu tek satır.
- **Fayda:** Zirve anı net ve güven verici olur; yanlış bilgi kalkar.

### Özel seans düzenleyici — G 7 · UX 7 · Öncelik: Düşük
- Uygulamanın en iyi ekranı. Tek not: alttaki ağrı uyarısı küçük ve soluk (F7).

### Mind — G 6 · UX 6 · Öncelik: Orta
- **Değerlendirme:** Amber ton ve doku görselleri Mind'a kendi karakterini veriyor (bu iyi). Ancak ana CTA'nın Premium ile aynı renk olması (F3) burada en görünür.
- **Hatalar:** F17, F3.
- **Kaldır:** Hızlı bağlantılar satırı (Favoriler ve Karıştır) içerik bölümlerinin başlık eylemlerine taşınabilir.

### Nefes kurulum — G 6 · UX 6 · Öncelik: Düşük
- **Hatalar:** F16. "Nasıl yapılır" + adım kartı + süre + ses + başka nefes: tek seferde beş karar.
- **Öneri:** Varsayılanla tek dokunuşta başlat; ayarlar "Özelleştir" altında.

### Nefes özeti — G 5 · UX 5 · Öncelik: Düşük
- **Hatalar:** F19. "İlerleme sekmesine kaydedildi" teknik dil.
- **Öneri:** Nefes öncesi/sonrası "Nasıl hissediyorsun?" tek dokunuş, haftalık nefes dakikası.

### Sesler / Ses çalar / Mixer — G 6/7/5 · UX 5/7/5 · Öncelik: Orta
- **Hatalar:** F14, F22. Ses çalarda üstte "DURAKLATILDI", ortada oynat, altta "Durdur": iki farklı durdurma kavramı.
- **Öneri:** Çalarda tek oynat/duraklat; "Durdur" yalnız karışım varken.

### Uyku / Uyku kaydı / Rüya günlüğü — G 6/6/6 · UX 5/7/6 · Öncelik: Orta
- **Hatalar:** F13. Uyku kaydında üç satırlık ayar listesi iyi.
- **Öneri:** Oura benzeri tek skor + 2 katkı faktörü; eksik süre nötr renk.

### İlerleme / Geçmiş / Rozetler — G 5/6/5 · UX 5/6/5 · Öncelik: Yüksek
- **Hatalar:** F15, F8 ("Mind" rozeti).
- **Fark edilmemiş:** Boş durum ekranın %20'sini kaplıyor, kalan %80 boş. Rozetler ekranında 12 rozet aynı gri, kilitli/açık ayrımı zor.
- **Yeniden tasarla:** İlerleme = (1) bu hafta, (2) kontrol testi grafiği (Evenly'nin en özgün verisi en üstte), (3) toplamlar, (4) rozetler. Upsell yok.
- **Fayda:** Kullanıcı "gelişiyor muyum?" sorusunun cevabını ilk ekranda görür; özgün veri kimliğe dönüşür.

### Kamera koçu (kurulum / canlı / sonuç / tanıtım) — G 5/6/5/7 · UX 6/6/5/7 · Öncelik: Orta
- **Hatalar:** F12, F4. Kurulum ekranının alt yarısı boş; "Kameraya yan dön" kartı başlık gibi değil, düğme gibi görünüyor.
- **Öneri:** Kurulumu tanıtımdaki görselli 3 adım diliyle birleştir (zaten daha iyi tasarlanmış). Sonuçta açı değerini yay göstergesiyle göster: Evenly'ye özgü görsel an.
- **Not:** Canlı ekrandaki böcek (Debug) ikonu yalnız geliştirici modunda (`dev.enabled`) çıkıyor; testte göründü, sürümde görünmediği varsayılıyor [V].

### Onboarding (ilk sayfa) — G 6 · UX 7 · Öncelik: Düşük
- İyi: Tek mesaj, 3 madde, tek CTA, "1/8" ilerleme. Maskotun "hareket koçum" demesi F4'ü başlatıyor.

### Kontrol noktası — G 5 · UX 6 · Öncelik: Düşük
- **Hatalar:** F18.

### Ödeme (Premium) — G 6 · UX 5 · Öncelik: Yüksek (gelir)
- **Hatalar:** F20. Güven satırı (fizyoterapist, iptal, kamera gizliliği) değerli ama planların altında kalıyor.
- **Öneri:** Üst: tek cümle değer + plan kartları + CTA; alt: karşılaştırma tablosu ve yasal metin. **Fayda:** Karar ilk ekranda verilir, kaydırma gerekmez.

---

## 5. Persona kırmızı bayrakları

- **Jordan (ilk kez kullanan):** Bugün'de "Koçunla tanış" ile Premium'u aynı ağırlıkta görür; "Kamera · Android" ve "düşük güven" ifadelerinde takılır; Body'de üç ayrı başlangıç noktası (Koçunla tanış, Kendi seansını oluştur, programlar) arasında kararsız kalır.
- **Casey (tek elle, bölünen kullanıcı):** Yarım seansa devam akışı iyi. Ama özet ekranı "tamamlandı" dediği için devam edebileceğini fark etmeyebilir (F2).
- **Sam (erişilebilirlik):** 10–12 sp soluk metinler AA altında (F7); renk tek başına anlam taşıyor (amber = premium mu, uyarı mı?).
- **Ara vermiş, evde ekipmansız başlayan yetişkin (PRODUCT.md `## Users`):** Güven arıyor. Foto-gerçekçi AI modeller ve tutarsız görseller "bu uygulama gerçek bir fizyoterapistin işi mi?" sorusunu doğurur [V – kullanıcı testi gerekir].

---

## 6. Evenly'ye özgü tasarım karakteri (öneri)

**"Ölçülü hareket"**: fizyoterapistin defteri gibi sakin, kesin, sıcak.
- **Kimlik verisi:** Eklem açısı yayları, tempo çizgisi, kontrol testi grafiği uygulamanın imza görselleri olur (ilerleme, kamera sonucu, kontrol noktası).
- **Tek fotoğraf dili:** Gri stüdyo egzersiz fotoğrafları zaten en dürüst ve tutarlı varlık; program ve kategori görselleri aynı ışık ve zeminde. Yaşam tarzı AI fotoğrafları yalnız tanıtım/onboarding'de, hiç değilse tek stil rehberiyle.
- **Renk = anlam:** Yeşil eylem ve ilerleme, amber Mind dünyası, mavi kamera; Premium renk değil, ikon.
- **Tipografi:** Manrope 6 rol (Display 30, Title 24, Heading 18, Body 15, Label 13, Caption 12). Büyük harf üst başlıklar yalnız bölüm başında, kart içinde değil.
- **Kart azaltma:** Bölüm başlıklı düz listeler; kart yalnız dokunulabilir bir bütünse.

**Referanslar** (bu oturumda canlı incelenmedi, genel bilgiye dayanıyor): Apple Fitness+ (tek "sıradaki" kartı, tipografi öncelikli), Nike Training Club (tutarlı fotoğraf yönetimi), Headspace (tek illüstrasyon dili), Oura (tek skor + katkı faktörleri), Strava (veri kimliği).

---

## 7. Çalışma planı

| Faz | Kapsam | Bulgular | Tahmini süre | Not |
|---|---|---|---|---|
| 0 – Hatalar | TR büyük harf yardımcısı, seans özeti başlık/yarım mantığı, yüzde biçimi, platform rozeti | F1, F2, F12, F6 | 0,5–1 gün | Kararsız tercih yok, doğrudan yapılabilir |
| 1 – Tasarım sistemi | Renk rolleri, tip ölçeği zorunluluğu, kontrast, en küçük yazı 12 sp | F3, F7 | 2–3 gün | Renk rolleri için onayın gerekli |
| 2 – Dil ve isimlendirme | "Koç" terimleri, menü dili kararı, metin sadeleştirme | F4, F8, F10, F19 | 1–2 gün | Ad seçimi senin kararın |
| 3 – Ekran sadeleştirme | Bugün ilk açılış, Kütüphane filtre sayfası, İlerleme yeniden sıralama, Uyku tek sinyal, Ödeme sırası, Nefes kurulumu | F9, F11, F13, F15, F16, F18, F20, F22 | 3–5 gün | Ekran bazında onay |
| 4 – Sanat yönetimi | Tek görsel dil, kategori ve program görselleri | F5, F14 | Varlık üretimine bağlı | En büyük etki, en çok emek |
| 5 – Doğrulama | Emülatör + gerçek cihaz, 4 dil, yazı ölçeği 1.3, TalkBack/VoiceOver | — | 1 gün | Emülatör disk sorunu çözülmeli |

Kullanıcı testi gerektiren varsayımlar: AI fotoğrafların güveni düşürdüğü (F5/persona), Premium hapının dönüşüme etkisi, İngilizce menü adlarının marka değeri (F8), hafta şeridinin motivasyon etkisi.

---

## 8. İncelenemeyen ekranlar ve sınırlar

- **Hiç incelenemedi:** Profil ve güncel ödeme ekranı (test ortamında satın alma/hesap sağlayıcısı gerektirdiği için hata verdi; ödeme için yalnız 19 Ara iPhone görüntüsü), hesap/giriş ekranı, seans oynatıcı (canlı), nefes oynatıcı (animasyonlu), kısa mola oynatıcı, koç sesi ayarları, Almanca/İspanyolca ekranlar.
- **Çizildi ama ayrıntılı bakılmadı:** Yolculuk haritası, boş favoriler/rüya/içgörü durumları.
- **Bu yöntemle görülemeyen:** Animasyon ve geçişler, dokunma hissi, kaydırma performansı, gerçek iOS görünümü, sistem çubukları ve çentik.
- **Gerçek cihaz değil:** Tüm görüntüler test ortamı render'ı; renk ve yazı oluşumu cihazdan az farklı olabilir.

---

## 9. Run Notes

- `impeccable context` çalıştırılmadı (motor ikilisi indirilmedi, onay gerekiyor) → "Context loading did not run; existing project context read directly" yolu izlendi; PRODUCT.md elle oluşturuldu.
- Native platform: `impeccable detect` uygulanmaz; Assessment B yok, degraded değil.
- Snapshot kaydı (`critique-storage`) motor gerektirdiği için yapılmadı. Trend yok (ilk çalıştırma).
