# Body bölümünü yeniden yapılandırma: bağımsız değerlendirme

28 Aralık 2026 · dal `feat/journey` · incelenen kod `2494fa4`

Bu bir değerlendirmedir. Uygulama kodu değişmedi, test takımı çalıştırılmadı, yeni özellik eklenmedi.
3D denemesi depo dışında, geçici bir projede yapıldı.

Her önemli bilginin yanında dayanağı yazar: **[kod]** kodda gördüm · **[sayım]** egzersiz ve program
dosyalarından saydım · **[deneme]** kendim denedim · **[kaynak]** dış kaynak, listesi sonda ·
**[görüş]** benim yargım.

---

## Kısa cevap

1. **Yön doğru.** Journey ana plan, Body o gün kendi istediğin antrenman. Ekipmanın kategori değil süzgeç
   olması da doğru.
2. **Üç noktada katılmıyorum:**
   - Ana özellik 3D model olmamalı, **modelin arkasındaki antrenman kurucu** olmalı. Model kapıdır; arkası
     zayıfsa ilgi kısa sürer.
   - Body yalnız kas seçiminden oluşamaz. Görünen 128 hareketin **55'i hiçbir kas bölgesine sayılmıyor**
     [sayım]. Kilo vermek isteyen kişi aradığını burada bulamaz.
   - Journey ve Body ayrılıyor ama aradaki bağ kurulmuyor. Bugün Journey, Body'de yapılan antrenmanı
     **görmüyor**; 7 gün yalnız Body'de çalışanı "ara vermiş" sayıp yükünü azaltıyor [kod].
3. **3D model yapılabilir.** Paket eklemeden ve Flutter'ı yükseltmeden, bugünkü sürümde dönen ve kasları ayrı
   ayrı yanan bir erkek ve bir kadın modeli denedim [deneme]. **Gerçek telefonda denenmedi.**
4. **Asıl eksik içerikte.** Ekipmanı olmayan kişide, ilk iki seviyede omuz, biceps ve triceps için tek bir ana
   hareket yok. Üç bölgelik 120 olası seçimin **85'inde en az bir bölge boş kalır** [sayım].
5. **24 hazır programdan 11'i kalsın:** Body'de 4 kart (6 program), Bugün'de 5 kısa mola. 13'ü kalkar ya da
   birleşir.
6. **Sıra önerim:** önce bölgesel antrenman kurucu, sonra yeni Body düzeni, sonra 3D model.

---

## 1. Fikrin değerlendirmesi

### Katıldıklarım

| Karar | Neden doğru |
|---|---|
| Journey ana plan, Body serbest seçim | Journey altı hedefin hepsi için haftada 2–6 günlük plan kuruyor. Body'deki 17 program da aynı altı hedefe ait [kod]. İki yer aynı işi yapıyor. |
| Ekipman süzgeç olsun | Kişinin ekipmanı ve dambıl ağırlıkları zaten profilde kayıtlı [kod]. Ayrı program gerekmez. |
| Bölge seçerek başlama | Kas yapmak isteyen kişi "bugün göğüs" diye düşünür. Senin 10 bölgen, motorun saydığı 10 kas grubuyla bire bir aynı (`volume.dart`) [kod]. |
| En çok üç bölge | Daha fazlası zaten tüm vücut antrenmanıdır. |
| Eski kullanıcıya uyumun öncelik olmaması | Mağazadaki sürümde Body yok. Program silinse de geçmiş kayıtlar adıyla görünür, çünkü ad kaydın içinde [kod]. |

### Katılmadıklarım ve önerdiğim karşılık

| Fikir | Sorun | Önerim |
|---|---|---|
| **Ana özellik 3D model** | Model seansı iyileştirmez. Dambıllı orta seviye kişi yalnız göğüs seçerse elinde 5 hareket var ve beşi de aynı itiş [sayım]. Üçüncü seansta tekrar başlar. | Önce seansı iyi kuran kısım. Model onun giriş ekranı olsun. |
| **Body = kas seçimi** | Kardiyo, hareketlilik, esneme ve denge kas haritasında yer bulamaz. Hedef kitlenin iki grubundan biri kilo vermek istiyor. | Üstte dört giriş: **Bölge · Tüm vücut · Kondisyon · Esneme**. |
| **Journey ile Body tamamen ayrı** | Üç sonucu var (bölüm 7): aynı kas haftada fazla yüklenebilir, kişi "ara vermiş" görünür, ertesi gün aynı kas yeniden gelebilir. | İlk sürümde uyarı satırı, sonra ayrı onayla gerçek bağ. |
| **Üç bölge her sürede** | 10 dakikada sınır 3 ana hareket [kod]; bölge başına bir hareket kalır. | Süre profilden gelsin. Üç bölge seçilip süre 20 dakikanın altındaysa tek satır öneri: "Üç bölge için 20 dakika daha iyi olur." Engel yok. |
| **Dokununca anatomik isim** | Kitle sıradan insanlar. Yalnız Latince ad yabancı gelir. | Önce bilinen ad, altında küçük anatomik ad: "Göğüs", "Pectoralis major". |
| **Her yöne serbest dönüş** | Kişi modeli kolayca ters çevirip kaybeder. | Sağa sola serbest, öne arkaya hafif eğim, ayrıca Ön ve Arka düğmesi. |
| **Karın bölgesi** | Fazla kilolu kişi buraya yağ yakmak için dokunur [görüş]. 13 çalışma ve 1.158 kişilik analizde bölgesel yağ kaybı bulunmadı [kaynak 1]. | Karın seçilince tek satır: "Karın kasını güçlendirir. Karın yağını tek başına azaltmaz." Yanında Tüm vücut önerisi. |
| **Farkı 3D modelin yaratmasını beklemek** | MuscleWiki'de vücut haritası, ekipman seçimi ve antrenman kurma var [kaynak 2]. Fitbod'da ön/arka vücut haritası ve kas toparlanması var [kaynak 3]. | Fark, ağırlık geçmişi + kamera koçu + fizyoterapist kuralları + az ekipmanla doğru seans olsun. Mağaza mesajını modele kurma. |

### Kullanıcı için daha iyi çözüm: öneriyle açılan model

Boş bir model "sen karar ver" der. Çoğu kişi ne çalışacağını bilmez [görüş]. Model, kişinin en uzun süredir
çalıştırmadığı bölgeyi hazır önersin:

> **Bugün için:** Sırt ve arka bacak. 6 gündür çalışmadı. **[Bunu seç]**

Veri hazır: bütün antrenmanlar kayıtlı ve kas payı hesabı var (`weeklyMuscleSets`) [kod]. Böylece model herkeste
aynı duran bir resim olmaz, kişinin kendi geçmişini gösterir. Aynı model İlerleme'de "hangi kas ne kadar
çalıştı" görseli olur. Tek emek iki yerde kullanılır.

---

## 2. Bugünkü Body'deki her şey ve yeni yeri

| # | Bugünkü özellik [kod] | Yeni yeri |
|---|---|---|
| 1 | Başlık ve Premium düğmesi | Kalır |
| 2 | "Hareket ara" girişi | "Hareket kütüphanesi" satırına; arama simgesi doğrudan aramayı açar |
| 3 | Tanışma kartı (kurulum yapılmadıysa) | Kart kalkar. Model yine görünür; ilk "Antrenmanı hazırla" dokunuşunda tanışma açılır |
| 4 | Seanslarım: ilk üç kayıt, tümü, seans oluşturma (ücretsiz kişide 1 kayıt) | Kalır, modelin altında |
| 5 | Aktif program kartı | Bugün ekranında zaten var. Body'de yalnız "Hazır programlar" satırında "Devam ediyor 3/18" |
| 6 | Hedef çipleri (Tümü + 6 hedef) | Kalkar; dört kart için süzgeç gerekmez |
| 7 | 17 programlık yatay şerit | Kalkar; tek satır, dört kartlık sayfayı açar |
| 8 | Favori hareketler şeridi | Kütüphanede "Favoriler" süzgeci |
| 9 | Altı renkli kategori satırı | Kütüphane ekranının girişine taşınır. Çizimlere dokunulmaz |
| 10 | "Tümü (128)" | Kütüphane satırı |
| 11 | Kütüphane: arama, tür, hedef, ekipman, seviye, kamera süzgeçleri | Kalır |
| 12 | Kütüphane: 25 küçük bölge kutusu. İçlerinden "Nefes" bugün **boş liste açıyor**, çünkü nefes hareketleri bu listede gösterilmiyor (küçük hata) | 10 bölge + "Diğer". Model ile aynı dil. Bugünkü görseller liste görünümünde kullanılır |
| 13 | Kütüphaneden kendi seansına hareket seçme (en çok 15) | Kalır |
| 14 | Hareket detayı: görsel, adımlar, hatalar, kaslar, kolayı ve zoru, kamerayla deneme | Kalır |
| 15 | Ayrı "Programlar" sayfası (yalnız İlerleme'den açılıyor, `progress_tab.dart:221`) | Tek program sayfası olur; Body ve İlerleme aynı yeri açar |
| 16 | Program detayı | Kalır |
| 17 | Seans önizleme: süre, hazır oluş, hareket değiştirme, ağırlık, ilk ağırlık denemesi, kamera | Kalır; bölgesel antrenman da bu ekranı kullanır |
| 18 | Kendi seansını kurma ve düzenleme | Kalır; artık "bölgeden başla" ile dolu da açılır |

Journey bugün de Body ekranında yok, yalnız Bugün'de [kod]. Bu doğru, böyle kalsın.

---

## 3. Flutter'da gerçek interaktif 3D model

**Cevap: evet, Android ve iOS'ta tek kodla.** Yöntemi uygulamanın bugünkü Flutter sürümüyle (3.38.10) bu sunucuda
denedim. Gerçek Android telefonda ve iPhone'da henüz denenmedi.

### Ne denedim [deneme]

Geçici bir projede, yalnız Flutter'ın kendi çizim komutuyla (`Canvas.drawVertices` [kaynak 4]) erkek ve kadın
modeli çizdirdim. Model döndü, seçilen bölgeler mint yeşiliyle yandı, dokunulan nokta hangi bölge olduğunu
buldu. Çizim, seçim ve dokunma kodunun tamamı 113 satır.

### Seçenekler

| Yol | Bugünkü sürümle | Uygulamaya yükü | Artısı | Eksisi |
|---|---|---|---|---|
| **A. Kendi hafif çizicimiz** | **Çalıştı** (3.38.10) | İki model yaklaşık 0,5 MB indirme | Paket yok, iki telefonda aynı görüntü, renk ve dokunma bizim elimizde, ücretsiz | Işık sade, gerçek gölge yok; kodu biz taşırız |
| B. `interactive_3d` 2.6.1 [kaynak 5] | Hayır, Flutter 3.44+ ister | Android'de yaklaşık +3 MB indirme (içindeki Filament kitaplıkları, arm64; dosyalardan ölçtüm) + model | Tam bu iş için yapılmış, çoklu seçim hazır | Android ve iOS'ta iki ayrı çizim motoru, görüntü farklı; iOS tarafı Apple'ın yalnız bakımını yaptığı SceneKit'e dayanıyor [kaynak 6]; az kullanılan bir paket |
| C. `flutter_scene` 0.25.1 [kaynak 7] | Hayır, 3.47.6+ ve Impeller ister | Ölçmedim | En iyi görüntü, geleceği açık | 1.0 öncesi, sürümler arası bozulabilir |
| D. Web sayfası içinde model | Denemedim | Uygulama içinde bir tarayıcı açılır | Kolay | Tek tek kas seçme ve renklendirme zayıf |
| E. Önceden çizilmiş 48 kare | Evet | Model başına yaklaşık 3,4 MB + bölge maskeleri | En güzel ışık | Gerçek 3D değil, yalnız sağa sola; açılan her kare 3,9 MB bellek |

**Önerim: A.** C'yi seçmek için önce Flutter'ı yükseltmek, Android'de çizim motorunu değiştirmek (Impeller bugün
kapalı, `AndroidManifest.xml:39`) ve cam arayüzü gerçek telefonlarda baştan denemek gerekir. Yayından önce bu
riski almak için bir neden yok. İleride Flutter zaten yükselirse C yeniden düşünülür; model dosyaları aynı kalır.

---

## 4. Kadın ve erkek modeli kim yapacak

### Üç yol

| Yol | Değerlendirme |
|---|---|
| Sıfırdan, yalnız kodla kas modellemek | Yapabilirim ama basit ve yapay durur. **Önermem** |
| **Blender + açık lisanslı gerçek kas verisi** | **Denediğim yol.** Blender'ı elle değil komutlarla kullanıyorum: kasları birleştiriyor, bölgelere ayırıyor, telefona göre hafifletiyorum. Ücretsiz; sonuç orta-iyi |
| Ticari lisanslı hazır model | En temiz görünüm. Para ve yazılı lisans onayı ister |

### Kaynaklar

| Kaynak | Lisans | Ne verir | Sorunu |
|---|---|---|---|
| **BodyParts3D** [kaynak 8] | CC BY 4.0: ticari kullanım serbest, kaynak satırı şart | Gerçek, ayrı ayrı kas yüzeyleri | Yalnız erkek. Latissimus dorsi, rectus abdominis ve iç oblik **yok** |
| **MakeHuman** | CC0: serbest | Kadın ve erkek beden | Kaslar belirsiz, manken gibi durur |
| Z-Anatomy [kaynak 9] | CC BY-SA, bir kısmı ticari kullanıma kapalı | Ayrıntılı anatomi | Uygulama için uygun değil |
| **Hazır paket**: kadın ve erkek, 43 egzersiz animasyonu [kaynak 10] | Satın alınır, 79 $ | Bölge haritaları hazır, profesyonel görünüm, animasyonlar egzersiz videolarında da işe yarayabilir | Lisans, modelin uygulamadan çıkarılamamasını şart koşuyor [kaynak 11]. Satın almadan önce mağazadan yazılı onay gerekir |

Satış sayfaları otomatik okumaya kapalıydı; fiyat ve içerik arama sonuçlarından. Almadan önce sen bakmalısın.

### Gerçekten yapabildiklerim ve yapamadıklarım

| İş | Durum |
|---|---|
| Erkek modeli: gerçek kaslardan birleştirme, bölgelere ayırma, telefona uygun hafifletme | **Yaptım** [deneme] |
| Eksik iki kası (latissimus, rectus abdominis) tamamlama | **Yaptım**, ama veriye değil beden yüzeyine dayanıyor. Anatomik onayın gerekir |
| Kadın modeli: erkek kaslarını kadın oranlarına taşıma | **Yaptım** [deneme]. Bu gerçek kadın verisi değil, uyarlama. Anatomik onayın gerekir |
| Marka rengi, ışık, seçim, dönüş, dokunma | **Yaptım** [deneme] |
| Kas sınırlarını keskinleştirme, el, yüz ve yan kalçadaki pürüzleri temizleme | Yapabilirim, henüz yapmadım |
| Bir 3D sanatçısının elle yonttuğu kalitede model | **Yapamam.** Yakından bakınca fark görünür |
| Anatomik doğruluğu garanti etme | **Yapamam.** Son söz fizyoterapist olarak senin |
| Lisans satın alma, gerçek telefonda deneme | Sende |

**Bugünkü deneme yayın kalitesinde değil.** Telefon boyunda kaslar okunuyor, ama yanan bölgelerin kenarları düzensiz,
yüz ve eller kaba. Amacı yapılabilirliği göstermekti.

**Önerim:** Önce benim modelim temizlensin ve telefonda bakılsın. Yeterli bulursan maliyet sıfır. Yetersiz bulursan aynı
çizici hazır paketteki modelle de çalışır; dönüştürmesini ben yaparım, yalnız model dosyası değişir.

---

## 5. Seçim, renk, boyut, bellek ve zayıf telefonlar

| Konu | Sonuç [deneme] |
|---|---|
| Model | 30.000 üçgen, yaklaşık 14.900 köşe |
| Dosya | Model başına 335 KB, sıkışmış 256 KB. Uygulamanın görsel ve ses dosyaları bugün 57 MB |
| Bellek | Model başına yaklaşık 1,2 MB (hesapla). Aynı anda tek model açılır |
| Bir karenin hesabı | Ortalama 1,1 ms; 20.000 üçgende 0,75–1,15 ms |
| Dokunulan kası bulma | 0,04 ms |
| Pil | Parmak durunca çizim de durur |

**Bu süreler bu sunucuda ölçüldü, telefonda değil.** Akıcı dönüş için kare başına 16,7 ms var. Sunucudan 10 kat
yavaş bir telefonda hesap yaklaşık 11 ms sürer; ekrana çizme işi bunun dışında. Kesin sonucu telefon gösterir.

**Ayrı seçim ve renk:** Her köşe hangi bölgeye ait olduğunu bilir. Bir bölgeye dokununca sağ ve sol birlikte yanar,
renk yumuşak geçer. Renk tek başına bilgi taşımaz; seçilen bölgenin adı da yazılır.

**Asıl sorun hız değil, parmak.** Figür ekranda 440 nokta boyundayken ölçtüm:

| Bölge | Görünen alan (genişlik × yükseklik) | Rahat dokunulur mu |
|---|---|---|
| Göğüs, karın, sırt, kalça | 80×48 · 70×108 · 75×176 · 61×61 | Evet |
| Arka bacak, ön bacak, baldır | 30×104 · 26×116 · 24×96 | Dar |
| Omuz, biceps, triceps | 21×40 · 16×56 · 14×71 | **Hayır** |

Önerilen en küçük alan Google'da 48×48 [kaynak 12], WCAG'nin üst düzeyinde 44×44 [kaynak 13]. Bu yüzden:
- Dokunuş en yakın bölgeye atlamalı.
- Bölge adları düğme olarak da durmalı.
- **Liste görünümü yedek değil, eşit yol olmalı.** Ekran okuyucu kullanan kişi yalnız onu kullanabilir.

**Zayıf telefonlar için üç basamak:** normal model → dönüş takılırsa daha hafif model → yine takılırsa ya da
"Hareketi azalt" açıksa dönmeyen ön ve arka görüntü. Liste her zaman var. Uygulama modeli kendisi seçer, kişiye
sorulmaz.

**Kadın mı erkek mi:** Profilde cinsiyet yazılıysa o açılır. Yazılı değilse ilk açılışta iki model yan yana durur,
dokunulan açılır; soru penceresi çıkmaz. Köşedeki küçük düğmeyle her an değişir. Seçim yalnız görünüm ayarı olarak
telefonda kalır.

---

## 6. Kas bölgesine göre egzersiz sayısı

Sayım kuralı motorun kendi kuralıdır: hareket, ana çalıştırdığı bölgede sayılır. Gizli 3, emekli 2 ve nefes
hareketleri dışarıda. 128 görünen hareketin 73'ü en az bir bölgeye sayılıyor.

### Tablo A: katalogda ne var (ana hareket sayısı) [sayım]

| Bölge | Ekipmansız | Sandalye | Dambıl | Bant | Halter | Toplam | Yardımcı olarak ayrıca |
|---|---|---|---|---|---|---|---|
| Göğüs | 3 | 2 | 1 | 0 | 0 | **6** | 0 |
| Omuz | 1 | 1 | 2 | 0 | 0 | **4** | 5 |
| Biceps | 0 | 0 | 3 | 1 | 1 | **5** | 4 |
| Triceps | 1 | 0 | 2 | 0 | 0 | **3** | 8 |
| Sırt | 4 | 0 | 2 | 2 | 1 | **9** | 2 |
| Karın | 12 | 1 | 2 | 1 | 0 | **16** | 0 |
| Kalça | 16 | 3 | 8 | 0 | 3 | **30** | 1 |
| Ön bacak | 9 | 4 | 5 | 0 | 1 | **19** | 0 |
| Arka bacak | 1 | 0 | 2 | 0 | 2 | **5** | 5 |
| Baldır | 1 | 0 | 1 | 0 | 0 | **2** | 0 |

### Tablo B: kişi gerçekte kaç hareket görür [sayım]

İlk iki seviye. Duvar ve sandalye var sayıldı. Hücre: **hareket sayısı / farklı hareket ailesi**. Motor sandalyeyi yalnız
kişi profilinde seçtiyse kullanır; seçmediyse sayılar biraz düşer (ekipmansızda göğüs 4 yerine 3, ön bacak 12 yerine 9).

| Bölge | Ekipmansız | Dambıl çifti | Bant | Dambıl + bant | Halter |
|---|---|---|---|---|---|
| Göğüs | 4 / 1 | 5 / 1 | 4 / 1 | 5 / 1 | 4 / 1 |
| Omuz | **0** | 2 / 2 | **0** | 2 / 2 | **0** |
| Biceps | **0** | 3 / 1 | 1 / 1 | 4 / 1 | 1 / 1 |
| Triceps | **0** | 2 / 1 | **0** | 2 / 1 | **0** |
| Sırt | 4 / 2 | 6 / 2 | 6 / 2 | 8 / 2 | 4 / 2 |
| Karın | 12 / 8 | 14 / 9 | 13 / 9 | 15 / 10 | 12 / 8 |
| Kalça | 18 / 9 | 25 / 9 | 18 / 9 | 25 / 9 | 20 / 9 |
| Ön bacak | 12 / 6 | 17 / 6 | 12 / 6 | 17 / 6 | 12 / 6 |
| Arka bacak | 1 / 1 | 2 / 1 | 1 / 1 | 2 / 1 | 2 / 1 |
| Baldır | 1 / 1 | 2 / 1 | 1 / 1 | 2 / 1 | 1 / 1 |

Üçüncü seviye açılınca ekipmansız kişi 2 omuz ve 1 triceps hareketi kazanır; biceps yine boş kalır.

**Seçimlere etkisi:** Ekipmansız kişide 45 ikili seçimin 24'ünde, 120 üçlü seçimin 85'inde en az bir bölge boş.
Dambıl çifti olan kişide boş bölge yok, ama göğüs, biceps, triceps, arka bacak ve baldırda tek hareket ailesi var.

### Eksik içerik ve en az gereken ek

| Bölge | Eksik | En ucuz çözüm |
|---|---|---|
| Omuz (ekipmansız) | Ana hareket yok | **Yeni içerik gerekmeden:** arka omuz hareketleri Omuz seçiminde de aday olsun. 0'dan 3'e, dambıllıda 2'den 6'ya çıkar [sayım]. Ayrıca bir kolay omuz itişi (eller yüksekte pike şınav) |
| Triceps (ekipmansız) | Ana hareket yok | Gizli duran **Dar Tutuş Şınav** açılır |
| Triceps (dambıl) | Tek aile | Baş üstü triceps |
| Arka bacak | 1–2 hareket | Gizli duran **Hamstring Walkout** açılır |
| Biceps (ekipmansız) | Hiç yok | Havluyla dirençli biceps |
| Göğüs | Bütün hareketler aynı itiş | Yerde dambılla göğüs açış |
| Baldır | 1–2 hareket | Tek ayakla topuk yükseltme |

Toplam: gizli 2 hareketi açmak ve **5 yeni hareket**. Hepsi görsel ve senin klinik onayını ister. Gizli iki
hareketin yazıları hazır, görselleri ve onayı eksik. Gizli kalmalarına ve egzersiz kütüphanesinin kapanmasına sen karar
verdin; bu yüzden burası yalnız öneridir, sen açmadan değişmez.

---

## 7. Birden fazla bölge seçilince mevcut motorun ne kadarı kullanılır

**Kuralların ve hesapların çoğu hazır. Journey'nin asıl motoru ise kullanılamaz**, çünkü haftanın gün tipine göre
çalışır (`v2_engine.dart`, 1.278 satır). Onu bölmek riskli; ona dokunmadan yanına küçük, ayrı bir kurucu yazılmalı.

| Parça | Durum [kod] |
|---|---|
| Ekipman ve hassasiyet elemesi, ağrı sonrası bekletme | Olduğu gibi |
| Süreye göre hareket sayısı, dinlenme süreleri | Olduğu gibi |
| Set, tekrar ve süre hesabı | Olduğu gibi |
| Kas payı ve haftalık set hesabı | Olduğu gibi |
| Ağırlık: elle seçilen, son kullanılan, önerilen, ilk ağırlık denemesi, eldeki dambıllar | Olduğu gibi |
| Oynatıcı, kamera koçu, kayıt, özet, kalori | Olduğu gibi |
| Kişisel tekrar hedefi ve seviyeye uygun hareket | Küçük ek |
| Hareket değiştirme | Küçük ek; bugün Journey seansına bağlı |
| Seans önizleme ekranı | Küçük ek; üçüncü kullanım biçimi |
| Kendi seansım'a kaydetme | Küçük ek; bugün bütün seansta tek dinlenme süresi var, ısınma yok |
| **Bölgeye göre hareket seçimi ve bölgeler arası paylaşım** | **Yeni** |
| **Bölgeye uygun ısınma ve soğuma** | **Yeni** |
| **Aynı seansın tekrar gelmemesi** | **Yeni** |

### Kurucunun kuralları (onayına sunulan taslak)

1. Süre hareket sayısını belirler. Bugünkü sınırlar aynen: 10 dk 3, 15 dk 4, 20 dk 5, 30 dk 6, 45 dk 8 ana hareket.
2. Seçilen her bölge en az bir ana hareket alır. Kalan yerler önce büyük kaslara gider.
3. Aynı hareket ailesinden en çok iki hareket. Bölge süreyi dolduramazsa yardımcı kasla tamamlanır ve bu söylenir:
   "Göğüs için iki hareket var, triceps eklendi."
4. Çok eklemli hareketler önce, tek eklemliler sonra, karın en sonda.
5. Boş bölge gizlenmez: "Ekipmansız omuz hareketi yok. Dambıl eklersen açılır."
6. Son günlerde çalışan bölge seçilirse uyarı satırı çıkar, engel olmaz. Kaç gün olacağını sen belirlersin.

### Journey'nin Body'yi görmemesi

| Bugünkü davranış [kod] | Sonucu |
|---|---|
| Haftalık set dengesi yalnız Journey kayıtlarını sayar (`v2_engine.dart:722`) | Salı Body'de 8 set göğüs, çarşamba Journey yine tam göğüs verir |
| "Ara verdin mi" hesabı yalnız Journey seanslarına bakar (`recovery.dart`) | 7 gün yalnız Body'de çalışan kişinin ilk iki Journey seansı %80 hacme iner. 14 günde plan ayrıca bir hafta geri gider ve %70 ile başlar |
| Body'deki ağırlık, tekrar ve ağrı bilgisi Journey'ye ulaşır | Bu kısım doğru çalışıyor |

Body küçük bir ek bölümken bu önemsizdi. Body büyürse kişi sürekli bunu yaşar. **Önerim:** Body'de yapılan setler
Journey'nin haftalık üst sınırında ve ara hesabında sayılsın; Journey'nin sırası ve hareket seçimi değişmesin. Bu
motor değişikliğidir ve ayrı onayını ister. O güne kadar Body'de tek satır yeter: "Yarınki Journey seansında da
göğüs var."

### Senin kararını bekleyen anatomik ayrıntı

Motor arka omzu **sırt**, beli **karın** grubunda sayıyor. Modelde ise kişi bu iki yeri omuzda ve sırtta görür.
Önerim: haftalık sayım aynı kalsın; seçimde arka omuz hareketleri hem Omuz hem Sırt için, bel hareketleri Sırt
için de aday olsun.

---

## 8. 24 hazır programın her biri

Yüzdeler, ana hareketlerin ne kadarının başka programda aynen bulunduğunu gösterir [sayım].

| Program | Karar | Neden |
|---|---|---|
| Vücut Ağırlığıyla Güç | **Kalsın**, "Evde Güç" kartında ekipmansız seçenek | Sabit plan isteyen için gerekli |
| Dambılla Güç | **Kalsın**, aynı kartta dambıl seçeneği | Yeni yenilendi, ana kitleye uygun |
| Halterle Temel Güç | **Kalsın**, aynı kartta halter seçeneği | Üç program tek kart olur, ekipman süzgece döner |
| Aktif Başlangıç | **Kalsın** | Kilo vermek isteyen ve yeni başlayan için |
| Tempo Yükselt | **Kalsın** | Aktif Başlangıç'ın devamı |
| Dik ve Rahat | **Kalsın** | Ücretsiz tek plan. Kalkarsa ücretsiz kişiye düzenli hiçbir şey kalmaz |
| Sessiz Kardiyo | Birleşsin → Aktif Başlangıç | Hareketlerinin %100'ü orada |
| Kondisyon Temeli | Birleşsin → Aktif Başlangıç | %83'ü orada |
| Kondisyon 2 | Birleşsin → Tempo Yükselt | %100'ü orada |
| Alt Vücut Gücü | Kalksın → bölge seçimi (kalça, ön bacak) | Tek gün tekrar ediyor; tek bölgelik seans |
| Üst Vücut ve Duruş | Kalksın → bölge seçimi (sırt, göğüs) | Aynı neden |
| Sırt ve Kürek Kemiği | Kalksın → bölge seçimi (sırt) | Aynı neden |
| Core ve Pelvis Kontrolü | Kalksın → bölge seçimi (karın) | Aynı neden |
| Güçlenmeye Başla | Kalksın → Journey | Haftada **sırt için 0 set**; yeni başlayanı Journey daha iyi taşır |
| Esnek ve Hareketli | Kalksın → Esneme girişi | Hareketleri Esneme girişinin içeriği olur |
| Denge ve Günlük Güç | Kalksın → Journey denge hedefi | Ana kitlen değişti, Journey aynı işi yapıyor |
| Sağlam Adımlar | Kalksın → Journey denge hedefi | Aynı neden |
| Sabah Açılışı | **Kalsın**, Bugün | Kısa ve farklı |
| Masa Başı Molası | **Kalsın**, Bugün | Boyun ve Omuz Molası'nı içine alır |
| Bel ve Kalça Molası | **Kalsın**, Bugün | Kısa ve farklı |
| Kalça Açılımı | **Kalsın**, Bugün | 10 dakika; Esneme girişinde de kullanılır |
| Akşam Gevşemesi | **Kalsın**, Bugün | Kısa ve farklı |
| Boyun ve Omuz Molası | Birleşsin → Masa Başı Molası | 4 hareketinin 2'si aynı |
| Nefes Molası | Kalksın → Mind | Nefes içeriği Mind'da; Bugün'de zaten bir Mind önerisi var |

**Sonuç:** Body'de 4 kart (Evde Güç, Aktif Başlangıç, Tempo Yükselt, Dik ve Rahat), Bugün'de 5 mola. Kalan program
incelemesi de 23'ten 5 plana ve molalara iner.

Dikkat edilecekler [kod]:
- Kalkan programların fotoğraflarını Journey gün kartları kullanıyor. **Fotoğraflar silinmemeli.**
- Bugün ekranı, Journey'si olmayan kişiye bu listeden program öneriyor. Yerine "Journey'ni kur" kartı gelmeli.
- Bazı testler program adlarına bağlı; yalnız kalkan programa ait olanlar değişir.

---

## 9. Gereksiz tekrarlar

| # | Tekrar | Tek hâli |
|---|---|---|
| 1 | 17 programın hepsi ↔ Journey'nin altı hedefi | Journey ana plan; 4 kart, soru istemeyen kişi için |
| 2 | Tek bölgelik dört program ↔ bölge seçimi | Bölge seçimi |
| 3 | Beş kardiyo programı birbirinin içinde | İki program |
| 4 | Bölgesel antrenman ↔ Kendi seansım | **Tek kurucu, iki başlangıç:** "Bölgeden başla" dolu, "Boş başla" boş açılır. Hazırlanan antrenman "Seanslarıma kaydet" ile kendi seansı olur ve aynı düzenleme ekranını kullanır |
| 5 | Kütüphanedeki 25 bölge ↔ modeldeki 10 bölge | Tek bölge listesi |
| 6 | Body'deki altı kategori satırı ↔ kütüphanedeki tür çipleri | Yalnız kütüphane |
| 7 | Body'deki program şeridi ↔ ayrı Programlar sayfası | Tek sayfa |
| 8 | Aktif program hem Bugün'de hem Body'de | Bugün |
| 9 | Favoriler şeridi ↔ kütüphanedeki favoriler | Kütüphane |
| 10 | Boyun molası ↔ masa molası, nefes molası ↔ Mind | Masa molası ve Mind |

**Dört yolun yeni görevi:**
- **Journey:** "Bana plan yap." Haftalar boyu, uyarlanır.
- **Body, bölgesel antrenman:** "Bugün şunu çalışmak istiyorum." Tek seans, uygulama kurar.
- **Kendi seansım:** "Bunu tekrar yapacağım." Kaydedilmiş, kişinin düzenlediği seans; kendiliğinden değişmez.
- **Hazır programlar:** "Soru sorma, sabit bir plan ver." Dört kart.

---

## 10. Nihai Body ekranı ve aşamalar

### Ekran sırası

```
Body                                      [Kadın/Erkek]  [Liste]
( Bölge )  ( Tüm vücut )  ( Kondisyon )  ( Esneme )

                 3D model, ekranın yarısı
             parmakla döner     [Ön]  [Arka]

Bugün için: Sırt ve arka bacak. 6 gündür çalışmadı.   [Bunu seç]
-----------------------------------------------------------------
Göğüs ×   Triceps ×
Pectoralis major, Triceps brachii
[20 dakika]   [Dambıl, sandalye]
[            Antrenmanı hazırla            ]
-----------------------------------------------------------------
Seanslarım                                                     >
Hareket kütüphanesi                                    [ara]   >
Hazır programlar                                               >
```

- Süre ve ekipman **sorulmaz, dolu gelir** (profilden). Kişi isterse değiştirir. Böylece iki dokunuşla antrenmana
  başlanır: bölge, hazırla.
- "Tüm vücut" modelin tamamını yakar. "Kondisyon" ve "Esneme" seçilince model yerini kısa listeye bırakır.
- Mevcut cam tasarım, renkler ve bileşenler aynı kalır.

### Aşamalar

| Aşama | İş | Bitince elinde ne olur |
|---|---|---|
| **0. Kararlar** | Aşağıdaki sekiz karar | Net kapsam |
| **1. Kurucu** | Bölgesel antrenman kuralları, liste görünümü ve bugünkü bölge görselleriyle seçim, önizleme, kaydetme, ilgili testler | Çalışan bölgesel antrenman, modelsiz |
| **1b. Telefon denemesi** | Deneme modeli yalnız geliştirici ekranında; senin telefonun ve zayıf bir Android | 3D kararı ölçüyle verilir |
| **2. Yeni Body** | Ekran sırası, tekrarların kalkması, programların 4 karta inmesi, Bugün'deki önerinin değişmesi | Sade Body |
| **3. 3D model** | İki modelin temizlenmesi, anatomik onayın, seçim ekranına yerleştirme, zayıf telefon basamakları | Body'nin yüzü |
| **4. İçerik** | Gizli 2 hareket ve 5 yeni hareket (görsel üretimiyle birlikte) | Boş bölge kalmaz |
| **5. Bağlantı** | Journey'nin Body'yi sayması (ayrı onay), İlerleme'de aynı model | İki bölüm birbirini bilir |

3D modeli üçüncü sıraya koymam onu önemsemediğimden değil. Kurucu modelsiz de işe yarar; model kurucusuz işe
yaramaz. 1b ise en belirsiz kısmı erken ölçer.

---

## Senden beklenen kararlar

| # | Karar | Önerim |
|---|---|---|
| 1 | Body'nin girişi: Bölge, Tüm vücut, Kondisyon, Esneme | Dördü de |
| 2 | Arka omuz ve bel hangi seçimde aday olsun | Arka omuz: Omuz ve Sırt. Bel: Sırt ve Karın. Haftalık sayım değişmesin |
| 3 | Ücretsiz sınır | Seçim ve önizleme herkese açık; ilk 2 antrenman ücretsiz, sonra haftada 1. Kamera koçundaki kuralın aynısı |
| 4 | Journey, Body'deki setleri ve seansları saysın mı | Evet, ayrı aşamada |
| 5 | Program listesi | 4 kart, 5 mola |
| 6 | Model kaynağı | Önce benim modelim telefonda; yetmezse hazır paket |
| 7 | Yeni içerik | Gizli 2 hareket + 5 yeni hareket |
| 8 | Bölge başına gösterilecek anatomik adlar | Listeyi ben hazırlarım, sen onaylarsın |

---

## Doğrulanmayanlar

- 3D modelin gerçek Android ve iPhone'da hızı, ısınması ve görüntüsü.
- Modelin anatomik doğruluğu; özellikle latissimus, rectus abdominis ve kadın modelinin tamamı.
- Hazır paketin güncel fiyatı, dosya içeriği ve mobil uygulama için lisans yanıtı.
- `interactive_3d` ve `flutter_scene` yalnız belgelerinden incelendi, çalıştırılmadı.
- Kullanıcıların modeli ne kadar kullanacağı. Bunun için elimizde veri yok; çıkınca ölçülmeli.

## Kaynaklar

1. Bölgesel yağ kaybı analizi: <https://doi.org/10.5114/HM.2022.110373>
2. MuscleWiki: <https://apps.apple.com/us/app/musclewiki-app/id1096827640>
3. Fitbod kas toparlanması: <https://help.fitbod.me/hc/en-us/articles/360006269014-Muscle-Recovery>
4. Flutter `Canvas.drawVertices`: <https://api.flutter.dev/flutter/dart-ui/Canvas/drawVertices.html>
5. `interactive_3d`: <https://pub.dev/packages/interactive_3d>
6. Apple, SceneKit'in durumu: <https://developer.apple.com/videos/play/wwdc2025/288/>
7. `flutter_scene`: <https://pub.dev/packages/flutter_scene>
8. BodyParts3D lisansı: <https://dbarchive.biosciencedbc.jp/en/bodyparts3d/lic.html>.
   Kaynak satırı: "BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International"
9. Z-Anatomy: <https://github.com/Z-Anatomy/Models-of-human-anatomy>
10. Kadın ve erkek kas paketi: <https://www.cgtrader.com/3d-models/character/human-anatomy/muscle-anatomy-female-and-male-pack-with-43-exercise-animations>
11. Lisans koşulu: <https://help.cgtrader.com/hc/en-us/articles/360015124437>
12. Google, dokunma alanı: <https://support.google.com/accessibility/android/answer/7101858>
13. WCAG, dokunma alanı: <https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced>
