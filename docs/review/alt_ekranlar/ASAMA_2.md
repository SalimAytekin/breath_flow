# Aşama 2: kamerasız antrenman oynatıcısı

22 Aralık 2026. Önceki ve yeni görünümler `asama_2/` klasöründe (`_once`, `_yeni`; 3x).
Esas alınan: kullanıcının gönderdiği görsel referanslar (plank, dinlenme, nefes). Squat referansı
yerine dinlenme görseli iki kez geldi; tekrarlı ekran plank referansı ve yazılı kurallarla kuruldu.

## Yapı
- `session_player_view.dart`: yalnız görünüm. Süre, tekrar, ses, kayıt ve duraklatma kuralları
  `session_player_controller.dart` ile `session_player_screen.dart`'ta, değişmedi.
- `player_gauges.dart`: dikey gösterge, dinlenme halkası, nefes küresi.
- `player_picture.dart` + `assets/evenly/exercise_masks`: gri stüdyo zemini yeşile boyanır,
  kişi ve ekipman maskeyle dokunulmadan kalır. Fotoğraf dosyaları değişmedi.
  Yeni görsel eklenince `tool/exercise_masks.py` çalıştırılır (maske eksikse test uyarır).
- Kameralı oynatıcı ve Mind'ın nefes oynatıcısı aynen duruyor.

## Kurallar
- Üst orta: "Adım i / n" ve bölüm adı. Adım; ısınma, ana bölüm ve soğumadaki her harekettir.
- Tekrar: her tekrar bir parça. Sığmazsa bir parça 2, 5, 10… tekrarı gösterir, içinde kademeli dolar.
- Sayının altında "tekrar · tempoyla sayılır" yazar: sayaç hareketi algılamaz.
- Yer darsa önce görsel küçülür; ekran hiç kaymaz. Duraklatma her durumda aynı yerdedir.
- Referanstaki "Süre" ve "Tempo" düğmeleri yok: karşılığı olan işlev yok.

## Bilinen farklar ve sınırlar
- Referanstaki kişi yeniden ışıklandırılmış ve açık yeşil giyimlidir; bizim fotoğraflarda ışık
  daha düz, giysi koyu gri-yeşildir. Bu, zemin boyamayla giderilemez, yeni görsel ister.
- Nefes zemini Mind'ın 1024 px'lik orman çizimidir; referanstaki fotoğraf kadar net değildir.
- Poz geçişinde iki beden 170 ms boyunca üst üste görünür.
- `plank` görselinin ikinci pozu dizler yerde; görsel denetimi listesindedir.
- Gerçek telefonda denenmedi.

## Revizyon (22 Aralık 2026, `_revizyon` görüntüleri)
- **Gölge:** yapay gölge çizilmedi. Fotoğraftaki gerçek yer gölgesi ayrı bir haritaya çıkarıldı
  (maske dosyasının alt yarısı) ve yeşil zeminde belirginleştirildi. Zıplama karelerinde gölge bu
  yüzden ayağın altına yapışmaz. Fotoğraftaki gölge zayıfsa ekrandaki de hafif kalır.
- **Minder:** minderli 22 hareketin tamamında minder kendi gri tonuyla görünür.
- **Büyüklük:** ölçü artık fotoğraf karesi değil, kişinin bütün pozlarda kapladığı alan
  (`player_picture_bounds.dart`, araç üretir). Yer darsa yalnız boş zemin kısalır; kişi kırpılmaz.
- **Panel:** ana navigasyonun camı (`GlassBar`). Harekette ve nefeste solda ses; dinlenmede solda
  +15 sn, ses üst çubukta. Hazırlık ve taraf değiştirmede solda ses, sağda "Şimdi başla".
- **Metin:** ipucu büyüdü, hedef sayı yalınlaştı. Tek setli harekette hedefi tekrar eden satır ve
  hareket sürerken uyarlama notu kalktı (not hazırlıkta ve dinlenmede görünür).
- **Dikey gösterge:** yalnız hareket sürerken.

## Poz geçişi
**Karar: B uygulandı** (170 ms). Pozlar yine 1,5 saniyede bir ve aynı anda değişir; sayaç, tekrar
süresi ve ses ayrı saatle işler, değişmedi. "Hareketi azalt" açıksa ilk poz durur.

Değerlendirme sırasında: her poz 1,5 sn; bunun 0,6 saniyesi çapraz geçiş. Orta kareler: `poz_gecisi_orta_kare.webp`.

| Seçenek | Görünüm | Maliyet |
|---|---|---|
| A. Önceki, 600 ms çapraz | İki beden belirgin üst üste | Karede iki resim çizimi; bellekte yalnız pozlar |
| B. Kısa çapraz, ~170 ms | Üst üste görünme yaklaşık 5 kareye iner, göz "adım" gibi okur | A ile aynı, geçiş süresi daha az |
| C. Sönüp belirme | İki beden hiç karışmaz, ama kişi her 1,5 saniyede kaybolur, ekran yanıp söner | A ile aynı |
| D. Optik akışla ara kare | Kol, bel ve ayakta bozulma; anatomi yanlış görünür | Hazır üretilirse uygulama boyutu ve bellek poz sayısı kadar katlanır |
| E. Gerçek ara pozlar (yeni görsel) | En doğal | Hareket başına 2–4 yeni görsel; boyut ve bellek aynı oranda artar |

E ileride değerlendirilecek (`YAPILACAKLAR.md`). D önerilmez.
