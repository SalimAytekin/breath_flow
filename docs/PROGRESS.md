# Evenly — İlerleme ve Devir Raporu

Son güncelleme: 2026-12-06 · Dal: `feat/evenly-app` · Push: yalnız bu dal (origin) · Yayın YOK · Deploy YOK
Yedekler: dal `backup/2026-12-06-before-evenly-app`, dosya `C:/breath/backups/breath_flow-2026-12-06-before-evenly-app.bundle` (dokunulmadı).

> **İki ayrı kavram:** "Yazıldı / testlerden geçti" ≠ "cihazda çalıştığı doğrulandı". Bu oturumda **hiçbir şey fiziksel cihazda, kamerada veya emülatörde denenmedi** (talimat gereği).

## 1. Commitler
| Commit | İçerik |
|---|---|
| `bbd6db8` | 5 sekmeli kabuk, Body / AI Koç / Bugün / İlerleme ekranları, içerik ve oynatıcı |
| `4fc0749` | `ev.*` çevirileri (TR/EN tam; DE/ES yeni özelliklerde İngilizce), yerel Manrope, içerik/oynatıcı/ilerleme testleri |
| `4196f6b` | EvenlyAccess yetki katmanı, tarih yerelleştirme, duyarlı ekran testleri, taşma düzeltmeleri |
| `83e1011` | Ortak Dart hareket motoru + boyun/squat/otur-kalk spec'leri + sentetik testler |
| `1b79d62` | Native landmark akışı (Kotlin) + canlı kamera koçu ekranları, beta hak tüketmez, squat & otur-kalk beta |
| `073bee9` | Fizyo ön inceleme düzeltmeleri, eski native sahte puanlamanın kapatılması, koç/fizyo dokümanları |
| `7992426` | Merkezi görsel kayıt sistemi + `ASSET_REQUIREMENTS.md` |
| `f4a7556` | Analytics gizlilik filtresi, sunucu tarafı satın alma doğrulaması (deploy edilmedi), önerilen kurallar, kullanılmayan bağımlılıklar |
| `427a0cf` | Aktif programı bırak/geç, İlerleme'de kamera seansları |

## 2. Doğrulama sonuçları (otomatik)
| Kontrol | Sonuç |
|---|---|
| `flutter test` (tümü) | **311 test geçti** |
| İçerik testleri | 97 hareket / 23 program; referanslar, regresyon zinciri, seviye uyumu, L1'de yüksek etki yok, `validated` yok, beta ⇒ motor spec'i var |
| Çeviri testleri | Koddaki her `ev.*` anahtarı TR+EN'de; 4 dilde anahtar kümesi eşit; yer tutucu sayıları eşit; yasaklı iddia yok (406 anahtar) |
| Ekran testleri | 17 ekran × 2 boyut × 3 yazı ölçeği × 2 dil — taşma yok, çevrilmemiş anahtar yok |
| Motor testleri | 45 sentetik test (geometri, filtre, detektörler, ipucu yöneticisi, uçtan uca 3 hareket) |
| Native↔Dart sözleşme | Kotlin `pack()` düzeni Dart'ta üretilip çözülüyor; denetleyici sahte kaynakla test edildi |
| Sunucu karar mantığı | `node --test` 8/8 (bağımlılıksız). Emülatör kural testleri **çalıştırılmadı** |
| `flutter analyze` | 0 hata; 48 uyarı — hepsi eski koddadır (ai_fitness, main.dart vb.) |
| `flutter build apk --debug` | **Başarılı** (Kotlin dahil derlendi) |

## 3. Mimari (özet) — bkz. `docs/coach/ARCHITECTURE.md`
Native CameraX + ML Kit → yalnız 33 landmark (`Float64List`, v1 sözleşmesi) → ortak Dart motoru → Flutter UI. Önizleme Flutter Texture ile, kopya yok. iOS için yalnız native kaynak yazılmalı; motor ve UI ortak.

## 4. Native kod
- **Yeni:** `EvenlyPoseCamera.kt` (MainActivity'ye kayıtlı, `cleanUpFlutterEngine`'de serbest bırakılır).
- **Korundu (Google ML Kit örneği, Apache 2.0):** lisans başlıkları duruyor.
- **Eski `exercise_coaching`:** referans olarak duruyor, yeni akıştan açılmıyor. Çift işlemci hatası belgelendi. `defaultEvaluation` içindeki `Math.random()` tekrar/doğruluk üretimi **kapatıldı**.

## 5. Motor yetenekleri
Zaman sabitli EMA, kare kaybı, görünürlük eşiği, kadraj/mesafe/açı kontrolü, medyan kalibrasyon, otomatik taraf seçimi, eklem/segment açıları, döngüsel ve dönüşümlü-tutma tekrar desenleri (histerezis, min/max süre, yarım deneme), faz bazlı hata kuralları (süre eşiği, tekrar başına bir sayım, düşük güven), öncelikli ve aralıklı ipucu yönetimi, sol/sağ tepe, ROM, tempo, takip oranı (doğruluk DEĞİL). Bildirimsel `MovementSpec` ile yeni hareket ekleme (`MOVEMENT_RULES.md` §6).

## 6. Analizörler
| Hareket | Görünüm | Durum | Cihazda test |
|---|---|---|---|
| Boyun yana eğme | önden | Beta, Android | **Hayır** |
| Squat | yandan | Beta, Android | **Hayır** |
| Sandalyeden kalkma | yandan | Beta, Android | **Hayır** |
Beta hareketler ücretsiz deneme hakkı **tüketmez**; "Beta · doğrulanmadı" etiketi kurulum/canlı/sonuç ekranlarında.

## 7. Fizyo inceleme — bkz. `docs/physio/CONTENT_REVIEW.md`
Değişiklikler: `tempo_squat` Sv3→2, `side_plank` Sv2→1 (diz bükülü), `heel_toe_walk` Sv2→1 (destekli), `bodyweight_strength`'te `pike_push_up`→`push_up`, `chair_dip`/`leg_raise`/`box_breathing` güvenlik talimatları. Senin kararına 6 madde bırakıldı (belgenin "Senin kararına bırakılanlar" bölümü).

## 8. Güvenlik — bkz. `docs/security/SECURITY_REVIEW.md`
- **Kritik (deploy bekliyor):** kullanıcı Firestore'da kendini premium yapabiliyor. Önerilen kurallar `firebase/proposed/`, sunucu doğrulaması `functions/`. Canlı kurallar değiştirilmedi.
- **Düzeltildi:** Analytics'e ruh hali/uyku verisi gidiyordu → merkezi filtre. Sürümde test modu kapalı.
- Kullanılmayan `flutter_svg`, `glassmorphism`, `font_awesome_flutter` kaldırıldı.

## 9. Görseller — bkz. `docs/design/ASSET_REQUIREMENTS.md`
165 yuva (7 sabit kart, 23 program, 6 hedef, 7 kategori, 25 bölge, 97 öğretici hareket) + video/animasyon listesi. Dosyayı `assets/evenly/...` yoluna koymak yeterli; kod değişmez. Belge `tool/content/build_asset_requirements.py` ile üretilir.

## 10. Cihazda test edilmesi gerekenler (öncelik sırasıyla)
1. Koç: kamera izni → kurulum → canlı ekran; **önizleme yönü/aynası ve iskeletin vücutla örtüşmesi** (ön + arka kamera).
2. FPS / çıkarım süresi (`stats` olayı), 10 dk ısınma, bellek.
3. 3 hareketin tekrar sayımı ve ipuçları gerçek insanla (önce sen, sonra doğrulama planı: `MOVEMENT_RULES.md` §5).
4. Seans oynatıcı: TTS dilleri, ekran açık kalma, arka plana geçiş.
5. Ödeme akışı değişmedi; yine de premium ekranlarının yeni kabukta doğru açıldığı.

## 10b. Cihaz testi bulguları (2026-12-06, Android, boyun yana eğme)
- Önizleme native PreviewView + ML Kit GraphicOverlay'e taşındı (Flutter Texture döndürme/örtüşme sorunu çözüldü); kırpmasız 3:4 kutu, dikey kilit.
- ML Kit GPU mini-benchmark süreci çöktü → dedektör CPU'ya sabitlendi. Ölçüm: 23–25 fps, çıkarım 25–35 ms.
- Titreme: çizimde One Euro filtresi; kalibrasyonda kare başı titreşim toplamı yerine 500 ms pencerede net yer değiştirme.
- Kullanıcı ne yapacağını anlamadı → adım adım yönlendirme (önce sağ, tut geri sayımı, ortaya dön, sol) + hedef çubuğu (oyunlaştırılmış).
- Son oturum: 6 tekrar, tepe açılar ~21° / 17°, omuz kaldırma uyarısı doğru tetiklendi.
- Ses: Google TTS motoru tercih edilir; Profil > Koç sesi. Türkçe önerilen ses `tr-tr-x-efu` (ürün sahibinin seçimi).
- **Fizyo kararı:** boyun yana eğme eşiği 15° ve tutma 2 sn olarak kalır — ağrısız/rahat açıklık ilkesi, 2B ölçüm gonyometreden düşük okur, yazılı talimat ("İki saniye bekle") ile tutarlı.
- Kalan cihaz testleri: squat ve sandalyeden kalkma (tüm vücut kadrajı, gerekirse "uzak mod"), arka kamera, seans oynatıcıda TTS, 10 dk ısınma/pil.

## 10c. Mind Faz 2–3 (2026-12-06, bulut oturumu — cihazda denenmedi)
Ayrıntı ve telefonda bakılacaklar: `docs/mind/MIND_PROPOSAL.md` §6.
| Commit | İçerik |
|---|---|
| `823dc8d` | Faz 2: tüm sesler, sade tam ekran oynatıcı (çal/duraklat, ses seviyesi, uyku zamanlayıcısı), karıştırıcı, Mind'da "şu an çalıyor" çubuğu |
| (Faz 4) | Eski Mind ekranları ve yalnız onların kullandığı widget'lar silindi (~19.400 satır); Favoriler Evenly tarzında yeniden yazıldı, oynatıcı ve nefes hazırlığa kalp düğmesi |
| `51164c7` | Faz 3: uyku merkezi, uyku kaydı, uyku analizi (grafik + aylık özet premium), rüya günlüğü (ücretsizde ayda 5 kayıt); "Uyku Takibi & Analizi" çevirisi |

- Yeni dosyalar: `lib/evenly/mind/sounds/`, `lib/evenly/mind/sleep/`. Eski ekranlar **silinmedi**, yalnız Mind'daki yönlendirmeler yeni ekranlara çevrildi (Faz 4 telefonda onaydan sonra).
- Sağlayıcılar (`AudioProvider`, `SleepProvider`, `JournalProvider`, `PremiumProvider`), modeller, saklama anahtarları ve Firestore senkronu Faz 2–4'te **değişmedi** (senkron sonra §10d'de düzeltildi).
- Faz 4 sonrası: `flutter test` **599 test geçti**; `flutter analyze` yeni uyarı yok (silinen eski koddan 614 uyarı kalktı). Nunito/Cinzel ve `GlobalBackground` eski Profil/giriş/onboarding/premium ekranları yüzünden duruyor.
- Otomatik doğrulama: `flutter test` **574 test geçti** (önce 379; +180 yerleşim, +15 birim). `flutter analyze`: önceki duruma göre yeni uyarı yok.

## 10d. Backend: senkron düzeltmeleri ve ilerleme yedeği (2026-12-06)
Ayrıntı, veri haritası, deploy adımı ve telefonda bakılacaklar: `docs/backend/DATA_MAP.md`.
| Commit | İçerik |
|---|---|
| `4968a71` | Uyku/rüya günlüğü: silmeler geri gelmiyor, en yeni kayıt kazanıyor, tüm geçmiş okunuyor, günlük tek kaynakta |
| `995f4f9` | Body/Mind seansları, plan ilerlemesi, Body profili, Koç özetleri hesaba yedekleniyor (`users/{uid}/evenly/*`) |
| `7870607` | `evenly` alt koleksiyonu için Firestore kuralı + emülatör kural testleri (canlı 4/4, önerilen 9/9) |

- Bu bölümde sağlayıcılar ve Firebase kuralları da değişti (ürün sahibinin izniyle). **Kurallar deploy edilmedi.**
- `flutter test` **625 test geçti** (+26 senkron testi); `flutter analyze` yeni uyarı yok.

## 10e. Hedef Yolculuğu J3–J5 (2026-12-07, dal `feat/journey`, bulut oturumu — cihazda denenmedi)

| Commit | İçerik |
|---|---|
| `2bea8fe` | **J3** Kontrol noktası testleri (hafta 0 başlangıç + her 4 hafta), sonuç kaydı ve yedek birleştirme, cihazda kilo geçmişi, İlerleme'de kilo ve test grafikleri, haritada sonuçlar |
| `aa8dab4` | **J4** Kural tabanlı koç mesajları (19 Bugün + 6 seans sonu kuralı), 1+ hafta aradan sonra ilk seans %20 hafif, haritada isteğe bağlı haftalık bildirim |
| `acfa27c` | **J5** Sekmelerde kademeli giriş (sekmeye dönünce yeniden oynar), basma geri bildirimi, sayarak artan sayılar, sayfa geçişi, haritada çizilerek gelen yol, hafta/faz/iyileşme kutlaması |
| (bu commit) | Ekran görüntüsü aracı + `docs/design/screens/` + `docs/design/IMAGE_BRIEF_V2.md` |

**Doğrulama:** `flutter test test/evenly test/sync` → **679 test geçti** (Flutter 3.29.3, bulut kapsayıcısı). `flutter analyze` yeni uyarı yok (yalnızca eski bilgi notları).

**Veri ve gizlilik:** Test sonuçları `progress` belgesinin içinde (`checkpoints`), kilo içermez → Firestore kuralı değişmedi, deploy gerekmez. Kilo geçmişi yalnızca cihazda (`evenly_body_weight_log_v1`), yedeğe ve Analytics'e girmez. Bildirim mevcut `NotificationService`'e eklenen tek metotla kurulur; tam zamanlı alarm izni istemez.

**Ekranlara nereden ulaşılır:**
- Bugün sekmesi: en üstte **Koçun** kartı; kontrol haftasındaysan **"Bu hafta kontrol noktası"** kartı (hafta 0'da "Başlangıç testi") → test ekranı.
- Yolculuk kartı → harita simgesi → **Yolculuk haritası**: kontrol haftalarında sonuçlar ve başlangıca göre fark, bulunduğun haftada "Teste başla", üstte **Haftalık hatırlatma** anahtarı.
- İlerleme sekmesi → **Ölçümler**: kilo grafiği + "Kilo ekle", kontrol testleri grafiği (test seçme çipleri).
- Yolculuk seansı bitince **seans özeti**: koçun satırı; hafta/faz bitişinde kutlama.

**Emülatörde kontrol edilecekler:**
1. Yeni kullanıcı: onboarding → Bugün'de "Başlangıç testi" kartı ve koç mesajı (`welcomeTest`).
2. Test akışı: 30 sn sayaç sonunda titreşim, plank kronometresi, atla, kaydet; sonuç ekranı; kilo hedefinde "Kilo ekle".
3. İlerleme → Ölçümler: kilo ekleyip grafiğin çizilerek gelmesi; aynı gün ikinci giriş öncekinin yerine geçmeli.
4. Hesapla iki cihaz (ya da çıkış/giriş): test sonuçları birleşiyor, kilo hesaba gitmiyor.
5. Seans bitir → özette koç satırı; haftanın son seansında kutlama parçacıkları.
6. Haritada haftalık hatırlatma: izin istemi, saat seçimi, **Pazartesi** bildirimin gelmesi. Not: `tz.local` uygulamada ayarlanmıyor (UTC); an doğru hesaplanıyor ama yaz saati geçişinde 1 saat kayabilir.
7. Hareket: sekme geçişlerinde giriş animasyonu çok sık/rahatsız edici mi; düşük donanımlı cihazda takılma; Ayarlar › Erişilebilirlik › "Animasyonları kaldır" açıkken her şey durağan mı.
8. Sayfa geçişi Android'de yeni (kayarak belirme); iOS'ta sistem geçişi korundu.
9. Dar ekran + büyük yazı: Bugün yolculuk kartı (harita düğmesi taşmasın diye simgeye çevrildi).

**Bilinçli olarak yapılmayanlar / kararını bekleyenler:**
- Önerideki "2+ hafta arada faz bir hafta geri gider" kuralı uygulanmadı (yalnız mesaj + ilk seans %20 hafif). Yolculuk sayacını geri almak yedek birleştirmesini (büyük olan kazanır) bozar; ayrı tasarım ister.
- Hatırlatma günü sabit Pazartesi (saat seçilebilir). Seans günlerine göre günlük bildirim istenirse ayrı iş.
- Kontrol testleri: önerideki "duvar meleği" ve "kalça mobilitesi" eklenmedi; duruşta plank + YTW, esneklikte otur-uzan + otur-kalk (fizyo onayı).
- Ken Burns (fotoğrafta yavaş yakınlaşma) eklenmedi: tüm kartlarda sürekli animasyon pil/performans maliyeti.

**Görsel yenileme:** `docs/design/IMAGE_BRIEF_V2.md` — tekdüzeliğin nedeni (her promptta "aynı ışık/aynı stil" kuralı), aile başına yeni dil, ChatGPT'ye verilecek mesaj. Ekran görüntüleri `docs/design/screens/*.jpg` (`flutter test tool/screenshots/capture_screens_test.dart` + `python tool/screenshots/to_jpg.py`).

## 11. Açık işler / sonraki adımlar
- [x] Firestore kuralları deploy edildi (2026-12-10, `breathe-flow-app`): premium alanları istemciye kapalı; premium yalnız Google Play'den.
- [ ] Cihaz testleri (§10, §10b'de kalanlar) ve squat/kalkma eşik ayarı.
- [ ] Mind Faz 2–4'ü telefonda dene (`docs/mind/MIND_PROPOSAL.md` §6). Faz 4 silme işi onayla yapıldı.
- [ ] Profil, giriş/kayıt, onboarding ve premium pencerelerini Evenly'ye taşı → sonra Nunito/Cinzel ve `GlobalBackground` silinebilir.
- [ ] Sunucu doğrulamasını staging'de kur → istemciyi bağla → kuralları deploy et (sıra: `SECURITY_REVIEW.md` §4). **Onayın gerekiyor.**
- [ ] iOS native landmark kaynağı (aynı v1 sözleşmesi).
- [ ] Önden squat modu (diz valgusu) — şu an ölçülmüyor.
- [ ] Profil/tercih düzenleme ayrı ekranı (şu an Body onboarding yeniden açılarak düzenleniyor).
- [ ] Haftalık plan görünümü (`plan.weeklyPlan` anahtarı hazır, ekran yok).
- [ ] Uygulama içi açık kaynak lisansları ekranı (Apache 2.0 ML Kit örnekleri, OFL Manrope).
- [ ] Seans başında genel "kırmızı bayrak" güvenlik metni (fizyo kararı bekliyor).
- [ ] Eski `ai_fitness` ekranları ve `exercise_coaching` native kodu: yeni analizörler doğrulanınca kaldırılabilir.
- [ ] `google_fonts/` içindeki yinelenen Nunito/Cinzel dosyaları temizlenebilir; `firebase_remote_config` kullanılmıyor.
- [ ] Görseller üretildikçe `assets/evenly/` altına eklenmesi; öğretici görseller için fizyo onayı.
- [ ] Dekoratif görsellerin `IMAGE_BRIEF_V2.md`'ye göre yeniden üretilmesi (aynı dosya adlarıyla değiştir, kod değişmez).
- [ ] Hedef Yolculuğu J3–J5 emülatör kontrolleri (§10e).

## 12. Devam etmek için
```
git checkout feat/evenly-app
flutter test
python tool/content/build_body_content.py        # içerik JSON
python tool/content/evenly_strings.py            # ev.* çeviriler
python tool/content/build_asset_requirements.py  # görsel belgesi
cd functions && node --experimental-strip-types --test test/entitlement.test.ts
npm run test:rules:live                          # Firestore kuralları (emülatör, Java gerekir)
```
İçerik ve çeviriler yalnız Python üreticilerinden değiştirilmeli (JSON'u elle düzenleme).
