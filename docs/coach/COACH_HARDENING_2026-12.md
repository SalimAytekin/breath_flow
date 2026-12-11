# Kamera koçu: güvenlik, hata ayıklama ve güvenilirlik (2026-12-12)

> **iOS kodu bu bilgisayarda (Windows) DERLENMEDİ.** `EvenlyPoseCamera.swift` içindeki değişiklikler (kesinti/yeniden başlatma gözlemcileri ve `shareFile`) Mac'te derlenip iPhone'da denenene kadar "yazıldı, doğrulanmadı" durumundadır.
>
> Bu bilgisayarda doğrulananlar:
> - Dart ve Android tarafı
> - `flutter test`: 897 test geçti
> - `dart analyze lib/features/coach`: sorun yok

## 1. Gizlilik (hesap yedeği)

- **Hesaba giden koç kaydı yalnız özettir.** `ex`, `at`, `src`, `beta` ve `s: {reps, planned, durationMs, heldMs}` gider.
  - ROM, hata sayıları, sol/sağ tepe değerleri, kısmi tekrarlar, ret nedenleri ve kamera metrikleri yalnız cihazda kalır (`evenly_coach_history_v1`).
  - Kod: `sanitizeCoachRecord`, `mergeCoachSplit` (`lib/evenly/sync/evenly_backup_merge.dart`).
- **Eski ayrıntılı sunucu kayıtları.** Geri yüklemede ayrıntısı cihaza İNDİRİLMEZ; yalnız özeti alınır.
  - Sunucudaki mevcut kayıtlara DOKUNULMADI. Silmek ya da temizlemek ayrı bir onay gerektirir.
- **Görüntü hiçbir zaman kaydedilmez ve gönderilmez.**
  - Landmark kaydı yalnız geliştirici modunda, "kayıt" açıkken ve cihazda (`Documents/coach_recordings`) yapılır.
  - Dışarı yalnız kullanıcı "Paylaş" derse çıkar (iOS paylaşım sayfası).
  - Kayıtta kullanıcı kimliği yoktur (test ile denetleniyor).
- **Cihaz yedekleri.** Ağrı/rahatsızlık bildirimleri, tarama sonucu, ayrıntılı koç geçmişi ve landmark kayıtları `evenly_device_only/` klasöründe tutulur (`DeviceOnlyStore`).
  - Android: bu klasör otomatik yedekten ve cihaz aktarımından hariç (`backup_rules.xml`, `data_extraction_rules.xml`). Diğer veriler eskisi gibi yedeklenir.
  - iOS: klasör `isExcludedFromBackup` ile iCloud ve bilgisayar yedeklerinden hariç.
  - SharedPreferences'ta (her iki platformda yedeklenir) artık yalnız yedeklenebilir kısım var. Eski kurulumdaki hassas alanlar ilk açılışta kayıpsız taşınır.

## 2. Hata ayıklama ve kayıt

- **Geliştirici modu.** Yalnız debug derlemede ya da `--dart-define=EVENLY_DEV_TOOLS=true` test derlemesinde vardır. Mağaza derlemesinde erişilemez.
  - Seçenekler: model (Base / Accurate), debug paneli, landmark kaydı, kayıt listesi (bilgi, paylaş, sil).
- **Debug paneli:**
  - FPS ve çıkarım süresi, platform, model
  - Durum, tekrar aşaması, tekrar, kısmi ve ret nedenleri
  - İzlenen taraf ve kilit durumu, kalibrasyon değerleri
  - Ham ve filtrelenmiş metrikler, metrik başına görünürlük
  - Aktif form kuralları ve durumları (`ok`, `pending`, `active`, `noData`, `phaseOff`)
  - Guard olayları: sol/sağ düzeltme, sıçrama tutma, tutarsız uzuv, kişi değişimi şüphesi
  - Son olaylar
- **Kayıt biçimi:** `evenly-pose-rec` v1, JSONL (`lib/features/coach/engine/pose_recording.dart`).
  - Başlık: egzersiz, spec, motor sürümü (`coachEngineVersion` 2.0.0), sağlayıcı ve model, platform, kamera yönü, reçete temposu.
  - Satırlar: ham landmark kareleri, analiz olayları, istatistikler, kamera kesintileri.
  - Sonda özet ve test edenin girdiği gerçek tekrar sayısı.
- **Kamerasız oynatma:**
  - `dart run tool/coach/replay.dart <dosya|klasör>` (kayıttaki ve şimdiki motoru, gerçek sayıyla birlikte karşılaştırır).
  - `test/fixtures/pose_recordings/*.jsonl` her `flutter test`'te oynatılır (`test/coach/replay_fixtures_test.dart`).
  - Şimdilik iki SENTETİK kayıt var (boyun yana eğme referansı ve squat). Gerçek cihaz kayıtları aynı klasöre eklenmeli.

## 3. Güvenilirlik

- **Koruyucu katman:** `PoseGuard`, filtreden önce çalışır.
  - Fiziksel olarak imkânsız tek nokta sıçramasını en fazla 2 kare tutar. Gerçek hızlı hareket (≈ 7,5 m/sn yumruk) tutulmaz (test var).
  - Önden çekimde sol/sağ etiket karışmasını kalibrasyondaki yöne göre düzeltir.
  - Kalibrasyondakinden %45'ten fazla uzayan uzvun uç noktasını o karede görünmez sayar.
  - Tüm vücudun tek karede kayması, ölçek sıçraması ya da uzun kayıptan sonra farklı ölçekle dönüş "kişi değişti şüphesi" sayılır. Bu durumda değerlendirme durur, yeniden kalibrasyon başlar ve tekrarlar korunur.
  - Bu bir kimlik doğrulaması DEĞİLDİR. ML Kit tek kişi izler ve yüzün görünmesini ister.
- **Yan görünüşte taraf değişimi:** 1 sn'den uzun sürerse taraf yeniden kilitlenir ve tekrar aşaması sıfırlanır.
- **Uzun (> 700 ms) ya da düşük güvenli kayıp:** yarım tekrar bırakılır (`repDiscarded`). Kayıptan sonraki dönüş hareketi tekrar sayılmaz.
- **Tekrar sırasında yerinden ayrılma** (gövde 1,2 boydan fazla kayarsa): tekrar reddedilir (`bodyMoved`).
- **Metrik görünürlüğü:** her metrik, açıkça yazılan ve okuduğu noktaların görünürlüğüne göre ayrı ayrı NaN olur. Kurallar yalnız kendi metrikleri ölçülebiliyorsa çalışır.

## 4. Tempo ve ses

- **Yavaş tekrar:**
  - 15 sn'yi aşan tekrar artık sessizce atılmaz. Varsayılan üst sınır 30 sn.
  - Reçetedeki tempo × 3 daha uzunsa o kullanılır.
  - Reddedilen tekrar bir olay ve görünür ipucu üretir ("Tekrar çok yavaştı, sayılmadı").
- **Ses önceliği** (`CoachSpeech`):
  - Tekrar sayısı form uyarısını kesmez; sıraya girer ve 2,5 sn içinde söylenmezse atlanır.
  - Uyarı, sayıyı keser.
  - Daha az önemli bir uyarı, daha önemlisini kesmez.
- **Uzun süreli kötü algılama** (15 sn): "Yeniden konumlan / Yeniden kalibre et / Kamerasız devam et" kartı gösterilir.
- **Planlanan ve gerçek tekrar ayrı tutulur.**
  - Kayıtta `reps` (kameranın saydığı) ve `planned` alanları ayrıdır.
  - Kamerasız devam edilirse planlanan tekrar "yapıldı" diye kaydedilmez.
  - Koç verisi Journey V2'ye otomatik girmez (Journey CoachHistory okumaz; değişmedi).

## 5. Koçluk modları

`coachModeOf` (`lib/features/coach/application/coach_catalog.dart`):

| Mod | Anlamı | Bugün |
|---|---|---|
| Full | tekrar + açıklık + form, doğrulanmış | yok (hiçbiri çok kullanıcıyla doğrulanmadı) |
| Rep Tracking | tekrar ve ana açı açıklığı; form uyarıları beta | döngüsel ve sırayla tutma desenleri |
| Position Tracking | yalnız hareket var/yok | activity desenleri |
| Hold Tracking | pozisyonda kalma süresi | tutma desenleri |
| Guided | kamera yok | ankle_circles, quad_set, chin_tuck, pelvic_tilt, standing_pelvic_tilt (+ tanımsızlar) |

- **Guided listesi kalıcı değildir.** Kayıtlarla doğrulanan hareket listeden çıkarılabilir.
- **Ölçülenler ekranda yazar.** Başlangıç ekranında "Kamera bu harekette neyi ölçer" listesi var. Form uyarıları her zaman "beta, tam form analizi değil" diye etiketlenir.

**Kamerası olmayan hareketler için potansiyel değerlendirmesi** (uygulanmadı):

| Hareket | Önerilen görünüm | Ana metrik | Potansiyel | Risk |
|---|---|---|---|---|
| Oturarak diz ekstansiyonu | yandan | diz açısı (kalça–diz–ayak bileği) | Yüksek: büyük açı değişimi (≈ 90°→170°), tek eklem | Sandalye bacakları ayak bileğini örtebilir; kamera diz hizasında olmalı |
| Düz bacak kaldırma (sırtüstü) | yandan, yerde | kalça açısı (omuz–kalça–ayak bileği); diz düz kalmalı | Yüksek: mevcut `leg_raise` tanımına benzer; diz bükülmesi form kuralı olur | Yerde yüz görünmeyebilir (ML Kit); karşı bacak örtüşmesi |
| Ayakta kalça abdüksiyonu | önden | bacak–dikey açısı; gövde yana eğilmesi kompansasyonu | Orta-yüksek: 2B önden iyi görünür | Gövde eğilmesiyle sahte açıklık; sol/sağ sırayla |
| Hammer curl | yandan | dirsek açısı | Orta: tekrar güvenilir. Kavrama tipi (nötr ↔ supine) 2B'de ayırt edilemez, yani biceps curl'den farkı ölçülemez | Dambıl bileği örtebilir |
| Destekli yarım squat | yandan | diz açısı; sığ hedef (≈ 140–150°) | Orta: squat tanımı + düşük hedef | Destek (sandalye/duvar) gövdeyi örter; sığ açıda gürültü/sinyal oranı düşük |

## 6. Doğrulama düzeyleri

`CoachValidationLevel`:

1. **synthetic.** Kod ve sentetik testler geçiyor.
2. **firstDeviceRun.** Gerçek cihazda ilk başarılı deneme (tek kişi, tek cihaz). Örnek: `neck_side_bend`, Android.
3. **multiUser.** Farklı kişiler ve cihazlarla ölçüldü.

Kurallar:
- `validated` kamera statüsü yalnız `multiUser` ile verilebilir. Test bunu denetler.
- Tek kişinin testi "doğrulandı" sayılmaz.

Ölçümler ayrı raporlanır (kayıt ve oynatma ile):
- tekrar doğruluğu (gerçek sayıya göre yanlış pozitif ve yanlış negatif)
- form ipucu isabeti (uzman gözlemiyle; elle)
- takip kapsamı (`coverage`)
- gecikme (çıkarım ms, FPS)

## 7. Mac'te derleme

**Flutter sürümü (doğrulandı, 2026-12-12):**
- `pubspec.yaml` alt sınırı Dart `^3.7.2`, yani Flutter 3.29 ve üstü. Windows'ta testler Flutter 3.29.2 ile koşuyor; bu sürüm kilit dosyasını yeniden çözer (intl 0.19).
- Repodaki `pubspec.lock` Mac'te üretildi ve Dart `>=3.8.0`, yani **Flutter 3.32 ve üstü** istiyor (intl 0.20.2, SDK ile sabitlenir).
- Mac'te bilinen başarılı iOS derlemesi Flutter **3.38** ile yapıldı (c1d1c5f). Mac'te 3.38'de kalın; sürüm yükseltmeyin.

**Derleme bayrakları:**
- `EVENLY_IOS_COACH`: iOS kamera koçu. Varsayılan artık `true`, kapatmak için `=false` verilir. Kesinlik için komutta açıkça yazılı.
- `EVENLY_DEV_TOOLS=true`: geliştirici modu, deneysel model seçimi ve landmark kaydı.
  - Bu bayrak olmadan release derlemesinde (mağaza) bu araçlar YOKTUR.
  - Sürüme 7 kez dokunma kilidi de yoktur.
  - Cihazda daha önce kaydedilmiş bir "açık" ayarı da işe yaramaz.

```bash
cd ~/<repo>/breath_flow
git fetch origin
git checkout feat/journey
git pull --ff-only origin feat/journey
flutter --version                      # 3.38.x beklenir
flutter clean
flutter pub get
cd ios && pod install --repo-update && cd ..
flutter test test/coach test/sync      # isteğe bağlı, ~1 dk
open ios/Runner.xcworkspace            # yalnız ilk kez: Signing & Capabilities → Team
flutter devices                        # iPhone kimliğini al
flutter run --release -d <iphone-id> \
  --dart-define=EVENLY_IOS_COACH=true \
  --dart-define=EVENLY_DEV_TOOLS=true
```

Notlar:
- `--release` kamera FPS ölçümleri için gereklidir; debug derleme yavaştır.
- Swift derleme hatası çıkarsa Xcode'da Runner → Product → Build ile hatanın tam metnini alın.
- Uygulama mağazaya ya da TestFlight'a yüklenmez; yalnız yerel kurulum yapılır.

## 8. iPhone test adımları

1. **Altyapı.**
   - Profil → Kamera koçu · geliştirici. Test derlemesinde doğrudan görünür.
   - Debug paneli ve kaydı aç.
   - Model: Base.
2. **Kamera açılıyor mu.**
   - Boyun yana eğme (regresyon referansı) başlat.
   - Panelde şunlara bak: FPS ≥ 15, çıkarım ms, platform `ios`, model `base`, kamera `front`.
   - Sol kulağını sola eğdiğinde panelde **left** metriği değişmeli (anatomik sol/sağ kontrolü).
3. **Neck side bend.**
   - 5 tekrar yap, seans sonunda gerçek sayıyı gir.
   - Panelde tekrar sayısı, ret nedenleri ve guard olayları not edilir.
4. **Kesinti.**
   - Seans sırasında Kontrol Merkezi'ni aç veya bir arama gelsin. "Kamera kesildi" notu görünmeli; bitince devam etmeli.
   - Uygulamayı arka plana al ve geri dön. Kamera yeniden açılmalı, tekrarlar korunmalı.
5. **Yardım kartı.**
   - Kadrajdan 15 sn çık. Üç seçenekli kart görünmeli.
   - "Kamerasız devam et" planlanan tekrarı kaydetmemeli.
6. **Model karşılaştırması.**
   - Model: Accurate. Aynı 5 tekrarı tekrarla.
   - Panelde FPS ve çıkarım farkını not et.
7. **Kayıtları paylaş.**
   - Geliştirici ekranı → kayıt → Paylaş (iOS paylaşım sayfası) → AirDrop veya Dosyalar ile Mac'e aktar.
   - Mac'te: `dart run tool/coach/replay.dart <klasör>`
8. **13 hareketlik plan.** Yukarıdakiler geçtikten sonra aynı yöntemle (kayıt + gerçek sayı) yapılır.
   - Sonuç "firstDeviceRun" olur, "validated" olmaz.
