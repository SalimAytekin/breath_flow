# Aşama 3: kameralı oynatıcı (uygulandı)

Seçilen karışım: A'nın büyük sayacı, C'nin uyarı şeridi, dinlenmede B'nin düzeni.
Görseller: `uygulama_oncesi_sonrasi.jpg`, `uygulama_durumlar.jpg`, `uygulama_boyutlar.jpg`.
Test ortamında kamera görüntüsü siyah çıkar; görseller yapay karelerle alındı.

- **Üst şerit:** büyük sayaç, hareketin adı, set ve tek komut. Form uyarısı aynı yerde amber zeminle çıkar. Altındaki ince çubuk hareketin hedefe yaklaşmasını, ölçüm sırasında ölçümün ilerlemesini gösterir.
- **Kamera:** iki şeridin arasında, üstüne şerit binmez. Kısa ekranda alan 3:4'e yakın kalacak kadar daralır; baş ve ayaklar kesilmez.
- **Çerçeve ışığı:** nane izleniyor, amber arıyor/ölçüyor, kırmızı takip kayboldu. Durum köşede yazıyla da yer alır.
- **Dinlenme:** kamerasız oynatıcının halkalı ekranı. Son 5 saniyede kamera ve sıradaki poz görünür. Kamera kapanıp açılmaz.
- **Kadrajdan çıkma:** çalışma sırasında kişi 6 saniye (`SessionPlayerScreen.lostGrace`; motorun kaybı fark etmesi yaklaşık 0,7 sn daha) görünmezse antrenman durur, nedeni sesle ve panelde söylenir, yalnız "Devam et" ile sürer. Uzaklık ve açı sorunu duraklatmaz.
- **Değişmedi:** poz motoru, sayım, süreler, kayıtlar, Premium ve klinik kurallar; tek hareketlik kamera koçu ekranı.

Gerçek telefonda denenmedi. Bakılacaklar: 2 metreden okunurluk, dinlenmeden dönüşte kamera görüntüsünün takılmaması, kadrajdan çıkınca duraklatma, takip kaybında sesin üst üste binmemesi.
