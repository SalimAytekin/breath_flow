# Hesapsız kullanım: veri kaybı ve karışma denetimi (2026-12-23)

Kod okundu, mevcut 23 hesap testi incelendi ve şüpheli noktalar geçici bir testle denendi (test depoya eklenmedi).
Gerçek telefonda ve gerçek Firebase'de denenmedi. **Kod değiştirilmedi.**

## Sonuç
Ana kayıtlar (plan, antrenman geçmişi, kilo, sağlık sonucu, kamera geçmişi, uyku, günlük, favoriler) karışmıyor.
Ama hesap değişince temizlenmeyen birkaç yan kayıt var. **Biri gerçekten iki kişinin verisini karıştırabilir (V1).**

| Durum | Ana kayıtlar | Dayanak |
|---|---|---|
| Hesapsız kullanırken uygulamayı kapatıp açmak | Korunur | test "uygulamayı kapatıp açmak…" |
| Hesap açarken bağlantı kopması, uygulamanın kapanması | Kaybolmaz, iki kez yazılmaz | test "hesap açılırken bağlantı koparsa…" |
| Hesapsız başlayıp yeni hesap açmak | Hepsi hesaba geçer; sağlık sonucu telefonda kalır | test "yeni hesap…" |
| Hesapsız başlayıp eski hesaba girmek | Önce sorulur; "Evet" ekler, "Hayır" telefondakini siler, hesaptaki değişmez | testler "Evet", "Hayır" |
| Yalnız tanışmayı doldurup eski hesaba girmek | Sorulmaz, eski plan geçerli; yeni cevaplar bırakılır | test "eski kullanıcının planı ezilmez" |
| Aynı telefonda başka hesap | Ana kayıtlar karışmaz; ilk kişi dönünce geri alır | test "başka kişi aynı telefonda" |
| Hesaba ulaşılamaması | Hiçbir şey silinmez, "tekrar dene" | test "hesaba ulaşılamazsa…" |

## Bulunan açıklar

### V1. Yarım kalan seans diğer kullanıcıya geçiyor: karışma, yüksek
A kişisi seansı yarıda bırakıp çıkış yapar. **Aynı gün** B girer ya da hesapsız başlarsa Bugün ekranında A'nın yarım seansı
"Devam et" olarak görünür. İçinde hareketler, yapılan tekrarlar ve ağrı bildirilen hareketler var. B bitirirse seans B'nin
geçmişine yazılır. Kişisel yolculuk seansıysa B'nin planı da bir seans ilerler.
- Neden: `evenly_resume_v1` (`ResumeStore`) çıkışta temizlenen kayıtlar arasında değil. Bellekteki kopya da kalıyor.
- Deneme: çıkış ve B girişinden sonra kayıt yerinde duruyor.
- Çözüm: hesap temizliğine bir satır (`ResumeStore.instance.clear`) ve test. Klinik kurala dokunmaz.

### V2. Ağrı işaretleri aynı hesaba dönünce kayboluyor: veri kaybı, orta
A çıkıp yeniden girince antrenman geçmişi geliyor, ama hareketlerdeki ağrı işaretleri gelmiyor (denemede 1 → 0). Sağlık
sonucu da silinir; o yeniden sorulduğu için güvenli. Ağrı işareti silinince plan, ağrı veren hareketi yeniden önerebilir.
- Neden: ağrı işareti hassas olduğu için hesaba gitmiyor; telefondaki hesap kasasına da konmuyor.
- Çözüm seçeneği: kilo gibi, yalnız telefondaki kasada saklamak. Sağlık verisi olduğundan karar senin.

### V3. Hatırlatmalar önceki kullanıcıdan kalıyor: düşük
A'nın kurduğu antrenman bildirimleri çıkıştan sonra da gelir; B'nin planına göre güncellenmez (`evenly_journey_reminder_v1`).

### V4. Küçük artıklar: düşük
- Kayıtlı ses karışımları B'ye görünür (`evenly_saved_mixes_v1`).
- A'nın ertelediği kontrol testi, aynı haftadaki B'ye de ertelenmiş görünür (`evenly_checkpoint_postponed_v1`).
- Eski AI Fitness kayıtları da silinmez; bugün hiçbir ekran göstermiyor (`fitness_progress_v1`).

### V5. Rıza verilmemiş ölçüler dördüncü hesapta düşüyor: düşük
Hesapta saklama rızası yoksa kilo ve boy yalnız telefondaki kasada durur. Kasa son 3 hesabı tutar. Beş hesap denendi; ilk
hesabın planı geri geldi, kilosu gelmedi.

### V6. Bilinen sınırlar
- Hesapsız kullanıcının verisi yalnız telefonda. Uygulama silinirse ya da telefon değişirse geri gelmez.
- Hesapsız hak cihaz başına sayılır; uygulama verisi silinirse yeniden başlar.
- `UserPreferencesProvider.resetAllData()` cihazdaki **her şeyi** siler. Hiçbir yerden çağrılmıyor, ama bağlanırsa riskli; kaldırılmalı.

## Önerilen sıra
V1 yayından önce. V3 ve V4 aynı küçük değişiklikte. V2 için karar gerekli. V5 beklemeye uygun.
