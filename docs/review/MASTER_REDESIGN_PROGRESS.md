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
| 5 · Önizleme ve hareket değiştirme | Bitti |
| 6 · Body alt ekranları | Bitti |
| 7 · Mind alt ekranları | Bitti |
| 8 · İlerleme alt ekranları | Bitti |
| 9 · Profil, ayarlar, Premium | Bitti |
| 10 · İlk açılış ve tanıtımlar | Bitti |
| 11 · Metinler ve dört dil | Bitti (DE/ES sağlık metinleri uzman kontrolü bekliyor) |
| 12 · Kalite denetimi | Bitti (gerçek cihaz ve iOS doğrulaması bekliyor) |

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

## Aşama 6 — Body alt ekranları

- **Durum:** Tamamlandı.
- **Tamamlanan işler:**
  - Egzersiz detayı: hareket, oynatıcıdaki resim yöntemiyle baştan ayağa görünür ve zemine karışır. Sıra: ad ve doz, koçun ipucu, nasıl yapılır, nelere dikkat, ne çalıştırır, fizyoterapist notu, kolay/zor seçenek. Kutular kalktı.
  - Kütüphane: dört süzgeç satırı yerine bölge, tür ve "Filtreler" penceresi (hedef, ekipman, seviye, kamera; canlı sonuç sayısı). "Filtreleri temizle" her süzgeçte görünür.
  - Programlar ve program detayı: her programın kendi fotoğrafı, kısa açıklaması ve süresi; detayda dört istatistik kutusu yerine tek satır.
  - Kendi seansın: büyük artı/eksi alanları, "Set / Tekrar / Süre" etiketleri; boşken tek ana düğme "Hareket ekle". Seans menüsü, silme, kaydetmeden çıkma, seansa ekleme ve kilo pencereleri ortak pencereye taşındı.
- **Değiştirilen dosyalar:** `exercise_detail_screen.dart`, `library_screen.dart`, `programs_screen.dart`, `program_detail_screen.dart`, `custom_session_screen.dart`, `custom_session_widgets.dart`, `body_common.dart`, `evenly_widgets.dart` (`evFieldDecoration`).
- **Klinik metin:** Hareket açıklamaları, uyarılar ve fizyoterapist notları aynen durur; yalnız sırası ve başlıkları değişti ("Sık yapılan hatalar" → "Şunlara dikkat et").
- **Test sonuçları:** Yeni `body_subscreens_test.dart` (çıkış onayı, süzgeç, kırpılmayan görsel) ve ilgili gruplar (678 test) geçti.
- **Görsel çıktılar:** `redesign_complete/06_body/`.
- **Bilinen sorunlar:** Plank, yan plank ve duvar plank görsellerinin metinle uyumu ayrı görsel denetimin konusudur (`YAPILACAKLAR.md`).

## Aşama 7 — Mind alt ekranları

- **Durum:** Tamamlandı.
- **Tamamlanan işler:**
  - Nefes hazırlığı: tekniğe uygun doğa sahnesi, ritim süreyle orantılı renkli çizgiyle, açıklamalar en altta.
  - Nefes oynatıcısı: tam ekran sahne, mevcut küre; aşama süresi kürede, seansın kalan süresi ("2:46 kaldı") ayrı satırda; "Hareketi azalt" açıkken dönme ve parıltı durur, yalnız ritmi gösteren açılıp kapanma kalır.
  - Nefes sonucu, favoriler ve ses kütüphanesi: kutusuz, sesin ya da nefesin kendi görseliyle.
  - Ses oynatıcısı: tek büyük düğme, ses seviyesi, zamanlayıcı tek satır (süreler pencerede). Karıştırıcı: her katman görsel, ad ve seviye; zamanlayıcı ve kaydetme sade.
  - Uyku: gece sahnesi, son gece büyük rakamla, haftalık özet ve grafik kutusuz. Uyku kaydı: yan yana iki saat, çevirmeli tekerlek. Rüya günlüğü: liste ve ayrı giriş ekranı; yazılmış metin varken çıkış sorulur; ücretsiz hak dolduysa yazmadan önce söylenir (kural aynı).
- **Sahneler:** orman, nehir, deniz ve gece; hepsi projede vardı.
- **Değiştirilen dosyalar:** `lib/evenly/mind/**`, `ev_sheet.dart` (`showEvTimePicker`, `showEvDatePicker`), `evenly_widgets.dart` (`EvSceneHeader`).
- **Davranış:** Ses motoru, arka planda çalma, nefes süreleri, kayıt eşikleri ve hakları değişmedi.
- **Test sonuçları:** Yeni `mind_subscreens_test.dart` ve ilgili gruplar (yaklaşık 740 test) geçti; bir metin testi yeni büyük/küçük harfe göre daraltıldı.
- **Görsel çıktılar:** `redesign_complete/07_mind/`.
- **Gerçek cihazda doğrulanacaklar:** Nefes küresinin akıcılığı, tekerlek titreşimi, kilitli ekranda sesin sürmesi.

## Aşama 8 — İlerleme alt ekranları

- **Durum:** Tamamlandı.
- **Tamamlanan işler:**
  - Yolculuk haritası: hedefin fotoğrafı, bulunulan hafta büyük, sıradaki kontrol noktası; biten hafta yaprak, bugünkü filiz, gelecek boş halka. Haftalık plan artık iki kez yazmıyor.
  - Kontrol testleri: hazırlık, test, süre ve sonuç ekranları; düğmeler hep altta görünür. Süre işlerken yalnız sayaç kalır. Hareketin başlangıç pozu, metinle birebir uyan görsel varsa gösterilir (tek ayak, Y-T-W ve otur-uzan için yok).
  - Test sonucu: "başlangıç → bugün" ve sözle fark; gerileme de yazılır.
  - Rozetler: sıradakiler gerçek ilerlemesiyle, kazanılanlar ayrı; dokununca rozet penceresi.
  - Geçmiş: takvim kutusuz, nefes noktası görünür; satıra dokununca seans ayrıntısı (yalnız kayıtta olan değerler; kalori kilidi aynı). Boş ay ve boş filtre için ayrı metin.
  - Antrenman hatırlatması saati uygulamanın saat penceresiyle seçilir.
- **Değiştirilen dosyalar:** `checkpoint_screen.dart`, `journey_widgets.dart`, `gains_widgets.dart`, `coach_message_widgets.dart`, `history_screen.dart`, `progress_growth.dart`. Kullanılmayan `CheckpointDueCard` kaldırıldı.
- **Davranış:** Yolculuk hesabı, test eşikleri, rozet kuralları ve kayıtlar değişmedi.
- **Test sonuçları:** Yeni `progress_subscreens_test.dart` ve ilgili gruplar (yaklaşık 860 test) geçti.
- **Görsel çıktılar:** `redesign_complete/08_progress/`.
- **Eksik görseller:** Tek ayak duruş, Y-T-W ve otur-uzan test pozları.
- **Gerçek cihazda doğrulanacaklar:** Test sayacının titreşimi, uzun haritada kaydırma akıcılığı.

## Aşama 9 — Profil, hesap ve Premium

- **Durum:** Tamamlandı.
- **Tamamlanan işler:**
  - Profil: kutusuz kimlik alanı, dört mantıklı grup; "Hesabı sil" diğer satırlardan ayrı. Dil, iletişim, hakkında, çıkış ve silme pencereleri ortak pencere dilinde.
  - Hesap ekranı: fotoğraflı üst alan, ortak metin alanları; onay kutularının sırası ve zorunluluğu aynı.
  - Premium: önce fayda, sonra plan seçimi; ödenecek tutar satın alma düğmesinin üstünde hep yazar, yenileme koşulu planların hemen altında. Fiyatlar yalnız mağazadan gelir.
  - Premium bitti ve Premium açıldı pencereleri; kutlama listesi ödeme ekranındaki gerçek faydalarla aynı.
  - Koç sesi, güvenli kullanım ve yasal metin sayfalarının düzeni. Sağlık kontrolü penceresi ortak pencereye taşındı.
  - Onay pencerelerinde uzun metin kayar, düğmeler hep ekranda kalır.
- **Değiştirilen dosyalar:** `evenly_profile_screen.dart`, `account_gate_screen.dart`, `evenly_paywall.dart`, `premium_celebration.dart` (yeni), `coach_voice_screen.dart`, `legal_dialogs.dart`, `main_navigation_screen.dart`, `ev_sheet.dart`.
- **Davranış:** Fiyat, ürün kimliği, deneme, ücretsiz haklar, satın alma ve geri yükleme kodu, yasal metinlerin içeriği değişmedi.
- **Test sonuçları:** Yeni `account_premium_test.dart`, ödeme testleri ve ilgili gruplar geçti.
- **Görsel çıktılar:** `redesign_complete/09_account_premium/` (fiyatlar örnektir).
- **Bilinen sorunlar / karar:** Ödeme ve silme metinleri yalnız "Google Play" diyor; iOS yayınından önce App Store ifadesi gerekir (yasal metin olduğu için değiştirilmedi).
- **Gerçek cihazda doğrulanacaklar:** Gerçek fiyatlarla ödeme ekranı, klavye açıkken hesap ekranı.

## Aşama 10 — İlk açılış ve tanışma

- **Durum:** Tamamlandı.
- **Tamamlanan işler:**
  - Karşılama: tam genişlikte fotoğraf, tek cümlelik vaat ve üç gerçek avantaj (kişisel plan, desteklenen hareketlerde kamera, nefes ve uyku).
  - Hedefler fotoğraflı iki sütun; seçim sırası numarayla görünür. Deneyim, süre, ekipman, tercih ve vücut bilgisi adımlarında kutular kalktı.
  - Üstteki geri oku ve sistem geri tuşu bir önceki adıma döner. **Düzeltilen hata:** ilk açılışta sistem geri tuşu uygulamadan çıkarıyor, cevaplar kayboluyordu; plan özeti adımından da geri dönülemiyordu.
  - **Düzeltilen hata:** 320 dp genişlikte gün düğmeleri ekrandan 14 dp taşıyordu.
  - "Yolculuğa başla" düğmesi artık hep ekranda; saat seçimi ortak tekerlek penceresinde. Hareketi azalt açıkken adımlar kaymadan değişir.
- **Değiştirilen dosyalar:** `body_onboarding_screen.dart`, `journey_v2_widgets.dart` (sağlık soruları, yalnız görünüm), çeviri dosyaları.
- **Davranış:** Sorular, sağlık kontrolü, zorunlu alanlar, adım sırası, izin ve hesap gereksinimi değişmedi.
- **Test sonuçları:** Yeni `onboarding_flow_test.dart` ve ilgili gruplar geçti.
- **Görsel çıktılar:** `redesign_complete/10_onboarding/`
- **Eksik görseller:** Test pozları ve isteğe bağlı Premium görseli (`VISUAL_ASSET_REQUESTS.md` G05–G08).
- **Akış önerileri (uygulanmadı, karar senin):**
  1. Hesap ekranını ilk seanstan sonraya almak: kullanıcı değeri önce görür.
  2. Güvenlik notu ile sağlık sorularını iki ayrı adıma bölmek: küçük ekranda bu adım uzun.
  3. Vücut bilgilerini (boy, kilo) kilo hedefi olmayanlarda atlanabilir yapmak.
- **Gerçek cihazda doğrulanacaklar:** Android geri hareketi, bildirim izni penceresi, açılış ekranından karşılama ekranına geçiş.

## Aşama 11 — Metinler ve dört dil

- **Durum:** Tamamlandı. Sağlık ve güvenlik metinlerinin DE/ES çevirileri uzman kontrolü bekliyor.
- **Tamamlanan işler:** Eksik anahtar DE ve ES'de 18'den 0'a, İngilizce kalmış metin 1029/1038'den 71/62'ye indi (kalanlar gerçekten aynı yazılır). 134 hareket, 24 program ve 28 gün başlığı ilk kez Almanca ve İspanyolca. Teknik Türkçe metinler sadeleşti.
- **Düzeltilen hatalar:** Kaydırırken üst başlığın altından geçen metin başlıkla üst üste okunuyordu (`EvPage`, çubuk artık doluyor). Dar ekranda uzun hareket adları kelime ortasından bölünüyordu (`ExerciseThumb`).
- **Değiştirilen dosyalar:** `assets/translations/*`, `assets/content/body/*`, `tool/content/i18n/*`, `tool/content/body_i18n.py`, `journey.dart` ve `day_types.dart` (yalnız başlık metinleri), `evenly_widgets.dart`, `body_common.dart`.
- **Test sonuçları:** Yeni `localization_test.dart`; ilgili 721 test geçti. DE ve ES 103 ekran durumu 320×640 ve 1.3 ölçekte taşmasız.
- **Görsel çıktılar:** `redesign_complete/11_localization/`. **Rapor:** `LOCALIZATION_AUDIT.md`
- **Bilinen sorunlar:** iOS izin açıklamaları yalnız Türkçe (`InfoPlist.strings`, Xcode gerekir).
- **Gerçek cihazda doğrulanacaklar:** Almanca ve İspanyolca telefon seslerinin koç cümlelerini okuyuşu.

## Aşama 12 — Genel kalite denetimi

- **Durum:** Tamamlandı; gerçek cihaz ve iOS doğrulaması bekliyor. **Rapor:** `QUALITY_AUDIT.md`
- **Tamamlanan işler:** 103 ekran durumu beş ölçü, dört yazı ölçeği ve dört dilin seçilmiş bileşimlerinde tarandı (hangileri olduğu raporda). Klavye taraması, kontrast hesabı, blur, görsel belleği, ekran okuyucu adları incelendi.
- **Düzeltilen hatalar:** Tarih sırası ve ondalık ayırıcı her dilde Türkçeydi; sekme tanıtımı hareketi azalt ayarını dinlemiyordu; program düğmesine çift dokunuş seansı iki kez açabilirdi; Almanca ve İspanyolca metinler antrenman, ağrı ve kamera ekranlarında sığmıyordu (kısaltıldı).
- **Değiştirilen dosyalar:** `evenly_widgets.dart`, `history_screen.dart`, `progress_growth.dart`, `progress_meadow.dart`, `ev_trend_chart.dart`, `ev_intro.dart`, `program_detail_screen.dart`, çeviri dosyaları.
- **Test sonuçları:** Tam takım 1786 test geçti. Yeni: `page_bar_test.dart`, `dialog_keyboard_test.dart`, `localization_test.dart`. Android hata ayıklama APK'sı derlendi; yayın derlemesi imza anahtarı olmadığı için denenmedi.
- **Görsel çıktılar:** `redesign_complete/12_quality/`
- **Bilinen sorunlar:** 2.0 yazı ölçeğinde (uygulamanın 1.3 sınırının üstünde) Almanca Bugün ekranında 4 piksellik taşma.
- **Karar bekleyen:** Yazı sınırını 1.3'ten 1.5'e çıkarmak.
- **Commit:** `e693bf7`, `e869708`, `af44a00` ve bu belgenin commit'i.

## Aşama 13 — Görsel inceleme hazırlığı

- **Galeri:** `docs/review/gallery/index.html` (126 ekran, 106'sında önceki hâl). On grup klasörü ve `chatgpt-paftalari/`. Gerçek uygulama kodundan, 412×915 dp, 3x. Telefon görüntüsü değildir.
- **Yazı sınırı:** 1.5. Ayrıntı `QUALITY_AUDIT.md`.
- **iOS metinleri:** Google Play geçen 7 metnin App Store karşılığı (`<anahtar>Ios`, `storeText`). Android aynı metni okur. İzin açıklamaları `ios/Runner/<dil>.lproj/InfoPlist.strings`.
- **Not:** uygulamada fotoğraf seçen ya da mikrofon kullanan ekran yok; bu izin satırları kullanılmayan `profile_photo_widget.dart` ve `image_picker` yüzünden duruyor.
- **Tasarım:** yeni değişiklik yok; görsel inceleme bekleniyor.

## Açık işler

**Gerçek cihaz:** hareketi değiştir penceresi seçimsiz kapanınca antrenmanın duraklı kalması; kamera koçu; koç sesleri (DE, ES); Android geri hareketi; satın alma ve geri yükleme.
**Görsel üretimi:** `VISUAL_ASSET_REQUESTS.md`.
**Klinik:** DE ve ES sağlık metinleri; form uyarılarının kısaltılması; ağrı sonrası öneri kuralı ve hareket görselleri (`YAPILACAKLAR.md`).
**Kullanıcı kararı:** tanışma akışı önerileri (Aşama 10).
**Verilen kararlar (23 Aralık 2026):** yazı sınırı 1.5; takip kaybında 6 saniye sonra duraklatma korunur.

## Sıradaki görev

1. Telefonda doğrulama. Ardından geçici `[PAUSE-DBG]` günlüklerini geri al (commit `6de414d`).
2. iOS'u Mac'te derle: dört dilde `InfoPlist.strings` ve App Store metinleri eklendi, Xcode'da henüz derlenmedi.
3. Hareket görsellerinin denetimi (`YAPILACAKLAR.md`).
