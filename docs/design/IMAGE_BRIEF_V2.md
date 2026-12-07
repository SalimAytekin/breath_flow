# Evenly — Görsel Yenileme Brifi (v2)

Tarih: 2026-12-07 · Amaç: 160+ görselin "hepsi aynı fotoğraf" görünümünü kırmak.
Ekran görüntüleri: `docs/design/screens/*.jpg` (gerçek yazı tipi ve mevcut görsellerle, tam boy).
Teknik ölçüler ve dosya yolları değişmedi: `docs/design/ASSET_REQUIREMENTS.md` (yol, oran, çözünürlük, metin güvenli alanı).

## 1. Sorun neden oluştu?

`ASSET_REQUIREMENTS.md` içindeki **her** prompt aynı cümleyi taşıyor: "aynı ışık sıcaklığı (~4000K), aynı palet,
aynı grenli editoryal stil, sade sıcak iç mekân, tek kişi". Sonuç: 160 görselin hepsi loş, kahverengi bir odada
tek bir kadın gibi görünüyor (`01_bugun.jpg`, `02_body.jpg`'de yan yana gelen kartlara bak). Kartlar birbirinden
ayırt edilemiyor; kullanıcı programları görselden tanıyamıyor.

## 2. Yeni kural: aileler farklı, aile içi tutarlı

Uygulamanın kendisi (koyu zemin, adaçayı/amber vurgular, Manrope) zaten tutarlılığı sağlıyor. Görsellerin
görevi **ayırt edilmek**. Bu yüzden her görsel ailesine kendi dili verilir:

| Aile | Adet | Nerede görünür (ekran görüntüsü) | Yeni dil |
|---|---|---|---|
| Sabit kartlar (`cards/`) | 7 | 01 Bugün (hero, koç, Mind), 03 Koç, 05 İlerleme (boş durum), 13 Onboarding | Yaşam tarzı editoryal; **her biri farklı mekân ve günün farklı saati** |
| Program kartları (`programs/`) | 23 | 01 Bugün "Kısa molalar", 02 Body, 09 Program detay, Bugün'deki yolculuk kartı | **Hedefe göre renk ve mekân** (tablo 3) |
| Hedef kartları (`goals/`) | 6 | 13 Onboarding hedef adımı, 02 Body filtreleri | Yakın plan, sembolik, tek nesne/detay; kişi yüzü yok |
| Kategori kartları (`categories/`) | 7 | 02 Body "Hareket türleri" | Grafik: düz renk zemin + tek siluet / hareket izi (illüstratif, fotoğraf değil) |
| Bölge kartları (`regions/`) | 25 | 02 Body "Bölgeye göre", 11 Hareket detay | Sade anatomik illüstrasyon: nötr gövde silueti, ilgili bölge adaçayı ile vurgulu |
| Öğretici hareketler (`exercises/`) | 102 | 10 Seans önizleme, 11 Hareket detay, 12 Kütüphane | **Tutarlı kalmalı** (öğretici): aynı açık gri stüdyo, tam boy, yan/önden; değişen tek şey kişi |

Öğretici görseller bilinçli olarak aynı kalır: amaç hareketi göstermek. Tekdüzeliği kıran diğer 68 dekoratif görsel.

## 3. Program kartları: hedef başına dil

| Hedef | Programlar | Mekân / ışık / renk |
|---|---|---|
| Kilo + kondisyon | active_start, tempo_up, quiet_cardio, conditioning_base, conditioning_two | Dış mekân ya da aydınlık geniş salon; sabah güneşi; enerjik hareket anı (hafif hareket bulanıklığı); sıcak amber ışık |
| Kas geliştirme | strength_start, bodyweight_strength, dumbbell_strength, lower_body | Beton/tuğla duvarlı balkon, garaj stüdyo; yandan sert ışık, belirgin gölge; nötr gri + adaçayı |
| Duruş | upright_easy, back_scapula, core_pelvis, upper_posture | Ev ofisi, kitaplık, masa yanı; gün ortası yumuşak ışık; açık krem tonlar |
| Esneklik | flexible_mobile, hip_opener, evening_unwind, morning_opener | Bitkili oda, ahşap zemin, halı; altın saat ya da akşam lambası; yeşil + sıcak sarı |
| Denge | balance_daily, steady_steps | Park, bahçe yolu, merdiven; bulutlu yumuşak dış ışık; doğal yeşiller |
| Kısa molalar | desk_break, neck_shoulder_break, low_back_hips_break, breath_break | Gerçek gündelik an: ofis masası, mutfak tezgâhı, kanepe; telefon/bardak gibi gündelik nesneler |

Kişiler: her programda farklı biri. 23 kartın toplamında yaş (20'ler–70'ler), beden, ten rengi ve cinsiyet dengeli
dağılsın; hiçbir kişi iki kartta tekrar etmesin. Çekim mesafesi de değişsin: bazı kartlar tam boy, bazıları bel üstü,
bazıları eller/ayaklar detay.

## 4. Değişmeyen teknik kurallar (her görselde)

- Görselde **yazı, logo, filigran yok** (metni uygulama çiziyor).
- Oran ve çözünürlük `ASSET_REQUIREMENTS.md`'deki gibi; dosya adı ve klasör birebir aynı (kod değişmeden yerine geçer).
- **Metin güvenli alanı:** program ve hero kartlarında başlık **sol altta** görselin üstüne biniyor (ekran
  görüntülerinde gör). Kişi ve ana nesne **sağ üst / üst yarıda** olmalı, sol alt sade ve koyulaşabilir olmalı.
- Uygulama zemini koyu (#171513). Görseller tamamen siyah olmasın; parlaklık değişsin ama alt kısım koyu zemine
  geçebilecek kadar sade kalsın.
- Abartılı kas, ter parlaması, cinselleştirilmiş poz, spor salonu makinesi, tıbbi ekipman yok.
- Ticari kullanım hakkı: üretilen her görselin kaynağını `docs/design/asset_licenses.csv`'ye yaz.

## 5. ChatGPT'ye nasıl verilir

1. Yeni bir sohbet aç. Önce şu ekran görüntülerini yükle: `01_bugun.jpg`, `02_body.jpg`, `09_program_detay.jpg`
   (gerekirse aileye göre diğerleri).
2. Aşağıdaki mesajı yapıştır.
3. Her seferinde **bir aile** iste (ör. önce 6 kısa mola + kilo/kondisyon programları), sonra diğerine geç.
4. Dosyayı WebP'ye çevirip aynı ada kaydet (ör. `assets/evenly/programs/tempo_up.webp`), uygulamayı yeniden başlat.

```
You are art-directing images for a home-fitness app called Evenly (dark UI, warm charcoal
background #171513, sage green #8FC1A1 and amber #D9A66C accents). I attached screenshots of the
real screens so you can see where each image sits and where text is overlaid.

Problem: all current images look the same (dim brown room, one woman, same light). I want each
card to be instantly distinguishable while still feeling like one app.

Rules for every image:
- No text, letters, logos or watermarks.
- Title text is overlaid at the bottom-left: keep the subject in the upper/right part and keep the
  bottom-left calm and darkenable.
- Real, diverse adults (age 20s–70s, varied body types and skin tones, women and men), plain
  activewear without logos, natural believable poses, no exaggerated muscles, no gym machines.
- Never reuse the same person, room or lighting in two images of this batch.

Now create the images for this family: <AİLE ADI>.
For each: file name, aspect ratio, one-line concept, then the image.
<Brif tablosundaki satırları buraya yapıştır: ör. 3. bölümdeki "Kas geliştirme" satırı ve
ASSET_REQUIREMENTS.md'deki ilgili oran/çözünürlük>
```

## 6. Ekran görüntüleri listesi

| Dosya | Ekran | Görsel aileleri |
|---|---|---|
| 01_bugun.jpg | Bugün sekmesi (yolculukta, koç mesajı) | yolculuk kartı (program), kısa molalar, koç, Mind |
| 02_body.jpg | Body sekmesi | yolculuk kartı, programlar, kısa seanslar, kategoriler, bölgeler |
| 03_koc.jpg | AI Koç sekmesi | coach_hero, hareket kartları |
| 04_mind.jpg | Mind sekmesi | mind_card, nefes ve ses kartları (Mind görselleri bu brifin dışında) |
| 05_ilerleme.jpg | İlerleme: kilo ve test grafikleri | progress_card |
| 06_yolculuk_haritasi.jpg | Yolculuk haritası | görsel yok (fikir için) |
| 07_kontrol_noktasi.jpg | Kontrol noktası testi | görsel yok |
| 08_seans_ozeti.jpg | Seans özeti + koç satırı | görsel yok |
| 09_program_detay.jpg | Program detayı | program kartı büyük hâli + hareket listesi |
| 10_seans_onizleme.jpg | Seans önizleme | öğretici hareket görselleri |
| 11_hareket_detay.jpg | Hareket detayı | öğretici görsel, bölgeler |
| 12_kutuphane.jpg | Hareket kütüphanesi | öğretici görseller |
| 13_onboarding.jpg | Onboarding ilk adım | onboarding_hero |
| 14_uyku.jpg | Uyku merkezi | Mind ailesi |
| 15_koc_kurulum.jpg | Kamera koçu kurulumu | koç görselleri |

Yeniden üretmek için: `flutter test tool/screenshots/capture_screens_test.dart`, ardından `python tool/screenshots/to_jpg.py` (PNG → kırpılmış JPEG).
