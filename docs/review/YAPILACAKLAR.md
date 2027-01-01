# Yapılacaklar

Tek liste budur; öncelik sırasıyla. Son güncelleme: 1 Ocak 2027, dal `feat/journey`.

## Kalan işler

### 1. Yayından önce şart

| # | İş | Kimde | Ayrıntı |
|---|---|---|---|
| 1 | **Hesap verisi kararları** (V-1 … V-6, aşağıda) | Senin kararın | `docs/backend/HESAPSIZ_VERI_DENETIMI.md` |
| 2 | **Sağlık kontrolü karar tablosu.** Sekiz soru, dokuz genel karar; ardından bütün girişlere tek ortak kontrol noktası | Fizyoterapist kararı | `docs/review/SAGLIK_KONTROLU_KARAR_TABLOSU.md` |
| 3 | **Ağrı sonrası önerilen alternatiflerin klinik uygunluğu** (A3–A9) ve 12 "aynı hareket" grubunun onayı | Fizyoterapist kararı | `SAGLIK_KONTROLU_KARAR_TABLOSU.md` bölüm 4 |
| 5 | **Egzersiz onayı.** 86 hareket onaysız. Onaylı 48 hareketin de metni değişti, yeniden okunmalı. Karşılama ve Premium "Fizyoterapist tarafından tasarlandı" diyor | Fizyoterapist | `EXERCISE_CONTENT_AUDIT_FINAL.md`, E2 |
| 6 | ~~25 hareketin görselini yenilemek~~ **Bitti (30 Aralık 2026):** 25 hareket yenilendi, fotoğrafsız 3 harekete fotoğraf eklendi. Ağırlık hareketleri ve zor şınavlar (32 hareket) sabit erkek modelle yenilendi (1 Ocak 2027). Sırada: 3 hareketlik video denemesi | Sen + Claude | `EXERCISE_IMAGE_FIXES_FINAL.md` |
| 6b | **Aleti olmayanlar için altı hareketin görseli ve metin onayı.** Hareketler yazıldı, görselleri gelene kadar gizli. 6 hareket, 12 kare; resim istekleri hazır | Sen + Claude | `EKIPMANSIZ_ALTI_HAREKET.md` |
| 6c | ~~Odak bölgesi sorusunun mağazada açılması~~ **Açıldı (1 Ocak 2027, K-67).** Kalan: 6b'nin görselleri gelince ekipmansız kişinin omuz ve pazı odağı tam çalışır; telefonda deneme | Sen + Claude | `docs/design/odak/README.md`, K-63 |
| 7 | **Hukuki metinler ve rızalar** (25 madde) | Hukukçu + sen | `docs/legal/HESAPSIZ_KULLANIM_DEGISIKLIK_RAPORU.md` |
| 7b | **Gizlilik metnine kamera ve gelişim fotoğrafı cümlesi.** Bugünkü metinde kamera hiç geçmiyor. Öneri: "Kamera koçunun görüntüsü yalnızca telefonunuzda işlenir, kaydedilmez. İsteğe bağlı gelişim fotoğrafları yalnızca telefonunuzda saklanır; hesabınıza, sunucularımıza ya da galerinize gönderilmez, uygulama silinince silinir." | Sen (hukukçuyla) | `assets/legal`, `docs/legal` |
| 8 | **Analytics ve reklam izni, dönüşüm ölçümü** | Senin kararın | `docs/analytics/REKLAM_VE_DONUSUM_INCELEMESI.md` |
| 9 | **Gerçek telefon testleri** (aşağıdaki liste) | Sen | bu belge |
| 10 | **Almanca ve İspanyolca metinler** çevrildi; ağrı ve güvenlik metinlerini o dili bilen bir sağlık uzmanı, kalanını anadili olan biri okumalı | Uzman okuması | `LOCALIZATION_AUDIT.md` |

### 2. iOS yayınından önce şart

| # | İş | Ayrıntı |
|---|---|---|
| 11 | Apple ile giriş | Developer yeteneği, Firebase sağlayıcısı, paket, hesap silmede belirteç iptali |
| 12 | Kaldırılan izinlerin Mac'te doğrulanması | Mikrofon ve fotoğraf izinleri ile `image_picker` kalktı (25 Aralık). `pod install` ve derleme Mac'te denenmeli |
| 13 | iOS derlemesi ve iPhone testi | Mac gerekir. Gelişim fotoğrafının kamerası (`EvenlyPhotoCamera.swift`) da yeni, henüz hiç derlenmedi. `MediaPipeTasksVision` podu yeni; sorun çıkarırsa Podfile'daki satır silinince uygulama ML Kit ile derlenir |

### 3. Yayına engel değil

| # | İş |
|---|---|
| 14 | Kamerasız oynatıcının son tasarım onayı (`alt_ekranlar/ASAMA_2.md`) |
| 15 | Tanışma ekranlarının emülatörde incelenmesi (şimdilik onaylı) |
| 17 | Form uyarılarını 2–3 sözcüğe indirmek (fizyoterapist onayıyla) |
| 21 | Yatay telefon desteği |
| 26 | Eski, artık açılmayan ekranların kodu (57 dosya: eski AI fitness, giriş, karşılama, Premium pencereleri) ve yalnız onların kullandığı `lottie`, `animate_do`, `vibration`, `firebase_remote_config` paketleri. Uygulamaya girmiyor; temizlik işi |
| 22 | Gerçek ara pozlarla hareket animasyonu; 6'dan sonra. Yapay ara kare denendi, önerilmiyor |

| 27 | **İlerleme'nin ana görseli seçilmedi.** Adaylar: salonun (boş oda antrenmanla dolar), heykel (`docs/design/heykel/README.md`), takımyıldız, zırh, dönüşüm filmi (kendi fotoğrafların). "Ağacın" önerisi rafta (`docs/design/agac`) |
| 32 | **Ödül planının kalanı.** Günlük bildirim ve geçmişteki kendinle yarış uygulandı; ana görsele bağlı ödüller 27'nin kararını bekliyor: `docs/review/ALISKANLIK_VE_BILDIRIM.md` |
| 31 | Gelişim fotoğraflarını dışa aktarma ve geri alma; telefon değiştiren kaybetmesin. Sunucumuza yükleme önerilmiyor. İstek gelirse kişinin kendi Google Drive'ına ya da iCloud'una yedek |
| 28 | Koçun form uyarılarını hareket sayfasında göstermek ("Squat'ta son iki antrenmanda diz içe kaydı"). Önce kameranın gerçek telefonda doğru saydığı görülmeli (O5, O16) |
| 29 | Bel ölçüsü: kilo sabitken yağ azalmasını gösterir; kilo vermek isteyenler için |
| 30 | Uyku ve günlük kayıtlarının her açılışta baştan okunması: yalnız değişenler okunursa Firebase okuması küçülür. Kullanıcı sayısı az iken sorun değil |

### 4. Yayından sonra: sosyal özellikler

Not edildi (24 Aralık 2026). Düzeltmeler ve yayın bitmeden başlanmaz.

| # | İş | Önce ne gerekir |
|---|---|---|
| 23 | Paylaşılabilir gelişim kartı ("8 haftada 8 → 14 şınav") | Hazır: yapılan tekrar artık kaydediliyor |
| 24 | Arkadaşla kameralı şınav yarışması | Kameranın farklı kişilerle doğrulanması |
| 25 | Arkadaş listesi ve sosyal akış | Yeterli sayıda etkin kullanıcı |

### 5. Yükleme öncesi tek seferlik adımlar

| # | İş | Neden |
|---|---|---|
| 27 | Sürüm kodunu artır (`pubspec.yaml`, bugün `2.0.1+12`) | Play aynı kodu ikinci kez kabul etmez |
| 28 | Play Console → Uygulama içeriği → **Ön plan hizmeti izinleri**: "Medya oynatma" beyanı | Uyku sesleri artık ekran kapalıyken de sürüyor (`SoundService`); beyan olmadan yükleme reddedilir |
| 30 | Poz modeline karar ver (O18) | MediaPipe seçilmezse paketi çıkar: uygulamayı boşuna büyütür. Seçilirse model dosyası uygulamayla gelmeli, gizlilik metni gözden geçirilmeli |
| 29 | GA4'te özel boyutları tanımla | Tanımlanmayan olay bilgisi raporlarda görünmez: `docs/analytics/OLCUM_PLANI.md` |

## Karar bekleyen konular

Hiçbiri uygulanmadı.

### Veri

| # | Konu | Bugün | Seçenek ya da öneri |
|---|---|---|---|
| V-1 | Dördüncü hesapta düşen ağrı işaretleri, sağlık sonucu, yarım seans ve ayarlar | Sessizce düşer (hesaba gitmemiş kayıtlar artık düşmez) | D1 uyarı · D3 sınırı kaldır · D4 dördüncüye söyle (şimdilik uygulanmayacak) |
| V-2 | Telefonda bekleyen verinin süresi | Süresiz | Süre konsun mu |
| V-3 | Güncellemede silinen sahibi belirsiz yarım seans ve test ertelemesi (G1, G2) | Silinir | Silmek yerine gizli dosyaya kaldır |
| V-4 | Uyku ve günlüğün telefonun kendi yedeğine girebilmesi (Y5) | Girebilir | Ölçüler gibi yedeksiz depoya taşı |
| V-5 | Favoriler ve eski tercihler internetsiz değiştirilip çıkılırsa (Y6) | Kaybolabilir | Uyku ve günlükteki çözüm |
| V-6 | Premium teklifinin "gösterildi" bilgisi telefon başına (Y3) | İkinci kişi teklifi görmeyebilir | Premium kuralı; senin kararın |

### İlerleme kuralları (fizyoterapist)

İ1–İ7 uygulandı (aşağıda, `docs/journey/V2_DECISIONS.md` K-25, K-30, K-33, K-40…K-44). Kalan:

| # | Konu | Bugün | Öneri |
|---|---|---|---|
| İ9 | Gece yetkisiyle eklenen K-42 ve K-43 | Uygulanıyor | Bir kez gözden geçir: 1–2 gün düzenli çalışan sporcu kademesinden başlıyor; kısa kalan seans gövde, tempo ve esneme ile doluyor |
| İ8 | Ekipmansız squat'ın sonu | En zor squat Tempo Squat; düzenli çalışan 8–11. haftada üst sınıra varır, sonrası yalnız lunge ve tek bacak hareketleriyle sürer | İçeriğe daha zor bir ekipmansız squat eklenebilir |
| İ10 | Planların haftalık seti | 31 örnek kullanıcının çoğunda bazı kaslar motorun kendi alt sınırının altında kalıyor (haftada 4 gün 45 dakika kas hedefinde 10 kasın 4'ü; 3 gün 20 dakikada 8'i; pazı ve baldır sık sık 0). Bu yüzden İlerleme'de hedef çizgisi gösterilmiyor | Ekipmansızda omuz ve pazı hareketleri yazıldı (6b). Kalan: haftada 3 gün çalışan yeni başlayana dambılı olsa da ayrı pazı hareketi gelmiyor (0 set); odak bölgesinde "Kol" seçene gelir (K-63). Yoksa kısa seansta sınırı düşürmek; senin kararın |

### Klinik (fizyoterapist)

| # | Konu | Bugün |
|---|---|---|
| K-1 | Sekiz soru: kişisel antrenman, diğer antrenmanlar ve hangi hareketler | Yalnız kişisel antrenmanı etkiler |
| K-2 | S1–S9 genel kararları (beyan, süre, sonucu değiştirme, testler, nefes, molalar…) | Tabloda |
| K-3 | Kural soru bazında mı, tek genel sonuçla mı (soru bazındaysa cevaplar saklanır, hukuki metin değişir) | Tek genel sonuç |
| K-4 | Bütün girişlere tek kontrol noktası (`WorkoutGate`) | Öneri; K-1'den sonra |
| K-5 | 12 "aynı hareket" grubunun onayı | Uygulanıyor, onay bekliyor |
| K-6 | Ağrı sonrası öneri listesi aynı aileyi göstermiyor (motor kuralı) | Değiştirilmedi |
| K-7 | A3 ikinci ağrı bildirimi · A4 bölge sorusu · A5 bölge bilinmiyorken öneri | Öneri sürer; bölge sorulmaz |
| K-8 | A6 ısınma ve soğumadaki ağrı · A7 program, özel seans, kütüphanedeki ağrı | Kalıcı kaydedilmez, planı etkilemez |
| K-9 | A8 ciddi belirtiden sonra · A9 kamera koçu tek harekette ağrı düğmesi | Aynı gün yeni antrenman açılabilir; düğme yok |

### Egzersiz içeriği ve metinler

| # | Konu | Ayrıntı |
|---|---|---|
| E-Ad | `box_squat`, `goblet_box_squat`, `dumbbell_row`, `supported_dumbbell_row` adları; hareket varyasyonlarıyla birlikte | `EXERCISE_CONTENT_AUDIT_FINAL.md` bölüm 1 |
| E3–E11 | Tekrar tanımı, seviye, klinik not ve ekipman kararları | `EXERCISE_CONTENT_AUDIT_FINAL.md`, “Senden beklenen kararlar” |
| E12 | Kolay ve zor sıralaması | Aynı belge, bölüm 4 |
| E13 | Program içeriği; en önemlisi `strength_start` ve `bodyweight_strength` içinde çekme eksikliği | Aynı belge, bölüm 5 |
| M1 | “Fizyoterapist tarafından tasarlandı” ifadesi; şimdilik kalıyor, onaylarla birlikte yeniden bakılacak | `UX_WRITING_AUDIT_FINAL.md` |
| Kamera | Kamera ve sesli koç denetimi | Kodda ve benzetimde yapıldı (25 Aralık 2026); gerçek kişilerle telefon testi kaldı (O5, O16) |

### Güvenlik uyarıları

| # | Konu | Öneri |
|---|---|---|
| U-Ek | Duraklatmadan kalkan "Ağrı ya da baş dönmesi hissedersen dur." | Baş dönmesi ağrı penceresinde yazılı; geri istenirse eklenir |

## Gerçek telefonda doğrulanacaklar

| # | Nerede | Dene | Beklenen |
|---|---|---|---|
| A1 | Android | Uygulamadan çıkmadan yanıtlanan arama | **Bilinen açık:** antrenman sürebilir; hangi telefonda olduğunu yaz |
| A2 | Android | Tam ekran arama, ekran kilidi, ana ekran | Hemen durur; dönüşte duraklatma penceresi |
| A3 | Android | Bildirim paneli | Durmaz |
| A4 | Android | Bölünmüş ekran, izin penceresi | Gereksiz durmaz |
| I1 | iOS | Uygulamadan çıkmadan yanıtlanan arama | Durur |
| I2 | iOS | Çalan arama; denetim merkezi kısa ve uzun | Arama ve uzun kesinti durdurur, kısa durdurmaz |
| I3 | iOS | Kamera açıkken görüntülü arama | Durur |
| O1 | İkisi | Kamerayla çalışırken çıkıp dönme | Kamera ışığı söner; kişi görülmeden sayım yok, eski tekrarlar durur |
| O2 | İkisi | Ağrı penceresi açıkken çıkıp dönme | Pencere kalır |
| O3 | İkisi | Mind ya da ortam sesi çalarken arama ve çıkış | Bugünkü davranış |
| O4 | İkisi | TalkBack / VoiceOver ile duraklatma, bitirme, ağrı | Sıra ve adlar anlaşılır |
| O5 | İkisi | Kameralı oynatıcı | `docs/review/stage3_camera/UYGULAMA.md` sonundaki liste |
| O6 | İkisi | Karşılama ve üç kamera kurulum görseli | Kişi ve telefon bütün, yazı okunur |
| O7 | İkisi | Hesapsız antrenman → kapat/aç → hesap aç → çıkış → başka hesap | Kayıtlar kaybolmaz, karışmaz |
| O8 | İkisi | Hatırlatma kur → çıkış → aynı hesap; ayrıca başka hesap | Çıkışta bildirim kesilir; yalnız sahibi dönünce yeniden kurulur |
| O9 | İkisi | Uçak modunda uyku ve günlük yaz → çıkış → internet açık, aynı hesap | Kayıtlar döner, öbür telefonda da görünür |
| O10 | İkisi | Güncellemeden önce girilmiş kilo ve boy, güncellemeden sonra | Aynı değerler durur |
| O11 | İkisi | Uçak modunda günlük yaz → çıkış → dört başka hesapla gir ve çık → ilk hesap | Günlük geri gelir |
| O12 | Android | Hatırlatmayı birkaç dakika sonraya kur, uygulamayı kapat; bir de telefonu yeniden başlat | Bildirim kurulan günde ve saatte gelir, simgesi Evenly'nin |
| O13 | Android | Bir uyku sesi aç, başka uygulamaya geç, ekranı kilitle, 30 dakika bekle | Ses sürer; bildirimde "Durdur" çalışır |
| O14 | İkisi | Uyku zamanlayıcısı 15 dk | Son 20 saniyede ses kısılarak kapanır |
| O15 | İkisi | Ses çalarken arama gelmesi; kulaklığı çıkarma; Spotify açma | Aramadan sonra sürer; kulaklık ve Spotify'da durur, ekran da "duraklatıldı" der |
| O16 | İkisi | Kameralı antrenman: her hareket ailesinden en az biri, iki farklı kişi | Sayı doğru; koç üst üste konuşmaz; müzik kısılıp geri açılır |
| O18 | İkisi | Profil → Kamera koçu · geliştirici: aynı squat, şınav, plank ve bir yer hareketi dört modelle | Kamera köşesinde modelin adı yazar; hangisi doğru saydı, kare hızı ve telefonun ısınması not edilir |
| O19 | İkisi | Gelişim fotoğrafı: ön ve arka kamerayla çek, sakla, ikinci kez aynı duruşu çek; galeriye bak; telefonu yeniden başlat | Görüntü dik, yazılar ters değil; soluk önceki fotoğraf doğru yönde; galeride yok; yeniden başlatınca duruyor |
| O20 | İkisi | Gelişim fotoğrafı çek → çıkış → başka hesap → ilk hesap | Başka hesapta görünmez, ilk hesapta geri gelir |
| O21 | İkisi | Hatırlatmayı aç, saati 5 dakika sonraya kur, uygulamayı kapat. Ertesi gün antrenman yap, akşam bekle. Bildirime dokun | Bildirim gelir; antrenman yapılan gün gelmez; dokununca doğru sekme açılır |
| O22 | İkisi | Aynı hareketi ikinci kez yap, bir tekrar fazla yaz | Sayaçta amber çizgi, dinlenirken "Yeni rekor", sonunda "Bugünün rekoru" |
| O23 | İkisi | Daha önce yapmadığın dambıllı ve halterli harekette ilk seti bitir, "nasıl geldi?" sorusuna "Çok hafif", sonra "Ağır" de; kendi antrenmanını bitirip ertesi gün aynı hareketi aç | Kilo cevaba göre değişir, ses yeni kiloyu söyler; ertesi gün bulunan kiloyla başlar, "Tam" dediysen soru gelmez |
| O24 | İkisi | Önizlemede "Isınma ve soğuma"yı kapat, başla; sonra açıp seansta "Isınmayı atla" ve "Soğumayı atla"ya bas | Kapalıyken seans ana hareketle başlar, bir dahaki seansta da kapalıdır; atlayınca sonuç ekranı antrenmanı tamam sayar |
| O25 | İkisi | Isınması kapalıyken, kilosu belli bir dambıllı hareketle başlayan seansı aç; bir kez hazırlık setini yap, bir kez "Hazırlığı atla"ya bas; bir kez de kamera koçuyla dene | İlk set yarı kiloyla "Hazırlık seti" yazar, sonra "Şimdi asıl ağırlığına geç" çıkar; ses iki kiloyu da söyler; sonuç ekranında hazırlık seti sayılmaz |
| O26 | İkisi | Profil → planı düzenle, hedefte "Kas geliştir" olsun, ekipmandan sonraki adımda figürü çevir, göğse ve arkadan sırta dokun, dördüncü bölgeyi dene, planı kaydet | Figür takılmadan döner, durunca net olur; dokunulan bölge aydınlanır; dördüncüde "önce birini kaldır" yazar; karttaki set sayısı artar; plan aynı haftadan sürer |
| O27 | İkisi | Deneyim adımında "Kadın" seç, odak adımına geç, figürü çevir, göğüs ve arkadan kalça seç; geri dönüp "Erkek" seç, yeniden gel | Önce kadın, sonra erkek figürü açılır, bölge seçimi kalır; seçilen bölgede kıyafet de aydınlanır |
| O28 | İkisi | Body → Bölge Bölge Çalış: vücudu çevir, önden ve arkadan bölge seç, seansı hazırla. Sonra İlerleme → Kasların: bir bölgeye dokun, "Tüm geçmişi gör"ü ve "Bu bölgeyi çalıştır"ı aç | Dönerken takılmaz, sayfa kaydırmasıyla karışmaz; dokunulan yer doğru bölgedir; kart açılınca sayfa ona kayar; kilolar yaptığınla aynıdır |
| O29 | iPhone | Kamerasız bir seans başlat, "Havluyla izometrik yana açış", squat ve yerde yapılan bir harekete bak | Kişi kendi renklerinde görünür, siyah gölge gibi değildir; arka plan yeşil tondadır. iPhone'un çizim motoru burada denendi (`--enable-impeller`), gerçek telefonda denenmedi |
| O30 | İkisi | Uygulamayı hiç bilmeyen birine yeniden denet: tanışmayı bitirsin, sonra ne yaptığını uzaktan izle, yardım etme | Bugün ekranında üç ipucu çıkar; kişi antrenmanı kendisi bulup başlatır. Kamera kendiliğinden açılmaz |
| O31 | İkisi | Kamerasız antrenman başlat, "Hazırım"a hemen dokunma, bir dakika bekle. Sonra yerde yapılan bir harekete kadar ilerle | "Hazırım"a kadar hiçbir şey ilerlemez. Yere inmeye ara yeter; yetmiyorsa kaç saniye gerektiğini not et |
| O32 | İkisi | Set sırasında "Nasıl yapılır?"ı aç, oku, kapat. Kameralı antrenmanda "Kamerasız devam et"e dokun | Süre durur, kapatınca 3, 2, 1 ile sürer; yapılan tekrarlar kaybolmaz |
| O33 | İkisi | Bugün'de haftaya dokunup günleri değiştir. Hatırlatmayı 2–3 dakika sonrasına kur, uygulamayı kapat | Yeni günler haftada görünür. Bildirim saatinde gelir (o gün antrenman yaptıysan gelmez) |
| O17 | İkisi | Planı düzenle (gün ya da süre) | Hafta ve sonuçlar kalır; yalnız ana hedef değişirse baştan başlar |

## Tamamlananlar

**29 Aralık 2026**
- [x] Kadın figürü: kendi spor kıyafetiyle, "Kadın" diyen kişiye odak ekranında açılır (K-64)
- [x] Odak bölgesi: dönen figürde en çok üç bölge seçilir, plan o kasa haftada 2–3 set fazla verir, süre değişmez (K-63); mağaza sürümünde kapalı
- [x] Kilo seçimi sadeleşti: başlangıç denemesi kalktı. İlk set hazır kiloyla başlar, dinlenirken "6 kg nasıl geldi?" sorulur, sıradaki setin kilosu cevaba göre ayarlanır; halterde boş bardan başlar (K-58)
- [x] Hepsini yapıp "Zordu" diyenin kilosu düşmez; küçük adımlı dambılda ve halterde artış takılmaz (K-57)
- [x] Süre: tanışmada hedefe göre hazır gelir (kas 45 dakika); 45 dakika artık kasa daha çok set verir, önceden bazı kaslara 30 dakikadan az veriyordu (K-60)
- [x] Isınma ve soğuma kapatılabilir, seansta atlanabilir; atlayanın antrenmanı yarım sayılmaz (K-60)
- [x] Isınmayı kapatana ilk ağır hareketten önce yarı kiloyla bir hazırlık seti; kayda girmez, atlanabilir (K-61)
- [x] Hep "Zordu" diyen de ilerler: hedefi iki kez tamamlayınca artar (K-59)
- [x] En hafif dambılı bile ağır olan kişide kilo boş kalmaz, en hafifiyle başlar (K-59)
- [x] Önizleme: tek "Başla", kilolar büyük yazılır, ısınma ve soğuma tek satırda; süre, araç ve kilo "Düzenle"de
- [x] Evdeki dambıl ve bar tanışmada kendi adımında, isteğe bağlı sorulur

**27 Aralık 2026**
- [x] Ağırlık ve performans kaydı: tek, çift ve ayarlanabilir dambıl; ağırlık önizlemede ve dinlenmede seçilir, üç akışta ortaktır; kamera sayamadıysa hedef yapılmış sayılmaz, kişi onaylar; "zor geldi" önce ağırlığı, sonra tekrarı azaltır
- [x] Başlangıç ağırlıklarını bul: ağırlık geçmişi olmayan en çok iki dambıllı harekette, ısınmadan sonra isteğe bağlı deneme; her hareket için bir kez önerilir, ağırlık penceresinden yeniden açılır, kayda ve rekora girmez
- [x] Başlangıç denemesinin referans kiloları ve artış sınırları fizyoterapist tarafından belirlendi (`TrialRules`)

**25 Aralık 2026**
- [x] İlerleme'nin ilk açılışı: kişi neleri takip edeceğini örneklerle görür; kilosunu yazmaya ve ilk fotoğrafına antrenmandan önce başlayabilir
- [x] Gelişim fotoğrafı: önden, yandan, arkadan; geri sayımlı ve sesli çekim, önceki fotoğraf üstte soluk durur, ilk ve son hal yan yana ya da kaydırarak. Yalnız telefonda durur, hesaplar arasında karışmaz
- [x] İlerleme ekranı yenilendi: en çok gelişen hareket (8 → 14 kg), hareket sayfaları, her antrenmanın setleri, kasların haftalık seti, kilonun asıl gidişi; kilo artık 100 gram adımla yazılır
- [x] MediaPipe Full ve Heavy geliştirici menüsünde; seçilen model artık antrenmanlarda da geçerli; menü release derlemesinde de açılır (sürüme 7 dokunuş)
- [x] Kamera ve koç: kameranın izlediği 114 hareket üç boyutlu iskelet benzetimiyle tek tek denendi, sayım ve form kuralları düzeltildi; kamera açılmazsa ya da kişi görünmezse antrenman beklemeden sürer; koç üst üste konuşmaz
- [x] Yolculuk motoru bütün seçim birleşimlerinde denendi; kısa kalan seanslar doldurulur, sporcu doğru yerden başlar (K-42…K-45)
- [x] Kayıtlar: uygulama ortada kapansa da yapılan kısım yazılır; geçmiş yaklaşık iki yıl; bozuk tek kayıt gerisini düşürmez
- [x] Hatırlatma Android'de hiç gelmiyordu; artık planın günlerinde ve seçilen dilde gelir
- [x] Uyku sesleri ekran kapalıyken de sürer, zamanlayıcı sesi kısarak kapatır
- [x] Ekran ve olay ölçümü; günlük ve uyku içeriği ölçüme girmez
- [x] Mind metinleri, Premium ekranı (kişinin kendi planı), yabancı dillerde tekil sayılar
- [x] Kullanılmayan mikrofon ve fotoğraf izinleri kalktı; açık kaynak lisansları eklendi

**24 Aralık 2026**
- [x] Gerçek takip, bütün antrenmanlarda: ana hareketlerde seti kişi bitirir, yaptığı tekrar ve kilo set set yazılır, "Geçen sefer" gösterilir; eski kayıtlar olduğu gibi okunur
- [x] Ağırlık tavsiyesi ("bir üst ağırlığı dene") artık doğru günde, setten önce görünür; önceden seans bitince çıkıyordu
- [x] Üst vücut gününün fotoğrafı şınav fotoğrafı
- [x] İlerleme kuralları (İ1–İ5): fazlasını yapan yaptığı sayıdan sürer, "kolaydı" artışı iki katına çıkarır, hazır olan zor harekete beklemeden geçer, daha zoru olmayan harekette 20 tekrar → 3 saniyede iniş → 1 saniye bekleme, "Bugün 12 kg ile dene"
- [x] "Zordu" ve "Kolaydı" (İ6): zordu diyenin sonraki hedefi bir tık iner, kolaydı diyenin bir tık çıkar. Birkaç "zordu" artık hareketi birden değiştirmez ve hafif hafta başlatmaz; dambıllıda önce ağırlık hafifler
- [x] Evdeki dambıllar bir kez sorulur (önizlemede ve ekipman adımında); antrenmanda kullanılan yeni ağırlık listeye eklenir
- [x] Hata: hafif haftada ve süreye sığmayan günde hedef en başa dönüyordu; kişi aylarca aynı yerde kalabiliyordu. Artık kaldığı yerden sürer, süre dolarsa tekrar değil set azalır

**23 Aralık 2026**
- [x] Onaylanan 87 Türkçe hareket adı; eski adlarla arama sürüyor
- [x] Kilo yedeği, ölçülü güvenlik ifadeleri, kamera ve uyku metinleri, gerçek sürüm (M2–M8)
- [x] Güvenlik uyarılarının sadeleşmesi (U5–U10)
- [x] 134 hareketin açıklaması, 24 programın metni ve arayüz metinleri dört dilde denetlendi; aramaya eski ve yeni adlar eklendi
- [x] 134 hareketin bütün görselleri incelendi; yenilenecekler listelendi
- [x] Hesaba gitmemiş kayıtlar üç hesap sınırı nedeniyle silinmez (D2)
- [x] Sade duraklatma menüsü ve ağrı penceresi; ağrı bildirilen hareket bu seansta geri gelmez
- [x] İnternetsiz uyku ve günlük kaydı çıkışta korunur; kilo ve boy telefon yedeğine girmez
- [x] Hesaplar arası veri izolasyonu: yarım seans, ağrı işaretleri, hatırlatma, karışım ve diğer kişisel ayarlar; regresyon testleri
- [x] Kamera kurulumunda güvenlik ve gizlilik satırı düğmenin üstünde sabit; "Yüzünü kameraya dön"
- [x] Sağlık kontrolü ve ağrı için karar tabloları (klinik kural değişmedi)
- [x] Karşılama ve üç kamera kurulum görseli; hareketin açısına göre doğru görsel; yer hareketinde telefon metni
- [x] Test sayısı farkı (`TEST_SAYISI_FARKI.md`), sağlık kontrolü girişleri, hesap verisi ve hukuki metin incelemeleri
- [x] Hesapsız ilk antrenman; hesap sonuçta önerilir, sonraki antrenmanda istenir
- [x] Yeni karşılama, altı adımlı tanışma, "Planın hazır" ekranı
- [x] Eski plan, kilo geçmişi ve sağlık cevaplarının hesap işlemlerinde korunması

**Önceki aşamalar**
- [x] Bugün, Body, Mind, İlerleme ve alt gezinme tasarımı
- [x] Kameralı oynatıcı ve kurulum ekranı; duraklatma, ağrı ve erken bitirme pencereleri
- [x] Arama, ekran kilidi ve uygulamadan çıkışta otomatik duraklatma
- [x] Kamerasız oynatıcı revizyonu ve 170 ms poz geçişi
