# Adaptif ilerleme: sonuç

27 Aralık 2026 · `feat/journey` · main'e dokunulmadı

Dört aşama da uygulandı. Uygulama artık haftaya göre değil, kişinin gerçekten yaptığına göre artış veriyor.
Üç antrenman türü aynı hareketin performansını paylaşıyor.

## Yapılan değişiklikler

| Aşama | Ne değişti | Commit |
|---|---|---|
| 1. Ortak performans ve ağırlıklı programlar | İki ağırlıklı programda hedef önce tekrarla artar, sonra ağırlık önerilir. Tek ağır set çalışma ağırlığı olmaz. Ağrı bütün akışlarda kaydedilir ve 14 gün artışı durdurur. Önizleme gerçek tahmini süreyi gösterir. | `387883c` |
| 2. Diğer hareketler | Hedef, önceki hedef tamamlanınca ve haftada en çok bir kez artar. Kaçan haftalar toplanmaz. Kardiyoda yalnız süre ya da tekrar artar. Dengede iki başarılı çalışma gerekir. Mobilite, esneme ve nefes sabittir. Dambıl taşımada ağırlık arttığında süre artmaz. | `a66daea` |
| 3. Kişisel plan | Hazır programda ve kendi seansında yapılan çalışmalar planın hedefini ve ağırlığını etkiler. Hareketler, sıra, set sayısı, haftalık dağılım ve toparlanma aynı kalır. | `00cde15` |
| 4. Kendi seansım | Seansı düzenlerken ve oynatıcıda tek satırlık öneri çıkar: "İstersen 11 tekrar dene" ya da "İstersen 12 kg dene". Hiçbir değer kendiliğinden değişmez. | `0dacfc9` |
| 5. Son kontrol | Örnek kullanıcılar gerçek oynatıcı ve kayıt yolundan geçirildi. | `5f0dc50` |

Kurallar `docs/journey/V2_DECISIONS.md` içinde K-46, K-47, K-48 ve K-49 olarak yazılı.

## Örnek kullanıcılar

Hareket: Dumbbell Floor Press (yerde dambıl pres). 3 set, haftada bir, 10 kg ile başlıyor. Her değer o haftanın hedefi (kilo × tekrar).

| Kullanıcı | Haftalar |
|---|---|
| Kamerayla yalnız hedefi tamamlayan | 10×10, 10×11, 10×12, 10×13, 10×14, 10×15, 10×16, **12×8**, 12×9 |
| Başarılı, her sette 2 fazla yapan | 10×10, 10×12, 10×14, 10×16, **12×8**, 12×10 |
| Zorlanan, 10 kg'da 7-6-5 yapan | 10×10, 10×9, **8×10**, 8×10, 8×11 |
| Ağırlığı sabit, en ağır dambılı 10 kg | 10×10'dan 10×20'ye haftada bir tekrar, sonra yavaş inişle 10×8, 10×9 |
| Ağırlığını kendisi artıran, 3. haftada 14 kg seçen | 10×10, 10×11, **14×8**, 14×8, 14×9 |
| Dört hafta sonra bir ay ara verip dönen | 10×10, 10×11, 10×12, 10×13, ara, **10×8**, 10×9, 10×10 |
| 4. haftada ağrı bildiren | 10×10, 10×11, 10×12, 10×13 (ağrı), **10×8**, 10×8, 10×9, 10×10 |
| Türler arasında geçen | program 10, program 11, kişisel plan 12, kendi seansı 13, program 14 (hep 10 kg) |

Kamerada hedefin üstü hiç kaydedilmedi. Bu kişi yine de tekrarda ve ağırlıkta ilerledi.

Diğer hareketlerde, hedefi hep tamamlayan kişi:

| Hareket | Hedefler |
|---|---|
| Şınav | 10, 11, 12, 13, 14, 14 tekrar |
| Plank | 30, 33, 36, 38, 39, 41 saniye |
| Yerinde yürüyüş | 40, 44, 48, 50, 50 saniye |
| Destekli tek ayak dengesi, haftada üç | 20, 20, 25, 25 ve devamı, en çok 40 saniye |
| Tek dambılla yerinde yürüyüş, 3. haftada ağırlık artıyor | 30, 33, 36, 36, 38 saniye |

## Test sonuçları

- Tam test takımı bütün aşamalardan sonra bir kez çalıştı: 117 dosyada **2100 test geçti, kalan yok**.
- Kod denetiminde hata yok; değişen dosyalarda uyarı da yok.
- 47 yeni test eklendi. Hiçbir ölçüt gevşetilmedi, istisna eklenmedi.
- Eski davranışı bekleyen üç test onayladığın kararlara göre güncellendi: ağrı artık hazır programda ve kendi seansında da kaydediliyor (iki test), yeni öneri metinleri denetim listesine girdi (bir test).
- Takıma, yalnız tasarım görseli üreten 9 dosya dahil değil.

## Açık kalanlar

1. **Gerçek telefonda denenmedi.** Buradaki kamera sonuçları test ortamında kameranın saydığı varsayılarak alındı.
2. **Kişisel planda "kolaydı" cevabı hâlâ artışı iki kat yapıyor** (bir tekrar yerine iki). Bu planın eski kuralı; planın mantığını değiştirme dediğin için dokunmadım. Hazır programlarda ve kendi seansında bu ek artış yok. Kişisel planda da kalksın dersen küçük bir değişiklik.
3. **Diğer hareketlerin tavanı programın son haftasındaki hedef.** Örneğin şınav 14'te durur. Programı yeniden başlatan kişi oradan sürer, daha yukarı çıkmaz.
4. **Önizlemedeki süre 1 dakikadan az eksik olabilir.** Taraf değiştirme ve ağırlık hazırlama molaları hesapta yok.
5. **Eski kayıtlar artış sağlamaz.** Tekrarın kaynağı yazılmamış eski kayıtlar yalnız kullanılan ağırlığı hatırlatır. İlk yeni çalışmadan sonra ilerleme başlar.
6. **Kamera açıkken oynatıcıda tekrar önerisi gösterilmez,** çünkü kamera seti yazılan tekrarda kapatıyor. Öneri seans düzenleme ekranında görünür.

Bilgisayarındaki değişikliklere dokunulmadı. Son bildiğim hâlleriyle deneme birleştirmesi çakışmasız tamamlandı; yalnız orada duran daha yeni bir değişiklik varsa onu göremiyorum.
