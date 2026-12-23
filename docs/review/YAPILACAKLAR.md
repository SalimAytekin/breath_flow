# Yapılacaklar

Tek liste budur; öncelik sırasıyla. Son güncelleme: 23 Aralık 2026, dal `feat/journey`.

## Kalan işler

### 1. Yayından önce şart

| # | İş | Kimde | Ayrıntı |
|---|---|---|---|
| 1 | **Hesap verisi kararları.** Dördüncü hesapta kayıp (D1–D4), geçişteki silmeler (G1, G2), uyku ve günlüğün telefon yedeğine girmesi (Y5) | Senin kararın | `docs/backend/HESAPSIZ_VERI_DENETIMI.md` |
| 2 | **Sağlık kontrolü karar tablosu.** Sekiz soru, dokuz genel karar; ardından bütün girişlere tek ortak kontrol noktası | Fizyoterapist kararı | `docs/review/SAGLIK_KONTROLU_KARAR_TABLOSU.md` |
| 3 | **Ağrı sonrası önerilen alternatiflerin klinik uygunluğu** (A3–A9) ve 12 "aynı hareket" grubunun onayı | Fizyoterapist kararı | `SAGLIK_KONTROLU_KARAR_TABLOSU.md` bölüm 4 |
| 4 | **Tekrarlanan güvenlik uyarıları.** U5–U10 için sadeleştirme onayı | Senin kararın | `docs/review/GUVENLIK_UYARILARI.md` |
| 5 | **86 egzersizin onayı.** 134'ün 48'i onaylı. Karşılama metni "Fizyoterapist tarafından tasarlanan" diyor | Fizyoterapist | `reviewed: false` |
| 6 | **Egzersiz görsellerinin denetimi.** Kimlik, varyasyon, başlangıç, bitiş ve açıklama birlikte. Bilinen hatalar: `plank`, `wall_plank`, `side_plank` | Fizyoterapist + Claude | `alt_ekranlar/ASAMA_1.md` |
| 7 | **Hukuki metinler ve rızalar** (25 madde) | Hukukçu + sen | `docs/legal/HESAPSIZ_KULLANIM_DEGISIKLIK_RAPORU.md` |
| 8 | **Analytics ve reklam izni, dönüşüm ölçümü** | Senin kararın | `docs/analytics/REKLAM_VE_DONUSUM_INCELEMESI.md` |
| 9 | **Gerçek telefon testleri** (aşağıdaki liste) | Sen | bu belge |
| 10 | **Almanca ve İspanyolca ağrı ve güvenlik metinleri** hâlâ İngilizce | Çeviri + klinik onay | `docs/review/LOCALIZATION_AUDIT.md` |

### 2. iOS yayınından önce şart

| # | İş | Ayrıntı |
|---|---|---|
| 11 | Apple ile giriş | Developer yeteneği, Firebase sağlayıcısı, paket, hesap silmede belirteç iptali |
| 12 | Kullanılmayan izinler | Mikrofon, fotoğraf kitaplığı, fotoğraf ekleme. `image_picker` ve `ProfilePhotoWidget` birlikte kalkmalı |
| 13 | iOS derlemesi ve iPhone testi | Mac gerekir |

### 3. Yayına engel değil

| # | İş |
|---|---|
| 14 | Kamerasız oynatıcının son tasarım onayı (`alt_ekranlar/ASAMA_2.md`) |
| 15 | Tanışma ekranlarının emülatörde incelenmesi (şimdilik onaylı) |
| 16 | Kamera izni ve antrenman sonucu ekranlarını yeni tasarıma getirmek |
| 17 | Form uyarılarını 2–3 sözcüğe indirmek (fizyoterapist onayıyla) |
| 18 | `[PAUSE-DBG]` geçici günlüklerini telefonda doğrulama bitince kaldırmak |
| 19 | Kullanılmayan `resetAllData()` kaldırılmalı |
| 20 | Kullanılmayan `coach_hero.webp` ve onu çağıran hazırlık kodunu kaldırmak |
| 21 | Yatay telefon desteği |
| 22 | Gerçek ara pozlarla hareket animasyonu; 6'dan sonra. Yapay ara kare denendi, önerilmiyor |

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

## Tamamlananlar

**23 Aralık 2026**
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
