# Ağrı akışı: bugünkü davranış

22 Aralık 2026. Yalnız inceleme; kod ve klinik kurallar değiştirilmedi. Örnekler gerçek motorla,
gerçek hareket kütüphanesiyle çalıştırılarak alındı (kas hedefi, ekipmansız, haftada 3 gün).

## Akış
Duraklat → "Ağrı / rahatsızlık" → ya "Bu belirtilerden biri var: seansı bitir" ya da en çok üç
"Bunun yerine", "Bu hareketi bugün çıkar", "Devam et".

## Bölge biliniyor mu?
**Hayır.** Uygulama bölge, taraf, şiddet ya da ağrı türü sormaz. Kaydedilen tek şey: hangi harekette,
kaçıncı sette, "rahatsızlık var" (yalnız cihazda; yedeğe ve Analytics'e gitmez).

## Alternatifler nasıl seçiliyor?
`V2JourneyEngine.alternatives(..., afterDiscomfort: true)`. Normal "Hareketi değiştir" ile **aynı
motor**. Ağrıda eklenen tek şey iki eleme kuralıdır:
- aynı aileden olan hareketler çıkar,
- seviyesi daha yüksek olanlar çıkar.

Puanlama değişmez ve **benzerliği ödüllendirir**: ortak ana kas +3'e kadar, ortak yardımcı kas +1'e
kadar, aynı hareket kalıbı +2, aynı yük türü +0,5. Seviye farkı, o gün aynı kası çalıştıran diğer
hareketler ve haftalık hacim puan düşürür.
Yani ağrıyan harekete en çok benzeyen hareket en üste çıkar.

### Sabit lunge örneği
| Öneri | Puan | Neden |
|---|---|---|
| Squat | 4,8 | ana kaslar aynı (ön bacak, kalça) |
| Destekli yarım squat | 3,8 | aynı kasların çoğu |
| Sumo squat | 2,8 | kısmen aynı kaslar |
| Quad set | 2,0 | ön bacak |

Üç öneri gösterilir. Seansta aileden başka hareket varsa ya da puan dengesi değişirse sıra kayar.
Squat, kütüphanede diz için "sonra" (dikkat) işaretli; diz hassasiyeti seçilmemişse bu işaret
kullanılmaz. Diz ağrısı yüzünden bırakan biri ilk sırada yine dizi yükleyen bir hareket görür.

## Sağlık kısıtlamaları
| Bilgi | Kullanılıyor mu? |
|---|---|
| Diz / bel hassasiyeti tercihi | Evet. Diz seçiliyse ilk haftalarda squat ve sumo squat çıkar: destekli yarım squat, quad set, kısa ark, yana bacak kaldırma |
| Ön tarama | Evet: ihtiyatlı mod (darbe yok, düşük seviye); ciddi yanıtta seans zaten açılmaz |
| Zıplama, yer, sessizlik, ekipman, kaldırılan hareketler | Evet |
| Önceki seanslardaki rahatsızlık | Kısmen: 14 günde aynı ailede 2 bildirim o aileyi durdurur. Tek bildirim yalnız hassasiyet seçiliyse etkiler |
| **Bu seansta** bildirilen rahatsızlık | **Hayır.** Kayıt seans sonunda yazılır |

### Somut sonuçlar
1. **Aynı harekete geri dönme:** sabit lunge'da ağrı → Squat seçilir → squat'ta da ağrı → ilk öneri
   yeniden **Sabit lunge** (4,8 puan). Motor bu seansta ağrıttığını bilmez.
   **Yüksek öncelikli: `../YAPILACAKLAR.md` Y1.**
2. İlerleyen haftalarda diz hassasiyeti seçili kişiye de ilk öneri squat olur. Son 14 günde
   dizi ilgilendiren bir bildirim varsa squat yeniden çıkar.
3. Squat ailesinde 14 günde iki bildirim: squat türleri çıkar, quad set ve kısa ark kalır.

## Uygun alternatif yoksa
"Bunun yerine" satırları hiç çıkmaz; "Bu hareketi bugün çıkar", "Devam et" ve seansı bitirme kalır.
Neden öneri olmadığı yazılmaz. Seviye 1–2'deki 121 hareketin 69'unda (iki hareketlik örnek
seansta, ana bölümde) bu durum oluşur: plank, şınav, baldır yükseltme, bird dog…
Yolculuk dışındaki seanslarda (hazır program, kendi seansı, hızlı seans) alternatif hiç önerilmez.

## Ciddi belirti sonucu
Seans onaysız durur. Ekranda "Seans durduruldu", ardından: belirtiler geçmezse ya da şiddetliyse
sağlık profesyoneli; acil durumda 112. Seansın adı ve süresi, "Bitti".
- Belirtiye özel yönlendirme yok (göğüs ağrısı ile keskin eklem ağrısı aynı metni alır).
- Arama düğmesi yok.
- Uygulama sonraki antrenmanı engellemez; aynı gün yeni seans açılabilir. Bildirim yalnız harekete
  yazılır, "ciddi" olduğu saklanmaz.
- Almanca ve İspanyolcada metin İngilizcedir ve numara yerine "local emergency number" yazar.

## Klinik karar isteyen sorular (hiçbiri uygulanmadı)
1. Bu seansta ağrı bildirilen hareket ve ailesi, seansın kalanında önerilmesin mi?
2. Kısa bir "nerede?" sorusu eklensin mi; eklenirse hangi bölgeler?
3. Bölge bilinmiyorken aynı kasları yükleyen hareket önerilmeli mi, yoksa yalnız "çıkar" mı?
4. Ciddi belirtiden sonra aynı gün yeni antrenman açılırken uyarı çıksın mı?
