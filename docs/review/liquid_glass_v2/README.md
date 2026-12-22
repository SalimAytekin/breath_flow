# Rafine cam: Bugün ve Body

Her dosya tek ekran, telefon çözünürlüğünde (1236×2745; "tam" olanlar ekranın
bütünü). Uygulamanın gerçek ekranlarından test motorunda çizildi; telefon
ekran görüntüsü değildir. Önceki sürüm: `../liquid_glass/`.

Yeniden üretmek için:
`SCALE=3 PROTO_WRITE=1 OUT=<klasör> ONLY=onboarding,planned,resume,tab_body,body_first,body_active flutter test test/design_prototypes/render_today_states_test.dart`
