# Yapılacaklar ve bekleyen kararlar

Son güncelleme: 22 Aralık 2026.

## Yüksek öncelik

### Y1. Ağrı bildirilen harekete aynı seansta geri dönülüyor
- **Ne oluyor:** Sabit lunge'da ağrı → Squat seçilir → Squat'ta da ağrı → ilk öneri yeniden
  Sabit lunge.
- **Neden:** Rahatsızlık kaydı seans sonunda yazılır; öneri motoru yalnız geçmiş kayıtlara bakar,
  bu seansta bildirilenleri (`SessionPlayerController.stoppedForDiscomfort`) görmez.
- **Yer:** `session_player_screen.dart` `_alternatives` / `_pain`, `v2_engine.dart` `alternatives`.
- **Durum:** Açık. Düzeltme klinik karar bekliyor (Y2 ile birlikte); kural değiştirilmedi.

### Y2. Ağrıda hareket değiştirme, normal değiştirmeden ayrı değerlendirilecek
- Bugün ikisi aynı motoru ve aynı benzerlik puanını kullanıyor; ağrıda yalnız iki eleme eklenir.
- Karar soruları ve somut örnekler: `alt_ekranlar/AGRI_AKISI_INCELEME.md`.
- **Durum:** Değerlendirme bekliyor. O zamana kadar klinik kurallar değişmez.

## Gerçek cihazda doğrulanacaklar (antrenman)
Otomatik testler geçti; aşağıdakiler telefonda denenmedi.

| # | Android | Beklenen |
|---|---|---|
| A1 | **Uygulamadan çıkmadan yanıtlanan arama** (üstteki bildirimden) | **Bilinen açık:** sistem uygulamaya haber vermeyebilir, antrenman sürebilir. Hangi telefonlarda olduğu yazılacak |
| A2 | Tam ekran arama, ekran kilidi, ana ekrana dönme | hemen durur; dönüşte duraklatma penceresi |
| A3 | Bildirim panelini açıp kapatma | durmaz |
| A4 | Bölünmüş ekran, izin penceresi | gereksiz duraklatma olmaz |

| # | iOS | Beklenen |
|---|---|---|
| I1 | Uygulamadan çıkmadan yanıtlanan arama | ses kesintisiyle durur |
| I2 | Çalan arama; denetim merkezi 5 sn'den kısa ve uzun | arama ve uzun kesinti durdurur, kısa durdurmaz |
| I3 | Kamera açıkken görüntülü arama | durur |

| # | İkisi de | Beklenen |
|---|---|---|
| O1 | Kamerayla çalışırken çıkıp dönme | kamera ışığı söner; dönünce "Devam et"ten sonra kişi görülmeden sayım yok, eski tekrarlar durur |
| O2 | Ağrı penceresi açıkken çıkıp dönme | pencere aynen kalır |
| O3 | Mind ya da ortam sesi çalarken arama ve çıkış | bugünkü davranış aynı |
| O4 | TalkBack / VoiceOver ile duraklatma, bitirme, ağrı | sıra ve adlar anlaşılır |

## Planlanan çalışma: egzersiz görselleri
Bütün hareketlerde birlikte kontrol edilecek: hareket kimliği, varyasyon, başlangıç görseli,
bitiş görseli, açıklama metni. Henüz başlamadı, hiçbir görsel değiştirilmedi.
- Bilinen uyumsuzluklar: `plank` (ikinci kare dizler yerde), `wall_plank` (metin önkol, görsel düz
  kol; ikinci kare düz duruş), `side_plank` (metin dizler bükülü, görsel bacaklar düz).
- Ayrıntı: `alt_ekranlar/ASAMA_1.md`.

## İleride değerlendirilecek: gerçek ara pozlarla hareket animasyonu
Bugün hareketlerde çoğunlukla iki poz var ve 170 ms'de yer değiştiriyorlar. Araya gerçek pozlar
eklenirse hareket daha doğal akar. Karar verilmedi, görsel üretilmedi.
- Hareket başına 2–4 yeni görsel gerekir; en çok kullanılan birkaç hareketle denenebilir.
- Ara pozların anatomisi ve sırası fizyoterapist gözüyle onaylanmalı; görsel denetiminden sonra yapılmalı.
- Uygulama boyutu ve bellek kare sayısıyla artar; gerçek telefonda ölçülmeli.
- Tempo, tekrar süresi, ses ve "Hareketi azalt" davranışı aynı kalmalı.
- Optik akışla yapay ara kare denendi, bedeni bozduğu için önerilmiyor (`alt_ekranlar/ASAMA_2.md`).

## Bekleyen tasarım
- Kamerasız oynatıcı: genel yön onaylandı, revizyon yapıldı, poz geçişi 170 ms oldu; **revizyonun son onayı bekliyor**
  (`alt_ekranlar/ASAMA_2.md`). Kameralı oynatıcı, kamera kurulumu, önizleme ve sonuç sırada değil.
- Almanca ve İspanyolcada ağrı ve güvenlik metinleri İngilizce; çeviri klinik onay ister.

## Kameralı antrenman (Aşama 3 sonrası)

- [ ] Yeni kameralı oynatıcıyı gerçek telefonda dene (`docs/review/stage3_camera/UYGULAMA.md` sonundaki liste).
- [ ] Kamera izni, kurulum ve sonuç ekranlarını aynı dile getir.
- [ ] Yatay telefon desteği.
- [ ] Form uyarılarını 2-3 sözcüğe indir (metinler fizyoterapist onayıyla).
