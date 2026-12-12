# Premium stratejisi — uygulama raporu (2026-12-13)

Dal: `feat/journey`. Yerel commit'ler: `f5ec22b`, `dc135ca`, `1e2e243` (+ bu rapor). **Hiçbir şey push edilmedi, deploy edilmedi, Play Console'da hiçbir ayar değiştirilmedi.**

## Özet: ne nerede duruyor?

| | Durum |
|---|---|
| 1. Kodlandı ve otomatik test edildi | Yolculuk 2 seans, kamera hakkı, özel seans, kalori, tanıtım paywall'ı, Play teklif seçimi, çevrimdışı tolerans, Analytics olayları, hesap ayrımı, sunucu karar mantığı, önerilen kurallar |
| 2. Cihazda elle test gerekiyor | Kamera hakkının gerçek kamera ile düşmesi, kilitli ekranların görünümü, paywall akışı, çevrimdışı açılış |
| 3. Play Console ayarı gerekiyor | Yeni fiyatlar, yıllık 7 günlük deneme teklifi, lisans test kullanıcıları, RTDN konusu, servis hesabı izni |
| 4. Firebase deploy gerekiyor | `verifyPlayPurchase`, `premiumStatus`, `claimCoachSession`, `playRtdn`, önerilen Firestore kuralları |
| 5. Henüz doğrulanamaz | Gerçek Play satın almaları ve RTDN; App Check istemcisi; sunucunun gerçek ortamda çalışması |

**Ödeme entegrasyonu, gerçek Google Play test satın almaları yapılmadan doğrulanmış sayılmaz.**

## Testler

- Flutter: **952 test geçti** (eski 907 − 2 + 47 yeni). `flutter analyze`: yeni uyarı yok (eski, ilgisiz uyarılar duruyor).
  - Kaldırılan 2 test: `test/sync/evenly_backup_test.dart` içindeki `coachTrials` testleri. Push edilmemiş `b877e67` commit'inde eklenmişlerdi ve "iki sayacın büyüğünü al" kuralını test ediyorlardı. Yeni kural bu yaklaşımı bilerek reddediyor (oturum kimliğiyle birleşim).
  - Yeni testler: `test/evenly/free_tier_test.dart` (23), `test/billing/billing_test.dart` (17), `test/evenly/free_tier_widgets_test.dart` (7).
- Sunucu: mantık **15/15**, Firestore kuralları **12/12** (yerel emülatör, `demo-` projesi).
- Derlemeler: `build/app/outputs/flutter-apk/app-debug.apk` ✓ · `build/app/outputs/bundle/release/app-release.aab` ✓. Bilinen uyarı: "failed to strip debug symbols" (cmdline-tools eksik; AAB üretildi).

İstenen senaryolar ve karşılayan testler:

| Senaryo | Test |
|---|---|
| Yeniden kurulum | free_tier: yedekten haklar ve seçili özel seans geri gelir |
| Aynı hesap iki cihaz | free_tier: kamera defteri birleşir, iki cihazda harcanan iki seans sayılır |
| Aynı cihazda iki hesap | free_tier (hesap değişimi) + billing (çevrimdışı hak başka uid'e geçmez) |
| Kamera aç/kapa, kalibrasyon hatası | free_tier: hak yalnız takip başlayınca, oturum başına bir kez |
| Yarım seans | free_tier + widget: yolculuk ve kalori sayımına girmez |
| Ücretsiz hak dolumu | free_tier + sunucu: 7 gün, birikmez, saat geri alma etkisiz |
| Yolculuk sıfırlama | free_tier: hak yenilenmez |
| Premium bitişi | free_tier + widget: özel seanslar silinmez, biri etkin |
| Deneme iptali / ödeme reddi / bekleyen ödeme | billing |
| Geri yükleme | billing (doğrulama kaydı) + elle test |
| Çevrimdışı | billing: 7 gün sınırı, bilinen bitiş, saat geri alma |
| İade ve yenileme | sunucu: RTDN → olay türleri, iade = refunded |
| Hesaplar arası karışma | billing + sunucu (token başka hesaba bağlıysa ret) |
| Eski veri taşıma | free_tier: eski 5 hareket sayacı, eski premium boolean, kural öncesi kalori kayıtları |

## Değişiklikler, bölüm bölüm

### 1. Yolculuk
- Ücretsiz olan, ilk **2 tamamlanmış** yolculuk seansı. Bütün yolculuklar birlikte sayılır, bu yüzden sıfırlamak ya da yeniden kurmak hakkı yenilemez.
- Yarım kalan ya da güvenlik nedeniyle durdurulan seans sayılmaz. Yeni `SessionRecord.full` alanı bunu tutar. Eski kayıtların hepsi tam sayılır.
- Ön izleme her zaman açık. Kilit "Başla" düğmesinde: ücretsiz hak bitince düğme "Premium ile devam et" olur ve hareket listesi görünmeye devam eder.
- V2 motoru basamakları gerçekten değiştirdiyse ön izlemede bir özet kartı ve hareket başına "bir basamak arttı/azaldı" notu çıkar. Değişiklik yoksa hiçbir şey gösterilmez.

### 2. Programlar (değiştirilmedi, inceleme)
- Verideki gerçek dağılım: **7 ücretsiz program** (6 kısa tek seans + `upright_easy` planı) ve **17 premium program**. Sizin tarifinizdeki "6 tamamen ücretsiz, 18 premium" sayısıyla birebir uyuşmuyor. `upright_easy` ücretsiz bırakılmış; değiştirmedim.
- Premium programların ilk seansı ücretsiz.
- **Tek seanslık premium program (`hip_opener`):** ilk ve tek seansı bir kez ücretsiz. Tamamlandıktan sonra tekrar oynatmak Premium ister.
- **Tekrar oynatma:** premium bir programın ilk seansı tamamlanınca, ücretsiz kullanıcı o seansı tekrar oynayamaz.
- "Tamamlanmış" sayımı, en az 45 saniye süren her kaydı içerir; yarım kalan seanslar da buna dahil. Yolculuktaki "tam seans" kuralı burada **uygulanmadı**, istenirse kolayca eklenir.

### 3. AI kamera koçu
- 5 hareketlik sistem kaldırıldı.
- Ücretsiz kullanıcı: ilk **2 kamera seansı**, sonra son ücretsiz seanstan **7 gün** sonra 1 seans. Bekleyen haklar birikmez. Premium sınırsız ve ücretsiz hak harcamaz.
- Hak **seans başına** düşer ve yalnızca kamera kişiyi takip etmeye başladığında harcanır. İzin reddi, kalibrasyon, algılama hatası ya da kameranın açılamaması hak harcamaz. Aynı seansta kamerayı açıp kapamak da bir kez sayılır.
- Kamera seans ortasında kapanmaz. Hak yoksa seans kamerasız başlar ve bir sonraki ücretsiz zaman gösterilir. Seans sırasında paywall açılmaz.
- Kalan hak ve sonraki ücretsiz tarih şu yerlerde görünür: Bugün sekmesi, Koç sekmesi ve ön izlemedeki "Başla" düğmesinin altı.
- Defter hesaba yedeklenir. İki cihazın defterleri oturum kimliğine göre birleşir; "iki sayacın büyüğü" kullanılmaz. Sunucu açıldığında kayıtlar sunucu saatiyle tutulur ve sunucu kaydı önceliklidir.
- **Taşıma:** eski 5 hareket sayacı taşınmadı. Bu yüzden herkes, eski kullanıcılar dahil, 2 ücretsiz seansla başlar. Bu mevcut kullanıcılar lehine bir karar.
- **Not:** Koç sekmesinden yapılan tek hareketlik kamera denemesi de 1 seans sayılır.

### 4. Özel seans
- Ücretsiz kullanıcı 1 kayıtlı seans tutabilir ve onu sınırsız oynatıp düzenleyebilir. Silerse yenisini oluşturabilir. Premium sınırsız.
- Premium bitince hiçbir seans silinmez. Varsayılan olarak en son düzenlenen seans ücretsiz etkin seans olur. Kullanıcı başka bir seansı etkin seçebilir; diğerleri kilitli görünür ama silinebilir. Yeniden abone olunca hepsi açılır.
- **Benim kararım:** etkin seans haftada bir değiştirilebilir. Amaç, sık değiştirerek sınırsız kullanımı önlemek. İsterseniz kaldırılabilir.

### 5. Nefes, sesler, uyku, günlük
- Değiştirilmedi.

### 6. Kalori ve gelişim
- Hesaplama yöntemi (değişmedi): MET × dinlenme enerjisi. Dinlenme enerjisi, boy, kilo, yaş ve cinsiyet biliniyorsa Harris–Benedict (revize) formülüyle, bilinmiyorsa ACSM yöntemiyle hesaplanır. MET değerleri Compendium'dan alınır. Tahmin payı ±%20–30'dur ve değerler her zaman "~ / yaklaşık" diye gösterilir. Gerekli veri yoksa değer üretilmez.
- İlk **3 tamamlanmış** seansın kalorisi ücretsiz. Bir kez gösterilen değer bir daha kilitlenmez (`kcalOpen`). Bu kural öncesindeki kayıtlar ve nefes seansları her zaman açık kalır.
- Haftalık kalori özeti Premium.
- **A/B testi:** `FreeTier.kcalBasicFree` (derleme bayrağı `EVENLY_FREE_KCAL`, çalışma anında da değiştirilebilir).
- **Var olan analizler:** seans, dakika ve seri istatistikleri; haftalık kalori; yolculuk ilerlemesi; kazanım zaman çizelgesi; rozetler; kilo grafiği; kontrol testi grafiği; aylık takvim; geçmiş.
- **Olmayan analizler:** aylık kalori analizi ve kalori trendi. Paywall'da bunlar vaat edilmiyor; madde metni "tüm seansların tahmini kalorisi ve haftalık kalori özeti" diyor.

### 7. Paywall
- Tanıtım paywall'ı bir kez açılır: kişisel planın ön izlemesinden başlatmadan çıkınca ya da bir sonraki açılışta. İlk seansın sonunda otomatik tam ekran paywall yok.
- "Ücretsiz devam et" ve kapatma düğmesi her zaman görünür.
- Kilitli bir özellikten gelindiğinde o özellik listenin başına geçer ve vurgulanır.
- Özellik sırası istediğiniz gibi. TR ve EN metinleri yazıldı; DE ve ES dosyalarında şimdilik İngilizce metin var.

### 8. Planlar
- Ürün kimlikleri değişmedi. Kodda fiyat yok; fiyatlar Play'den okunuyor.
- Yıllık plan varsayılan seçili; yıllık toplam ve aylık karşılığı görünüyor.
- Deneme yalnızca yıllık planda ve Play uygun bir teklif döndürürse sunuluyor: teklifin offerId'si var ve ilk fiyat aşaması 0. Satın alma gerçek offerToken ile yapılıyor. Taban plan, offerId'si olmayan teklif. Aylık plan doğrudan satın alma.
- Fiyatlar yüklenemezse satın alma düğmesi kapanır ve "Yeniden dene" gösterilir.

### 9. Sunucu doğrulaması
- Ayrıntılar `docs/release/PREMIUM_SERVER_SETUP.md` dosyasında. Kod hazır, deploy edilmedi; uygulamada `EVENLY_SERVER_VERIFY` bayrağı kapalı.
- Satın alma `obfuscatedAccountId` ile hesaba bağlanıyor.
- Aynı token iki hesapta kullanılamaz.
- RTDN tekrarlarına karşı koruma var.
- İstemci kendi premium durumunu yazamaz (önerilen kurallar).

### 10. Çevrimdışı
- Uygulama tek bir boolean'a güvenmiyor. Cihazda bir anlık görüntü (`EntitlementSnapshot`) tutuluyor: hesap, son doğrulama zamanı ve biliniyorsa bitiş tarihi.
- Çevrimdışı tolerans en fazla 7 gün ve bilinen bitiş tarihini asla aşmaz. Saat geri alınırsa tolerans geçersiz olur.
- Hesap değişince önceki hesabın erişimi geçmez.
- Cihazda artık uydurma bir 30/365 günlük bitiş tarihi yazılmıyor.
- Aktif seans kesilmez: premium kontrolü yalnızca seans başlarken yapılır.

### 11. Analytics
- Olaylar: `paywall_viewed`, `paywall_dismissed`, `purchase_started`, `purchase_cancelled`, `purchase_failed`, `purchase_pending`, `trial_started`, `subscription_started` ve cihazdan `trial_expired` / `subscription_expired`.
- Sunucuya bağlı olaylar: `trial_converted`, `subscription_renewed`, `subscription_cancelled`, `subscription_refunded`. Bunlar sunucu açıldığında `billing_events` üzerinden bir kez gönderilir.
- Deneme satış sayılmaz. Aynı satın alma bir kez kaydedilir. İlk paywall kaynağı (`first_source`) korunur.
- Gönderilen parametreler yalnızca `source`, `first_source`, `plan`, `trial`, `code`, `product_id`. Token, uid, sağlık ya da kamera verisi gönderilmez.

## Sizin yapmanız gerekenler (Console)

**Play Console**
1. Fiyatlar: `premium_monthly` için 149,99 TL / 9,99 USD / 9,99 EUR; `premium_yearly` için 999,99 TL / 59,99 USD / 59,99 EUR.
2. `premium_yearly` için bir teklif ekleyin: 7 günlük ücretsiz deneme, yalnızca yeni müşterilere. Aylık plana deneme eklemeyin.
3. Lisans test kullanıcılarını ekleyin.
4. Yeni AAB'yi dahili test kanalına yükleyin.
5. Test satın almalarını deneyin: deneme, aylık, iptal, reddedilen kart, bekleyen ödeme, geri yükleme, iade.
6. (Sunucu açılacaksa) RTDN konusu `projects/breathe-flow-app/topics/play-rtdn` ve servis hesabına Play izinleri.

**Firebase / Google Cloud** (yalnızca sunucu doğrulamasını açmaya karar verirseniz)
1. Play Developer API'yi etkinleştirin.
2. Pub/Sub'da `play-rtdn` konusunu oluşturun ve Publisher rolünü verin.
3. App Check'i etkinleştirin. Uygulama tarafındaki App Check henüz eklenmedi; bunun için ayrı iş gerekir.
4. `firebase.json`'a `functions` bölümünü ekleyin.
5. Önerilen kuralları gözden geçirip yayınlayın.
6. Fonksiyonları deploy edin: `firebase deploy --only functions --project breathe-flow-app`.
7. Uygulamayı `--dart-define=EVENLY_SERVER_VERIFY=true` ile derleyin.

## Cihazda elle denenecekler
- İki kamera seansı yapın; üçüncüde "sonraki ücretsiz: tarih" görünmeli ve seans kamerasız başlamalı.
- Kamera iznini reddedin ve kalibrasyonda çıkın; bunlar hak harcamamalı.
- Yolculukta 2 seansı bitirin; 3. seansın ön izlemesi açık olmalı, "Başla" düğmesi kilitli olmalı.
- Yarıda bırakılan bir seans sayılmamalı.
- Kişisel planın ön izlemesinden geri çıkın; tanıtım paywall'ı bir kez açılmalı.
- Paywall'da fiyatlar görünmeli, yıllık plan seçili olmalı ve deneme yalnızca uygunsa görünmeli.
- İnterneti kapatıp açın; 7 günü aşmayan bir durumda premium sürmeli.
- Hesap değiştirin; önceki hesabın premium'u ve hakları yeni hesaba geçmemeli.
