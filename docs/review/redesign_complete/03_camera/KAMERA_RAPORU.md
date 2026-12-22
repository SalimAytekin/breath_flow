# Kamera koçu: yatay kullanım ve takip kaybı

## Yatay kullanım
**Bugün:** Uygulama dikey kilitli (`lib/main.dart`, `setPreferredOrientations(portraitUp)`). Bu
bilerek yapıldı: yan çevirince kamera ve sonuç ekranı bozuluyordu (cihaz testi, 6 Aralık 2026).

**Açmak neyi etkiler?**
- iOS'ta kamera bağlantısı kaynağında dikey sabitlenmiş (`EvenlyPoseCamera.swift`, `videoOrientation = .portrait`).
  Yatayda poz noktaları 90° dönük gelir; açı ve kadraj kontrolleri yanlış sonuç verir.
- Android döndürmeyi kareyle birlikte iletiyor, ama önizleme ve nokta eşlemesi yatayda hiç doğrulanmadı.
- Kadraj uzaklık eşikleri dikey kare oranına göre ayarlı.

**Yarar:** Yerde uzanarak yapılan hareketlerde beden yatay kareye daha iyi oturur, telefon daha yakına konabilir.

**Öneri:** Şimdi açılmasın. Açılacaksa yalnız yer hareketlerinde, önce iki platformda kayıtlı
pozlarla doğrulanarak ayrı bir iş olarak yapılsın. Bu çalışmada kod değiştirilmedi.

## Takip kaybında otomatik duraklatma
**Bugünkü davranış (seans oynatıcısı):** Çalışma sırasında kişi 6 saniye boyunca hiç görünmezse
antrenman durur, nedeni sesle ve duraklatma penceresinde söylenir; yalnız "Devam et" sürdürür.
Kısa kayıpta ve dinlenmede durmaz, sayım zaten kayıp anında kesilir. Bu, senin "karışımla ilerle"
kararından sonra eklenmişti; bu aşamada **yeni bir kural eklenmedi, süre değiştirilmedi.**
Tek hareket ekranında otomatik duraklatma yok: önce "Kadraja gir" yazar, uzun sürerse yardım kartı çıkar.

| Seçenek | Yararı | Riski |
|---|---|---|
| A. 6 saniye (bugünkü) | Odadan çıkınca süre boşa akmaz | Görüntüsü zor hareketlerde (yer, yan duruş) gereksiz durma |
| B. Hareket türüne göre 6–12 sn | Yer hareketlerinde daha az yanlış durma | Ayrı ayar ve gerçek kamera ölçümü gerekir |
| C. Hiç durdurma, yalnız uyar | Asla yanlış durmaz | Süreli harekette süre zaten durur ama seans açık kalır, kullanıcı fark etmeyebilir |

**Öneri:** Gerçek telefonda yanlış durma sayısı ölçülene kadar A kalsın. Karar senin.
Gerçek kamerayla doğrulama yapılmadı.
