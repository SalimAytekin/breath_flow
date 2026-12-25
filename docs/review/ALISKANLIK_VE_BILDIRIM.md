# Alışkanlık, ödül ve bildirim

25 Aralık 2026. Durum: **öneri, onay bekliyor**. Yalnız "Bugün ne var" bölümü koddan doğrulandı.

## Bugün ne var (kod)

| Konu | Durum |
|---|---|
| Kutlama animasyonu | Yalnız yolculuk haftası, dönemi ya da yolculuk bitince (`CoachMessage.celebrate`) ve Premium alınınca. Sıradan antrenmanın sonunda yok |
| Antrenman sonu | Bu haftanın sapı büyür (1,5 sn), sesli "Güzel iş çıkardın", tek titreşim |
| Rekor | Hesaplanıyor ama antrenman bitince **söylenmiyor**; yalnız Geçmiş'teki ayrıntıda yazar (`session_detail.dart`) |
| Rozet | 12 tane. Yenisi antrenman sonunda küçük satır olarak gelir |
| Seri | Haftalık ("3 hafta üst üste"). Doğru seçim: günlük seri dinlenmeyi cezalandırır |
| Bildirim | Tek tür: antrenman günü, her hafta **aynı cümle** |
| Bildirim hatası | O gün antrenmanını yapmış kişiye de "Bugün antrenman günü" gelir; antrenman bitince o günkü bildirim iptal edilmez |
| Ara veren kişi | Uygulamayı açmazsa ona özel bir bildirim yok |

## Neden bağımlı oluruz

1. **Ödül hemen gelir.** Sporun bedeli bugün, karşılığı haftalar sonra. Uygulamanın işi ödülü
   bugüne çekmek.
2. **Ödülün bir kısmı beklenmedik.** Dopamin, beklenenden iyi çıkan ödüle tepki verir;
   tamamen beklenen ödüle vermez (Schultz). Her seferinde aynı konfeti birkaç haftada söner.
3. **Emek verilen şey bırakılmaz.** Sıfırlanan sayaç değil, biriken eser.
4. **Bitişe yaklaşınca hız artar.** Yolun bir kısmı baştan dolu gelirse daha çok kişi bitirir
   (Nunes ve Drèze, 2006).
5. **Kaçıranı geri getirmek, kaçırmayanı ödüllendirmekten değerli.** 61.293 spor salonu üyesiyle
   yapılan denemede en iyi sonuç, kaçırdıktan sonra dönene verilen küçük ödüldü: +%27
   (Milkman, Nature 2021).

Oyunlaştırmanın ölçülen etkisi küçük–orta (16 çalışma, g = 0,42; Mazeas 2022). Mucize değil.

## Bizim fark: bağımlılık değil alışkanlık

Hedef haftada 3–4 antrenman. Her gün içeri çeken bir uygulama dinlenmeyi bozar. Ölçülecek
sayı uygulamada geçen süre değil: kişi başına haftalık antrenman ve 4. haftada kalanlar.

Yapılmayacaklar: şans kutusu, günlük seri, silinen ilerleme, suçlayan bildirim, beden
eleştirisi. Fazla kilolu kişilerde utanç, spordan kaçmayla birlikte görülüyor
(ilişki; neden–sonuç kanıtı değil).

## Ödül sistemi

| Ne zaman | Ne olur |
|---|---|
| Set biter | Geçen seferi geçtiyse o anda: ses, titreşim, "En iyin" |
| Antrenman biter | Heykel: her set bir vuruş (`docs/design/heykel`) |
| Beklenmedik | Rekor, yeni açılan bölge, "ilk günkünün iki katı" gibi gerçek sayılar. Yalnız gerçekten olduysa |
| Hafta tamam | Heykelin çevresi aydınlanır, hafta özeti |
| Ara verip dönen | Dönüş antrenmanında vuruşlar iki kat |
| Heykel biter | Yenisi başlar; bitenler sergide durur |

İlk antrenmanda heykelin yüzü açılır: kişi ilk gün somut bir şey kazanır.

## Bildirim planı

Hepsi telefonda kurulur, sunucu gerekmez. Günde en çok 1, haftada en çok 4.

| Tür | Ne zaman | Örnek |
|---|---|---|
| Antrenman günü | Seçilen saat; o gün yapıldıysa **gelmez** | "Üst vücut, 28 dk. Şınavda en iyin 12." |
| Haftanın sonu | Cumartesi, hedefe 1 kaldıysa | "Haftayı kapatmaya bir antrenman kaldı." |
| Kaçırınca | Kaçan günün ertesi, bir kez | "Dün kaçtı, olur. Bugün dönersen vuruşların iki kat." |
| Hafta özeti | Pazar akşamı, antrenman varsa | "3 antrenman, 84 dk. Göğsün açıldı." |
| Uzun ara | 7. ve 21. gün; sonra susar | "Heykelin seni bekliyor. 10 dakikayla başla." |

- Cümle her seferinde kişinin kendi sayısından kurulur. Adım öneren bildirimlerin etkisi 6
  haftalık denemede başta büyüktü, zamanla söndü (HeartSteps, 44 kişi).
- Telefon ekranında kilo, vücut ölçüsü ya da sağlık bilgisi yazmaz.
- Profil'de her tür ayrı kapatılır. Reklam ve Premium teklifi bildirimle gönderilmez.
- İzin bugünkü gibi ilk antrenmandan sonra istenir.

## Karar bekleyenler (fizyoterapist)

- İlk antrenmanlar bilerek kolay mı olmalı? Antrenman **sırasında** iyi hissetmek sonraki
  aylarda spora devam etmeyi öngörüyor, sonrasında iyi hissetmek öngörmüyor (Rhodes ve Kates, 2015).
- Antrenman azalan zorlukla mı bitmeli? Şiddeti azalarak biten egzersiz daha iyi
  hatırlanıyor (Zenko, 2016; 46 kişi, bisiklet).

## Kaynaklar

- Milkman 2021: https://penntoday.upenn.edu/news/wharton-study-best-ways-boost-workout-habits
- Mazeas 2022: https://www.jmir.org/2022/1/e26779
- Schultz 2016: https://pmc.ncbi.nlm.nih.gov/articles/PMC4826767
- Nunes ve Drèze 2006: https://econpapers.repec.org/RePEc:oup:jconrs:v:32:y:2006:i:4:p:504-512
- HeartSteps 2019: https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341
- Rhodes ve Kates 2015: https://link.springer.com/10.1007/s12160-015-9704-5
- Zenko 2016: https://scholars.duke.edu/publication/1150338
- Utanç ve spordan kaçma: https://pmc.ncbi.nlm.nih.gov/articles/PMC11121544

Kaynakların özetleri okundu, tam metinleri okunmadı.
