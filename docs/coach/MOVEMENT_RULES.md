# Hareket Kuralları, Eşikler ve Kaynaklar

> **Bu kurallar klinik olarak doğrulanmamıştır.** Eşikler literatürdeki genel ölçütler ve fizyoterapi pratiği temel alınarak önerilmiş, yalnızca **sentetik** iskelet verisiyle test edilmiştir. Sentetik testlerin geçmesi biyomekanik geçerlilik anlamına gelmez. Fizyoterapist incelemesi (kullanıcı) ve gerçek kişilerle doğrulama gerekir.
>
> Kamera; kas aktivasyonunu, eklem yükünü, ağrıyı veya doku durumunu **ölçemez**. Uygulama bunlar hakkında iddiada bulunmaz.

Kod: `lib/features/coach/engine/specs/specs.dart`. Testler: `test/coach/engine_test.dart`.

## 0. Ortak motor kuralları

| Konu | Kural | Gerekçe / belirsizlik |
|---|---|---|
| Koordinat | Yüksekliğe göre normalize 2B (x,y). z kullanılmaz. | ML Kit z değeri gürültülü; 2B açı tek kamera düzlemine izdüşümdür → **düzlem dışı hareket açıyı küçültür** (perspektif hatası). |
| Filtre | Zaman sabitli EMA, τ = 80 ms (metriklerde 80–120 ms). 500 ms boşlukta sıfırlanır. Görünürlüğü düşük nokta eski değerini korur. | Gecikme/gürültü dengesi; cihazda ayarlanmalı. |
| Güven | Gerekli noktalar `inFrameLikelihood ≥ 0,6`. | Bu değer doğruluk değildir; yalnızca eşik. Kullanıcıya yüzde gösterilmez. |
| Kadraj | Vücut yüksekliği spec aralığında (çok yakın/uzak uyarısı), görünüm kontrolü (önden/yandan). | Eşikler sentetik. |
| Kalibrasyon | Başlangıç pozisyonunda hareketsiz 1,2–1,5 sn; metriklerin **medyanı** taban alınır. | Kişinin doğal duruşu (ör. hafif baş eğikliği) sıfırlanır. |
| Taraf | Yandan çekimde görünürlüğü yüksek taraf seçilir ve kalibrasyonda kilitlenir. | |
| Tekrar | Durum makinesi + histerezis + en kısa/en uzun tekrar süresi. Yarım deneme ayrı sayılır, tekrara eklenmez. | Gürültüyle çift sayımı engeller. |
| Hata kuralı | Eşik, belirli fazlarda, en az `minDurationMs` boyunca aşılmalı; tekrar başına bir kez sayılır. | Tek kare gürültüsü hata sayılmaz. |
| İpucu | Öncelik sıralı; en az 1,8 sn aralık, aynı ipucu 6 sn'de bir; tekrar sayımı hariç. `lowConfidence` kurallar **sesli söylenmez**, sonuçta "düşük güven" etiketiyle gösterilir. | İpucu bombardımanını önler. |
| Özet | Tekrar, yarım deneme, süre, aktif süre, **takip süresi oranı** (doğruluk değil), açıklık (ROM) değerleri, sol/sağ tepe ortalaması, ortalama tekrar süresi, hata sayıları. | Ölçülmeyen şey yazılmaz. |

## 1. Boyun yana eğme (`neck_side_bend`) — önden

| Parametre | Değer | Kaynak / gerekçe | Belirsizlik |
|---|---|---|---|
| Ölçüm | Kulak hattı eğimi − omuz hattı eğimi (°), kalibrasyona göre | 2B fotogrametrik baş eğimi yaklaşımı | Kulak noktaları saç/kulaklıkla kayabilir. Baş öne eğilirse açı karışır. |
| Normal aktif açıklık | ~35–45° (gonyometrik) | Youdas JW ve ark., *Phys Ther* 1992;72(11):770-80 (servikal ROM normları, yaşla azalır) | 2B ölçüm gonyometreyle aynı değildir. |
| Tekrar girişi | ≥15° (nötrden), çıkış <11°, nötr bant 7° | Rahat açıklığın yaklaşık üçte biri; ağrısız aralıkta çalışma ilkesi | Yaşlı kullanıcıda 15° zorlayıcı olabilir → kişisel kalibrasyonlu hedef ileride. |
| Tutma | 2 sn | İçerikteki talimatla uyumlu | |
| Başlangıç | \|eğim\| < 10° | | |
| Hata: omuz kaldırma | Omuz hattı kalibrasyona göre >6° değişirse (eğilme/tutma fazında, ≥400 ms) | Klinik gözlem: yana eğilirken omzu kulağa yaklaştırma kompansasyonu | 6° sentetik; gerçek veride ayarlanmalı. |
| Hata: dönme | Burun kulak ortasından kulak mesafesinin >%28'i kadar kayarsa | Lateral fleksiyon yerine rotasyon kompansasyonu | Kafa ölçüsüne göre normalize; doğrulanmadı. |
| Durum | **Beta**, Android | | |

## 2. Squat (`squat`) — yandan

| Parametre | Değer | Kaynak / gerekçe | Belirsizlik |
|---|---|---|---|
| Ana metrik | Diz iç açısı (kalça-diz-ayak bileği) | | Kamera tam yandan değilse açı olduğundan büyük görünür. |
| Başlangıç | diz > 155° | | |
| Tekrar | 160° → ≤120° (≈60° fleksiyon) → 160°; histerezis 5°, ≥900 ms | 60° fleksiyon ≈ sandalyeye dokunma derinliği, başlangıç seviyesi için kabul edilebilir | Derinlik hedefi kişiye göre (diz sorunu, hareketlilik) değişmeli. |
| "İyi derinlik" | ≤100° (≈80° fleksiyon) | Bilgi amaçlı, zorunlu değil | |
| Hata: aşırı öne eğilme (`chestUp`) | Gövde eğimi − tibia eğimi > 20° (alt nokta ve çıkışta, ≥300 ms) | Myer GD ve ark., "The back squat: a proposed assessment of functional deficits and technical factors…", *Strength Cond J* 2014;36(6):38-48 — gövdenin tibiaya paralel olması ölçütü | **Antropometri**: uzun femur, kısa gövde doğal olarak daha fazla öne eğilme gerektirir. Kalça baskın squat bir hata değildir. Bu kural "hata" değil "ipucu" olarak sunulur; eşik doğrulanmalı. |
| Hata: topuk kalkması (`heelsDown`) | Topuk yüksekliği kalibrasyona göre ayak uzunluğunun >%18'i | | **Düşük güven**: topuk/ayak noktaları ML Kit'te gürültülüdür → sesli söylenmez. |
| Ölçülemeyen | Diz valgusu (içe kapanma) yandan ölçülemez; önden ayrı mod gerekir. Bel fleksiyonu ("butt wink") 2B'de güvenilir değil. | | Bu yüzden içerikteki "dizlerin içe kapanması" uyarısı kamera tarafından **kontrol edilmez**. |
| Durum | **Beta**, Android | | |

## 3. Sandalyeden kalkma (`sit_to_stand`) — yandan

| Parametre | Değer | Kaynak / gerekçe | Belirsizlik |
|---|---|---|---|
| Başlangıç | Oturur (diz < 125°) | | Sandalye yüksekliği değişkendir. |
| Tekrar | diz ≥160° (ayakta) olduğunda sayılır, sonra ≤120° (oturuş) beklenir; ≥800 ms | 30 sn sandalyeden kalkma testi geleneği: tam ayağa kalkış sayılır — Jones CJ, Rikli RE, Beam WC, *Res Q Exerc Sport* 1999;70(2):113-9 | Uygulama bu testi **uygulamaz** ve norm karşılaştırması yapmaz; yalnızca sayım. |
| Hata: kalça tam açılmıyor | Ayaktayken kalça iç açısı <155° (≥500 ms) | Tam ekstansiyonun fonksiyonel tamamlanması | Kamburluk/kifoz kalça açısını etkiler. |
| Ölçülemeyen | El desteği, asimetrik yüklenme (yandan), denge kaybı. | | |
| Durum | **Beta**, Android | | |

## 4. Kullanıcıya iddialar
- "Beta · doğrulanmadı" etiketi kurulum, canlı ve sonuç ekranlarında.
- Doğruluk yüzdesi, "form skoru", kalori, kas aktivasyonu gösterilmez.
- "Takip süresi oranı" açıklamasıyla gösterilir: doğruluk ölçüsü değildir.
- Bir hareketin "doğrulandı" olması için ölçüt (`coach.criteria*`): ≥15 kişi, tekrar sayımı ≥%95, hata yakalama ≥%80, yanlış uyarı ≤%10, "göremiyorum" ≤%15, fizyoterapist gözlemiyle karşılaştırma. İçerikte `validated` durumu test ile yasaklıdır (`body_content_test.dart`).

## 5. Doğrulama planı (öneri)
1. 15+ gönüllü, 3 hareket, 2 cihaz, 2 ışık koşulu; eşzamanlı referans video.
2. Fizyoterapist kör puanlama (tekrar + hata var/yok, kare kare).
3. Ölçüm: tekrar uyumu, hata duyarlılık/özgüllük, kayıp süre oranı; eşik ayarı yalnızca **eğitim** kümesinde, rapor **test** kümesinde.
4. Kayıtlar için cihaz-üstü "landmark kaydı" (görüntü değil, `PoseFrame.encode` dizisi) özelliği eklenebilir; kullanıcı açık onayı olmadan sunucuya gönderilmez.

## 6. Yeni hareket eklemek
`MovementSpec` bildirimseldir: `required` noktalar, `viewCheck`, `calibrationMetrics`, `startPosition`, `metrics` (MetricDef), `pattern` (`CyclicPattern` | `AlternatingHoldPattern`), `faults` (`FaultRule`), `romMetric`. Adımlar:
1. `specs.dart`'a spec ekle, `CoachSpecs.all` ve `byAnalyzerKey`'e kaydet.
2. `tool/content/build_body_content.py` içinde harekete `camera={"status": "beta", "view": ..., "analyzer": ..., "platforms": ["android"]}` ver.
3. İpucu/hata anahtarlarını `tool/content/evenly_strings.py`'ye (`cue.*`, `fault.*`, `rom.*`) ekle.
4. `test/coach/synthetic_pose.dart` ile sentetik test yaz. `translations_test` ve `body_content_test` eksik anahtar/spec'i yakalar.
5. Bu belgeye eşik + kaynak + belirsizlik satırı ekle.

## 7. Aile tabanlı kurallar (tüm egzersizler)

Nefes dışındaki her egzersiz `lib/features/coach/engine/specs/families.dart` içindeki bir aileye bağlıdır
(squat, lunge, menteşe, köprü, şınav, plank, çekiş, curl, omuz presi, kol kaldırma, sırayla sağ/sol, tutuş,
hareket izleme). Eşik tablosu ve fizyo inceleme sütunu: [FAMILY_RULES.md](FAMILY_RULES.md)
(`dart run tool/coach/dump_rules.dart` ile yeniden üretilir).

Kademeler:
- **Form ipuçlu sayım**: tekrar sayılır ve en az bir form kuralı uyarır.
- **Yalnız sayım**: tekrar sayılır; güvenilir form ölçümü yok.
- **Tutuş süresi**: pozisyonda kalınan süre ölçülür (plank, köprü tutuşu, esnemeler).
- **Hareket/varlık izleme**: kardiyo gibi hareketlerde yalnız hareketin sürdüğü izlenir, durunca uyarılır.

Seans içinde (`SessionPlayerScreen(coach: true)`): kamera seans boyunca açık kalır; her hareket değişiminde
analizör yeniden kurulup kalibre edilir. Tekrarlı setlerde sayım kameradan gelir, "Bitti" her zaman yedektir.
Süreli setlerde süre saatle işler; koç yalnız pozisyon ve form ipucu verir.
Hepsi **beta**: gerçek kişilerle doğrulanmadan `validated` yapılmaz (bkz. bölüm 5).

## 8. Motor 3.0 (2026-12-24)

Kameranın izlediği bütün hareketler üç boyutlu bir iskelet benzetimiyle denendi (`test/coach/sim/`, `test/coach/sim_movements_test.dart`). Her hareket 12 ayrı koşulda yapıldı: yavaş, hızlı, düşük kare hızı, titreyen algılama, 15° dönük duruş, kısa ve uzun kişi, telefonun yüksek ya da alçak olması, diğer yan. Aranan: tam tekrar sayılsın, yarım tekrar sayılmasın, doğru yapana uyarı gelmesin, ayakta duran kişi yer hareketini başlatmasın, yanlış yapana doğru uyarı gelsin.

Eski motorda 114 hareketin yaklaşık 35'i ya hiç sayılmıyor ya da başlamıyordu. Değişenler:

- **Yer hareketleri:** gövde yere paralel değilse (35°'den dik) başlamaz; sırtüstü yatmak plank sayılmaz.
- **Hız ve uzaklık:** hızlı hareket "ani sıçrama" diye atılmaz; "çok yakın/uzak" uyarısı yalnız başlamadan önce verilir. Kollar kalkınca kadraj dışına çıkacaksa önceden "geri git" denir.
- **Hareketlilik:** (kol çevirme, gölge boksu) hız yerine son bir saniyede gezilen genişlikle ölçülür.
- **Kalça çizgisi:** düşen ve havada kalan kalça ayrı uyarılır.
- **Yarım tekrar:** "biraz daha ilerle" yerine o harekete özgü cümle söylenir (`ev.cue.more.*`).

Seansın içinde (`session_player_screen.dart`, `test/evenly/coach_in_session_test.dart`):

- Koç bir hareketi sayamıyorsa set takılmaz: kişi görüldüğü hâlde 20 sn ilerleme yoksa tempo sayar; kamera açılmazsa antrenman kamerasız sürer.
- Kamera set ortasında açılınca kalınan tekrardan sayar, kapanınca tempo kaldığı yerden sürer.
- Hata düzelince bir kez "şimdi oldu" denir; sette iki kez görülen hata sonraki setten önce hatırlatılır.
- Sırayla yapılan hareketlerde (Dead Bug, Bird Dog, boyun eğme…) iki taraf tek settir.

**Sınır:** benzetim gerçek insan değildir. Işık, bol giysi, mobilya ve gerçek ML Kit hataları ancak telefonda görülür.
