# 134 egzersiz: ChatGPT karar paketinin kontrolü

Tarih: 26 Aralık 2026 · Kaynak: `feat/journey` 3da0b60 · Durum: **26 Aralık 2026'da onaylandı ve uygulandı.** Güncel kartlar: `EGZERSIZ_KUTUPHANESI_SON.md`, son değişiklikler ve açık konular: `EGZERSIZ_SON_DUZELTMELER.md`. Aşağıdaki metin uygulamadan önce yazıldı.

Nasıl bakıldı: 134 kartın önerisi eski metinle yan yana okundu. Kimlik, doz, ekipman, bağlantı, program ve kamera bilgileri kaynakla karşılaştırıldı. 35, 41, 48, 49 ve 82 için motor ayrı bir kopyada 20 haftalık planlarla çalıştırıldı (18 örnek kişi).

## 1. Paket kaynakla uyuşuyor mu

- 134 kimliğin hepsi doğru. Pakette "eski" diye verilen metin ve ipuçları güncel kaynakla aynı.
- Kararlar: 61 Kalsın, 70 Düzelsin, 2 Çıksın (35, 41), 1 Birleşsin (49 → 48).
- "Kalsın" denen 61 kart dahil **bütün metinler yeniden yazılmış**. Olduğu gibi uygulanırsa verilmiş 48 metin onayının hepsi düşer.

## 2. Değişmesi gereken kararlar

| No | Kimlik | Paket | Sorun | Öneri |
|---|---|---|---|---|
| 48, 49 | `supported_dumbbell_row`, `dumbbell_row` | 49'u kaldır, 48 kalsın (dambıl + sandalye) | Ağırlıklı çekiş yerine havlu çekişi (50) geliyor. Örnek: dambılı var, sandalyesi yok, haftada 3 gün: 60 antrenmanın 41'i. Sandalyesi olan, düzenli çalışan kişide de 80 antrenmanın 20'si. | Ekranda 48'in adı, metni ve görseli; arkada **49'un kimliği**. Ekipman yalnız dambıl, destek "sandalye, koltuk ya da yatak". Seviye 1, "Belime nazik" seçene uygun. 50 seviye 1'e iner. Denemede ağırlıklı çekiş bütün dambıllı kişilere geri geldi. |
| 35 | `chair_dip` | Yerine 38 veya 39 | Vücut Ağırlığıyla Güç'ün o gününde 39 zaten var; paket "iki kez ekleme" de diyor. | Kaldırma kararı doğru. Yerine 54 `prone_elbow_row`: programda hiç çekiş yok. Program incelemesinde yeniden bakılır. |
| 82 | `step_back_burpee` | "Zemin filtresini doğrula" | **Bugün de olan hata:** eller yere iniyor ama hareket "ayakta" kayıtlı. "Yere inmeyeyim" diyen örnek kişiye 80 antrenmanın 22'sinde çıktı. | Konumu "yerde" olsun. Denemede 0'a indi. |
| 55 | `ytw_raise` | Süreyi doğrula | **Bugün de olan hata:** kamerasız sayaç bir Y-T-W turuna (3 kaldırış) 3 saniye veriyor. Kamera üç kaldırışı doğru biçimde bir tur sayıyor. | Tur başına yaklaşık 9 sn. Set 36 sn uzar. |
| 99 | `clock_reach` | Süreyi doğrula | Aynı hata: 3 dokunuşa 3 saniye. | Tur başına yaklaşık 9 sn. İki taraf birlikte set 48 sn uzar. |
| 73, 80, 82, 83 | `plank_to_push_up`, `floor_to_stand`, `step_back_burpee`, `burpee` | 73 dışında not yok | Hepsinde tekrar 3 saniye sayılıyor. | Tahminim 4, 12, 6 ve 5 sn. Telefonda ölçülüp kesinleşmeli. |
| 133 | `box_breathing` | 3 tur + 12 sn serbest | 60 saniye 16 saniyelik tura bölünmüyor. | Süre 64 sn olsun: 4 tam tur. Daha basit. |
| 16 | `wall_sit` | Derinlik serbest | Kamera diz açısı 125 derecenin üstündeyse süreyi saymıyor. Bugünkü metin de "daha yukarıda kal" diyor. | "Daha aşağı in" uyarısı kalksın, sayım aralığı genişlesin (yaklaşık 150). |
| 67 | `leg_raise` | Dizler bükülü başla | Kamera başlangıçta düz bacak arıyor, bu duruşta başlamaz. Yeni metin de karışık. | Bugünkü metin kalsın. |
| 65 | `standing_bird_dog` | Sağ-sol sırayla, her tekrarda destek eli değişsin | 12 tekrarda 11 el değişimi. Dengeyi ve ritmi bozar. | Önce bir taraf 6, sonra öbür taraf 6. |
| 22 | `pick_up_hinge` | Doğrulanana kadar elle | Al ve bırak iki eğilme; kamera iki tekrar sayar. | Kamera kodunda "iki eğilme bir tekrar" ayarı var (Y-T-W'de kullanılıyor). O zamana kadar kapalı. |
| 31, 103, 104, 129 | | Ekipman: sandalye | Etiketlenirse sandalye seçmeyen kişinin programından düşer. Bunlar için herhangi bir oturacak yer yeter. | Etiket yerine "Gerekenler" satırı. |

41 `barbell_floor_press` kaldırılabilir: hiçbir planda seçilmiyor, programda da yok.

35'in kaldırılması arka kolu azaltıyor ama sınırın altına düşürmüyor. Yalnız sandalyesi olan, haftada 4 gün 45 dakika çalışan kişide haftalık arka kol seti 11,0'dan 6,6'ya iniyor (alt sınır 6).

## 3. Metinler

**Kalsın denen 61 kart: metne dokunulmasın.** Eksik değiller ve 22'si onaylı. Yeni yazımların bazıları somut bilgiyi kaybediyor:

| No | Kaybolan bilgi |
|---|---|
| 8 Squat | Ayak genişliği ("rahat bir genişlik" yazılmış) |
| 17 Kalça köprüsü | Kalçanın nereye kadar kalkacağı |
| 30 Yan yatarak bacak açma | Bacağın biraz geride kalması |
| 39 Şınav | Göğsün yere yaklaşması |
| 40 Dumbbell Floor Press | Dirseğin yaklaşık 45 derece açılması |
| 90 High Knees | Dizin kalça hizasına doğru çıkması |

Genelde de "rahat" sözü 18'den 38'e, "kontrollü" 11'den 27'ye çıkmış. Okuyana ne yapacağını söylemiyorlar.

**Düzelsin denen 70 kart: yeni metin alınsın, şu düzeltmelerle:**

| No | Düzeltme |
|---|---|
| 16 | Metin alınır, kamera aralığı birlikte değişir |
| 21 | Bugünkü anlatım kalsın (bara ped sar, kalça kıvrımına yuvarla). Yalnız "bitince barı bacaklarına doğru yuvarla" eklensin |
| 24 | "Barı yerden Deadlift ile ya da sehpadan al" yazılsın; "güvenle" yetmiyor |
| 44 | "Ayakta dik dur" ile başlasın |
| 48/49 | "Bir elini sandalye, koltuk ya da yatak gibi kaymayan bir yere daya" |
| 51 | "Yaklaşık 45 derece öne eğil" ve barın nasıl alınacağı kalsın |
| 55 | "Başparmakların yukarı baksın" kalsın |
| 65 | Taraf taraf anlatılsın |
| 67 | Bugünkü metin kalsın |
| 98 | Ad "Topuk-burun yürüyüşü" kalsın; daha kısa ve tanıdık |

Ekranda ipucu en çok 42 harf. Bu sınırı aşan ipuçları, onaylı 1, 2 ve 3 dahil, kısalmalı:

| No | Kısa ipucu |
|---|---|
| 1 | Kalçan geriye, dizin ayağınla aynı yöne |
| 2 | Ayakların sabit, gücü ön ayağından al |
| 3 | Gücü ön ayağından al, dizin içe kaçmasın |
| 6 | Ön tabanın yerde, kalçan karşıya dönük |
| 28 | İki topuğunu birlikte, yavaşça indir |
| 48/49 | Gövden dönmeden dirseğini geriye çek |
| 54 | Boynun uzun, dirseklerin kaburgalarına |
| 65 | Taraf değiştirirken iki ayağın yerde |
| 71 | Kalçanı sık, belini düşürme |
| 100 | Destek dizin yumuşak, kalçan karşıya |

## 4. Kamera

- Kapansın denen 9 hareket (35, 41 ve 49 dışında): 50, 53, 80, 98, 99, 111, 113, 117, 121. **Katılıyorum**; kamera bunlarda işe yarar bir şey ölçmüyor.
- Doğrulanana kadar kapalı 5 hareket: 22, 55, 65, 73, 97. Katılıyorum. Telefonda denenebilmeleri için test sürümünde açık kalmalı.
- 49 kimliği kaldığı için destekli çekişin kamerası diğer 97 hareket gibi denemede kalabilir.
- 1'deki öne eğilme uyarısı kapanır (onaylı karar).
- Kodda zaten var, iş çıkmaz: 38'de çizgi dizden başlıyor, 45'te plank uyarısı yok, 75 dizden ölçülüyor.

## 5. Kolay/zor bağlantıları

Paketteki notlar serbest yazılmış, hepsi uygulanabilir komut değil. Önemli ayrım: antrenmandaki "Zor geldi" düğmesi yalnız **kolay** bağlantısını kullanıyor. Kolay bağlantı silinirse düğme kaybolur.

- Silinecek "zor" bağlantıları: 5→6, 10→7, 24→25, 53→50, 66→77, 71→72, 76→77, 89→90, 101→100, 104→112.
- Değişecek "kolay" bağlantıları: 44→112 silinir, 90→89 yerine 87, 100→101 yerine 105.
- Paket "doğrudan kolayı değil" dese de kalacaklar: 45→39, 67→66, 68→66, 75→69, 77→66, 93→91. Kişinin çıkış yolu bunlar.
- 54→55 kalır: ekipmansız sırt çalışmasının tek basamağı.
- Zaten çalışıyor: "Belime nazik" + "Yere inmeyeyim" seçende 23–26 yerine 18, sandalyesiz 38–39 yerine 36 geliyor.
- Küçük eksik: "Yere inmeyeyim" diyende 58 karşılıksız düşüyor. Yerine 57 yazılmalı.

"Gerekenler" satırı alacak kartlar: 21 ped · 22 hafif nesne · 31, 103, 104, 129 oturacak yer · 32 rulo havlu · 47, 68 sağlam bağlantı noktası · 50, 53 havlu · 54 ince havlu · 117 alçak sırtlıklı sandalye · 124 kapı kasası.

## 6. Yeni hareketler

Sıralama önerisi: 1) dar tutuşlu şınav (35 çıkınca ekipmansız arka kol için), 2) Hamstring Walkout (arka uyluk hacmi düşük), 3) düz bacak Side Plank (75'ten bu seçenek çıkıyor). Diğerleri beklesin. Kimlik ve onay sonra.

## 7. Onaydan sonra uygulama sırası

1. 82'nin konumu, süreler, 133.
2. 35 ve 41'in kaldırılması, 48/49 birleşmesi. Eski kayıtlar, ağırlıklar, favoriler ve kişisel seanslar korunur.
3. 70 kartın metni, dört dilde.
4. Kamera açma/kapama.
5. Bağlantılar ve "Gerekenler" satırı.
6. Bütün testler ve planların önce/sonra karşılaştırması.

## 8. Kontrol edilmeyenler

- Telefonda hiçbir şey denenmedi. 4, 5, 6, 9 ve 12 saniyelik süreler benim tahminim.
- Kamera notları koddan okundu, gerçek görüntüyle doğrulanmadı.
- Egzersizlerin klinik doğruluğu için son söz senin.
