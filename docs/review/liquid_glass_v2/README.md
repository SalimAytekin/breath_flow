# Rafine cam: Bugün ve Body

Her dosya tek ekran, telefon çözünürlüğünde (1236×2745; "tam" olanlar ekranın
bütünü). Uygulamanın gerçek ekranlarından test motorunda çizildi; telefon
ekran görüntüsü değildir. Önceki sürüm: `../liquid_glass/`.

Mind görüntüleri `mind/` klasöründedir: önce/sonra çiftleri ve ayrı ekranlar
(durum adları: `mind_new`, `mind_regular`, `mind_rich`, `mind_playing`, `mind_ocean`).
`mind/ux_once_sonra_ses_calarken.webp` son UX düzeltmelerinin öncesi ve sonrasıdır.

İlerleme görüntüleri `progress/` klasöründedir: yeni, düzenli ve uzun süreli
kullanıcı ayrı ayrı (`progress_new`, `progress_regular`, `progress_veteran`,
`progress_breath`, `progress_open`, `progress_26`, `progress_later`, `progress_later_open`). Geçmişler örnek veridir.

Yeniden üretmek için:
`SCALE=3 PROTO_WRITE=1 OUT=<klasör> ONLY=onboarding,planned,resume,tab_body,body_first,body_active flutter test test/design_prototypes/render_today_states_test.dart`
