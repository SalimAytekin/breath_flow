# Exercise Journey V2 — Sonuç raporu

Tarih: 2026-12-10 · Branch: `feat/journey` (yalnızca yerel commit'ler; push, Firebase değişikliği ve yayın **yok**).
Ayrıntılı otomatik tablo: [`journey_v1_vs_v2.md`](journey_v1_vs_v2.md) (`test/review/journey_compare_test.dart` üretir).

## 1. Özet

V2 motoru yeni başlayan yolculuklarda varsayılandır; devam eden V1 yolculukları V1'de kalır (göç yok, geçmiş korunur).
Denetimdeki 23 profil (P01–P23, değiştirilmeden) ve 8 sınır durumu (E01–E08), 7 senaryo × 12 hafta simüle edildi.
Senaryolar sabit kapasiteli **sanal kullanıcı** modelidir; gerçek kullanıcı verisi değildir.

| Metrik | V1 | V2 |
|---|---|---|
| Güvenlik ihlali (diz/bel/zemin/darbe kuralları) | 530 | **0** |
| Tek değişken duyarlılığı (17 girdi) | 6/17 | **16/17** (yalnız "ekipman none→mat": bilinçli, mat yalnız konfor) |
| Hedef ayrışması (kilo/kas/kondisyon en yüksek Jaccard) | 1.00 | 0.80 |
| Süre aşımı (> seçilen dk + 30 sn) | 188/1380 | **0/1380** |
| Açıklamasız kısa seans (< %80) | 399/1380 | **0/1380** |
| Aynı aileden iki hareket içeren seans | 0 | 0 |
| Ana hareketin kesintisiz süresi (hf, ort.) | 2.4 | **7.3** |
| S2 hep kolay: 2 kolay seansla ilerleyen profil | 0 | 0 |
| S3 hep zor: toplam basamak ilerlemesi | 444 | **0** |
| S1 normal: toplam basamak ilerlemesi | 444 | 157 (hareket türüne göre eşik) |
| S4 aradan sonra ilk seans hacmi (10/20/35 gün) | 72/75/78 % | 74/76/60 % |
| Düşük kapasitede planlı toparlanma | 103 | 0 (yerine zorluğa tepki: 103) |
| S6 kalıcı dışlanan hareketin geri gelmesi | 275 | **0** |
| S7 düşük enerjide hacmi artan seans | 0/344 | 0/344 |
| 10 dk + çok hedef: açıklama notu | 0/38 | **38/38** |
| Belirsizlik (aynı girdi → farklı çıktı) | 0 | 0 |

## 2. Aşamalar ve commit'ler

| Aşama | Commit | İçerik |
|---|---|---|
| A0 | `73e2f9a` | Regresyon fikstürü, motor arayüzü, V1 adaptörü, karşılaştırma testi |
| A1 | `ff7cc60` | V1 kritik düzeltmeleri, içerikte `family/muscles/sensitive/v2` alanları |
| A2–A4 | `2b55295` | V2 motoru: kapasite (C0–C3), gün tipleri, doz, ilerleme, toparlanma |
| A5 | `388aa31` | Hareket kaydı, tercihler, tarama, değiştirme alanı, plan görünümü, Analytics engeli |
| A6–A8, A10 | `f2202ac` | Değiştirme arayüzü, Bugün satırı, ağrı akışı, tarama arayüzü, TR/EN |
| A11 | `3e2bf85` | Emülatör bulgularının düzeltmesi |

A9 (kamera kanıtı): bilinçli olarak **kullanılmıyor**. Doğrulanmamış kamera sayımı hiçbir karara girmiyor (K-35); oynatıcı kaydı yalnızca kullanıcı bildirimi ve tempo ile yazılıyor.

## 3. Güvenlik doğrulaması

- **Diz:** başlangıçta derin squat, sumo, lunge, skater ve yüksek darbe yok. Quad set, kısa yay quad, SLR, oturarak diz açma, köprü, kalça abdüksiyonu ve destekli hareketler var. `later` hareketleri en erken max(4 hf, temel dönem) sonra ve yakın zamanda diz rahatsızlığı yoksa açılıyor.
- **Bel:** ağır ve zorlayıcı hareketler süzülüyor; aynı kural bel için de geçerli.
- **Tarama (8 soru):**
  - Ciddi cevaplar (kalp, göğüs ağrısı, baş dönmesi, yalnız gözetimli): seanslar kullanıcı "sağlık profesyoneli onayladı" beyanını verene kadar kapalı. Sonra muhafazakâr modda açılıyor: seviye 1, darbe yok, temel dönem +2 hafta.
  - Diğer evetler: muhafazakâr mod.
  - Kullanıcı C0'a düşürülmüyor; seviye kapasiteye göre korunuyor, yalnız artış yavaşlıyor.
- **Seans içi ağrı:** hareket durur. İki yol var:
  - Ciddi belirti (göğüs ağrısı, nefes darlığı, baş dönmesi, çarpıntı, keskin ya da yayılan ağrı): seans güvenlik mesajıyla biter (112 yönlendirmesi).
  - Olağan zorlanma: başka aileden ve daha zor olmayan en fazla 3 alternatif önerilir, ya da hareket çıkarılır.
  - 14 gün içinde 2 rahatsızlık bildirilen aile duraklatılır.
- **Hiçbir yuva zorla doldurulmaz:** güvenli seçenek yoksa yuva atlanır ve `slotSkipped` notu gösterilir.

## 4. Değiştirme (swap) senaryoları

| Senaryo | Sonuç | Kanıt |
|---|---|---|
| Önizlemede değiştir, yalnız bugün | Doz yeniden hesaplanır, süre sınırı korunur, `adaptedFrom` kaydı | birim testi + emülatör |
| Bundan sonra tercih et | Gelecek seanslarda yeni hareket gelir | birim testi |
| Daha sık göster | Puan +0.75 | motor |
| Programlardan çıkar | Hareket bir daha üretilmez (S6: 0 geri gelme) | birim testi + S6 |
| Bugün atla / güvenli seçenek yok | Yuva boş kalır, dolgu yok | birim testi + emülatör ("Bugün atla" tek yol) |
| Tercihleri sıfırla | Program varsayılana döner | birim testi |
| Seans içinde değiştir | Duraklatma menüsünde "Hareketi değiştir" (yalnız ana bölüm) | kod; emülatörde yalnız menü görüldü |
| Ağrı sonrası alternatif | Aynı aile ve daha zor seviye hariç | birim testi + emülatör |

Puanlama şu ölçütleri kullanır:
- birincil ve ikincil kas örtüşmesi
- hareket kalıbı ve aile
- seanstaki rol
- seviye farkı (daha zor olana ek ceza)
- yüklü ekipman uyumu
- "daha sık" tercihi
- seanstaki kas yığılması

İlk 5 seçenek gösterilir; "Tüm uygun hareketleri gör" listenin tamamını açar.

## 5. Veri ve geçmiş

- **Hesap yedeği:** `journey.engine`, hareket kaydı (`xlog`, en fazla 600) ve tercihler (`xprefs`) yazılır.
- **Yalnızca cihazda kalanlar:** rahatsızlık işareti ve tarama sonucu yedeğe yazılmaz; hesaptan geri yüklemede silinmez (test edildi).
- **Birleştirme:** `xlog` birleşir; `xprefs` için yenisi geçerli olur (test edildi).
- **Analytics:** tarama, rahatsızlık, yük ve tercih anahtarları engellenir (test edildi). Mevcut olay parametreleri etkilenmedi.
- **Kayıtlar:** mevcut seans geçmişi, yedekler ve branch'ler değişmedi.

## 6. Metinler

TR ve EN tam. DE ve ES, projedeki kural gereği yeni özelliklerde İngilizce; dört dosyada anahtar kümeleri eşit (test edildi).

## 7. Emülatör testi (Pixel 9 Pro, API 36, debug)

Test edilenler:
- Var olan V1 yolculuğu V1 olarak açıldı.
- "Planımı düzenle" ile V2 yolculuğu kuruldu.
- Tarama ekranı: temkinli mesaj ve onay kutusu çalıştı.
- Seans kilidi ve onay beyanı çalıştı.
- V2 önizleme: Bugün satırı, notlar ve değiştirme sayfası (kapsam çipleriyle) çalıştı.
- Duraklatma menüsü ve ağrı sayfası çalıştı; ciddi belirti seansı güvenlik mesajıyla bitirdi.

Bulunan ve düzeltilen hatalar:
1. Soğuk açılışta V2 seansı boş üretiliyordu. Neden: motor önbelleği içerik yüklenmeden kuruluyordu.
2. Değiştirme simgesi ısınma hareketlerinde de çıkıyordu.
3. Tarama kilidinde uzunluk seçenekleri ve kalori görünüyordu.
4. Onboarding özeti tarama sonucunu dikkate almıyordu.

Yapılmayanlar: satın alma, çıkış ve hesap silme. Hesap oluşturulmadı ("Geliştirici: şimdilik atla" kullanıldı).

Doğrulanmayanlar:
- Geçmişe sayılan tam bir seans (yaklaşık 18 dk).
- Özet ekranındaki hareket bazında zorluk ve kg girişi.
- Seans içi değiştirmenin uygulanması.

Bunlar kod ve analizden geçti ama emülatörde uçtan uca denenmedi.

## 8. Bilinen sınırlar ve öneriler

1. **Hacim dengesi:** P02 (kas, dambıl) haftada göğüs ~6–7 set, kol 28–37 set.
   - Kol sayısı, itme/çekmedeki ikincil kası tam sayan ölçümden şişiyor; yine de göğüs düşük.
   - Öneri: haftalık hacimde ikincil kası 0.5 saymak ve göğüs için alt sınır eklemek.
2. **Tek varyantlı yardımcı yuva:** aynı hareket 12 hafta sürebiliyor (P02 lying triceps extension). Seviyesinde başka varyant yok; içerik eklenmeli.
3. **Hedef ayrışması 0.80:** kilo ↔ kas aynı hafta şablonunu paylaşıyor; doz ve sıra farklı.
4. **Ağrıda alternatif:** ısınmada farklı bölgeden hareket önerebiliyor (ör. çene içe çekme yerine ayak bileği). Güvenli ama ideal değil; ileride aynı bölge öncelikli olabilir.
5. **Isınma ve soğumada ağrı bildirimi** kayda geçmiyor (yalnızca ana bölüm). Bilinçli: aile duraklatma ana hareketler içindir.

## 9. Onayını bekleyen konular (güvenli varsayılanlarla kapalı ya da muhafazakâr)

- **Sağlık verisi saklama:** tarama sonucu ve rahatsızlık işaretleri yalnızca cihazda. Hesapta saklama, açık rıza ve hukuki inceleme olmadan açılmamalı.
- **Klinik eşikler:**
  - 14 günde 2 bildirimle aile duraklatma
  - temel dönem süreleri
  - toparlanma aralığı
  - aradan dönüş oranları

  ACSM 2026 ile uyumlu muhafazakâr varsayılanlar; fizyoterapist gözüyle son kontrol önerilir (`clinical_rules.dart` tek dosya).
- **Yasal kapsam:** metinler "wellness, tıbbi tavsiye değil" çerçevesinde; mağaza açıklamasıyla uyumu yayından önce kontrol edilmeli.
