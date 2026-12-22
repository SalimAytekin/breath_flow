# Aşama 1: duraklatma, çıkış ve güvenlik

22 Aralık 2026. Önceki ve yeni görünümler `asama_1/` klasöründe (`_once`, `_yeni`; 3x).

## Değişenler
- **Duraklatma** (`session_pause.dart`): yüzen koyu yeşil cam panel. Devam et üstte, ağrı ve
  bitir altta sabit; aradaki seçenekler tek listede, sığmazsa kayar.
- **Bitirme onayı:** aynı panelde. Metin, o an gerçekten kaydedilecek olana göre kurulur
  (45 sn çalışma eşiği, devam kaydı). Çift dokunuş onay sayılmaz.
- **Ağrı:** opak zemin. Belirtiler ve seansı bitirme başa alındı, metinler aynen duruyor.
  Seçim yapmadan kapatmak artık antrenmanı başlatmaz, duraklatmaya döner.
- **Güvenlik sonucu** (`safety_stop_view.dart`): uyarı en üstte; koç, kutlama, rozet, kalori,
  kilo ve "Nasıl geçti?" yok. Kayıt ve hak mantığı aynı.

## Düzeltilen davranış hataları
1. Kameralı antrenmanda duraklatma analizi durdurmuyordu: duraklatmada yapılan hareketler
   devam edince tekrar sayısına ekleniyordu.
2. Güvenlik durdurmasında ses "Dinlen. Sıradaki…" ve "Harika iş. Seans bitti." diyordu.
3. Son harekette bildirilen ciddi belirti, seansı güvenlik işareti konmadan bitiriyor ve
   gereksiz bir devam kaydı bırakıyordu.

## Karar bekleyenler
1. **Arka plan:** duraklatmadan uygulamadan çıkılırsa (arama, bildirim) antrenman kendiliğinden
   durmuyor; tempo sayacı ve ses sürebiliyor. Duraklatılmışken çıkıp dönmek doğru çalışıyor.
2. **Almanca ve İspanyolca güvenlik metinleri İngilizce:** `ev.pain.*` ve bazı oynatıcı
   metinleri bu iki dilde çevrilmemiş. Tıbbi içerik olduğu için dokunulmadı.
3. Duraklatmada kamera görüntüsü açık kalıyor, yalnız sayım duruyor.

## Sonraki aşama için: plank görselleri
- `plank`: ilk kare (`plank.webp`) dizler havada, metne uygun. İkinci kare (`plank_b.webp`)
  dizler yerde. Oynatıcı iki kareyi sırayla gösterdiği için tam plank sırasında dizli sürüm
  görünüyor. Kimlik ve metin doğru, eşleşmeyen ikinci kare. Dizli sürümün ayrı bir hareket
  kimliği yok.
- Aynı kontrolde görülenler: `wall_plank` metni önkol diyor, görselde kollar uzanmış ve eller
  duvarda, ikinci kare plank değil düz duruş. `side_plank` metni dizler bükülü başlıyor, ilk kare
  bacaklar düz. Tutuşlarda ikinci karenin ne anlatması gerektiği klinik karardır.
