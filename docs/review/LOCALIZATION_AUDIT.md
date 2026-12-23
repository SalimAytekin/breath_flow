# Evenly · dört dil denetimi (TR, EN, DE, ES)

Ölçüm: `assets/translations/*.json`, `assets/content/body/*.json` ve kod içi dil tabloları.
Sürekli kontrol: `test/evenly/localization_test.dart`.

## Başlangıç ve bitiş

| | TR | EN | DE | ES |
|---|---|---|---|---|
| Eksik anahtar, başta | 0 | 5 | 18 | 18 |
| Eksik anahtar, şimdi | 0 | 0 | 0 | 0 |
| İngilizceyle aynı metin, başta | – | – | 1029 | 1038 |
| İngilizceyle aynı metin, şimdi | – | – | 71 | 62 |
| Hareket metinleri (134 hareket) | tam | tam | %0 → tam | %0 → tam |
| Program metinleri (24 program) | tam | tam | %0 → tam | %0 → tam |
| Gün ve odak başlıkları (28) | tam | tam | %0 → tam | %0 → tam |

Bildirilen "884 / 1273" sayısı eskiydi; gerçek sayı daha yüksekti. Bugün her dilde 2560 anahtar var.
Kalan 71 ve 62 metin gerçekten aynı yazılır: Evenly, Premium, Body, Mind, Plank, Cardio, "min",
"kcal", Status, April gibi. Testte tek tek izinli listededir; listede olmayan her İngilizce metin testi düşürür.
Hareket metinleri ad, adımlar, koç cümlesi, "nerede hissedersin", sık hatalar ve fizyoterapist notudur.

## Terimler

| TR | EN | DE | ES |
|---|---|---|---|
| seans | session | Einheit | sesión |
| hareket | exercise / move | Übung | ejercicio |
| set · tekrar | set · rep | Satz · Wdh. | serie · rep. |
| yolculuk | journey | Reise | recorrido |
| kontrol testi | check-in | Zwischentest | control |
| koruma | maintenance | Erhalt | mantenimiento |
| rozet | badge | Abzeichen | insignia |
| ekipman | equipment | Ausrüstung | equipamiento |

Hitap: Türkçede "sen", Almancada "du", İspanyolcada "tú".

## Sadeleşen metinler

- "Kalibrasyon" → "Duruşun ölçülüyor", "Yeniden kalibre et" → "Beni yeniden tanı".
- "hacim %30 düşük" → "%30 daha az çalışıyoruz"; "Koruma fazı" → "koruma dönemi"; "Bu yuva için" → "Bu hareketin yerine".
- Kamera koçunun Almanca ve İspanyolca cümleleri iki metreden okunacak kadar kısaldı.
- Haftalık kas hacmi notu dört dilde yaklaşık üçte bir kısaldı.
- Kullanılmayan ve yanlış bilgi veren iki metin (`ev.onb.time`, `ev.onb.aboutPrivacy`) silindi.

## Uzman kontrolü bekleyen çeviriler

Anlam korunarak çevrildi, yeni öneri ya da iddia eklenmedi. Yine de yayından önce **Almanca ve
İspanyolca bilen bir sağlık profesyoneli** okumalı:

| Metin grubu | Anahtarlar |
|---|---|
| Sağlık ön kontrolü | `ev.screen.*` |
| Ağrı ve belirti pencereleri, güvenli durdurma | `ev.pain.*`, `ev.player.stopIfPain` |
| Güvenli kullanım sayfası | `ev.safety.*` |
| Tanışmadaki güvenlik notları | `ev.onb.safety1`–`3` |
| Test ve hareket uyarıları | `ev.check.safety`, `ev.check.how.*`, `ev.ex.safety`, `ev.custom.safety` |
| Yük ve toparlanma notları | `ev.v2.note.*` |
| Fizyoterapist notları (23 hareket) ve sık hatalar | `tool/content/i18n/exercises_de.txt`, `exercises_es.txt` |

Acil çağrı: TR metni 112 der; EN, DE ve ES "yerel acil numara" der, çünkü ülke bilinmez.

Yasal metinler (kullanım koşulları, gizlilik) bu çalışmada değiştirilmedi. Metinlerin DE ve ES
çevirileri ayrıca hukuki kontrol ister.

## Açık kalanlar

1. **iOS izin pencereleri:** Kamera ve fotoğraf izni açıklamaları `Info.plist` içinde yalnız Türkçe. Dört dil için
   Xcode projesine `InfoPlist.strings` eklenmeli; Xcode olmadan doğrulanamadığı için eklenmedi. **Mağaza öncesi gerekli.**
2. **"Google Play" metinleri:** Premium ve hesap silme metinleri iOS'ta App Store demeli. Karar bekliyor.
3. Eski nefes ve uyku hatırlatmalarının Android kanal adları Türkçe; bu akışlara mevcut ekranlardan ulaşılmıyor.
4. Anadili Almanca ve İspanyolca olan birinin genel okuması önerilir.

## Yeni metin eklerken

- Arayüz: `python3 tool/content/add_strings.py` (dört dili birlikte ister).
- Hareket ve program: `tool/content/i18n/*.txt`, ardından `python3 tool/content/build_body_content.py`.

## Görsel kontrol

Almanca ve İspanyolca, 103 ekran durumu, 320×640 ve 1.3 yazı ölçeği: taşma yok
(`redesign_complete/11_localization/`). Görüntüler test motorundandır.
Bulunup düzeltilen iki kusur: üst başlığın altından geçen metin başlıkla karışıyordu; dar satırda uzun hareket
adları kelime ortasından bölünüyordu.
