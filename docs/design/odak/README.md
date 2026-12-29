# Odak bölgesi: taslak

Onboarding'deki "Özellikle odaklanmak istediğin bölgeyi seç" sorusunun resmi. **Uygulamada yoktur**, yalnız karar için çizildi (29 Aralık 2026).

- `odak_ekranlar.jpg`: seçim yok · göğüs seçili · üç bölge seçili (arkadan) · "Planın hazır".
- `odak_bolgesi.mp4`: parmakla döndürme, dokununca yaklaşma, üç bölge seçme.

Kaynak: `test/design_prototypes/focus_prototype.dart`, `render_focus_test.dart` (figür görselleri `FIG` klasöründen okunur, depoda değildir; klasör verilmezse test atlanır).

Sayılar: göğüsteki 10 set motorun bugünkü değeridir (yeni başlayan, 3 gün, 45 dakika, dambıl; 8 haftanın ortalaması 9,8). 13 set öneridir, motorda karşılığı yoktur.

## Figür

Erkek figürü MakeHuman gövdesinden bizim ayarlarımızla üretildi; 5 derecede bir, 72 açıdan çizildi. Her açı için bir de bölge haritası çıkarılabilir: dokunulan noktanın hangi bölge olduğu oradan okunur. 72 resim WebP olarak yaklaşık 2 MB tutar (572 × 1211).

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
python ciz2.py kare/a_ 0,5,10 1200 20 puruz=.58 yag=.02 kenar=38
python ciz2.py kare/a_ 0,5,10 1200 6 harita=1
```

Seçili hâlleri `birlestir.py` içindeki `yap()` üretir.
