# Odak bölgesi

Tanışmadaki "Özellikle odaklanmak istediğin bölgeyi seç" sorusu. Ekran uygulamada, mağaza sürümünde kapalı (`FocusAccess`, `EVENLY_FOCUS`); kurallar `docs/journey/V2_DECISIONS.md` K-63.

- `odak_ekranlar.jpg`: seçim yok · göğüs seçili · üç bölge seçili (arkadan) · yandan.
- `odak_bolgesi.mp4`: parmakla döndürme, dokununca yaklaşma, üç bölge seçme.

İkisi de uygulamanın gerçek ekranından alınır: `test/design_prototypes/render_focus_screen_test.dart`. Karttaki set sayılarını motor hesaplar.

## Figür

Erkek figürü MakeHuman gövdesinden bizim ayarlarımızla üretildi; 5 derecede bir, 72 açıdan çizildi. Hepsi tek dosyadadır: `assets/evenly/figure/man.fig` (72 kare 572 × 1211, durunca görünen 12 net kare 1095 × 2320, 72 bölge haritası). Okuyan kod: `lib/features/body/ui/focus/figure_pack.dart`. Dokunulan noktanın hangi bölge olduğu haritadan okunur.

| Parça | Kaynak | Lisans |
|---|---|---|
| Gövde, iskelet, kas ayarları | MakeHuman / MPFB | CC0 |
| Ten ve kas kabartması | `mindfront_aksel_skin` (skins02 paketi) | CC0 |
| Yüz | `young_caucasian_male` | CC0 |
| Saç, kaş, göz | `short04`, `eyebrow009`, `high-poly` | CC0 |
| Şort | Kendi üretimimiz: gövdeden kesilip kumaş benzetimiyle oturtuldu | bizim |

CC0 ticari kullanımda isim yazmayı veya izin almayı gerektirmez. Lisanslar 29 Aralık 2026'da indirilen dosyaların ve paket sayfasının içinden okundu.

Kaynağın kendi açıklaması: https://static.makehumancommunity.org/about/license.html ("You do not need to pay anything, include any copyright notices nor give attribution").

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
```
