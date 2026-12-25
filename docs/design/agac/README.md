# Ağacın: İlerleme için öneri

Durum: **rafta** (25 Aralık 2026). Yerine `../heykel` önerildi; uygulamada yok. Görüntüler test çizimidir.

![Büyüme](oneri_buyume.jpg)
![Dallar ve geri sarma](oneri_dallar.jpg)

## Neden

Bugünkü saplar yapraklı bir çubuk grafiktir: her hafta sıfırdan başlar, zamanla sahip
olunan bir şey yoktur. Kodla çizildikleri için gerçek fotoğrafların yanında düz kalırlar.

## Fikir

Kişinin tek bir ağacı vardır; kayıtlarından büyür, hiç kurumaz.

| Ağaçta | Kayıtta |
|---|---|
| Boy ve gövde | Başından beri yapılan antrenmanlar |
| Taze açık yapraklar | Bu haftanın antrenmanları |
| Dallar | Sırt · Göğüs · Omuz ve kol · Karın |
| Gövde kalınlığı | Bacak |
| Tepe | Nefes seansları |
| Ateş böcekleri | Son nefes seansları (süs, sayılmaz) |
| Geri sarma | Haftalar; seçilen haftanın sayıları bugünkü gibi altta yazar |

Bir bölge az çalışıldıysa dalı cılız kalır: "Evenly" adının kendisi. Ağaç küçülmez;
ara veren kişinin ağacı bekler.

## Onaydan sonra kararlaştırılacaklar

- Dalın "dolu" sayılacağı haftalık set (fizyoterapist kararı). Planın kendisi bazı kasları
  az çalıştırıyor (YAPILACAKLAR İ10); eşik buna göre seçilmezse planına uyan kişinin dalı
  haksız yere cılız kalır.
- Büyüme basamakları: Filiz, Fide, Fidan, Genç ağaç, Ulu ağaç; ulu ağaçtan sonrası.

## Uygulamaya nasıl girer

Bu görüntüler bütün hâlde çizildi. Uygulama için gövde ve her dal ayrı saydam katman olur
(gövde 8, dallar 5 × 8 basamak; yaklaşık 3 MB beklenir). Böylece her kişinin ağacı kendi
kaydından birleşir. Ateş böcekleri ve ışık kodla hareket eder, "Hareketi azalt" açıkken durur.

## Yeniden çizmek

Kaynak `tool/tree/`: bütün ağaç koddan üretilir, dış model ya da hazır görsel yoktur.

```bash
python3 -m venv v && v/bin/pip install bpy scipy numpy pillow
```

```bash
v/bin/python tool/tree/render.py --g 0.55 --pads 0.30,0.62,0.66,0.45,0.42 --fresh 2 --w 1236 --h 1320 --spp 40 --out genc.png
```

`--g` büyüme (0–1), `--pads` tepe, sırt, göğüs, omuz ve kol, karın dalının doluluğu.
Filiz ve fide `sprout.py --stem 1|3`, arka plan `back.py`. Ekran denemesi:
`test/design_prototypes/render_tree_test.dart`.
