# Bugün ekranı: mevcut tasarımın geliştirilmesi

Tek öneri, iki durum (ilk açılış ve 5. hafta). Uygulama kodu (`lib/`) değişmedi. Prototip gerçek Flutter widget'ı ve gerçek uygulama verisiyle çalışır: `test/design_prototypes/today_v2.dart`.

**Önce bunlara bakın:** `compare_first.png`, `compare_week5.png` (tam kaydırma: `compare_*_long.png`). Tekil görüntüler: `current_*`, `new_*`. Hepsi 412×915 dp, 2x, TR, aynı veri ve aynı saat.

## Korunanlar
Yeşil ışıklı sıcak koyu zemin, fotoğraflı tek ana kart, hap biçimli adaçayı düğme, koçun yüzü ve balonu, Manrope, yatay kısa molalar, alt menü. Metinler ve eylemler aynı; hiçbir özellik kalkmadı.

## Asıl bulgu
Yolculuk fotoğrafları 1250×550 (2,27:1) çekilmiş. Mevcut kart onları kareye yakın bir alana sığdırıyor; genişliğin yarısından fazlası kesiliyor. "Üst vücut" fotoğrafında kesilen şey duvara kaldırılmış iki kol, yani egzersizin kendisi. Kalan yüzün üstüne de metin biniyor. Sorun fotoğrafta değil, çerçevede.

## Değişiklikler ve nedenleri

| Değişiklik | Mevcutta sorun | Neden daha iyi |
|---|---|---|
| Ana fotoğraf 1,72:1, metin altında | Kollar kesik, başlık boyun ve göğüste, üst başlık yanakta | Hareket görünüyor, metin düz zeminde okunuyor. Aynı kadraj 12 yolculuk fotoğrafının hepsinde denendi, hareket bütün kalıyor |
| Fotoğraf kendi rengiyle koyulaşıyor (çarpma) | Siyah perde yeşili griye çeviriyor | Fotoğraf ve kart tek parça duruyor |
| "Üst vücut" + "Göğüs, sırt ve kollar" | Parantezli başlık, tek başına kalan "kollar)" | Tek bakışta okunan başlık. Metin aynı, yalnız ikiye ayrıldı |
| Hafta bilgisi tek yerde, 16 parçalı şerit | "Hafta 5" ve "5. hafta / 16" iki kez | Tekrar yok; fazlar ve bulunulan hafta görünüyor |
| Harita adıyla bağlantı | Adsız simge düğme | Ne olduğu okunuyor; ana düğme tam genişlik |
| Hafta kartı → tek satır | 110 dp yükseklikte tek bilgi | Yaklaşık 78 dp kazanç. Planlı antrenman günleri de ince halkayla görünüyor (mevcutta yok) |
| İlk açılışta hafta satırı yok | Plan yokken boş 0/3 (rapor F9) | İlk ekran tek işe odaklanıyor |
| Slogan selamlamanın altında | Fotoğrafın üstünde, "ET." alta düşüyor (F9) | Okunuyor, yüz ve bedeni örtmüyor |
| Premium: koyu hap, altın yazı | Ekranın en parlak öğesi, ana düğmeyle yarışıyor (F3) | Adı ve yeri aynı; ilk bakış ana göreve gidiyor |
| Koç kartı ana kartın altında, ölçüm sütunlu | Asıl görevi aşağı itiyor | Önce ne yapacağım, sonra neden. 8 → 12 artışı gerçek oranıyla çiziliyor |
| Kısa molalar yatay kadraj, ad altta | İlk fotoğrafta kişi kadraj dışında, alt yarı siyah | Hareket görünüyor; kart 222 yerine yaklaşık 160 dp |
| Mind kartı: fotoğraf açık, tek oynat | Perde görseli yok ediyor; "Zihnin için" ve "ŞU AN İÇİN ÖNERİ" üst üste | Fincan ve mum görünüyor, başlık düzeni diğer bölümle aynı |
| Profil düğmesi 20 dp kenara hizalı | 3 dp dışarı taşıyor | Sağ kenar tek çizgi |

## Mevcut tasarımın daha iyi olduğu yerler
- **Yüz daha büyük ve duygusal.** Yeni kadraj hareketi anlatıyor ama kişiyle kurulan yakınlık azalıyor.
- **Yapılan gün onay işaretli.** Yeni satırda yalnız dolu daire var; işaret daha açık bir "bitti" diyor.
- **Premium daha görünür.** Yeni hâlin satışa etkisi bilinmiyor; yayında ölçülmeli.
- **Kısa molalardaki yeşil oynat düğmesi daha belirgin.** Yenisi daha sakin ama daha küçük bir işaret.
- **Koç mesajı ilk görülen şeylerden biri.** Koç ilişkisi ürünün merkezi sayılırsa üstte kalması savunulabilir.
- **Harita düğmesi daha büyük bir hedef.** Yenisinde şerit ve yazının tümü dokunulabilir ama düğme gibi görünmüyor.

## İnceleme turları
1. Fotoğraf altında parlak dikiş çizgisi, başlığa değen fotoğraf, sert gölge bandı, delik gibi duran planlı gün, dizin üstüne binen oynat simgesi → düzeltildi.
2. Gri duman bandı, hata gibi okunan ilerleme noktası, sahte kalın yazılar, simge iç boşlukları → düzeltildi.
3. 320 dp ve 1,4 kat yazıda hafta metni harf harf kırıldı, selamlama kesildi, Almanca kısaltma yanlış bölündü → düzeltildi, dört dilde otomatik kontrol eklendi.
4. Son kontrol: 12 fotoğrafta kadraj denemesi, yeşil ışık üstündeki metinlerin kontrastı bir ton açıldı.

## Bilinen sınırlar
- Kontrol noktası, dinlenme günü, yarım seans, tamamlandı ve kaçırılan gün durumları henüz bu dilde çizilmedi.
- Tam boy fotoğraflarda (ör. hamle) ayaklar geçiş bölgesinde koyulaşıyor.
- Hareket, dokunma hissi ve gerçek cihaz performansı bu yöntemle görülemez.
- "Koçunla tanış" adı (F4) ve menüdeki Body/Mind adları (F8) ürün kararı olduğu için değiştirilmedi.
- DE/ES'te bazı metinler hâlâ İngilizce; bu işten önce de öyleydi.

## Yeniden üretmek
```bash
PROTO_WRITE=1 flutter test test/design_prototypes/render_today_v2_test.dart
```
Selamlama ve molalar saate bağlıdır; bu görüntüler `TZ` ile akşam saatine alınarak üretildi. `PROTO_WRITE` olmadan testler dosya yazmaz.
