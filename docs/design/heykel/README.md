# Heykelin: İlerleme ve antrenman sonu için öneri

Durum: **onay bekliyor**, uygulamada yok (25 Aralık 2026). Görüntüler test çizimidir.
"Ağacın" önerisinin (`../agac`) yerine geçer.

![Büyüme](oneri_heykel.jpg)
![Antrenman sonu](oneri_odul.jpg)
![Bölgeler, arkası, kadın heykel](oneri_bolgeler.jpg)

## Fikir

Herkes aynı ham taşla başlar. Çalışılan bölge taştan çıkar.

| Heykelde | Kayıtta |
|---|---|
| Vuruş | Yapılan her set |
| Kırılan yer | O antrenmanda çalışan kaslar |
| Baş | Nefes seansları |
| Arkası (çevirince) | Sırt |
| Koyu taşta kalan bölge | Az çalışılan bölge |

- Heykel kişinin kendi bedeni **değildir**: kiloya, fotoğrafa ve vücut ölçüsüne bakmaz.
  Kilolu biri de zayıf biri de aynı taştan başlar.
- Taş geri kapanmaz. Ara veren kişinin heykeli bekler.
- Bitince yenisi başlar (bronz, başka duruş). Ödül bitmez.

## Antrenman sonu

1. Heykel son hâliyle gelir. Altında o günün vuruşları durur ("12 set, 12 vuruş").
2. Kişi dokunur: taş sesi, titreşim, kopan parçalar. "Geç" hep vardır.
3. Yeni hâl, varsa o günün rekoru, bu haftanın sayısı.

"Hareketi azalt" açıkken vuruşlar oynatılmaz, doğrudan yeni hâl gelir.

## Onaydan sonra kararlaştırılacaklar

- Heykelin kaç antrenmanda tamamlanacağı (görüntüde 65, haftada 3 ile yaklaşık 5 ay).
- Bölgelerin "tamam" sayılacağı set (fizyoterapist kararı; YAPILACAKLAR İ10).
- Kadın ve erkek heykel: profildeki cinsiyetten gelir, istenirse değiştirilir.

## Uygulamaya nasıl girer

Taş kalınlığının her basamağı bütün hâlde çizilir (yaklaşık 10 görsel, ön ve arka); uygulama
her bölgeyi kendi basamağından yumuşak bir maskeyle alır. Bir heykel için 2–3 MB beklenir,
denenmedi. Kopan parçalar ve ışık kodla hareket eder.

## Yeniden çizmek

Kaynak `tool/statue/`. Beden ağı ve kas ayarları MakeHuman/MPFB2 varlıklarıdır ve **CC0**
lisanslıdır (ticari kullanım serbest); `anny` 0.6.2 paketinin içindeki kopya kullanıldı.
Paket depoya konmadı.

```bash
python3 -m venv v && v/bin/pip install bpy scipy numpy pillow scikit-image
```

```bash
v/bin/pip download --no-deps anny==0.6.2 -d dl && unzip -q dl/anny-*.whl -d an
```

```bash
v/bin/python body.py male && v/bin/python statue.py --c 0.48,0.74,0.90,0.62,0.80,1 --w 1236 --h 1320 --spp 40 --grid 0.0068 --out orta.png
```

`--c` bacak, karın, göğüs, sırt, kol, baş (0 ham taş, 1 bitmiş); `--hot chest,arm --chips 170`
ödül anı, `--rot 180` arkası, `--body body_female.npz --top 1` kadın heykel. `scene.py` atölye,
`comp.py` birleştirme. Ekran denemesi: `test/design_prototypes/render_statue_test.dart`.
