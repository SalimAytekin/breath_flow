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
1. ~~Arka plan~~: onaylandı ve uygulandı, aşağıya bakın.
2. **Almanca ve İspanyolca güvenlik metinleri İngilizce:** `ev.pain.*` ve bazı oynatıcı
   metinleri bu iki dilde çevrilmemiş. Tıbbi içerik olduğu için dokunulmadı.
3. Duraklatmada kamera görüntüsü açık kalıyor, yalnız sayım duruyor.

## Otomatik duraklatma (`workout_interruptions.dart`)
| Durum | Android | iOS |
|---|---|---|
| Uygulamadan çıkma, ekran kilidi | hemen durur | hemen durur |
| Bildirim paneli, izin penceresi, denetim merkezi | durmaz | 5 sn'den kısa ise durmaz |
| Tam ekran arama | hemen durur | 5 sn sonra (`inactive`) ya da ses kesintisiyle hemen |
| Uygulamadan çıkmadan yanıtlanan arama | algılanmaz (sistem bildirmez) | ses oturumu kesintisiyle durur |
| Sistem kamerayı aldı | - | 1 sn sonra durur |

Dönüşte duraklatma penceresi açıktır; kamera yeniden açılır ama "Devam et"ten sonra kişi yeniden
görülüp kalibre olmadan sayım başlamaz. Açık olan ağrı ya da onay penceresi aynen kalır.
Ses oturumu yalnız dinlenir, ayarına dokunulmaz. Gerçek telefonda arama denenmedi.

## Yapılacaklar: hareket görselleri
Plank, duvarda plank ve yan plank düzeltilecek. Sonra bütün hareketlerin başlangıç ve bitiş görseli,
kimliği, varyasyonu ve açıklaması birlikte incelenecek.

- `plank`: ilk kare (`plank.webp`) dizler havada, metne uygun. İkinci kare (`plank_b.webp`)
  dizler yerde. Oynatıcı iki kareyi sırayla gösterdiği için tam plank sırasında dizli sürüm
  görünüyor. Kimlik ve metin doğru, eşleşmeyen ikinci kare. Dizli sürümün ayrı bir hareket
  kimliği yok.
- Aynı kontrolde görülenler: `wall_plank` metni önkol diyor, görselde kollar uzanmış ve eller
  duvarda, ikinci kare plank değil düz duruş. `side_plank` metni dizler bükülü başlıyor, ilk kare
  bacaklar düz. Tutuşlarda ikinci karenin ne anlatması gerektiği klinik karardır.
