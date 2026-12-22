# Bugün ve alt menü: önceki / yeni

Görüntüler uygulamanın gerçek ekranlarından, aynı veri ve aynı saatle, test
motorunda üretildi (412×915 dp). Gerçek telefon ekran görüntüsü değildir.

| Dosya | İçerik |
|---|---|
| `01_planli_gun.webp` | Planlı gün |
| `02_ilk_acilis.webp` | Plan oluşturulmadan önce |
| `03`–`05_durumlar_*.webp` | Diğer dokuz durum |
| `06_tam_kaydirma.webp` | Ekranın tamamı |
| `07_diger_sekmeler.webp` | Yeni menüyle Body, Mind, İlerleme (ekranların kendisi henüz eski) |
| `08_hareket_kareleri.webp` | Solda sekme değişimi, sağda gün tamamlanması |
| `09_sade_ve_yuksek_kontrast.webp` | Solda sade cam, sağda yüksek kontrast |

Yeniden üretmek için:
`PROTO_WRITE=1 OUT=<klasör> flutter test test/design_prototypes/render_today_states_test.dart`
(`ONLY=extra`: hareket ve kademeler, `ONLY=stress`: dar ekran ve büyük yazı).
