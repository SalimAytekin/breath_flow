# Alışkanlık, ödül ve bildirim

25 Aralık 2026. Durum: günlük bildirim ve geçmişteki kendinle yarış uygulandı. İlerleme'nin ana görseli (heykel
ya da başka bir fikir) seçilmedi; aşağıda ona bağlı satırlar öneridir.
"Bugün ne var" tablosu değişiklikten önceki hâli anlatır.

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
| Set biter | Geçen seferi ya da rekoru geçtiyse o anda yazar (**uygulandı**, aşağıda) |
| Antrenman biter | Bugünün rekorları (**uygulandı**). Öneri: heykelde her set bir vuruş (`docs/design/heykel`) |
| Beklenmedik | Rekor, yeni açılan bölge, "ilk günkünün iki katı" gibi gerçek sayılar. Yalnız gerçekten olduysa |
| Hafta tamam | Heykelin çevresi aydınlanır, hafta özeti |
| Ara verip dönen | Dönüş antrenmanında vuruşlar iki kat |
| Heykel biter | Yenisi başlar; bitenler sergide durur |

İlk antrenmanda heykelin yüzü açılır: kişi ilk gün somut bir şey kazanır (öneri).

## Geçmişteki kendinle yarış (uygulandı, 25 Aralık 2026)

Kod: `strength.dart` (`SetRace`, `sessionWins`), oynatıcı, `set_entry.dart`, seans özeti.

| Nerede | Ne görünür |
|---|---|
| Set sırasında | "3 gün önceki sen: 8 tekrar" ve sayaçta geçen seferin yerini gösteren amber çizgi. Çizgi geçilince hafif titreşim |
| Dinlenirken | "Yeni rekor: +2 tekrar" ya da "Geçen sefere göre +2 kg". Kişi sayıyı düzeltince yeniden hesaplanır |
| Antrenman bitince | "Bugünün rekorları: Şınav 11 → 14 tekrar". Rekor yoksa geçen seferi geçenler |
| Ses | Rekor varsa "Güzel iş çıkardın. Bugün rekor kırdın." |

- Kötü gün hiçbir yerde söylenmez. İlk kez yapılan harekette yarış yoktur.
- Yalnız aynı biçimde yapılanlar karşılaştırılır: yavaş tekrar normalle, kilolu set kilosuzla yarışmaz.
- "Geçen seferki seni geçtin" set sırasında yalnız kamera saydıysa yazar; tempo sayacı kişiyi görmez.
- Süreler, hedefler ve kayıtlar değişmedi.

## Bildirimler (uygulandı, 25 Aralık 2026)

Hepsi telefonda kurulur, sunucu gerekmez. Kod: `journey_reminder.dart` (takvim),
`reminder_widgets.dart` (cümleler, ayar, güncel tutma).

| Gün | Bildirim |
|---|---|
| Antrenman günü | "Üst vücut, 28 dk" · "Şınav: en iyin 12 tekrar. Bugün kaç olacak?" |
| Haftaya bir antrenman kaldı | "Haftayı kapatmaya 1 antrenman" |
| Dünkü antrenman kaçtı | "Dünkü antrenman duruyor. Kaçırmak sorun değil…" (üst üste söylenmez) |
| Dinlenme günü | Sırayla nefes, kısa mola, akşam uyku sesi |
| Pazar | "Bu hafta 3 antrenman. Toplam 84 dk" |

- Günde en çok bir. O gün antrenman yapıldıysa gelmez; dinlenme gününde nefes de yeter.
- Hafta hedefi dolduysa kalan antrenman günlerinde antrenman istenmez.
- Uygulama 5 gün açılmazsa haftada en çok ikiye iner, yaklaşık 5 haftadan sonra susar.
- Ayar: her gün (varsayılan) ya da yalnız antrenman günleri; saat seçilir. İzin ilk antrenmandan sonra istenir.
- Kilit ekranında kilo, ölçü ve sağlık bilgisi yazmaz. Kilitli (Premium) antrenmana çağrılmaz.
- Dokununca ilgili sekme açılır (nefes ve uyku: Mind).

Günlük bildirimin kanıtı karışık: 350 kişilik denemede bildirim uygulamanın o saat içinde açılmasını
3,5 kat artırdı, ama uygulamada kalma süresi değişmedi (Bell 2023). Calm'da günlük hatırlatma
kuranlar yaklaşık 3 kat fazla kaldı; istekli kişiler kurmuş da olabilir. Yayından sonra
`reminder_open` ve `reminder_set` olaylarıyla ölçülmeli.

## Karar bekleyenler (fizyoterapist)

- İlk antrenmanlar bilerek kolay mı olmalı? Antrenman **sırasında** iyi hissetmek sonraki
  aylarda spora devam etmeyi öngörüyor, sonrasında iyi hissetmek öngörmüyor (Rhodes ve Kates, 2015).
- Antrenman azalan zorlukla mı bitmeli? Şiddeti azalarak biten egzersiz daha iyi
  hatırlanıyor (Zenko, 2016; 46 kişi, bisiklet).

## Kaynaklar

- Bell 2023: https://pmc.ncbi.nlm.nih.gov/articles/PMC10337295
- Calm: https://amplitude.com/blog/calm-increased-retention-amplitude
- Milkman 2021: https://penntoday.upenn.edu/news/wharton-study-best-ways-boost-workout-habits
- Mazeas 2022: https://www.jmir.org/2022/1/e26779
- Schultz 2016: https://pmc.ncbi.nlm.nih.gov/articles/PMC4826767
- Nunes ve Drèze 2006: https://econpapers.repec.org/RePEc:oup:jconrs:v:32:y:2006:i:4:p:504-512
- HeartSteps 2019: https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341
- Rhodes ve Kates 2015: https://link.springer.com/10.1007/s12160-015-9704-5
- Zenko 2016: https://scholars.duke.edu/publication/1150338
- Utanç ve spordan kaçma: https://pmc.ncbi.nlm.nih.gov/articles/PMC11121544

Kaynakların özetleri okundu, tam metinleri okunmadı.
