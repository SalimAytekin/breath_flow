# Hesapsız kullanım: veri kaybı ve karışma denetimi (2026-12-23)

Kod okundu, mevcut 23 hesap testi incelendi ve şüpheli noktalar geçici bir testle denendi (test depoya eklenmedi).
Gerçek telefonda ve gerçek Firebase'de denenmedi.

**Güncelleme (aynı gün): V1–V4 düzeltildi.** Aşağıdaki "Bulunan açıklar" bölümü düzeltmeden önceki durumu anlatır.

## Düzeltme

Kod: `lib/evenly/sync/personal_prefs.dart`, `account_sync.dart`, `lib/core/storage/local_owner.dart`,
`lib/evenly/account/owner_change_guard.dart`. Testler: `test/sync/account_isolation_test.dart`,
`test/evenly/account_switch_workout_test.dart`.

- Kişiye özel yerel kayıtların **tek listesi** var. Çıkışta telefondan kalkar, sahibinin telefon içi kasasına girer ve yalnız
  o hesap geri girince döner. Kasa yedeğe ve hesaba gitmez.
- Kapsam: yarım seans, ağrı işaretleri, sağlık kontrolü sonucu, hatırlatma (kurulu bildirimler dahil), ses karışımları,
  ertelenen test, nefes görseli, koç sesi, görülen tanıtımlar, eski AI Fitness kayıtları.
- Yarım seansın sahibi kaydın içinde yazılı; başkasına gösterilmez. Antrenman açıkken hesap değişirse kalınan yer sahibine
  yazılır, ekran kapanır, sonraki kişinin geçmişine hiçbir şey girmez.
- Ağrı işaretlerine yeni bir süre konmadı: plandaki 14 günlük etki ve 600 kayıtlık sınır aynı.

| Senaryo | Sonuç (otomatik test) |
|---|---|
| A → çıkış → B | B temiz başlar; A'nın hiçbir kaydı görünmez |
| A → çıkış → tekrar A | Ağrı işaretleri, sağlık sonucu ve bütün ayarlar döner; kayıt çoğalmaz |
| Misafir → yeni hesap | Hepsi bu kişinin sayılır ve hesabında sürer; ağrı işaretleri ve sağlık sonucu hesaba gitmez |
| Misafir → mevcut hesap | Önce antrenmanlar, sonra **ayrıca** ölçüler ve ağrı işaretleri sorulur. Sağlık kontrolü sonucu hiçbir durumda geçmez |
| Kapatıp açma | Her şey yerinde |
| Çevrimdışı | İnternetsiz çıkışta da saklanır; girişte hesap doğrulanınca döner |
| Yarım antrenmanda hesap değişimi | Seans A'da kalır, B'nin geçmişi boş |
| Hesap silme | Kasada, ayarlarda ve sahipsiz kayıtlarda iz kalmaz; başka hesabın bekleyen kaydına dokunulmaz |

## Veri kaybına yol açabilecek geçiş kararları

| # | Karar | Kaybolan | Neden |
|---|---|---|---|
| G1 | Güncellemeden önce yarım kalmış seans silinir | O gün "Devam et" çıkmaz; yapılan bölüm geçmişte durur | Kimin olduğu bilinmiyor |
| G2 | Eski test ertelemesi silinir | Test yeniden önerilir | Aynı |
| G3 | Eski karışım, hatırlatma, nefes görseli ve koç sesi çalışmaya devam eder, ama **ilk hesap değişiminde kenara kaldırılır**; aynı kişi dönse de geri gelmez. Değiştirilen ya da yeni eklenen kayıt sahibine yazılır | Eski karışımlar ve hatırlatma | Kimin olduğu bilinmiyor; telefonda `unowned_v1` dosyasında durur, kimseye gösterilmez |
| G4 | Misafir mevcut hesaba girince yarım seansı, test ertelemesi ve sağlık sonucu geçmez | Yarım seansın devamı | Misafirin planına bağlı; hesabın planını ilerletmemeli |
| G5 | Ölçü ve ağrı sorusuna "Hayır" | Misafirin ölçüleri ve ağrı işaretleri | Düğmede "bu telefondan sil" yazıyor |
| G6 | Telefonda en çok 3 hesabın kasası durur | Dördüncü hesapta en eski hesabın ağrı işaretleri ve ayarları (hesaba gitmemiş kayıtlar düşmez) | Mevcut sınır; başkalarının sağlık verisi sınırsız birikmesin |
| G7 | Hesap silinince sahipsiz kayıtlar da silinir | G3'te kenara kaldırılanlar | Silinen kişiye ait olabilir |

Güncellemeden **önce** başka birinin geçmişine yazılmış bir seans varsa sonradan ayırt edilemez.

**Kararın gerekenler:** kasa sınırı 3 mü kalsın; kasadaki sağlık verisi bir süre sonra (ör. 90 gün) silinsin mi? Bugün süre yok.

## Dördüncü hesap: sessiz kaybı önleme seçenekleri

**Karar: yalnız D2 uygulandı; D4 uygulanmadı.** Sınır 3 olarak duruyor.
- Sınır nedeniyle düşmeyenler: hesaba gitmemiş uyku, günlük, antrenman ve plan kayıtları; hesapta saklama izni olmadığı için
  yalnız telefonda duran ölçüler. Kasadan yalnız sahibi dönünce ya da hesabını silince çıkar.
- Dördüncü hesapta en eski hesapta hâlâ sessizce düşenler: ağrı işaretleri, sağlık sonucu, yarım seans ve kişisel ayarlar
  (hatırlatma, ses karışımları, koç sesi, nefes görseli).
- Sonucu: bir daha dönmeyen kişinin bekleyen kaydı telefonda süresiz durur.

| Seçenek | Artısı | Eksisi |
|---|---|---|
| D1. Çıkışta uyar: "Bu telefonda en eski hesabın kayıtları silinecek" | Sessiz kayıp biter; küçük iş | Uyarıyı gören kişi, kaydı silinecek kişi değildir |
| D2. Hesaba gitmemiş kayıtları sınıra sayma; yalnız ayarlar ve ağrı işaretleri düşsün | Yeri doldurulamayan kayıt kaybolmaz | Telefonda bekleyen kayıt birikebilir |
| D3. Sınırı kaldır | Kayıp yok | Başkalarının sağlık verisi süresiz birikir |
| D4. Dördüncü hesabın kasası hiç yazılmasın, çıkan kişiye söylensin | Uyarıyı doğru kişi görür | Çıkan kişi ağrı işaretlerini kaybeder |

## Güncelleme geçişindeki silmeler (değerlendirme)

Bunlar önceki turda eklendi, henüz yayında değil. Bu turda yeni silme eklenmedi; ölçülerin taşınması önce yazar, yazım
başarılıysa eski yerini boşaltır.

| Silinen | Gerçek kayıp | Silmeden yapılabilir mi? | Öneri |
|---|---|---|---|
| Sahibi belirsiz yarım seans (G1) | Yalnız o günkü "Devam et"; ertesi gün zaten geçersiz | Evet, sahipsizler dosyasına kaldırılabilir | Silmek yerine kaldır; gösterilmesin |
| Sahibi belirsiz test ertelemesi (G2) | Yok sayılır; test yeniden önerilir | Evet | Aynı |
| `weekly_activities_backup` | Asıl liste bozulursa yedek kopya | Yalnız hesap değişiminde silinir | Böyle kalabilir |
| Sahipsizler dosyasının 5 kayıt sınırı | Altıncıda en eskisi düşer | Evet | Sınır büyütülebilir; dosya küçük |

## Bu incelemede bulunan başka noktalar

| # | Bulgu | Önem |
|---|---|---|
| Y1 | ~~Kilo, boy, doğum yılı ve cinsiyet telefon yedeğine girebilir~~ **Düzeltildi.** Yedeğe girmeyen depoya taşındı; ilk açılışta kayıpsız geçer. Hesapta saklama izni aynı kaldı. Sonucu: izin vermeyen kişi yeni telefona geçince ölçülerini yeniden girer | Kapandı |
| Y2 | ~~İnternetsiz yazılan uyku ve günlük çıkışta kaybolabilir~~ **Düzeltildi.** Hesaba ulaştığı sunucudan doğrulanmayan kayıt ve silmeler çıkışta sahibinin kasasına girer, dönünce en yeni kayıt kalacak şekilde birleşir | Kapandı |
| Y3 | Tanıtım Premium teklifinin "gösterildi" bilgisi telefon başına; ikinci kişi teklifi görmeyebilir. Premium kuralı olduğu için dokunulmadı | Düşük |
| Y4 | Hesapsız antrenman hakkı ve ilk antrenman ölçümü telefon başına; bilerek böyle | Bilgi |
| Y5 | Uyku ve günlük kayıtlarının kendisi telefonun ayar dosyasında; Android ve iOS yedeğine girebilir | Orta; karar gerekli |
| Y6 | Favoriler ve eski tercihler de internetsiz değiştirilip hemen çıkılırsa aynı riski taşır | Düşük |

Bu sırada dört açık daha kapatıldı: internetsizken bitmeyen hesap yazması çıkış temizliğini bekletebiliyor, önceki kişinin
verisi ekranda kalabiliyordu; artık bekleme sınırlı ve temizlik bitene kadar açılış ekranı görünür. Oturumun süresi uygulama
kapalıyken dolduysa temizlik hiç çalışmayabiliyordu; artık çalışır. Yarım seanstaki ağrı bilgisi telefon yedeğine giren dosyadaydı, ayrıldı; önceki kişinin
haftalık etkinlik yedeği (`weekly_activities_backup`) sonraki kişiye geri yüklenebiliyordu, artık siliniyor.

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

## Kalan
V5 (karar G6) ve V6.
