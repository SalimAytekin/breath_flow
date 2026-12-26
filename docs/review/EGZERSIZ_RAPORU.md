# Evenly: egzersizler, programlar ve kişisel plan

Tarih: 26 Aralık 2026. Kaynak: uygulamanın `feat/journey` dalındaki içerik dosyaları ve plan motoru. Bu bir inceleme raporudur; uygulamada hiçbir şey değiştirilmedi.

**İçindekiler**

1. En önemli sonuçlar
2. Uygulama kimin için, hangi kurallar var
3. Sayılarla hareketler
4. 134 hareket tek tabloda
5. AI koç (kamera)
6. Kişisel plan nasıl kurulur
7. Kişisel plan nasıl ilerler
8. Ölçümler: plan gerçekte ne veriyor
9. Bilinen sorunlar
10. Taslak öneri: kalsın, düzelsin, çıksın, eklensin
11. ChatGPT'ye sorulacaklar ve hazır mesaj
12. Ek A: 134 hareketin tam kartı
13. Ek B: 24 hazır program, hafta hafta
14. Ek C: 11 örnek kişinin planı

**Nasıl okunmalı?** Karar için 1–11. bölümler yeter. Bir hareketin talimatı gerekince Ek A'ya, bir programın içi gerekince Ek B'ye, planın gün gün hâli gerekince Ek C'ye bakılır. Parantez içindeki `kod_adı` hareketin uygulamadaki kimliğidir; önerilerde bu kimlik kullanılmalıdır.

**Bu rapor kütüphane değişikliğinden önceki hâli anlatır.** Güncel hareketler, onay listesi ve yeni taslaklar: `EGZERSIZ_KUTUPHANESI_SON.md`. Program ve plan bölümleri (6–8, 13, 14) için hâlâ bu dosyaya bakılır; plan sayıları eski kütüphaneyle ölçüldü.

**Güncelleme (26 Aralık 2026):** 1. bölümdeki 3. madde (P-2, atlanan ara basamaklar) ve 9. maddenin tekrar kısmı (P-7, halterde takılma) düzeltildi. Aşağıdaki tablolar ve örnek planlar düzeltmeden önceki hâli gösterir.

**Sayılar nereden geliyor?** Hareket ve program bilgileri doğrudan içerik dosyalarındandır. Planla ilgili sayılar, uygulamanın gerçek plan motoru 1.770 farklı kullanıcı kurulumuyla 16 hafta çalıştırılarak alındı. Bunlar bilgisayarda denenen örnek kişilerdir, gerçek kullanıcı değildir.

## 1. En önemli sonuçlar

Önem sırasına göre. Kanıtları 8. bölümde.

1. **Dambılı olmayan kişide plan 9–16. haftalar arasında ilerlemeyi bırakıyor.** Hedeflerini tutan örnek kişilerde 9. haftadan sonra yenilik hızla azalıyor, 17. haftadan sonra neredeyse bitiyor: aynı hareket, aynı tekrar. Sandalye ve mat bunu yalnızca birkaç hafta geciktiriyor. Kilo hedefinde plan 26 haftaya kadar sürüyor. Nedeni, zor hareketlerin bitmesi: ekipmansız squat Tempo Squat'ta, köprü tek bacak köprüde, plank normal Plank'te bitiyor.
2. **Haftada 2–3 gün çalışan kas hedefli kişiye doğrudan kol hareketi hiç gelmiyor.** Dambılı olsa da gelmiyor. Kilo hedefinde haftada 5 günde bile gelmiyor. Biceps ve triceps yalnızca çekiş ve şınavdan dolaylı çalışıyor.
3. **Ekipmansız yeni başlayan çok büyük sıçrıyor.** “Ekipman yok” diyen, hiç hareket etmeyen kişi hedeflerini tutarsa 4 hafta duvar şınavı yapıyor, 5. haftada doğrudan yerde tam şınava geçiyor. Dizler yerde şınav atlanıyor. Squat'ta da yarım squattan Tempo Squat'a geçiyor, normal squat atlanıyor. Fazla kilolu biri için bu çok zor. Sandalyesi olduğunu işaretleyende basamaklar sırayla geliyor.
4. **Arka uyluk zayıf.** Kas hedefli kurulumların ekipmansızda tamamı, dambıllıda %97'si motorun kendi koyduğu en az haftalık setin altında kalıyor. Ekipmansız planda arka uyluğu ana kas olarak çalıştıran tek hareket “Yerden nesne alma”; o da bir güç hareketi değil.
5. **Hazır programlar kişiye göre değişmiyor ve ağırlık artırmayı söylemiyor.** Dambıl ve halter programlarında kaç kiloyla başlanacağı, ne zaman artırılacağı yazmıyor; yalnızca tekrar artıyor. Halter programının açıklaması ise “yükü kademeli artıran” diyor.
6. **İki güç programında çekme yok denecek kadar az:** Güçlenmeye Başla ve Vücut Ağırlığıyla Güç. İkisi de ücretli.
7. **Dambılı olana bile çok hafif hareketler geliyor.** “Yerden nesne alma” dambıllı kas planında seansların %15'inde, dambıllı kilo planında %19'unda ana bölümde.
8. **Halteri olan, halterden az yararlanıyor.** Dambılı da varsa plan yalnızca halterli Romanian Deadlift, köprü ve biceps curl veriyor. Halterle çekiş ve deadlift gelmiyor.
9. **Halterde takılma var.** Uygulama “Bugün bir üst ağırlığı dene” deyip tekrarı düşürüyor. Kişi ağırlığı artırmazsa haftalarca aynı kiloyla en düşük tekrarda kalıyor (denenen örnekte 20 kg ile 6 tekrar, 26 hafta boyunca). 20 ve 22,5 kg'da kaç kilo deneneceği de yazmıyor.
10. **Listede hiç olmayan temel hareketler var:** barfiks ve yukarıdan çekiş, hip thrust, baş üstü triceps, dar şınav, basamağa çıkma, düz bacak yan plank, zor karın hareketleri.
11. **86 hareketin metin onayı bekliyor, 25 görsel yenilenmeli.** 6 görsel yanlış hareketi ya da yanlış pozisyonu gösteriyor.

**İyi çalışanlar:** Dambılı olan kişide ağırlık düzenli artıyor ve 24. haftada bile yenilik sürüyor. Süre sınırı tutuyor. Diz, bel, zıplama ve yere inme tercihleri uygulanıyor. Ara verince plan yumuşuyor. “Zordu” diyenin hedefi iniyor.

## 2. Uygulama kimin için, hangi kurallar var

**Evenly** evde yapılan egzersiz, zihin ve nefes uygulamasıdır (iOS ve Android; Türkçe, İngilizce, Almanca, İspanyolca). Yapan kişi fizyoterapist.

**Hedef kitle:** Evde kas yapmak isteyen sıradan insanlar ve fazla kilosu olup hayalindeki vücuda dönmek isteyenler. Ağırlık sporcusu ya da hasta değiller. Ekipmanları ya hiç yok ya da birkaç dambıl.

**Egzersiz iki yoldan yapılır:**

- **Kişisel plan (“yolculuk”):** Sorulara göre kurulur, her seanstan sonra güncellenir. İlk 2 seans ücretsiz, sonrası Premium.
- **24 hazır program:** Sabit içerik. 17'si Premium (ilk seansı ücretsiz), 7'si ücretsiz.
- Ayrıca kişi kendi seansını kurabilir: en çok 15 hareket, 1–5 set. 1 seans ücretsiz.

**Bir hareket eklemenin bedeli.** Öneri yaparken bu hesaba katılmalı. Her yeni hareket için gerekenler:

- 2–4 görsel (aynı kişi, aynı stüdyo), ileride kısa video
- 4 dilde ad, 3 adımlık anlatım, kısa ipucu, his, hatalar
- Seviye, doz, kas bilgisi, kolayı ve zoru, diz ve bel uygunluğu
- İstenirse kamera kuralı ve testi
- Fizyoterapist onayı

Bu yüzden az sayıda, çok işe yarayan hareket; uzun listeden iyidir.

**Değişmemesi gerekenler:** Tıbbi iddia yok. Yalnız kalınca tehlikeli olan (ağır halter altında kalmak gibi) hareket otomatik verilmez. Hareketler apartman dairesinde, dar alanda yapılabilmeli.

## 3. Sayılarla hareketler

| Grup | Sayı |
|---|---|
| Bacak: squat, lunge ve benzerleri | 16 |
| Kalça ve arka bacak | 10 |
| Baldır, yan kalça ve diz çevresi | 8 |
| İtme: göğüs, omuz, dips | 11 |
| Çekme: sırt | 11 |
| Kollar | 7 |
| Karın ve gövde | 14 |
| Taşıma ve gündelik | 3 |
| Kardiyo | 17 |
| Denge | 5 |
| Mobilite | 19 |
| Esneme | 10 |
| Nefes | 3 |
| **Toplam** | **134** |

- **Seviye:** başlangıç 84, orta 41, ileri 9.
- **Ekipman:** Ekipman yok 69, Dambıl 20, Sandalye 16, Duvar 16, Halter 6, Direnç bandı 4, Dambıl + Sandalye 3. Ayrı bir “yardımcı ekipman” bilgisi yok: havlu isteyen hareketlerde ve bazı sandalyeli hareketlerde bu, ekipman alanında yazmıyor.
- **Zıplamalı:** Jumping Jack, High Knees, Topukları kalçaya çekme, Patenci sıçrayışı, Jump Squat, Burpee, Plank Jack, Yerinde hızlı adımlar.
- **Metin onayı:** 48 verildi, 86 bekliyor. Onaylıların metni 23 Aralık'ta düzeltildi; bir kez daha okunmalı.
- **Görsel:** 6 kritik, 19 orta, 25 düşük öncelikli sorun; 84 sorunsuz.

### Hangi bölgeyi hangi hareketler çalıştırıyor

Yalnızca o bölgenin **ana kas** olduğu kuvvet hareketleri. Boşluklar burada görülüyor.

| Bölge | Ekipmansız | Sandalye | Bant | Dambıl | Halter |
|---|---|---|---|---|---|
| **Göğüs** | 3: Duvar şınavı, Dizler yerde şınav, Şınav | 2: Sandalyede şınav, Ayaklar yüksekte şınav | – | 1: Dumbbell Floor Press | 1: Barbell Floor Press |
| **Sırt** | 4: Y-T-W egzersizi, Havluyla izometrik çekiş, Yüzüstü dirsek çekişi, Oturarak havlu çekişi | – | 2: Resistance Band Row, Band Pull-Apart | 3: Dambılla çekiş, Dumbbell Reverse Fly, Destekli tek kol dambıl row | 1: Barbell Bent-Over Row |
| **Omuz** | 1: Pike şınavı | 1: Ayaklar yüksekte şınav | – | 2: Dumbbell Shoulder Press, Dumbbell Lateral Raise | – |
| **Biceps** | – | – | 1: Resistance Band Biceps Curl | 3: Dumbbell Biceps Curl, Hammer Curl, Concentration Curl | 1: Barbell Biceps Curl |
| **Triceps** | 1: Plank to Push-Up | 1: Chair Dip | – | 2: Lying Dumbbell Triceps Extension, Triceps Kickback | – |
| **Ön uyluk** | 12: Squat, Sumo Squat, Tempo Squat, Split Squat, Reverse Lunge, Side Lunge, Duvarda oturma, Yerden kalkma, İzometrik kuadriseps egzersizi, Havlu destekli diz ekstansiyonu, Düz bacak kaldırma, Destekli yarım squat | 4: Sandalyeye dokunarak squat, Bulgarian Split Squat, Sandalyeden kalkma, Oturarak diz açma | – | 5: Goblet Squat, Dumbbell Reverse Lunge, Dumbbell Split Squat, Dumbbell Sumo Squat, Dambılla sandalyeye squat | 1: Barbell Deadlift |
| **Arka uyluk** | 1: Yerden nesne alma | – | – | 2: Dumbbell Romanian Deadlift, Single-Leg Dumbbell RDL | 2: Barbell Deadlift, Barbell Romanian Deadlift |
| **Kalça** | 16: Squat, Sumo Squat, Tempo Squat, Split Squat, Reverse Lunge, Side Lunge, Kalça köprüsü, Tek bacakla kalça köprüsü, Ayakta kalça ekstansiyonu, Superman, Yerden kalkma, Yerden nesne alma, Destekli Standing Bird Dog, Ayakta yana bacak açma, Yan yatarak bacak açma, Destekli yarım squat | 3: Sandalyeye dokunarak squat, Bulgarian Split Squat, Sandalyeden kalkma | – | 8: Goblet Squat, Dumbbell Romanian Deadlift, Dumbbell Reverse Lunge, Dumbbell Split Squat, Dumbbell Sumo Squat, Dumbbell Glute Bridge, Single-Leg Dumbbell RDL, Dambılla sandalyeye squat | 3: Barbell Deadlift, Barbell Romanian Deadlift, Barbell Glute Bridge |
| **Baldır** | 1: Parmak ucuna yükselme | – | – | 1: Dambılla parmak ucuna yükselme | – |
| **Karın-bel** | 12: Superman, Plank, Diz destekli Side Plank, Dead Bug, Bird Dog, Bicycle Crunch, Sırtüstü bacak kaldırma, Shoulder Tap, Plank to Push-Up, Standing Side Crunch, Duvarda Plank, Destekli Standing Bird Dog | 1: Sandalyede Plank | 1: Pallof Press | 2: Farmer's March, Dumbbell Suitcase Carry | – |

### Zorluk merdivenleri nerede bitiyor

Plan bir hareketi kolay bulan kişiyi ailedeki bir üst basamağa çıkarır. Basamak bitince tekrar artar (en çok 20, tek taraflıda 15), sonra 3 saniyede iniş, sonra altta 1 saniye bekleme gelir. O da bitince ilerleme durur.

| Aile | Basamaklar (seviye) | Ekipmansız en zor | Dambıl ve sandalyeyle en zor |
|---|---|---|---|
| Squat | Sandalyeye dokunarak squat (1), Squat (1), Sumo Squat (1), Sandalyeden kalkma (1), Destekli yarım squat (1), Dambılla sandalyeye squat (1), Tempo Squat (2), Goblet Squat (2), Dumbbell Sumo Squat (2) | Tempo Squat (2) | Tempo Squat, Goblet Squat, Dumbbell Sumo Squat (2) |
| Lunge | Split Squat (1), Reverse Lunge (2), Dumbbell Reverse Lunge (2), Dumbbell Split Squat (2), Bulgarian Split Squat (3) | Reverse Lunge (2) | Bulgarian Split Squat (3) |
| Kalça köprüsü | Kalça köprüsü (1), Ayakta kalça ekstansiyonu (1), Dumbbell Glute Bridge (1), Tek bacakla kalça köprüsü (2), Barbell Glute Bridge (2) | Tek bacakla kalça köprüsü (2) | Tek bacakla kalça köprüsü (2) |
| Kalçadan eğilme | Yerden nesne alma (1), Dumbbell Romanian Deadlift (2), Barbell Romanian Deadlift (2), Barbell Deadlift (3) | Yerden nesne alma (1) | Dumbbell Romanian Deadlift (2) |
| Baldır | Parmak ucuna yükselme (1), Dambılla parmak ucuna yükselme (1) | Parmak ucuna yükselme (1) | Parmak ucuna yükselme, Dambılla parmak ucuna yükselme (1) |
| Göğüs itişi | Duvar şınavı (1), Sandalyede şınav (1), Dizler yerde şınav (1), Şınav (2), Dumbbell Floor Press (2), Ayaklar yüksekte şınav (3) | Şınav (2) | Ayaklar yüksekte şınav (3) |
| Baş üstü itme | Dumbbell Shoulder Press (2), Pike şınavı (3) | Pike şınavı (3) | Pike şınavı (3) |
| Sırt çekişi | Resistance Band Row (1), Destekli tek kol dambıl row (1), Dambılla çekiş (2), Oturarak havlu çekişi (2), Barbell Bent-Over Row (3) | Oturarak havlu çekişi (2) | Dambılla çekiş, Oturarak havlu çekişi (2) |
| Üst sırt | Band Pull-Apart (1), Havluyla izometrik çekiş (1), Yüzüstü dirsek çekişi (1), Y-T-W egzersizi (2), Dumbbell Reverse Fly (2) | Y-T-W egzersizi (2) | Y-T-W egzersizi, Dumbbell Reverse Fly (2) |
| Biceps | Dumbbell Biceps Curl (1), Hammer Curl (1), Concentration Curl (1), Resistance Band Biceps Curl (1), Barbell Biceps Curl (2) | **yok** | Dumbbell Biceps Curl, Hammer Curl, Concentration Curl (1) |
| Triceps | Triceps Kickback (1), Lying Dumbbell Triceps Extension (2) | **yok** | Lying Dumbbell Triceps Extension (2) |
| Plank | Sandalyede Plank (1), Duvarda Plank (1), Plank (2) | Plank (2) | Plank (2) |
| Yan plank | Diz destekli Side Plank (1) | Diz destekli Side Plank (1) | Diz destekli Side Plank (1) |
| Dead Bug | Dead Bug (1) | Dead Bug (1) | Dead Bug (1) |
| Karın bükme | Standing Side Crunch (1), Bicycle Crunch (2) | Bicycle Crunch (2) | Bicycle Crunch (2) |
| Bacak kaldırma | Sırtüstü bacak kaldırma (2) | Sırtüstü bacak kaldırma (2) | Sırtüstü bacak kaldırma (2) |
| Hareketli plank | Shoulder Tap (2), Plank to Push-Up (3) | Plank to Push-Up (3) | Plank to Push-Up (3) |

## 4. 134 hareket tek tabloda

- **Doz:** başlangıç dozu; “/yan” her taraf için.
- **AI koç:** “tekrar” sayar, “süre” tutuşu ölçer, “hareket” yalnızca hareket edildiğini izler; “+ 2 uyarı” iki form hatasını söyler; “–” kamera yok.
- **Hazır program:** kaç programda geçtiği.
- **Kas / kilo planında:** o hedefle denenen kurulumların yüzde kaçında, 16 hafta içinde en az bir kez ana bölüme geldiği. Ekipmanı olmayan kurulumlar da paydadadır; bu yüzden ekipmanlı hareketler düşük görünür.
- **Seviye:** 1 başlangıç, 2 orta, 3 ileri.

| No | Hareket | Ekipman | Seviye | Doz | AI koç | Hazır program | Kas planında | Kilo planında | Onay | Görsel |
|---|---|---|---|---|---|---|---|---|---|---|
| | **A. Bacak: squat, lunge ve benzerleri** | | | | | | | | | |
| 1 | Side Lunge `side_lunge` | Ekipman yok | 2 | 8/yan | tekrar + 1 uyarı | 2 | %1’den az | %0 | bekliyor | düşük |
| 2 | Split Squat `split_squat` | Ekipman yok | 1 | 8/yan | tekrar + 1 uyarı | 3 | %63 | %56 | ✓ | ✓ |
| 3 | Reverse Lunge `reverse_lunge` | Ekipman yok | 2 | 8/yan | tekrar + 1 uyarı | 5 | %71 | %40 | bekliyor | ✓ |
| 4 | Dumbbell Reverse Lunge `dumbbell_reverse_lunge` | Dambıl | 2 | 8/yan | tekrar + 1 uyarı | 1 | %18 | %16 | ✓ | düşük |
| 5 | Dumbbell Split Squat `dumbbell_split_squat` | Dambıl | 2 | 8/yan | tekrar + 1 uyarı | 1 | %0 | %0 | ✓ | ✓ |
| 6 | Bulgarian Split Squat `bulgarian_split_squat` | Sandalye | 3 | 8/yan | tekrar + 1 uyarı | – | %16 | %4 | bekliyor | ✓ |
| 7 | Sandalyeye dokunarak squat `box_squat` | Sandalye | 1 | 10 | tekrar + 2 uyarı | 4 | %10 | %10 | bekliyor | ✓ |
| 8 | Squat `squat` | Ekipman yok | 1 | 12 | tekrar + 2 uyarı | 5 | %6 | %35 | bekliyor | ✓ |
| 9 | Sumo Squat `sumo_squat` | Ekipman yok | 1 | 12 | tekrar + 2 uyarı | 1 | %15 | %16 | ✓ | düşük |
| 10 | Sandalyeden kalkma `sit_to_stand` | Sandalye | 1 | 10 | tekrar + 1 uyarı | 1 | %0 | %0 | bekliyor | düşük |
| 11 | Destekli yarım squat `supported_partial_squat` | Duvar | 1 | 10 | – | – | %14 | %14 | bekliyor | ✓ |
| 12 | Dambılla sandalyeye squat `goblet_box_squat` | Dambıl + Sandalye | 1 | 10 | – | – | %33 | %33 | bekliyor | ✓ |
| 13 | Tempo Squat `tempo_squat` | Ekipman yok | 2 | 8 | tekrar + 2 uyarı | 1 | %36 | %49 | ✓ | ✓ |
| 14 | Goblet Squat `goblet_squat` | Dambıl | 2 | 10 | tekrar + 2 uyarı | 1 | %50 | %50 | bekliyor | ✓ |
| 15 | Dumbbell Sumo Squat `dumbbell_sumo_squat` | Dambıl | 2 | 10 | tekrar + 2 uyarı | 1 | %1 | %2 | ✓ | ✓ |
| 16 | Duvarda oturma `wall_sit` | Duvar | 2 | 30 sn | süre + 1 uyarı | 1 | %0 | %0 | ✓ | ✓ |
| | **B. Kalça ve arka bacak** | | | | | | | | | |
| 17 | Kalça köprüsü `glute_bridge` | Ekipman yok | 1 | 12 | tekrar | 3 | %27 | %27 | bekliyor | düşük |
| 18 | Ayakta kalça ekstansiyonu `standing_hip_extension` | Duvar | 1 | 10/yan | tekrar | 1 | %19 | %18 | ✓ | ✓ |
| 19 | Dumbbell Glute Bridge `dumbbell_glute_bridge` | Dambıl | 1 | 12 | tekrar | 1 | %36 | %36 | ✓ | ✓ |
| 20 | Tek bacakla kalça köprüsü `single_leg_glute_bridge` | Ekipman yok | 2 | 8/yan | tekrar | 2 | %45 | %40 | bekliyor | ✓ |
| 21 | Barbell Glute Bridge `barbell_glute_bridge` | Halter | 2 | 10 | tekrar | 1 | %9 | %9 | ✓ | ✓ |
| 22 | Yerden nesne alma `pick_up_hinge` | Ekipman yok | 1 | 8 | tekrar + 1 uyarı | 1 | %68 | %33 | ✓ | orta |
| 23 | Dumbbell Romanian Deadlift `dumbbell_rdl` | Dambıl | 2 | 10 | tekrar + 1 uyarı | 1 | %38 | %41 | bekliyor | ✓ |
| 24 | Barbell Romanian Deadlift `barbell_rdl` | Halter | 2 | 8 | tekrar + 1 uyarı | 1 | %11 | %11 | ✓ | ✓ |
| 25 | Barbell Deadlift `barbell_deadlift` | Halter | 3 | 6 | tekrar + 1 uyarı | 1 | %0 | %0 | ✓ | ✓ |
| 26 | Single-Leg Dumbbell RDL `dumbbell_single_leg_rdl` | Dambıl | 3 | 6/yan | tekrar + 1 uyarı | – | %0 | %0 | ✓ | ✓ |
| | **C. Baldır, yan kalça ve diz çevresi** | | | | | | | | | |
| 27 | Parmak ucuna yükselme `calf_raise` | Duvar | 1 | 15 | tekrar | 3 | %78 | %66 | bekliyor | düşük |
| 28 | Dambılla parmak ucuna yükselme `dumbbell_calf_raise` | Dambıl | 1 | 15 | tekrar | – | %42 | %32 | ✓ | ✓ |
| 29 | Ayakta yana bacak açma `standing_hip_abduction` | Duvar | 1 | 12/yan | – | – | %6 | %7 | bekliyor | ✓ |
| 30 | Yan yatarak bacak açma `side_lying_hip_abduction` | Ekipman yok | 1 | 12/yan | – | – | %25 | %36 | bekliyor | ✓ |
| 31 | İzometrik kuadriseps egzersizi `quad_set` | Ekipman yok | 1 | 10 | – | – | %3 | %3 | bekliyor | ✓ |
| 32 | Havlu destekli diz ekstansiyonu `short_arc_quad` | Ekipman yok | 1 | 12/yan | – | – | %3 | %3 | bekliyor | ✓ |
| 33 | Oturarak diz açma `seated_knee_extension` | Sandalye | 1 | 12/yan | – | – | %2 | %2 | bekliyor | ✓ |
| 34 | Düz bacak kaldırma `straight_leg_raise` | Ekipman yok | 1 | 10/yan | – | – | %4 | %6 | bekliyor | ✓ |
| | **D. İtme: göğüs, omuz, dips** | | | | | | | | | |
| 35 | Chair Dip `chair_dip` | Sandalye | 2 | 10 | tekrar + 1 uyarı | 1 | %13 | %6 | bekliyor | ✓ |
| 36 | Duvar şınavı `wall_push_up` | Duvar | 1 | 10 | tekrar | 3 | %34 | %34 | ✓ | ✓ |
| 37 | Sandalyede şınav `incline_push_up` | Sandalye | 1 | 10 | tekrar + 2 uyarı | 2 | %26 | %26 | bekliyor | düşük |
| 38 | Dizler yerde şınav `knee_push_up` | Ekipman yok | 1 | 10 | tekrar + 2 uyarı | – | %39 | %59 | bekliyor | ✓ |
| 39 | Şınav `push_up` | Ekipman yok | 2 | 10 | tekrar + 2 uyarı | 3 | %54 | %55 | ✓ | ✓ |
| 40 | Dumbbell Floor Press `dumbbell_floor_press` | Dambıl | 2 | 10 | tekrar | 1 | %19 | %19 | ✓ | ✓ |
| 41 | Barbell Floor Press `barbell_floor_press` | Halter | 2 | 8 | tekrar | – | %0 | %0 | bekliyor | ✓ |
| 42 | Ayaklar yüksekte şınav `decline_push_up` | Sandalye | 3 | 8 | tekrar + 2 uyarı | 1 | %25 | %27 | bekliyor | ✓ |
| 43 | Dumbbell Lateral Raise `dumbbell_lateral_raise` | Dambıl | 1 | 12 | tekrar + 3 uyarı | 1 | %43 | %0 | ✓ | ✓ |
| 44 | Dumbbell Shoulder Press `dumbbell_shoulder_press` | Dambıl | 2 | 10 | tekrar + 1 uyarı | 1 | %42 | %16 | bekliyor | ✓ |
| 45 | Pike şınavı `pike_push_up` | Ekipman yok | 3 | 8 | tekrar | – | %13 | %0 | bekliyor | ✓ |
| | **E. Çekme: sırt** | | | | | | | | | |
| 46 | Superman `superman` | Ekipman yok | 2 | 10 | tekrar | 2 | %6 | %0 | bekliyor | ✓ |
| 47 | Resistance Band Row `band_row` | Direnç bandı | 1 | 12 | tekrar | 2 | %11 | %11 | bekliyor | ✓ |
| 48 | Destekli tek kol dambıl row `supported_dumbbell_row` | Dambıl + Sandalye | 1 | 10/yan | – | – | %29 | %29 | bekliyor | ✓ |
| 49 | Dambılla çekiş `dumbbell_row` | Dambıl | 2 | 10/yan | tekrar + 1 uyarı | 1 | %53 | %50 | bekliyor | orta |
| 50 | Oturarak havlu çekişi `seated_towel_row` | Ekipman yok | 2 | 6 | tekrar | – | %31 | %19 | bekliyor | ✓ |
| 51 | Barbell Bent-Over Row `barbell_row` | Halter | 3 | 8 | tekrar + 1 uyarı | 1 | %3 | %3 | ✓ | ✓ |
| 52 | Band Pull-Apart `band_pull_apart` | Direnç bandı | 1 | 12 | tekrar | 2 | %14 | %18 | bekliyor | düşük |
| 53 | Havluyla izometrik çekiş `towel_pull_apart` | Ekipman yok | 1 | 8 | süre | – | %24 | %26 | ✓ | orta |
| 54 | Yüzüstü dirsek çekişi `prone_elbow_row` | Ekipman yok | 1 | 10 | tekrar | – | %39 | %37 | bekliyor | orta |
| 55 | Y-T-W egzersizi `ytw_raise` | Ekipman yok | 2 | 6 | tekrar | 2 | %65 | %63 | ✓ | ✓ |
| 56 | Dumbbell Reverse Fly `dumbbell_reverse_fly` | Dambıl | 2 | 12 | tekrar | 1 | %10 | %18 | ✓ | ✓ |
| | **F. Kollar** | | | | | | | | | |
| 57 | Triceps Kickback `dumbbell_kickback` | Dambıl | 1 | 12/yan | – | – | %19 | %0 | bekliyor | düşük |
| 58 | Lying Dumbbell Triceps Extension `dumbbell_lying_triceps_extension` | Dambıl | 2 | 10 | tekrar | 1 | %9 | %0 | ✓ | ✓ |
| 59 | Dumbbell Biceps Curl `dumbbell_biceps_curl` | Dambıl | 1 | 12 | tekrar + 2 uyarı | 1 | %21 | %0 | ✓ | ✓ |
| 60 | Hammer Curl `hammer_curl` | Dambıl | 1 | 12 | – | – | %22 | %0 | bekliyor | ✓ |
| 61 | Concentration Curl `concentration_curl` | Dambıl + Sandalye | 1 | 10/yan | – | – | %21 | %0 | bekliyor | ✓ |
| 62 | Resistance Band Biceps Curl `band_biceps_curl` | Direnç bandı | 1 | 15 | – | – | %13 | %0 | bekliyor | ✓ |
| 63 | Barbell Biceps Curl `barbell_curl` | Halter | 2 | 10 | tekrar + 2 uyarı | 1 | %8 | %0 | ✓ | ✓ |
| | **G. Karın ve gövde** | | | | | | | | | |
| 64 | Bird Dog `bird_dog` | Ekipman yok | 1 | 8/yan | tekrar | 3 | %64 | %81 | bekliyor | ✓ |
| 65 | Destekli Standing Bird Dog `standing_bird_dog` | Ekipman yok | 1 | 6/yan | tekrar | – | %65 | %69 | ✓ | kritik |
| 66 | Dead Bug `dead_bug` | Ekipman yok | 1 | 8/yan | tekrar | 5 | %92 | %94 | ✓ | kritik |
| 67 | Sırtüstü bacak kaldırma `leg_raise` | Ekipman yok | 2 | 10 | tekrar | – | %29 | %30 | bekliyor | ✓ |
| 68 | Pallof Press `pallof_press` | Direnç bandı | 2 | 10/yan | tekrar + 1 uyarı | 1 | %9 | %10 | bekliyor | ✓ |
| 69 | Sandalyede Plank `incline_plank` | Sandalye | 1 | 30 sn | süre + 2 uyarı | 2 | %32 | %37 | bekliyor | ✓ |
| 70 | Duvarda Plank `wall_plank` | Duvar | 1 | 20 sn | süre + 1 uyarı | – | %50 | %55 | ✓ | kritik |
| 71 | Plank `plank` | Ekipman yok | 2 | 30 sn | süre + 2 uyarı | 4 | %34 | %34 | bekliyor | kritik |
| 72 | Shoulder Tap `shoulder_tap` | Ekipman yok | 2 | 10/yan | tekrar + 2 uyarı | 2 | %28 | %29 | ✓ | ✓ |
| 73 | Plank to Push-Up `plank_to_push_up` | Ekipman yok | 3 | 8 | tekrar + 2 uyarı | – | %2 | %11 | bekliyor | ✓ |
| 74 | Oturarak yürüyüş `seated_march` | Sandalye | 1 | 30 sn | tekrar | 2 | %23 | %29 | bekliyor | ✓ |
| 75 | Diz destekli Side Plank `side_plank` | Ekipman yok | 1 | 20 sn/yan | süre + 2 uyarı | 4 | %92 | %94 | bekliyor | kritik |
| 76 | Standing Side Crunch `standing_side_crunch` | Ekipman yok | 1 | 10/yan | tekrar | 2 | %9 | %31 | bekliyor | orta |
| 77 | Bicycle Crunch `bicycle_crunch` | Ekipman yok | 2 | 10/yan | tekrar | 2 | %7 | %24 | bekliyor | düşük |
| | **H. Taşıma ve gündelik** | | | | | | | | | |
| 78 | Farmer's March `farmer_carry_march` | Dambıl | 2 | 30 sn | tekrar + 1 uyarı | – | %2 | %0 | bekliyor | ✓ |
| 79 | Dumbbell Suitcase Carry `dumbbell_suitcase_carry` | Dambıl | 2 | 30 sn/yan | tekrar + 1 uyarı | 1 | %11 | %16 | ✓ | ✓ |
| 80 | Yerden kalkma `floor_to_stand` | Ekipman yok | 2 | 3 | tekrar | – | %10 | %13 | bekliyor | ✓ |
| | **I. Kardiyo** | | | | | | | | | |
| 81 | Gölge boksu `shadow_boxing` | Ekipman yok | 1 | 40 sn | hareket | 2 | %62 | %100 | ✓ | ✓ |
| 82 | Step-Back Burpee `step_back_burpee` | Ekipman yok | 2 | 8 | tekrar | – | %18 | %44 | bekliyor | düşük |
| 83 | Burpee `burpee` | Ekipman yok | 3 | 8 | tekrar | – | %4 | %10 | bekliyor | düşük |
| 84 | Yerinde hızlı adımlar `fast_feet` | Ekipman yok | 2 | 20 sn | hareket | 1 | %9 | %32 | bekliyor | ✓ |
| 85 | Step Jack `step_jack` | Ekipman yok | 1 | 40 sn | tekrar | 4 | %49 | %56 | ✓ | ✓ |
| 86 | Jumping Jack `jumping_jack` | Ekipman yok | 1 | 30 sn | tekrar | 2 | %35 | %82 | bekliyor | ✓ |
| 87 | Yerinde yürüyüş `march_in_place` | Ekipman yok | 1 | 40 sn | tekrar | 6 | %44 | %70 | ✓ | ✓ |
| 88 | Topukları kalçaya çekme `butt_kicks` | Ekipman yok | 1 | 30 sn | tekrar | – | %5 | %44 | bekliyor | orta |
| 89 | Ayakta diz çekme `standing_knee_drive` | Ekipman yok | 1 | 30 sn/yan | tekrar | 3 | %40 | %63 | ✓ | kritik |
| 90 | High Knees `high_knees` | Ekipman yok | 2 | 30 sn | tekrar | 2 | %12 | %48 | bekliyor | düşük |
| 91 | Incline Mountain Climber `incline_mountain_climber` | Sandalye | 1 | 30 sn | tekrar | 1 | %31 | %51 | bekliyor | ✓ |
| 92 | Mountain Climber `mountain_climber` | Ekipman yok | 2 | 30 sn | tekrar | 2 | %31 | %79 | bekliyor | ✓ |
| 93 | Plank Jack `plank_jack` | Ekipman yok | 2 | 30 sn | hareket | – | %10 | %44 | bekliyor | orta |
| 94 | Patenci adımı `skater_step` | Ekipman yok | 1 | 30 sn | tekrar | 3 | %57 | %83 | ✓ | ✓ |
| 95 | Patenci sıçrayışı `skater_jump` | Ekipman yok | 2 | 30 sn | tekrar | 1 | %36 | %83 | bekliyor | orta |
| 96 | Jump Squat `jump_squat` | Ekipman yok | 2 | 10 | tekrar | 1 | %11 | %39 | bekliyor | ✓ |
| 97 | Dumbbell Thruster `dumbbell_thruster` | Dambıl | 3 | 10 | tekrar + 1 uyarı | – | %0 | %1’den az | ✓ | düşük |
| | **J. Denge** | | | | | | | | | |
| 98 | Topuk-burun yürüyüşü `heel_toe_walk` | Duvar | 1 | 10 | hareket | 2 | %0 | %3 | bekliyor | düşük |
| 99 | Saat yönlerine uzanma `clock_reach` | Duvar | 2 | 4/yan | hareket | 1 | %0 | %3 | bekliyor | ✓ |
| 100 | Single-Leg Romanian Deadlift `single_leg_rdl` | Ekipman yok | 2 | 6/yan | tekrar + 1 uyarı | 2 | %0 | %3 | bekliyor | ✓ |
| 101 | Destekli tek ayak dengesi `single_leg_stand` | Duvar | 1 | 20 sn/yan | süre + 1 uyarı | 1 | %0 | %22 | bekliyor | ✓ |
| 102 | Tandem duruşu `tandem_stance` | Duvar | 1 | 20 sn/yan | süre + 1 uyarı | 1 | %0 | %22 | bekliyor | ✓ |
| | **K. Mobilite** | | | | | | | | | |
| 103 | Ayak bileği çevirme `ankle_circles` | Ekipman yok | 1 | 30 sn/yan | – | 2 | %8 | %13 | bekliyor | orta |
| 104 | Çeneyi geriye çekme `chin_tuck` | Ekipman yok | 1 | 10 | – | 3 | %9 | %12 | ✓ | ✓ |
| 105 | Hip Hinge `hip_hinge_drill` | Ekipman yok | 1 | 10 | tekrar + 1 uyarı | 5 | %5 | %17 | ✓ | düşük |
| 106 | Kalça çevirme `hip_circles` | Ekipman yok | 1 | 8/yan | hareket | 10 | %11 | %22 | ✓ | orta |
| 107 | Boynu yana eğme `neck_side_bend` | Ekipman yok | 1 | 6/yan | tekrar + 4 uyarı | 2 | %8 | %13 | ✓ | düşük |
| 108 | Boyun döndürme `neck_rotation` | Ekipman yok | 1 | 6/yan | tekrar | – | %8 | %13 | ✓ | düşük |
| 109 | Pelvik tilt `pelvic_tilt` | Ekipman yok | 1 | 12 | – | 1 | %2 | %1’den az | bekliyor | orta |
| 110 | Duvarda pelvik tilt `standing_pelvic_tilt` | Duvar | 1 | 12 | – | 1 | %5 | %6 | bekliyor | orta |
| 111 | Kürek kemiklerini birbirine yaklaştırma `scapular_retraction` | Ekipman yok | 1 | 12 | süre | 3 | %1 | %17 | bekliyor | orta |
| 112 | Wall Angel `wall_angel` | Duvar | 1 | 10 | tekrar | 2 | %4 | %14 | bekliyor | düşük |
| 113 | Omuz çevirme `shoulder_roll` | Ekipman yok | 1 | 30 sn | hareket | 8 | %6 | %22 | bekliyor | ✓ |
| 114 | Kol çevirme `arm_circles` | Ekipman yok | 1 | 30 sn | hareket | 9 | %9 | %22 | bekliyor | ✓ |
| 115 | Kedi-deve `cat_cow` | Ekipman yok | 1 | 10 | tekrar | 2 | %0 | %22 | bekliyor | ✓ |
| 116 | Oturarak kedi-deve `seated_cat_cow` | Sandalye | 1 | 10 | tekrar | 2 | %0 | %14 | bekliyor | ✓ |
| 117 | Sandalyede üst sırt açma `thoracic_extension_chair` | Sandalye | 1 | 8 | hareket | – | %3 | %1 | bekliyor | ✓ |
| 118 | Oturarak gövde döndürme `seated_thoracic_rotation` | Sandalye | 1 | 8/yan | tekrar | 2 | %0 | %14 | bekliyor | orta |
| 119 | Ayakta gövde döndürme `standing_trunk_rotation` | Ekipman yok | 1 | 8/yan | tekrar | 5 | %3 | %22 | bekliyor | düşük |
| 120 | Yan yatışta gövde rotasyonu `open_book` | Ekipman yok | 1 | 8/yan | hareket | 2 | %1’den az | %22 | bekliyor | ✓ |
| 121 | El bileği hareketleri `wrist_mobility` | Ekipman yok | 1 | 30 sn | süre | 1 | %0 | %10 | bekliyor | düşük |
| | **L. Esneme** | | | | | | | | | |
| 122 | Çocuk pozu `childs_pose` | Ekipman yok | 1 | 45 sn | süre | 5 | %14 | %22 | bekliyor | düşük |
| 123 | Baldır esnetme `calf_stretch` | Duvar | 1 | 30 sn/yan | süre | 5 | %10 | %22 | ✓ | ✓ |
| 124 | Kapıda göğüs esnetme `doorway_chest_stretch` | Duvar | 1 | 30 sn/yan | süre | 7 | %16 | %22 | ✓ | ✓ |
| 125 | Oturarak kalça esnetme `figure_four_stretch` | Sandalye | 1 | 30 sn/yan | süre | 6 | %4 | %14 | bekliyor | ✓ |
| 126 | Arka uyluk esnetme `hamstring_stretch` | Sandalye | 1 | 30 sn/yan | süre | 6 | %0 | %14 | bekliyor | orta |
| 127 | Oturarak öne eğilme `seated_forward_fold` | Sandalye | 1 | 30 sn | süre | 2 | %3 | %14 | bekliyor | düşük |
| 128 | Kalça önü esnetme `hip_flexor_stretch` | Ekipman yok | 1 | 30 sn/yan | süre | 3 | %14 | %22 | ✓ | düşük |
| 129 | Boyun-omuz esnetme `upper_trap_stretch` | Ekipman yok | 1 | 30 sn/yan | süre | 5 | %16 | %22 | ✓ | orta |
| 130 | Ayakta ön uyluk esnetme `standing_quad_stretch` | Duvar | 1 | 30 sn/yan | süre | 5 | %9 | %22 | ✓ | düşük |
| 131 | Ayakta yana eğilme `side_bend_stretch` | Ekipman yok | 1 | 20 sn/yan | süre | 3 | %0 | %22 | ✓ | ✓ |
| | **M. Nefes** | | | | | | | | | |
| 132 | Diyafram nefesi `diaphragmatic_breathing` | Ekipman yok | 1 | 60 sn | – | 7 | %0 | %0 | bekliyor | orta |
| 133 | Kutu nefesi `box_breathing` | Ekipman yok | 1 | 60 sn | – | 5 | %0 | %0 | bekliyor | orta |
| 134 | Uzun nefes verme `extended_exhale` | Ekipman yok | 1 | 60 sn | – | 11 | %0 | %0 | bekliyor | orta |

## 5. AI koç (kamera)

**Ne yapıyor?** Telefonun kamerası vücudun noktalarını bulur, hareketi izler ve sesle yönlendirir. Görüntü telefondan çıkmaz.

- **114 harekette var, 20 harekette yok.**
- 84 harekette tekrar sayar, 20 harekette duruş süresini ölçer, 10 harekette yalnızca hareket edildiğini izler.
- **45 harekette form uyarısı var.** Diğerlerinde hatayı söylemez.
- Uyarabildiği hatalar: Az çömelme, Başın yana dönmesi, Dirseğin öne kayması, Fazla derine inme, Gövdenin aşırı öne eğilmesi, Gövdenin dikleşmesi, Gövdenin savrulması, Gövdenin yana eğilmesi, Gövdenin öne eğilmesi, Kalçadan eğilmek yerine çömelme, Kalçanın düşmesi, Kalçanın tam açılmaması, Kalçanın yukarıda kalması, Kolun omuz hizasını aşması, Omuz yükselmesi, Topuk kalkması, Vücut hattının bozulması.

**Dürüst durum**

- Hepsi “deneme” aşamasında. Hiçbiri farklı kişi ve telefonlarla ölçülüp doğrulanmadı. Kayıtlarda gerçek telefonda denenip iyi çalıştığı yazan tek hareket Boynu yana eğme.
- Tek kameradan bakar; derinliği, ağırlığı ve kasın çalışıp çalışmadığını göremez. “Tam form analizi” denemez.
- **Kameranın saydığı tekrarlar planı değiştirmez.** Plan, kişinin girdiği tekrar, kilo ve “kolaydı / tam bana göre / zordu” cevabıyla ilerler.
- Kullanım hakkı: ilk 2 seans ücretsiz, sonra 7 günde bir, ayrıca 3 tek hareket denemesi. Premium'da sınırsız.

**Kamera olmayan 20 hareket:** Çeneyi geriye çekme, Pelvik tilt, Duvarda pelvik tilt, Ayak bileği çevirme, Diyafram nefesi, Kutu nefesi, Uzun nefes verme, İzometrik kuadriseps egzersizi, Havlu destekli diz ekstansiyonu, Oturarak diz açma, Düz bacak kaldırma, Ayakta yana bacak açma, Yan yatarak bacak açma, Destekli yarım squat, Dambılla sandalyeye squat, Destekli tek kol dambıl row, Hammer Curl, Concentration Curl, Resistance Band Biceps Curl, Triceps Kickback.

Bunlardan bilerek kapalı olanlar: Ayak bileği çevirme, Çeneyi geriye çekme, Pelvik tilt, İzometrik kuadriseps egzersizi, Duvarda pelvik tilt. Hareket çok küçük olduğu için kamera güvenilir ölçemiyor. Kol hareketlerinden Hammer Curl, Concentration Curl, bantlı curl ve Kickback'te de kamera yok.

## 6. Kişisel plan nasıl kurulur

### Sorulan sorular

| Soru | Seçenekler | Neyi değiştirir |
|---|---|---|
| Hedef | Kilo vermek, kas geliştirmek, daha iyi duruş, esneklik, kondisyon, denge. Birinci ve ikinci hedef seçilir | Haftanın gün tipleri, tekrar aralığı, set sayısı, plan süresi |
| Deneyim | Yeni başlıyorum / ara verdim / düzenli yapıyorum | Başlangıç kademesi ve hareket seviyesi |
| Haftada kaç gün hareketlisin | Neredeyse hiç / 1–2 / 3 ve üzeri | Başlangıç kademesi |
| Seans süresi | 10, 15, 20, 30, 45 dk | Hareket sayısı; kesin üst sınır |
| Haftada kaç gün | 2–6 | Haftanın bölünüşü |
| Ekipman | Sandalye, mat, dambıl, bant, halter | Hangi hareketlerin gelebileceği |
| Evdeki dambıllar | Kilolar tek tek seçilir | Bir üst ağırlık önerisi |
| Tercihler | Zıplama olmasın, yere inmeyeyim, sessiz, dizlerime nazik, belime nazik | Elenen hareketler |
| Kilo ve hedef kilo | İsteğe bağlı | Kilo hedefinde plan süresi |
| Sağlık soruları | Kısa kontrol | Ciddi cevapta seans durur ve doktora yönlendirir, diğerlerinde temkinli başlar |

Yaş sorulmaz ve kullanılmaz. Not: Geliştirilen bir sonraki sürümde sağlık soruları adımı kaldırıldı ve vücut bilgisi isteğe bağlı oldu; bu rapor GitHub'daki sürüme göredir.

### Başlangıç kademesi

| Deneyim | Neredeyse hiç hareketli değil | 1–2 gün | 3+ gün |
|---|---|---|---|
| Yeni başlıyorum | Kademe 0, seviye 1 | Kademe 1, seviye 1 | Kademe 2, seviye 1 |
| Ara verdim | Kademe 1, seviye 1 | Kademe 2, seviye 1 | Kademe 2, seviye 1 |
| Düzenli yapıyorum | Kademe 2, seviye 1 | Kademe 2, seviye 2 | Kademe 3, seviye 2 |

Kademe set sayısını ve Temel dönemin uzunluğunu, seviye ise ilk hareketlerin zorluğunu belirler.

### Plan süresi ve dönemler

| Ana hedef | Toplam hafta |
|---|---|
| Kas | 16 |
| Kilo | Fark ÷ haftada 0,5 kg; en az 8, en çok 26. Kilo girilmezse 16 |
| Kondisyon | 12 |
| Duruş, esneklik, denge | 8 (ikinci hedef kas ise 12) |

- **Temel:** 2–4 hafta. Hareketleri öğrenme, 2 set, başlangıç seviyesi.
- **Gelişim:** orta seviyeye izin çıkar, setler artar.
- **Güçlenme:** yalnızca 12 hafta ve üzeri planlarda. Deneyimliye ileri seviye açılır.
- **Sürdürme:** plan bitince aynı düzen devam eder. **Yeni bir hedef ya da yeni bir plan önermez.**

### Haftanın günleri

| Hedef | 2 gün | 3 gün | 4 gün | 5 gün | 6 gün |
|---|---|---|---|---|---|
| Kas | Tüm vücut A, B | A, B, A | Üst A, Alt A, Üst B, Alt B | + Tüm vücut B | + Toparlanma |
| Kilo | Tüm vücut A, Devre | A, Devre, B | + Kondisyon aralıkları | + Toparlanma | + ikinci Devre |
| Kondisyon | Aralık, Tüm vücut A | + Devre | + Tüm vücut B | + Toparlanma | + ikinci Aralık |
| Duruş | Sırt, Boyun-gövde | + Tüm vücut A | + Hareketlilik | + ikinci Sırt | + Toparlanma |
| Esneklik | Hareketlilik, Hareketlilik + hafif kuvvet | + ikinci Hareketlilik | + Tüm vücut A | + üçüncü Hareketlilik | + Toparlanma |
| Denge | Denge A, Tüm vücut A | + Denge B | + Tüm vücut B | + Hareketlilik | + Toparlanma |

### Her günün içinde sırayla ne aranır

| Gün | Ana sıra | Süre kalırsa |
|---|---|---|
| Tüm vücut A | Squat, yatay itme, kalça, sırt çekişi, plank türü | Baldır ya da yan kalça, üst sırt, gövde |
| Tüm vücut B | Lunge ya da squat, sırt çekişi, omuz ya da göğüs itişi, kalça, yan gövde | Taşıma, baldır, plank |
| Üst vücut A | Yatay itme, sırt çekişi, baş üstü itme, üst sırt, **biceps** | **Triceps**, yana omuz, gövde |
| Üst vücut B | Baş üstü ya da yatay itme, çekiş, yatay itme, yana omuz, **triceps** | **Biceps**, gövde |
| Alt vücut A | Squat, kalça, lunge, baldır ya da yan kalça, gövde | Baldır, gövde |
| Alt vücut B | Kalça, lunge ya da squat, köprü, yan kalça ya da baldır, gövde | Diz çevresi, plank |
| Devre | Squat, itme, kardiyo, kalça, çekme, gövde; 15 sn dinlenme | Kardiyo, lunge ya da taşıma |
| Kondisyon aralıkları | Kardiyo, kardiyo, gövde, kardiyo | Kardiyo, karın, squat |

**Kolların gelmemesinin nedeni bu tablo:** biceps ve triceps yeri yalnızca “Üst vücut” günlerinde var. O günler kas hedefinde haftada 4 günden itibaren kuruluyor.

### Süre, set, tekrar, dinlenme

- **En çok ana hareket:** 10 dk 3, 15 dk 4, 20 dk 5, 30 dk 6, 45 dk 8 (devrede bir fazla). Sığmazsa hareket ya da set azalır.
- **Ana hareket seti:** Temel 2 (kademe 3 kas hedefinde 3), sonra 3 (kademe 3 Güçlenme'de 4). Haftalık kas hacmi eksikse süre yettikçe 5'e çıkar.
- **Tekrar aralığı:** hareketin temel dozunun kas hedefinde ağırlıkta 0,8–1,2, ağırlıksızda 0,8–1,5 katı; kilo ve kondisyonda 1–1,5 katı.
- **Dinlenme:** ağırlıklı büyük hareket 75 sn, vücut ağırlığı 45 sn, kol-baldır ve gövde 30 sn, devre 15 sn.
- **Kardiyo aralığı (çalışma:dinlenme):** 20:40, sonra 30:30, sonra 40:20 saniye.
- **Haftalık en az set (kas hedefi, büyük kas):** kademeye göre 4 / 6 / 8 / 10; Gelişim'den sonra 2 fazlası. Kol, baldır ve gövde için yarısı. Dolaylı çalışan kas yarım set sayılır.
- **Isınma:** 1–3 hareketlilik ve hafif kardiyo. **Soğuma:** 1–2 esneme.
- **Süre dolmazsa** kalan zaman gövde, sıçramasız tempo ve esnemeyle dolar. Kas hedefinde önce kol, omuz yanı ya da baldıra yer aranır, ama yalnızca o günün bölgesine uyuyorsa.
- **Değişim:** büyük hareketler sabit kalır; yardımcı, gövde ve kardiyo 2 haftada bir değişir.

## 7. Kişisel plan nasıl ilerler

Her seansın sonunda kişi yaptığı tekrarı, kiloyu ve nasıl geldiğini söyler: **kolaydı / tam bana göre / zordu**.

| Durum | Plan ne yapar |
|---|---|
| Hedefi tuttu, “tam bana göre” | Vücut ağırlığında +2 tekrar, ağırlıkta +1 tekrar, tutuşta +5 sn |
| Hedefi tuttu, “kolaydı” | Artışın iki katı |
| Hedeften fazla yaptı | Yaptığı sayıdan devam eder |
| “Zordu” | Bir basamak geri (−1 ya da −2 tekrar) |
| En alt hedefte üst üste iki kez zor | Daha hafif ağırlık ya da daha kolay hareket |
| Aralığın tepesinde, en az 4 kez yapılmış (kol ve baldırda 3, zıplamada 6), son 3 denemenin 2'si başarılı | Dambılda evdeki bir üst ağırlık; ağırlıksızda bir üst hareket |
| Üst basamak yok | 20 tekrara kadar (tek taraflı 15) → 3 saniyede iniş → iniş + 1 sn bekleme → **durur** |

**Ağırlık**

- İlk seferde kilo söylenmez; “bitince 2–3 tekrar daha yapabileceğin ağırlığı seç” mantığıyla kişi seçer.
- Dambılda bir üst ağırlığa geçiş, aradaki farkın büyüklüğüne göre hesaplanır. Omuzda 10 kg'dan 12 kg'a geçmek için 16 tekrar gerekir; squat'ta küçük fark 12 tekrarda geçilir.
- Halterde artış 2,5 kg ve ancak %10'u geçmiyorsa söylenir. Bu yüzden 25 kg'ın altında kaç kilo deneneceği yazmaz.

**Ara verme**

| Ara | Etki |
|---|---|
| 7–13 gün | 2 seans tekrarlar %20 az |
| 14–27 gün | 2 seans %30 az, hareketler bir kolay basamak, takvim 1 hafta geri |
| 28 gün ve üzeri | 2 seans %40, sonraki 2 seans %20 az, takvim 2 hafta geri |

**Hafif hafta:** Deneyimlide her 5. hafta (haftada 4+ gün ya da Güçlenme döneminde). Son 6 seansın tamamlanması %70'in altındaysa herkeste.

**Ağrı bildirimi:** O hareket bırakılır, başka aileden bir hareket önerilir. İki bildirimde o aile 14 gün gelmez.

**Dizlerime ya da belime nazik:** Riskli hareketler hiç gelmez, orta riskliler ilk haftalardan sonra gelebilir. Son 14 günde ağrı bildirildiyse gelmez.

**Diğerleri**

- “Bugün enerjim düşük” bir set azaltır ve ilerlemeye sayılmaz.
- Hareket değiştirilebilir: yalnızca bugün, bunu tercih et, daha sık gelsin, bir daha gelmesin.
- Seansın yarısından azı yapılırsa aynı seans yeniden gelir.
- Gün, süre ya da ekipman değişince ilerleme silinmez; yalnızca ana hedef değişince baştan başlar.
- 4 haftada bir kısa test yapılır (kas hedefinde şınav, 30 sn sandalyeden kalkma, plank).

**Hazır programlar böyle ilerlemez.** Orada haftalık sabit artış ve “kolaydı / zordu” cevabına göre en çok %20 oynama vardır. Hareket değişmez, ağırlık önerilmez. Kişi seansı kısa, standart ya da uzun seçebilir (1 set eksik ya da fazla).

## 8. Ölçümler: plan gerçekte ne veriyor

### 8.1 İlerleme ne zaman duruyor

15 örnek kişi 24 hafta çalıştırıldı (11'inin planı Ek C'de). Hepsi her hedefi tutuyor ve “tam bana göre” diyor. Tablo, ana bölümdeki hareketlerin yüzde kaçında o kişinin daha önce yapmadığı bir şey olduğunu gösterir: yeni hareket, daha çok tekrar, daha ağır kilo ya da daha zor tempo.

| Kişi | 1–4. hafta | 5–8 | 9–12 | 13–16 | 17–20 | 21–24 |
|---|---|---|---|---|---|---|
| K1: kas geliştirmek, ekipman yok | %56 | %100 | %40 | %17 | %0 | %0 |
| K1’in aynısı, ama sandalye ve matı var | %72 | %95 | %77 | %44 | %8 | %0 |
| K2’nin aynısı, ama dambılı yok (sandalye ve mat) | %92 | %61 | %21 | %10 | %1 | %0 |
| kas, düzenli çalışan, dambılsız (sandalye ve mat), 30 dk × 4 gün | %94 | %54 | %24 | %6 | %3 | %0 |
| K2: kas geliştirmek, dambıl (4–20 kg), sandalye, mat | %90 | %94 | %58 | %52 | %56 | %40 |
| K3: kas geliştirmek, dambıl (4–20 kg), bant, sandalye, mat | %95 | %61 | %52 | %52 | %63 | %64 |
| K4: kilo vermek + kas, ekipman yok | %46 | %77 | %18 | %10 | %1 | %3 |
| K4’ün aynısı, ama sandalye ve matı var | %62 | %80 | %39 | %24 | %21 | %7 |
| K5: kilo vermek + kas, dambıl (4–20 kg), sandalye, mat | %73 | %47 | %49 | %42 | %47 | %37 |
| K6: kas geliştirmek, halter, dambıl (4–20 kg), sandalye, mat | %82 | %59 | %55 | %48 | %54 | %47 |
| K7: kilo vermek, sandalye | %80 | %55 | %8 | %0 | %0 | %0 |
| K8: daha iyi duruş, sandalye | %58 | %56 | %25 | %8 | %4 | %4 |
| K9: esneklik, mat | %34 | %25 | %21 | %12 | %5 | %2 |
| K10: kondisyon, mat | %69 | %22 | %17 | %2 | %3 | %0 |
| K11: denge, sandalye | %77 | %71 | %33 | %10 | %15 | %6 |

- **Dambılı olanlar (K2, K3, K5, K6) ilerlemeye devam ediyor.** Hafif haftalar yüzdeyi biraz düşürüyor.
- **Dambılı olmayanlar yerinde saymaya başlıyor.** Yenilik 13–16. haftalarda çoğunda %17 ve altına iniyor, 17. haftadan sonra neredeyse sıfırlanıyor. K4'ün planı 26 hafta; son 10 haftası neredeyse aynı. K7'de (diz, zıplama ve yer kısıtı var) bu 9. haftada başlıyor.
- **Sandalye ve mat yetmiyor.** Yeni başlayanı birkaç hafta idare ediyor (K1'de 13–16. haftada %44). Ara verip dönen kişi (K2'nin dambılsızı) ise 8. haftada merdivenin sonuna geliyor.
- Duruş, esneklik, denge ve kondisyonda da 9–12. haftadan sonra yenilik azalıyor. Bu hedeflerde planlar zaten 8–12 hafta; sorun plan bitince ne olacağının belli olmaması.
- Hedefleri zor tutan biri daha yavaş ilerler, o yüzden bu noktaya daha geç gelir.

### 8.2 Doğrudan kol hareketi haftada kaç kez geliyor

Dambılı olan kurulumlar, 16 haftanın ortalaması, bütün seans süreleri:

| Hedef | 2 gün | 3 gün | 4 gün | 5 gün |
|---|---|---|---|---|
| Kas | 0,0 | 0,0 | 2,3 | 1,7 |
| Kas + kilo | 0,0 | 0,0 | 1,6 | 1,4 |
| Kilo + kas | 0,0 | 0,0 | 0,0 | 0,0 |
| Kilo | 0,0 | 0,0 | 0,0 | 0,0 |

### 8.3 Haftada kaç set

5–16. haftaların ortalaması, bütün deneyim düzeyleri birlikte. Dolaylı çalışma yarım set sayıldı. Örneğin biceps sütunundaki setler 2 ve 3 günlük planlarda yalnızca çekişten geliyor.

**Hedef: kas, ekipman yok, 30 dk**

| Gün | Göğüs | Sırt | Omuz | Biceps | Triceps | Ön uyluk | Arka uyluk | Kalça | Baldır | Karın-bel |
|---|---|---|---|---|---|---|---|---|---|---|
| 2 | 6,2 | 6,1 | 3,1 | 0,4 | 3,1 | 7,4 | 2,2 | 12,8 | 1,4 | 4,3 |
| 3 | 9,0 | 9,1 | 4,5 | 0,7 | 4,5 | 9,2 | 2,7 | 14,8 | 2,0 | 7,1 |
| 4 | 7,7 | 10,1 | 5,8 | 1,5 | 4,9 | 7,6 | 5,1 | 16,9 | 2,4 | 8,5 |
| 5 | 9,6 | 12,1 | 7,1 | 2,0 | 6,0 | 9,9 | 5,5 | 18,6 | 4,3 | 10,8 |

**Hedef: kas, dambıl + sandalye, 30 dk**

| Gün | Göğüs | Sırt | Omuz | Biceps | Triceps | Ön uyluk | Arka uyluk | Kalça | Baldır | Karın-bel |
|---|---|---|---|---|---|---|---|---|---|---|
| 2 | 4,2 | 5,9 | 4,0 | 2,9 | 3,0 | 5,9 | 4,9 | 11,5 | 0,4 | 4,8 |
| 3 | 7,0 | 9,0 | 6,5 | 4,4 | 4,9 | 8,4 | 5,9 | 14,5 | 1,0 | 6,0 |
| 4 | 6,2 | 8,8 | 10,8 | 5,7 | 6,6 | 7,9 | 7,2 | 16,9 | 3,7 | 6,1 |
| 5 | 7,0 | 10,7 | 12,5 | 5,0 | 7,6 | 9,7 | 8,3 | 19,1 | 4,4 | 8,1 |

**Hedef: kilo vermek, ekipman yok, 30 dk**

| Gün | Göğüs | Sırt | Omuz | Biceps | Triceps | Ön uyluk | Arka uyluk | Kalça | Baldır | Karın-bel |
|---|---|---|---|---|---|---|---|---|---|---|
| 2 | 6,3 | 6,1 | 3,2 | 0,2 | 3,2 | 6,1 | 2,8 | 12,3 | 0,8 | 4,3 |
| 3 | 9,2 | 9,3 | 4,6 | 0,4 | 4,6 | 9,7 | 3,8 | 17,5 | 1,4 | 6,3 |
| 4 | 8,9 | 8,9 | 4,4 | 0,5 | 4,5 | 9,4 | 3,7 | 16,9 | 1,3 | 10,2 |
| 5 | 8,9 | 9,0 | 4,4 | 0,8 | 4,4 | 9,3 | 3,7 | 16,8 | 1,3 | 10,2 |

**Hedef: kilo vermek, dambıl + sandalye, 30 dk**

| Gün | Göğüs | Sırt | Omuz | Biceps | Triceps | Ön uyluk | Arka uyluk | Kalça | Baldır | Karın-bel |
|---|---|---|---|---|---|---|---|---|---|---|
| 2 | 6,6 | 6,4 | 3,4 | 1,4 | 3,3 | 6,2 | 5,9 | 12,3 | 0,3 | 4,0 |
| 3 | 8,6 | 9,2 | 5,5 | 2,8 | 4,8 | 8,9 | 7,9 | 16,9 | 0,6 | 6,0 |
| 4 | 8,4 | 8,7 | 5,3 | 2,6 | 4,7 | 8,6 | 7,7 | 16,3 | 0,6 | 9,0 |
| 5 | 8,3 | 8,7 | 5,3 | 2,6 | 4,7 | 8,6 | 7,7 | 16,3 | 0,6 | 9,0 |

- Genel öneri kas gelişimi için büyük kas başına haftada yaklaşık 10 set ve üzeridir; yeni başlayanda daha azı da işe yarar.
- **Kalça herkeste fazla, arka uyluk ve baldır herkeste az.**
- Dambıllı kas planında 3 günden 4 güne çıkınca göğüs seti azalıyor (7,0 → 6,2). Gün ekleyen kişi bunu beklemez.
- Kilo planında 5. gün toparlanma günüdür; 4 günle aynı kuvvet işini yapar.

**Motorun kendi en az hedefinin altında kalan kas planları** (20, 30 ve 45 dk, 2–5 gün):

| Bölge | Ekipmansız | Dambıllı |
|---|---|---|
| Göğüs | %61 | %86 |
| Sırt | %44 | %56 |
| Omuz | %100 | %53 |
| Biceps | %100 | %58 |
| Triceps | %36 | %31 |
| Ön uyluk | %67 | %75 |
| Arka uyluk | %100 | %97 |
| Kalça | %3 | %6 |
| Baldır | %86 | %72 |
| Karın-bel | %14 | %25 |

Süre ve gün az olduğunda bir kısmı kaçınılmazdır. Uygulama bunu kişiye söylüyor: “Bu hafta önerilenden az çalışan kas grupların: …”.

### 8.4 En sık gelen hareketler

Seansların yüzde kaçında ana bölümde olduğu:

- **Kas, dambılsız:** Tek bacakla kalça köprüsü (%42), Y-T-W egzersizi (%42), Şınav (%35), Reverse Lunge (%30), Diz destekli Side Plank (%29), Parmak ucuna yükselme (%24), Tempo Squat (%19), Dead Bug (%18), Yerden nesne alma (%17), Oturarak havlu çekişi (%17), Kalça köprüsü (%16), Split Squat (%14)
- **Kas, dambıllı:** Dambılla çekiş (%46), Dumbbell Romanian Deadlift (%45), Dumbbell Shoulder Press (%40), Goblet Squat (%24), Diz destekli Side Plank (%22), Dumbbell Reverse Lunge (%18), Dumbbell Floor Press (%18), Reverse Lunge (%17), Dumbbell Glute Bridge (%16), Dead Bug (%15), Yerden nesne alma (%15), Split Squat (%14)
- **Kilo, dambılsız:** Tek bacakla kalça köprüsü (%53), Y-T-W egzersizi (%46), Tempo Squat (%43), Şınav (%40), Diz destekli Side Plank (%28), Kalça köprüsü (%24), Gölge boksu (%23), Dead Bug (%21), Duvarda Plank (%18), Patenci adımı (%16), Parmak ucuna yükselme (%15), Yüzüstü dirsek çekişi (%14)
- **Kilo, dambıllı:** Dumbbell Romanian Deadlift (%50), Goblet Squat (%43), Dambılla çekiş (%34), Gölge boksu (%23), Diz destekli Side Plank (%23), Şınav (%21), Dumbbell Floor Press (%21), Yerden nesne alma (%19), Dead Bug (%17), Dambılla sandalyeye squat (%15), Duvar şınavı (%13), Sandalyede Plank (%13)

### 8.5 Hafif kalan hareketler ne sıklıkla geliyor

Yine seansların yüzdesi. Temel dönem dahil; yeni başlayanda ilk haftalar için normaldir.

| Hareket | Kas, dambılsız | Kas, dambıllı | Kilo, dambılsız | Kilo, dambıllı |
|---|---|---|---|---|
| Yerden nesne alma | %17 | %15 | %0 | %19 |
| Duvarda Plank | %13 | %8 | %18 | %11 |
| Destekli Standing Bird Dog | %5 | %5 | %5 | %5 |
| Oturarak yürüyüş | %2 | %3 | %3 | %5 |
| Duvar şınavı | %13 | %13 | %13 | %13 |
| Sandalyede Plank | %5 | %7 | %7 | %13 |
| Havluyla izometrik çekiş | %12 | %4 | %12 | %5 |
| Diz destekli Side Plank | %29 | %22 | %28 | %23 |

### 8.6 Hiç gelmeyen ya da kullanılmayanlar

- **Denenen 1.770 kurulumun hiçbirinde gelmeyen:** Duvarda oturma, Sandalyeden kalkma, Dumbbell Split Squat, Barbell Deadlift, Barbell Floor Press. Barbell Floor Press güvenlik nedeniyle bilerek kapalı. Diğerleri başka tercih birleşimlerinde seyrek gelebilir.
- **Kurulumların %3'ünden azında gelen:** Side Lunge, Superman, Farmer's March, Dumbbell Sumo Squat, Single-Leg Dumbbell RDL, Lying Dumbbell Triceps Extension, Dumbbell Thruster, Barbell Biceps Curl, İzometrik kuadriseps egzersizi, Oturarak diz açma. Diz çevresi hareketleri yalnızca “Dizlerime nazik” diyene gelir.
- **Hiçbir hazır programda olmayan (35):** Topukları kalçaya çekme, Step-Back Burpee, Burpee, Plank Jack, Bulgarian Split Squat, Dizler yerde şınav, Pike şınavı, Sırtüstü bacak kaldırma, Plank to Push-Up, Boyun döndürme, Sandalyede üst sırt açma, Yerden kalkma, Farmer's March, Havluyla izometrik çekiş, Yüzüstü dirsek çekişi, Oturarak havlu çekişi, Duvarda Plank, Destekli Standing Bird Dog, Single-Leg Dumbbell RDL, Dumbbell Thruster, Dambılla parmak ucuna yükselme, Barbell Floor Press, İzometrik kuadriseps egzersizi, Havlu destekli diz ekstansiyonu, Oturarak diz açma, Düz bacak kaldırma, Ayakta yana bacak açma, Yan yatarak bacak açma, Destekli yarım squat, Dambılla sandalyeye squat, Destekli tek kol dambıl row, Hammer Curl, Concentration Curl, Resistance Band Biceps Curl, Triceps Kickback.
- **Ne planda ne programda olan:** Dumbbell Thruster (planda %1'den az) ve Barbell Floor Press.

### 8.7 Bir cevap değişince ne oluyor

Örnek kişi: kas hedefi, ara vermiş, 30 dk × 3 gün, dambıl + sandalye + mat. Her satırda yalnızca bir cevap değişti.

| Değişen cevap | Haftanın günleri | Toplam hafta | Ort. süre (5–8. hafta) | 6. haftanın ilk seansı (ana bölüm) |
|---|---|---|---|---|
| **Örnek kişi** | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Reverse Lunge 3×12/yan; Dambılla çekiş 2×11/yan; Dumbbell Shoulder Press 2×15; Dumbbell Romanian Deadlift 2×8; Ayaklar yüksekte şınav 2×16; Destekli Standing Bird Dog 2×9/yan |
| Ekipman yok | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 30 dk | Reverse Lunge 3×12/yan; Y-T-W egzersizi 4×9; Şınav 3×15; Yerden nesne alma 2×12; Destekli Standing Bird Dog 2×9/yan |
| Yalnız sandalye ve mat | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 30 dk | Reverse Lunge 3×12/yan; Y-T-W egzersizi 4×9; Ayaklar yüksekte şınav 4×6; Yerden nesne alma 3×12; Destekli Standing Bird Dog 2×9/yan |
| Dambıl + direnç bandı | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Reverse Lunge 3×12/yan; Dambılla çekiş 2×11/yan; Dumbbell Shoulder Press 2×15; Dumbbell Romanian Deadlift 2×8; Ayaklar yüksekte şınav 2×16; Diz destekli Side Plank 2×40 sn/yan |
| Dambıl + halter | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Reverse Lunge 3×12/yan; Dambılla çekiş 2×11/yan; Dumbbell Shoulder Press 2×14; Dumbbell Glute Bridge 2×10; Ayaklar yüksekte şınav 2×12; Destekli Standing Bird Dog 2×9/yan |
| Yeni başlıyorum, neredeyse hiç | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 28 dk | Reverse Lunge 2×8/yan; Dambılla çekiş 3×10/yan; Dumbbell Shoulder Press 3×11; Dizler yerde şınav 2×15; Yerden nesne alma 2×10; Bird Dog 2×14/yan |
| Düzenli yapıyorum, 3+ gün | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Dumbbell Reverse Lunge 3×6/yan; Dambılla çekiş 2×12/yan; Dumbbell Shoulder Press 2×17; Dumbbell Romanian Deadlift 2×19; Destekli Standing Bird Dog 2×9/yan |
| 10 dakika | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 10 dk | Reverse Lunge 2×10/yan; Dambılla çekiş 2×11/yan |
| 20 dakika | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 19 dk | Reverse Lunge 2×12/yan; Dambılla çekiş 2×11/yan; Ayaklar yüksekte şınav 2×6; Dumbbell Romanian Deadlift 2×8 |
| 45 dakika | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 43 dk | Reverse Lunge 3×12/yan; Dambılla çekiş 3×11/yan; Dumbbell Shoulder Press 3×15; Dumbbell Romanian Deadlift 3×14; Ayaklar yüksekte şınav 4×6; Dambılla parmak ucuna yükselme 3×14; Destekli Standing Bird Dog 2×9/yan |
| Haftada 2 gün | Tüm vücut A, Tüm vücut B | 16 | 29 dk | Goblet Squat 3×9; Şınav 3×14; Dumbbell Romanian Deadlift 3×10; Dambılla çekiş 3×14/yan; Dead Bug 2×15/yan |
| Haftada 4 gün | Üst A, Alt A, Üst B, Alt B | 16 | 27 dk | Şınav 5×15; Dambılla çekiş 4×10/yan; Dumbbell Shoulder Press 2×14; Y-T-W egzersizi 2×9; Dumbbell Biceps Curl 3×11 |
| Haftada 5 gün | Üst A, Alt A, Tüm vücut B, Üst B, Alt B | 16 | 26 dk | Ayaklar yüksekte şınav 5×12; Dambılla çekiş 3×14/yan; Dumbbell Shoulder Press 2×16; Y-T-W egzersizi 2×9; Dumbbell Biceps Curl 3×11 |
| Haftada 6 gün | Üst A, Alt A, Tüm vücut B, Üst B, Alt B, Toparlanma | 16 | 25 dk | Ayaklar yüksekte şınav 5×12; Dambılla çekiş 3×14/yan; Dumbbell Shoulder Press 2×16; Y-T-W egzersizi 2×9; Dumbbell Biceps Curl 3×11 |
| Kilo vermek | Tüm vücut A, Devre, Tüm vücut B | 20 | 28 dk | Goblet Squat 3×10; Ayaklar yüksekte şınav 3×12; Dumbbell Romanian Deadlift 3×15; Dambılla çekiş 2×12/yan; Dead Bug 2×15/yan |
| Kilo vermek + kas | Tüm vücut A, Devre, Tüm vücut B | 20 | 28 dk | Goblet Squat 3×10; Ayaklar yüksekte şınav 3×12; Dumbbell Romanian Deadlift 3×15; Dambılla çekiş 2×12/yan; Dead Bug 2×15/yan |
| Kondisyon | Kondisyon aralıkları, Tüm vücut A, Devre | 12 | 27 dk | Jumping Jack 3×40 sn; Ayakta diz çekme 3×40 sn/yan; Patenci sıçrayışı 3×40 sn; Gölge boksu 3×40 sn; Diz destekli Side Plank 2×40 sn/yan; Oturarak yürüyüş 2×45 sn; Step-Back Burpee 3×12 |
| Daha iyi duruş | Sırt ve kürek kemiği, Boyun, göğüs kafesi ve core, Tüm vücut A | 8 | 29 dk | Dambılla çekiş 4×11/yan; Dumbbell Romanian Deadlift 3×12; Y-T-W egzersizi 2×6; Diz destekli Side Plank 2×40 sn/yan; Sandalyede Plank 2×40 sn; Sandalyede üst sırt açma 1×8 |
| Esneklik | Hareketlilik ve esneme, Hareketlilik + hafif kuvvet, Hareketlilik ve esneme | 8 | 25 dk | Tandem duruşu 2×30 sn/yan; Oturarak kedi-deve 3×10; Oturarak gövde döndürme 3×8/yan; Omuz çevirme 2×30 sn; Oturarak öne eğilme 3×30 sn; Ayakta ön uyluk esnetme 3×30 sn/yan; Kapıda göğüs esnetme 3×30 sn/yan; Çocuk pozu 2×30 sn; Baldır esnetme 2×30 sn/yan |
| Denge | Denge ve bacaklar, Tüm vücut A, Dinamik denge ve kalça | 8 | 28 dk | Tandem duruşu 3×30 sn/yan; Saat yönlerine uzanma 3×6/yan; Goblet Squat 3×8; Dumbbell Glute Bridge 2×19; Yan yatarak bacak açma 2×15/yan; Destekli Standing Bird Dog 2×9/yan |
| Zıplama olmasın | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Reverse Lunge 3×12/yan; Dambılla çekiş 2×11/yan; Dumbbell Shoulder Press 2×15; Dumbbell Romanian Deadlift 2×8; Ayaklar yüksekte şınav 2×16; Destekli Standing Bird Dog 2×9/yan |
| Yere inmeyeyim | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 30 dk | Reverse Lunge 2×12/yan; Dambılla çekiş 2×11/yan; Dumbbell Shoulder Press 2×16; Dumbbell Romanian Deadlift 2×8; Sandalyede şınav 2×14; Destekli Standing Bird Dog 2×12/yan |
| Dizlerime nazik | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Sandalyeye dokunarak squat 3×15; Dambılla çekiş 2×11/yan; Dumbbell Shoulder Press 2×16; Dumbbell Romanian Deadlift 2×8; Ayaklar yüksekte şınav 2×16; Destekli Standing Bird Dog 2×9/yan |
| Belime nazik | Tüm vücut A, Tüm vücut B, Tüm vücut A | 16 | 29 dk | Reverse Lunge 3×12/yan; Destekli tek kol dambıl row 2×12/yan; Ayaklar yüksekte şınav 2×6; Dumbbell Glute Bridge 2×10; Yerden nesne alma 2×15; Destekli Standing Bird Dog 2×9/yan |

- “Zıplama olmasın” kas planının ana bölümünü değiştirmiyor, çünkü orada zıplama zaten yok. Yalnızca bazı ısınma hareketleri değişiyor.
- “Kilo vermek” ile “Kilo vermek + kas” 3 günde aynı seansı veriyor. İkinci hedefi seçmek bu kurulumda fark yaratmıyor.
- 10 dakikada seansa yalnızca 2 ana hareket sığıyor.

### 8.8 “Kolaydı” ve “zordu” demek neyi değiştiriyor

**K1, Hep “zordu”**

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta |
|---|---|---|---|---|---|
| Squat | Destekli yarım squat 2×8 | Destekli yarım squat 2×8 | Destekli yarım squat 2×8 | Destekli yarım squat 2×8 | Destekli yarım squat 2×8 |
| Lunge | Split Squat 2×6/yan | Split Squat 2×6/yan | Split Squat 2×6/yan | Split Squat 3×6/yan | Split Squat 3×6/yan |
| Göğüs itişi | Duvar şınavı 2×8 | Duvar şınavı 2×8 | Duvar şınavı 3×8 | Duvar şınavı 3×8 | Duvar şınavı 3×8 |
| Üst sırt | Havluyla izometrik çekiş 2×6 | Havluyla izometrik çekiş 2×6 | Havluyla izometrik çekiş 3×6 | Havluyla izometrik çekiş 3×6 | Havluyla izometrik çekiş 3×6 |
| Kalça köprüsü | Kalça köprüsü 2×10 | Kalça köprüsü 2×10 | Kalça köprüsü 2×10 | Kalça köprüsü 2×10 | Kalça köprüsü 2×10 |

**K1, Hep “tam bana göre”**

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta |
|---|---|---|---|---|---|
| Squat | Destekli yarım squat 2×10 | Destekli yarım squat 2×15 | Tempo Squat 2×15 | Tempo Squat 2×12 | Tempo Squat 2×12 |
| Lunge | Split Squat 2×6/yan | Split Squat 2×12/yan | Reverse Lunge 2×15/yan | Reverse Lunge 2×8/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 2×12/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Duvar şınavı 2×12 | Duvar şınavı 2×15 | Şınav 2×15 (3 sn iniş) | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) |
| Sırt çekişi | – | – | Oturarak havlu çekişi 2×12 | Oturarak havlu çekişi 2×12 | Oturarak havlu çekişi 2×12 |
| Üst sırt | Havluyla izometrik çekiş 2×10 | Havluyla izometrik çekiş 2×12 | – | – | – |
| Kalça köprüsü | Kalça köprüsü 2×14 | Kalça köprüsü 2×18 | Tek bacakla kalça köprüsü 2×10/yan (3 sn iniş) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) |
| Kalçadan eğilme | – | – | – | Yerden nesne alma 2×16 | Yerden nesne alma 2×6 (3 sn iniş + 1 sn bekle) |

**K1, Hep “kolaydı”**

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta |
|---|---|---|---|---|---|
| Squat | Destekli yarım squat 2×12 | Destekli yarım squat 2×15 | Tempo Squat 2×13 | Tempo Squat 2×12 | Tempo Squat 2×12 |
| Lunge | Split Squat 2×6/yan | Split Squat 2×12/yan | Reverse Lunge 2×6/yan (3 sn iniş) | Reverse Lunge 2×10/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 2×12/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Duvar şınavı 2×15 | Duvar şınavı 2×15 | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) |
| Sırt çekişi | – | – | Oturarak havlu çekişi 2×11 | Oturarak havlu çekişi 2×12 | Oturarak havlu çekişi 2×12 |
| Üst sırt | Havluyla izometrik çekiş 2×12 | Havluyla izometrik çekiş 2×12 | – | – | – |
| Kalça köprüsü | Kalça köprüsü 2×18 | Kalça köprüsü 2×18 | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) |
| Kalçadan eğilme | – | – | – | Yerden nesne alma 2×16 | Yerden nesne alma 2×6 (3 sn iniş + 1 sn bekle) |

**K2, Hep “zordu”**

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta |
|---|---|---|---|---|---|
| Squat | Dambılla sandalyeye squat 3×9, 10 kg | Dambılla sandalyeye squat 3×8, 8 kg | Dambılla sandalyeye squat 3×8, 4 kg | Sandalyeye dokunarak squat 3×8 | Sandalyeye dokunarak squat 3×8 |
| Lunge | Split Squat 3×9/yan | Split Squat 3×6/yan | Split Squat 3×6/yan | Split Squat 3×6/yan | Split Squat 3×6/yan |
| Göğüs itişi | Dizler yerde şınav 3×8 | Duvar şınavı 3×8 | Duvar şınavı 3×8 | Duvar şınavı 3×8 | Duvar şınavı 3×8 |
| Sırt çekişi | Destekli tek kol dambıl row 3×8/yan, 10 kg | Destekli tek kol dambıl row 3×8/yan, 4 kg | Destekli tek kol dambıl row 3×8/yan, 4 kg | Destekli tek kol dambıl row 3×8/yan, 4 kg | Destekli tek kol dambıl row 3×8/yan, 4 kg |
| Üst sırt | – | – | – | Yüzüstü dirsek çekişi 2×10 | – |
| Kalça köprüsü | Dumbbell Glute Bridge 2×10, 10 kg | – | – | – | – |
| Kalçadan eğilme | – | Yerden nesne alma 2×6 | Yerden nesne alma 2×6 | Yerden nesne alma 2×6 | Yerden nesne alma 2×6 |
| Yana omuz | Dumbbell Lateral Raise 3×10, 4 kg | – | – | – | – |

**K2, Hep “tam bana göre”**

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta |
|---|---|---|---|---|---|
| Squat | Dambılla sandalyeye squat 3×11, 10 kg | Goblet Squat 3×9, 10 kg | Goblet Squat 3×10, 12 kg | Goblet Squat 3×10, 14 kg | Goblet Squat 3×9, 16 kg |
| Lunge | Split Squat 3×9/yan | Reverse Lunge 3×8/yan | Bulgarian Split Squat 3×12/yan | Bulgarian Split Squat 3×8/yan (3 sn iniş) | Bulgarian Split Squat 2×10/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Dizler yerde şınav 3×15 | Ayaklar yüksekte şınav 2×8 | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) |
| Omuz itişi | – | Dumbbell Shoulder Press 2×13, 8 kg | Dumbbell Shoulder Press 3×8, 10 kg | Dumbbell Shoulder Press 2×12, 10 kg | Dumbbell Shoulder Press 2×8, 12 kg |
| Sırt çekişi | Destekli tek kol dambıl row 3×12/yan, 10 kg | Dambılla çekiş 3×15/yan, 10 kg | Dambılla çekiş 3×9/yan, 12 kg | Dambılla çekiş 3×10/yan, 14 kg | Dambılla çekiş 2×12/yan, 16 kg |
| Kalça köprüsü | Dumbbell Glute Bridge 2×14, 10 kg | – | – | – | – |
| Kalçadan eğilme | – | Dumbbell Romanian Deadlift 2×11, 10 kg | Dumbbell Romanian Deadlift 2×8, 16 kg | Dumbbell Romanian Deadlift 2×12, 20 kg | Dumbbell Romanian Deadlift 2×8, 20 kg (3 sn iniş) |
| Yana omuz | Dumbbell Lateral Raise 2×14, 4 kg | – | – | – | – |

**K2, Hep “kolaydı”**

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta |
|---|---|---|---|---|---|
| Squat | Dambılla sandalyeye squat 3×12, 10 kg | Goblet Squat 3×10, 10 kg | Goblet Squat 3×8, 14 kg | Goblet Squat 3×12, 16 kg | Goblet Squat 3×14, 20 kg |
| Lunge | Split Squat 3×9/yan | Reverse Lunge 3×10/yan | Bulgarian Split Squat 3×15/yan | Bulgarian Split Squat 3×6/yan (3 sn iniş + 1 sn bekle) | Bulgarian Split Squat 2×12/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Dizler yerde şınav 3×15 | Ayaklar yüksekte şınav 2×14 | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) |
| Omuz itişi | – | Dumbbell Shoulder Press 2×16, 8 kg | Dumbbell Shoulder Press 2×16, 10 kg | Dumbbell Shoulder Press 2×14, 12 kg | Dumbbell Shoulder Press 2×14, 14 kg |
| Sırt çekişi | Destekli tek kol dambıl row 2×12/yan, 10 kg | Dambılla çekiş 2×12/yan, 10 kg (3 sn iniş) | Dambılla çekiş 2×10/yan, 14 kg | Dambılla çekiş 2×10/yan, 16 kg (3 sn iniş) | Dambılla çekiş 2×12/yan, 20 kg |
| Kalça köprüsü | Dumbbell Glute Bridge 2×14, 10 kg | – | – | – | – |
| Kalçadan eğilme | – | Dumbbell Romanian Deadlift 2×12, 10 kg | Dumbbell Romanian Deadlift 2×12, 20 kg | Dumbbell Romanian Deadlift 2×8, 20 kg (3 sn iniş + 1 sn bekle) | Dumbbell Romanian Deadlift 2×12, 20 kg (3 sn iniş + 1 sn bekle) |
| Yana omuz | Dumbbell Lateral Raise 2×16, 4 kg | – | – | – | – |

- Hep “zordu” diyen kişi en alt basamakta kalıyor ve seansı kısalıyor. Motor onu zorlamıyor ama **neden zor geldiğini de sormuyor** (kötü uyku, yanlış kilo, form, ağrı).
- Hep “kolaydı” diyen dambıllı kişi, Romanian Deadlift'te 8. haftada 20 kg'a çıkıyor. Evdeki en ağır dambıl bitince tekrar ve tempoyla devam ediyor.

## 9. Bilinen sorunlar

### Plan

| # | Sorun | Kime dokunur | Önem |
|---|---|---|---|
| P-1 | Dambılsızda zor basamak bitiyor, ilerleme duruyor | Dambılı olmayan herkes, 9–16. haftadan sonra | Çok yüksek |
| P-2 | Ekipmansız yeni başlayan duvar şınavından tam şınava, yarım squattan Tempo Squat'a atlıyor | “Ekipman yok” diyen yeni başlayan, 5. hafta | Çok yüksek |
| P-3 | 2–3 günlük kas planında ve kilo planlarında kol yok | Kas isteyenlerin çoğu | Çok yüksek |
| P-4 | Arka uyluk az; ekipmansız gerçek bir hareket yok | Herkes | Yüksek |
| P-5 | Plan bitince “sırada ne var” yok | Planı bitiren, yani en sadık kullanıcı | Yüksek |
| P-6 | Dambılı olana “Yerden nesne alma”, “Duvarda Plank” geliyor | Dambılı olan | Yüksek |
| P-7 | Halterde ağırlık artmazsa en düşük tekrarda kalıyor; 25 kg altında kilo yazmıyor | Halteri olan | Yüksek |
| P-8 | Halterle çekiş ve deadlift, dambılı da olana gelmiyor | Halter + dambılı olan | Orta |
| P-9 | Uzun seansın sonu yürüyüş, patenci adımı ve boyun hareketiyle doluyor | Düzenli çalışan, 45 dk, ilk haftalar | Orta |
| P-10 | Gün ekleyince göğüs azalabiliyor | Kas, 3 günden 4 güne geçen | Orta |
| P-11 | Karın için basamak az: Dead Bug, yan plank ve plank'in zoru yok | Göbeğini eritmek ve karın isteyen | Yüksek |

### Hazır programlar

| Program | Sorun |
|---|---|
| Tempo Yükselt | Zıplama çok: Jumping Jack, High Knees, Patenci sıçrayışı ve Jump Squat aynı programda. Fazla kilolu biri için ilk haftadan ağır. |
| Sessiz Kardiyo | Tek seans var; haftada 4 kez aynısı tekrarlanıyor. |
| Güçlenmeye Başla | Çekme çok zayıf: sırt için yalnızca kürek kemiklerini yaklaştırma var. Açıklaması “çekme öğretir” diyor. |
| Vücut Ağırlığıyla Güç | Çekme hareketi yok; üç seansın üçünde de şınav var. Sırt ve biceps neredeyse hiç çalışmıyor. |
| Dambılla Güç | En dengeli program. Ama hangi kilodan başlanacağını ve ne zaman artırılacağını söylemiyor. |
| Halterle Temel Güç | Baş üstü itme yok. Kilo önerisi yok. Rack (sehpa) istemeyen hareketlerden kurulu; bu yüzden halterle squat ve bench press yok. |
| Alt Vücut Gücü | Kalçadan eğilme (Romanian Deadlift gibi) yok; arka uyluk zayıf kalıyor. |
| Üst Vücut ve Duruş | Direnç bandı gerekiyor ama açıklamasında yazmıyor. |
| Dik ve Rahat | İkinci seansında bant gerekiyor ama açıklamasında yazmıyor. |
| Sırt ve Kürek Kemiği | Bant gerekiyor ama açıklamasında yazmıyor. Superman hareketinin bele bindirdiği yük tartışmalı. |
| Esnek ve Hareketli | Isınma yok. |
| Sağlam Adımlar | Side Plank denge programında yabancı duruyor. |
| Kondisyon 2 | Zıplamalı High Knees hemen ısınmadan sonra geliyor. |
| Bütün güç programları | Ağırlık önerisi yok; 6 hafta boyunca aynı hareket, yalnızca tekrar artıyor (%35'e kadar) |
| Kondisyon Temeli, Sessiz Kardiyo | Üst vücut neredeyse yok; Sessiz Kardiyo'da bacak kuvveti de yok |

**Yazan süre ile hesaplanan süre tutmayanlar:** Alt Vücut Gücü 20 dk yazıyor, 29–32 dk sürüyor. Denge ve Günlük Güç 10 yazıyor, 14–16. Sağlam Adımlar 12 yazıyor, 16–17. Aktif Başlangıç 15 yazıyor, 17–20. Dambılla Güç 25 yazıyor, 33'e çıkıyor. Kalça Açılımı 10 yazıyor, 6. Akşam Gevşemesi 8 yazıyor, 6.

**Açıklaması içeriğiyle uyuşmayanlar:** Vücut Ağırlığıyla Güç “ekipmansız” diyor ama Chair Dip için sandalye istiyor. Halterle Temel Güç “yükü kademeli artıran” diyor ama uygulama kilo artırmayı söylemiyor.

### Tek tek hareketler

| Hareket | Sorun |
|---|---|
| Y-T-W egzersizi, Saat yönlerine uzanma | Bir tekrarın ne olduğu belirsiz (üç harf mi, bir harf mi) |
| İzometrik kuadriseps | 10 tekrar toplam mı, her bacak için mi belirsiz |
| Barbell Romanian Deadlift | Orta seviye ama barı yerden almak için Deadlift bilmek gerekiyor |
| Chair Dip | Omzu geniş açıya zorlayabilir; omuz sorunu olan için kısıt yok |
| Superman | Bele binen yük benzerlerinden fazla; Bird Dog daha hafif seçenek |
| Dambılla çekiş ve Destekli tek kol dambıl row | Neredeyse aynı hareket |
| Diz destekli Side Plank | Tek yan plank bu; en sık gelen gövde hareketi ve zor hâli yok |
| Dumbbell Shoulder Press → kolayı Wall Angel | Biri güç, biri hareketlilik |
| Chair Dip → kolayı Duvar şınavı | Farklı hareket |
| Diz destekli Side Plank → kolayı Sandalyede Plank | Yan yerine ön gövde |
| Pallof Press → kolayı Dead Bug | Farklı iş |
| Sandalyeden kalkma → zoru Sandalyeye dokunarak squat | Sıra ters: dokunup kalkmak daha kolay |
| Çeneyi geriye çekme → zoru Wall Angel | Farklı bölge |
| Destekli tek ayak dengesi → zoru Single-Leg Romanian Deadlift | Çok büyük sıçrama |
| Dambılla çekiş, boyun-omuz esnetme, tek ayak dengesi, izometrik kuadriseps | Sandalye gerekiyor ama yazmıyor |
| Havlulu hareketler | Havlu gerekiyor ama ekipman olarak yazmıyor |

### Görseller

**Kritik (yanlış hareketi gösteriyor):** Ayakta diz çekme, Plank, Diz destekli Side Plank, Dead Bug, Duvarda Plank, Destekli Standing Bird Dog.

**Orta (metinle uyuşmuyor):** Topukları kalçaya çekme, Patenci sıçrayışı, Plank Jack, Dambılla çekiş, Standing Side Crunch, Kürek kemiklerini birbirine yaklaştırma, Oturarak gövde döndürme, Kalça çevirme, Pelvik tilt, Duvarda pelvik tilt, Ayak bileği çevirme, Boyun-omuz esnetme, Arka uyluk esnetme, Yerden nesne alma, Diyafram nefesi, Kutu nefesi, Uzun nefes verme, Havluyla izometrik çekiş, Yüzüstü dirsek çekişi.

Bazı hareketlerde iki sabit fotoğraf hareketi anlatmaya yetmiyor; kısa video planlanıyor. Bu yüzden önce listenin kesinleşmesi gerekiyor, yoksa çıkacak hareket için de video çekilir.

## 10. Taslak öneri: kalsın, düzelsin, çıksın, eklensin

Bu bölüm tartışmayı başlatmak içindir. Hiçbiri uygulanmadı, son karar fizyoterapistin.

### Eklensin: önce bu 10 hareket

Her biri 8. bölümde ölçülen bir boşluğu kapatıyor.

| # | Hareket | Ekipman | Hangi boşluk | Merdivendeki yeri |
|---|---|---|---|---|
| 1 | Dar tutuşlu şınav | yok | Ekipmansız triceps yok | Şınavdan sonra |
| 2 | Tek bacakla sandalyeye oturup kalkma | sandalye | Ekipmansız zor squat yok | Tempo Squat'tan sonra |
| 3 | Köprüde topukla uzaklaşma (hamstring walkout) | yok | Ekipmansız arka uyluk yok | Tek bacak köprünün yanında |
| 4 | Düz bacakla Side Plank | yok | Yan plankın zoru yok | Diz destekliden sonra |
| 5 | Ters mekik (reverse crunch) | yok | Karın basamağı az | Dead Bug'dan sonra |
| 6 | Hollow hold | yok | Zor karın yok | Ters mekikten sonra |
| 7 | Dumbbell Hip Thrust | dambıl + koltuk ya da sandalye | Kalça için ağır hareket yok | Dumbbell Glute Bridge'den sonra |
| 8 | Baş üstü triceps extension | dambıl | Triceps için iki hareket var | Kickback'in yanında |
| 9 | Dumbbell Pullover | dambıl | Geniş sırt yalnızca row ile çalışıyor | Sırt ailesi |
| 10 | Basamağa çıkma (step-up) | sağlam basamak | Günlük hayata yakın tek bacak gücü yok | Lunge ailesi |

**İkinci adım, yeni ekipman isterse:** kapı barfiksi (asılı kalma → negatif barfiks → barfiks), bantla yukarıdan çekiş, bantla face pull, halterle baş üstü itme.

### Çıksın ya da birleşsin

| Hareket | Öneri | Neden |
|---|---|---|
| Barbell Floor Press | Çıksın | Yalnızken barın altında kalma riski; planda ve programda yok |
| Dumbbell Thruster | Bir programa girsin ya da çıksın | Neredeyse hiçbir yerde kullanılmıyor |
| Farmer's March | Çıksın | Dumbbell Suitcase Carry ile neredeyse aynı iş; ikisinden biri yeter |
| Dambılla çekiş + Destekli tek kol dambıl row | Birleşsin; ikincisi iki kol eğilerek çekiş olsun | Aynı hareket |
| İzometrik kuadriseps, Havlu destekli diz ekstansiyonu, Oturarak diz açma, Düz bacak kaldırma | Genel listede görünmesin, “diz dostu” bölümünde kalsın | Hedef kitle için güç hareketi değil |
| Sandalyeden kalkma | Test ve denge programında kalsın, kas listesinden çıksın | Sandalyeye dokunarak squat ile aynı iş |

### Düzelsin

1. Ekipmansız yeni başlayanda basamak atlanmasın: duvar şınavı → dizler yerde şınav → şınav; yarım squat → squat → Tempo Squat.
2. Haftada 2–3 günlük kas planına ve “kilo + kas” planına en az haftada 2 kez kol yeri.
3. Dambılı olana ana bölümde “Yerden nesne alma” gelmesin; Temel dönemden sonra “Duvarda Plank” ve “Destekli Standing Bird Dog” kimseye gelmesin (tercihi gerektirmiyorsa).
4. Halter: ilk geçişte kilo söylensin; birkaç kez artırılmazsa tekrar artmaya devam etsin.
5. Güçlenmeye Başla ve Vücut Ağırlığıyla Güç programlarına çekme.
6. Dambıl ve halter programlarına “hangi kiloyla başla, ne zaman artır” bilgisi ya da plandaki ağırlık önerisi.
7. Süre ve açıklama uyuşmazlıkları.
8. Plan bitince ikinci bir dönem: yeni hareketlerle ya da yeni hedefle devam.
9. 9. bölümdeki kolay-zor bağlantıları.

### Kalsın

Şınav ailesi, squat ve lunge ailesi, dambıl hareketlerinin çoğu, Dead Bug, Bird Dog, plank, Y-T-W, mobilite ve esnemeler. Bunlar güvenli, bilinen ve çok kullanılan hareketler.

## 11. ChatGPT'ye sorulacaklar ve hazır mesaj

Aşağıdaki metni bu dosyayla birlikte gönder:

```text
Sana Evenly adlı ev egzersizi uygulamamın egzersiz raporunu yüklüyorum. Ben fizyoterapistim.
Deneyimli bir kuvvet antrenörü ve ürün danışmanı gibi eleştirel düşün. Beni onaylama, yanlışımı söyle.

Kurallar:
- Hareketlerden söz ederken rapordaki kimliği (örnek: push_up) yaz.
- Raporda olmayan bir bilgiyi uydurma. Emin değilsen söyle.
- Bir öneriyi bilimsel bilgiye dayandırıyorsan kaynağını yaz.
- Her yeni hareketin bedeli var: görsel, video, 4 dilde metin, onay. Az ve etkili öner.
- Hedef kitle: evde kas yapmak isteyen sıradan insanlar ve kilo verip hayalindeki vücuda dönmek isteyenler.

Önce 1-11. bölümleri oku. Sonra tek tek şu soruları tartışalım. Her seferinde yalnızca bir soruya cevap ver ve benim cevabımı bekle.
```

**Sorular**

1. Dambılsız plan 9. haftadan sonra nasıl zorlaşmalı? Hangi en az sayıda hareket bunu çözer?
2. Haftada 3 gün, 30 dakikada kol çalışması seansa nasıl girer? Ne çıkmalı?
3. 10. bölümdeki 10 yeni hareketten hangileri gereksiz, hangisi eksik?
4. Listeden hangi hareketler çıkmalı ya da birleşmeli?
5. Fazla kilolu, yeni başlayan ve ekipmansız biri için ilk 4 hafta ve 5. haftadaki geçiş doğru mu? (Ek C, K4 ve K7)
6. Düzenli çalışan, dambıllı biri için set, tekrar ve ağırlık artışı mantıklı mı? (Ek C, K3)
7. 16 hafta bitince ne olmalı ki kişi devam etmek istesin?
8. Hazır programların 24'ü de gerekli mi? Hangileri birleşir, hangileri baştan yazılır?
9. Hazır programlar kişisel plan gibi mi ilerlemeli, yoksa sabit mi kalmalı?
10. “Kolaydı / tam bana göre / zordu” yeterli mi, yoksa “kaç tekrar daha yapabilirdin?” mi sorulmalı?
11. İlk 2 ücretsiz seans kişiye planın değerini gösteriyor mu? Bu iki seansta ne olmalı?
12. AI koç hangi 10–15 harekette çok iyi olmalı, diğerlerinde kapatılmalı mı?

**Kararları geri getirirken** şu tablo yeterli:

| kimlik | karar (kalsın / düzelsin / çıksın / eklensin) | neden | düzelecekse ne değişecek |
|---|---|---|---|

## 12. Ek A: 134 hareketin tam kartı

Kartlardaki yüzdeler 4. bölümdekiyle aynıdır: o hedefle denenen kurulumların yüzde kaçında ana bölüme geldiği. “Diğer hedefler” kondisyon, duruş, esneklik ve dengedir. “Kolayı → zoru” uygulamadaki bağlantıdır; bazıları 9. bölümde sorunlu olarak listelendi.

### A. Bacak: squat, lunge ve benzerleri (16)

#### 1. Side Lunge (`side_lunge`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** iç uyluk, ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde, dik dur. 2) Yana geniş bir adım at; o dizini bükerek kalçanı geriye gönder, diğer bacağın düz kalsın. 3) Büktüğün bacakla yeri iterek ortaya dön; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçanı geriye gönder
- **Nerede hissedilir:** İç uyluğunda gerilme, uyluğunda ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizin içe kapanması · Topuğun yerden kalkması
- **Kolayı → zoru:** Sumo Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Alt Vücut Gücü. Kişisel plan: ana bölümde kas %1’den az, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Başlangıçta ayaklar metindekinden geniş.

#### 2. Split Squat (`split_squat`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir ayağın önde, diğeri arkada geniş bir adım duruşu al; arka topuğun kalkık. 2) Gövden dik, arka dizini yere doğru indir. 3) Ön ayağınla yeri iterek kalk; set bitince taraf değiştir.
- **Kısa ipucu:** Ağırlığını ön ayağında tut
- **Nerede hissedilir:** Ön bacakta uyluk ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Ön dizin içe kayması
- **Kolayı → zoru:** yok → **bu** → Reverse Lunge
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Halterle Temel Güç, Sağlam Adımlar. Kişisel plan: ana bölümde kas %63, kilo %56, diğer hedefler %33.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 3. Reverse Lunge (`reverse_lunge`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde, dik dur. 2) Bir ayağınla geriye uzun bir adım at, iki dizini bükerek in. 3) Ön ayağınla yeri iterek başlangıca dön; set bitince taraf değiştir.
- **Kısa ipucu:** Ön dizin ayağının üstünde kalsın
- **Nerede hissedilir:** Kalçada ve uylukta çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdenin öne çökmesi · Ön dizin içe kayması
- **Kolayı → zoru:** Split Squat → **bu** → Bulgarian Split Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç, Alt Vücut Gücü, Kondisyon 2. Kişisel plan: ana bölümde kas %71, kilo %40, diğer hedefler %35.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 4. Dumbbell Reverse Lunge (`dumbbell_reverse_lunge`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Her elinde bir dambılla dik dur, kolların yanında. 2) Bir ayağınla geriye uzun bir adım at, iki dizini bükerek in. 3) Ön ayağınla yeri iterek başlangıca dön; set bitince taraf değiştir.
- **Kısa ipucu:** Ön dizin ayağının üstünde kalsın
- **Nerede hissedilir:** Öndeki bacağının uyluğunda ve kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Öndeki dizi içe düşürmek · Arka dizi yere vurmak
- **Kolayı → zoru:** Reverse Lunge → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %18, kilo %16, diğer hedefler %8.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 5. Dumbbell Split Squat (`dumbbell_split_squat`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Her elinde bir dambılla geniş bir adım duruşu al; arka topuğun kalkık. 2) Gövden dik, arka dizini yere doğru indir. 3) Ön ayağınla yeri iterek kalk; set bitince taraf değiştir.
- **Kısa ipucu:** Düz aşağı in, düz yukarı kalk
- **Nerede hissedilir:** Öndeki bacağının uyluğunda ve kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Öne doğru kaymak · Ön topuğu kaldırmak
- **Kolayı → zoru:** Split Squat → **bu** → Bulgarian Split Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: denenen kurulumlarda hiç gelmedi.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 6. Bulgarian Split Squat (`bulgarian_split_squat`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · İleri · Ayakta · Sandalye
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya; önünde dur ve arka ayağının üstünü oturma yerine koy. 2) Ağırlığın ön ayağında, ön dizini bükerek kontrollü in. 3) Ön ayağınla yeri iterek kalk; set bitince taraf değiştir.
- **Kısa ipucu:** Ağırlığını ön ayağında tut
- **Nerede hissedilir:** Ön bacakta yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Arka bacağa yüklenmek · Ön dizin içe kayması
- **Kolayı → zoru:** Split Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %16, kilo %4, diğer hedefler %7.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 7. Sandalyeye dokunarak squat (`box_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sandalyenin önünde, sırtın ona dönük dur; ayakların kalça genişliğinde. 2) Kalçanı geriye göndererek in ve sandalyeye hafifçe dokun. 3) Ağırlığını bırakmadan, ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Hafifçe dokun ve kalk
- **Nerede hissedilir:** Uyluk önünde ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Sandalyeye çökmek · Dizleri içe kapatmak
- **Kolayı → zoru:** yok → **bu** → Squat
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Güçlenmeye Başla, Kondisyon Temeli, Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %10, kilo %10, diğer hedefler %10.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 8. Squat (`squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça ile omuz genişliği arasında, ayak uçların hafif dışa dönük dur. 2) Kalçanı geriye ve aşağı gönder; göğsün açık, topukların yerde kalsın. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Dizlerin ayak uçlarını izlesin
- **Nerede hissedilir:** Uyluk önü ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Dizlerin içe kapanması · Topukların kalkması
- **Ek not:** Derinlik zamanla gelir. Dizin ayak ucunu biraz geçmesi sorun değil; önemli olan dizin içe kapanmaması.
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → Tempo Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç, Alt Vücut Gücü, Kondisyon 2. Kişisel plan: ana bölümde kas %6, kilo %35, diğer hedefler %18.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 9. Sumo Squat (`sumo_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça, iç uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Ayaklarını omuzlarından geniş aç, ayak uçlarını dışa çevir. 2) Gövden dik, dizlerini ayak uçlarının yönünde bükerek in. 3) Ayaklarınla yeri iterek kalk, üstte kalçanı sık.
- **Kısa ipucu:** Dizlerini dışa aç
- **Nerede hissedilir:** İç uyluğunda, uyluğunun önünde ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizlerin içe kapanması · Öne eğilmek
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç. Kişisel plan: ana bölümde kas %15, kilo %16, diğer hedefler %18.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 10. Sandalyeden kalkma (`sit_to_stand`)

- **Künye:** Fonksiyonel, squat · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sandalyenin ön kısmına otur; ayakların kalça genişliğinde, dizlerinin biraz gerisinde. 2) Gövdeni öne eğ, ayaklarınla yeri iterek ellerini kullanmadan kalk. 3) Kalçanı geriye göndererek kontrollü şekilde otur.
- **Kısa ipucu:** Öne eğil, sonra kalk
- **Nerede hissedilir:** Uyluğunun önünde ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sandalyeye çökmek · Dizleri içe kapatmak
- **Ek not:** Günlük hayatta en çok kullandığın güç hareketlerinden biridir. Gerekirse önce ellerinden destek al.
- **Kolayı → zoru:** yok → **bu** → Sandalyeye dokunarak squat
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın tam açılmaması.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: denenen kurulumlarda hiç gelmedi.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Tam oturur kare yok.

#### 11. Destekli yarım squat (`supported_partial_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Duvara ya da sağlam bir sandalyenin arkasına tutun, ayakların kalça genişliğinde. 2) Kalçanı geriye iterek dizlerini biraz bük; ağrısız açıklıkta kal. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Ağrısız açıklıkta kal
- **Nerede hissedilir:** Uyluklarında ve kalçanda hafif çalışma.
- **Dikkat, sık yapılan hatalar:** Derine inmek · Dizleri içe kapatmak
- **Kolayı → zoru:** yok → **bu** → Sandalyeye dokunarak squat
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %14, kilo %14, diğer hedefler %20.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 12. Dambılla sandalyeye squat (`goblet_box_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Dambıl + Sandalye
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtın sandalyeye dönük dur; hafif bir dambılı iki elinle göğsünde dik tut. 2) Kalçanı geriye göndererek in ve sandalyeye hafifçe dokun. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Hafifçe dokun ve kalk
- **Nerede hissedilir:** Uyluklarında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sandalyeye oturup dinlenmek · Dizleri içe kapatmak
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → Goblet Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %33, kilo %33, diğer hedefler %26.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 13. Tempo Squat (`tempo_squat`)

- **Künye:** Kuvvet, squat · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Squat duruşunda başla; ayak uçların hafif dışa dönük. 2) Dört saniyede, yavaşça in. 3) Altta bir saniye bekle, sonra kontrollü kalk.
- **Kısa ipucu:** Dört saniyede in
- **Nerede hissedilir:** Bacaklarda yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** İnişi hızlandırmak · Altta gevşemek
- **Kolayı → zoru:** Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç. Kişisel plan: ana bölümde kas %36, kilo %49, diğer hedefler %49.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 14. Goblet Squat (`goblet_squat`)

- **Künye:** Kuvvet, squat · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dambılı iki elinle göğsünün önünde dik tut; ayakların kalça ile omuz genişliği arasında. 2) Kalçanı geriye ve aşağı gönder; sırtın düz, topukların yerde kaldığı sürece in. 3) Göğsün açık, ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Göğsünü açık tut
- **Nerede hissedilir:** Bacaklarda ve karında çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtın yuvarlanması · Dambılı göğüsten uzaklaştırmak
- **Kolayı → zoru:** Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %50, kilo %50, diğer hedefler %37.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 15. Dumbbell Sumo Squat (`dumbbell_sumo_squat`)

- **Künye:** Kuvvet, squat · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça, iç uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayaklarını omuzlarından geniş aç, uçlarını dışa çevir; tek dambılı iki elinle, kolların aşağıda tut. 2) Gövden dik, dizlerini ayak uçlarının yönünde bükerek in. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Dizlerini dışa aç
- **Nerede hissedilir:** İç uyluğunda, uyluğunun önünde ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizleri içe düşürmek · Sırtı yuvarlamak
- **Kolayı → zoru:** Sumo Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %1, kilo %2, diğer hedefler %4.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 16. Duvarda oturma (`wall_sit`)

- **Künye:** Kuvvet, squat · Orta · Duvarda · Duvar
- **Çalışan bölge:** ön uyluk; yardımcı: kalça
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sırtını duvara yasla, ayaklarını bir iki adım öne al. 2) Dizlerin yaklaşık dik açıya gelene kadar aşağı kay; zorlanıyorsan daha yukarıda kal. 3) Rahat nefes alarak bekle, sonra duvardan destekle kalk.
- **Kısa ipucu:** Sırtını duvarda tut
- **Nerede hissedilir:** Uyluğunun önünde yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Nefesi tutmak · Elleri uyluklara bastırmak
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Az çömelme.
- **Nerede geçiyor:** Hazır program: Alt Vücut Gücü. Kişisel plan: denenen kurulumlarda hiç gelmedi.
- **Durum:** metin onayı verildi · görsel sorunsuz

### B. Kalça ve arka bacak (10)

#### 17. Kalça köprüsü (`glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan; dizlerin bükük, ayakların kalça genişliğinde yerde. 2) Ayaklarınla yeri iterek kalçanı omuzlarınla dizlerin arasında düz bir çizgiye kadar kaldır. 3) Üstte bir saniye kalçanı sık, yavaşça in.
- **Kısa ipucu:** Kalçanı sık, belini zorlama
- **Nerede hissedilir:** Kalçanda ve uyluğunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Beli aşırı kavislendirmek
- **Ek not:** Yukarıda kaburgalar aşağıda kalsın; hareket belden değil kalçadan gelir.
- **Kolayı → zoru:** yok → **bu** → Tek bacakla kalça köprüsü
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta kalça ekstansiyonu
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dik ve Rahat, Core ve Pelvis Kontrolü. Kişisel plan: ana bölümde kas %27, kilo %27, diğer hedefler %30.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 18. Ayakta kalça ekstansiyonu (`standing_hip_extension`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Duvara dönük dur, ellerini duvara koy ve hafifçe öne yaslan. 2) Kalçanı sıkarak bir bacağını düz şekilde geriye uzat; gövden kıpırdamasın. 3) Ayağını yavaşça indir; set bitince taraf değiştir.
- **Kısa ipucu:** Belini kavislendirme
- **Nerede hissedilir:** Geriye uzattığın bacağın kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Bacağı belden savurmak
- **Kolayı → zoru:** yok → **bu** → Kalça köprüsü
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç. Kişisel plan: ana bölümde kas %19, kilo %18, diğer hedefler %23.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 19. Dumbbell Glute Bridge (`dumbbell_glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Başlangıç · Yerde · Dambıl (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; dambılı iki elinle kalçanın önünde, leğen kemiğinin üzerinde tut. 2) Ayaklarınla yeri iterek kalçanı kaldır. 3) Üstte bir saniye kalçanı sık, yavaşça in.
- **Kısa ipucu:** Kalçanı sık, belini kavislendirme
- **Nerede hissedilir:** Kalçanda ve uyluğunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Beli aşırı kavislendirmek · Ayak uçlarından itmek
- **Kolayı → zoru:** Kalça köprüsü → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %36, kilo %36, diğer hedefler %31.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 20. Tek bacakla kalça köprüsü (`single_leg_glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk, yan kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; bir bacağını düz uzat. 2) Yerdeki ayağınla iterek kalçanı kaldır, iki yanı aynı hizada tut. 3) Yavaşça in; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçanın iki yanını eşit tut
- **Nerede hissedilir:** Yerdeki bacağının kalçasında yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın bir yana düşmesi · Beli kavislendirmek
- **Kolayı → zoru:** Kalça köprüsü → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Alt Vücut Gücü. Kişisel plan: ana bölümde kas %45, kilo %40, diğer hedefler %44.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 21. Barbell Glute Bridge (`barbell_glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Halter (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yerde otur, bara havlu ya da ped sar ve kalça kıvrımına yuvarla. 2) Sırtüstü uzan, dizlerin bükük; barı iki elinle tutup ayaklarınla yeri iterek kalçanı kaldır. 3) Üstte kalçanı sık, yavaşça in.
- **Kısa ipucu:** Kaburgalarını aşağıda tut
- **Nerede hissedilir:** Kalçanda belirgin çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dizleri içe düşürmek
- **Kolayı → zoru:** Dumbbell Glute Bridge → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: ana bölümde kas %9, kilo %9, diğer hedefler %11.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 22. Yerden nesne alma (`pick_up_hinge`)

- **Künye:** Fonksiyonel, kalçadan eğilme / köprü · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** arka uyluk, kalça; yardımcı: bel
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Ayaklarının hemen önüne hafif bir nesne koy, ayakların kalça genişliğinde dur. 2) Kalçanı geriye it, dizlerini bük ve sırtın düz kalırken nesneyi tut. 3) Nesneyi gövdene yakın tutarak ayaklarınla yeri it ve doğrul.
- **Kısa ipucu:** Nesneyi gövdene yakın tut
- **Nerede hissedilir:** Kalçanda ve uyluklarında çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlayarak uzanmak · Nesneyi uzaktan kaldırmak
- **Kolayı → zoru:** Hip Hinge → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %68, kilo %33, diğer hedefler %33.
- **Durum:** metin onayı verildi · görsel orta öncelikli sorun: Yerde alınacak nesne yok.

#### 23. Dumbbell Romanian Deadlift (`dumbbell_rdl`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Ayakta · Dambıl
- **Çalışan bölge:** arka uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dik dur; dambıllar uyluklarının önünde, dizlerin hafif bükük. 2) Kalçanı geriye iterek dambılları bacaklarına yakın indir; uyluğunun arkası gerilince dur. 3) Kalçanı öne getirerek doğrul.
- **Kısa ipucu:** Kalçanı geriye it
- **Nerede hissedilir:** Uyluğunun arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Dambılları bacaktan uzaklaştırmak
- **Kolayı → zoru:** Hip Hinge → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %38, kilo %41, diğer hedefler %31.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 24. Barbell Romanian Deadlift (`barbell_rdl`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Ayakta · Halter
- **Çalışan bölge:** arka uyluk, kalça
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Barı yerden Deadlift ile kaldırıp dik dur; dizlerin hafif bükük. 2) Kalçanı geriye iterek barı bacaklarına yakın indir; uyluğunun arkası gerilince dur. 3) Kalçanı öne getirerek doğrul.
- **Kısa ipucu:** Kalçanı geriye it
- **Nerede hissedilir:** Uyluğunun arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizleri fazla bükmek · Sırtı yuvarlamak
- **Kolayı → zoru:** Dumbbell Romanian Deadlift → **bu** → Barbell Deadlift
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: ana bölümde kas %11, kilo %11, diğer hedefler %16.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 25. Barbell Deadlift (`barbell_deadlift`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · İleri · Ayakta · Halter
- **Çalışan bölge:** arka uyluk, kalça, ön uyluk; yardımcı: üst sırt
- **Temel doz:** 6 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde, bar ayaklarının orta hizasında; kalçandan eğil, dizlerini bük ve barı bacaklarının hemen dışından tut. 2) Göğsünü aç, sırtını düzle, karnını sık; ayaklarınla yeri iterek barı bacaklarına yakın kaldır. 3) Dik dur; kalçanı geriye göndererek barı aynı yoldan yere indir.
- **Kısa ipucu:** Barı bacaklarına yakın tut
- **Nerede hissedilir:** Kalçanda, uyluğunun arkasında ve sırtında çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Barı vücuttan uzaklaştırmak · Üstte geriye yaslanmak
- **Ek not:** Hafif yükle başla; sırt düz kalmıyorsa yükü azalt. Bel ağrısı olanlar önce dambıllı versiyonu yapsın.
- **Kolayı → zoru:** Dumbbell Romanian Deadlift → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: denenen kurulumlarda hiç gelmedi.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 26. Single-Leg Dumbbell RDL (`dumbbell_single_leg_rdl`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · İleri · Ayakta · Dambıl
- **Çalışan bölge:** arka uyluk, kalça; yardımcı: yan kalça
- **Temel doz:** 6 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir ayağının üzerinde dur, dizin hafif bükük; dambılı karşı elinde tut. 2) Kalçandan öne eğil; serbest bacağın geriye uzanırken dambılı duran bacağına yakın indir. 3) Kalçanı öne getirerek doğrul; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçanı yere paralel tut
- **Nerede hissedilir:** Duran bacağının uyluk arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı yana açmak · Sırtı yuvarlamak
- **Ek not:** Dengen zorlanırsa serbest elinle duvara ya da sandalyeye tutun.
- **Kolayı → zoru:** Single-Leg Romanian Deadlift → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %0, kilo %0, diğer hedefler %5.
- **Durum:** metin onayı verildi · görsel sorunsuz

### C. Baldır, yan kalça ve diz çevresi (8)

#### 27. Parmak ucuna yükselme (`calf_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** baldır
- **Temel doz:** 15 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, dengen için duvara hafifçe tutun. 2) Topuklarını kaldırıp ayak tabanlarının ön kısmında yüksel. 3) Üstte bir saniye bekle, topuklarını yavaşça indir.
- **Kısa ipucu:** Üstte bir saniye bekle
- **Nerede hissedilir:** Baldırlarda çalışma.
- **Dikkat, sık yapılan hatalar:** Topukları hızla düşürmek · Ayak bileğini dışa yatırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Alt Vücut Gücü, Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %78, kilo %66, diğer hedefler %83.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kişi çıplak ayaklı; diğer hareketlerde ayakkabılı.

#### 28. Dambılla parmak ucuna yükselme (`dumbbell_calf_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** baldır
- **Temel doz:** 15 tekrar
- **Nasıl yapılır:** 1) Bir elinde dambıl tut, diğer elinle dengen için duvara hafifçe tutun. 2) Topuklarını kaldırıp ayak tabanlarının ön kısmında yüksel. 3) Yavaşça indir; setin ortasında dambılı diğer eline al.
- **Kısa ipucu:** Topuklarını yavaş indir
- **Nerede hissedilir:** Baldırlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Topukları hızla düşürmek · Ayak bileğini dışa yatırmak
- **Kolayı → zoru:** Parmak ucuna yükselme → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %42, kilo %32, diğer hedefler %43.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 29. Ayakta yana bacak açma (`standing_hip_abduction`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** yan kalça
- **Temel doz:** 12 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dik dur, bir elinle duvara hafifçe tutun. 2) Bir bacağını düz şekilde yana kaldır; ayak ucun öne baksın. 3) Yavaşça indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Gövdeni dik tut
- **Nerede hissedilir:** Kalçanın yan tarafında çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi yana yatırmak · Ayağı dışa çevirmek
- **Kolayı → zoru:** yok → **bu** → Yan yatarak bacak açma
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %6, kilo %7, diğer hedefler %27.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 30. Yan yatarak bacak açma (`side_lying_hip_abduction`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** yan kalça
- **Temel doz:** 12 tekrar (her yan için)
- **Nasıl yapılır:** 1) Yan uzan; başını koluna yasla, alttaki dizini bük, kalçaların üst üste olsun. 2) Üstteki bacağını düz ve gövdenden biraz geride tutarak kaldır. 3) Yavaşça indir; set bitince taraf değiştir.
- **Kısa ipucu:** Topuğunu hafif geride tut
- **Nerede hissedilir:** Kalçanın yan tarafında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geriye devirmek · Bacağı öne kaydırmak
- **Kolayı → zoru:** Ayakta yana bacak açma → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta yana bacak açma
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %25, kilo %36, diğer hedefler %50.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 31. İzometrik kuadriseps egzersizi (`quad_set`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** ön uyluk
- **Temel doz:** 10 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Sandalyede otur; bir bacağını öne uzat, topuğun yerde. 2) Uyluğunun önünü sıkıp dizini düzleştir ve 5 saniye tut. 3) Gevşe ve tekrarla; tekrarların yarısında diğer bacağa geç.
- **Kısa ipucu:** Uyluğunu sık, nefesini tutma
- **Nerede hissedilir:** Uyluğunun önünde sıkışma ve çalışma.
- **Dikkat, sık yapılan hatalar:** Nefesi tutmak · Kalçayı kaldırmak
- **Kolayı → zoru:** yok → **bu** → Oturarak diz açma
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır. (Kamerayla ölçümü güvenilir olmadığı için bilerek kapalı.)
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %3, kilo %3, diğer hedefler %3.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 32. Havlu destekli diz ekstansiyonu (`short_arc_quad`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön uyluk
- **Temel doz:** 12 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Sırtüstü uzan; bir dizinin altına rulo havlu koy, diğer dizin bükük olsun. 2) Topuğunu kaldırıp dizini düzleştir, 2 saniye tut. 3) Yavaşça indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Dizini havluda tut
- **Nerede hissedilir:** Uyluğunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Dizi havludan kaldırmak · Hızlı indirmek
- **Kolayı → zoru:** yok → **bu** → Oturarak diz açma
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak diz açma
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %3, kilo %3, diğer hedefler %4.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 33. Oturarak diz açma (`seated_knee_extension`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** ön uyluk; yardımcı: kalça önü
- **Temel doz:** 12 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Sandalyede dik otur, ayakların yerde. 2) Bir dizini yavaşça düzleştirip ayağını kaldır, 2 saniye tut. 3) Kontrollü şekilde indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Yavaş kaldır, yavaş indir
- **Nerede hissedilir:** Uyluğunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Bacağı savurmak · Geriye yaslanmak
- **Kolayı → zoru:** İzometrik kuadriseps egzersizi → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %2, kilo %2, diğer hedefler %2.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 34. Düz bacak kaldırma (`straight_leg_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön uyluk, kalça önü; yardımcı: karın
- **Temel doz:** 10 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Sırtüstü uzan; bir dizin bükük ve ayağın yerde, diğer bacağın düz. 2) Düz bacağının uyluğunu sık, bacağını diğer dizinin hizasına kadar kaldır. 3) Yavaşça indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Dizini düz tut
- **Nerede hissedilir:** Uyluğunun ve kalçanın önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dizi bükmek
- **Kolayı → zoru:** İzometrik kuadriseps egzersizi → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak diz açma
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %4, kilo %6, diğer hedefler %6.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### D. İtme: göğüs, omuz, dips (11)

#### 35. Chair Dip (`chair_dip`)

- **Künye:** Kuvvet, baş üstü itme / dips · Orta · Oturarak · Sandalye
- **Çalışan bölge:** kolun arkası (triceps); yardımcı: göğüs, ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Tekerleksiz, sağlam bir sandalyeyi duvara daya; kenarına otur, ellerini kalçanın yanına koy. 2) Kalçanı sandalyenin önüne kaydır; dirseklerin en çok 90 dereceye gelene kadar in. 3) Ellerinle iterek kalk, sırtın sandalyeye yakın kalsın.
- **Kısa ipucu:** Omuzlarını kulaklarından uzak tut
- **Nerede hissedilir:** Kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Çok derine inmek · Omuzları kulaklara kaldırmak
- **Ek not:** Omzun önünde batma ya da sıkışma hissedersen daha az in veya duvar şınavına geç; derin dips omuz önünü zorlayabilir.
- **Kolayı → zoru:** Duvar şınavı → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Fazla derine inme.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç. Kişisel plan: ana bölümde kas %13, kilo %6, diğer hedefler %2.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 36. Duvar şınavı (`wall_push_up`)

- **Künye:** Kuvvet, yatay itme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Duvara kol boyu uzaklıkta dur, ellerini omuz hizasında ve omuz genişliğinde duvara koy. 2) Dirseklerini bükerek göğsünü duvara yaklaştır. 3) Duvarı iterek başlangıca dön.
- **Kısa ipucu:** Vücudunu düz tut
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geride bırakmak
- **Kolayı → zoru:** yok → **bu** → Sandalyede şınav
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Güçlenmeye Başla, Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %34, kilo %34, diğer hedefler %34.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 37. Sandalyede şınav (`incline_push_up`)

- **Künye:** Kuvvet, yatay itme · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya, ellerini oturma yerinin kenarına omuz genişliğinde koy. 2) Ayaklarını geriye al; vücudun düz kalırken göğsünü sandalyeye doğru indir. 3) Sandalyeyi iterek başlangıca dön.
- **Kısa ipucu:** Vücudunu düz tut
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri tam yana açmak · Kalçanın çökmesi
- **Kolayı → zoru:** Duvar şınavı → **bu** → Dizler yerde şınav
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Üst Vücut ve Duruş. Kişisel plan: ana bölümde kas %26, kilo %26, diğer hedefler %21.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Sandalye kahverengi; öteki hareketlerde siyah ya da gri.

#### 38. Dizler yerde şınav (`knee_push_up`)

- **Künye:** Kuvvet, yatay itme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dizlerini yere koy, ellerin omuzlarından biraz geniş; dizden başa düz bir çizgi oluştur. 2) Dirseklerini bükerek göğsünü yere doğru indir. 3) Yeri iterek kollarını düzle, gövden düz kalsın.
- **Kısa ipucu:** Kalçanı düz çizgide tut
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geride bırakmak · Başı öne uzatmak
- **Kolayı → zoru:** Sandalyede şınav → **bu** → Şınav
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede şınav
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %39, kilo %59, diğer hedefler %44.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 39. Şınav (`push_up`)

- **Künye:** Kuvvet, yatay itme · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuzlarından biraz geniş, vücudun düz. 2) Dirseklerini bükerek göğsün yere yaklaşana kadar in. 3) Yeri iterek vücudunu tek parça hâlinde kaldır.
- **Kısa ipucu:** Karnını sık, vücudunu düz tut
- **Nerede hissedilir:** Göğsünde, kolunun arkasında ve karnında çalışma.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi · Dirsekleri tam yana açmak
- **Ek not:** Belin çöküyorsa bir kolay seviyeye geç; düz vücutla yapılan az tekrar daha değerlidir.
- **Kolayı → zoru:** Dizler yerde şınav → **bu** → Ayaklar yüksekte şınav
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede şınav
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç. Kişisel plan: ana bölümde kas %54, kilo %55, diğer hedefler %56.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 40. Dumbbell Floor Press (`dumbbell_floor_press`)

- **Künye:** Kuvvet, yatay itme · Orta · Yerde · Dambıl (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; dambıllar göğüs hizasında, dirseklerin yerde ve gövdenden yaklaşık 45 derece açık. 2) Dambılları göğsünün üzerine doğru it. 3) Dirseklerin yere hafifçe değene kadar yavaşça indir.
- **Kısa ipucu:** Bileklerini düz tut
- **Nerede hissedilir:** Göğsünde, omzunun önünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri yere çarpmak · Dirsekleri tam yana açmak
- **Kolayı → zoru:** Dizler yerde şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %19, kilo %19, diğer hedefler %18.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 41. Barbell Floor Press (`barbell_floor_press`)

- **Künye:** Kuvvet, yatay itme · Orta · Yerde · Halter (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Yerde otur, barı kalçana doğru yuvarla; sırtüstü uzanıp barı göğsünün üzerine taşı, dizlerin bükük. 2) Kolların düzken barı yavaşça indir; dirseklerin yere hafifçe değince dur. 3) Barı yukarı it.
- **Kısa ipucu:** Bileklerini düz tut
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri yere çarpmak · Barı boyna doğru indirmek
- **Ek not:** Yüklü barı tek başına başlangıç pozisyonuna almak ve set sonunda bırakmak deneyim ister. Bu yüzden otomatik seanslara eklenmez; deneyimliysen kendi seansına ekleyebilirsin.
- **Kolayı → zoru:** Dumbbell Floor Press → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: bilerek hiç seçilmez; kişi kendisi ekler.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 42. Ayaklar yüksekte şınav (`decline_push_up`)

- **Künye:** Kuvvet, yatay itme · İleri · Yerde · Sandalye (mat önerilir)
- **Çalışan bölge:** göğüs, ön omuz; yardımcı: kolun arkası (triceps)
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya; ellerini yere, ayaklarını oturma yerine koy. 2) Vücudun düz, dirseklerini bükerek göğsünü yere doğru indir. 3) Yeri iterek başlangıca dön.
- **Kısa ipucu:** Belini düşürme
- **Nerede hissedilir:** Üst göğüste ve omuzda çalışma.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi · Başı aşağı düşürmek
- **Kolayı → zoru:** Şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: ana bölümde kas %25, kilo %27, diğer hedefler %12.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 43. Dumbbell Lateral Raise (`dumbbell_lateral_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** yan omuz
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Her elinde hafif bir dambılla dik dur, dirseklerin hafif bükük. 2) Kollarını yanlara, omuz hizasına kadar kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Omuzlarını kulaklarından uzak tut
- **Nerede hissedilir:** Omuzlarının yan tarafında çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kulağa çekmek · Gövdeyle savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Omuz yükselmesi, Kolun omuz hizasını aşması, Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %43, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 44. Dumbbell Shoulder Press (`dumbbell_shoulder_press`)

- **Künye:** Kuvvet, baş üstü itme / dips · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön omuz; yardımcı: kolun arkası (triceps), yan omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakta dik dur; dambılları omuz hizasında tut, bilekler düz. 2) Karnını sık, dambılları başının üstüne it. 3) Kontrollü şekilde omuz hizasına indir.
- **Kısa ipucu:** Kaburgalarını aşağıda tut
- **Nerede hissedilir:** Omuzlarında ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dambılları öne kaçırmak
- **Kolayı → zoru:** Wall Angel → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %42, kilo %16, diğer hedefler %7.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 45. Pike şınavı (`pike_push_up`)

- **Künye:** Kuvvet, baş üstü itme / dips · İleri · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön omuz; yardımcı: kolun arkası (triceps)
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Yüksek plank pozisyonundan ayaklarını ellerine yaklaştır, kalçanı kaldırıp ters V oluştur. 2) Dirseklerini bükerek başının üstünü ellerinin arasına, yere doğru indir. 3) Yeri iterek kollarını düzle.
- **Kısa ipucu:** Kalçanı yukarıda tut
- **Nerede hissedilir:** Omuzlarında ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı düşürmek · Dirsekleri tam yana açmak
- **Kolayı → zoru:** Şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %13, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### E. Çekme: sırt (11)

#### 46. Superman (`superman`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** bel, kalça; yardımcı: üst sırt
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yüzüstü uzan; kollarını önünde, bacaklarını arkanda düz uzat. 2) Kollarını ve bacaklarını birkaç santimetre yerden kaldır. 3) Bir saniye bekle, kontrollü şekilde indir.
- **Kısa ipucu:** Bakışını yerde tut
- **Nerede hissedilir:** Sırtta ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Başı geriye atmak · Çok yükseğe kalkmaya çalışmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Bird Dog, Yere inmeyeyim → Y-T-W egzersizi
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Sırt ve Kürek Kemiği. Kişisel plan: ana bölümde kas %6, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 47. Resistance Band Row (`band_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Direnç bandı
- **Çalışan bölge:** üst sırt, geniş sırt; yardımcı: kolun önü (biceps), arka omuz
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Bandı göğüs hizasında sağlam bir yere sabitle; geri çekil, uçlarını kolların önde tut. 2) Dirseklerini gövdenin yanından geriye çek, kürek kemiklerini yaklaştır. 3) Kollarını yavaşça öne uzat.
- **Kısa ipucu:** Kürek kemiklerini yaklaştır
- **Nerede hissedilir:** Sırtının ortasında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak · Geriye yaslanmak
- **Kolayı → zoru:** yok → **bu** → Dambılla çekiş
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Sırt ve Kürek Kemiği. Kişisel plan: ana bölümde kas %11, kilo %11, diğer hedefler %17.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 48. Destekli tek kol dambıl row (`supported_dumbbell_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Dambıl + Sandalye
- **Çalışan bölge:** geniş sırt, üst sırt; yardımcı: kolun önü (biceps), arka omuz
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir elini sağlam bir sandalyeye koy; sırtın düz kalırken kalçandan öne eğil, dambıl diğer elinde. 2) Dirseğini geriye götürerek dambılı kalçana doğru çek. 3) Yavaşça indir; set bitince diğer kola geç.
- **Kısa ipucu:** Dirseğini kalçana çek
- **Nerede hissedilir:** Sırtında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi döndürmek · Omzu kulağa çekmek
- **Kolayı → zoru:** yok → **bu** → Dambılla çekiş
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %29, kilo %29, diğer hedefler %22.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 49. Dambılla çekiş (`dumbbell_row`)

- **Künye:** Kuvvet, yatay çekme · Orta · Ayakta · Dambıl
- **Çalışan bölge:** geniş sırt, üst sırt; yardımcı: kolun önü (biceps), arka omuz
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir elini sağlam bir desteğe koy, sırtın düz kalırken kalçandan öne eğil; dambıl diğer elinde. 2) Dirseğini gövdene yakın tutarak dambılı kalçana doğru çek. 3) Kolunu yavaşça uzat; set bitince taraf değiştir.
- **Kısa ipucu:** Dirseğini kalçana çek
- **Nerede hissedilir:** Sırtında, omzunun arkasında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi döndürmek · Omzu kulağa çekmek
- **Kolayı → zoru:** Resistance Band Row → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin dikleşmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %53, kilo %50, diğer hedefler %39.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Diz ve el sehpa üzerinde; uygulamada sehpa ekipmanı yok, metinde el destekte ve ayaklar yerde.

#### 50. Oturarak havlu çekişi (`seated_towel_row`)

- **Künye:** Kuvvet, yatay çekme · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** üst sırt, geniş sırt; yardımcı: kolun önü (biceps)
- **Temel doz:** 6 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Yerde bacakların önde otur; dizlerin hafif bükük olabilir. Havluyu ayak tabanlarından geçirip uçlarını tut. 2) Sırtın dik, dirseklerini geriye çekerken ayaklarınla havluyu it. 3) 5 saniye nefes alarak tut, sonra gevşet.
- **Kısa ipucu:** Sırtını dik tut
- **Nerede hissedilir:** Sırtında, kürek kemiklerinin arasında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Omuzları kaldırmak
- **Kolayı → zoru:** Havluyla izometrik çekiş → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Havluyla izometrik çekiş
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %31, kilo %19, diğer hedefler %30.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 51. Barbell Bent-Over Row (`barbell_row`)

- **Künye:** Kuvvet, yatay çekme · İleri · Ayakta · Halter
- **Çalışan bölge:** geniş sırt, üst sırt; yardımcı: kolun önü (biceps), bel
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Barı yerden Deadlift ile kaldır; dizlerini hafifçe bük, kalçandan yaklaşık 45 derece öne eğil. 2) Gövdeni sabit tutarak barı göbeğine doğru çek, kürek kemiklerini yaklaştır. 3) Kontrollü şekilde indir.
- **Kısa ipucu:** Gövdeni sabit tut
- **Nerede hissedilir:** Sırtında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak · Sırtı yuvarlamak
- **Kolayı → zoru:** Dambılla çekiş → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Resistance Band Row
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin dikleşmesi.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: ana bölümde kas %3, kilo %3, diğer hedefler %7.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 52. Band Pull-Apart (`band_pull_apart`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Direnç bandı
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur; bandı omuz hizasında, kolların önde ve omuz genişliğinde tut. 2) Kollarını düz tutarak bandı yanlara aç, kürek kemiklerini yaklaştır. 3) Kollarını yavaşça öne getir.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Kürek kemiklerinin arasında ve omuzlarının arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak · Beli öne itmek
- **Kolayı → zoru:** Kürek kemiklerini birbirine yaklaştırma → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Dik ve Rahat. Kişisel plan: ana bölümde kas %14, kilo %18, diğer hedefler %22.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 53. Havluyla izometrik çekiş (`towel_pull_apart`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Dik dur; bir havluyu göğüs hizasında, kolların önde ve omuz genişliğinde gergin tut. 2) Havluyu yanlara doğru çek, kürek kemiklerini yaklaştır; havlu gergin kalsın. 3) 5 saniye nefes alarak tut, sonra gevşet.
- **Kısa ipucu:** Havluyu yanlara çek
- **Nerede hissedilir:** Kürek kemiklerinin arasında ve omuzların arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kulaklara çekmek · Nefesi tutmak
- **Ek not:** Ekipmansız bir başlangıç hareketi: havlu uzamaz, kasların sabit bir çekişe karşı çalışır.
- **Kolayı → zoru:** yok → **bu** → Oturarak havlu çekişi
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %24, kilo %26, diğer hedefler %23.
- **Durum:** metin onayı verildi · görsel orta öncelikli sorun: Havlu direnç bandı gibi uzamış; havlu uzamaz.

#### 54. Yüzüstü dirsek çekişi (`prone_elbow_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** üst sırt, arka omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yüzüstü yat, alnını bir havlunun üstüne koy; dirsekler bükük, eller omuz hizasında yerde. 2) Dirseklerini yerden kaldırıp geriye, kaburgalarına doğru çek. 3) Bir saniye tut, yavaşça indir.
- **Kısa ipucu:** Boynunu rahat, bakışını yerde tut
- **Nerede hissedilir:** Sırtının üst kısmında, kürek kemiklerinin çevresinde çalışma.
- **Dikkat, sık yapılan hatalar:** Başı kaldırmak · Beli kavislendirmek
- **Kolayı → zoru:** Havluyla izometrik çekiş → **bu** → Y-T-W egzersizi
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Havluyla izometrik çekiş
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %39, kilo %37, diğer hedefler %33.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İkinci karede kollar başın üstünde uzanıyor; dirseklerin geriye çekildiği kare yok.

#### 55. Y-T-W egzersizi (`ytw_raise`)

- **Künye:** Kuvvet, yatay çekme · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 6 tekrar
- **Nasıl yapılır:** 1) Dizlerini hafifçe bük, sırtın düz kalırken kalçandan öne eğil; kolların aşağıda. 2) Başparmakların yukarı bakarken kollarını Y şeklinde kaldır ve indir; ardından yanlara açarak T yap. 3) Dirseklerini büküp geriye çekerek W yap; her harfte kürek kemiklerini yaklaştır.
- **Kısa ipucu:** Omuzlarını kulaklarından uzak tut
- **Nerede hissedilir:** Üst sırtta ve arka omuzda çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kulağa çekmek · Kolları savurmak
- **Kolayı → zoru:** Kürek kemiklerini birbirine yaklaştırma → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Sırt ve Kürek Kemiği. Kişisel plan: ana bölümde kas %65, kilo %63, diğer hedefler %64.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 56. Dumbbell Reverse Fly (`dumbbell_reverse_fly`)

- **Künye:** Kuvvet, yatay çekme · Orta · Ayakta · Dambıl
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Hafif dambıllarla dizlerini biraz bük, sırtın düz kalırken kalçandan öne eğil; kolların aşağıda. 2) Dirseklerin hafif bükük, kollarını yanlara aç ve kürek kemiklerini yaklaştır. 3) Yavaşça indir.
- **Kısa ipucu:** Boynunu sırtınla aynı çizgide tut
- **Nerede hissedilir:** Sırtının üst kısmında ve omzunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Başı kaldırmak · Ağırlığı savurmak
- **Ek not:** Sırtının üst kısmını ve omuzlarının arkasını çalıştırır; hafif ağırlık yeterlidir.
- **Kolayı → zoru:** Band Pull-Apart → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %10, kilo %18, diğer hedefler %11.
- **Durum:** metin onayı verildi · görsel sorunsuz

### F. Kollar (7)

#### 57. Triceps Kickback (`dumbbell_kickback`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** kolun arkası (triceps)
- **Temel doz:** 12 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dizlerini hafifçe bük, sırtın düz kalırken kalçandan öne eğil; dambıl bir elinde, dirseğin gövdenin yanında bükük. 2) Üst kolunu sabit tutarak dirseğini geriye doğru düzleştir. 3) Yavaşça geri bük; set bitince diğer kola geç.
- **Kısa ipucu:** Üst kolunu sabit tut
- **Nerede hissedilir:** Kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kolu savurmak · Sırtı yuvarlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %19, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Üst kol tam yatay değil; hareket yine anlaşılıyor.

#### 58. Lying Dumbbell Triceps Extension (`dumbbell_lying_triceps_extension`)

- **Künye:** Kuvvet, tek eklem · Orta · Yerde · Dambıl (mat önerilir)
- **Çalışan bölge:** kolun arkası (triceps)
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; dambılları kolların düz, göğsünün üzerinde tut. 2) Üst kollarını sabit tutarak dirseklerini bük, dambılları başının iki yanına doğru indir. 3) Kollarını yeniden düzle.
- **Kısa ipucu:** Üst kollarını sabit tut
- **Nerede hissedilir:** Kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri yana açmak · Hızlı indirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %9, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 59. Dumbbell Biceps Curl (`dumbbell_biceps_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** kolun önü (biceps); yardımcı: önkol
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur; her elinde bir dambıl, avuçların öne, dirseklerin gövdenin yanında. 2) Dirseklerini sabit tutarak dambılları omuzlarına doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak · Dirsekleri öne kaçırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Dirseğin öne kayması, Gövdenin savrulması.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %21, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 60. Hammer Curl (`hammer_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** kolun önü (biceps), önkol
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur; dambılları avuçların birbirine bakacak şekilde, kolların yanında tut. 2) Dirseklerini sabit tutarak dambılları omuzlarına doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde ve önkolunda çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %22, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 61. Concentration Curl (`concentration_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Oturarak · Dambıl + Sandalye
- **Çalışan bölge:** kolun önü (biceps)
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Sandalyede bacakların açık otur; dambılı bir elinle tut, dirseğini aynı taraftaki uyluğunun iç yüzüne daya. 2) Dirseğini sabit tutarak dambılı omzuna doğru kaldır. 3) Yavaşça indir; set bitince diğer kola geç.
- **Kısa ipucu:** Dirseğini uyluğuna dayalı tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Omzu kaldırmak · Hızlı indirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %21, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 62. Resistance Band Biceps Curl (`band_biceps_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Direnç bandı
- **Çalışan bölge:** kolun önü (biceps); yardımcı: önkol
- **Temel doz:** 15 tekrar
- **Nasıl yapılır:** 1) Bandın ortasına bas, uçlarını avuçlar öne bakacak şekilde tut. 2) Dirsekleri sabit tutarak ellerini omzuna doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %13, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 63. Barbell Biceps Curl (`barbell_curl`)

- **Künye:** Kuvvet, tek eklem · Orta · Ayakta · Halter
- **Çalışan bölge:** kolun önü (biceps); yardımcı: önkol
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dik dur; barı omuz genişliğinde, avuçların öne bakacak şekilde tut. 2) Dirseklerini sabit tutarak barı omuzlarına doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak · Beli kavislendirmek
- **Kolayı → zoru:** Dumbbell Biceps Curl → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Dirseğin öne kayması, Gövdenin savrulması.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: ana bölümde kas %8, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı verildi · görsel sorunsuz

### G. Karın ve gövde (14)

#### 64. Bird Dog (`bird_dog`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, bel; yardımcı: kalça
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Ellerin omuzlarının, dizlerin kalçanın altında olacak şekilde dört ayak pozisyonu al. 2) Bir kolunu öne, karşı bacağını geriye uzat; gövden kıpırdamasın. 3) İki saniye bekle, yavaşça dön ve taraf değiştir.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Sırtında, karnında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın yana açılması · Beli çukurlaştırmak
- **Ek not:** Hareket küçük olabilir; amaç gövdenin sabit kalması.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta kalça ekstansiyonu, Dizlerime nazik → Dead Bug
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Sırt ve Kürek Kemiği, Core ve Pelvis Kontrolü. Kişisel plan: ana bölümde kas %64, kilo %81, diğer hedefler %62.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 65. Destekli Standing Bird Dog (`standing_bird_dog`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** karın, kalça; yardımcı: yan kalça
- **Temel doz:** 6 tekrar (her yan için), sağ-sol sırayla, bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Dik dur, gerekirse bir elinle duvara ya da sandalyeye tutun. 2) Bir kolunu öne, karşı bacağını geriye uzat; gövden kıpırdamasın. 3) İki saniye bekle, başlangıca dön ve taraf değiştir.
- **Kısa ipucu:** Gövdeni sabit tut
- **Nerede hissedilir:** Karnında, sırtında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Kalçayı yana döndürmek
- **Kolayı → zoru:** yok → **bu** → Bird Dog
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %65, kilo %69, diğer hedefler %60.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: Uzanan kol ve bacak aynı tarafta görünüyor, gövde fazla öne eğik.

#### 66. Dead Bug (`dead_bug`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın; yardımcı: kalça önü
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Sırtüstü uzan; kolların tavana doğru, dizlerin kalçanın üstünde 90 derece bükük. 2) Belini yerde tutarak bir kolunu başının arkasına, karşı bacağını ileriye doğru yavaşça uzat. 3) Başlangıca dön, diğer kol ve bacakla tekrarla.
- **Kısa ipucu:** Belini yerde tut
- **Nerede hissedilir:** Karnında kontrollü çalışma.
- **Dikkat, sık yapılan hatalar:** Belin yerden kalkması · Nefesi tutmak
- **Ek not:** Belin kalkıyorsa bacağını daha az uzat; burada önemli olan kontroldür.
- **Kolayı → zoru:** yok → **bu** → Bicycle Crunch
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Standing Side Crunch
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dambılla Güç, Halterle Temel Güç, Üst Vücut ve Duruş, Core ve Pelvis Kontrolü. Kişisel plan: ana bölümde kas %92, kilo %94, diğer hedefler %81.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: Uzanan kol ve bacak aynı tarafta. Doğrusu çapraz kol ve bacaktır. dead_bug_b.webp doğru, referans olarak kullanılabilir.

#### 67. Sırtüstü bacak kaldırma (`leg_raise`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, kalça önü
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, ellerin iki yanında; belini hafifçe yere yaklaştır. 2) Bacaklarını birlikte yukarı kaldır; zor geliyorsa dizlerini bük. 3) Belin yerde kaldığı sürece yavaşça indir.
- **Kısa ipucu:** Belini yerde tut
- **Nerede hissedilir:** Karnında ve kalçanın önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Bacakları hızla bırakmak
- **Ek not:** Bacaklar düzken hareket belirgin biçimde zorlaşır. Dizlerini bükerek başlamak doğru bir seçenektir.
- **Kolayı → zoru:** Dead Bug → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Dead Bug
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %29, kilo %30, diğer hedefler %24.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 68. Pallof Press (`pallof_press`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Orta · Ayakta · Direnç bandı
- **Çalışan bölge:** yan karın, karın
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bandı göğüs hizasında yan tarafına sabitle; bant gergin olacak kadar uzaklaş ve iki elinle göğsünde tut. 2) Bandı düz öne it; gövdenin ve kalçanın banda doğru dönmesine izin verme. 3) Ellerini göğsüne geri çek; set bitince taraf değiştir.
- **Kısa ipucu:** Dönmeye karşı dur
- **Nerede hissedilir:** Karnında, özellikle yanlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı döndürmek
- **Kolayı → zoru:** Dead Bug → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %9, kilo %10, diğer hedefler %11.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 69. Sandalyede Plank (`incline_plank`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** karın; yardımcı: ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya; önkollarını ya da ellerini oturma yerine koy. 2) Ayaklarını geriye al; vücudun başından topuğuna düz bir çizgi olsun. 3) Karnını sık, normal nefes alarak bekle.
- **Kısa ipucu:** Karnını sık, nefesini tutma
- **Nerede hissedilir:** Karnında ve omuzlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı yukarı kaldırmak · Belin çökmesi
- **Kolayı → zoru:** yok → **bu** → Plank
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Güçlenmeye Başla. Kişisel plan: ana bölümde kas %32, kilo %37, diğer hedefler %25.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 70. Duvarda Plank (`wall_plank`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Başlangıç · Duvarda · Duvar
- **Çalışan bölge:** karın; yardımcı: ön omuz
- **Temel doz:** 20 sn
- **Nasıl yapılır:** 1) Duvara bir adım uzakta dur; önkollarını duvara yasla, dirseklerin omuz hizasında. 2) Ayaklarını biraz geriye al; vücudun başından topuğuna düz bir çizgi olsun. 3) Karnını hafifçe sık, normal nefes alarak bekle; bitince duvara doğru adım at.
- **Kısa ipucu:** Kalçanı düz çizgide tut
- **Nerede hissedilir:** Karnında ve omuzlarında hafif çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geriye çıkarmak · Belin çökmesi
- **Ek not:** Yere inmeden plank çalışmanın en kolay yoludur; plank basamaklarının ilkidir.
- **Kolayı → zoru:** yok → **bu** → Sandalyede Plank
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Vücut hattının bozulması.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %50, kilo %55, diğer hedefler %48.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: İlk karede eller duvarda, ikincide kişi yalnızca ayakta duruyor. Metin önkol ister.

#### 71. Plank (`plank`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın; yardımcı: ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Önkollarını yere koy, dirseklerin omuzlarının altında olsun. 2) Bacaklarını geriye uzat, dizlerini yerden kaldır; vücudun başından topuğuna düz bir çizgi olsun. 3) Karnını ve kalçanı sık, normal nefes alarak bekle.
- **Kısa ipucu:** Kalçanı sık, belini düşürme
- **Nerede hissedilir:** Karnında, kalçanda ve omuzlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi · Nefesi tutmak
- **Ek not:** Süreden önce duruş gelir: belin çökmeye başladığında seti bitir.
- **Kolayı → zoru:** Sandalyede Plank → **bu** → Shoulder Tap
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede Plank
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç, Kondisyon 2. Kişisel plan: ana bölümde kas %34, kilo %34, diğer hedefler %35.
- **Durum:** metin onayı bekliyor · görsel kritik öncelikli sorun: İkinci karede dizler yerde: iki ayrı varyasyon karışmış.

#### 72. Shoulder Tap (`shoulder_tap`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, yan karın; yardımcı: ön omuz
- **Temel doz:** 10 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ayaklarını biraz aç. 2) Bir elini kaldırıp karşı omzuna dokun. 3) Elini yere koy, diğer elinle tekrarla.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Karnında ve omuzlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın sallanması
- **Kolayı → zoru:** Sandalyede Plank → **bu** → Plank to Push-Up
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç. Kişisel plan: ana bölümde kas %28, kilo %29, diğer hedefler %25.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 73. Plank to Push-Up (`plank_to_push_up`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · İleri · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, kolun arkası (triceps); yardımcı: göğüs, ön omuz
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Önkol plankında başla; dirseklerin omuzlarının altında. 2) Önce bir elini, sonra diğerini omzunun altına koyup kollarını düzle. 3) Aynı sırayla önkollarına in; her tekrarda başlayan kolu değiştir.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Kolunun arkasında, omuzlarında ve karnında yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın sallanması · Belin çökmesi
- **Kolayı → zoru:** Shoulder Tap → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %2, kilo %11, diğer hedefler %6.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 74. Oturarak yürüyüş (`seated_march`)

- **Künye:** Fonksiyonel, gövde (karın bükme) · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** kalça önü; yardımcı: karın
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sandalyede dik otur, sırtını dayama; ayakların yerde. 2) Bir dizini kaldır, ayağını kontrollü şekilde indir. 3) Bacaklarını sırayla değiştir, kollarını yürür gibi salla.
- **Kısa ipucu:** Sırtını dik tut
- **Nerede hissedilir:** Kalçanın önünde ve karnında çalışma.
- **Dikkat, sık yapılan hatalar:** Arkaya yaslanmak · Ayağı yere vurmak
- **Kolayı → zoru:** yok → **bu** → Yerinde yürüyüş
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Kondisyon Temeli, Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %23, kilo %29, diğer hedefler %21.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 75. Diz destekli Side Plank (`side_plank`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** yan karın; yardımcı: yan kalça, karın
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Yan uzan; dirseğin omzunun altında, dizlerin bükük ve üst üste. 2) Kalçanı yerden kaldır; dizlerinden başına düz bir çizgi oluştur ve nefes alarak bekle. 3) Süre bitince yavaşça in, taraf değiştir. Kolay gelirse bacaklarını uzatıp ayaklarından destek al.
- **Kısa ipucu:** Kalçanı yukarıda tut
- **Nerede hissedilir:** Yere yakın taraftaki yan karnında ve omzunda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın düşmesi · Gövdenin öne dönmesi
- **Kolayı → zoru:** Sandalyede Plank → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Pallof Press
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Halterle Temel Güç, Core ve Pelvis Kontrolü, Sağlam Adımlar. Kişisel plan: ana bölümde kas %92, kilo %94, diğer hedefler %78.
- **Durum:** metin onayı bekliyor · görsel kritik öncelikli sorun: İlk karede bacaklar düz, ikincide dizler bükük ve kalça yerde. Metin bükük dizle başlar.

#### 76. Standing Side Crunch (`standing_side_crunch`)

- **Künye:** Kuvvet, gövde (karın bükme) · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** yan karın; yardımcı: karın
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dik dur, ağırlığını bir ayağına ver; parmak uçların başının yanında. 2) Diğer dizini yana kaldırırken aynı taraftaki dirseğini ona yaklaştır. 3) Ayağını indir, yeniden dikleş; set bitince taraf değiştir.
- **Kısa ipucu:** Dirseğini dizine yaklaştır
- **Nerede hissedilir:** Yan karnında çalışma.
- **Dikkat, sık yapılan hatalar:** Öne eğilmek
- **Kolayı → zoru:** yok → **bu** → Bicycle Crunch
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo. Kişisel plan: ana bölümde kas %9, kilo %31, diğer hedefler %30.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Bir el belde, diz öne kalkıyor; metin iki eli başın yanında, dizi yanda ister.

#### 77. Bicycle Crunch (`bicycle_crunch`)

- **Künye:** Kuvvet, gövde (karın bükme) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, yan karın; yardımcı: kalça önü
- **Temel doz:** 10 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Sırtüstü uzan; parmak uçların kulaklarının yanında, dizlerin kalçanın üstünde. 2) Kürek kemiklerini kaldır; gövdeni bir dizine doğru döndürürken diğer bacağını uzat. 3) Kontrollü şekilde diğer tarafa geç.
- **Kısa ipucu:** Başını ellerinle çekme
- **Nerede hissedilir:** Karnının önünde ve yanlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Boynu çekmek · Hızla sallanmak
- **Kolayı → zoru:** Dead Bug → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Dead Bug
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç. Kişisel plan: ana bölümde kas %7, kilo %24, diğer hedefler %20.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

### H. Taşıma ve gündelik (3)

#### 78. Farmer's March (`farmer_carry_march`)

- **Künye:** Fonksiyonel, taşıma / gündelik · Orta · Ayakta · Dambıl
- **Çalışan bölge:** önkol, karın; yardımcı: üst sırt, yan kalça
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Her elinde bir dambılla dik dur, kolların yanında. 2) Omuzların aşağıda, dizlerini sırayla kaldırarak yerinde yavaşça yürü. 3) Gövdeni sabit tut; süre bitince dambılları kontrollü şekilde bırak.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Ellerinde, omuzlarında ve gövdende çalışma.
- **Dikkat, sık yapılan hatalar:** Yana yatmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %2, kilo %0, diğer hedefler %0.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 79. Dumbbell Suitcase Carry (`dumbbell_suitcase_carry`)

- **Künye:** Fonksiyonel, taşıma / gündelik · Orta · Ayakta · Dambıl
- **Çalışan bölge:** yan karın, önkol; yardımcı: yan kalça
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir elinde dambılla dik dur, omuzların aynı hizada. 2) Gövdeni eğmeden yavaşça yürü ya da yerinde adımla. 3) Süre bitince dambılı diğer eline al.
- **Kısa ipucu:** Yana eğilme, dik kal
- **Nerede hissedilir:** Gövdenin yanlarında, elinde ve omzunda çalışma.
- **Dikkat, sık yapılan hatalar:** Ağırlığa doğru eğilmek · Omzu düşürmek
- **Kolayı → zoru:** Farmer's March → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: ana bölümde kas %11, kilo %16, diğer hedefler %8.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 80. Yerden kalkma (`floor_to_stand`)

- **Künye:** Fonksiyonel, taşıma / gündelik · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: karın
- **Temel doz:** 3 tekrar
- **Nasıl yapılır:** 1) Yerde otur; ellerinle destek alıp dizlerinin üzerine geç. 2) Bir ayağını öne koy, ellerini öndeki uyluğuna yerleştir. 3) Ön ayağınla yeri iterek kalk; aynı yoldan kontrollü şekilde yere dön.
- **Kısa ipucu:** Her adımda dengeni bul
- **Nerede hissedilir:** Bacaklarında ve gövdende çalışma.
- **Dikkat, sık yapılan hatalar:** Acele etmek · Destek almaktan kaçınmak
- **Kolayı → zoru:** Sandalyeden kalkma → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %10, kilo %13, diğer hedefler %4.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### I. Kardiyo (17)

#### 81. Gölge boksu (`shadow_boxing`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön omuz, yan karın; yardımcı: karın
- **Temel doz:** 40 sn
- **Nasıl yapılır:** 1) Bir ayağın önde dur; dizlerin hafif bükük, ellerin çene hizasında. 2) Yumruğunu öne uzatırken gövdeni hafifçe o yöne döndür. 3) Elini çenene geri çek, diğer kolunla devam et.
- **Kısa ipucu:** Omuzlarını gevşek tut
- **Nerede hissedilir:** Omuzlarda ve karında ısınma.
- **Dikkat, sık yapılan hatalar:** Dirseği sertçe kilitlemek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo. Kişisel plan: ana bölümde kas %62, kilo %100, diğer hedefler %37; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 82. Step-Back Burpee (`step_back_burpee`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, göğüs; yardımcı: karın, kalça
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Ayakta başla, çömelip ellerini omuz genişliğinde yere koy. 2) Ayaklarını tek tek geriye alıp yüksek plank pozisyonuna geç. 3) Ayaklarını tek tek öne getir ve ayağa kalk.
- **Kısa ipucu:** Plankta vücudunu düz tut
- **Nerede hissedilir:** Tüm vücutta çalışma.
- **Dikkat, sık yapılan hatalar:** Plankta belin çökmesi
- **Kolayı → zoru:** yok → **bu** → Burpee
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %18, kilo %44, diğer hedefler %26.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Ayakta karesi solda, diğer kareler sağda; kişi yatayda yer değiştiriyor. Bir karede kıyafet farklı.

#### 83. Burpee (`burpee`)

- **Künye:** Kardiyo, kardiyo · İleri · Yerde · Ekipman yok (mat önerilir) · zıplamalı
- **Çalışan bölge:** ön uyluk, göğüs; yardımcı: karın, kalça, baldır
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Ayakta başla, çömelip ellerini omuz genişliğinde yere koy. 2) Ayaklarını birlikte geriye sıçratıp yüksek plank pozisyonuna geç. 3) Ayaklarını öne sıçrat, doğrul ve hafifçe zıpla; yumuşakça in.
- **Kısa ipucu:** Plankta vücudunu düz tut
- **Nerede hissedilir:** Yoğun tüm vücut çalışması.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi
- **Kolayı → zoru:** Step-Back Burpee → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; yerde: “Yere inmeyeyim” diyene gelmez; “Dizlerime nazik” diyene kişisel planda hiç gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %4, kilo %10, diğer hedefler %8.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Ayakta karesi solda, diğer kareler sağda; kişi yatayda yer değiştiriyor. Bir karede kıyafet farklı.

#### 84. Yerinde hızlı adımlar (`fast_feet`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** baldır, ön uyluk
- **Temel doz:** 20 sn
- **Nasıl yapılır:** 1) Dizlerini hafifçe bük, ağırlığını ayak tabanlarının ön kısmına ver. 2) Yerinde küçük ve çok hızlı adımlar at. 3) Gövdeni sabit tut, nefes almaya devam et.
- **Kısa ipucu:** Küçük ve hızlı bas
- **Nerede hissedilir:** Baldırlarında çalışma, nabzında artış.
- **Dikkat, sık yapılan hatalar:** Sert ve ağır basmak · Nefesi tutmak
- **Kolayı → zoru:** Yerinde yürüyüş → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt. Kişisel plan: ana bölümde kas %9, kilo %32, diğer hedefler %20.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 85. Step Jack (`step_jack`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, yan omuz; yardımcı: baldır
- **Temel doz:** 40 sn
- **Nasıl yapılır:** 1) Ayakların bitişik, kolların yanında başla. 2) Bir ayağını yana açarken kollarını başının üstüne kaldır. 3) Ayağını ve kollarını geri topla, diğer tarafla tekrarla.
- **Kısa ipucu:** Ritmini koru
- **Nerede hissedilir:** Omuzlarında ve bacaklarında ısınma.
- **Dikkat, sık yapılan hatalar:** Dizleri içe düşürmek
- **Kolayı → zoru:** yok → **bu** → Jumping Jack
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Kondisyon Temeli. Kişisel plan: ana bölümde kas %49, kilo %56, diğer hedefler %26; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 86. Jumping Jack (`jumping_jack`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** ön uyluk, baldır; yardımcı: yan omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Ayakların bitişik, kolların yanında başla. 2) Zıplayarak ayaklarını yana aç, kollarını başının üstüne kaldır. 3) Tekrar zıplayarak ayaklarını ve kollarını topla.
- **Kısa ipucu:** Yumuşak in
- **Nerede hissedilir:** Nabzının yükseldiğini hissedersin.
- **Dikkat, sık yapılan hatalar:** Topuklarla sert inmek
- **Kolayı → zoru:** Step Jack → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Kondisyon 2. Kişisel plan: ana bölümde kas %35, kilo %82, diğer hedefler %31.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 87. Yerinde yürüyüş (`march_in_place`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça önü, ön uyluk; yardımcı: baldır
- **Temel doz:** 40 sn
- **Nasıl yapılır:** 1) Dik dur, kollarını yanında serbest bırak. 2) Dizlerini sırayla kalça hizasına doğru kaldır. 3) Karşı kolunu öne salla, ayağını yumuşakça yere bas.
- **Kısa ipucu:** Dik dur, rahat nefes al
- **Nerede hissedilir:** Bacaklarında ısınma, nabzında hafif artış.
- **Dikkat, sık yapılan hatalar:** Gövdeyi geriye yatırmak
- **Kolayı → zoru:** yok → **bu** → High Knees
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Alt Vücut Gücü, Kondisyon Temeli, Kondisyon 2. Kişisel plan: ana bölümde kas %44, kilo %70, diğer hedefler %29; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 88. Topukları kalçaya çekme (`butt_kicks`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** arka uyluk; yardımcı: baldır
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur ve yerinde hafifçe koşmaya başla. 2) Topuklarını sırayla kalçana doğru çek; dizlerin aşağıyı göstersin. 3) Ayağını yumuşakça yere bas, kollarını koşar gibi kullan.
- **Kısa ipucu:** Topuğunu kalçana çek
- **Nerede hissedilir:** Uyluğunun arkasında çalışma, nabzında artış.
- **Dikkat, sık yapılan hatalar:** Öne eğilmek · Dizleri öne savurmak
- **Kolayı → zoru:** Yerinde yürüyüş → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %5, kilo %44, diğer hedefler %23.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki karede de aynı bacak kalkık; sırayla yapıldığı anlaşılmıyor.

#### 89. Ayakta diz çekme (`standing_knee_drive`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça önü, karın; yardımcı: ön uyluk
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir ayağını geriye al, kollarını başının üstüne uzat. 2) Arkadaki dizini öne ve yukarı çekerken ellerini dizine doğru indir. 3) Ayağını geriye bırak, kollarını yeniden uzat; süre bitince taraf değiştir.
- **Kısa ipucu:** Karnını sık, dizini çek
- **Nerede hissedilir:** Karında ve kalça önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Belini kamburlaştırmak
- **Kolayı → zoru:** yok → **bu** → High Knees
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo, Kondisyon Temeli. Kişisel plan: ana bölümde kas %40, kilo %63, diğer hedefler %28.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: İki karede de diz yukarıda. Metindeki başlangıç (ayak geride, kollar yukarıda) hiç görünmüyor.

#### 90. High Knees (`high_knees`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** kalça önü, ön uyluk; yardımcı: baldır, karın
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur ve yerinde koşmaya başla. 2) Dizlerini sırayla, hızlı bir tempoyla kalça hizasına doğru kaldır. 3) Ayak tabanının ön kısmına yumuşakça bas, kollarını koşar gibi kullan.
- **Kısa ipucu:** Gövdeni dik tut
- **Nerede hissedilir:** Kalça önünde ve karında çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi geriye atmak
- **Kolayı → zoru:** Ayakta diz çekme → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Kondisyon 2. Kişisel plan: ana bölümde kas %12, kilo %48, diğer hedefler %16.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kıyafet diğer görsellerden farklı.

#### 91. Incline Mountain Climber (`incline_mountain_climber`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** karın, kalça önü; yardımcı: ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya, ellerini oturma yerine koy. 2) Ayaklarını geriye al; vücudun başından topuğuna düz bir çizgi olsun. 3) Dizlerini sırayla göğsüne doğru çek, ayağını geri koy.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Karında ve omuzlarda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı yukarı kaldırmak · Hızlanıp düz çizgiyi bozmak
- **Kolayı → zoru:** yok → **bu** → Mountain Climber
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç. Kişisel plan: ana bölümde kas %31, kilo %51, diğer hedefler %16; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 92. Mountain Climber (`mountain_climber`)

- **Künye:** Kardiyo, kardiyo · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, kalça önü; yardımcı: ön omuz, göğüs
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuzlarının altında, vücudun düz. 2) Bir dizini göğsüne doğru çek. 3) Bacaklarını hızlı bir tempoyla sırayla değiştir, kalçanı omuz hizasında tut.
- **Kısa ipucu:** Omuzların ellerinin üstünde kalsın
- **Nerede hissedilir:** Karnında ve omuzlarında çalışma, nabzında artış.
- **Dikkat, sık yapılan hatalar:** Kalçanın aşağı düşmesi · Kalçayı yukarı kaldırmak
- **Kolayı → zoru:** Incline Mountain Climber → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Kondisyon 2. Kişisel plan: ana bölümde kas %31, kilo %79, diğer hedefler %30.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 93. Plank Jack (`plank_jack`)

- **Künye:** Kardiyo, kardiyo · Orta · Yerde · Ekipman yok (mat önerilir) · zıplamalı
- **Çalışan bölge:** karın; yardımcı: yan kalça, ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuzlarının altında, ayakların bitişik. 2) Zıplayarak ayaklarını yana aç. 3) Zıplayarak ayaklarını birleştir; kalçan aynı yükseklikte kalsın.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Karında ve omuzlarda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın sallanması
- **Kolayı → zoru:** Incline Mountain Climber → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %10, kilo %44, diğer hedefler %19.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki karede de ayaklar açık; bitişik kare yok.

#### 94. Patenci adımı (`skater_step`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça, ön uyluk; yardımcı: yan kalça, baldır
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur, dizlerin hafif bükük. 2) Yana geniş bir adım at, diğer ayağını çaprazdan arkana al. 3) Aynı akışta diğer yana geç; kollarını adımla birlikte salla.
- **Kısa ipucu:** Dizini ayağınla aynı yönde tut
- **Nerede hissedilir:** Kalça yanında ve bacakta çalışma.
- **Dikkat, sık yapılan hatalar:** Dizi içe kırmak
- **Kolayı → zoru:** yok → **bu** → Patenci sıçrayışı
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo, Kondisyon Temeli. Kişisel plan: ana bölümde kas %57, kilo %83, diğer hedefler %32; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 95. Patenci sıçrayışı (`skater_jump`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** kalça, ön uyluk; yardımcı: yan kalça, baldır
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Bir ayağının üzerinde dur; dizini hafifçe bük, kalçandan biraz öne eğil. 2) Yana sıçra ve diğer ayağının üzerine yumuşakça kon. 3) Dengeni kurunca karşı yöne sıçra.
- **Kısa ipucu:** Yumuşak in, dengeni bul
- **Nerede hissedilir:** Kalça ve bacaklarda güçlü çalışma.
- **Dikkat, sık yapılan hatalar:** Dizin içe düşmesi
- **Kolayı → zoru:** Patenci adımı → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene kişisel planda hiç gelmez
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt. Kişisel plan: ana bölümde kas %36, kilo %83, diğer hedefler %26.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki karede de aynı yana iniş var; yan değişmiyor.

#### 96. Jump Squat (`jump_squat`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: baldır
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, kalçanı geriye göndererek squat yap. 2) Ayaklarınla yeri iterek yukarı sıçra. 3) Dizlerini bükerek yumuşakça in, dengeni kurup tekrarla.
- **Kısa ipucu:** Sessiz in
- **Nerede hissedilir:** Uyluk ve kalçada güçlü çalışma.
- **Dikkat, sık yapılan hatalar:** Düz dizle inmek · İnişte dizlerin içe düşmesi
- **Kolayı → zoru:** Squat → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene kişisel planda hiç gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt. Kişisel plan: ana bölümde kas %11, kilo %39, diğer hedefler %20.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 97. Dumbbell Thruster (`dumbbell_thruster`)

- **Künye:** Fonksiyonel, kardiyo · İleri · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, ön omuz; yardımcı: kalça, kolun arkası (triceps)
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dambılları omuz hizasında tut, ayakların kalça ile omuz genişliği arasında. 2) Sırtın düz, topukların yerdeyken squat yap. 3) Kalkarken aynı akışta dambılları başının üstüne it; omuzlarına indirip tekrarla.
- **Kısa ipucu:** Gücü bacaklarından al
- **Nerede hissedilir:** Tüm vücudunda çalışma, nabzında belirgin artış.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirerek itmek · Dizleri içe düşürmek
- **Kolayı → zoru:** Goblet Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; yerine gelen: Dizlerime nazik → Dumbbell Shoulder Press
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %0, kilo %1’den az, diğer hedefler %1’den az.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: _c karesinde dambıllar üst kenara değiyor.

### J. Denge (5)

#### 98. Topuk-burun yürüyüşü (`heel_toe_walk`)

- **Künye:** Denge, denge · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Bir duvarın yanında dur; gerektiğinde parmak uçlarınla dokun. 2) Topuğunu diğer ayağının parmak uçlarına değdirerek düz bir çizgide yürü. 3) On adım sonra yavaşça dön ve tekrarla.
- **Kısa ipucu:** Karşıya bak
- **Nerede hissedilir:** Dengede ve ayak bileğinde çalışma.
- **Dikkat, sık yapılan hatalar:** Aceleyle yürümek
- **Kolayı → zoru:** Tandem duruşu → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç, Sağlam Adımlar. Kişisel plan: ana bölümde kas %0, kilo %3, diğer hedefler %34.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Topuk ile parmak ucu arasında boşluk var.

#### 99. Saat yönlerine uzanma (`clock_reach`)

- **Künye:** Denge, denge · Orta · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça, ön uyluk
- **Temel doz:** 4 tekrar (her yan için)
- **Nasıl yapılır:** 1) Duvarın yanında bir ayağının üzerinde dur, dizini hafifçe bük. 2) Diğer ayağınla sırayla öne, yana ve arkaya uzanıp yere hafifçe dokun. 3) Her dokunuştan sonra ortaya dön. Set bitince taraf değiştir.
- **Kısa ipucu:** Gövdeni dik tut
- **Nerede hissedilir:** Duran bacağının kalçasında ve ayak bileğinde denge çalışması.
- **Dikkat, sık yapılan hatalar:** Gövdeyi eğmek · Uzanan ayağa yük vermek
- **Kolayı → zoru:** Destekli tek ayak dengesi → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Sağlam Adımlar. Kişisel plan: ana bölümde kas %0, kilo %3, diğer hedefler %43.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 100. Single-Leg Romanian Deadlift (`single_leg_rdl`)

- **Künye:** Denge, denge · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** arka uyluk, kalça; yardımcı: yan kalça
- **Temel doz:** 6 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir ayağının üzerinde dur, dizin hafif bükük; gerekirse duvara dokun. 2) Kalçandan öne eğilirken serbest bacağını düz şekilde geriye uzat. 3) Kalçanı sıkarak doğrul; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçanı yere paralel tut
- **Nerede hissedilir:** Duran bacağının uyluk arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Kalçayı yana açmak
- **Kolayı → zoru:** Destekli tek ayak dengesi → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Sağlam Adımlar. Kişisel plan: ana bölümde kas %0, kilo %3, diğer hedefler %13.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 101. Destekli tek ayak dengesi (`single_leg_stand`)

- **Künye:** Denge, denge · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Duvarın ya da sağlam bir sandalyenin yanında dik dur. 2) Bir ayağını birkaç santimetre kaldır; gerektiğinde parmak uçlarınla destek al. 3) Dengeni koruyarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Sabit bir noktaya bak
- **Nerede hissedilir:** Ayak bileğinde ve kalçanda denge çalışması.
- **Dikkat, sık yapılan hatalar:** Desteğe tamamen yüklenmek
- **Ek not:** Destek almak hareketi yanlış yapmak değildir; güvenli çalışmanın parçasıdır.
- **Kolayı → zoru:** yok → **bu** → Single-Leg Romanian Deadlift
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %0, kilo %22, diğer hedefler %52.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 102. Tandem duruşu (`tandem_stance`)

- **Künye:** Denge, denge · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Duvarın yanında dik dur. 2) Bir ayağının topuğunu diğer ayağının parmak uçlarına değecek şekilde öne koy. 3) Dengeni koruyarak bekle; süre bitince ayaklarının yerini değiştir.
- **Kısa ipucu:** Karşıya bak
- **Nerede hissedilir:** Ayak bileklerinde denge çalışması.
- **Dikkat, sık yapılan hatalar:** Aşağı bakmak
- **Kolayı → zoru:** yok → **bu** → Topuk-burun yürüyüşü
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %0, kilo %22, diğer hedefler %53.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### K. Mobilite (19)

#### 103. Ayak bileği çevirme (`ankle_circles`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** ayak bileği
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir sandalyede dik otur, bir ayağını yerden kaldır. 2) Bacağını sabit tutarak ayak bileğinle geniş daireler çiz. 3) Sürenin yarısında yönü, süre bitince ayağını değiştir.
- **Kısa ipucu:** Geniş ve yavaş çevir
- **Nerede hissedilir:** Ayak bileğinde rahat hareket.
- **Dikkat, sık yapılan hatalar:** Bacağı sallamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır. (Kamerayla ölçümü güvenilir olmadığı için bilerek kapalı.)
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç, Sağlam Adımlar. Kişisel plan: ana bölümde kas %8, kilo %13, diğer hedefler %29; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta; metin oturarak anlatıyor.

#### 104. Çeneyi geriye çekme (`chin_tuck`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** boyun
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dik otur, karşıya bak. 2) Başını eğmeden düz bir çizgide geriye kaydır; hafif bir çift çene oluşur. 3) İki saniye bekle, yavaşça bırak.
- **Kısa ipucu:** Başını geriye kaydır
- **Nerede hissedilir:** Boynunun arkasında hafif gerilme, önünde hafif çalışma.
- **Dikkat, sık yapılan hatalar:** Başı aşağı eğmek · Çeneyi yukarı kaldırmak
- **Ek not:** Hareket yalnızca birkaç santimetredir; küçük olması normaldir.
- **Kolayı → zoru:** yok → **bu** → Wall Angel
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır. (Kamerayla ölçümü güvenilir olmadığı için bilerek kapalı.)
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Masa Başı Molası, Boyun ve Omuz Molası. Kişisel plan: ana bölümde kas %9, kilo %12, diğer hedefler %32; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 105. Hip Hinge (`hip_hinge_drill`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça eklemi; yardımcı: arka uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur; ellerin kalçanda, dizlerin hafif bükük. 2) Sırtın düz kalırken kalçanı geriye iterek öne eğil. 3) Uyluğunun arkası gerilince dur, kalçanı öne getirerek doğrul.
- **Kısa ipucu:** Kalçanı geriye it
- **Nerede hissedilir:** Uyluğunun arkasında gerilme.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Dizleri fazla büküp çömelmek
- **Ek not:** Yerden bir şey alırken de kullandığın hareket budur; yavaş ve kontrollü çalış.
- **Kolayı → zoru:** yok → **bu** → Dumbbell Romanian Deadlift
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Halterle Temel Güç, Dik ve Rahat, Core ve Pelvis Kontrolü, Bel ve Kalça Molası. Kişisel plan: ana bölümde kas %5, kilo %17, diğer hedefler %28; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Ellerin yeri metinle tam örtüşmüyor (metin: eller kalçada).

#### 106. Kalça çevirme (`hip_circles`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça eklemi
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dik dur, dengen için bir elinle duvara tutun. 2) Bir dizini kaldır; öne, yana ve arkaya giden geniş daireler çiz. 3) Tekrarların yarısında yönü, set bitince bacağı değiştir.
- **Kısa ipucu:** Gövdeni sabit tut
- **Nerede hissedilir:** Kalça ekleminde rahat hareket.
- **Dikkat, sık yapılan hatalar:** Gövdeyi sallamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Alt Vücut Gücü, Dik ve Rahat, Esnek ve Hareketli, Kalça Açılımı, Kondisyon 2, Sağlam Adımlar, Sabah Açılışı, Bel ve Kalça Molası. Kişisel plan: ana bölümde kas %11, kilo %22, diğer hedefler %37; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel orta öncelikli sorun: Duvar desteği görünmüyor; metin bir elle duvara tutunmayı söylüyor.

#### 107. Boynu yana eğme (`neck_side_bend`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** boyun
- **Temel doz:** 6 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Dik otur ya da dur, omuzların gevşek. 2) Kulağını yavaşça aynı taraftaki omzuna doğru indir. 3) İki saniye bekle, ortaya dön ve diğer tarafa geç.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Boynun yan tarafında hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Omzu kulağa doğru kaldırmak
- **Ek not:** Rahat açıklıkta kal. Zorlamak yerine düzenli yapmak daha iyidir.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer, tutuş süresini sayar. Uyardığı hatalar: Omuz yükselmesi, Omuz yükselmesi, Başın yana dönmesi, Başın yana dönmesi.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Boyun ve Omuz Molası. Kişisel plan: ana bölümde kas %8, kilo %13, diğer hedefler %16.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kişi ayakta. Metin oturarak ya da ayakta yapmaya izin veriyor, yanlış değil.

#### 108. Boyun döndürme (`neck_rotation`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** boyun
- **Temel doz:** 6 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Dik otur ya da dur, omuzlarını gevşet. 2) Başını yavaşça bir yana çevirip omzunun üzerinden bak. 3) Kısa bir an bekle, ortaya dön ve diğer tarafa geç.
- **Kısa ipucu:** Çeneni yere paralel tut
- **Nerede hissedilir:** Boynunda rahat hareket, hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Omuzları da döndürmek · Hızlı çevirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %8, kilo %13, diğer hedefler %13; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kişi ayakta. Metin oturarak ya da ayakta yapmaya izin veriyor, yanlış değil.

#### 109. Pelvik tilt (`pelvic_tilt`)

- **Künye:** Mobilite, mobilite · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** bel omurgası; yardımcı: karın
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan; dizlerin bükük, ayakların yerde. 2) Karnını hafifçe sıkıp belini yere yaklaştır; kalçan yerden kalkmasın. 3) Kısa bir an bekle, yavaşça bırak.
- **Kısa ipucu:** Küçük ve yavaş hareket et
- **Nerede hissedilir:** Karnında hafif çalışma, belinde yumuşak hareket.
- **Dikkat, sık yapılan hatalar:** Kalçayı kaldırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Duvarda pelvik tilt
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır. (Kamerayla ölçümü güvenilir olmadığı için bilerek kapalı.)
- **Nerede geçiyor:** Hazır program: Core ve Pelvis Kontrolü. Kişisel plan: ana bölümde kas %2, kilo %1’den az, diğer hedefler %27; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki kare neredeyse aynı.

#### 110. Duvarda pelvik tilt (`standing_pelvic_tilt`)

- **Künye:** Mobilite, mobilite · Başlangıç · Duvarda · Duvar
- **Çalışan bölge:** bel omurgası; yardımcı: karın
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtını duvara yasla; ayakların bir adım önde, dizlerin hafif bükük. 2) Karnını hafifçe sıkıp belini duvara yaklaştır. 3) Kısa bir an bekle, yavaşça bırak.
- **Kısa ipucu:** Hareketi kalçandan başlat
- **Nerede hissedilir:** Karnında hafif çalışma, belinde yumuşak hareket.
- **Dikkat, sık yapılan hatalar:** Dizleri büküp düzleyerek itmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır. (Kamerayla ölçümü güvenilir olmadığı için bilerek kapalı.)
- **Nerede geçiyor:** Hazır program: Bel ve Kalça Molası. Kişisel plan: ana bölümde kas %5, kilo %6, diğer hedefler %29; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kareler arasında bel hareketi görünmüyor.

#### 111. Kürek kemiklerini birbirine yaklaştırma (`scapular_retraction`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** üst sırt
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur, kolların yanında rahat. 2) Kürek kemiklerini birbirine doğru yaklaştır. 3) İki saniye bekle, yavaşça bırak.
- **Kısa ipucu:** Omuzlarını kaldırma
- **Nerede hissedilir:** Kürek kemiklerinin arasında çalışma.
- **Dikkat, sık yapılan hatalar:** Göğsü öne itip beli kavislendirmek
- **Kolayı → zoru:** yok → **bu** → Band Pull-Apart
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dik ve Rahat, Boyun ve Omuz Molası. Kişisel plan: ana bölümde kas %1, kilo %17, diğer hedefler %34; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki kare neredeyse aynı; önden kürek kemiği hareketi seçilmiyor.

#### 112. Wall Angel (`wall_angel`)

- **Künye:** Mobilite, mobilite · Başlangıç · Duvarda · Duvar
- **Çalışan bölge:** üst sırt; yardımcı: üst sırt omurgası
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtını duvara ver; ayakların duvardan bir adım önde, dizlerin hafif bükük. 2) Belini ve başının arkasını duvara yaklaştır, kollarını W şeklinde duvara koy. 3) Kollarını rahatça gidebildiğin kadar yukarı kaydır, yavaşça W'ye dön.
- **Kısa ipucu:** Belini duvarda tut
- **Nerede hissedilir:** Kürek kemiklerinin arasında çalışma, göğsünün önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Belin duvardan ayrılması · Omuzların kulağa kalkması
- **Ek not:** Kollarının duvara tam değmesi gerekmez; belinin duvarda kalması yeterlidir.
- **Kolayı → zoru:** Kürek kemiklerini birbirine yaklaştırma → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Sırt ve Kürek Kemiği. Kişisel plan: ana bölümde kas %4, kilo %14, diğer hedefler %34; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Ayaklar duvara çok yakın; metin bir adım önde diyor.

#### 113. Omuz çevirme (`shoulder_roll`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** omuz eklemi
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur ya da otur, kollarını yanında gevşek bırak. 2) Omuzlarını yukarı, geriye ve aşağı doğru daire çizerek çevir. 3) Sürenin yarısında yön değiştir.
- **Kısa ipucu:** Yavaş, geniş daireler çiz
- **Nerede hissedilir:** Omuz ve boyunda gevşeme.
- **Dikkat, sık yapılan hatalar:** Hızlı ve küçük çevirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dambılla Güç, Halterle Temel Güç, Üst Vücut ve Duruş, Dik ve Rahat, Sırt ve Kürek Kemiği, Masa Başı Molası, Boyun ve Omuz Molası. Kişisel plan: ana bölümde kas %6, kilo %22, diğer hedefler %28.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 114. Kol çevirme (`arm_circles`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** omuz eklemi
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur, kollarını yanlara omuz hizasında aç. 2) Küçük dairelerle başla, giderek büyüt. 3) Sürenin yarısında yön değiştir.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Omuzlarda ısınma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Vücut Ağırlığıyla Güç, Üst Vücut ve Duruş, Sırt ve Kürek Kemiği, Esnek ve Hareketli, Kondisyon Temeli, Sabah Açılışı. Kişisel plan: ana bölümde kas %9, kilo %22, diğer hedefler %26; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 115. Kedi-deve (`cat_cow`)

- **Künye:** Mobilite, mobilite · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** omurga
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ellerin omuzlarının, dizlerin kalçanın altında olacak şekilde dört ayak pozisyonu al. 2) Nefes verirken sırtını yukarı doğru yuvarla, başını rahatça bırak. 3) Nefes alırken göğsünü öne aç, belini hafifçe çukurlaştır.
- **Kısa ipucu:** Hareketi nefesinle eşle
- **Nerede hissedilir:** Sırtında hareket ve hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Acele etmek · Boynu geriye zorlamak
- **Ek not:** Rahat açıklıkta kal, tempoyu nefesin belirlesin.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak kedi-deve, Dizlerime nazik → Oturarak kedi-deve
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Core ve Pelvis Kontrolü. Kişisel plan: ana bölümde kas %0, kilo %22, diğer hedefler %37; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 116. Oturarak kedi-deve (`seated_cat_cow`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** omurga
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sandalyenin önüne doğru otur; ayakların yerde, ellerin dizlerinde. 2) Nefes verirken sırtını yuvarla, çeneni göğsüne yaklaştır. 3) Nefes alırken göğsünü öne aç, omuzlarını geriye al.
- **Kısa ipucu:** Hareketi nefesinle eşle
- **Nerede hissedilir:** Sırtında hareket ve hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Boynu zorlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Akşam Gevşemesi, Sabah Açılışı. Kişisel plan: ana bölümde kas %0, kilo %14, diğer hedefler %17.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 117. Sandalyede üst sırt açma (`thoracic_extension_chair`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** üst sırt omurgası
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Sırt dayanağı kürek kemiği hizasında biten sağlam bir sandalyeye otur; ellerin başının arkasında. 2) Üst sırtını dayanağın üzerinden hafifçe geriye aç. 3) Kısa bir an nefes al, yavaşça dön.
- **Kısa ipucu:** Belini değil, üst sırtını aç
- **Nerede hissedilir:** Üst sırtında hareket, göğsünün önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Boynu geriye bırakmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: ana bölümde kas %3, kilo %1, diğer hedefler %16; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 118. Oturarak gövde döndürme (`seated_thoracic_rotation`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** üst sırt omurgası
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Sandalyede dik otur; ayakların yerde, kolların göğsünde çapraz. 2) Kalçan sabit, göğsünü yavaşça bir yana döndür. 3) Kısa bir an bekle, ortaya dön ve diğer tarafa geç.
- **Kısa ipucu:** Göğsünü döndür, kalçanı sabit tut
- **Nerede hissedilir:** Sırtının ortasında gerilme ve hareket.
- **Dikkat, sık yapılan hatalar:** Kalçayı da döndürmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Masa Başı Molası. Kişisel plan: ana bölümde kas %0, kilo %14, diğer hedefler %17; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: El dizde ve sandalye arkasında; metin kolları göğüste çapraz ister.

#### 119. Ayakta gövde döndürme (`standing_trunk_rotation`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** üst sırt omurgası
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, kollarını göğüs hizasında öne uzat. 2) Kalçan öne bakarken gövdeni yavaşça bir yana döndür. 3) Ortaya dön, diğer tarafa geç.
- **Kısa ipucu:** Kalçan öne baksın
- **Nerede hissedilir:** Sırtta rahat dönüş.
- **Dikkat, sık yapılan hatalar:** Hızla savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dambılla Güç, Halterle Temel Güç, Dik ve Rahat, Sabah Açılışı. Kişisel plan: ana bölümde kas %3, kilo %22, diğer hedefler %37; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kıyafet diğer görsellerden farklı.

#### 120. Yan yatışta gövde rotasyonu (`open_book`)

- **Künye:** Mobilite, mobilite · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** üst sırt omurgası; yardımcı: göğüs
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Yan uzan; başın destekli, dizlerin bükük, kolların önünde avuç avuca. 2) Üstteki kolunu tavana doğru açıp arkaya indir, bakışınla elini izle. 3) Rahat bir nefes al, kolunu yavaşça kapat; set bitince taraf değiştir.
- **Kısa ipucu:** Dizlerini üst üste tut
- **Nerede hissedilir:** Göğsünün önünde ve sırtının ortasında gerilme.
- **Dikkat, sık yapılan hatalar:** Dizlerin ayrılması · Kolu yere zorla bastırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak gövde döndürme
- **AI koç:** Var (deneme). Kamera yandan görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Esnek ve Hareketli. Kişisel plan: ana bölümde kas %1’den az, kilo %22, diğer hedefler %37; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 121. El bileği hareketleri (`wrist_mobility`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** el bileği
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Kollarını önünde uzat, avuçların yere baksın. 2) Bileklerini yavaşça yukarı ve aşağı bük, sonra her iki yöne daireler çiz. 3) Ellerini birkaç kez açıp kapatarak bitir.
- **Kısa ipucu:** Yavaş ve rahat hareket et
- **Nerede hissedilir:** Bileklerinde ve önkollarında hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Açıklığı zorlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Masa Başı Molası. Kişisel plan: ana bölümde kas %0, kilo %10, diğer hedefler %18; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Yakın plan; diğerleri boydan. İçerik doğru.

### L. Esneme (10)

#### 122. Çocuk pozu (`childs_pose`)

- **Künye:** Esneklik, esneme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** bel; yardımcı: kalça
- **Temel doz:** 45 sn
- **Nasıl yapılır:** 1) Dizlerinin üzerinde, kalçan topuklarına yakın otur. 2) Kollarını öne uzatıp gövdeni uyluklarına bırak, alnını yere yaklaştır. 3) Sırtına doğru yavaşça nefes al; bitince ellerinle iterek doğrul.
- **Kısa ipucu:** Omuzlarını gevşet, nefes al
- **Nerede hissedilir:** Sırtında ve kalçanda hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Kalçayı topuklara zorla bastırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak öne eğilme, Dizlerime nazik → Oturarak öne eğilme
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Halterle Temel Güç, Sırt ve Kürek Kemiği, Core ve Pelvis Kontrolü, Kalça Açılımı. Kişisel plan: ana bölümde kas %14, kilo %22, diğer hedefler %28; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 123. Baldır esnetme (`calf_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** baldır
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Ellerini duvara koy; bir ayağını geriye al, iki ayak ucun da duvara baksın. 2) Arka dizin düz ve topuğun yerdeyken ön dizini bükerek duvara doğru yaslan. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Arka topuğunu yerde tut
- **Nerede hissedilir:** Arkadaki baldırında gerilme.
- **Dikkat, sık yapılan hatalar:** Topuğu kaldırmak · Arka ayağı dışa çevirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Esnek ve Hareketli, Kondisyon Temeli, Denge ve Günlük Güç, Sağlam Adımlar. Kişisel plan: ana bölümde kas %10, kilo %22, diğer hedefler %29; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 124. Kapıda göğüs esnetme (`doorway_chest_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** göğüs; yardımcı: ön omuz
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Kapı eşiğinde dur; dirseğin omuz hizasında, önkolunu kasaya yasla. 2) Aynı taraftaki ayağınla küçük bir adım öne çık, göğsünde gerilme hissedince dur. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Omzunu aşağıda tut
- **Nerede hissedilir:** Göğsün önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Beli öne itmek · Omuzda ağrıya rağmen ilerlemek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Vücut Ağırlığıyla Güç, Dambılla Güç, Üst Vücut ve Duruş, Dik ve Rahat, Sırt ve Kürek Kemiği, Esnek ve Hareketli. Kişisel plan: ana bölümde kas %16, kilo %22, diğer hedefler %31; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 125. Oturarak kalça esnetme (`figure_four_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** kalça
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Sandalyede dik otur, bir ayak bileğini karşı dizinin hemen üstüne koy. 2) Sırtın düz kalırken kalçandan hafifçe öne eğil. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Sırtını düz tut
- **Nerede hissedilir:** Kalçanın dış tarafında gerilme.
- **Dikkat, sık yapılan hatalar:** Dizi aşağı bastırmak · Sırtı yuvarlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Halterle Temel Güç, Alt Vücut Gücü, Esnek ve Hareketli, Kalça Açılımı, Akşam Gevşemesi. Kişisel plan: ana bölümde kas %4, kilo %14, diğer hedefler %9; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 126. Arka uyluk esnetme (`hamstring_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** arka uyluk
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Sandalyenin kenarına otur; bir bacağını öne uzat, topuğun yerde, diğer dizin bükük. 2) Sırtın düz kalırken kalçandan öne eğil, uyluğunun arkasında gerilme hissedince dur. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Kalçandan eğil, sırtını düz tut
- **Nerede hissedilir:** Uzattığın bacağın uyluk arkasında gerilme.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Yaylanmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Vücut Ağırlığıyla Güç, Dambılla Güç, Halterle Temel Güç, Esnek ve Hareketli, Kalça Açılımı. Kişisel plan: ana bölümde kas %0, kilo %14, diğer hedefler %14; ısınma-soğumada da gelir.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta ve topuk sandalyede; metin sandalyede oturarak anlatıyor.

#### 127. Oturarak öne eğilme (`seated_forward_fold`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** arka uyluk, bel
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sandalyede otur; ayakların yerde, dizlerin kalça genişliğinde açık. 2) Kalçandan öne eğil, sırtını ve kollarını serbest bırak. 3) Rahat nefes al; bitince ellerinden destek alarak yavaşça doğrul.
- **Kısa ipucu:** Sırtını ve boynunu serbest bırak
- **Nerede hissedilir:** Sırtında ve kalçanda hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Hızla doğrulmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Akşam Gevşemesi, Denge ve Günlük Güç. Kişisel plan: ana bölümde kas %3, kilo %14, diğer hedefler %14.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 128. Kalça önü esnetme (`hip_flexor_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kalça önü; yardımcı: ön uyluk
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir dizini yere koy, diğer ayağın önde; gövden dik. 2) Yerdeki bacağın kalçasını sık ve vücudunu hafifçe öne kaydır. 3) Kalçanın önünde gerilmeyi hissedince bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Kalçanı sık, belini kavislendirme
- **Nerede hissedilir:** Dizi yerde olan bacağın kalça önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Belden öne düşmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta ön uyluk esnetme, Dizlerime nazik → Ayakta ön uyluk esnetme
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Esnek ve Hareketli, Kalça Açılımı. Kişisel plan: ana bölümde kas %14, kilo %22, diğer hedefler %31; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 129. Boyun-omuz esnetme (`upper_trap_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** boyun
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Dik otur, bir elinle sandalyenin kenarını tut. 2) Başını karşı tarafa eğ; diğer elini başına koy, çekmeden yalnızca ağırlığını bırak. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Başını çekme
- **Nerede hissedilir:** Boynunun yanından omzuna doğru gerilme.
- **Dikkat, sık yapılan hatalar:** Başı elle çekmek · Omzu kulağa kaldırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Dik ve Rahat, Esnek ve Hareketli, Akşam Gevşemesi, Masa Başı Molası. Kişisel plan: ana bölümde kas %16, kilo %22, diğer hedefler %21; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel orta öncelikli sorun: Kişi ayakta, sandalye yok; metin oturup sandalyenin kenarını tutmayı söylüyor.

#### 130. Ayakta ön uyluk esnetme (`standing_quad_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ön uyluk; yardımcı: kalça önü
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Dik dur, bir elinle duvara tutun. 2) Diğer elinle ayak bileğini tut, topuğunu kalçana yaklaştır; dizlerin yan yana olsun. 3) Kalçanı hafifçe öne getirip bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Dizlerini yan yana tut
- **Nerede hissedilir:** Uyluğun önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dizi yana açmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Vücut Ağırlığıyla Güç, Dambılla Güç, Alt Vücut Gücü, Bel ve Kalça Molası. Kişisel plan: ana bölümde kas %9, kilo %22, diğer hedefler %30; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kıyafet diğer görsellerden farklı.

#### 131. Ayakta yana eğilme (`side_bend_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** yan karın
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dik dur, bir kolunu başının üstüne uzat. 2) Karşı tarafa doğru yavaşça eğil; gövden öne ya da arkaya kaymasın. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Yana uzan, nefes al
- **Nerede hissedilir:** Gövdenin yanında gerilme.
- **Dikkat, sık yapılan hatalar:** Öne çökmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Esnek ve Hareketli, Kondisyon 2. Kişisel plan: ana bölümde kas %0, kilo %22, diğer hedefler %28; ısınma-soğumada da gelir.
- **Durum:** metin onayı verildi · görsel sorunsuz

### M. Nefes (3)

#### 132. Diyafram nefesi (`diaphragmatic_breathing`)

- **Künye:** Nefes, nefes · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** nefes kasları
- **Temel doz:** 60 sn
- **Nasıl yapılır:** 1) Rahat bir pozisyonda otur; bir elin göğsünde, bir elin karnında olsun. 2) Burnundan yavaşça nefes al, karnındaki elin yükselsin. 3) Ağzından yavaşça ver, karnındaki elin insin.
- **Kısa ipucu:** Nefesi karnına yönlendir
- **Nerede hissedilir:** Nefesle birlikte karnında yükselip alçalma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak · Nefesi zorlamak
- **Ek not:** Karnındaki el, göğsündeki elden daha çok hareket etmelidir.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Dik ve Rahat, Core ve Pelvis Kontrolü, Akşam Gevşemesi, Denge ve Günlük Güç, Sabah Açılışı, Nefes Molası. Kişisel plan: yalnızca ısınma ya da soğumada.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta, tek kare; metin oturarak, bir el göğüste bir el karında anlatıyor.

#### 133. Kutu nefesi (`box_breathing`)

- **Künye:** Nefes, nefes · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** nefes kasları
- **Temel doz:** 60 sn
- **Nasıl yapılır:** 1) Rahatça otur, omuzlarını gevşet. Dört saniyede nefes al. 2) Nefesini dört saniye tut. 3) Dört saniyede ver, dört saniye bekle ve tekrarla.
- **Kısa ipucu:** Her aşamada dörde kadar say
- **Nerede hissedilir:** Nefesinde düzenli, sakin bir ritim.
- **Dikkat, sık yapılan hatalar:** Nefesi zorlamak
- **Ek not:** Nefes tutmak rahatsız ederse tutma sürelerini kısalt ya da atla; eşit sürede nefes alıp ver.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Dik ve Rahat, Esnek ve Hareketli, Sağlam Adımlar, Nefes Molası. Kişisel plan: yalnızca ısınma ya da soğumada.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta; metin rahatça oturmayı söylüyor.

#### 134. Uzun nefes verme (`extended_exhale`)

- **Künye:** Nefes, nefes · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** nefes kasları
- **Temel doz:** 60 sn
- **Nasıl yapılır:** 1) Rahatça otur, omuzlarını gevşet. Burnundan dört saniyede nefes al. 2) Altı saniyede yavaşça ver. 3) Zorlanmadan aynı ritimle devam et.
- **Kısa ipucu:** Nefesini yavaşça ver
- **Nerede hissedilir:** Omuzlarında gevşeme, nefesinde yavaşlama.
- **Dikkat, sık yapılan hatalar:** Nefesi tutmak · Son havayı zorla boşaltmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Dik ve Rahat, Esnek ve Hareketli, Kalça Açılımı, Akşam Gevşemesi, Kondisyon Temeli, Kondisyon 2, Denge ve Günlük Güç, Nefes Molası. Kişisel plan: yalnızca ısınma ya da soğumada.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta; metin rahatça oturmayı söylüyor.

## 13. Ek B: 24 hazır program, hafta hafta

Süreler ve tekrarlar programın kendi verisinden, haftalık artış uygulanmış hâliyle. H1 = 1. hafta. “/yan” her taraf için. Kişinin cevabına göre sayı en çok %20 oynar.

| No | Program | Hedef | Seviye | Hafta × gün | Süre | Gereken | Erişim |
|---|---|---|---|---|---|---|---|
| P1 | Aktif Başlangıç | Kilo vermek, Kondisyon | Başlangıç | 4 × 3 | 15 dk | Sandalye | Premium |
| P2 | Tempo Yükselt | Kilo vermek, Kondisyon | Orta | 4 × 3 | 20 dk | – | Premium |
| P3 | Sessiz Kardiyo | Kilo vermek, Kondisyon | Başlangıç | 3 × 4 | 12 dk | – | Premium |
| P4 | Güçlenmeye Başla | Kas geliştirmek | Başlangıç | 4 × 3 | 15 dk | Sandalye | Premium |
| P5 | Vücut Ağırlığıyla Güç | Kas geliştirmek | Orta | 6 × 3 | 25 dk | Sandalye | Premium |
| P6 | Dambılla Güç | Kas geliştirmek | Orta | 6 × 3 | 25 dk | Dambıl, Direnç bandı, Sandalye | Premium |
| P7 | Halterle Temel Güç | Kas geliştirmek | İleri | 6 × 3 | 30 dk | Halter, Sandalye | Premium |
| P8 | Alt Vücut Gücü | Kas geliştirmek, Denge | Orta | 4 × 2 | 20 dk | Sandalye | Premium |
| P9 | Üst Vücut ve Duruş | Kas geliştirmek, Daha iyi duruş | Orta | 4 × 3 | 18 dk | Direnç bandı, Sandalye | Premium |
| P10 | Dik ve Rahat | Daha iyi duruş | Başlangıç | 4 × 3 | 10 dk | Direnç bandı, Sandalye | ücretsiz |
| P11 | Sırt ve Kürek Kemiği | Daha iyi duruş, Kas geliştirmek | Orta | 4 × 3 | 15 dk | Direnç bandı | Premium |
| P12 | Core ve Pelvis Kontrolü | Daha iyi duruş, Kas geliştirmek | Başlangıç | 4 × 3 | 15 dk | – | Premium |
| P13 | Esnek ve Hareketli | Esneklik | Başlangıç | 3 × 5 | 8 dk | Sandalye | Premium |
| P14 | Kalça Açılımı | Esneklik | Başlangıç | tek seans | 10 dk | Sandalye | Premium |
| P15 | Akşam Gevşemesi | Esneklik | Başlangıç | tek seans | 8 dk | Sandalye | ücretsiz |
| P16 | Kondisyon Temeli | Kondisyon, Kilo vermek | Başlangıç | 4 × 3 | 15 dk | Sandalye | Premium |
| P17 | Kondisyon 2 | Kondisyon | Orta | 4 × 3 | 20 dk | – | Premium |
| P18 | Denge ve Günlük Güç | Denge, Kas geliştirmek | Başlangıç | 4 × 3 | 10 dk | Sandalye | Premium |
| P19 | Sağlam Adımlar | Denge | Orta | 4 × 3 | 12 dk | – | Premium |
| P20 | Sabah Açılışı | Daha iyi duruş, Esneklik | Başlangıç | tek seans | 5 dk | Sandalye | ücretsiz |
| P21 | Masa Başı Molası | Daha iyi duruş | Başlangıç | tek seans | 4 dk | Sandalye | ücretsiz |
| P22 | Boyun ve Omuz Molası | Daha iyi duruş | Başlangıç | tek seans | 3 dk | – | ücretsiz |
| P23 | Bel ve Kalça Molası | Daha iyi duruş, Esneklik | Başlangıç | tek seans | 4 dk | – | ücretsiz |
| P24 | Nefes Molası | Esneklik | Başlangıç | tek seans | 3 dk | – | ücretsiz |

### P1. Aktif Başlangıç (`active_start`)

*Kilo verme hedefini destekleyen, zıplamasız ilk 4 hafta.* Düşük etkili kardiyo ve temel kuvvet hareketleriyle düzenli hareket alışkanlığı kurar. Her hafta biraz daha uzun çalışırsın.

- **Kimin için:** Yeni başlayanlar, uzun ara verenler
- **Hedef:** Kilo vermek, Kondisyon · **Seviye:** Başlangıç · **Gereken:** Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 15 dk, hesaplanan 17–20 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, A / B, A, B
- **Haftalık kas seti (1. hafta):** Göğüs 4, Omuz 2, Triceps 2, Ön uyluk 6, Arka uyluk 1, Kalça 8, Karın-bel 6

**Seans A: Isın ve yürü**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Yerinde yürüyüş | 1 | 40 sn | 40 sn | 40 sn | 40 sn | 5 sn |
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Step Jack | 2 | 40 sn | 44 sn | 48 sn | 50 sn | 25 sn |
| Ana | Sandalyeye dokunarak squat | 2 | 10 | 11 | 12 | 13 | 25 sn |
| Ana | Ayakta diz çekme | 2 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 38 sn/yan | 25 sn |
| Ana | Duvar şınavı | 2 | 10 | 11 | 12 | 13 | 25 sn |
| Ana | Patenci adımı | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 25 sn |
| Ana | Standing Side Crunch | 2 | 10/yan | 11/yan | 12/yan | 13/yan | 25 sn |
| Soğuma | Baldır esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Diyafram nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

**Seans B: Bacak ve nabız**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Yerinde yürüyüş | 1 | 40 sn | 40 sn | 40 sn | 40 sn | 5 sn |
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Yerinde yürüyüş | 2 | 40 sn | 44 sn | 48 sn | 50 sn | 25 sn |
| Ana | Sumo Squat | 2 | 12 | 13 | 14 | 15 | 25 sn |
| Ana | Incline Mountain Climber | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 25 sn |
| Ana | Ayakta kalça ekstansiyonu | 2 | 10/yan | 11/yan | 12/yan | 13/yan | 25 sn |
| Ana | Gölge boksu | 2 | 40 sn | 44 sn | 48 sn | 50 sn | 25 sn |
| Ana | Sandalyede Plank | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 25 sn |
| Soğuma | Ayakta ön uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P2. Tempo Yükselt (`tempo_up`)

*Aralıklı tempoyla kondisyonunu ve enerji harcamanı artır.* Kısa yoğun bölümler ve aktif dinlenmelerle ilerleyen bir aralıklı antrenman planı.

- **Kimin için:** Düzenli hareket edenler
- **Hedef:** Kilo vermek, Kondisyon · **Seviye:** Orta · **Gereken:** ekipman yok
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 20 dk, hesaplanan 20–25 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, A / B, A, B
- **Sorun ya da dikkat:** Zıplama çok: Jumping Jack, High Knees, Patenci sıçrayışı ve Jump Squat aynı programda. Fazla kilolu biri için ilk haftadan ağır.
- **Haftalık kas seti (1. hafta):** Göğüs 3, Omuz 1.5, Triceps 1.5, Ön uyluk 12, Kalça 12, Karın-bel 12

**Seans A: Aralık A**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Yerinde yürüyüş | 1 | 40 sn | 40 sn | 40 sn | 40 sn | 5 sn |
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Jumping Jack | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Squat | 3 | 12 | 13 | 14 | 15 | 20 sn |
| Ana | Mountain Climber | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Reverse Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 20 sn |
| Ana | High Knees | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Shoulder Tap | 3 | 10/yan | 11/yan | 12/yan | 13/yan | 20 sn |
| Soğuma | Ayakta yana eğilme | 1 | 20 sn/yan | 20 sn/yan | 20 sn/yan | 20 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

**Seans B: Aralık B**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Step Jack | 1 | 40 sn | 40 sn | 40 sn | 40 sn | 5 sn |
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Patenci sıçrayışı | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Şınav | 3 | 10 | 11 | 12 | 13 | 20 sn |
| Ana | Jump Squat | 3 | 10 | 11 | 12 | 13 | 20 sn |
| Ana | Bicycle Crunch | 3 | 10/yan | 11/yan | 12/yan | 13/yan | 20 sn |
| Ana | Yerinde hızlı adımlar | 3 | 20 sn | 22 sn | 24 sn | 25 sn | 20 sn |
| Ana | Plank | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Soğuma | Ayakta yana eğilme | 1 | 20 sn/yan | 20 sn/yan | 20 sn/yan | 20 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P3. Sessiz Kardiyo (`quiet_cardio`)

*Apartman dostu: zıplama yok, ses yok.* Komşunu rahatsız etmeden nabzını yükselten, tamamen zıplamasız seanslar.

- **Kimin için:** Evde sessiz çalışmak isteyenler
- **Hedef:** Kilo vermek, Kondisyon · **Seviye:** Başlangıç · **Gereken:** ekipman yok
- **Yapı:** 3 hafta, haftada 4 gün · ekranda yazan süre 12 dk, hesaplanan 14–16 dk · haftalık artış çarpanı 1 → 1.1 → 1.2
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Sorun ya da dikkat:** Tek seans var; haftada 4 kez aynısı tekrarlanıyor.
- **Haftalık kas seti (1. hafta):** Karın-bel 8

**Seans A: Sessiz akış**

| Bölüm | Hareket | Set | H1 | H2 | H3 | Dinlenme |
|---|---|---|---|---|---|---|
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Yerinde yürüyüş | 2 | 40 sn | 44 sn | 48 sn | 15 sn |
| Ana | Step Jack | 2 | 40 sn | 44 sn | 48 sn | 15 sn |
| Ana | Ayakta diz çekme | 2 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 15 sn |
| Ana | Patenci adımı | 2 | 30 sn | 33 sn | 36 sn | 15 sn |
| Ana | Gölge boksu | 2 | 40 sn | 44 sn | 48 sn | 15 sn |
| Ana | Standing Side Crunch | 2 | 10/yan | 11/yan | 12/yan | 15 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 5 sn |

### P4. Güçlenmeye Başla (`strength_start`)

*Vücut ağırlığıyla temel güç.* İtme, çekme, squat ve hip hinge gibi temel hareket kalıplarını öğretir. 3. haftadan itibaren tekrarlar artar.

- **Kimin için:** Kuvvet çalışmasına yeni başlayanlar
- **Hedef:** Kas geliştirmek · **Seviye:** Başlangıç · **Gereken:** Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 15 dk, hesaplanan 15–18 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, A / B, A, B
- **Sorun ya da dikkat:** Çekme çok zayıf: sırt için yalnızca kürek kemiklerini yaklaştırma var. Açıklaması “çekme öğretir” diyor.
- **Haftalık kas seti (1. hafta):** Göğüs 6, Omuz 3, Triceps 3, Ön uyluk 6, Arka uyluk 2, Kalça 10, Baldır 2, Karın-bel 6

**Seans A: Tüm vücut A**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Sandalyeye dokunarak squat | 2 | 10 | 11 | 12 | 13 | 40 sn |
| Ana | Sandalyede şınav | 2 | 10 | 11 | 12 | 13 | 40 sn |
| Ana | Kalça köprüsü | 2 | 12 | 13 | 14 | 15 | 40 sn |
| Ana | Kürek kemiklerini birbirine yaklaştırma | 2 | 12 | 13 | 14 | 15 | 40 sn |
| Ana | Sandalyede Plank | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 40 sn |
| Soğuma | Kapıda göğüs esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

**Seans B: Tüm vücut B**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Split Squat | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 40 sn |
| Ana | Duvar şınavı | 2 | 10 | 11 | 12 | 13 | 40 sn |
| Ana | Hip Hinge | 2 | 10 | 11 | 12 | 13 | 40 sn |
| Ana | Dead Bug | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 40 sn |
| Ana | Parmak ucuna yükselme | 2 | 15 | 17 | 18 | 19 | 40 sn |
| Soğuma | Arka uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P5. Vücut Ağırlığıyla Güç (`bodyweight_strength`)

*Ekipmansız, 6 haftalık güç planı.* Şınav, lunge ve core varyasyonlarından oluşan, haftadan haftaya zorlaşan bir plan.

- **Kimin için:** Temel hareketleri bilenler
- **Hedef:** Kas geliştirmek · **Seviye:** Orta · **Gereken:** Duvar, Sandalye
- **Yapı:** 6 hafta, haftada 3 gün · ekranda yazan süre 25 dk, hesaplanan 25–30 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25 → 1.3 → 1.35
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, C
- **Sorun ya da dikkat:** Çekme hareketi yok; üç seansın üçünde de şınav var. Sırt ve biceps neredeyse hiç çalışmıyor.
- **Haftalık kas seti (1. hafta):** Göğüs 10.5, Sırt 1.5, Omuz 6, Triceps 7.5, Ön uyluk 12, Arka uyluk 1.5, Kalça 18, Karın-bel 15

**Seans A: İtme ve bacak**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Squat | 3 | 12 | 13 | 14 | 15 | 16 | 16 | 45 sn |
| Ana | Şınav | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 45 sn |
| Ana | Reverse Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 45 sn |
| Ana | Chair Dip | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 45 sn |
| Ana | Diz destekli Side Plank | 3 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 26 sn/yan | 27 sn/yan | 45 sn |
| Soğuma | Kapıda göğüs esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Ayakta ön uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

**Seans B: Kalça ve core**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Tek bacakla kalça köprüsü | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 45 sn |
| Ana | Şınav | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 45 sn |
| Ana | Side Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 45 sn |
| Ana | Shoulder Tap | 3 | 10/yan | 11/yan | 12/yan | 13/yan | 13/yan | 14/yan | 45 sn |
| Ana | Superman | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 45 sn |
| Soğuma | Oturarak kalça esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Çocuk pozu | 1 | 45 sn | 45 sn | 45 sn | 45 sn | 45 sn | 45 sn | 5 sn |

**Seans C: Güç ve denge**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Tempo Squat | 3 | 8 | 9 | 10 | 10 | 10 | 11 | 45 sn |
| Ana | Şınav | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 45 sn |
| Ana | Single-Leg Romanian Deadlift | 3 | 6/yan | 7/yan | 7/yan | 8/yan | 8/yan | 8/yan | 45 sn |
| Ana | Plank | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 39 sn | 41 sn | 45 sn |
| Ana | Bicycle Crunch | 3 | 10/yan | 11/yan | 12/yan | 13/yan | 13/yan | 14/yan | 45 sn |
| Soğuma | Arka uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Kutu nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P6. Dambılla Güç (`dumbbell_strength`)

*Bir çift dambılla tüm vücut.* Goblet squat, Romanian deadlift, çekiş ve pres hareketleriyle dengeli bir kuvvet planı.

- **Kimin için:** Evinde dambılı olanlar
- **Hedef:** Kas geliştirmek · **Seviye:** Orta · **Gereken:** Dambıl, Direnç bandı, Duvar, Sandalye
- **Yapı:** 6 hafta, haftada 3 gün · ekranda yazan süre 25 dk, hesaplanan 25–33 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25 → 1.3 → 1.35
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, C
- **Sorun ya da dikkat:** En dengeli program. Ama hangi kilodan başlanacağını ve ne zaman artırılacağını söylemiyor.
- **Haftalık kas seti (1. hafta):** Göğüs 3, Sırt 6, Omuz 7.5, Biceps 4.5, Triceps 6, Ön uyluk 12, Arka uyluk 4.5, Kalça 18, Karın-bel 9

**Seans A: Alt ve itme**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Goblet Squat | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 50 sn |
| Ana | Dumbbell Floor Press | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 50 sn |
| Ana | Dumbbell Reverse Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 50 sn |
| Ana | Dumbbell Shoulder Press | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 50 sn |
| Ana | Pallof Press | 3 | 10/yan | 11/yan | 12/yan | 13/yan | 13/yan | 14/yan | 50 sn |
| Soğuma | Ayakta ön uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

**Seans B: Hip hinge ve çekme**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Dumbbell Romanian Deadlift | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 50 sn |
| Ana | Dambılla çekiş | 3 | 10/yan | 11/yan | 12/yan | 13/yan | 13/yan | 14/yan | 50 sn |
| Ana | Dumbbell Split Squat | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 50 sn |
| Ana | Dumbbell Reverse Fly | 3 | 12 | 13 | 14 | 15 | 16 | 16 | 50 sn |
| Ana | Dumbbell Suitcase Carry | 3 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 38 sn/yan | 39 sn/yan | 41 sn/yan | 50 sn |
| Soğuma | Arka uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

**Seans C: Kollar, omuz ve gövde**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Dumbbell Sumo Squat | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 50 sn |
| Ana | Dumbbell Lateral Raise | 3 | 12 | 13 | 14 | 15 | 16 | 16 | 50 sn |
| Ana | Dumbbell Biceps Curl | 3 | 12 | 13 | 14 | 15 | 16 | 16 | 50 sn |
| Ana | Lying Dumbbell Triceps Extension | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 50 sn |
| Ana | Dumbbell Glute Bridge | 3 | 12 | 13 | 14 | 15 | 16 | 16 | 50 sn |
| Ana | Dead Bug | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 50 sn |
| Soğuma | Kapıda göğüs esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P7. Halterle Temel Güç (`barbell_basics`)

*Sehpasız, evde halterle tüm vücut.* Deadlift, çekiş, köprü ve şınavla; yükü kademeli artıran bir kuvvet planı. Bar hep yerden alınır.

- **Kimin için:** Evinde halteri olan ve temel hareketleri bilenler
- **Hedef:** Kas geliştirmek · **Seviye:** İleri · **Gereken:** Halter, Sandalye
- **Yapı:** 6 hafta, haftada 3 gün · ekranda yazan süre 30 dk, hesaplanan 26–30 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25 → 1.3 → 1.35
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, C
- **Sorun ya da dikkat:** Baş üstü itme yok. Kilo önerisi yok. Rack (sehpa) istemeyen hareketlerden kurulu; bu yüzden halterle squat ve bench press yok.
- **Haftalık kas seti (1. hafta):** Göğüs 9, Sırt 7.5, Omuz 6, Biceps 6, Triceps 4.5, Ön uyluk 12, Arka uyluk 7.5, Kalça 18, Karın-bel 9

**Seans A: Deadlift ve pres**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Isınma | Hip Hinge | 1 | 10 | 10 | 10 | 10 | 10 | 10 | 5 sn |
| Ana | Barbell Deadlift | 3 | 6 | 7 | 7 | 8 | 8 | 8 | 60 sn |
| Ana | Şınav | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 60 sn |
| Ana | Split Squat | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 60 sn |
| Ana | Barbell Biceps Curl | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 60 sn |
| Ana | Plank | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 39 sn | 41 sn | 60 sn |
| Soğuma | Arka uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

**Seans B: Hip hinge ve çekiş**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Isınma | Hip Hinge | 1 | 10 | 10 | 10 | 10 | 10 | 10 | 5 sn |
| Ana | Barbell Romanian Deadlift | 3 | 8 | 9 | 10 | 10 | 10 | 11 | 60 sn |
| Ana | Barbell Bent-Over Row | 3 | 8 | 9 | 10 | 10 | 10 | 11 | 60 sn |
| Ana | Reverse Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 60 sn |
| Ana | Şınav | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 60 sn |
| Ana | Diz destekli Side Plank | 3 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 26 sn/yan | 27 sn/yan | 60 sn |
| Soğuma | Çocuk pozu | 1 | 45 sn | 45 sn | 45 sn | 45 sn | 45 sn | 45 sn | 5 sn |

**Seans C: Kalça ve üst vücut**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | H5 | H6 | Dinlenme |
|---|---|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Ayakta gövde döndürme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Barbell Glute Bridge | 3 | 10 | 11 | 12 | 13 | 13 | 14 | 60 sn |
| Ana | Ayaklar yüksekte şınav | 3 | 8 | 9 | 10 | 10 | 10 | 11 | 60 sn |
| Ana | Barbell Bent-Over Row | 3 | 8 | 9 | 10 | 10 | 10 | 11 | 60 sn |
| Ana | Squat | 3 | 12 | 13 | 14 | 15 | 16 | 16 | 60 sn |
| Ana | Dead Bug | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 10/yan | 11/yan | 60 sn |
| Soğuma | Oturarak kalça esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P8. Alt Vücut Gücü (`lower_body`)

*Bacaklar ve kalça için odaklı plan.* Squat, lunge ve köprü varyasyonlarıyla alt vücut kuvveti ve dengesi.

- **Kimin için:** Bacak gücünü artırmak isteyenler
- **Hedef:** Kas geliştirmek, Denge · **Seviye:** Orta · **Gereken:** Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 2 gün · ekranda yazan süre 20 dk, hesaplanan 29–32 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Sorun ya da dikkat:** Kalçadan eğilme (Romanian Deadlift gibi) yok; arka uyluk zayıf kalıyor.
- **Haftalık kas seti (1. hafta):** Ön uyluk 24, Arka uyluk 3, Kalça 27, Baldır 6

**Seans A: Bacak günü**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Yerinde yürüyüş | 1 | 40 sn | 40 sn | 40 sn | 40 sn | 5 sn |
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Squat | 3 | 12 | 13 | 14 | 15 | 40 sn |
| Ana | Reverse Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 40 sn |
| Ana | Tek bacakla kalça köprüsü | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 40 sn |
| Ana | Side Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 40 sn |
| Ana | Parmak ucuna yükselme | 3 | 15 | 17 | 18 | 19 | 40 sn |
| Ana | Duvarda oturma | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 40 sn |
| Soğuma | Ayakta ön uyluk esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Oturarak kalça esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P9. Üst Vücut ve Duruş (`upper_posture`)

*Güçlü sırt, açık omuzlar.* İtme ve çekme dengesini kurarak üst vücut gücü ve duruş farkındalığı kazandırır.

- **Kimin için:** Masa başında çalışan ve güçlenmek isteyenler
- **Hedef:** Kas geliştirmek, Daha iyi duruş · **Seviye:** Orta · **Gereken:** Direnç bandı, Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 18 dk, hesaplanan 21–23 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Sorun ya da dikkat:** Direnç bandı gerekiyor ama açıklamasında yazmıyor.
- **Haftalık kas seti (1. hafta):** Göğüs 9, Sırt 27, Omuz 4.5, Biceps 4.5, Triceps 4.5, Karın-bel 9

**Seans A: Çek ve it**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Resistance Band Row | 3 | 12 | 13 | 14 | 15 | 35 sn |
| Ana | Sandalyede şınav | 3 | 10 | 11 | 12 | 13 | 35 sn |
| Ana | Band Pull-Apart | 3 | 12 | 13 | 14 | 15 | 35 sn |
| Ana | Y-T-W egzersizi | 3 | 6 | 7 | 7 | 8 | 35 sn |
| Ana | Dead Bug | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 35 sn |
| Soğuma | Kapıda göğüs esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Boyun-omuz esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P10. Dik ve Rahat (`upright_easy`)

*Masa başı günler için boyun, omuz ve sırt.* Boyun, omuz ve üst sırt hareketliliği ile duruş farkındalığı. İsteyenler için nefesle açılış ve kapanış.

- **Kimin için:** Günün çoğunu oturarak geçirenler
- **Hedef:** Daha iyi duruş · **Seviye:** Başlangıç · **Gereken:** Direnç bandı, Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 10 dk, hesaplanan 10–13 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** ücretsiz
- **Haftadaki sıra:** A, B, C
- **Sorun ya da dikkat:** İkinci seansında bant gerekiyor ama açıklamasında yazmıyor.
- **Haftalık kas seti (1. hafta):** Sırt 2, Arka uyluk 1, Kalça 2, Karın-bel 2

**Seans A: Omuz ve üst sırt açılımı**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Diyafram nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Wall Angel | 2 | 10 | 11 | 12 | 13 | 15 sn |
| Ana | Kürek kemiklerini birbirine yaklaştırma | 2 | 12 | 13 | 14 | 15 | 15 sn |
| Ana | Kapıda göğüs esnetme | 2 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 38 sn/yan | 15 sn |
| Ana | Ayakta gövde döndürme | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 15 sn |
| Soğuma | Boynu yana eğme | 1 | 6/yan | 6/yan | 6/yan | 6/yan | 5 sn |
| Soğuma | Kutu nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

**Seans B: Boyun ve sırt hareketliliği**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Çeneyi geriye çekme | 2 | 10 | 11 | 12 | 13 | 15 sn |
| Ana | Oturarak gövde döndürme | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 15 sn |
| Ana | Kedi-deve | 2 | 10 | 11 | 12 | 13 | 15 sn |
| Ana | Band Pull-Apart | 2 | 12 | 13 | 14 | 15 | 15 sn |
| Soğuma | Boyun-omuz esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

**Seans C: Kalça ve sırt dengesi**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | Hip Hinge | 2 | 10 | 11 | 12 | 13 | 15 sn |
| Ana | Bird Dog | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 15 sn |
| Ana | Kalça köprüsü | 2 | 12 | 13 | 14 | 15 | 15 sn |
| Ana | Yan yatışta gövde rotasyonu | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 15 sn |
| Soğuma | Kalça önü esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P11. Sırt ve Kürek Kemiği (`back_scapula`)

*Üst sırt gücü ve kontrolü.* Kürek kemiği kontrolü ve üst sırt kuvvetiyle dik duruşu destekler.

- **Kimin için:** Duruşuna güç katmak isteyenler
- **Hedef:** Daha iyi duruş, Kas geliştirmek · **Seviye:** Orta · **Gereken:** Direnç bandı, Duvar
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 15 dk, hesaplanan 18–20 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Sorun ya da dikkat:** Bant gerekiyor ama açıklamasında yazmıyor. Superman hareketinin bele bindirdiği yük tartışmalı.
- **Haftalık kas seti (1. hafta):** Sırt 22.5, Biceps 4.5, Kalça 9, Karın-bel 18

**Seans A: Sırt kuvveti**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Omuz çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Y-T-W egzersizi | 3 | 6 | 7 | 7 | 8 | 25 sn |
| Ana | Resistance Band Row | 3 | 12 | 13 | 14 | 15 | 25 sn |
| Ana | Superman | 3 | 10 | 11 | 12 | 13 | 25 sn |
| Ana | Wall Angel | 3 | 10 | 11 | 12 | 13 | 25 sn |
| Ana | Bird Dog | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 25 sn |
| Soğuma | Çocuk pozu | 1 | 45 sn | 45 sn | 45 sn | 45 sn | 5 sn |
| Soğuma | Kapıda göğüs esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |

### P12. Core ve Pelvis Kontrolü (`core_pelvis`)

*Merkezini fark et ve güçlendir.* Pelvis kontrolü, core ve kalça kuvveti için temel bir plan.

- **Kimin için:** Core'unu sağlamlaştırmak isteyenler
- **Hedef:** Daha iyi duruş, Kas geliştirmek · **Seviye:** Başlangıç · **Gereken:** ekipman yok
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 15 dk, hesaplanan 15–17 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftalık kas seti (1. hafta):** Arka uyluk 3, Kalça 6, Karın-bel 18

**Seans A: Merkez**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Kedi-deve | 1 | 10 | 10 | 10 | 10 | 5 sn |
| Ana | Pelvik tilt | 2 | 12 | 13 | 14 | 15 | 20 sn |
| Ana | Dead Bug | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 20 sn |
| Ana | Bird Dog | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 20 sn |
| Ana | Kalça köprüsü | 2 | 12 | 13 | 14 | 15 | 20 sn |
| Ana | Diz destekli Side Plank | 2 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 20 sn |
| Ana | Hip Hinge | 2 | 10 | 11 | 12 | 13 | 20 sn |
| Soğuma | Çocuk pozu | 1 | 45 sn | 45 sn | 45 sn | 45 sn | 5 sn |
| Soğuma | Diyafram nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P13. Esnek ve Hareketli (`flexible_mobile`)

*Her gün 8 dakika tüm vücut.* Kalça, arka bacak, göğüs ve omurga için kısa günlük esneme ve mobilite seansları.

- **Kimin için:** Herkes
- **Hedef:** Esneklik · **Seviye:** Başlangıç · **Gereken:** Duvar, Sandalye
- **Yapı:** 3 hafta, haftada 5 gün · ekranda yazan süre 8 dk, hesaplanan 6–8 dk · haftalık artış çarpanı 1 → 1.1 → 1.2
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, A, B, A / B, A, B, A, B
- **Sorun ya da dikkat:** Isınma yok.

**Seans A: Alt vücut**

| Bölüm | Hareket | Set | H1 | H2 | H3 | Dinlenme |
|---|---|---|---|---|---|---|
| Ana | Kalça çevirme | 1 | 8/yan | 9/yan | 10/yan | 5 sn |
| Ana | Arka uyluk esnetme | 1 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 5 sn |
| Ana | Kalça önü esnetme | 1 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 5 sn |
| Ana | Oturarak kalça esnetme | 1 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 5 sn |
| Ana | Baldır esnetme | 1 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 5 sn |

**Seans B: Üst vücut**

| Bölüm | Hareket | Set | H1 | H2 | H3 | Dinlenme |
|---|---|---|---|---|---|---|
| Ana | Kol çevirme | 1 | 30 sn | 33 sn | 36 sn | 5 sn |
| Ana | Kapıda göğüs esnetme | 1 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 5 sn |
| Ana | Yan yatışta gövde rotasyonu | 1 | 8/yan | 9/yan | 10/yan | 5 sn |
| Ana | Boyun-omuz esnetme | 1 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 5 sn |
| Ana | Ayakta yana eğilme | 1 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 5 sn |
| Soğuma | Kutu nefesi | 1 | 60 sn | 60 sn | 60 sn | 5 sn |

### P14. Kalça Açılımı (`hip_opener`)

*Uzun oturmanın ardından.* Kalça önü, dış kalça ve arka bacak için tek seanslık açılım.

- **Kimin için:** Herkes
- **Hedef:** Esneklik · **Seviye:** Başlangıç · **Gereken:** Sandalye
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 6 dk
- **Erişim:** Premium (ilk seansı ücretsiz denenir)

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Ana | Kalça çevirme | 1 | 8/yan | 5 sn |
| Ana | Kalça önü esnetme | 1 | 30 sn/yan | 5 sn |
| Ana | Oturarak kalça esnetme | 1 | 30 sn/yan | 5 sn |
| Ana | Arka uyluk esnetme | 1 | 30 sn/yan | 5 sn |
| Ana | Çocuk pozu | 1 | 45 sn | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 5 sn |

### P15. Akşam Gevşemesi (`evening_unwind`)

*Yumuşak esneme ve nefes.* Günü bitirmek için yavaş esneme ve uzun nefes verme.

- **Kimin için:** Herkes
- **Hedef:** Esneklik · **Seviye:** Başlangıç · **Gereken:** Sandalye
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 6 dk
- **Erişim:** ücretsiz

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Isınma | Diyafram nefesi | 1 | 60 sn | 5 sn |
| Ana | Oturarak kedi-deve | 1 | 10 | 5 sn |
| Ana | Boyun-omuz esnetme | 1 | 30 sn/yan | 5 sn |
| Ana | Oturarak öne eğilme | 1 | 30 sn | 5 sn |
| Ana | Oturarak kalça esnetme | 1 | 30 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 5 sn |

### P16. Kondisyon Temeli (`conditioning_base`)

*Düşük etkiyle dayanıklılık.* Nefesini zorlamadan dayanıklılığını artıran, kademeli uzayan seanslar.

- **Kimin için:** Yeni başlayanlar ve 50+
- **Hedef:** Kondisyon, Kilo vermek · **Seviye:** Başlangıç · **Gereken:** Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 15 dk, hesaplanan 15–17 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftalık kas seti (1. hafta):** Ön uyluk 6, Kalça 6

**Seans A: Dayanıklılık**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Kol çevirme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Ana | Yerinde yürüyüş | 2 | 40 sn | 44 sn | 48 sn | 50 sn | 20 sn |
| Ana | Step Jack | 2 | 40 sn | 44 sn | 48 sn | 50 sn | 20 sn |
| Ana | Sandalyeye dokunarak squat | 2 | 10 | 11 | 12 | 13 | 20 sn |
| Ana | Patenci adımı | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Oturarak yürüyüş | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Ayakta diz çekme | 2 | 30 sn/yan | 33 sn/yan | 36 sn/yan | 38 sn/yan | 20 sn |
| Soğuma | Baldır esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P17. Kondisyon 2 (`conditioning_two`)

*Daha uzun, daha tempolu.* Kondisyon temelinin üstüne kurulan, tempolu ve tüm vücudu çalıştıran plan.

- **Kimin için:** Düzenli hareket edenler
- **Hedef:** Kondisyon · **Seviye:** Orta · **Gereken:** ekipman yok
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 20 dk, hesaplanan 20–23 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Sorun ya da dikkat:** Zıplamalı High Knees hemen ısınmadan sonra geliyor.
- **Haftalık kas seti (1. hafta):** Ön uyluk 18, Kalça 18, Karın-bel 9

**Seans A: Tempo**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Yerinde yürüyüş | 1 | 40 sn | 40 sn | 40 sn | 40 sn | 5 sn |
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Ana | High Knees | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Squat | 3 | 12 | 13 | 14 | 15 | 20 sn |
| Ana | Mountain Climber | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Reverse Lunge | 3 | 8/yan | 9/yan | 10/yan | 10/yan | 20 sn |
| Ana | Jumping Jack | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Ana | Plank | 3 | 30 sn | 33 sn | 36 sn | 38 sn | 20 sn |
| Soğuma | Ayakta yana eğilme | 1 | 20 sn/yan | 20 sn/yan | 20 sn/yan | 20 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P18. Denge ve Günlük Güç (`balance_daily`)

*Sandalye destekli, güvenli başlangıç.* Sandalyeden kalkma, destekli denge ve günlük hareket kalıplarıyla kendine güvenle hareket et.

- **Kimin için:** Güvenli başlamak isteyenler, 50+
- **Hedef:** Denge, Kas geliştirmek · **Seviye:** Başlangıç · **Gereken:** Duvar, Sandalye
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 10 dk, hesaplanan 14–16 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Haftadaki sıra:** A, B, A / B, A, B
- **Haftalık kas seti (1. hafta):** Göğüs 2, Omuz 1, Triceps 1, Ön uyluk 6, Arka uyluk 2, Kalça 8, Baldır 4

**Seans A: Kalk ve dengede kal**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Ayak bileği çevirme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Ana | Sandalyeden kalkma | 2 | 10 | 11 | 12 | 13 | 30 sn |
| Ana | Destekli tek ayak dengesi | 2 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 30 sn |
| Ana | Parmak ucuna yükselme | 2 | 15 | 17 | 18 | 19 | 30 sn |
| Ana | Oturarak yürüyüş | 2 | 30 sn | 33 sn | 36 sn | 38 sn | 30 sn |
| Ana | Tandem duruşu | 2 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 30 sn |
| Soğuma | Oturarak öne eğilme | 1 | 30 sn | 30 sn | 30 sn | 30 sn | 5 sn |
| Soğuma | Diyafram nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

**Seans B: Uzan ve taşı**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Ayak bileği çevirme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Ana | Sandalyeye dokunarak squat | 2 | 10 | 11 | 12 | 13 | 30 sn |
| Ana | Yerden nesne alma | 2 | 8 | 9 | 10 | 10 | 30 sn |
| Ana | Duvar şınavı | 2 | 10 | 11 | 12 | 13 | 30 sn |
| Ana | Destekli tek ayak dengesi | 2 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 30 sn |
| Ana | Topuk-burun yürüyüşü | 2 | 10 | 11 | 12 | 13 | 30 sn |
| Soğuma | Baldır esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Uzun nefes verme | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P19. Sağlam Adımlar (`steady_steps`)

*Dengeyi bir adım öteye taşı.* Tek bacak çalışmaları ve dinamik denge hareketleriyle ilerleyen plan.

- **Kimin için:** Temel dengesi iyi olanlar
- **Hedef:** Denge · **Seviye:** Orta · **Gereken:** Duvar
- **Yapı:** 4 hafta, haftada 3 gün · ekranda yazan süre 12 dk, hesaplanan 16–17 dk · haftalık artış çarpanı 1 → 1.1 → 1.2 → 1.25
- **Erişim:** Premium (ilk seansı ücretsiz denenir)
- **Sorun ya da dikkat:** Side Plank denge programında yabancı duruyor.
- **Haftalık kas seti (1. hafta):** Ön uyluk 6, Kalça 6, Karın-bel 6

**Seans A: Dinamik denge**

| Bölüm | Hareket | Set | H1 | H2 | H3 | H4 | Dinlenme |
|---|---|---|---|---|---|---|---|
| Isınma | Kalça çevirme | 1 | 8/yan | 8/yan | 8/yan | 8/yan | 5 sn |
| Isınma | Ayak bileği çevirme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Ana | Single-Leg Romanian Deadlift | 2 | 6/yan | 7/yan | 7/yan | 8/yan | 30 sn |
| Ana | Saat yönlerine uzanma | 2 | 4/yan | 4/yan | 5/yan | 5/yan | 30 sn |
| Ana | Topuk-burun yürüyüşü | 2 | 10 | 11 | 12 | 13 | 30 sn |
| Ana | Split Squat | 2 | 8/yan | 9/yan | 10/yan | 10/yan | 30 sn |
| Ana | Diz destekli Side Plank | 2 | 20 sn/yan | 22 sn/yan | 24 sn/yan | 25 sn/yan | 30 sn |
| Soğuma | Baldır esnetme | 1 | 30 sn/yan | 30 sn/yan | 30 sn/yan | 30 sn/yan | 5 sn |
| Soğuma | Kutu nefesi | 1 | 60 sn | 60 sn | 60 sn | 60 sn | 5 sn |

### P20. Sabah Açılışı (`morning_opener`)

*Güne hareket ve nefesle başla.* Omurgayı uyandıran, nefesle başlayan beş dakikalık seans.

- **Kimin için:** Herkes
- **Hedef:** Daha iyi duruş, Esneklik · **Seviye:** Başlangıç · **Gereken:** Sandalye
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 4 dk
- **Erişim:** ücretsiz

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Isınma | Diyafram nefesi | 1 | 60 sn | 5 sn |
| Ana | Oturarak kedi-deve | 1 | 10 | 5 sn |
| Ana | Ayakta gövde döndürme | 1 | 8/yan | 5 sn |
| Ana | Kol çevirme | 1 | 30 sn | 5 sn |
| Ana | Kalça çevirme | 1 | 8/yan | 5 sn |

### P21. Masa Başı Molası (`desk_break`)

*Sandalyeden kalkmadan 4 dakika.* Boyun, omuz ve sırt için oturarak yapılan hareketler.

- **Kimin için:** Masa başında çalışanlar
- **Hedef:** Daha iyi duruş · **Seviye:** Başlangıç · **Gereken:** Sandalye
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 4 dk
- **Erişim:** ücretsiz

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Ana | Çeneyi geriye çekme | 1 | 10 | 5 sn |
| Ana | Omuz çevirme | 1 | 30 sn | 5 sn |
| Ana | Oturarak gövde döndürme | 1 | 8/yan | 5 sn |
| Ana | Boyun-omuz esnetme | 1 | 30 sn/yan | 5 sn |
| Ana | El bileği hareketleri | 1 | 30 sn | 5 sn |

### P22. Boyun ve Omuz Molası (`neck_shoulder_break`)

*Üç dakikalık hızlı rahatlama.* Boyun ve omuzlar için kısa hareketlilik molası.

- **Kimin için:** Herkes
- **Hedef:** Daha iyi duruş · **Seviye:** Başlangıç · **Gereken:** ekipman yok
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 3 dk
- **Erişim:** ücretsiz

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Ana | Boynu yana eğme | 1 | 6/yan | 5 sn |
| Ana | Çeneyi geriye çekme | 1 | 10 | 5 sn |
| Ana | Omuz çevirme | 1 | 30 sn | 5 sn |
| Ana | Kürek kemiklerini birbirine yaklaştırma | 1 | 12 | 5 sn |

### P23. Bel ve Kalça Molası (`low_back_hips_break`)

*Ayakta, dört dakika.* Uzun oturmanın ardından kalça ve bel çevresini hareketlendir.

- **Kimin için:** Herkes
- **Hedef:** Daha iyi duruş, Esneklik · **Seviye:** Başlangıç · **Gereken:** Duvar
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 3 dk
- **Erişim:** ücretsiz

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Ana | Kalça çevirme | 1 | 8/yan | 5 sn |
| Ana | Duvarda pelvik tilt | 1 | 12 | 5 sn |
| Ana | Hip Hinge | 1 | 10 | 5 sn |
| Ana | Ayakta ön uyluk esnetme | 1 | 30 sn/yan | 5 sn |

### P24. Nefes Molası (`breath_break`)

*Üç dakika, sadece nefes.* Diyafram nefesi ve uzun nefes verme ile kısa bir sakinleşme molası.

- **Kimin için:** Herkes
- **Hedef:** Esneklik · **Seviye:** Başlangıç · **Gereken:** ekipman yok
- **Yapı:** tek seans, istendiği zaman tekrarlanır · hesaplanan süre 3 dk
- **Erişim:** ücretsiz

| Bölüm | Hareket | Set | Doz | Dinlenme |
|---|---|---|---|---|
| Ana | Diyafram nefesi | 1 | 60 sn | 5 sn |
| Ana | Kutu nefesi | 1 | 60 sn | 5 sn |
| Ana | Uzun nefes verme | 1 | 60 sn | 5 sn |

## 14. Ek C: 11 örnek kişinin planı

Uygulamanın gerçek plan motoru bu kişiler için çalıştırıldı. Hepsi her hedefi tutuyor ve “tam bana göre” diyor. İlk ağırlıkları örnek olarak seçildi (dambılda büyük hareketler 10 kg, omuz itişi ve kol 8 kg, yan omuz ve ters açış 4 kg; halterde 20 kg); sonrakileri motor belirledi. Halterde motor “artır” deyip kilo söylemediğinde kişi 2,5 kg eklemiş sayıldı. Set × tekrar yazılır; “/yan” her taraf için.

### K1. Kas geliştirmek · 20 dk × 3 gün

- **Kişi:** yeni başlıyor, haftada neredeyse hiç hareket etmiyor; ekipman yok
- **Fazlar:** Temel (1.–4. hafta) → Gelişim (5.–10. hafta) → Güçlenme (11.–16. hafta) → Sürdürme (17. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 16–20 dk · **ana bölümde kullanılan farklı hareket:** 17

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Destekli yarım squat 2×10 | Destekli yarım squat 2×15 | Tempo Squat 2×15 | Tempo Squat 2×12 | Tempo Squat 2×12 | Tempo Squat 2×12 | Tempo Squat 2×11 |
| Lunge | Split Squat 2×6/yan | Split Squat 2×12/yan | Reverse Lunge 2×15/yan | Reverse Lunge 2×8/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 2×12/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 2×9/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 2×9/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Duvar şınavı 2×12 | Duvar şınavı 2×15 | Şınav 2×15 (3 sn iniş) | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×13 (3 sn iniş + 1 sn bekle) | Şınav 2×13 (3 sn iniş + 1 sn bekle) |
| Sırt çekişi | – | – | Oturarak havlu çekişi 2×12 | Oturarak havlu çekişi 2×12 | Oturarak havlu çekişi 2×12 | Oturarak havlu çekişi 2×8 | Oturarak havlu çekişi 2×8 |
| Üst sırt | Havluyla izometrik çekiş 2×10 | Havluyla izometrik çekiş 2×12 | – | – | – | – | – |
| Kalça köprüsü | Kalça köprüsü 2×14 | Kalça köprüsü 2×18 | Tek bacakla kalça köprüsü 2×10/yan (3 sn iniş) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×9/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×9/yan (3 sn iniş + 1 sn bekle) |
| Kalçadan eğilme | – | – | – | Yerden nesne alma 2×16 | Yerden nesne alma 2×6 (3 sn iniş + 1 sn bekle) | – | – |

**1. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 16 dk
  - Ana: Destekli yarım squat 2×8; Duvar şınavı 2×8; Kalça köprüsü 2×10; Havluyla izometrik çekiş 2×6; Dead Bug 2×8/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Wall Angel 1×10; Gölge boksu 1×40 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut (bacak, sırt ve omuz)** · 17 dk
  - Ana: Split Squat 2×6/yan; Havluyla izometrik çekiş 2×8; Duvar şınavı 2×10; Kalça köprüsü 2×12; Diz destekli Side Plank 2×20 sn/yan
  - Isınma: Hip Hinge 1×10; Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 19 dk
  - Ana: Destekli yarım squat 2×10; Duvar şınavı 2×12; Kalça köprüsü 2×14; Havluyla izometrik çekiş 2×10; Dead Bug 2×10/yan
  - Isınma: Kalça çevirme 1×8/yan; Ayak bileği çevirme 1×30 sn/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan

**8. hafta**

- **Tüm vücut (bacak, sırt ve omuz)** · 18 dk
  - Ana: Reverse Lunge 2×14/yan; Oturarak havlu çekişi 2×9; Şınav 2×12 (3 sn iniş); Tek bacakla kalça köprüsü 2×6/yan (3 sn iniş)
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 19 dk
  - Ana: Tempo Squat 2×15; Şınav 2×14 (3 sn iniş); Tek bacakla kalça köprüsü 2×8/yan (3 sn iniş); Oturarak havlu çekişi 2×11
  - Isınma: Wall Angel 1×10; Yerinde yürüyüş 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 20 dk
  - Ana: Reverse Lunge 2×15/yan; Oturarak havlu çekişi 2×12; Şınav 2×15 (3 sn iniş); Tek bacakla kalça köprüsü 2×10/yan (3 sn iniş)
  - Isınma: Kol çevirme 1×30 sn; Patenci adımı 1×30 sn · Soğuma: Çocuk pozu 1×45 sn

**16. hafta**

- **Tüm vücut (bacak, sırt ve omuz)** · 20 dk
  - Ana: Reverse Lunge 2×12/yan (3 sn iniş + 1 sn bekle); Oturarak havlu çekişi 2×10; Şınav 2×15 (3 sn iniş + 1 sn bekle); Yerden nesne alma 2×12 (3 sn iniş)
  - Isınma: Hip Hinge 1×10; Patenci adımı 1×30 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 20 dk
  - Ana: Tempo Squat 2×12; Şınav 2×15 (3 sn iniş + 1 sn bekle); Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Oturarak havlu çekişi 2×10
  - Isınma: Kalça çevirme 1×8/yan · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 20 dk
  - Ana: Reverse Lunge 2×12/yan (3 sn iniş + 1 sn bekle); Oturarak havlu çekişi 2×12; Şınav 2×15 (3 sn iniş + 1 sn bekle); Yerden nesne alma 2×6 (3 sn iniş + 1 sn bekle)
  - Isınma: Pelvik tilt 1×12; Gölge boksu 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan

### K2. Kas geliştirmek · 30 dk × 3 gün

- **Kişi:** ara vermiş, haftada 1–2 gün hareketli; dambıl (4–20 kg), sandalye, mat
- **Fazlar:** Temel (1.–2. hafta) → Gelişim (3.–9. hafta) → Güçlenme (10.–16. hafta) → Sürdürme (17. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 18–30 dk · **ana bölümde kullanılan farklı hareket:** 21

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Dambılla sandalyeye squat 3×11, 10 kg | Goblet Squat 3×9, 10 kg | Goblet Squat 3×10, 12 kg | Goblet Squat 3×10, 14 kg | Goblet Squat 3×9, 16 kg | Goblet Squat 3×10, 20 kg | Goblet Squat 3×16, 20 kg |
| Lunge | Split Squat 3×9/yan | Reverse Lunge 3×8/yan | Bulgarian Split Squat 3×12/yan | Bulgarian Split Squat 3×8/yan (3 sn iniş) | Bulgarian Split Squat 2×10/yan (3 sn iniş + 1 sn bekle) | Bulgarian Split Squat 2×12/yan (3 sn iniş + 1 sn bekle) | Bulgarian Split Squat 2×12/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Dizler yerde şınav 3×15 | Ayaklar yüksekte şınav 2×8 | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) |
| Omuz itişi | – | Dumbbell Shoulder Press 2×13, 8 kg | Dumbbell Shoulder Press 3×8, 10 kg | Dumbbell Shoulder Press 2×12, 10 kg | Dumbbell Shoulder Press 2×8, 12 kg | Dumbbell Shoulder Press 2×14, 12 kg | Dumbbell Shoulder Press 2×12, 14 kg |
| Sırt çekişi | Destekli tek kol dambıl row 3×12/yan, 10 kg | Dambılla çekiş 3×15/yan, 10 kg | Dambılla çekiş 3×9/yan, 12 kg | Dambılla çekiş 3×10/yan, 14 kg | Dambılla çekiş 2×12/yan, 16 kg | Dambılla çekiş 2×11/yan, 16 kg (3 sn iniş + 1 sn bekle) | Dambılla çekiş 2×10/yan, 20 kg (3 sn iniş) |
| Kalça köprüsü | Dumbbell Glute Bridge 2×14, 10 kg | – | – | – | – | – | – |
| Kalçadan eğilme | – | Dumbbell Romanian Deadlift 2×11, 10 kg | Dumbbell Romanian Deadlift 2×8, 16 kg | Dumbbell Romanian Deadlift 2×12, 20 kg | Dumbbell Romanian Deadlift 2×8, 20 kg (3 sn iniş) | Dumbbell Romanian Deadlift 2×12, 20 kg (3 sn iniş + 1 sn bekle) | Dumbbell Romanian Deadlift 2×12, 20 kg (3 sn iniş + 1 sn bekle) |
| Yana omuz | Dumbbell Lateral Raise 2×14, 4 kg | – | – | – | – | – | – |

**1. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 29 dk
  - Ana: Dambılla sandalyeye squat 3×10, 10 kg; Dizler yerde şınav 3×12; Dumbbell Glute Bridge 2×12, 10 kg; Destekli tek kol dambıl row 3×10/yan, 10 kg; Dumbbell Lateral Raise 3×12, 4 kg; Dead Bug 2×10/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Gölge boksu 1×40 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut (bacak, sırt ve omuz)** · 29 dk
  - Ana: Split Squat 3×9/yan; Destekli tek kol dambıl row 3×11/yan, 10 kg; Dizler yerde şınav 3×14; Dumbbell Glute Bridge 2×13, 10 kg; Dumbbell Lateral Raise 3×13, 4 kg; Diz destekli Side Plank 2×20 sn/yan
  - Isınma: Hip Hinge 1×10; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 30 dk
  - Ana: Dambılla sandalyeye squat 3×11, 10 kg; Dizler yerde şınav 3×15; Dumbbell Glute Bridge 2×14, 10 kg; Destekli tek kol dambıl row 3×12/yan, 10 kg; Dumbbell Lateral Raise 2×14, 4 kg; Dead Bug 2×12/yan
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan

**8. hafta**

- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Bulgarian Split Squat 3×10/yan; Dambılla çekiş 2×12/yan, 10 kg (3 sn iniş + 1 sn bekle); Dumbbell Shoulder Press 2×18, 8 kg; Dumbbell Romanian Deadlift 2×11, 14 kg; Ayaklar yüksekte şınav 2×8 (3 sn iniş + 1 sn bekle); Diz destekli Side Plank 2×40 sn/yan
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Oturarak kalça esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 29 dk
  - Ana: Goblet Squat 3×10, 12 kg; Ayaklar yüksekte şınav 4×10 (3 sn iniş + 1 sn bekle); Dumbbell Romanian Deadlift 3×12, 14 kg; Dambılla çekiş 3×8/yan, 12 kg; Sandalyede Plank 2×35 sn
  - Isınma: Wall Angel 1×10; Yerinde yürüyüş 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Bulgarian Split Squat 3×12/yan; Dambılla çekiş 3×9/yan, 12 kg; Dumbbell Shoulder Press 3×8, 10 kg; Dumbbell Romanian Deadlift 2×8, 16 kg; Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle); Bird Dog 2×8/yan
  - Isınma: Kol çevirme 1×30 sn; Incline Mountain Climber 1×30 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan

**16. hafta**

- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Bulgarian Split Squat 3×8/yan (3 sn iniş + 1 sn bekle); Dambılla çekiş 2×10/yan, 16 kg; Dumbbell Shoulder Press 2×16, 10 kg; Dumbbell Romanian Deadlift 2×19, 20 kg; Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle); Diz destekli Side Plank 2×40 sn/yan
  - Isınma: Hip Hinge 1×10; Patenci adımı 1×30 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut (bacak, göğüs ve sırt)** · 30 dk
  - Ana: Goblet Squat 3×9, 16 kg; Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle); Dumbbell Romanian Deadlift 3×20, 20 kg; Dambılla çekiş 2×11/yan, 16 kg; Dead Bug 2×15/yan
  - Isınma: Kalça çevirme 1×8/yan; Gölge boksu 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 28 dk
  - Ana: Bulgarian Split Squat 2×10/yan (3 sn iniş + 1 sn bekle); Dambılla çekiş 2×12/yan, 16 kg; Dumbbell Shoulder Press 2×8, 12 kg; Dumbbell Romanian Deadlift 2×8, 20 kg (3 sn iniş); Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle); Diz destekli Side Plank 2×40 sn/yan
  - Isınma: Pelvik tilt 1×12; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan

### K3. Kas geliştirmek · 45 dk × 4 gün

- **Kişi:** düzenli çalışıyor, haftada 3+ gün; dambıl (4–20 kg), bant, sandalye, mat
- **Fazlar:** Temel (1.–2. hafta) → Gelişim (3.–9. hafta) → Güçlenme (10.–16. hafta) → Sürdürme (17. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 26–45 dk · **ana bölümde kullanılan farklı hareket:** 31

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Goblet Squat 4×10, 10 kg | Goblet Squat 5×12, 10 kg | Goblet Squat 5×10, 12 kg | Goblet Squat 5×8, 14 kg | Goblet Squat 5×11, 14 kg | Goblet Squat 5×10, 16 kg | Goblet Squat 5×9, 20 kg |
| Lunge | Dumbbell Reverse Lunge 4×9/yan, 10 kg | Dumbbell Reverse Lunge 5×9/yan, 12 kg | Dumbbell Reverse Lunge 5×10/yan, 14 kg | Dumbbell Reverse Lunge 5×6/yan, 20 kg | Dumbbell Reverse Lunge 4×12/yan, 20 kg | Dumbbell Reverse Lunge 3×10/yan, 20 kg (3 sn iniş) | Dumbbell Reverse Lunge 3×10/yan, 20 kg (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Dumbbell Floor Press 4×11, 10 kg | Dumbbell Floor Press 5×8, 12 kg | Dumbbell Floor Press 5×14, 12 kg | Dumbbell Floor Press 5×12, 14 kg | Dumbbell Floor Press 5×11, 16 kg | Dumbbell Floor Press 5×8, 20 kg | Dumbbell Floor Press 5×16, 20 kg |
| Omuz itişi | Dumbbell Shoulder Press 3×11, 8 kg | Dumbbell Shoulder Press 4×17, 8 kg | Dumbbell Shoulder Press 3×12, 10 kg | Dumbbell Shoulder Press 4×9, 12 kg | Dumbbell Shoulder Press 4×15, 12 kg | Dumbbell Shoulder Press 3×8, 16 kg | Dumbbell Shoulder Press 3×16, 16 kg |
| Sırt çekişi | Dambılla çekiş 4×10/yan, 10 kg | Dambılla çekiş 5×13/yan, 10 kg | Dambılla çekiş 5×8/yan, 10 kg (3 sn iniş) | Dambılla çekiş 5×11/yan, 10 kg (3 sn iniş) | Dambılla çekiş 5×9/yan, 10 kg (3 sn iniş + 1 sn bekle) | Dambılla çekiş 5×8/yan, 12 kg | Dambılla çekiş 5×12/yan, 12 kg |
| Üst sırt | Dumbbell Reverse Fly 4×13, 4 kg | Dumbbell Reverse Fly 5×19, 4 kg | Dumbbell Reverse Fly 5×14, 4 kg (3 sn iniş) | Dumbbell Reverse Fly 5×10, 6 kg | Dumbbell Reverse Fly 5×16, 6 kg | Dumbbell Reverse Fly 5×13, 6 kg (3 sn iniş) | Dumbbell Reverse Fly 5×11, 8 kg |
| Kalça köprüsü | Tek bacakla kalça köprüsü 3×9/yan | Tek bacakla kalça köprüsü 2×15/yan | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş) | Tek bacakla kalça köprüsü 3×10/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 3×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) |
| Kalçadan eğilme | Dumbbell Romanian Deadlift 4×11, 10 kg | Dumbbell Romanian Deadlift 5×11, 12 kg | Dumbbell Romanian Deadlift 5×12, 14 kg | Dumbbell Romanian Deadlift 5×8, 20 kg | Dumbbell Romanian Deadlift 5×14, 20 kg | Dumbbell Romanian Deadlift 5×9, 20 kg (3 sn iniş) | Dumbbell Romanian Deadlift 5×12, 20 kg (3 sn iniş + 1 sn bekle) |
| Biceps | Resistance Band Biceps Curl 3×16 | Resistance Band Biceps Curl 3×18 (3 sn iniş) | Concentration Curl 3×14/yan, 8 kg | Dumbbell Biceps Curl 3×17, 8 kg | Hammer Curl 3×17, 8 kg | Resistance Band Biceps Curl 3×20 (3 sn iniş) | Concentration Curl 3×9/yan, 8 kg (3 sn iniş) |
| Triceps | Lying Dumbbell Triceps Extension 3×11, 8 kg | Lying Dumbbell Triceps Extension 3×15, 8 kg | Lying Dumbbell Triceps Extension 3×8, 10 kg | – | – | Lying Dumbbell Triceps Extension 3×9, 12 kg | Lying Dumbbell Triceps Extension 3×15, 12 kg |
| Yana omuz | Dumbbell Lateral Raise 3×13, 4 kg | Dumbbell Lateral Raise 3×17, 4 kg | Dumbbell Lateral Raise 3×20, 4 kg | Dumbbell Lateral Raise 3×12, 4 kg (3 sn iniş) | Dumbbell Lateral Raise 3×11, 4 kg (3 sn iniş + 1 sn bekle) | Dumbbell Lateral Raise 3×10, 6 kg | Dumbbell Lateral Raise 3×14, 6 kg |
| Baldır | Parmak ucuna yükselme 3×16 | Parmak ucuna yükselme 4×18 (3 sn iniş) | Dambılla parmak ucuna yükselme 4×14, 12 kg | Parmak ucuna yükselme 3×16 (3 sn iniş) | Dambılla parmak ucuna yükselme 3×13, 12 kg | Parmak ucuna yükselme 4×20 (3 sn iniş) | Dambılla parmak ucuna yükselme 4×15, 12 kg |

**1. hafta**

- **Üst vücut (göğüs, sırt ve kollar)** · 36 dk
  - Ana: Dumbbell Floor Press 4×10, 10 kg; Dambılla çekiş 4×10/yan, 10 kg; Dumbbell Shoulder Press 2×10, 8 kg; Dumbbell Reverse Fly 2×12, 4 kg; Hammer Curl 2×12, 8 kg; Lying Dumbbell Triceps Extension 2×10, 8 kg; Dumbbell Lateral Raise 2×12, 4 kg; Pallof Press 2×13/yan
  - Isınma: Çeneyi geriye çekme 1×10; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Alt vücut (ön bacak ve kalça)** · 37 dk
  - Ana: Goblet Squat 4×10, 10 kg; Dumbbell Romanian Deadlift 4×10, 10 kg; Dumbbell Reverse Lunge 3×8/yan, 10 kg; Dambılla parmak ucuna yükselme 3×14, 10 kg; Yan yatarak bacak açma 2×14/yan; Plank 2×30 sn; Pallof Press 2×15/yan
  - Isınma: Hip Hinge 1×10; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Üst vücut (omuz, sırt ve kollar)** · 40 dk
  - Ana: Dumbbell Shoulder Press 3×11, 8 kg; Dumbbell Reverse Fly 4×13, 4 kg; Dumbbell Floor Press 4×11, 10 kg; Dumbbell Lateral Raise 3×13, 4 kg; Resistance Band Biceps Curl 3×16; Lying Dumbbell Triceps Extension 3×11, 8 kg; Sırtüstü bacak kaldırma 2×13; Bicycle Crunch 2×13/yan
  - Isınma: Kürek kemiklerini birbirine yaklaştırma 1×12; Step Jack 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Alt vücut (arka bacak ve kalça)** · 37 dk
  - Ana: Dumbbell Romanian Deadlift 4×11, 10 kg; Dumbbell Reverse Lunge 4×9/yan, 10 kg; Tek bacakla kalça köprüsü 3×9/yan; Parmak ucuna yükselme 3×16; Diz destekli Side Plank 2×20 sn/yan; Plank 2×35 sn; Ayakta diz çekme 3×30 sn/yan
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan

**8. hafta**

- **Üst vücut (göğüs, sırt ve kollar)** · 42 dk
  - Ana: Dumbbell Floor Press 5×13, 12 kg; Dambılla çekiş 5×8/yan, 10 kg (3 sn iniş); Dumbbell Shoulder Press 2×11, 10 kg; Dumbbell Reverse Fly 2×13, 4 kg (3 sn iniş); Concentration Curl 3×13/yan, 8 kg; Lying Dumbbell Triceps Extension 3×8, 10 kg
  - Isınma: Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (ön bacak ve kalça)** · 40 dk
  - Ana: Goblet Squat 5×10, 12 kg; Dumbbell Romanian Deadlift 5×11, 14 kg; Dumbbell Reverse Lunge 2×9/yan, 14 kg; Dambılla parmak ucuna yükselme 4×13, 12 kg; Plank 2×60 sn; Dead Bug 2×15/yan; Mountain Climber 3×40 sn
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Üst vücut (omuz, sırt ve kollar)** · 44 dk
  - Ana: Dumbbell Shoulder Press 3×12, 10 kg; Dumbbell Reverse Fly 5×14, 4 kg (3 sn iniş); Dumbbell Floor Press 5×14, 12 kg; Dumbbell Lateral Raise 3×20, 4 kg; Concentration Curl 3×14/yan, 8 kg; Sırtüstü bacak kaldırma 2×18
  - Isınma: Yan yatışta gövde rotasyonu 1×8/yan; Incline Mountain Climber 1×30 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (arka bacak ve kalça)** · 44 dk
  - Ana: Dumbbell Romanian Deadlift 5×12, 14 kg; Dumbbell Reverse Lunge 5×10/yan, 14 kg; Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş); Dambılla parmak ucuna yükselme 4×14, 12 kg; Shoulder Tap 2×15/yan; Plank 2×60 sn; Diz destekli Side Plank 2×35 sn/yan
  - Isınma: Kalça çevirme 1×8/yan; Patenci adımı 1×30 sn · Soğuma: Çocuk pozu 1×45 sn

**16. hafta**

- **Üst vücut (göğüs, sırt ve kollar)** · 43 dk
  - Ana: Dumbbell Floor Press 5×10, 16 kg; Dambılla çekiş 5×9/yan, 10 kg (3 sn iniş + 1 sn bekle); Dumbbell Shoulder Press 3×14, 12 kg; Dumbbell Reverse Fly 3×15, 6 kg; Hammer Curl 3×16, 8 kg
  - Isınma: Boyun döndürme 1×6/yan; Patenci adımı 1×30 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (ön bacak ve kalça)** · 40 dk
  - Ana: Goblet Squat 5×11, 14 kg; Dumbbell Romanian Deadlift 5×13, 20 kg; Dumbbell Reverse Lunge 3×11/yan, 20 kg; Dambılla parmak ucuna yükselme 4×12, 12 kg; Dead Bug 2×15/yan; Oturarak yürüyüş 2×35 sn
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Gölge boksu 1×40 sn · Soğuma: Oturarak kalça esnetme 1×30 sn/yan
- **Üst vücut (omuz, sırt ve kollar)** · 42 dk
  - Ana: Dumbbell Shoulder Press 4×15, 12 kg; Dumbbell Reverse Fly 5×16, 6 kg; Dumbbell Floor Press 5×11, 16 kg; Dumbbell Lateral Raise 3×11, 4 kg (3 sn iniş + 1 sn bekle); Hammer Curl 3×17, 8 kg; Sırtüstü bacak kaldırma 2×20
  - Isınma: Kol çevirme 1×30 sn; Gölge boksu 1×40 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (arka bacak ve kalça)** · 43 dk
  - Ana: Dumbbell Romanian Deadlift 5×14, 20 kg; Dumbbell Reverse Lunge 4×12/yan, 20 kg; Tek bacakla kalça köprüsü 3×12/yan (3 sn iniş + 1 sn bekle); Dambılla parmak ucuna yükselme 3×13, 12 kg; Shoulder Tap 2×12/yan; Dead Bug 2×15/yan
  - Isınma: Kalça çevirme 1×8/yan; Gölge boksu 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan

### K4. Kilo vermek + kas · 30 dk × 3 gün

- **Kişi:** yeni başlıyor, neredeyse hiç hareket etmiyor; ekipman yok; 95 kg → 80 kg
- **Fazlar:** Temel (1.–4. hafta) → Gelişim (5.–15. hafta) → Güçlenme (16.–26. hafta) → Sürdürme (27. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 20–30 dk · **ana bölümde kullanılan farklı hareket:** 23

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Destekli yarım squat 2×12 | Destekli yarım squat 2×15 | Tempo Squat 3×15 | Tempo Squat 3×15 | Tempo Squat 3×15 | Tempo Squat 3×15 | Tempo Squat 3×15 |
| Lunge | Split Squat 2×8/yan | Split Squat 2×12/yan | Reverse Lunge 2×14/yan | Reverse Lunge 2×12/yan (3 sn iniş) | Reverse Lunge 3×12/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 3×12/yan (3 sn iniş + 1 sn bekle) | Reverse Lunge 3×12/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Duvar şınavı 2×14 | Duvar şınavı 2×15 | Şınav 3×12 (3 sn iniş + 1 sn bekle) | Şınav 3×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) | Şınav 2×15 (3 sn iniş + 1 sn bekle) |
| Üst sırt | Havluyla izometrik çekiş 2×12 | Havluyla izometrik çekiş 2×12 | Y-T-W egzersizi 3×9 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 3×9 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle) |
| Kalça köprüsü | Kalça köprüsü 2×16 | Kalça köprüsü 2×18 | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) | Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle) |
| Baldır | Parmak ucuna yükselme 2×15 | Parmak ucuna yükselme 2×20 | Parmak ucuna yükselme 2×20 (3 sn iniş) | Parmak ucuna yükselme 2×20 (3 sn iniş + 1 sn bekle) | Parmak ucuna yükselme 2×20 (3 sn iniş + 1 sn bekle) | Parmak ucuna yükselme 2×20 (3 sn iniş + 1 sn bekle) | – |

**1. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 20 dk
  - Ana: Destekli yarım squat 2×10; Duvar şınavı 2×10; Kalça köprüsü 2×12; Havluyla izometrik çekiş 2×8; Dead Bug 2×8/yan; Yerinde yürüyüş 2×20 sn
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Wall Angel 1×10; Gölge boksu 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan; Çocuk pozu 1×45 sn
- **Tüm vücut kuvvet devresi** · 21 dk
  - Ana: Destekli yarım squat 2×12; Duvar şınavı 2×12; Patenci adımı 3×20 sn; Kalça köprüsü 2×14; Havluyla izometrik çekiş 2×10; Duvarda Plank 2×20 sn; Gölge boksu 2×20 sn; Yerinde yürüyüş 2×20 sn
  - Isınma: Hip Hinge 1×10; Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Çocuk pozu 1×45 sn; Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 24 dk
  - Ana: Split Squat 2×8/yan; Havluyla izometrik çekiş 2×12; Duvar şınavı 2×14; Kalça köprüsü 2×16; Parmak ucuna yükselme 2×15; Bird Dog 2×8/yan
  - Isınma: Kalça çevirme 1×8/yan; Ayak bileği çevirme 1×30 sn/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan; Kapıda göğüs esnetme 1×30 sn/yan

**8. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 30 dk
  - Ana: Tempo Squat 2×15; Şınav 3×15 (3 sn iniş); Tek bacakla kalça köprüsü 2×8/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 3×8 (3 sn iniş + 1 sn bekle); Parmak ucuna yükselme 2×20 (3 sn iniş); Plank 2×45 sn
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 30 dk
  - Ana: Tempo Squat 3×15; Şınav 4×10 (3 sn iniş + 1 sn bekle); Patenci sıçrayışı 2×30 sn; Tek bacakla kalça köprüsü 3×10/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 3×9 (3 sn iniş + 1 sn bekle); Plank 2×50 sn; Gölge boksu 2×30 sn
  - Isınma: Wall Angel 1×10; Yerinde yürüyüş 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Reverse Lunge 2×14/yan; Y-T-W egzersizi 3×9 (3 sn iniş + 1 sn bekle); Şınav 3×12 (3 sn iniş + 1 sn bekle); Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Bird Dog 2×14/yan; Jumping Jack 2×30 sn
  - Isınma: Kol çevirme 1×30 sn; Patenci adımı 1×30 sn · Soğuma: Çocuk pozu 1×45 sn

**16. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 29 dk
  - Ana: Tempo Squat 2×15; Şınav 2×15 (3 sn iniş + 1 sn bekle); Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle); Parmak ucuna yükselme 2×20 (3 sn iniş + 1 sn bekle); Plank 2×60 sn
  - Isınma: Hip Hinge 1×10; Patenci adımı 1×30 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 29 dk
  - Ana: Tempo Squat 3×15; Şınav 3×15 (3 sn iniş + 1 sn bekle); Jumping Jack 2×40 sn; Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle); Dead Bug 2×15/yan; Yerinde yürüyüş 2×40 sn
  - Isınma: Kalça çevirme 1×8/yan; Gölge boksu 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Reverse Lunge 3×12/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle); Şınav 2×15 (3 sn iniş + 1 sn bekle); Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Diz destekli Side Plank 2×40 sn/yan
  - Isınma: Pelvik tilt 1×12; Gölge boksu 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan

### K5. Kilo vermek + kas · 30 dk × 4 gün

- **Kişi:** ara vermiş, haftada 1–2 gün hareketli; dambıl (4–20 kg), sandalye, mat; 95 kg → 82 kg
- **Fazlar:** Temel (1.–2. hafta) → Gelişim (3.–14. hafta) → Güçlenme (15.–26. hafta) → Sürdürme (27. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 17–30 dk · **ana bölümde kullanılan farklı hareket:** 40

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Dambılla sandalyeye squat 3×15, 10 kg | Goblet Squat 3×11, 12 kg | Goblet Squat 3×14, 14 kg | Goblet Squat 2×11, 20 kg | Goblet Squat 3×20, 20 kg | Goblet Squat 2×10, 20 kg (3 sn iniş + 1 sn bekle) | Goblet Squat 3×15, 20 kg (3 sn iniş + 1 sn bekle) |
| Lunge | Split Squat 2×10/yan | Split Squat 3×12/yan | Reverse Lunge 3×10/yan | Bulgarian Split Squat 3×8/yan | Bulgarian Split Squat 3×14/yan | Bulgarian Split Squat 2×8/yan (3 sn iniş) | Bulgarian Split Squat 3×12/yan (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Dizler yerde şınav 3×15 | Ayaklar yüksekte şınav 3×12 (3 sn iniş) | Ayaklar yüksekte şınav 4×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×8 (3 sn iniş + 1 sn bekle) | Ayaklar yüksekte şınav 2×12 (3 sn iniş + 1 sn bekle) |
| Omuz itişi | – | – | – | Dumbbell Shoulder Press 3×12, 8 kg | Dumbbell Shoulder Press 2×15, 8 kg | Dumbbell Shoulder Press 2×10, 8 kg | Dumbbell Shoulder Press 2×11, 10 kg |
| Sırt çekişi | Destekli tek kol dambıl row 2×15/yan, 10 kg | Dambılla çekiş 3×15/yan, 10 kg | Dambılla çekiş 3×10/yan, 10 kg (3 sn iniş + 1 sn bekle) | Dambılla çekiş 3×10/yan, 12 kg | Dambılla çekiş 3×10/yan, 12 kg (3 sn iniş) | Dambılla çekiş 2×10/yan, 12 kg (3 sn iniş + 1 sn bekle) | Dambılla çekiş 2×12/yan, 14 kg |
| Üst sırt | Yüzüstü dirsek çekişi 2×13 | Yüzüstü dirsek çekişi 4×15 | Y-T-W egzersizi 4×8 | Y-T-W egzersizi 3×6 (3 sn iniş) | Y-T-W egzersizi 4×9 (3 sn iniş) | Y-T-W egzersizi 3×6 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle) |
| Kalça köprüsü | Dumbbell Glute Bridge 2×17, 10 kg | – | – | – | – | – | – |
| Kalçadan eğilme | – | Dumbbell Romanian Deadlift 2×11, 10 kg | Dumbbell Romanian Deadlift 2×14, 12 kg | Dumbbell Romanian Deadlift 2×11, 16 kg | Dumbbell Romanian Deadlift 2×14, 20 kg | Dumbbell Romanian Deadlift 2×10, 20 kg (3 sn iniş) | Dumbbell Romanian Deadlift 2×15, 20 kg (3 sn iniş + 1 sn bekle) |
| Baldır | Dambılla parmak ucuna yükselme 2×18, 10 kg | – | – | – | – | – | – |

**1. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 25 dk
  - Ana: Dambılla sandalyeye squat 2×13, 10 kg; Dizler yerde şınav 2×13; Dumbbell Glute Bridge 2×15, 10 kg; Destekli tek kol dambıl row 2×13/yan, 10 kg; Yüzüstü dirsek çekişi 2×13; Dead Bug 2×10/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Gölge boksu 1×40 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut kuvvet devresi** · 27 dk
  - Ana: Dambılla sandalyeye squat 3×14, 10 kg; Dizler yerde şınav 3×15; Incline Mountain Climber 3×30 sn; Dumbbell Glute Bridge 2×16, 10 kg; Destekli tek kol dambıl row 3×14/yan, 10 kg; Duvarda Plank 2×20 sn; Patenci adımı 3×30 sn; Gölge boksu 3×30 sn
  - Isınma: Hip Hinge 1×10; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 25 dk
  - Ana: Split Squat 2×10/yan; Destekli tek kol dambıl row 2×15/yan, 10 kg; Dizler yerde şınav 2×15; Dumbbell Glute Bridge 2×17, 10 kg; Dambılla parmak ucuna yükselme 2×18, 10 kg; Destekli Standing Bird Dog 2×8/yan
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Kondisyon aralıkları** · 26 dk
  - Ana: Dambılla sandalyeye squat 3×15, 10 kg; Dizler yerde şınav 3×15; Incline Mountain Climber 3×30 sn; Gölge boksu 3×30 sn; Step Jack 3×30 sn; Dead Bug 2×12/yan
  - Isınma: Pelvik tilt 1×12; Patenci adımı 1×30 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan

**8. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 30 dk
  - Ana: Goblet Squat 3×12, 14 kg; Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle); Dumbbell Romanian Deadlift 3×12, 12 kg; Dambılla çekiş 2×15/yan, 10 kg (3 sn iniş); Sandalyede Plank 2×45 sn
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Oturarak kalça esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 29 dk
  - Ana: Goblet Squat 3×13, 14 kg; Ayaklar yüksekte şınav 4×12 (3 sn iniş + 1 sn bekle); Patenci sıçrayışı 3×40 sn; Dumbbell Romanian Deadlift 3×13, 12 kg; Y-T-W egzersizi 4×8; Sandalyede Plank 2×50 sn; Mountain Climber 3×40 sn; Gölge boksu 3×40 sn
  - Isınma: Wall Angel 1×10; Yerinde yürüyüş 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Reverse Lunge 3×10/yan; Dambılla çekiş 3×10/yan, 10 kg (3 sn iniş + 1 sn bekle); Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle); Dumbbell Romanian Deadlift 2×14, 12 kg; Bird Dog 2×10/yan
  - Isınma: Kol çevirme 1×30 sn; Incline Mountain Climber 1×30 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Kondisyon aralıkları** · 29 dk
  - Ana: Goblet Squat 3×14, 14 kg; Ayaklar yüksekte şınav 4×12 (3 sn iniş + 1 sn bekle); Patenci sıçrayışı 3×40 sn; Gölge boksu 3×40 sn; Jumping Jack 3×40 sn; Sandalyede Plank 2×55 sn
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Çocuk pozu 1×45 sn

**16. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 29 dk
  - Ana: Goblet Squat 3×18, 20 kg; Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle); Dumbbell Romanian Deadlift 3×12, 20 kg; Dambılla çekiş 2×15/yan, 12 kg; Dead Bug 2×10/yan
  - Isınma: Hip Hinge 1×10; Patenci adımı 1×30 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut kuvvet devresi** · 30 dk
  - Ana: Goblet Squat 3×19, 20 kg; Ayaklar yüksekte şınav 4×12 (3 sn iniş + 1 sn bekle); Gölge boksu 3×40 sn; Dumbbell Romanian Deadlift 3×13, 20 kg; Y-T-W egzersizi 4×9 (3 sn iniş); Dead Bug 2×12/yan; Step-Back Burpee 3×12
  - Isınma: Kalça çevirme 1×8/yan; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Bulgarian Split Squat 3×14/yan; Dambılla çekiş 3×10/yan, 12 kg (3 sn iniş); Dumbbell Shoulder Press 2×15, 8 kg; Dumbbell Romanian Deadlift 2×14, 20 kg; Shoulder Tap 2×12/yan
  - Isınma: Pelvik tilt 1×12; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Kondisyon aralıkları** · 29 dk
  - Ana: Goblet Squat 3×20, 20 kg; Ayaklar yüksekte şınav 3×12 (3 sn iniş + 1 sn bekle); Gölge boksu 3×40 sn; Jumping Jack 3×40 sn; Patenci sıçrayışı 3×40 sn; Bird Dog 2×15/yan
  - Isınma: Kalça çevirme 1×8/yan; Incline Mountain Climber 1×30 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan

### K6. Kas geliştirmek · 45 dk × 5 gün

- **Kişi:** düzenli çalışıyor, haftada 3+ gün; halter, dambıl (4–20 kg), sandalye, mat
- **Fazlar:** Temel (1.–2. hafta) → Gelişim (3.–9. hafta) → Güçlenme (10.–16. hafta) → Sürdürme (17. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 26–45 dk · **ana bölümde kullanılan farklı hareket:** 47

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Goblet Squat 3×10, 10 kg | Goblet Squat 3×12, 10 kg | Goblet Squat 3×10, 12 kg | Goblet Squat 4×8, 14 kg | Goblet Squat 4×11, 14 kg | Goblet Squat 3×10, 16 kg | Goblet Squat 3×9, 20 kg |
| Lunge | Dumbbell Reverse Lunge 3×10/yan, 10 kg | Dumbbell Reverse Lunge 2×8/yan, 14 kg | Dumbbell Reverse Lunge 2×7/yan, 20 kg | Dumbbell Reverse Lunge 4×6/yan, 20 kg (3 sn iniş) | Dumbbell Reverse Lunge 4×10/yan, 20 kg (3 sn iniş + 1 sn bekle) | Dumbbell Reverse Lunge 3×10/yan, 20 kg (3 sn iniş + 1 sn bekle) | Dumbbell Reverse Lunge 3×10/yan, 20 kg (3 sn iniş + 1 sn bekle) |
| Göğüs itişi | Dumbbell Floor Press 4×12, 10 kg | Dumbbell Floor Press 5×12, 12 kg | Dumbbell Floor Press 5×13, 14 kg | Dumbbell Floor Press 5×15, 16 kg | Dumbbell Floor Press 5×13, 20 kg | Dumbbell Floor Press 5×12, 20 kg (3 sn iniş) | Dumbbell Floor Press 5×12, 20 kg (3 sn iniş + 1 sn bekle) |
| Omuz itişi | Dumbbell Shoulder Press 3×12, 8 kg | Dumbbell Shoulder Press 3×10, 10 kg | Dumbbell Shoulder Press 3×10, 12 kg | Dumbbell Shoulder Press 4×11, 14 kg | Dumbbell Shoulder Press 4×13, 16 kg | Dumbbell Shoulder Press 3×14, 20 kg | Dumbbell Shoulder Press 3×8, 20 kg (3 sn iniş + 1 sn bekle) |
| Sırt çekişi | Dambılla çekiş 3×11/yan, 10 kg | Dambılla çekiş 4×9/yan, 10 kg (3 sn iniş) | Dambılla çekiş 4×10/yan, 10 kg (3 sn iniş + 1 sn bekle) | Dambılla çekiş 4×13/yan, 12 kg | Dambılla çekiş 4×14/yan, 14 kg | Dambılla çekiş 4×11/yan, 16 kg (3 sn iniş) | Dambılla çekiş 4×13/yan, 20 kg |
| Üst sırt | Dumbbell Reverse Fly 3×13, 4 kg | Dumbbell Reverse Fly 4×19, 4 kg | Dumbbell Reverse Fly 4×14, 4 kg (3 sn iniş) | Dumbbell Reverse Fly 3×13, 4 kg (3 sn iniş + 1 sn bekle) | Dumbbell Reverse Fly 3×11, 6 kg | Dumbbell Reverse Fly 2×15, 6 kg | Dumbbell Reverse Fly 2×19, 6 kg |
| Kalça köprüsü | Barbell Glute Bridge 3×11, 20 kg | Barbell Glute Bridge 2×11, 22.5 kg | Barbell Glute Bridge 2×12, 25 kg | Barbell Glute Bridge 2×11, 27.5 kg | Barbell Glute Bridge 2×9, 30 kg | Barbell Glute Bridge 2×8, 32.5 kg | Barbell Glute Bridge 2×12, 32.5 kg |
| Kalçadan eğilme | Barbell Romanian Deadlift 2×9, 20 kg | Barbell Romanian Deadlift 4×6, 25 kg | Barbell Romanian Deadlift 5×9, 27.5 kg | Barbell Romanian Deadlift 4×10, 30 kg | Barbell Romanian Deadlift 5×6, 35 kg | Barbell Romanian Deadlift 4×8, 40 kg | Barbell Romanian Deadlift 4×10, 45 kg |
| Biceps | Barbell Biceps Curl 3×11, 20 kg | Barbell Biceps Curl 4×11, 22.5 kg | Barbell Biceps Curl 4×12, 25 kg | Barbell Biceps Curl 3×8, 30 kg | Barbell Biceps Curl 4×9, 32.5 kg | Barbell Biceps Curl 4×12, 35 kg | Barbell Biceps Curl 4×10, 40 kg |
| Triceps | Lying Dumbbell Triceps Extension 3×10, 8 kg | Lying Dumbbell Triceps Extension 3×13, 8 kg | Lying Dumbbell Triceps Extension 3×15, 8 kg | – | – | Lying Dumbbell Triceps Extension 3×12, 8 kg | Lying Dumbbell Triceps Extension 3×16, 8 kg |
| Yana omuz | Dumbbell Lateral Raise 2×13, 4 kg | Dumbbell Lateral Raise 3×19, 4 kg | Dumbbell Lateral Raise 3×14, 4 kg (3 sn iniş) | Dumbbell Lateral Raise 3×12, 4 kg (3 sn iniş + 1 sn bekle) | Dumbbell Lateral Raise 3×11, 4 kg (3 sn iniş + 1 sn bekle) | Dumbbell Lateral Raise 3×14, 6 kg | Dumbbell Lateral Raise 3×11, 6 kg (3 sn iniş) |
| Baldır | Parmak ucuna yükselme 3×16 | Parmak ucuna yükselme 4×18 (3 sn iniş) | Dambılla parmak ucuna yükselme 4×14, 12 kg | Parmak ucuna yükselme 4×16 (3 sn iniş) | Dambılla parmak ucuna yükselme 4×13, 12 kg | Parmak ucuna yükselme 4×14 (3 sn iniş + 1 sn bekle) | Dambılla parmak ucuna yükselme 4×15, 12 kg |

**1. hafta**

- **Üst vücut (göğüs, sırt ve kollar)** · 37 dk
  - Ana: Dumbbell Floor Press 4×10, 10 kg; Dambılla çekiş 3×10/yan, 10 kg; Dumbbell Shoulder Press 3×10, 8 kg; Dumbbell Reverse Fly 3×12, 4 kg; Barbell Biceps Curl 3×10, 20 kg; Lying Dumbbell Triceps Extension 3×10, 8 kg; Dumbbell Lateral Raise 3×12, 4 kg
  - Isınma: Çeneyi geriye çekme 1×10; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Alt vücut (ön bacak ve kalça)** · 37 dk
  - Ana: Goblet Squat 3×10, 10 kg; Barbell Glute Bridge 2×10, 20 kg; Dumbbell Reverse Lunge 2×8/yan, 10 kg; Barbell Romanian Deadlift 2×8, 20 kg; Dambılla parmak ucuna yükselme 3×14, 10 kg; Plank 2×30 sn; Gölge boksu 3×30 sn; Ayakta diz çekme 3×30 sn/yan; Kalça önü esnetme 2×30 sn/yan
  - Isınma: Hip Hinge 1×10; Kalça çevirme 1×8/yan; Step Jack 1×40 sn · Soğuma: Çocuk pozu 1×45 sn; Baldır esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 39 dk
  - Ana: Dumbbell Reverse Lunge 2×9/yan, 10 kg; Dambılla çekiş 3×11/yan, 10 kg; Dumbbell Shoulder Press 3×11, 8 kg; Dumbbell Floor Press 3×11, 10 kg; Parmak ucuna yükselme 3×16; Destekli Standing Bird Dog 2×8/yan; Step-Back Burpee 3×10; Mountain Climber 3×30 sn
  - Isınma: Kalça çevirme 1×8/yan; Step Jack 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Üst vücut (omuz, sırt ve kollar)** · 37 dk
  - Ana: Dumbbell Shoulder Press 3×12, 8 kg; Dumbbell Reverse Fly 3×13, 4 kg; Dumbbell Floor Press 4×12, 10 kg; Dumbbell Lateral Raise 2×13, 4 kg; Barbell Biceps Curl 3×11, 20 kg; Yerinde yürüyüş 3×30 sn; Patenci adımı 3×30 sn; Boynu yana eğme 2×6/yan; Kapıda göğüs esnetme 2×30 sn/yan
  - Isınma: Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (arka bacak ve kalça)** · 37 dk
  - Ana: Barbell Glute Bridge 3×11, 20 kg; Dumbbell Reverse Lunge 3×10/yan, 10 kg; Barbell Romanian Deadlift 2×9, 20 kg; Diz destekli Side Plank 2×20 sn/yan; Oturarak yürüyüş 3×30 sn; Mountain Climber 3×30 sn; Gölge boksu 3×30 sn; Kalça çevirme 2×8/yan; Baldır esnetme 2×30 sn/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Pelvik tilt 1×12; Yerinde yürüyüş 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan; Kalça önü esnetme 1×30 sn/yan

**8. hafta**

- **Üst vücut (göğüs, sırt ve kollar)** · 42 dk
  - Ana: Dumbbell Floor Press 5×11, 14 kg; Dambılla çekiş 4×9/yan, 10 kg (3 sn iniş + 1 sn bekle); Dumbbell Shoulder Press 2×8, 12 kg; Dumbbell Reverse Fly 3×13, 4 kg (3 sn iniş); Barbell Biceps Curl 3×11, 25 kg; Dumbbell Lateral Raise 3×13, 4 kg (3 sn iniş)
  - Isınma: Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (ön bacak ve kalça)** · 38 dk
  - Ana: Goblet Squat 3×10, 12 kg; Barbell Glute Bridge 3×11, 25 kg; Dumbbell Reverse Lunge 2×10/yan, 16 kg; Barbell Romanian Deadlift 2×7, 27.5 kg; Dambılla parmak ucuna yükselme 4×13, 12 kg; Plank 3×45 sn; Mountain Climber 3×40 sn; Gölge boksu 3×40 sn; Baldır esnetme 1×30 sn/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 41 dk
  - Ana: Dumbbell Reverse Lunge 3×6/yan, 20 kg; Dambılla çekiş 4×10/yan, 10 kg (3 sn iniş + 1 sn bekle); Dumbbell Shoulder Press 3×9, 12 kg; Barbell Romanian Deadlift 3×8, 27.5 kg; Dumbbell Floor Press 2×12, 14 kg; Bird Dog 2×10/yan; Oturarak yürüyüş 2×60 sn
  - Isınma: Kol çevirme 1×30 sn; Incline Mountain Climber 1×30 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan
- **Üst vücut (omuz, sırt ve kollar)** · 43 dk
  - Ana: Dumbbell Shoulder Press 3×10, 12 kg; Dumbbell Reverse Fly 4×14, 4 kg (3 sn iniş); Dumbbell Floor Press 5×13, 14 kg; Dumbbell Lateral Raise 3×14, 4 kg (3 sn iniş); Lying Dumbbell Triceps Extension 3×15, 8 kg; Barbell Biceps Curl 4×12, 25 kg; Gölge boksu 3×40 sn
  - Isınma: Çeneyi geriye çekme 1×10; Patenci adımı 1×30 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Alt vücut (arka bacak ve kalça)** · 39 dk
  - Ana: Barbell Glute Bridge 2×12, 25 kg; Dumbbell Reverse Lunge 2×7/yan, 20 kg; Barbell Romanian Deadlift 5×9, 27.5 kg; Dambılla parmak ucuna yükselme 4×14, 12 kg; Diz destekli Side Plank 3×35 sn/yan; Burpee 3×8; Mountain Climber 3×40 sn; Hip Hinge 1×10; Ayakta ön uyluk esnetme 2×30 sn/yan
  - Isınma: Pelvik tilt 1×12; Patenci adımı 1×30 sn · Soğuma: Baldır esnetme 1×30 sn/yan

**16. hafta**

- **Üst vücut (göğüs, sırt ve kollar)** · 37 dk
  - Ana: Dumbbell Floor Press 5×11, 20 kg; Dambılla çekiş 4×12/yan, 14 kg; Dumbbell Shoulder Press 4×11, 16 kg; Dumbbell Reverse Fly 3×11, 6 kg; Barbell Biceps Curl 3×8, 32.5 kg
  - Isınma: Boyun döndürme 1×6/yan; Patenci adımı 1×30 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Alt vücut (ön bacak ve kalça)** · 40 dk
  - Ana: Goblet Squat 4×11, 14 kg; Barbell Romanian Deadlift 4×10, 32.5 kg; Dumbbell Reverse Lunge 3×8/yan, 20 kg (3 sn iniş + 1 sn bekle); Dambılla parmak ucuna yükselme 4×12, 12 kg; Dead Bug 2×15/yan; Shoulder Tap 2×12/yan; Oturarak yürüyüş 2×35 sn
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Gölge boksu 1×40 sn · Soğuma: Oturarak kalça esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 45 dk
  - Ana: Dumbbell Reverse Lunge 4×9/yan, 20 kg (3 sn iniş + 1 sn bekle); Dambılla çekiş 4×13/yan, 14 kg; Dumbbell Shoulder Press 3×12, 16 kg; Dumbbell Floor Press 3×12, 20 kg; Dumbbell Suitcase Carry 2×35 sn/yan, 10 kg; Shoulder Tap 2×14/yan
  - Isınma: Pelvik tilt 1×12; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Üst vücut (omuz, sırt ve kollar)** · 42 dk
  - Ana: Dumbbell Shoulder Press 4×13, 16 kg; Dambılla çekiş 4×14/yan, 14 kg; Dumbbell Floor Press 5×13, 20 kg; Dumbbell Lateral Raise 3×11, 4 kg (3 sn iniş + 1 sn bekle); Barbell Biceps Curl 4×9, 32.5 kg; Plank 2×60 sn
  - Isınma: Sandalyede üst sırt açma 1×8; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Alt vücut (arka bacak ve kalça)** · 44 dk
  - Ana: Barbell Romanian Deadlift 5×6, 35 kg; Dumbbell Reverse Lunge 4×10/yan, 20 kg (3 sn iniş + 1 sn bekle); Barbell Glute Bridge 2×9, 30 kg; Dambılla parmak ucuna yükselme 4×13, 12 kg; Bird Dog 2×15/yan; Dead Bug 2×15/yan; Step-Back Burpee 3×12
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan

### K7. Kilo vermek · 20 dk × 3 gün

- **Kişi:** yeni başlıyor, neredeyse hiç hareket etmiyor; sandalye; 105 kg → 90 kg; dizlerine nazik, zıplama yok, yere inmiyor
- **Fazlar:** Temel (1.–4. hafta) → Gelişim (5.–15. hafta) → Güçlenme (16.–26. hafta) → Sürdürme (27. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 17–20 dk · **ana bölümde kullanılan farklı hareket:** 13

**Ana hareketlerin yolu** (o haftanın son seansındaki hâli)

| Aile | 1. hafta | 4. hafta | 8. hafta | 12. hafta | 16. hafta | 20. hafta | 24. hafta |
|---|---|---|---|---|---|---|---|
| Squat | Sandalyeye dokunarak squat 2×14 | Sandalyeye dokunarak squat 2×12 (3 sn iniş + 1 sn bekle) | Tempo Squat 2×11 | Tempo Squat 2×11 | Tempo Squat 2×12 | Tempo Squat 2×11 | Tempo Squat 2×12 |
| Göğüs itişi | Duvar şınavı 2×14 | Sandalyede şınav 2×10 (3 sn iniş) | Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle) | Sandalyede şınav 2×13 (3 sn iniş + 1 sn bekle) | Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle) | Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle) | Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle) |
| Üst sırt | Havluyla izometrik çekiş 2×12 | Havluyla izometrik çekiş 2×11 | Y-T-W egzersizi 2×6 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×8 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×8 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×8 (3 sn iniş + 1 sn bekle) | Y-T-W egzersizi 2×8 (3 sn iniş + 1 sn bekle) |
| Kalça köprüsü | Ayakta kalça ekstansiyonu 2×14/yan | Ayakta kalça ekstansiyonu 2×13/yan (3 sn iniş + 1 sn bekle) | Ayakta kalça ekstansiyonu 2×14/yan (3 sn iniş + 1 sn bekle) | Ayakta kalça ekstansiyonu 2×13/yan (3 sn iniş + 1 sn bekle) | Ayakta kalça ekstansiyonu 2×14/yan (3 sn iniş + 1 sn bekle) | Ayakta kalça ekstansiyonu 2×13/yan (3 sn iniş + 1 sn bekle) | Ayakta kalça ekstansiyonu 2×14/yan (3 sn iniş + 1 sn bekle) |

**1. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 17 dk
  - Ana: Sandalyeye dokunarak squat 2×10; Duvar şınavı 2×10; Ayakta kalça ekstansiyonu 2×10/yan; Havluyla izometrik çekiş 2×8; Sandalyede Plank 2×30 sn
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Gölge boksu 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 18 dk
  - Ana: Sandalyeye dokunarak squat 2×12; Duvar şınavı 2×12; Incline Mountain Climber 2×20 sn; Ayakta kalça ekstansiyonu 2×12/yan; Havluyla izometrik çekiş 2×10; Destekli Standing Bird Dog 2×6/yan
  - Isınma: Hip Hinge 1×10; Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan; Kapıda göğüs esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 20 dk
  - Ana: Sandalyeye dokunarak squat 2×14; Havluyla izometrik çekiş 2×12; Duvar şınavı 2×14; Ayakta kalça ekstansiyonu 2×14/yan; Destekli Standing Bird Dog 2×8/yan
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Oturarak kalça esnetme 1×30 sn/yan

**8. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 20 dk
  - Ana: Tempo Squat 2×11; Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle); Ayakta kalça ekstansiyonu 2×13/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×8 (3 sn iniş)
  - Isınma: Duvarda pelvik tilt 1×12; Yerinde yürüyüş 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 20 dk
  - Ana: Tempo Squat 2×12; Sandalyede şınav 2×15 (3 sn iniş + 1 sn bekle); Gölge boksu 2×30 sn; Ayakta kalça ekstansiyonu 2×15/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×9 (3 sn iniş)
  - Isınma: Wall Angel 1×10; Patenci adımı 1×30 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 20 dk
  - Ana: Tempo Squat 2×11; Y-T-W egzersizi 2×6 (3 sn iniş + 1 sn bekle); Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle); Ayakta kalça ekstansiyonu 2×14/yan (3 sn iniş + 1 sn bekle)
  - Isınma: Kol çevirme 1×30 sn; Patenci adımı 1×30 sn · Soğuma: Baldır esnetme 1×30 sn/yan

**16. hafta**

- **Tüm vücut (bacak, göğüs ve sırt)** · 20 dk
  - Ana: Tempo Squat 2×12; Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle); Ayakta kalça ekstansiyonu 2×14/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×8 (3 sn iniş + 1 sn bekle)
  - Isınma: Hip Hinge 1×10 · Soğuma: Oturarak kalça esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 19 dk
  - Ana: Tempo Squat 2×15; Sandalyede şınav 2×15 (3 sn iniş + 1 sn bekle); Ayakta kalça ekstansiyonu 2×15/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 2×9 (3 sn iniş + 1 sn bekle)
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 20 dk
  - Ana: Tempo Squat 2×12; Y-T-W egzersizi 2×8 (3 sn iniş + 1 sn bekle); Sandalyede şınav 2×14 (3 sn iniş + 1 sn bekle); Ayakta kalça ekstansiyonu 2×14/yan (3 sn iniş + 1 sn bekle)
  - Isınma: Duvarda pelvik tilt 1×12 · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan

### K8. Daha iyi duruş · 15 dk × 3 gün

- **Kişi:** yeni başlıyor; sandalye
- **Fazlar:** Temel (1.–4. hafta) → Gelişim (5.–8. hafta) → Sürdürme (9. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 12–16 dk · **ana bölümde kullanılan farklı hareket:** 18

**1. hafta**

- **Sırt ve kürek kemiği** · 12 dk
  - Ana: Havluyla izometrik çekiş 2×8; Kalça köprüsü 2×12; Diz destekli Side Plank 2×20 sn/yan; Sandalyede üst sırt açma 1×8
  - Isınma: Çeneyi geriye çekme 1×10; Yan yatışta gövde rotasyonu 1×8/yan; Gölge boksu 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Boyun, göğüs kafesi ve core** · 13 dk
  - Ana: Havluyla izometrik çekiş 2×10; Kürek kemiklerini birbirine yaklaştırma 2×12; Dead Bug 2×8/yan; Çeneyi geriye çekme 1×10
  - Isınma: Kol çevirme 1×30 sn; Sandalyede üst sırt açma 1×8; Step Jack 1×40 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 15 dk
  - Ana: Sandalyeye dokunarak squat 2×10; Duvar şınavı 2×10; Kalça köprüsü 2×14; Havluyla izometrik çekiş 2×12
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan

**8. hafta**

- **Sırt ve kürek kemiği** · 15 dk
  - Ana: Oturarak havlu çekişi 2×9; Tek bacakla kalça köprüsü 2×11/yan; Y-T-W egzersizi 2×9; Bird Dog 2×11/yan
  - Isınma: Kol çevirme 1×30 sn; Step Jack 1×40 sn · Soğuma: Boyun-omuz esnetme 1×30 sn/yan
- **Boyun, göğüs kafesi ve core** · 14 dk
  - Ana: Y-T-W egzersizi 3×12; Kürek kemiklerini birbirine yaklaştırma 3×12; Sandalyede Plank 2×45 sn; Çeneyi geriye çekme 1×10
  - Isınma: Boyun döndürme 1×6/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 15 dk
  - Ana: Squat 2×16; Sandalyede şınav 2×12; Tek bacakla kalça köprüsü 2×12/yan; Oturarak havlu çekişi 2×8
  - Isınma: Kol çevirme 1×30 sn; Incline Mountain Climber 1×30 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan

### K9. Esneklik · 15 dk × 3 gün

- **Kişi:** ara vermiş; mat
- **Fazlar:** Temel (1.–2. hafta) → Gelişim (3.–8. hafta) → Sürdürme (9. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 12–15 dk · **ana bölümde kullanılan farklı hareket:** 24

**1. hafta**

- **Hareketlilik ve esneme** · 13 dk
  - Ana: Kalça çevirme 2×8/yan; Ayakta gövde döndürme 2×8/yan; Omuz çevirme 2×30 sn; Ayakta ön uyluk esnetme 2×30 sn/yan; Kapıda göğüs esnetme 2×30 sn/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan · Soğuma: Çocuk pozu 1×45 sn; Kutu nefesi 1×60 sn
- **Hareketlilik + hafif kuvvet** · 13 dk
  - Ana: Sumo Squat 2×13; Yüzüstü dirsek çekişi 2×11; Ayakta kalça ekstansiyonu 2×11/yan; Yan yatışta gövde rotasyonu 1×8/yan
  - Isınma: Hip Hinge 1×10; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Hareketlilik ve esneme** · 13 dk
  - Ana: Kedi-deve 2×10; Yan yatışta gövde rotasyonu 2×8/yan; El bileği hareketleri 2×30 sn; Ayakta ön uyluk esnetme 2×30 sn/yan; Kapıda göğüs esnetme 2×30 sn/yan
  - Isınma: Hip Hinge 1×10 · Soğuma: Kalça önü esnetme 1×30 sn/yan; Uzun nefes verme 1×60 sn

**8. hafta**

- **Hareketlilik ve esneme** · 14 dk
  - Ana: Kalça çevirme 2×8/yan; Ayakta gövde döndürme 2×8/yan; Ayak bileği çevirme 2×30 sn/yan; Kalça önü esnetme 2×30 sn/yan; Kapıda göğüs esnetme 2×30 sn/yan
  - Isınma: Boyun döndürme 1×6/yan · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan; Diyafram nefesi 1×60 sn
- **Hareketlilik + hafif kuvvet** · 15 dk
  - Ana: Tempo Squat 3×12; Y-T-W egzersizi 3×11; Kalça köprüsü 2×15; Kalça çevirme 1×8/yan
  - Isınma: Hip Hinge 1×10 · Soğuma: Çocuk pozu 1×45 sn
- **Hareketlilik ve esneme** · 12 dk
  - Ana: Kedi-deve 2×10; Ayakta gövde döndürme 2×8/yan; Hip Hinge 2×10; Kalça önü esnetme 2×30 sn/yan; Kapıda göğüs esnetme 2×30 sn/yan
  - Isınma: Pelvik tilt 1×12 · Soğuma: Çocuk pozu 1×45 sn; Kutu nefesi 1×60 sn

### K10. Kondisyon · 30 dk × 4 gün

- **Kişi:** düzenli çalışıyor, haftada 3+ gün; mat
- **Fazlar:** Temel (1.–2. hafta) → Gelişim (3.–7. hafta) → Güçlenme (8.–12. hafta) → Sürdürme (13. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 18–30 dk · **ana bölümde kullanılan farklı hareket:** 27

**1. hafta**

- **Kondisyon aralıkları** · 24 dk
  - Ana: Gölge boksu 3×30 sn; Yerinde hızlı adımlar 3×30 sn; Mountain Climber 3×30 sn; Plank Jack 3×30 sn; Sırtüstü bacak kaldırma 2×13; Bicycle Crunch 2×13/yan; High Knees 3×30 sn
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Step Jack 1×40 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut (bacak, göğüs ve sırt)** · 26 dk
  - Ana: Tempo Squat 3×10; Şınav 3×13; Tek bacakla kalça köprüsü 3×10/yan; Oturarak havlu çekişi 2×8; Parmak ucuna yükselme 2×18; Plank 2×30 sn
  - Isınma: Hip Hinge 1×10; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 26 dk
  - Ana: Tempo Squat 3×12; Şınav 3×15; High Knees 3×30 sn; Tek bacakla kalça köprüsü 3×12/yan; Y-T-W egzersizi 3×8; Dead Bug 2×10/yan; Yerinde hızlı adımlar 3×30 sn
  - Isınma: Kalça çevirme 1×8/yan; Step Jack 1×40 sn · Soğuma: Kapıda göğüs esnetme 1×30 sn/yan
- **Tüm vücut (bacak, sırt ve omuz)** · 27 dk
  - Ana: Reverse Lunge 3×10/yan; Oturarak havlu çekişi 3×10; Şınav 2×17; Tek bacakla kalça köprüsü 2×14/yan; Yerden kalkma 2×4; Shoulder Tap 2×13/yan
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Kalça önü esnetme 1×30 sn/yan

**8. hafta**

- **Kondisyon aralıkları** · 28 dk
  - Ana: Jumping Jack 3×40 sn; Mountain Climber 3×40 sn; Jump Squat 3×13; Gölge boksu 3×40 sn; Diz destekli Side Plank 2×35 sn/yan; Bicycle Crunch 2×15/yan; Step-Back Burpee 3×12
  - Isınma: Pelvik tilt 1×12; Yerinde yürüyüş 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 28 dk
  - Ana: Tempo Squat 3×15; Şınav 2×15 (3 sn iniş + 1 sn bekle); Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Oturarak havlu çekişi 2×12; Dead Bug 2×15/yan
  - Isınma: Wall Angel 1×10; Yerinde yürüyüş 1×40 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan
- **Tüm vücut kuvvet devresi** · 30 dk
  - Ana: Tempo Squat 3×15; Şınav 3×15 (3 sn iniş + 1 sn bekle); Patenci sıçrayışı 2×40 sn; Tek bacakla kalça köprüsü 3×12/yan (3 sn iniş + 1 sn bekle); Y-T-W egzersizi 3×9 (3 sn iniş); Plank to Push-Up 2×8; Plank Jack 2×40 sn
  - Isınma: Kol çevirme 1×30 sn; Gölge boksu 1×40 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut (bacak, sırt ve omuz)** · 30 dk
  - Ana: Reverse Lunge 3×12/yan (3 sn iniş); Oturarak havlu çekişi 2×12; Şınav 2×15 (3 sn iniş + 1 sn bekle); Tek bacakla kalça köprüsü 2×12/yan (3 sn iniş + 1 sn bekle); Shoulder Tap 2×13/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Patenci adımı 1×30 sn · Soğuma: Baldır esnetme 1×30 sn/yan

### K11. Denge · 15 dk × 3 gün

- **Kişi:** yeni başlıyor; sandalye
- **Fazlar:** Temel (1.–4. hafta) → Gelişim (5.–8. hafta) → Sürdürme (9. haftadan sonra)
- **Gerçek seans süresi (ilk 16 hafta):** 13–16 dk · **ana bölümde kullanılan farklı hareket:** 21

**1. hafta**

- **Denge ve bacaklar** · 14 dk
  - Ana: Destekli tek ayak dengesi 3×20 sn/yan; Topuk-burun yürüyüşü 3×10; Sandalyeye dokunarak squat 2×8; Ayakta yana bacak açma 2×10/yan
  - Isınma: Ayak bileği çevirme 1×30 sn/yan; Gölge boksu 1×40 sn · Soğuma: Çocuk pozu 1×45 sn
- **Tüm vücut (bacak, göğüs ve sırt)** · 13 dk
  - Ana: Sandalyeye dokunarak squat 2×10; Duvar şınavı 2×8; Kalça köprüsü 2×10; Havluyla izometrik çekiş 2×6
  - Isınma: Hip Hinge 1×10; Step Jack 1×40 sn · Soğuma: Baldır esnetme 1×30 sn/yan
- **Dinamik denge ve kalça** · 15 dk
  - Ana: Topuk-burun yürüyüşü 3×11; Destekli tek ayak dengesi 3×25 sn/yan; Kalça köprüsü 2×12; Split Squat 2×6/yan
  - Isınma: Kalça çevirme 1×8/yan; Yerinde yürüyüş 1×40 sn · Soğuma: Oturarak kalça esnetme 1×30 sn/yan

**8. hafta**

- **Denge ve bacaklar** · 15 dk
  - Ana: Tandem duruşu 2×40 sn/yan; Saat yönlerine uzanma 2×6/yan; Tempo Squat 2×15; Parmak ucuna yükselme 2×18
  - Isınma: Pelvik tilt 1×12; Step Jack 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan
- **Tüm vücut (bacak, göğüs ve sırt)** · 15 dk
  - Ana: Tempo Squat 2×9; Sandalyede şınav 2×13; Tek bacakla kalça köprüsü 2×9/yan; Oturarak havlu çekişi 2×8
  - Isınma: Wall Angel 1×10; Yerinde yürüyüş 1×40 sn · Soğuma: Arka uyluk esnetme 1×30 sn/yan
- **Dinamik denge ve kalça** · 15 dk
  - Ana: Saat yönlerine uzanma 2×6/yan; Tandem duruşu 2×40 sn/yan; Tek bacakla kalça köprüsü 2×13/yan; Reverse Lunge 2×10/yan
  - Isınma: Hip Hinge 1×10; Incline Mountain Climber 1×30 sn · Soğuma: Ayakta ön uyluk esnetme 1×30 sn/yan
