# Odak bölgesi

Tanışmadaki "Özellikle odaklanmak istediğin bölgeyi seç" sorusu. Ekran uygulamada, mağaza sürümünde kapalı (`FocusAccess`, `EVENLY_FOCUS`); kurallar `docs/journey/V2_DECISIONS.md` K-63.

- `odak_ekranlar.jpg`: seçim yok · göğüs seçili · üç bölge seçili (arkadan) · yandan; üstte kadın, altta erkek figürüyle.
- `odak_bolgesi.mp4`: erkek figürü; parmakla döndürme, dokununca yaklaşma, üç bölge seçme.
- `odak_bolgesi_kadin.mp4`: aynısı kadın figürüyle.

İkisi de uygulamanın gerçek ekranından alınır: `test/design_prototypes/render_focus_screen_test.dart`. Karttaki set sayılarını motor hesaplar.

Resim ve filmlerde başın yanında görünen kadın/erkek düğmesi 30 Aralık 2026'da kaldırıldı; ekranın gerisi aynıdır.

## Kadın mı erkek mi

Kişinin bildirdiği cinsiyetten gelir: deneyim adımında ya da "Vücut bilgilerim"de "Kadın" diyen kadını, diğerleri erkeği görür. Ekranda değiştirme düğmesi yoktur (K-64).

## Bölge Bölge Çalış ve İlerleme

Aynı vücut iki ekranda daha kullanılır (K-65): `lib/features/body/ui/focus/region_figure.dart`, `lib/evenly/progress/muscle_map.dart`. Görüntüleri `test/design_prototypes/render_region_figure_test.dart` çizer; `vucut_ekranlari.jpg` oradan alındı, kayıtlar örnektir.

`antrenman_sonu.mp4`: antrenman bitince çalışan bölgelerin parlaması (K-66, `worked_figure.dart`); aynı dosyayla çekildi (`ONLY=film`).

## Figür

İki figür de ücretsiz (CC0) gövdelerden bizim ayarlarımızla üretildi; 5 derecede bir, 72 açıdan çizildi. Her biri tek dosyadadır: `assets/evenly/figure/man.fig` ve `woman.fig` (72 kare 572 × 1211, durunca görünen 12 net kare 1095 × 2320, 72 bölge haritası; 12 parça, `figure_zone.dart`). Okuyan kod: `lib/features/body/ui/focus/figure_pack.dart`. Dokunulan noktanın hangi bölge olduğu haritadan okunur; harita kıyafetin üstünü de bilir, seçilen bölgede kumaş ayrıca aydınlanır.

**Erkek**

| Parça | Kaynak | Lisans |
|---|---|---|
| Gövde, iskelet, kas ayarları | MakeHuman / MPFB | CC0 |
| Ten ve kas kabartması | `mindfront_aksel_skin` (skins02 paketi) | CC0 |
| Yüz | `young_caucasian_male` | CC0 |
| Saç, kaş, göz | `short04`, `eyebrow009`, `high-poly` | CC0 |
| Şort | Kendi üretimimiz: gövdeden kesilip kumaş benzetimiyle oturtuldu | bizim |

**Kadın**

| Parça | Kaynak | Lisans |
|---|---|---|
| Vücut ve yüz biçimi | Blender Studio "Human Base Meshes" 1.4.1, gerçekçi kadın heykeli | CC0 |
| Örgü, iskelet, kas farkı, kollar, eller | MakeHuman / MPFB; örgü heykelin yüzeyine oturtuldu (`yb3.py`) | CC0 |
| Ten | `young_caucasian_female2`, rengi eşitlendi (`ten2.py`) | CC0 |
| Kas kabartması | `mindfront_aksel_skin`; kıl ve damar izleri silinip yumuşatıldı (`ten_k.py`) | CC0 |
| Kirpik, göz | `eyelashes02`, `high-poly`, `brown_eye` (`goz.py`) | CC0 |
| Saç ve kaş | Kendi üretimimiz: tek tek tel olarak hesaplanır (`sacyap.py`) | bizim |
| Spor üstü ve şort | Kendi üretimimiz: gövdeden kesilip gergin kumaş gibi oturtuldu (`kiyafet.py`) | bizim |

CC0 ticari kullanımda isim yazmayı veya izin almayı gerektirmez. Lisanslar 29 Aralık 2026'da indirilen dosyaların ve paket sayfasının içinden okundu.

Kaynağın kendi açıklaması: https://static.makehumancommunity.org/about/license.html ("You do not need to pay anything, include any copyright notices nor give attribution"). Kadın heykelinin lisansı indirilen Blender dosyasının kendi bilgisinde "CC0" yazar; kaynak: https://download.blender.org/demo/asset-bundles/human-base-meshes/

Üretim betikleri `figur/` klasöründedir; `bpy` 5.3 ve MPFB 2.0.18 eklentisiyle, MakeHuman dosyaları `paket/veri/` altındayken sırayla çalışır:

```bash
python ten.py
python adam2.py kas=eyebrow009 sac=short04 ki=.15 kd=.15 gul=.4
python sort2.py cik=adam3 bol=.010 bol0=.004 kare=30 egil=.2 alt=.80
python bolge.py
python ciz2.py kare/h_ $(seq -s, 0 5 355) 1200 6 harita=1
python ciz2.py kare/a_ $(seq -s, 0 5 355) 1200 20 puruz=.58 yag=.02 kenar=34 kb2=1.8
python ciz2.py net/a_ $(seq -s, 0 30 330) 2300 18 puruz=.58 yag=.02 kenar=34 kb2=1.8
python paketle.py kare/a_ net/a_ kare/h_ man.fig
python ciz2.py ince/h_ $(seq -s, 0 5 355) 1200 4 harita=2
python ince_paket.py man.fig kare/h_ ince/h_ man.fig
```

Kadın (`ten.py` ve `bolge.py` yukarıdaki gibi bir kez çalıştıktan sonra; heykel dosyası `blenderkafa/` altında):

```bash
python heykel.py human_base_meshes_bundle.blend
python yb2.py && python yb1.py && python yb3.py
python ten_k.py && python ten2.py && python goz.py
YUZ="mouth/mouth-angles-up:.35,torso/measure-bust-circ-decr:.35,head/head-oval:.3,cheek/{}-cheek-volume-decr:.3,chin/chin-width-decr:.35,mouth/mouth-upperlip-volume-incr:.3,mouth/mouth-lowerlip-volume-incr:.2,nose/nose-scale-horiz-decr:.3,nose/nose-point-width-decr:.2,expression/units/caucasian/mouth-corner-puller:.38,expression/units/caucasian/eye-left-slit:.3,expression/units/caucasian/eye-right-slit:.3,hands/{}-hand-fingers-distance-decr:.5"
GOVDE="sac=ponytail01 tur=60 tur2=160 d=.0042 klav=0 omzp=2 bacak=2.5 kkol=.2 kgov=.35 kbac=.35 kivir=.6 hedef=$YUZ"
python kadin3.py ad=w_son $GOVDE
python kiyafet.py giren=w_son cik=x_son $GOVDE
python sacyap.py x_son xs_son
AYAR="blend=xs_son.blend npz=w_son.npz sac=xs_son_sac.npz puruz=.55 yag=.02 kenar=34 kb2=1.8 kas=1.3 uzuv=1.3 acik=.7 esit=0 dolgu=15 mel=.60 kizil=.42 yr=.90 yg=.835 yb=.80"
python cizs.py kadin/a_ $(seq -s, 0 5 355) 1200 20 $AYAR
python cizs.py kadinnet/a_ $(seq -s, 0 30 330) 2300 18 $AYAR
python cizs.py kadin/h_ $(seq -s, 0 5 355) 1200 6 $AYAR harita=1
python paketle.py kadin/a_ kadinnet/a_ kadin/h_ woman.fig .16
python cizs.py kadinince/h_ $(seq -s, 0 5 355) 1200 4 $AYAR harita=2
python ince_paket.py woman.fig kadin/h_ kadinince/h_ woman.fig
```

`paketle.py` kaba haritayı (7 bölge) yazar; `harita=2` kolu ve bacağı böler, `ince_paket.py` haritaları 12 parçalılarla değiştirir. Uygulama yalnız 12 parçalıyı okur.
