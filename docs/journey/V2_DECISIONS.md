# Exercise Journey V2 — Karar kaydı

> `EXERCISE_JOURNEY_V2_PLAN.md`'nin onaylı hâline yapılan değişiklikler ve plan §9'daki K-01…K-39 ve sonradan eklenen K-40…K-44 için **uygulanan** varsayılanlar.
> Evenly bir wellness/fitness uygulamasıdır; rehabilitasyon ya da tedavi uygulaması değildir. Hassasiyet kuralları **muhafazakâr uygunluk tercihleridir**, tedavi protokolü değildir.
> Kodda tek kaynak: `lib/features/body/domain/journey_v2/clinical_rules.dart`.

## Kaynaklar

| Kısa ad | Kaynak | Not |
|---|---|---|
| ACSM-2026 | Currier ve ark., *ACSM Position Stand: Resistance Training Prescription for Muscle Function, Hypertrophy, and Physical Performance in Healthy Adults: An Overview of Reviews*, MSSE 58(4):851–872, 2026 | ACSM sayfalarına erişilemedi (403). Sayılar ikincil bir özetten alındı ([Propst, 2026](https://propstmetabolichealth.substack.com/p/the-resistance-training-guidelines)); birincil metinden doğrulanmalı. |
| ACSM-2009 | ACSM, *Progression Models in Resistance Training for Healthy Adults* | Yalnızca 2026'nın konuşmadığı progresyon ayrıntıları için. |
| Garber-2011 | ACSM Position Stand, *Quantity and Quality of Exercise* | Esneklik ve nöromotor egzersiz dozu. |
| Neal-2024 | Neal ve ark., patellofemoral ağrı için en iyi uygulama rehberi, BJSM 2024 | Diz odaklı (± kalça) egzersiz; düşük yükle başlama. |
| PAR-Q+ | Warburton ve ark. | Uygunluk taraması. |

**ACSM-2026'dan alınanlar** (ikincil özete göre)
- Hipertrofi için kas grubu başına haftada ≥10 set; doz-yanıt var, ~18–20 setten sonra getiri azalıyor.
- Kuvvet için haftada ≥2 seans.
- Tükenmeye kadar gitmek ek kazanç sağlamıyor; 2–3 tekrar rezervi (RIR) yeterli.
- Hacim eşitken yükün %30–100 1RM aralığında benzer hipertrofi verdiği bildiriliyor. Bu nedenle vücut ağırlığı ve hafif yük, yeterli eforla geçerli.
- Dinlenme süresi kazanımları belirgin değiştirmiyor.
- Öncelikli hareket seansın başına konmalı.
- Periyodizasyon, eşit hacimde üstün değil.
- En az doz: hareket başına 1 set, haftada 2 kez bile kazanım sağlıyor.

Bu bulgular "katı tekrar → set → yük sırası" yerine **esnek progresyon** kararını ve kısa dinlenmeyi süper setlerle telafi etmeyi destekler.

## Ürün kararları (kullanıcı onayı, 2026-12-10)

1. **Hareket değiştirme kapsamlıdır.** Seans öncesinde ve sırasında yapılabilir. Alternatifler dinamik olarak puanlanır; şunlar birlikte değerlendirilir: birincil ve ikincil kas, kalıp, aile, programdaki rol, hedef, ekipman, seviye, hassasiyet, seanstaki diğer hareketler, haftalık hacim.
   - İlk 3–5 alternatif gösterilir, ayrıca "Tüm uygun hareketler" seçeneği bulunur.
   - Kullanıcının seçenekleri: sadece bugün değiştir · bundan sonra tercih et · daha sık göster · programdan kaldır · atla · tercihleri sıfırla.
   - Doz yeniden hesaplanır, kopyalanmaz.
   - Güvenli alternatif yoksa yuva zorla doldurulmaz.
2. **Özel program oluşturma ekranı eklenmez.**
3. **Ağrı bildirimi.** Kullanıcı seans sırasında "ağrı" diyebilir:
   - Hareket durur.
   - Ağrısız, güvenli bir alternatif varsa önerilir; yoksa hareket çıkarılır.
   - "Göğüs ağrısı, bayılma hissi, ani nefes darlığı" gibi ciddi belirtiler sıradan zorluktan ayrılır: seans biter, güvenlik mesajı gösterilir.
4. **Tarama.** Ciddi riskli cevaplarda yalnızca C0'a düşürüp devam edilmez. Yolculuk seansları "önce sağlık profesyoneli onayı" ekranıyla durur. Kullanıcı onay aldığını beyan ederse muhafazakâr modla devam eder.
5. **Onay akışı.** Sağlık verisi saklama ve hukuki kapsam dışındaki konularda geliştirme durdurulmaz. Belirsiz olanlar güvenli varsayılan veya kapalı bayrakla yönetilir.
6. **Süre.** Seçilen süre **kesin üst sınırdır**: plan ≤ seçilen dakika + 30 sn geçiş yuvarlaması. Plandaki %110 toleransı kaldırıldı. Alt sınır %80; altında kalan seansta dürüst bir açıklama notu gösterilir.
7. **10 dakika ve çok hedef.** Bütün hedefler sığmıyorsa kullanıcıya açıkça söylenir; hedefler haftaya yayılır.
8. **Testler.** Metrikleri tutturmak için güvenlik veya program kalitesinden ödün verilmez.

## K maddeleri — uygulanan varsayılanlar

| Kod | Uygulanan varsayılan | Dayanak |
|---|---|---|
| K-01 | Hedef başına haftalık yapı: plan §4.1 tablosu (aşağıdaki gün tipleri) | Hedef özgüllüğü |
| K-02 | Haftalık set (kas grubu, büyük gruplar): C0 4–8 · C1 6–10 · C2 8–14 · C3 10–18. Kas hedefi yoksa tavanın yarısı. | ACSM-2026 (≥10, ~20'de plato); yeni başlayana düşük başlangıç |
| K-03 | Tekrar aralığı: hipertrofi 8–15 (vücut ağırlığı 8–20); kuvvet-dayanıklılık 12–20; tutma 20–45 sn | ACSM-2026 (geniş yük aralığı eşit etkili) |
| K-04 | Dinlenme: yüklü çok eklemli 75 sn · vücut ağırlığı çok eklemli 45 sn · yardımcı/izolasyon 30 sn · kondisyon iş:dinlenme oranından · mobilite 10 sn | ACSM-2026 (dinlenme belirleyici değil) → süreye uygun muhafazakâr orta değer |
| K-05 | Hedef efor RIR 2–3; seans sonu ve hareket bazlı "kolay/uygun/zor" ile yaklaşık | ACSM-2026 |
| K-06 | Kilo hedefinde kuvvet 2–3 set × 10–15, devre 30 sn iş | Garber-2011 |
| K-07 | Kondisyon iş:dinlenme: Temel 20:40 → Gelişim 30:30 → Güçlenme 40:20 | Muhafazakâr interval ilerlemesi |
| K-08 | Duruş hedefinde haftalık çekiş seti ≥ itiş seti | Yaygın pratik |
| K-09 | Esneklik: kas başına seansta ~60 sn statik (30 sn × 2); haftada ≥2 maruziyet | Garber-2011 |
| K-10 | Denge: görev başına 20–40 sn × 2–3; haftada ≥2 maruziyet (denge hedefinde her seans) | Garber-2011 (nöromotor ≥2–3 gün) |
| K-11 | Hedef bütçesi birincil %65 · ikincil %25 · üçüncül %10; ikincil için haftada ≥2 blok (≥4 dk) ya da 1 gün. Seans ≤10 dk ve ≥3 hedefte üçüncül hedef haftaya yayılır ve not gösterilir. | Ürün |
| K-12 | Ana hareket 4 hafta sabit (mezosiklus); yardımcı ve bitiriş 2 hafta | Motor öğrenme |
| K-13 | Kas + kondisyon: kondisyon düşük darbeli, kuvvetten sonra | Eşzamanlı antrenman |
| K-14 | Kapasite kademeleri plan §4.3 | — |
| K-15 | Test → başlangıç basamağı: şınav ≥15 (duvar) → +1 basamak; 30 sn otur-kalk ≥17 → squat ailesi +1; plank ≥45 sn → anti-ekstansiyon +1. En fazla +1, faz tavanı içinde. | Muhafazakâr |
| K-16 | Mat hiçbir harekette zorunlu değil; zemin hareketlerinde "önerilir". Havlu alternatifi notu. `noFloor` tercihi aynen geçerli. | Kullanıcı kararı (D2) |
| K-17 | Eklenen L1 yüklü varyantlar: goblet box squat, destekli dambıl row, hammer curl, concentration curl, dambıl kickback (+ bant curl) | D3 |
| K-18 | Aile/merdiven listesi: `exercises.json` `family` alanı + `families.json` | — |
| K-19 | **Diz:** başlangıçta (Temel faz) derin/sumo squat, lunge ailesi, skater step, wall sit ve yüksek darbe yok. Yerine quad set (izometrik), short arc quad, straight leg raise, oturarak diz ekstansiyonu, glute bridge, ayakta kalça abdüksiyonu, destekli yarım squat, sandalyeden kalkma. Temel fazdan sonra "later" hareketler yalnızca son 2 haftada rahatsızlık bildirilmemişse ve bir basamak kolayından başlanarak. **Bel:** ağır menteşe, halter row/deadlift, superman, bicycle crunch ve leg raise hiç yok. Yüklü menteşe ve yüklü squat başlangıçta yok. Bel dostu varyantlar: köprü, bird dog, dead bug, pelvik tilt, Pallof. | Neal-2024 (düşük yükle başlama); muhafazakâr |
| K-20 | Sıra: ısınma → beceri/denge → birincil çok eklemli (alt → üst) → ikincil/tek taraflı → yardımcı → core → kondisyon → soğuma | ACSM-2026 (öncelikli hareket önce) |
| K-21 | Yeni başlayanda (C0–C1) Temel faz boyunca yüksek darbe yok | Mevcut kural |
| K-22 | Isınma: genel (1 hareket) + kalıba özgü (1–2 hareket); seansın ~%15'i; ≥20 dk seansta ikinci kalıba özgü hareket | Muhafazakâr |
| K-23 | Temel fazda ana hareket 2 set (10 dk seansta 1 sete inebilir) | Mevcut |
| K-24 | Ana hareket tavanı: ≤10 dk 3 · 15 dk 4 · 20 dk 5 · 30 dk 6 · 45 dk 8 | D6 |
| K-25 | İlerleme ölçütleri aileye göre ayrı (`ProgressRule`): son 3 maruziyetin 2'sinde hedefin tamamı, bu maruziyetlerde "zor" yok, rahatsızlık yok. En az maruziyet: izolasyon/mobilite 3 · vücut ağırlığı çok eklemli 4 · yüklü çok eklemli 4 · denge 3 · pliometrik/yüksek darbe 6. İki "kolay" tek başına asla yetmez. **Hedef** (24 Aralık 2026): hedefi yapanın sonraki hedefi artış kadar yükselir; fazlasını yapan yaptığı sayıdan sürer (üst sınıra kadar); hedefi tamamlayıp "kolaydı" diyende artış iki katıdır. "Zordu" diyenin hedefi bir çentik iner (fazlasını yaptıysa yaptığının bir çentik altı); hedef en alttayken üst üste iki kez ağır gelirse önce ağırlık bir hafifler, hafifi yoksa daha kolay harekete geçilir ve orada aralığın ortasından sürülür. Hafif hafta, süreye sığmayan gün ve 14 günden kısa ara hedefi geriye almaz; süre aşılırsa önce set azalır, tekrar korunur. | — |
| K-26 | Basamak/varyant geçişinde aralığın alt sınırından başlanır; dambıllı bir üst basamakta (kutuya → goblet squat) eldeki ağırlık korunur. Sıradaki basamak kişiye uygun değilse (ör. sandalye yok) onun bir üstüne bakılır, seviye atlanmaz: duvar şınavı → dizler yerde şınav → şınav; yarım squat → squat → Tempo Squat. Ağır gelirse aynı yoldan geri dönülür | D16 |
| K-27 | Rahatsızlık işareti (cihazda, yedeğe girmez): o seansta alternatif veya çıkar; sonraki maruziyette aile bir basamak aşağı; aynı ailede 2 işarette o aile 2 hafta dinlenir ve "sağlık profesyoneline danış" notu gösterilir | Muhafazakâr |
| K-28 | Kontrol testinde ≥%15 düşüş ve aile `hold` → faz 2 hafta uzar | Ölçüm hatası payı |
| K-29 | Ara: 7–13 gün → ilk 2 seans hacim ×0,8 · 14–27 gün → 1 hafta geri + ilk 2 seans ×0,7, basamaklar 1 aşağı · ≥28 gün → 2 haftalık yeniden giriş (×0,6 → ×0,8), basamaklar 1 aşağı, kontrol testi önerisi | Detraining |
| K-30 | Planlı toparlanma yalnızca C2–C3 + (Güçlenme fazı ya da haftada ≥4 gün): 5 haftada bir. Uyarlanabilir tetikleyici: son 6 seansta tamamlama <%70. "Zor" cevabı artık hafif hafta başlatmaz, çünkü hedefi zaten her seferinde bir çentik indirir (K-25). | Kullanıcı kuralı; fizyoterapist kararı, 24 Aralık 2026 |
| K-31 | C0–C1'de planlı toparlanma yok; yalnızca tetikleyici | Denetim ek 5 |
| K-32 | İlk yüklü maruziyette "RIR 2–3 hissettiren ağırlığı seç" | Pratik |
| K-33 | Yük artışı: dambılda evdeki bir sonraki ağırlık (bir kez sorulur; bilinmiyorsa kilo söylenmez, +2 kg varsayılır), aralığın altından. Geçiş anı sıçramanın büyüklüğüne göre hesaplanır (Epley): ayakta ve kalçadan hareketlerde vücudun kaldırılan kısmı yüke eklenir, orada küçük artış 12 tekrarda; omuz ve kolda 10 → 12 kg için 16 tekrar gerekir. Gereken tekrar üst sınırı aşıyorsa önce K-40. Hafif haftada ağırlık artmaz. Öneriye rağmen 4 kez aynı ağırlıkta kalanın daha ağırı yok sayılır. Halter +2,5 kg (≤%10); orada da 4 önerinin ardından, seansı tamamlayıp "zordu" demeyenin tekrarı daha önce yaptığı sayıdan birer birer artar (en çok hareketin kendi dozunun iki katı; yavaş iniş ve bekleme eklenmez), ağırlık artınca kendi aralığına döner. | ACSM-2009 (%2–10), Epley 1985; fizyoterapist onayı, 24 Aralık 2026 |
| K-34 | Düşük enerjili seans progresyona sayılmaz | Gürültü azaltma |
| K-35 | Kamera ROM/form verisi ikincil sinyal bile değil, ta ki hareket `validated` olana kadar | Kullanıcı kararı |
| K-36 | Kamera doğrulama çalışması ayrı tutulur (bu işin kapsamı dışında) | Kullanıcı kararı |
| K-37 | Tarama (7 soru, PAR-Q+ birinci sayfası temel alınarak sadeleştirildi): ciddi riskli cevaplarda seanslar durur ve önce sağlık profesyoneli onayı istenir; diğer "evet"lerde muhafazakâr mod | Kullanıcı kararı |
| K-38 | Gebelik/doğum sonrası, yakın cerrahi ve akut ağrı tarama sorusunda "evet" → muhafazakâr mod + profesyonele danışma önerisi; seanslar durmaz | Muhafazakâr |
| K-39 | Diz hassasiyetinde squat/sumo/skater: K-19 | — |
| K-40 | Daha zor basamağı ya da uygun ağırlığı kalmayan ana ve yardımcı harekette sıra: tekrar 20'ye kadar (her taraf ayrıysa 15; hareketin kendi dozunun en çok iki katı) → 3 saniyede iniş → iniş ve 1 saniye bekleme. Her biçim aralığın altından başlar; iki kez ağır gelirse önceki biçime dönülür. Core, süreli, darbeli ve zaten yavaş (≥6 sn) hareketlerde ve muhafazakâr modda uygulanmaz (core'da yalnız tekrar uzar) | Fizyoterapist onayı, 24 Aralık 2026 |
| K-41 | Hazır olan (K-25) fazın seviye tavanını beklemeden kendi ailesinde bir basamak çıkar ve orada kalır. Hariç: yeni başlayanın ilk 4 haftası, son 14 günde ağrı bildirimi, uzun ara dönüşü, muhafazakâr mod. Güvenlik elemesi (K-19 vb.) her zaman önce gelir | Fizyoterapist onayı, 24 Aralık 2026 |
| K-42 | "Düzenli egzersiz yapıyorum" + haftada 1–2 gün: sporcu kademesinden (C2) başlar; "neredeyse hiç" diyen önceki gibi. Hiç hareket etmeyenin ilk haftalarında quad set ve düz bacak kaldırma yalnız diz hassasiyetinde ya da muhafazakâr modda gelir | Kullanıcının verdiği yetkiyle, 25 Aralık 2026; fizyoterapist gözden geçirecek |
| K-43 | Bitiriş bölümü: haftalık kas hacmi sınıra dayandığı için seans, seçilen sürenin %80'ine varmıyorsa kalan süre gövde, sıçramasız tempo ve esneme ile dolar (hedefe göre sıra; kas hedefinde önce kol, omuz yanı ve baldıra birer set). Hiç hareket etmeyenin Temel fazında ve muhafazakâr modda %60, toparlanma gününde %50 yeter. Son seansları zor bulana eklenmez; süre aşılırsa ilk bu bölüm kısalır; ilerleme testine ve haftalık yapı tahminine girmez | Kullanıcının verdiği yetkiyle, 25 Aralık 2026; fizyoterapist gözden geçirecek |
| K-44 | Yolculuk sonraki seansa yalnız seansın en az yarısı yapıldıysa geçer; daha azı yarım seans olarak geçmişe yazılır ve aynı seans yeniden gelir | Kullanıcının verdiği yetkiyle, 25 Aralık 2026 |
| K-45 | Planı düzenlemek (gün, süre, ekipman, ikinci hedef) haftayı ve kayıtları sıfırlamaz; yalnız ana hedef değişince yolculuk baştan başlar ve ekranda söylenir | Kullanıcının verdiği yetkiyle, 25 Aralık 2026 |
| K-46 | Ortak performans: ağırlıklı hazır programın hedefi haftalık yüzdeyle değil, aynı hareketin bütün akışlardaki doğrulanmış kayıtlarıyla belirlenir (K-33 ve K-40 hesabı). Tek ağır set denemedir, normal ağırlık olmaz. Ağrı bütün akışlarda yazılır (yalnız cihazda); o hareket 14 gün artmaz, sonra da yeni, ağrısız ve başarılı bir çalışma gerekir. Yarım, tek setlik, doğrulanmamış ve kaynağı bilinmeyen kayıt ne artırır ne düşürür; aynı gün tek çalışma sayılır. Elle seçilen ağırlık önceliklidir. Programdan set silinmez | Muhafazakâr; ürün kararı (27 Aralık 2026) |
| K-47 | Hazır programda diğer hareketler: vücut ağırlığı, core, bant, kardiyo ve taşıma programın kendi haftalık basamaklarını kullanır; sıradaki basamağa eldeki hedef tamamlanınca ve haftada en çok bir kez geçilir, kaçan artışlar toplanmaz. "Zordu" ya da iki kez yetişememe bir basamak indirir (en az başlangıcın %80'i). Dengede iki başarılı çalışma sonrası +5 sn / +1 tekrar, en çok 40 sn. Esneme, eklem, nefes ve tek seanslık programlarda doz sabittir. Taşımada ağırlığın arttığı gün süre artmaz. "Nasıl geçti?" cevabı ek artış getirmez | Muhafazakâr; ürün kararı (27 Aralık 2026) |
| K-48 | Kişisel plan, aynı hareketin hazır programda ve kendi seansında yapılan karşılaştırılabilir çalışmalarını yalnız hedef ve ağırlık için kullanır. Hareket seçimi, basamak, set sayısı, haftalık dağılım ve toparlanma yalnız planın kendi kayıtlarından çıkar. Süre sınırı aşılırsa set değil, ortak performanstan gelen fazla tekrar kırpılır. Planın yeni getirdiği hareket son 14 günde başka akışta yapıldıysa oradan sürer | Ürün kararı (27 Aralık 2026) |
| K-49 | Kendi seansında set, tekrar, ağırlık ve sıra kendiliğinden değişmez. Doğrulanmış çalışmalara göre tek satırlık isteğe bağlı öneri gösterilir: ağırlık ya da tekrar, ikisi birden değil. Ağrı beklemesinde, uzun aradan sonra ve kişi zaten fazlasını seçtiyse öneri çıkmaz | Ürün kararı (27 Aralık 2026) |
| K-50 | Tek kolla ya da tek bacakla yapılan dambıl hareketinde, evdeki bir sonraki ağırlığa geçmek için gereken tekrar taraf sınırına (15) takılmaz; iki taraflı hareketlerdeki gibi en çok 20'dir (10 → 12 kg için 16). Gereken tekrar 20'yi aşıyorsa ya da daha ağır dambıl yoksa K-40 aynen sürer: her taraf 15, sonra yavaş iniş. Üç akışta da geçerlidir | Kullanıcının onayı (28 Aralık 2026) |
| K-51 | Hazır programda bir hareket kendi dinlenme süresini taşıyabilir (`rest`); yoksa programınki geçerlidir. Dambılla Güç yenilendi: ana hareketler haftada iki kez, ana hareketlerde 90 sn, tek taraflı ve kol/omuz hareketlerinde 60 sn, haftada 40 set, bant gerekmez | Kullanıcının onayı (28 Aralık 2026) |
| K-52 | Body tek seans hazırlar: Bölgesel (1–3 bölge), Tüm Vücut, Kondisyon, Esneme ve Mobilite. Ekipman bir seçim değil, süzgeçtir; bu seans için değiştirilebilir. Uygun hareketi olmayan bölge sessizce düşmez, nedeni ve işe yarayan seçenek yazılır; süre aynı hareketleri tekrarlayarak doldurulmaz. Havlu, sağlam destek ve bant bağlama yeri varsayılmaz, sorulur. Dört giriş tek erişim noktasından geçer; 1 Ocak 2027'den beri her derlemede açıktır (K-67), yalnız geliştirme ve test sürümünde hak tüketmez | Kullanıcının onayı (28 Aralık 2026) |
| K-53 | Program listesinde üç hedef kartı: Kondisyon (başlangıç ve orta), Dik ve Rahat, Esnek ve Hareketli; Body ve İlerleme aynı listeyi açar. Diğer programlar silinmedi; kişinin başladığı program listesinde kalır. Bugün'de dört mola: Sabah Açılışı, Masa Başı (yapıldıysa Boyun ve Omuz), Bel ve Kalça, Akşam Gevşemesi. Hazırlanan seans Seanslarım'a ısınması, sırası, dozu ve hareket başına dinlenmesiyle kaydedilir; kayıt performans üretmez ve mevcut özel seans hakkına tabidir | Kullanıcının onayı (28 Aralık 2026) |
| K-54 | Journey, diğer akışlarda gerçekten yapılan kuvvet setlerini okur: (1) Bir günde en az iki gerçek set genel arayı böler; mola, nefes, esneme ve kondisyon bölmez. (2) İki haftadan uzun arada yalnız yapılan hareketin kendisi (aynısı ya da ailedeki daha zoru, daha hafif olmayan ağırlıkla) dönüş kuralından çıkar; kısa arada aynı bölge yeter. (3) Haftalık üst sınıra son 7 günün bütün gerçek setleri bir kez girer; sınırı aşan bölgenin setleri azalır ya da yerine günün başka bölgesinden hareket gelir, en çok ek çalışma kadar. Gün, sıra, tamamlanma, artış eşikleri ve ağrı kuralları değişmez. Kayıt yazılmaz; ayrı anahtarla kapanır (`EVENLY_SHARED_LOAD=false`); 1 Ocak 2027'den beri her derlemede açıktır (K-67). Açıkken K-48'in set sayısı ve toparlanma sınırı bu üç noktada gevşer | Kullanıcının onayı (28 Aralık 2026) |
| K-55 | Bölgesel kuvvet: (1) Araç tercihi yalnız o seans içindir: Otomatik, Sadece dambıl, Sadece halter, Sadece bant, Vücut ağırlığı, Özel; ana bölümde, değiştirmede, kolaylaştırmada, Seanslarım kaydında ve yarım seansta korunur, profil değişmez. Tüm Vücut yalnız bu filtreyi paylaşır; dozu ve dinlenmesi aynıdır. (2) Bölgeyi yalnız doğrudan hareket karşılar. Yardımcı katkı (şınav ya da presle triceps, çekişle biceps) açıklanır, kişi kabul ederse girer ve doğrudan set sayılmaz. Yalnız kalçadan eğilme çalışması kaldıysa arka bacak, yalnız Y-T-W kaldıysa sırt ve omuz ayrı ayrı karşılandı denmez. (3) Aynı hareketin iki basamağı (şınav, plank, köprü, squat, öne eğilme, aynı çekiş) bir seansta yan yana gelmez; Tüm Vücut'ta da. (4) Halter dambılın önüne yalnız halter olduğu için geçmez. (5) Temel harekette 2 set, düzenli çalışanda 3; büyük hareketlerde 90, diğerlerinde 60 sn dinlenme. Süreyi doldurmak için set ya da hareket eklenmez; seans kısa kalır ve nedeni yazılır. Son 7 günde yeterince çalışılan bölgede yalnız temel hareket kalır. Journey, ağırlık ilerlemesi ve katalog değişmez | Kullanıcının PDF kararı (28 Aralık 2026) |
| K-56 | İçerik kapanışı: (1) Tek süre hesabı oynatıcının geçirdiği süredir: iki tarafı ayrı yapılan her set için 5 sn taraf değişimi de sayılır. Seçilen dakika sınırı gerçek süreye uygulanır; Yolculuk ve bölgesel seçim kuralları değişmez, bazı seanslarda set sayısı ya da son hareket süreye göre değişir. Program kartı haftanın süre aralığını, sayfası sıradaki seansın süresini ve gerçek ihtiyaçları (sandalye, kapı kasası, duvar, yer, havlu) yazar. (2) Havlu: "yok" denirse Yolculuk ve programlar havlu isteyen hareketi kendiliğinden vermez. Hiç sorulmadıysa kart ihtiyacıyla kalır; Yolculuk önizlemesi havlu gerektiğini baştan yazar, "Havlum yok" ile çıkarılır ve geri alınır. (3) Masa Başı yapıldıysa listeden çıkar, yerine Boyun ve Omuz gelmez (K-53'ün bu maddesi değişti). (4) Tek hareket uygunsa adı, seti ve süresi yazılır. (5) Pozu yanlış kareler gösterilmez; doğru karesi olmayan `wall_plank` yer tutucuyla çizilir | Kullanıcının PDF kararı (28 Aralık 2026) |
| K-57 | Ağırlık artışı: (1) Kilosu yazılı çalışmada "Zordu" tek başına düşürmez: setlerin hepsini yapan aynı kilo ve tekrarda kalır; hedef ancak tekrarlar iki kez üst üste eksik kalınca iner, aralığın altındayken ağırlık bir hafifler (K-25'in ağırlıklı hareketteki yerini alır; kilosu yazılmamış ve ağırlıksız harekette K-25 aynen sürer). (2) Küçük adımlı dambılda takılmaz: hak edilince evdekilerden en çok %10 fazlası olan ve yaptığı tekrara göre (Epley) aralığın altını yapabileceği en ağırına geçilir; adım büyükse K-33 gibi bir sonraki dambıl. (3) Halterde aynı hesap 2,5 kg'lık adımlarla: 60 kg → 65 kg. 25 kg'dan hafif barda +2,5 kg %10'u aştığı için önce gereken tekrara çıkılır, sonra artar (eskiden hiç artmıyordu); yavaş iniş eklenmez. | Kullanıcı (fizyoterapist) kararı, 29 Aralık 2026; ACSM-2009 (%2–10), Epley 1985 |
| K-58 | Başlangıç kilosu ayrı bir denemeyle değil, antrenmanın içinde bulunur (isteğe bağlı 0–3 setlik deneme akışı kalktı): (1) İlk set hazır kiloyla başlar: 22 dambıl hareketinde ihtiyatlı referansı (`StartRules`) aşmayan en ağır ev dambılı, halterde boş bar. Evdeki en hafif dambıl referanstan ağırsa K-59. (2) Set bitince, dinlenirken tek soru: "6 kg nasıl geldi?" Çok hafif (10+ tekrar daha): büyük kaslarda en çok %50, küçük kaslarda 1 kg (halterde 2,5 kg) artar. Biraz hafif (5–9): alt vücut %25, üst vücut %20, izolasyon %15, en çok 2,5 kg. Tam (2–4): kilo bulundu. Ağır: önceki hafif kiloya, yoksa bir hafife iner; ağır gelen kiloya yeniden çıkılmaz, aradaki kilolar ortadan denenir. (3) Üst dambıl sınırdan büyük bir adımsa kendiliğinden verilmez, tekrar artar; isteyen tek dokunuşla dener ve o kilo da sorulur. (4) Bu setler gerçek settir, kendi kilosuyla kaydedilir. Soru "Tam"da ya da en geç 3 antrenmanda biter; sonrası ilerleme motorunundur (K-57). Kilosu bilinen harekette, ısınmada ve düşük enerjili günde soru gelmez. (5) Bir sonraki antrenman son cevabın kilosuyla başlar; o hareketin daha yeni bir kaydı varsa o geçerlidir. (6) Kişi kiloyu her yerde kendisi değiştirebilir. Dambıl ve bar tanışmada bir kez, istenirse sorulur (0,5 / 1 / 2 / 2,5 kg adım) | Kullanıcının (fizyoterapist) onayı, 29 Aralık 2026 |
| K-59 | Herkes ilerler, kilo kişinindir: (1) Hedefi tamamlayıp "Zordu" diyen aynı hedefi bir kez daha yapar; yine tamamlarsa hedef artar, aralığın tepesinde ağırlık ya da sıradaki hareket gelir. Kişisel planda da hazır programlarla aynı kuraldır; ağırlıklı, ağırlıksız ve süreli harekette geçerlidir (K-25'in "Zordu bir çentik indirir" ve K-57'nin "aynı kilo ve tekrarda kalır" maddesinin yerini alır). Hedef yalnız tekrarlar eksik kalınca iner. Kondisyon ve sıçramada "Zordu" diyen hareketi değiştirmeden sürdürür, kendiliğinden sıçramalı harekete geçirilmez. Hafif haftanın küçük hedefi ve yeni ağırlığın ilk günü ikinci kez sayılmaz; ağrı kuralları (K-27, K-46) aynıdır. (2) Evdeki bütün dambıllar referanstan ağırsa ilk set en hafifiyle başlar, uyarı yazılmaz. (3) Kişi kilosunu sabit tutar, artırır ya da düşürür; plan seçtiği kilodan sürer | Kullanıcının (fizyoterapist) kararı, 29 Aralık 2026 |
| K-60 | Süre: (1) Tanışmada süre hedefe göre hazır seçili gelir: kas 45 dakika (neredeyse hiç hareket etmeyende 30), kilo ve kondisyon 30, diğerleri 20; seçim kişinindir, seansı açınca o gün için kısaltılır ya da uzatılır. (2) Kas hedefinde 30 dakikadan uzun planda haftanın diğer günleri en çok 30 dakikalık yapıyla tahmin edilir: önceden diğer günlerin aslında yapılmayan dolgu hareketleri de sayıldığı için bugünün bacak ve sırt setleri kesiliyor, 45 dakika bazı kaslara 30 dakikadan az set veriyordu (64 örnek planın 30'u; düzeltmeden sonra 0). Haftalık üst sınırlar (K-02) aynı; sınırın %25 üstüne çıkan kas-hafta %0,3'ten %1,1'e çıktı, çoğu her bacak hareketinde sayılan kalçadır. (3) Isınma ve soğuma önizlemede tek düğmeyle kapanır, seçim bütün seanslarda sürer; seansta "Isınmayı atla" ve "Soğumayı atla" vardır, atlayanın antrenmanı yarım sayılmaz | Kullanıcı kararı, 29 Aralık 2026; vakti az olana genel ısınma yerine harekete özgü hafif setler önerilir (Iversen 2021) (K-61); soğumanın toparlanmaya etkisi küçük (Van Hooren ve Peake 2018); fizyoterapist gözden geçirecek |
| K-61 | Hazırlık seti: ısınmayı kapatan ya da baştan atlayan kişi ilk büyük ağırlıklı hareketi (squat, kalça, lunge, itiş, çekiş) asıl setlerden önce bir kez hafif yapar: evdeki dambıllardan yarıya en yakını, halterde boş bar, en çok 8 tekrar, sonra 30 saniye ara (halterde 60). Yarıya yakın dambıl yoksa bacak hareketi ağırlıksız yapılır; itiş ve çekişte hazırlık olmaz. Seansta bir kez gelir, "Hazırlığı atla" ile geçilir, kilosu değiştirilebilir. Kayda, set sayısına, rekora, ilerlemeye ve kilo sorusuna girmez. Aynı bölge daha önce ağırlıksız çalıştıysa, çalışma kilosu zaten ihtiyatlı ilk kilo kadarsa ya da yarım seansa dönüldüyse gelmez | Kullanıcı kararı, 29 Aralık 2026; harekete özgü hafif set önerisi Iversen 2021; yarı kilo, 8 tekrar ve ara süreleri uygulamanın seçimidir, fizyoterapist gözden geçirecek |
| K-62 | Aleti olmayanlar için altı hareket: havluyla ve sırt çantasıyla biceps curl, sandalyede pike şınavı, su şişesiyle lateral raise, sırt çantasıyla shoulder press, tek ayakla parmak ucuna yükselme. Görselleri gelene kadar gizlidir. Havlu eskisi gibi sorulur; sırt çantası ve şişe her evde var sayılır, seansın üstünde "Gerekenler" diye yazılır, "Vücut ağırlığı" seçimine girmez. Asıl aleti (dambıl; bicepste halter ve bant da) olan kişiye bunlar kendiliğinden verilmez. Aynı seansta havluyla ve çantayla curl, iki pike ya da iki calf raise birlikte gelmez. Ölçüm: ekipmansız kas hedefinde omuz haftada 3,8 setten 11,3'e çıkar (`docs/review/EKIPMANSIZ_ALTI_HAREKET.md`) | Kullanıcı kararı, 29 Aralık 2026: "Altı hareketi ekle"; metinler fizyoterapist okumasını bekliyor |
| K-63 | Odak bölgesi: hedefleri arasında kas geliştirmek ya da kilo vermek olana, ekipmandan sonra "Özellikle odaklanmak istediğin bölgeyi seç" sorulur (göğüs, omuz, kol, karın, sırt, bacak, kalça; en çok üç; seçmeden "Dengeli çalışayım"). Tek bölgede o kas haftada 3, birden çok bölgede 2'şer set artar; kol pazı ve triceps, bacak ön ve arka bacak olarak ayrı sayılır. Set seçilen sürenin içine girer: yer gerekirse önce bitiriş bölümünden, sonra haftalık alt sınırının rahat üstündeki kaslardan alınır. O kasa hareket olmayan günlere (3 günlük planda pazı, triceps) iki setlik hareket eklenir. Kalçada set değil kalçaya özel hareket (köprü, yana açış) artar. Temel fazda sabit doz kuralının (K-23) tek istisnasıdır; muhafazakâr modda ve son seansları ağır bulanda ek set verilmez. Ekrandaki set sayıları motorun o kişi için kurduğu ilk iki haftadan hesaplanır. 1 Ocak 2027'den beri her derlemede açıktır (K-67); K-62 hareketleri görselleri gelene kadar gizli kalır | Kullanıcı kararı, 29 Aralık 2026 ("diğerlerine okeyim", "Ekranı kodla"); ölçüm `test/evenly/focus_test.dart` |
| K-64 | Dönen figür kişinin cinsiyetine göre kadın ya da erkektir; ekranda değiştirme düğmesi yoktur. Cinsiyet, deneyim adımının sonunda herkese sorulur (figür açıkken); zorunlu değildir, boş bırakan ya da belirtmek istemeyen erkek figürünü görür. Cevap "Vücut bilgilerim"deki aynı alana yazılır (rıza yoksa yalnız telefonda, Analytics'e gitmez) ve kalori tahminine girer; plana ve set sayısına girmez. Tanışmadaki isteğe bağlı vücut bilgileri adımında yeniden sorulmaz (1 Ocak 2027 birleştirmesi) | Kullanıcı kararı, 30 Aralık 2026 (düğme kalksın, figür cinsiyetten gelsin); sorunun yeri Claude'un seçimi |
| K-65 | "Bölge Bölge Çalış"ta bölge kartlarının, İlerleme'de kas çubuklarının yerini dönen vücut alır. On bölge ayrı dokunulur (kolun önü ve arkası, bacağın önü, arkası ve baldır); vücut düğmeyle de çevrilir. İlerleme'de ışık haftalık sete göredir ve yalnız çalışmayı gösterir: kasın büyüdüğü söylenmez, vücudun şekli değişmez. Dokunulan bölgede haftalık set, en çok gelişilen hareket ve son setler ağırlıklarıyla yazılır; "Tüm geçmişi gör" gün gün hepsini açar. Bölgeye yalnız yardım eden hareket "yardımcı oldu" diye ayrılır. İlk hafta dolmadan ortalama değil toplam yazılır. Kaydı olmayan kişi vücudu karanlık değil olduğu gibi görür. Dar, kısa ekranda, büyük yazıda ve ekran okuyucuda liste kalır | Kullanıcı isteği ve onayı, 30 Aralık 2026; ışığın hesabı ve ilk gün görünüşü Claude'un önerisi |
| K-66 | İlerleme'de vücut, en çok gelişen hareketin hemen altındadır. Antrenman sonu ekranında vücudun parlaması denendi, kullanıcı istemedi ve kaldırıldı; kullanıcı istemeden o ekrana konmaz | Kullanıcı, 30 Aralık 2026 |
| K-67 | Yeni Body (K-52), ortak yük (K-54), odak bölgesi ve dönen vücut (K-63…K-65) her derlemede açıktır, mağaza sürümünde de. Kurulan seanslar mağaza sürümünde öbür antrenmanlar gibi kamera, misafir ve kalori hakkından düşer; Premium kuralları değişmez. Bölgesel seansın ücretsiz mi Premium mu olacağı ayrı karardır, şimdilik herkese açıktır | Kullanıcı, 1 Ocak 2027: "onlar görünsün releasede de"; hakların harcanması Claude'un önlemi |

## Bayraklar (varsayılanlar)

| Bayrak | Varsayılan | Neden |
|---|---|---|
| `journeyEngine` | Yeni yolculuk: `v2`; devam eden V1 yolculuğu: `v1` (kullanıcı "planı güncelle" diyene kadar) | Geçiş güvenliği |
| `painFlagsInBackup` | **kapalı** | Sağlık verisi; hukuk görüşü gelene kadar yalnızca cihazda |
| `screeningInBackup` | **kapalı** | Sağlık verisi; sonuç yalnızca cihazda, cevaplar hiç saklanmaz |
| `cameraEvidence` | açık ama yalnızca `validated` (bugün 0 hareket) | K-35 |

## Uygulama notları (A2–A4, V2 motoru)

Kod: `lib/features/body/domain/journey_v2/` (`v2_engine.dart`, `day_types.dart`, `dose.dart`,
`families.dart`, `progression.dart`, `recovery.dart`, `capacity.dart`, `clinical_rules.dart`, `screening.dart`).

- **Merdivenler ayrı dosyada tutulmaz.** Aile = içerikteki `family`; merdiven = aynı ailenin
  seviyeye ve `easier/harder` bağlarına göre sırası. Yeni hareket eklemek merdiveni otomatik uzatır.
- **İki geçiş.** Yapı (hangi yuvalar, kaç set) geri bildirimden bağımsız taban dozla süreye
  sığdırılır; ilerleme, toparlanma, ara dönüşü ve düşük enerji yalnızca doza/basamağa uygulanır.
  "Kolay/zor" cevabı hareket sayısını değiştirmez. Düşük enerji en son uygulanır (aynı hareketler, 1 set az).
- **Ana hareket aileleri sabittir** (yüklü ekipmanı olanda yüklenebilen aile önce, ör. RDL > köprü);
  değişim merdivende olur. Yardımcı/core/kondisyon aileleri 2 haftada bir, aynı seviyedeki kardeş
  varyant 4 haftada bir döner. Tek varyantlı yuvada hareket uzun süre aynı kalabilir (bilinçli).
- **Yeni gelen aile** kullanıcının bugünkü seviyesinden başlar: son 6 seansın yarısı "zor" ise
  en alttan; kolay basamağı olmayan ve zor gelen aile önce başka aileyle değiştirilir.
- **Kesme önceliği:** günün ilk üç yuvası → ikincil hedefin ilk yuvası → şablonun kalanı → üçüncül
  hedef → ek blok yuvaları → uzatmalar. Bugün planlanan hedef bloğundan hiçbir şey sığmazsa not gösterilir.
- **Süre:** üst sınır seçilen dk + 30 sn (kesin). %80'in altında kalan her seansta açıklama notu var.
  Devre günlerinde ana hareket tavanı +1 (kısa hareket, 15 sn dinlenme).
- **Set:** C3 kas hedefinde Temel fazda ana hareket 3 set; Temel fazda ek set yalnız C2–C3'te ve en çok 3.
  Kondisyon: C2–C3 Temel fazda 3 tur ve aralıklar bir basamak ileriden (30:30).
- **Toparlanma:** planlı toparlanma yalnız C2–C3 ve (Güç fazı ya da ≥4 gün). Uyarlanabilir toparlanma
  (son 6 seansın ≥%50'si zor ya da tamamlama <%70) tetiklendikten sonra pencere sıfırlanır ve en az
  3 hafta yeniden tetiklenmez. Toparlanmada 3+ setli hareket 1 set azalır, hedef aralığın altına iner.
- **Karşılaştırma metriği değişikliği:** geri bildirim monotonluğu artık hareket bazında ölçülür
  (aynı hareket: set×doz azalmaz; farklı hareket: seviye düşmez). Üst basamağa geçişte doz aralığın
  altından başladığı için toplam tekrar düşebilir; bu kolaylaşma değildir. V1 sonucu değişmedi (0).

## Uygulama notları (A5–A11)

- Yeni yolculuklar `journey.engine = v2` ile başlar; bayrağı olmayan (devam eden) yolculuklar V1'de kalır.
- Hareket kaydı (`xlog`, 2000 sınırı) ve tercihler (`xprefs`) hesap yedeğine gider; rahatsızlık işareti ve tarama sonucu yalnızca cihazda kalır, geri yüklemede korunur.
- Tarama: ciddi cevap → onay beyanına kadar seans yok; beyan sonrası ve diğer evetlerde muhafazakâr mod. Soru cevapları saklanmaz.
- Seans içi ağrı: ciddi belirti → seans güvenlik mesajıyla biter; olağan → başka aileden, daha zor olmayan alternatif ya da çıkarma.
- Değiştirme: ilk 5 + tümü; kapsamlar bugün / tercih / daha sık / çıkar; atla; sıfırla. Doz yeni harekete göre yeniden hesaplanır ve süre sınırına sığdırılır.
- Kamera sayımı (A9) karar verisi değildir.
- Sonuç raporu: `docs/review/JOURNEY_V2_REPORT.md`.
