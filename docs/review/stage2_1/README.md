# Aşama 2.1 — Oynatıcı son düzeltmeleri

Tarih: 2026-12-22 · Dal: `feat/journey`

## 1. Hareket değiştirme penceresi

- **Değişiklik:**
  - "Hareketi değiştir" seçim yapılmadan kapanırsa (geri tuşu ya da dışarı dokunma) duraklatma paneline dönülür.
  - Duraklatma panelinin kendisi de artık dışarı dokunmayla ya da geri tuşuyla kapanmıyor. Sayaç, ses, animasyon ve kamera sayımı yalnız açık "Devam et" ile sürüyor.
  - Bitirme onayında geri tuşu seçeneklere döner.
- **Diğer pencereler:**
  - Ağrı penceresi zaten duraklatmaya dönüyordu; test korunuyor.
  - Nefes oynatıcısındaki "çıkmak istiyor musun" sorusu kapatılınca artık nefes kendiliğinden sürmüyor, duraklatılmış kalıyor.
  - İzin pencereleri antrenmanı zaten durduruyordu.
- **Testler (widget):**
  - Panelde dışarı dokunma ve geri tuşu.
  - Değiştirme penceresi iki kapatma yoluyla.
  - Değiştirme penceresi dinlenme aşamasında, gerçek alternatiflerle.
  - Hepsinde sayaç ve ses kontrol ediliyor.
- **⚠ Emülatör sonucu:**
  - Duraklatma panelinin dışına dokunma ve geri tuşu cihazda doğrulandı; panel açık kalıyor.
  - Ancak dinlenme aşamasında değiştirme penceresi kapatılınca (geri tuşu ya da dışarı dokunma) **cihazda antrenman yine sürdü**. Aynı senaryo testte doğru çalışıyor.
  - Sebebi bulmak için log eklenmiş bir derleme hazır, ama emülatörde yer kalmadığı için kurulamadı (520 MB boş, kurulum için yaklaşık 650 MB gerekiyor).
  - **Bu madde cihazda doğrulanmadı, açık kalıyor.**

## 2. Hareket görsellerinde ölçek

- 48 harekette kişi kareden kareye farklı büyüklükteydi. Örnekler: squat %28, goblet squat %31, reverse lunge %27, burpee %35.
- Fotoğraflar değişmedi. `tool/exercise_frame_scale.py`, MediaPipe Pose segment oranlarıyla her karenin ölçeğini buluyor. Oynatıcı her kareyi ortak ölçeğe küçültüp zemin çizgisini ve temas noktasını (ayaklar, eller) yerinde tutuyor.
- Oranlar korunuyor, esnetme ve kırpma yok, 170 ms geçiş aynı.
- Ölçümün güvenilmediği 33 hareket olduğu gibi bırakıldı (listesi `../EXERCISE_VISUAL_AUDIT.md`).
- Önce/sonra görüntüleri: `scale_before_after_1.jpg`, `scale_before_after_2.jpg`. Her satırın sağındaki iki kare üst üste bindirilmiş hâlidir: "sonra"da ayakkabı ve baş aynı boyda.
- Bir yan etki var: dinlenme ekranında çömelme karesi eskisinden biraz küçük görünüyor. Bu, karenin artık ayaktaki kareyle aynı anatomik boyda olmasından kaynaklanıyor.

## 3. Yazı hiyerarşisi

| Satır | Önce | Sonra |
|---|---|---|
| Set/taraf | 17, yumuşak renk | 17–21 kalın, açık renk, ekran boyuna göre |
| Tempo açıklaması | 14–16 | 15–18 |
| Dinlenmedeki dozaj satırı | 17 | 18 |

- Ana sayaç önceliği korunuyor. Dar ekranda satır tek satıra sığmazsa küçülüyor, taşmıyor.
- 320×640'tan 412×915'e kadar, yazı %130 büyütülmüş hâl dahil, düzen testleri geçiyor.
- Önce/sonra: `typography_before_after.jpg`.

## 4. Devam et kaydı

- **Sebep:** Başlangıç testi kartı (ve kontrol testi kartı) Bugün ekranında devam kartından önce geliyordu. Kayıt saklanıyor ama gösterilmiyordu.
- **Çözüm:** Bugün için gerçek bir devam kaydı varsa ana kart devam kartı olur. Bekleyen test kaybolmaz; aynı kartta ikincil "Teste başla" düğmesi olarak durur. Devam kaydı yokken test önceliği aynen sürer.
- **Testler:** durum önceliği testi ve Bugün widget testi (ilk gün + devam kaydı).

## 5. Görsel denetim

- Ayrı listede: `../EXERCISE_VISUAL_AUDIT.md`.
- Varyasyon karışması: plank (dizler yerde), yan plank (dizler bükülü), duvarda plank (B karesi plank değil), standing knee drive (kol konumu).
- Ayrıca kamera açısı değişimleri, yatay sıçramalar ve çerçeveleme sorunları listelendi; yeniden üretim için prompt şablonu eklendi.
- Yeni görsel üretilmedi.

## Ek bulgu (bu aşamada düzeltilmedi)

- Almanca ve İspanyolca dosyalarda Evenly metinlerinin yaklaşık %70'i (1273 metinden 884'ü) hâlâ İngilizce. Oynatıcıda örnekler: "Set {} of {}", "Side {}", "Rest", "Resume".
- Bu, bu aşamadan önce de vardı. Ayrı bir çeviri işi olarak ele alınmalı.

## Test

- `flutter test test/`: 1605 test geçti (değişikliklerden sonra, tam paket).
- Sonradan eklenen regresyon testiyle birlikte ilgili dosyalar yeniden çalıştırıldı, geçti.
