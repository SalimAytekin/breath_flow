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
- "Tempo sayacı · kamera saymıyor" notu durur.
- Yer darsa önce görsel küçülür; ekran hiç kaymaz. Duraklatma her durumda aynı yerdedir.
- Referanstaki "Süre" ve "Ses" düğmeleri yok: karşılığı olan işlev yok ya da üstte zaten var.

## Bilinen farklar ve sınırlar
- Referanstaki kişi yeniden ışıklandırılmış ve açık yeşil giyimlidir; bizim fotoğraflarda ışık
  daha düz, giysi koyu gri-yeşildir. Bu, zemin boyamayla giderilemez, yeni görsel ister.
- Minderlerin bir kısmı gri, bir kısmı yeşil görünür (maske minderi bazen zemin sayar).
- Nefes zemini Mind'ın 1024 px'lik orman çizimidir; referanstaki fotoğraf kadar net değildir.
- Pozlar eskisi gibi yumuşak geçişle değişir; geçiş anında iki poz kısa süre üst üste görünür.
- `plank` görselinin ikinci pozu dizler yerde; görsel denetimi listesindedir.
- Gerçek telefonda denenmedi.
