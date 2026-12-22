# Kamerasız oynatıcı ve dinlenme: üç yerleşim önerisi

22 Aralık 2026. Prototip yalnız `test/design_prototypes/player_variants.dart` içindedir; üretim
oynatıcısı değişmedi. Sayılar örnek, hareket adları uygulamadan. Dosyalar: `A_`, `B_`, `C_`.

| | A · Sahne | B · Renk alanı | C · Ölçek |
|---|---|---|---|
| Önce ne görülür | hareket | durum rengi ve sayı | dolan basamaklar ve sayı |
| Rakam yüksekliği (412 dp telefon) | orta | en büyük | orta |
| Görsel | tam genişlik, üstte | tam genişlik, altta | daha küçük |
| Duraklatma | geniş düğme | ortada yuvarlak düğme | ekranın her yeri |
| Zayıf yanı | rakam B'den küçük | parlak zemin karanlık odada yorabilir | kazara duraklatma; görsel en küçük |

Hepsinde: görsel 4:3 karesinin tamamıdır ve çalışırken durağandır; birim ("tekrar", "saniye")
sayının yanındadır; "Atla / Bitti / Şimdi başla" sade metindir; kaydırma yoktur. Yeşil çalış,
koyu/krem dinlen, amber nefes. Nefes görselinin hareketi ritmi gösterdiği için kalır.
Sol üstteki çarpı kaldırıldı: bugün de yalnız duraklatmayı açıyor.

Denetim: 320×640, 360×640, 360×800, 412×915; dört dil uzunluğunda metin; 1,0 / 1,3 / 1,5 yazı ölçeği.
Taşma, kesik metin, kaydırma yok; düğmeler gerçekten dokunuldu. Almanca ve İspanyolca sözcükler
yalnız uzunluk denemesidir, onaylı çeviri değildir. Gerçek telefonda 2 metreden bakılmadı.
