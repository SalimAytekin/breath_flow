# Evenly · uygulama geneli yenileme: ilerleme

Çalışma dalı: `feat/journey`. Main'e merge, dağıtım, mağaza yüklemesi yok.
Başka bir oturum buradan devam edebilir: aşamalar sırayla, "Sıradaki görev" en altta.

## Durum özeti

| Aşama | Durum |
|---|---|
| 0 · Ortak temel (zemin, kart, düğme, hap, pencere) | Bitti |
| 1 · Duraklatma ve ağrı pencereleri | Bitti (daha önce onaylandı) |
| 2 · Kamerasız oynatıcı | Bitti (daha önce onaylandı) |
| 2.1 · Oynatıcı kontrolü | Bitti (telefonda doğrulama bekliyor) |
| 3 · Kamera koçu | Bitti (gerçek kamerayla doğrulama bekliyor) |
| 4 · Antrenman sonuçları | Bitti |
| 5 · Önizleme ve hareket değiştirme | Tamamlandı |
| 6 · Body alt ekranları | Bekliyor |
| 7 · Mind alt ekranları | Bekliyor |
| 8 · İlerleme alt ekranları | Bekliyor |
| 9 · Profil, ayarlar, Premium | Bekliyor |
| 10 · İlk açılış ve tanıtımlar | Bekliyor |
| 11 · Metinler ve dört dil | Bekliyor |
| 12 · Kalite denetimi | Bekliyor |

## Görüntüleri yeniden üretme

```bash
PROTO_WRITE=1 OUT=/tmp/x ONLY=mind_,body_ LOC=de SIZE=320x640 TS=1.3 \
  flutter test test/design_prototypes/render_all_screens_test.dart
```

Bütün alt ekranları gerçek yazı tipi ve görsellerle çizer; taşma, istisna ve ekranda
kalan çeviri anahtarı testi düşürür. Görüntüler test motorundandır, gerçek cihaz değildir.

## Aşama 0 · Ortak temel

- **Durum:** Bitti.
- **Tamamlanan:** Alt ekranların eski kahverengi zemini onaylı ana ekranların koyu orman
  zeminiyle değişti. `EvPage`, `EvCard`, `EvButton`, `EvChip`, `EvTag`, `EvSectionHeader`
  onaylı cam bileşenlerin üstüne kuruldu; yeni `EvScene`, `EvTextButton` ve
  `ev_sheet.dart` (`showEvSheet`, `showEvConfirm`, `EvDialog`, `EvSheetOption`).
- **Dosyalar:** `lib/evenly/theme/evenly_theme.dart`, `lib/evenly/widgets/evenly_widgets.dart`,
  `lib/evenly/widgets/ev_sheet.dart`, `lib/evenly/glass/glass_controls.dart`,
  `test/design_prototypes/render_all_screens_test.dart`.
- **Kararlar:** Üç zemin havası var: orman (hareket, hesap), köz (nefes, ses), gece (uyku).
  Alt eylemin kutusu ve çizgisi kalktı; içerik ona doğru söner. Pencereler opaktır.
- **Kontrol:** Bugün, Body, Mind birebir aynı (piksel farkı 0). İlerleme'de yalnız en alttaki
  anahtarın ve küçük etiketin rengi yeni palete geçti.
- **Test:** 1703 test geçti.

## Aşama 2.1 · Oynatıcı kontrolü

- **Durum:** Kod ve test tarafı bitti; telefonda doğrulama kullanıcıda.
- **Neden:** Pencere sonuç vermeden kapandığında akış "seçim yapıldı" sayılıyordu (`eac95f9` ile
  düzeltilmişti). Bu incelemede ikinci bir yol bulundu: hareket değiştirme penceresindeki
  "Tercihleri sıfırla" da antrenmanı kendiliğinden başlatıyordu. Artık duraklatmaya döner.
- **Test:** Hazırlık, aktif hareket, dinlenme, taraf değişimi ve kamera anlarının her birinde geri tuşu,
  dışarı dokunma ve aşağı sürükleme denendi (`session_pause_behaviour_test.dart`, 36 test geçti).
- **Aynı kalan:** 170 ms poz geçişi, 48 hareketin ortak ölçeği, 33 güvenilmez hareket görsel denetim listesinde.
- **Gerçek cihazda:** Üç kapatma yolu dinlenmede denenecek. Sorun yoksa geçici `[PAUSE-DBG]`
  kayıtları (`6de414d`) kaldırılacak.

## Aşama 3 · Kamera koçu

- **Durum:** Bitti; gerçek kamerayla denenmedi.
- **Tamamlanan:** Tek hareket ekranı onaylı kameralı oynatıcının düzenine geçti (üstte büyük sayı ve tek
  komut, kamera boş, altta kontrol paneli). Kurulum tek sayfa: hareketin duruşu, üç kısa adım, ne ölçüldüğü;
  ayrı "Başla" penceresi kalktı. İzin kapalıysa kendi sayfası açılır, ayarlardan dönünce kaldığı yerden sürer.
  Kamera hatasında "Yeniden dene" var. Sonuç kutusuz; kişi az görüldüyse "sorun yok" demez, ne yapılacağını söyler.
  Tanıtım sayfaları koyu orman zeminine eriyen fotoğrafla yenilendi (bütün sekmeler).
- **Dosyalar:** `live_coach_screen.dart`, yeni `coach_stage.dart`, `coach_launcher.dart`, `coach_result_screen.dart`,
  `session_coach_view.dart`, `session_player_view.dart`, `ev_intro.dart`, `evenly_widgets.dart` (`EvPage.behindBar`).
- **Karar:** Yatay kullanım açılmadı, takip kaybı kuralı değişmedi: `redesign_complete/03_camera/KAMERA_RAPORU.md`.
- **Görseller:** `redesign_complete/03_camera/`. **Eksik görseller:** G01–G04 (`VISUAL_ASSET_REQUESTS.md`).
- **Metin aracı:** `tool/content/add_strings.py` dört dile birden yazar; `evenly_strings.py` artık var olan çeviriyi ezmez.
- **Gerçek cihazda:** 2 m'den okunurluk, açık ve koyu odada kontrast, izin akışı, kamera hatasından dönüş.

## Aşama 4 · Antrenman sonuçları

- **Durum:** Bitti.
- **Tamamlanan:** Koç görseli kalktı; üstte İlerleme'deki çayır, bu haftanın sapına eklenen yaprakla durur. Hedef
  dolunca ışık yanar ve "Hedef tamam" yazar. Süre, hareket, kalori kutusuz. Hafta bitince parçacıklar çayırın
  üstünde açılır. Kısa seansta çayır, kutlama ve kalori notu yok; güvenlik sonucu olduğu gibi kaldı.
- **Dosyalar:** `session_summary_screen.dart`, `progress_meadow.dart` (`MeadowGlimpse`), `coach_message_widgets.dart`.
- **Karar:** Sayılar yalnız `BodyProgress`'ten okunur; devam edilen seans ikinci yaprak açmaz (testli).
- **Test:** Sonuç testleri 15, duraklatma ve ücretsiz hak testleriyle birlikte geçti.
- **Görseller:** `redesign_complete/04_results/`. Eksik görsel yok.
- **Gerçek cihazda:** yaprağın büyüme hareketinin akıcılığı.

## Aşama 5 — Antrenman önizleme ve hareket değiştirme

- **Durum:** Tamamlandı.
- **Tamamlanan işler:** Önizleme, seansın kendi fotoğrafıyla açılır (yolculukta günün odağı, programda programın fotoğrafı). Ad, hafta ve aşama, hareket sayısı ve kalori tek satırda; süre seçimi üç düğme; ısınma, ana bölüm ve soğuma ayrı başlıklarda. Hareket görselleri kırpılmadan ve daha büyük; adlar tam okunur, doz adın altında. Kamera desteği satır satır tekrarlanmaz: "Kamera N hareketi takip eder" satırına dokununca liste açılır. Kalori ve güvenlik açıklaması listenin sonunda. Ekipman seçenekleri "Ekipmanım eksik" ile açılır. Değiştirme penceresinde şu anki hareket üstte kalır, seçilen hareket yerinde büyür (tam görsel, çalışan kaslar, ipucu); kapsam varsayılanı "Yalnız bugün"; "Bugün atla" ile kalıcı tercihleri sıfırlama ayrı yerlerdedir.
- **Değiştirilen dosyalar:** `session_preview_screen.dart`, `journey_v2_widgets.dart`, `body_common.dart` (ExerciseTile, ExerciseThumb), `body_labels.dart` (muscleLabels), `evenly_widgets.dart` (EvScene saydama söner), `ev_sheet.dart` (pencerenin dışına dokununca kapanır).
- **Davranış:** Öneri motoru, süre üretimi, kilit ve kamera hakkı kuralları aynıdır.
- **Düzeltilen hata:** Yeni ortak pencerede kenar boşluğuna dokunmak pencereyi kapatmıyordu.
- **Test sonuçları:** `test/evenly` çalıştırıldı; bulunan 7 hata (çeviri haritası, pencere dışına dokunma) düzeltildi ve o dosyalar yeniden çalıştırılınca geçti.
- **Görsel çıktılar:** `redesign_complete/05_preview/`.
- **Gerçek cihazda doğrulanacaklar:** Değiştirme penceresinde kaydırma ve sürükleyip kapatma hissi.
