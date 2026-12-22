# Alt ekranlar: envanter ve ilk akışın incelemesi

22 Aralık 2026. Kaynak: `lib/` içindeki bütün ekran, `showDialog`, `showModalBottomSheet`,
tarih/saat seçici ve sayfa geçişleri; `main.dart`tan başlayan import taraması. Erişim
statik incelemedir, cihazda tek tek gezilmedi.

Durum: **cam** = yeni sistemde, **kısmi** = yalnız bir iki parçası yeni, **eski** = geçmedi.

## 1. Yeni tasarımda (tamam)

Bugün, Body, Mind, İlerleme, alt menü, Premium düğmesi, çalan ses çubuğu ve
kaydedilmiş karışım menüsü.

## 2. Yeni tasarıma geçmeyenler

### A. Antrenman akışı (bu belgede incelendi)
| Ekran ya da pencere | Dosya | Tür |
|---|---|---|
| Antrenman önizleme | `session_preview_screen.dart` | ekran |
| Sağlık kontrolü | `journey_v2_widgets.dart` | sheet |
| Hareket değiştir | `journey_v2_widgets.dart` | sheet |
| Güvenlik bilgisi (ilk antrenman) | `ev_intros.dart` | tam ekran, bir kez |
| Kamera tanıtımı (2 sayfa) | `ev_intros.dart` | tam ekran, bir kez |
| Kamera izni reddi | `live_coach_screen.dart` | dialog |
| Oynatıcı, kamerasız | `session_player_screen.dart` | ekran |
| Oynatıcı, kameralı | `session_coach_view.dart` | ekran |
| Hazır ol, dinlenme, geçiş, taraf değişimi | aynı iki dosya | durum |
| Duraklatıldı | `session_player_screen.dart` | sheet |
| Ağrı / rahatsızlık | `session_player_screen.dart` | sheet |
| Antrenman sonucu | `session_summary_screen.dart` | ekran |
| Tek hareket kamera başlatma | `coach_launcher.dart` | sheet |
| Tek hareket kamera kurulumu | `live_coach_screen.dart` | ekran |
| Tek hareket canlı kamera, yardım kartı | `live_coach_screen.dart` | ekran |
| Tek hareket kamera sonucu | `coach_result_screen.dart` | ekran |

### B. Keşif ve hareket içeriği (Body)
Hareket kütüphanesi ve arama, hareket detayı (kısmi: yalnız favori kalbi), programlar,
program detayı, özel seans düzenleyici, özel seans menüsü (sheet), seansa ekle (sheet),
silme ve kaydetmeden çıkma onayları (2 dialog).

### C. Plan ve ölçüm
İlk kurulum soruları ve hatırlatma saati, yolculuk haritası, kontrol testi, bütün rozetler,
bütün geçmiş, kilo girişi (sheet), hatırlatma saati seçici.

### D. Mind alt ekranları
Nefes kurulumu, nefes oynatıcısı, nefesi bitirme onayı, nefes sonucu, favoriler (kısmi),
ses kütüphanesi, ses oynatıcısı, ses karıştırıcı (sheet), karışımı kaydet (dialog), uyku
merkezi, uyku kaydı (tarih, saat, silme onayı), rüya günlüğü (tarih, silme onayı).

### E. Hesap, ayarlar ve Premium
Açılış ekranı, sekme tanıtımları (Bugün, Body, Mind), hesap girişi, profil, dil (sheet),
iletişim (sheet), hakkında (sheet), güvenlik bilgisi sayfası, çıkış ve hesap silme onayları,
koç sesi, Premium ekranı, Premium süresi doldu (dialog), Premium kutlaması (dialog),
yasal metinler. Koç geliştirici ekranı yalnız geliştirici içindir, tasarıma alınmaz.

### Ortak yapı
Alt ekranların çoğu aynı parçaları kullanır: `EvPage` (başlık, zemin, alt çubuk), `EvCard`,
`EvButton`, `EvChip`, `ExerciseTile`, sheet ve dialog kabuğu. Bunların yeni karşılığı bir
kez yapılırsa B–E gruplarının büyük bölümü birlikte ilerler.

## 3. Açılmayan eski ekranlar (tasarıma alınmaz)

Uygulamada hiçbir yol buralara gitmiyor: `features/ai_fitness/screens/` (14 dosya),
`screens/splash_screen.dart`, `screens/onboarding_screen.dart`, `screens/auth_wrapper.dart`,
`login_screen.dart`, `signup_screen.dart`, `SmartPremiumDialog`, `premium_widgets.dart`,
`theme_toggle_widget.dart`, `profile_photo_widget.dart`, `performance_overlay.dart`,
`SleepInsightsScreen` (grafikleri Uyku merkezinde kullanılıyor, ekranın kendisi açılmıyor).
Silinmeleri ayrı bir karardır; dokunulmadı.

## 4. Kullanıcı akışları

1. **İlk açılış:** açılış → kurulum soruları → hesap → Bugün (sekme tanıtımı bir kez).
2. **Yolculuk antrenmanı:** Bugün / Body / İlerleme → önizleme → (ilk kez güvenlik) →
   (kamera seçilirse ilk kez kamera tanıtımı → sistem izni) → oynatıcı → sonuç →
   (ilk tam seansta bir kez Premium).
3. **Devam et:** Bugün → doğrudan oynatıcı, kamerasız.
4. **Program antrenmanı:** programlar → detay → önizleme → 2 ile aynı.
5. **Özel seans:** düzenleyici ya da kayıtlı seans → oynatıcı (önizleme yok).
6. **Tek hareket, kamerayla:** hareket detayı → (kamera tanıtımı) → başlatma penceresi →
   kurulum → izin → canlı kamera → kamera sonucu.
7. **Kontrol testi:** Bugün / İlerleme → test adımları → sonuç.
8. **Nefes, ses, uyku:** Mind → kurulum ya da oynatıcı → nefes sonucu.
9. **Premium:** kilitli içerik ya da düğme → Premium ekranı.

---

# Antrenman akışının incelemesi

Görseller `antrenman_akisi/` klasöründe, bugünkü kodun gerçek çıktısıdır (412 × 915 dp).
Kameranın canlı görüntüsü testte yoktur: siyah alan telefonda kullanıcının kendisidir.
Kamera yazıları gerçek motordan, iskelet verisi yapaydır.

## Önce bunlar

**1. Küçük telefonda "Seansı bitir" düğmesine ulaşılamıyor (hata).** Duraklatma penceresi ekranın en çok
9/16'sı kadar açılıyor ve kaymıyor. 360 × 800 dp ekranda, hareketin kolay sürümü de varsa
altı seçenek sığmıyor; "Seansı bitir" ekranın dışında kalıyor ve dokunulamıyor (testte
doğrulandı, 51 px taşma). 360 × 640'ta kolay sürüm olmadan da oluyor. Geri tuşu da aynı
pencereyi açıyor; geriye yalnız ağrı penceresinden bitirmek ya da bütün hareketleri atlamak
kalıyor. (`6c`)

**2. Hareketin görseli kırpılıyor.** Görseller 4:3, oynatıcıdaki kutu yaklaşık 2:1. Yüksekliğin
üçte birinden fazlası kesiliyor: ayakta yapılan hareketlerde baş ve ayaklar görünmüyor, squat'ta
topuk ve diz hizası okunmuyor. Aynı ekranda görselin altında 280 dp boş yer var. (`3a`, `5b`)

**3. Kameralı ekranda yazılar uzaktan okunmuyor.** Uygulama telefonu 2 metreye koyduruyor.
Yönerge 16 punto; bu telefonda yaklaşık 2 mm harf eder, 2 metreden normal gözün seçebildiği
sınırın altında. Tekrar sayısı 44 punto, kamerasız ekrandakinin (88) yarısı: uzaktan bakılan
ekranda sayı daha küçük. (`3d`; ölçü telefon boyuna göre yaklaşık)

**4. Güvenlik nedeniyle duran seansta koç gülümseyip başparmak kaldırıyor.** Göğüs ağrısı
bildiren kişiye kutlama görseli ve "Nasıl geçti?" sorusu çıkıyor; uyarı metni kalori notunun
altında kalıyor. (`7c`)

## Ekran ekran

### 1. Önizleme (`1a`–`1c`)
- **Deneyim:** Süre seçimi ve gerçek dakika iyi. İlk ekranda ana hareketlerin yalnız ilki
  görünüyor: önce kalori notu, enerji seçeneği ve ısınma geliyor.
- **Görsel kalite:** Düzgün ama düz bir liste; Body'nin fotoğraflı kartından gelince
  seansın kimliği kayboluyor.
- **Kullanım:** Değiştir simgesi yeterli büyüklükte. Dar satırda "Kuvvet · Baş…" kesiliyor,
  çünkü doz, kamera rozeti ve değiştir aynı satırda.
- **Gereksiz:** Kamera rozeti hemen her satırda tekrar ediyor, altta sayı zaten yazıyor.
  Kalori notu iki satır; sona inebilir. Alt çubuk ekranın beşte birini tutuyor.
- **Uyum:** Mavi "AI Koç" düğmesi yeni sistemde tanımlı değil; ana düğme kuralı nane.
- **Yön:** Üstte seans fotoğrafı ve süre seçimi; hareketler tek grup yüzeyinde; tek ana
  düğme, kamera yanında açık/kapalı seçenek. **Cam: üst bölüm ve alt düğme alanı.**

### 2. Kamera kurulumu ve izin (`2a`–`2f`)
- **Deneyim:** Tanıtım ve gizlilik açık, izin reddinde antrenman kamerasız sürüyor. Tek
  hareket denemesinde ise aynı bilgi (sabit koy, kadraj, cihazda işlenir) art arda üç kez
  gösteriliyor: tanıtım, başlatma penceresi, kurulum.
- **Görsel kalite:** Tanıtım iyi. Kurulum yalnız yazı; duruş, mesafe ve açı çizimle anlatılmıyor.
- **Kullanım:** "Takip ettikleri" satırı kesiliyor. "Kameraya yan dön" simgesi yan duruşu
  anlatmıyor. İzin penceresinde iki seçenek eşit ağırlıkta.
- **Gereksiz:** Başlatma penceresi, kurulum ekranıyla birleşebilir (akış kararı, onayına bağlı).
- **Uyum:** İzin penceresi standart Android görünümünde.
- **Yön:** Tek kurulum ekranı, büyük yerleşim çizimi. **Cam: yalnız izin penceresi ve düğmeler.**

### 3. Oynatıcı (`3a`–`3e`)
- **Deneyim:** İskelet doğru: ad, görsel, sayı, tek ipucu, tek düğme. Kamerasızda 88 punto
  sayı uzaktan okunuyor.
- **Görsel kalite:** Görsel kırpık; içerik üste yığılı, ekranın üçte biri boş.
- **Kullanım:** Büyük yazıda ipucu ve ilerleme düğmenin altına kayıyor, seans sırasında
  kaydırmak gerekiyor (`3e`). İlerleme çizgileri 4 dp, uzaktan görünmez. X ve duraklat aynı
  pencereyi açıyor.
- **Tutarsızlık:** Üstü çizili kamera simgesi kamerasızda "kapalı", kameralıda "kapat" demek.
- **Gereksiz:** "Tempo sayacı · 3 sn/tekrar · kamera saymıyor" her sette duruyor.
- **Uyum:** Zemin ve düğmeler eski. Süreli harekette "Atla" onay işaretiyle duruyor.
- **Yön:** Görsel 4:3 ve kırpılmadan, ekranın yarısı; sayı 110+ punto; altta tek büyük düğme.
  Kameralıda sayı ve yönerge en az iki kat büyür, ikincil düğmeler tek yerde toplanır.
  **Cam yok:** düz koyu zemin; kamera üstünde yarı saydam değil, koyu ve okunaklı yüzey.

### 4. Hareket değiştirme (`4a`, `4b`)
- **Deneyim:** Aynı kasları çalıştıran seçenekler ve doz görünüyor, iyi.
- **Kullanım:** Seçim yapılınca dört kapsam seçeneği açılıyor, liste bir satıra iniyor; seçilen
  hareketi öbürüyle karşılaştırmak zorlaşıyor. Görseller 64 dp, hareketi tanımaya az.
- **Gereksiz:** "Hareket tercihlerimi sıfırla" ayar işi, burada seyrek gerekir.
- **Uyum:** Eski sheet; tutamaç yok, kapatma düğmesi yok.
- **Yön:** Seçilen satır kendi içinde açılır, kapsam orada çıkar; varsayılan "Yalnız bugün".
  Antrenman içinde açılınca ilk üç seçenek büyük görselle. **Cam: sheet kabuğu, satırlar düz.**

### 5. Dinlenme ve geçiş (`5a`–`5e`)
- **Deneyim:** Sıradaki hareket ve süre doğru; +15 sn elde.
- **Görsel kalite:** Dinlenme, çalışma ekranının küçültülmüş hâli; bir bakışta ayırt edilmiyor.
- **Kullanım:** Kameralıda "+15 sn" küçük, sıradaki hareket kartı 150 dp.
- **Gereksiz:** "Set 2 / 3" iki kez yazıyor.
- **Uyum:** Dinlenme amber; yeni sistemde amber Mind ve ölçüm rengi. Nefes ve sakinleşme
  anlamıyla uyumlu olduğu için korunabilir.
- **Yön:** Dolan büyük halka ve geri sayım, altında sıradaki hareketin tam görseli; taraf
  değişiminde yalnız tek büyük mesaj. **Cam yok.** Bu ekran sakin, sayı büyük kalır.

### 6. Duraklatma ve çıkış (`6a`–`6d`)
- **Deneyim:** Bitirmeden önce devam, kolaylaştır ve değiştir önerilmesi doğru. Sorun taşma.
- **Kullanım:** Üç ya da dört eşit düğme; "Ağrı / rahatsızlık" öbürlerinden ayrılmıyor.
  "Seansı bitir" dokununca onaysız bitiriyor. Ağrı penceresinde en önemli metin 12 punto.
- **Gereksiz:** Yok; seçeneklerin hepsi gerekli, hiyerarşi eksik.
- **Yön:** Büyük "Devam et"; altında 2 × 2 seçenekler; ağrı ayrı ve belirgin; bitir her zaman
  görünür. İçerik gerekirse kayar. **Cam: sheet kabuğu; ağrı metni düz zeminde.**

### 7. Sonuç (`7a`–`7d`)
- **Deneyim:** Tam, yarım, kısa ve güvenlik başlıkları ayrı, doğru. Kutlama her seansta aynı.
- **Görsel kalite:** Üç küçük sayı ve büyük koç; yeni İlerleme'deki çayırla bağı yok.
- **Kullanım:** "Nasıl geçti?" düğmeleri yeterli. Hareket bazında geri bildirim
  bir bağlantının arkasında, bu doğru: isteyen açar.
- **Gereksiz:** Koç iki kez (büyük ve satırda). Kilo notu sonucun ortasında.
- **Uyum:** Kart içinde istatistik, yeni sistemin kaçındığı kalıp.
- **Yön:** Bu haftanın sapına yeni yaprak eklenmesi asıl ödül olur; sayılar kartsız; güvenlik
  durmasında kutlama görseli yok, uyarı en üstte. **Cam: soru ve düğmeler; güvenlik uyarısı düz.**

## Önerilen sıra

1. Duraklatma ve ağrı pencereleri (hata burada).
2. Oynatıcı ve dinlenme, kamerasız.
3. Kameralı oynatıcı ve kurulum.
4. Sonuç.
5. Önizleme ve hareket değiştirme.
