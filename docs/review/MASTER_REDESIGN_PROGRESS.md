# Evenly · uygulama geneli yenileme: ilerleme

Çalışma dalı: `feat/journey`. Main'e merge, dağıtım, mağaza yüklemesi yok.
Başka bir oturum buradan devam edebilir: aşamalar sırayla, "Sıradaki görev" en altta.

## Durum özeti

| Aşama | Durum |
|---|---|
| 0 · Ortak temel (zemin, kart, düğme, hap, pencere) | Bitti |
| 1 · Duraklatma ve ağrı pencereleri | Bitti (daha önce onaylandı) |
| 2 · Kamerasız oynatıcı | Bitti (daha önce onaylandı) |
| 2.1 · Oynatıcı kontrolü | Bekliyor |
| 3 · Kamera koçu | Oynatıcı bitti (`851fa5f`), diğer ekranlar bekliyor |
| 4 · Antrenman sonuçları | Bekliyor |
| 5 · Önizleme ve hareket değiştirme | Bekliyor |
| 6 · Body alt ekranları | Bekliyor |
| 7 · Mind alt ekranları | Bekliyor |
| 8 · İlerleme alt ekranları | Bekliyor |
| 9 · Profil, ayarlar, Premium | Bekliyor |
| 10 · İlk açılış ve tanıtımlar | Bekliyor |
| 11 · Metinler ve dört dil | Bekliyor |
| 12 · Kalite denetimi | Bekliyor |

## Görüntüleri yeniden üretme

```bash
PROTO_WRITE=1 OUT=/tmp/x ONLY=mind_,body_ LOC=de SIZE=320x640 TS=1.3 \
  flutter test test/design_prototypes/render_all_screens_test.dart
```

Bütün alt ekranları gerçek yazı tipi ve görsellerle çizer; taşma, istisna ve ekranda
kalan çeviri anahtarı testi düşürür. Görüntüler test motorundandır, gerçek cihaz değildir.

## Aşama 0 · Ortak temel

- **Durum:** Bitti.
- **Tamamlanan:** Alt ekranların eski kahverengi zemini onaylı ana ekranların koyu orman
  zeminiyle değişti. `EvPage`, `EvCard`, `EvButton`, `EvChip`, `EvTag`, `EvSectionHeader`
  onaylı cam bileşenlerin üstüne kuruldu; yeni `EvScene`, `EvTextButton` ve
  `ev_sheet.dart` (`showEvSheet`, `showEvConfirm`, `EvDialog`, `EvSheetOption`).
- **Dosyalar:** `lib/evenly/theme/evenly_theme.dart`, `lib/evenly/widgets/evenly_widgets.dart`,
  `lib/evenly/widgets/ev_sheet.dart`, `lib/evenly/glass/glass_controls.dart`,
  `test/design_prototypes/render_all_screens_test.dart`.
- **Kararlar:** Üç zemin havası var: orman (hareket, hesap), köz (nefes, ses), gece (uyku).
  Alt eylemin kutusu ve çizgisi kalktı; içerik ona doğru söner. Pencereler opaktır.
- **Kontrol:** Bugün, Body, Mind birebir aynı (piksel farkı 0). İlerleme'de yalnız en alttaki
  anahtarın ve küçük etiketin rengi yeni palete geçti.
- **Test:** 1703 test geçti.
