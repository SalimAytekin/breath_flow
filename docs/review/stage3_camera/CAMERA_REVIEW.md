# Aşama 3 — Kameralı antrenman ve AI Koç: tasarım incelemesi

Tarih: 2026-12-22 · Durum: **öneri, uygulanmadı**. Tasarım kararı birlikte verilecek.

Görüntüler `render_workout_flow_test` ile bugünkü koddan alındı (`00_overview.jpg` ve tek tek dosyalar). Testte kameranın kendi görüntüsü olmadığı için kamera alanı siyah çıkıyor; üstüne binen her şey gerçektir.

**Temel senaryo:** Telefon yerde ya da rafta, kullanıcı yaklaşık 2 metre uzakta, yandan ya da önden duruyor. Ekrana dokunamıyor, yalnız bakıyor ve dinliyor.

## 2 metreden okunabilirlik (hesap)

Pixel 9 Pro'da 1 dp ≈ 0,16 mm. 2 metreden rahat okunan bir rakam için büyük harf yüksekliği en az ~10 mm olmalı (yaklaşık 20 yay dakikası). Bu da ~60 dp harf yüksekliği, ~85–90 dp yazı boyu demek. Bir bakışta okunması için ise 120 dp ve üstü gerekir.

| Öğe | Bugün | 2 m'de |
|---|---|---|
| Tekrar sayacı (kameralı) | 44 dp, sol alt köşe | ~5 mm harf: ancak 1 m'den okunur |
| "Tekrar · Hedef 12" | ~11 dp | Okunmaz |
| Yönerge ("Yavaşça aşağı in") | ~18 dp, kart içinde | ~2 mm: okunmaz, ancak sesle anlaşılır |
| Durum ("Takip ediliyor", "Seni arıyorum") | ~11 dp hap | Renk seçilir, yazı okunmaz |
| Kamerasız oynatıcının sayacı (karşılaştırma) | 56–118 dp | İyi |

**Sonuç:** Kameralı ekran, kamerasız oynatıcıdan daha uzak kullanıldığı hâlde daha küçük yazıyla çalışıyor. Bugün asıl taşıyıcı ses.

## Ekran ekran

### 1. Kamera tanıtımı (`2_camera_intro_1`, `2_camera_intro_2`)
- **İyi:** fotoğraf kalitesi, gizlilik vurgusu, "Atla".
- **Sorun:** Kurulum maddeleri ("2 metre uzağa, sabit koy", "tüm vücut kadrajda", "aydınlık ortam") burada, beta penceresinde ve kurulum ekranında, yani üç kez tekrarlanıyor.
- **Gereksiz metin:** "Desteklenen hareketlerde kamera tekrarlarını, tutuş süresini ya da hareket süresini takip eder. Her hareket yalnızca ölçebildiğini gösterir." Teknik kalıyor, ilk açılışta gerekmez.

### 2. Beta penceresi (`2_beta_sheet`)
- Tanıtımın kısa kopyası. Tek yeni bilgi "3 ücretsiz tek hareket denemen var".
- **Öneri:** Pencereyi kaldır, kota satırını kurulum ekranının alt satırına taşı. "Beta" etiketi mağaza dilinde kullanılmıyor (kararınız); uygulama içinde de görünürlüğü azaltılmalı.

### 3. İzin reddedildi (`2_permission_denied`)
- Standart Material AlertDialog; Evenly'nin cam ve panel dilinin dışında.
- **Öneri:** Kurulum ekranının içinde tek satırlık durum ("Kamera izni kapalı · Ayarlar") ve "Kamerasız devam et" düğmesi. Kullanıcı akıştan atılmasın.

### 4. Kamera kurulumu (`2_camera_setup`)
- Liste ağırlıklı, uzun bir ekran:
  - "Kurulum" başlığı altında 3 madde,
  - "Dik dur, ayaklar kalça genişliğinde",
  - "Kamera bu harekette şunları takip eder" başlığı altında 3 madde ve "beta; tam form analizi değildir".
- Tek görsel yok. Telefonun nereye, hangi yükseklikte ve açıda konacağı yazıyla anlatılıyor.
- **Öneri:** Tek bir kurulum çizimi (telefon, 2 m, yan/ön açı) ve tek bir ana düğme: "Kamerayı aç". Takip edilen ölçümler katlanır bir "Ne ölçülür?" satırına.

### 5. Hareket algılama ve hazır ol (`2_camera_waiting`, `5_ready`)
- "Seni arıyorum" kırmızı bir hap içinde. Kırmızı hata gibi algılanıyor, oysa durum normal.
- Sıradaki pozisyonun küçük kartı sol altta; 2 m'den görünmez.
- "Seni görünce başlayacağım. Kameraya göre pozisyona geç." metni ~13 dp.
- **Öneri:**
  - Kamera görüntüsünde kişinin durması gereken alanı gösteren ince bir **hedef çerçevesi**: ayak hizası çizgisi ve boydan kutu.
  - Kişi alana girince çerçeve naneye dönsün ve sesli "Hazırsın" desin.
  - Arama durumu amber olsun, kırmızı değil.

### 6. Kameralı oynatıcı (`3_player_camera`)
- Sayaç (44 dp) ve "Tekrar · Hedef 12" sol alt köşede, Bitti düğmesinin yanında. En önemli bilgi en küçük ve en kenarda.
- Yönerge kartı ("Yavaşça aşağı in", "Topukların yerde, göğsün dik kalsın") iki satır, ~13–18 dp.
- Üstte iki hap (durum, set) ve sağ üstte üç ikon (kamera kapat, kamera değiştir, ses). Ekranın dört köşesi de dolu.

### 7. Tekrar sayımı
- Sayaç değişiminde animasyon var ama küçük.
- **Öneri:** Her tekrarda kısa bir ses ve titreşim. Uzaktan görülecek tek büyük rakam. Hedefe 2 tekrar kala ses tonunun değişmesi.

### 8. Form uyarıları (`CoachWarningBadge`)
- Alt ortada küçük bir rozet; 2 m'den okunmaz. Uyarılar sesle de söyleniyor.
- **Öneri:** Uyarıyı ekranın üst kenarı boyunca bir renk şeridi ve en fazla 2–3 kelimeyle ver ("Dizler dışa"). Bedenin üstüne binmesin. Klinik olarak "kesin değil" etiketi sonuç ekranında kalsın.

### 9. Dinlenme (`5_rest_camera`)
- Kamera açık kalıyor (iyi: kişi yerini görüyor). Sıradaki pozisyon kartı sol altta küçük. Sayaç 41 sol altta küçük. "+15 sn" sağda küçük bir hap.
- **Öneri:** Dinlenmede kamerayı karart. Kamerasız oynatıcının dinlenme düzenini (büyük halka sayaç, sıradaki hareketin fotoğrafı) kullan. Kamera küçük bir önizlemeye inebilir.

### 10. Takip kaybı
- Durum hapı "Seni arıyorum" ya da kayıp durumunda kırmızıya dönüyor. Sayım duruyor, ama 2 m'den neden durduğu anlaşılmıyor.
- **Öneri:** Ekranın kenarı amber yansın, sesli "Seni göremiyorum, kadraja geri gel" denilsin. Kayıp birkaç saniyeden uzun sürerse oynatıcı kendini duraklatsın; devam yine açık "Devam et" ile olsun (Aşama 2.1 kuralı). Bugünkü davranış bu inceleme sırasında cihazda denenmedi.

### 11. Duraklatma (`6_pause_camera`)
- Kamerasız oynatıcıyla aynı panel. Tutarlı, olduğu gibi kalmalı.

### 12. Tek hareket kamera sonucu (`7_camera_result`)
- **İyi:** "Kameranın saydığı tekrar", süre, yarım deneme, takip oranı ayrı ayrı. "Kesin değil" ve "tıbbi değerlendirme değildir" notları var.
- **Sorun:**
  - 4 kart, 1 açı kartı ve 2 uyarı satırıyla yoğun bir ekran.
  - "Takip süresi oranı %92" kullanıcı için anlamsız; kalite verisi.
  - "Diz bükülme açısı: Ortalama 77°" bağlamsız.
  - Ana eylem yalnız "Tamam".
- **Öneri:**
  - Tek büyük sonuç: "8 tekrar · 1:04".
  - Tek bir dikkat noktası: "En sık: gövde öne eğiliyor".
  - Açı ve takip oranı katlanır "Ayrıntılar"a.
  - Ana eylem: "Bir set daha" ya da "Seansa dön".

## Gereksiz ya da tekrarlanan metinler (özet)

1. Kurulum maddeleri 3 yerde (tanıtım, beta penceresi, kurulum).
2. "Görüntün cihazında işlenir, kaydedilmez" 5 yerde (tanıtım, beta, izin, kurulum, sonuç). Bir kez, kurulumda, kalıcı küçük bir kilit simgesiyle yeterli.
3. "Beta / doğrulanmadı / tam form analizi değildir" 3 yerde.
4. "Kamera bu harekette şunları takip eder" bloğu: kullanıcıya teknik sınıflandırma anlatıyor.

## Birbirinden gerçekten farklı 3 alternatif

Kaba maketler (gerçek kod değil): `alternatives.jpg`, `alt_A_kenar_seridi.jpg`, `alt_B_bolunmus.jpg`, `alt_C_uzaktan_bakis.jpg`. Kişi 2 m kadrajına göre yerleştirildi.

### A — Kenar şeridi
- **Fikir:** Kamera tam ekran. Bilgi yalnız üst ve alt kenardaki iki koyu şeritte durur. Durum, ekranın çevresindeki ince ışıkla verilir: nane izleniyor, amber düzelt, kırmızı kayıp.
- **Üst şerit:** solda dev sayaç (~120 dp, "7 / 12"), sağda set ve tek komut ("Aşağı in", ~34 dp).
- **Alt şerit:** duraklat ve bitti.
- **Artı:** Kamera ve beden olduğu gibi kalıyor. Tek bakışta sayı, komut ve renk görülüyor. Bugünkü yapıya en yakın, uygulaması orta zorlukta.
- **Eksi:** Üst şerit, kişi kadrajın üstüne yakınsa başı kapatabilir; hedef çerçevesiyle önlenir. Yan yatarak yapılan hareketlerde şerit boş alan yer.

### B — Bölünmüş ekran
- **Fikir:** Ekranın üst %60'ı kamera ve üstüne hiçbir şey binmiyor (yalnız küçük bir izleme noktası). Alt %40, kamerasız oynatıcının aynı hiyerarşisi: hareket adı ve set, dev sayaç (~150 dp), tek komut, kontrol çubuğu.
- **Artı:** Bedenin üstüne kesinlikle bir şey binmiyor. Kamerasız ve kameralı oynatıcı aynı dili konuşuyor, öğrenmesi yok. En okunur sayaç ve komut bu alternatifte.
- **Eksi:** Kamera alanı küçüldüğü için kişi küçük görünüyor; kullanıcı kendi formunu daha az görüyor. Yatay hareketlerde (plank, köprü) kamera alanı dar kalıyor; bu hareketlerde yatay telefon önerilmeli.

### C — Uzaktan bakış
- **Fikir:** Kamera tam ekran. Kişinin olmadığı yan boşlukta tek bir dev sayı (~200 dp) duruyor; kişi kayarsa sayı öbür yana geçiyor. İlerleme, ekranın altındaki yay ile gösteriliyor. Form uyarısı, üst kenarın tamamını kaplayan amber bir şerit ve 2 kelimeyle veriliyor.
- **Kontrol:** Ekranda kontrol yok; ekrana dokunmak duraklatıyor.
- **Artı:** 2 m'nin de ötesinden okunuyor. Ekran en sade hâlinde, "ayna" hissi güçlü. Ses ve renkle birlikte, bakmadan da kullanılabilir.
- **Eksi:** Kişinin yerine göre sayının yer değiştirmesi ek mantık istiyor. Önden duruşta yan boşluk dar olabilir. Kontrollerin gizli olması ilk kullanımda öğretilmeli. Uygulaması en zor seçenek.

### Benim önerim

**A temel alınsın; C'den iki şey eklensin:** üst kenarın tamamını kaplayan form uyarısı şeridi ve sayının kişiye göre yer değiştirmesi. **Dinlenme ekranı B gibi olsun:** kamera küçülür, kamerasız oynatıcının dinlenme düzeni kullanılır.

Böylece kamera ve beden açık kalıyor, sayaç ve komut 2 m'den okunuyor, dinlenmede de kamerasız oynatıcıyla aynı dil kullanılıyor. Kurulum, sonuç ve izin ekranları hangi alternatif seçilirse seçilsin yukarıdaki önerilerle sadeleşir.

## Gerekli görsel malzemeler

1. **Kurulum çizimi.** Telefon yerde ya da rafta, ~2 m, bel hizası; kişi yandan ve önden iki varyasyon. Tek sahne, Evenly paleti.
2. **Hedef çerçevesi çizgi seti.** Ayak hizası ve boydan kutu. Vektör; kodla çizilebilir, görsel gerekmez.
3. **Kamera tanıtım fotoğrafı.** Bugünkü iyi, korunabilir. İkinci sayfanın fotoğrafı konuyla ilgisiz bir portre; yerine "telefon yerde, kişi uzakta" sahnesi.
4. **Sonuç ekranı:** görsel gerekmez.

### ChatGPT görsel promptları

**Kurulum çizimi (yan görünüm):**
```
Clean editorial illustration, 4:3, soft flat shading with subtle grain, palette: deep forest green
background (#14241C), mint (#8FD6AA) and warm cream (#F5F0E6) accents, a touch of amber (#F0BE78).
A bright minimal living-room floor. A smartphone stands upright on the floor leaning against a
low shelf, screen facing the room, at about hip height of the person. A woman in a sage-green tank
top and dark leggings stands sideways to the phone about 2 metres away, full body, feet on a thin
dashed line on the floor. A thin dashed arc between phone and person labelled with nothing (no
text). Calm, uncluttered, lots of negative space. No logos, no text, no UI.
```

**Kurulum çizimi (ön görünüm):** Aynı prompt, yalnız *"stands facing the phone"* ile.

**Kamera tanıtımı 2. sayfa (gizlilik):**
```
Photorealistic, 4:5, warm evening living room, shallow depth of field. In the foreground a
smartphone on a small stand on the floor, screen dark, slightly out of focus. In the background
a person in sage-green activewear doing a bodyweight squat, in focus, about 2 metres from the
phone. Soft warm lamp light, forest-green and cream tones, calm and private atmosphere.
No text, no logos, no visible screen content.
```

## Karar için sorular

1. A, B, C ya da önerilen karışım?
2. Yatay telefon kullanımını (özellikle yer hareketleri için) bu aşamada destekleyelim mi?
3. Takip kaybında otomatik duraklatma olsun mu (devam yine açık "Devam et" ile)?
