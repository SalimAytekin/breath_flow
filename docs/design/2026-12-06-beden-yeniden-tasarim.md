# Beden Bölümü: Sıfırdan Yeniden Tasarım Planı – 6 Aralık 2026

**Durum:** Öneri. Bölüm 13'teki kararlar verilmeden uygulamaya başlanmaz.
**Ekran taslakları:** [Evenly – Beden yeniden tasarım taslakları](https://claude.ai/artifact/Q4MSWbo9NKKr1YRU1PRT66) (6 ekran; ekranlar arası bağlantılar çalışıyor, oynatıcıdaki duraklatma ve seans sonundaki seçim de tıklanabiliyor).
**Dayandığı belgeler:** [Ürün kararları](../decisions/2026-12-06-urun-kararlari.md), [başlangıç değerlendirmesi](../analysis/2026-12-05-baslangic-degerlendirmesi.md).

Bu plan, mevcut Beden kodunu bir başlangıç noktası olarak değil, yalnızca **ne yapılmaması gerektiğini gösteren bir örnek** olarak ele alır. Korunanlar (bölüm 11) bilinçli seçildi; geri kalan her şey yeniden yazılır. Beden bölümü hiç yayınlanmadığı için kullanıcı verisi taşıma sorunu yok.

---

## 0. Beş maddede plan

1. **Uygulama bir soruyla açılır: "Bugün ne yapacağım?"** Ana ekranda tek bir seans var, tek dokunuşla başlıyor. Gerisi ikinci planda.
2. **Her seans nefesle başlar ve nefesle biter.** Isınma ve soğuma bölümleri Zihin'in nefes içeriğini kullanır. "Hareket + nefes" vaadi burada somutlaşır.
3. **Programlar gerçek planlara dönüşür.** "4 hafta" etiketi yerine haftadan haftaya ilerleyen seanslar ve kullanıcının "Nasıl geçti?" cevabına göre ayarlanan yoğunluk.
4. **Her hareket kendini anlatır.** Kısa döngü video, adım adım talimat, "nerede hissetmelisin", sık hatalar, kolay ve zor versiyon, fizyoterapist notu. "Fizyoterapist tasarımı" iddiası ekranda görünür hâle gelir.
5. **Kamera bir katmandır, ürünün kendisi değil.** Ürün kamerasız eksiksiz çalışır. Kamera, doğruluk eşiğini geçen hareketlerde "kamerayla say" seçeneği olarak eklenir.

---

## 1. Neden baştan?

| Sorun | Bugünkü durum | Etkisi |
|---|---|---|
| Ne yapacağı belli değil | Ana sayfada 7 bölüm var: hero, filtre çipleri, öneri satırı, aktif program, kamera afişi, haftalık sayaçlar. | Yeni kullanıcı nereden başlayacağını bilmiyor. |
| Programlar vitrin | 15 program, her biri sabit 6–8 hareketlik tek bir liste. "4 hafta" yazıyor ama 1. hafta ile 4. hafta aynı. | İlerleme hissi yok, geri dönme sebebi yok. |
| Talimat yok | 47 hareketin hiçbirinde adım adım talimat ya da görsel yok; ikonlar emoji. | Yeni başlayan, hareketi yanlış ya da hiç yapamıyor. Güvenlik ve güven sorunu. |
| Elle tekrar sayma | Oynatıcı her tekrarda ekrana dokunmayı istiyor. | Telefon yerdeyken ya da 2 m uzaktayken kullanılamıyor. |
| Isınma ve soğuma yok | Seans doğrudan ana harekete giriyor. | Hem güvenlik hem de "nefes" vaadi eksik. |
| Kategoriler dar ve vaat odaklı | Yağ yakımı / Kas / Postür. | 50+ ve "güvenli başlangıç" kitlesine yer yok. "Yağ yakımı" bir sonuç vaadi. |
| Dil karışık | Ekranların bir kısmı İngilizce, içerik Türkçe, hareket adları İngilizce. Metinler koda gömülü. | Profesyonellik algısı düşüyor; dört dil desteği Beden'de çalışmıyor. |
| İki ayrı uygulama hissi | Zihin ve Beden ayrı ana ekran, ayrı katalog, ayrı renk sistemi. | Evenly'nin "hareket + nefes" mesajıyla çelişiyor. |
| Büyük yazıda bozulma | Yazı ölçeği 1.3'te taşmalar var. | 50+ kitle için doğrudan engel. |

---

## 2. Kime, hangi iş için?

### Üç kullanıcı

| | Masa başı çalışan | Fitness'a başlayan | Güvenli başlamak isteyen / 50+ |
|---|---|---|---|
| Kim | 25–45, günün çoğu bilgisayar başında | 20–40, evde ekipmansız çalışmak istiyor | 45+, uzun ara vermiş ya da ilk kez başlıyor |
| İstediği | Boyun-omuz tutukluğunu azaltmak, gün içinde kısa mola | Daha güçlü ve daha kondisyonlu olmak | Günlük işlerde rahat hareket, denge, kendine güven |
| Korkusu | Zaman ayıramamak | Sıkılmak, ilerlemeyi görememek | Kendini incitmek, yanlış yapmak |
| Tipik süre | 3–10 dk | 15–25 dk | 10–15 dk |
| İlk plan | Dik ve Rahat | Güçlenmeye Başla | Denge ve Günlük Güç |

### Uygulamanın yapması gereken dört iş

1. **"Bugün ne yapacağımı söyle."** Düşünmeden başlayabilmeliyim.
2. **"Doğru yaptığımdan emin olayım."** Hareketi görmeli, ne hissetmem gerektiğini bilmeliyim.
3. **"İlerlediğimi göreyim."** Geçen haftadan farklı bir şey yaptığımı bilmeliyim.
4. **"Kendimi incitmeyeyim."** Hassas bölgem için uyarlanmış seçenek olmalı, zorlanınca hafifletebilmeliyim.

---

## 3. Tasarım ilkeleri

1. **Bir ekran, bir karar.** Her ekranda tek bir ana eylem olur; ikincil eylemler görsel olarak geri planda kalır.
2. **Önce sonra değil, önce yap.** İlk seans kayıt, ödeme ya da uzun bir anket olmadan en fazla 2 dakikada başlar.
3. **Eller serbest.** Oynatıcı yerdeki telefondan 2 metre uzaktan okunur, sesle yönlendirir, dokunmadan ilerler.
4. **Dürüst dil.** İddialar politikası her metin için geçerli. Vaat değil, ne yapılacağı anlatılır ("boyun ve omuz hareketliliği", "ağrıyı azaltır" değil).
5. **Uyarla, dışlama.** Hassasiyet seçilince hareket listeden silinmez, uyarlanmış versiyonu gelir ve bu açıkça söylenir ("1 hareket uyarlandı").
6. **Büyük yazıya dayanıklı.** Her ekran 1.5 yazı ölçeğinde ve 360 dp genişlikte taşmadan çalışır.
7. **Tek marka.** Beden ve nefes aynı renk ve yazı sistemini kullanır; hareket adaçayı yeşili, nefes amber ile ayrılır.

---

## 4. Bilgi mimarisi

### Önerilen yapı

Alt menüde dört sekme:

| Sekme | İçerik |
|---|---|
| **Bugün** | Haftanın 7 günü (yapılan günler işaretli), bugünün seansı, kısa molalar (3–5 dk, nefes molası dahil), aktif planın ilerlemesi |
| **Keşfet** | Planlar (hedefe göre), tek seanslar, hareket kütüphanesi (bölge ve türe göre filtre, arama), **Nefes ve Sesler** (Zihin'in mevcut içeriği) |
| **İlerleme** | Haftalık hedef, takvim, seans geçmişi, plan ilerlemesi, toplam dakika. Kalori yok, kilo yok. |
| **Profil** | Mevcut profil + hedef, hassasiyetler, gün ve saat tercihleri, sesli rehber ayarları |

### Zihin / Beden geçişi

Önerim: **geçiş düğmesi kalkar.** Uygulama "Bugün" ile açılır. Nefes egzersizleri ve sesler Keşfet altında ve seansların içinde yaşar. Uyku, rüya ve mood ekranları (dondurulmuş) Keşfet > Nefes ve Sesler altında erişilebilir kalır.

Bu değişiklik Zihin tarafına da dokunduğu için ayrı bir aşamada (Faz 5) yapılır ve senin kararına bağlıdır (bölüm 13). O zamana kadar yeni Beden, mevcut geçişin "Beden" tarafında yaşar.

---

## 5. Ana akışlar

Taslaklardaki ekran numaraları parantez içinde.

### 5.1 İlk açılış (onboarding) – en fazla 6 adım, ~60 saniye

1. **Hedef** (birden fazla seçilebilir): Daha iyi duruş · Güçlenmek · Kondisyon ve enerji · Esneklik · Denge ve günlük güç.
2. **Şu anki hareket düzeyi**, davranışla sorulur: "Haftada kaç gün hareket ediyorsun?" (Hiç · 1–2 · 3+). "Başlangıç/orta/ileri" gibi kişinin kendini sınıflaması istenmez.
3. **Hassasiyetler** (birden fazla): Diz · Bel · Boyun-omuz · El bileği · Yere inip kalkmak zor · Yok.
4. **Sağlık ön soruları** (PAR-Q benzeri, 3–4 evet/hayır): Doktorun fiziksel aktiviteni kısıtladı mı? Egzersizde göğüs ağrısı ya da baş dönmesi yaşıyor musun? Yakın zamanda ameliyat ya da yaralanma? Bir "evet" varsa yalnızca bir sağlık profesyoneline danışma önerisi gösterilir; **plan bu cevaplara göre değiştirilmez** (bkz. bölüm 13, karar 6).
5. **Süre ve günler:** 5 / 10 / 15 / 20 dk; haftanın günleri ve saat. Bildirim izni burada, bağlamıyla istenir.
6. **Planın hazır (6):** Önerilen plan, haftalık yapısı, verilen cevapların özeti ve "tıbbi cihaz değildir" uyarısı. "İlk seansa başla" ya da "Başka bir plan seç".

Hesap açmak istenmez. Hesap, yalnızca yedekleme ya da satın alma sırasında gerekirse istenir.

### 5.2 Günlük seans

**Bugün (1) → Seans önizleme (2) → Oynatıcı (3) → Seans sonu (4)**

- **Bugün:** Tek kart: seansın adı, plan ve hafta bilgisi, süre, ekipman, pozisyon. Altında üç parçalı bir çubuk: Isınma · Ana bölüm · Soğuma. "Başla" ve "Değiştir".
- **Önizleme:**
  - süre seçimi (5 / 10 / 15 dk; liste buna göre yeniden kurulur),
  - hassasiyet uyarlamaları açıkça yazılır,
  - üç bölümde hareket listesi, her satır hareket detayına gider,
  - "Sesli rehber" anahtarı ve "Seansı başlat".
- **Oynatıcı:**
  - Üstte her hareket için bir parça olan ilerleme çubuğu, bölüm adı, kalan süre.
  - Ortada büyük hareket videosu.
  - Altta hareketin adı, set bilgisi ve büyük sayaç. Sayaç süreli harekette geri sayım, tekrarlı harekette **sesli tempo** gösterir: uygulama "bir… iki…" diye sayar, kullanıcı dokunmaz.
  - Tek bir anahtar ipucu, sesle de söylenir.
  - Kontroller: Kolaylaştır (o anda kolay versiyona geç), Duraklat (büyük), Atla.
  - "Sıradaki" bilgisi; son 5 saniyede sesli duyuru.
  - Duraklatınca: Devam et / Bu hareketi atla / Seansı bitir. Altında sabit bir uyarı: ağrı hissedersen hareketi atla, sürerse bir profesyonele danış.
- **Seans sonu:**
  - süre, hareket sayısı, haftalık hedef,
  - "Nasıl geçti?": Çok kolaydı / Tam kararında / Zorladı. Cevap bir sonraki seansın yoğunluğunu ayarlar (bölüm 6.4).
  - İsteğe bağlı 2 dakikalık gevşeme nefesi,
  - sıradaki seansın günü.

### 5.3 Hareket detayı (5)

Video (yandan ve önden), etiketler (bölge, pozisyon, seviye), "Nasıl yapılır" (3–5 adım), "Nerede hissetmelisin", "Sık yapılan hatalar", daha kolay ve daha zor versiyon, fizyoterapist notu, kamera desteğinin durumu (dürüstçe: "yok, çünkü…" ya da "var").

### 5.4 Kısa molalar

3–5 dakikalık, ısınması ve soğuması kısaltılmış seanslar: Boyun ve omuz, Bel ve kalça, Bilek ve el, Nefes molası. Masa başı kullanıcı için gün içi bildirimle önerilebilir (kullanıcı açarsa).

### 5.5 Keşfet ve İlerleme

- **Keşfet:** Önce hedeflere göre planlar, sonra tek seanslar, sonra hareket kütüphanesi. Bir plan sayfasında şunlar bulunur:
  - kimin için olduğu,
  - haftalık yapı,
  - örnek seans,
  - ekipman,
  - "Bu planı başlat". Aktif plan varsa değiştirmeden önce sorar.
- **İlerleme:**
  - takvim ve haftalık hedef halkası,
  - seri, ama yumuşak: kaçırılan gün "seri bozuldu" diye cezalandırılmaz, haftalık hedef esas alınır,
  - plan ilerlemesi ve geçmiş seanslar.

---

## 6. İçerik modeli

İçerik koddan çıkar ve **JSON dosyalarına** taşınır (`assets/content/body/`). Böylece metinleri kod bilmeden düzenleyebilirsin; ileride sunucudan güncellemek de mümkün olur.

### 6.1 Hareket

| Alan | Açıklama |
|---|---|
| `id` | Kalıcı kimlik (`wall_angel`) |
| `name`, `steps[]`, `feel`, `mistakes[]`, `cue`, `physioNote` | Her dil için ayrı metin; `cue` oynatıcıda okunan tek cümle (en fazla ~8 kelime) |
| `areas[]` | boyun, omuz, üst sırt, bel, kalça, diz, ayak bileği, core, tüm vücut |
| `pattern` | squat, kalça menteşesi, itme, çekme, core, mobilite, esneme, denge, nefes |
| `position` | ayakta, oturarak, yerde, duvarda, sandalyeyle |
| `impact` | düşük / yüksek (zıplama var mı) |
| `equipment[]` | yok, sandalye, duvar, mat |
| `level` | 1–5 |
| `dosage` | `{type: time, seconds}` ya da `{type: reps, count, tempo: [2,0,2,0], perSide}` |
| `easier`, `harder` | Başka hareketlerin `id`'leri |
| `sensitivities` | Bu hareket hangi hassasiyette uygun değil: diz, bel, boyun-omuz, bilek, yere inme |
| `adaptations` | Hassasiyete göre yerine gelecek hareket: `{bel: "standing_trunk_rotation"}` |
| `media` | video kimliği, görünüş (yan/ön), poster görseli |
| `camera` | `none` / `beta` / `available` ve gereken görünüş. Yalnızca eşiği geçince `available`. |

**Kalori alanı yok.**

### 6.2 Seans şablonu

`blocks: [warmup, main, cooldown]`. Her öğe hareket, doz (planın haftasına göre değişebilir), set sayısı ve dinlenmeden oluşur. **Süre etiketle yazılmaz, hesaplanır:** çalışma + dinlenme + geçişler. "10 dk" yazıyorsa gerçekten ±1 dk olmalı. Bunun için birim testi yazılır.

### 6.3 Plan

`weeks`, `sessionsPerWeek` ve her hafta için seans şablonları ya da şablon + ilerleme kuralı. Örnek ilerleme (fizyoterapist onaylar):

| Hafta | Ad | Değişen |
|---|---|---|
| 1 | Tanış | Temel hareketler, kısa setler, uzun dinlenme |
| 2 | Alış | Süre veya tekrar %10–20 artar |
| 3 | Güçlen | Bazı hareketler "daha zor" versiyona geçer |
| 4 | Sürdür | Hacim sabit, akış daha uzun; sonraki plan önerilir |

### 6.4 Kişiye uyarlama

- **Hassasiyet:** Seans kurulurken `sensitivities` eşleşen hareket, `adaptations` ile değiştirilir. Uyarlama yoksa `easier` versiyonuna düşülür. İkisi de yoksa hareket çıkarılır ve bu söylenir.
- **"Nasıl geçti?" cevabı:**
  - **Çok kolaydı:** sonraki seansta bir adım artar (tekrar veya süre).
  - **Arka arkaya iki "çok kolaydı":** "daha zor" versiyon önerilir.
  - **Zorladı:** bir adım azalır.
  - **Tam kararında:** plan aynen sürer.
- **Bilinçli sınır:** Ağrı, teşhis ya da klinik ölçüme göre program ayarlanmaz. Yalnızca algılanan zorluk ve kullanıcının kendi seçtiği hassasiyet kullanılır. Bu sınır ürün kararlarındaki B2B2C sınırıyla aynıdır.

### 6.5 Dil

Tüm arayüz metinleri çeviri dosyalarına girer; koda gömülü metin kalmaz. İçerik JSON'u dil başına alan taşır. Bölüm 13, karar 4'e göre ilk sürümde TR + EN önerilir.

---

## 7. İçerik envanteri

### 7.1 Hedef alanları (eski kategorilerin yerine)

| Alan | Kime | Eski karşılığı |
|---|---|---|
| Dik ve Rahat | Masa başı | Postür |
| Güçlen | Fitness | Kas |
| Kondisyon ve Enerji | Fitness | Yağ yakımı (sonuç vaadi olmayan ad) |
| Esnek ve Hareketli | Herkes | yok |
| Denge ve Günlük Güç | 50+, güvenli başlangıç | yok |

### 7.2 İlk sürümün planları (öneri)

| Plan | Süre | Seviye | Not |
|---|---|---|---|
| Dik ve Rahat | 4 hafta · 3×/hafta · 10 dk | Başlangıç | Ücretsiz |
| Masa Başı Molaları | Tek seans · 3–5 dk | Herkes | Ücretsiz |
| Güçlenmeye Başla | 4 hafta · 3× · 15 dk | Başlangıç | İlk 2 hafta ücretsiz |
| Güç 2 | 6 hafta · 3× · 20 dk | Orta | Premium |
| Kondisyona Başla (zıplamasız) | 4 hafta · 3× · 12 dk | Başlangıç | Apartman dostu; premium |
| Kondisyon 2 | 4 hafta · 3× · 18 dk | Orta | Premium |
| Esnek ve Hareketli | 3 hafta · 5× · 8 dk | Herkes | Premium |
| Denge ve Günlük Güç | 4 hafta · 3× · 10 dk | Başlangıç, 50+ | Sandalye destekli; ilk 2 hafta ücretsiz |
| Sabah açılışı / Akşam gevşemesi | Tek seans · 5–8 dk | Herkes | Hareket + nefes; ücretsiz |

### 7.3 Hareketler

- **Korunur (Türkçe adla):** Mevcut 47 hareketin çoğu. Türkçede yerleşmiş adlar korunur: Squat, Plank, Lunge, Glute bridge. Diğerleri Türkçeleşir: Duvar meleği, Kürek kemiği sıkıştırma, Kedi-deve, Ölü böcek, Kuş-köpek, Pelvik tilt…
- **Eklenir:**
  - kamera sırası için: Sandalyeden kalkma (sit-to-stand), Boyun yana eğme;
  - başlangıç seviyesi için: Duvar şınavı;
  - masa başı için: Oturarak gövde döndürme, Oturarak yürüyüş;
  - esneme için: Kalça önü esnetme, Arka bacak esnetme, Çocuk pozu, Dört figürü kalça esnetme;
  - denge için: Destekli tek ayak denge, Tandem duruş, Destekli topuk kaldırma;
  - nefes için: Diyafram nefesi, Kutu nefes (Zihin'den).
- **Düzeltilir:** "Masa Başı Duruş Molası" içindeki Wall Sit (masa başı molasına uymuyor). Yüksek etkili hareketler (Burpee, Jump Squat, Skater Jump, Plank Jack) `impact: yüksek` işaretlenir; diz hassasiyetinde otomatik uyarlanır.
- **Metin işi:** Her hareket için adımlar, his, hatalar, ipucu ve fizyoterapist notu. **Bunu senin yazman ya da onaylaman gerekiyor**; "Fizyoterapist tasarımı" iddiası buna dayanıyor. Taslakları ben hazırlayabilirim, sen düzeltirsin.

### 7.4 Hareket görselleri

En büyük içerik maliyeti budur. Önerim **senin çektiğin kısa döngü videolar**:

- Teknik ölçüler:
  - 4–6 saniye, sessiz, 720p,
  - aynı sade arka plan ve aynı kıyafet,
  - gerekiyorsa yandan ve önden ayrı çekim,
  - dosya başına ~300–400 KB.
- Ücretsiz katmanın videoları uygulamaya gömülür, gerisi ilk kullanımda indirilip cihazda saklanır (Firebase Storage). Böylece uygulama boyutu kontrol altında kalır.
- Gerçek bir fizyoterapistin hareketi göstermesi markanın en güçlü güven unsuru olur.
- Video çekimi bitene kadar geçici çözüm: başlangıç ve bitiş pozunun iki fotoğrafı.

Alternatif illüstrasyon ya da animasyondur. Daha tutarlı görünür ama dışarıdan iş gerektirir ve daha pahalıdır.

---

## 8. Görsel sistem

Taslaklardaki görünüm bu sistemi gösterir.

- **Zemin:** Sıcak kömür `#171513`. Yüzeyler `#24201C` ve `#2C2824`. Zihin'in sıcak kahve dünyasıyla akraba, ama daha sade ve daha kontrastlı.
- **Renkler:**
  - **Hareket:** adaçayı yeşili `#8FC1A1` (ana düğmeler, ilerleme, aktif durum),
  - **Nefes:** amber `#D9A66C` (ısınma, soğuma, nefes içerikleri),
  - **Metin:** krem `#F2EBE0`, ikincil metin `#B5AC9F`.
  - Yeşil ve amber, parlaklık olarak da ayrılır; renk körlüğünde de ayırt edilir.
- **Yazı tipi:** Manrope. Türkçe karakterleri sağlam, rakamları eşit genişlikte (sayaç zıplamaz), büyük boyutta okunaklı. Başlıklar 800, gövde 15–16 px. Oynatıcı sayacı 88 px.
- **İkonlar:** Tek bir çizgi ikon seti. Emoji kullanılmaz.
- **Bileşenler:**
  - ana düğme (56 px yükseklik, tam yuvarlak), ikincil düğme (çerçeveli),
  - kart (24 px köşe), satır (en az 56 px),
  - segmentli seçici, bölüm etiketi (büyük harf, renkli),
  - bilgi kutusu (yeşil zemin: uyarlama ve fizyoterapist notu).
- **Hareket ve efekt:** Cam efekti, gradyan ve parıltı yok. Geçişler kısa (200 ms). "Hareketi azalt" sistem ayarına uyulur.
- **Erişilebilirlik:**
  - dokunma alanı en az 48 dp, metin kontrastı en az 4.5:1,
  - 1.5 yazı ölçeğinde taşma yok,
  - ekran okuyucu etiketleri,
  - oynatıcıda titreşimli geçiş.

---

## 9. Kamera koçluğunun yeri

- Ürün kamerasız tamamdır. Kamera, bir hareketin `camera: available` olduğu yerde oynatıcıda "Kamerayla say" seçeneği olarak görünür.
- Sıra ve eşik ürün kararlarındaki gibi kalır: Squat → Boyun yana eğme → Sandalyeden kalkma.
- Kurulum ekranı görünüşü zorunlu kılar (squat için yandan). Kamera kişiyi göremezse "göremiyorum" der, sayım yapmaz.
- Eşiği geçmeyen harekette kamera ifadesi hiç geçmez. Hareket detayında dürüst bir açıklama yer alır.
- Motor işi bu tasarımdan bağımsız, paralel bir iş kolu olarak sürer.

---

## 10. Ücretsiz ve premium

- **Ücretsiz:**
  - Dik ve Rahat planı,
  - Masa Başı Molaları,
  - Sabah ve akşam seansları,
  - iki planın ilk iki haftası,
  - tüm hareket kütüphanesi (detaylarıyla),
  - nefes ve sesler.
- **Premium:**
  - tüm planlar,
  - süre ve hassasiyete göre kendi seansını kurma,
  - tam geçmiş,
  - kamera koçluğu (açıldığında).
- **Ödeme ekranı ne zaman çıkar:** İlk seans tamamlandıktan sonra, ya da kilitli bir haftaya gelince. Önce değer, sonra fiyat; fiyat görülmeden giriş istenmez.

---

## 11. Teknik yapı

- **Yeni klasör:** `lib/features/body/`
  - `data/`: JSON içerik okuyucu, ilerleme kaydı,
  - `domain/`: Exercise, Dosage, SessionTemplate, Plan, Adaptation; seans kurucu; ilerleme kuralları,
  - `application/`: aktif plan, oynatıcı durum makinesi,
  - `ui/`: ekranlar, bileşenler, tasarım token'ları.
- **Oynatıcı bir durum makinesidir:** geri sayım → çalışma → dinlenme → geçiş → duraklatıldı → bitti. Zaman çizelgesi seans şablonundan kurulur, arayüzden bağımsız test edilir.
- **Korunanlar:**
  - `CoachingVoiceService` (sesli rehber, TTS),
  - ilerleme kaydındaki fikirler (haftalık sayaç, seri),
  - onboarding'deki hassasiyet filtresi fikri (genişletilerek),
  - native kamera köprüsü ve analizörler (dokunulmaz; kamera faz 6'da bağlanır).
- **Silinecekler (yeni ekranlar çalışınca):** `ai_fitness/` altındaki ekranlar ve widget'lar, `fitness_content.dart`, `exercise_config.dart` içindeki kalori alanları.
- **Yeni paket gerekecek:** video oynatma (`video_player`). Lottie zaten var ama hareket görseli için önerilmiyor.
- **Testler:**
  - seans süresi hesabı, hassasiyet uyarlaması, "Nasıl geçti?" ilerleme kuralı, oynatıcı durum makinesi (birim testleri),
  - ana ekranların 1.0, 1.3 ve 1.5 yazı ölçeğinde taşmasız açılması (widget testleri).

---

## 12. Aşamalar

Her aşama kendi dalında yapılır ve bitince telefonda denenir.

| Faz | İçerik | Bitti sayılması için |
|---|---|---|
| 0. Kararlar | Bölüm 13'teki 6 karar | Bu belgeye işlendi |
| 1. Temel | İçerik modeli ve JSON okuyucu; 12 hareketlik pilot içerik (Dik ve Rahat'ın hareketleri); renk, yazı ve bileşen token'ları | JSON'dan seans kurulur; süre testi geçer |
| 2. Çekirdek döngü | Onboarding v2, Bugün, önizleme, oynatıcı (sesli tempo dahil), seans sonu, ilerleme kaydı | Yeni kullanıcı 2 dk içinde ilk seansı başlatır; Dik ve Rahat 1. hafta uçtan uca oynar; 1.5 yazı ölçeğinde taşma yok |
| 3. İçerik | Hareket metinleri (sen yazarsın ya da onaylarsın), video çekimi, 9 plan | Her hareketin adımı, ipucu ve görseli var |
| 4. Keşfet ve İlerleme | Keşfet, plan sayfası, hareket kütüphanesi, İlerleme, hatırlatmalar, ödeme ekranı | Ücretsiz ve premium sınırı çalışır |
| 5. Birleşme ve yayın hazırlığı | Zihin/Beden geçişinin kaldırılması (karar 1'e bağlı), mağaza görselleri, gizlilik metni | Yayına hazır sürüm |
| 6. Kamera | Squat eşiği geçince "Kamerayla say" | Ürün kararlarındaki eşik ölçüldü ve belgelendi |

Faz 1 ve 2 kod işidir ve büyük kısmını ben yapabilirim. Faz 3'ün metin ve video kısmı senin uzmanlığına ve emeğine dayanır. Faz 2 biterken Faz 3'e başlamak gerekir ki kod içerik beklemesin.

---

## 13. Senin karar vermen gerekenler

| # | Karar | Önerim | Neden |
|---|---|---|---|
| 1 | Zihin/Beden geçişi kalksın mı, uygulama "Bugün" ile mi açılsın? | Kalksın (Faz 5'te) | Evenly'nin tek mesajı "hareket + nefes"; iki uygulama hissi bu mesajı bulandırıyor |
| 2 | Görsel yön | Taslaklardaki sıcak koyu, tek tema | Zihin'le akraba, oynatıcıda uzaktan okunaklı, gece kullanımına uygun |
| 3 | Hareket görselleri | Senin çektiğin kısa döngü videolar | En güvenilir ve en ucuz yol; fizyoterapist kimliğini görünür kılar |
| 4 | Beden içeriğinin dilleri ilk sürümde | TR + EN | Dört dilde ~60 hareketin metnini çevirip doğrulamak ilk sürümü geciktirir; DE ve ES sonra gelir |
| 5 | "Yağ yakımı" hedefinin adı | "Kondisyon ve Enerji" | Sonuç vaadi yerine yapılan işi anlatır; mağaza açıklamasında "yağ yakımı" anahtar kelimesi yine geçebilir |
| 6 | Onboarding'de sağlık ön soruları | Olsun; yalnızca danışma önerisi göstersin, planı değiştirmesin | Güvenlik ve güven sağlar; tıbbi cihaz sınırına yaklaşmaz. Hukuki görüş maddesine (ürün kararları, açık kalan 4) eklenmeli |

---

## 14. Neyi ölçeceğiz

- **Etkinleşme:** İlk gün ilk seansı bitirenlerin oranı.
- **Alışkanlık:** İlk iki haftada haftalık hedefini tutturanların oranı; 7. ve 30. gün tutma.
- **Plan:** Başlanan planların 4. haftaya ulaşma oranı.
- **Zorluk dengesi:** "Nasıl geçti?" cevaplarının dağılımı. "Zorladı" çok fazlaysa içerik ağır demektir.
- **Gelir:** İlk seanstan sonra ödeme ekranını görenlerin dönüşümü.

Bu olaylar mevcut Firebase Analytics ile kaydedilir; kişisel sağlık bilgisi (hassasiyetler, sağlık ön soruları) analitiğe gönderilmez.
