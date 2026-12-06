# Hedef Yolculuğu — tasarım önerisi

Tarih: 2026-12-07 · Durum: **taslak, onay bekliyor** · Dal: `feat/evenly-app`

Amaç: kullanıcıyı uygulamanın ortasına bırakmamak. İlk günden "nereye gidiyorum, ne kadar
sürer, bugün ne yapıyorum, ilerliyor muyum" sorularının cevabı ekranda olmalı. Bu belge
onaylanınca kod yazılır; yolda karar değiştirmemek için bütün kararlar burada.

## 1. Bugün ne var, sorun ne?

- Onboarding cevaplarına göre **hazır 23 programdan biri seçiliyor** (`BodyContent.recommend`):
  hedef uyumu, seviye, süre ve ücretsiz olmasına göre puan.
- Her program **1–3 seans şablonunun** 3–6 hafta tekrarı. Örnek: Active Start, 4 hafta boyunca
  aynı 2 seansın dönüşümlü tekrarı.
- Kişiye göre değişen tek şey: ekipman ve tercihe göre hareket değişimi, "kolay / zor"
  cevabıyla ±%10 yoğunluk.
- Hedefin ölçüsü, süresi, fazı, kontrol noktası yok. Kullanıcı "10 kilo vermek istiyorum"
  dese de uygulama "4 haftalık Active Start" diyor ve sonrası belli değil.

## 2. Kararlar (2026-12-07)

1. **Hedef Yolculuğu zorunlu.** Onboarding'in sonucu bir program değil, bir yolculuktur.
2. **Yapay zeka sohbeti yok.**
3. **Kişisel, kural tabanlı koç mesajları var.** İnternetsiz çalışır, maliyeti yok, fizyoterapist
   dilinde yazılır.
4. **Sayfalarda hareket olmalı.** Egzersiz videolarından ayrı olarak genel arayüz durağan
   olmamalı.

## 3. Kullanıcının gördüğü akış

```
Onboarding (9 adım, mevcut)
  └─ yeni: hedef ayrıntısı (kilo hedefi varsa hedef kilo)
       ↓
"Yolculuğun hazır" ekranı
  Hedef: 10 kg ver + güçlen
  Tahmini süre: 18–24 hafta  (haftada ~0,5 kg)
  [Temel 4 hf] ── [Gelişim 6 hf] ── [Güçlenme 6 hf] ── [Sürdürme]
  Haftan: Pzt Alt vücut · Çar Üst vücut · Cum Tüm vücut + kondisyon
  İlk adım: Başlangıç testi (5 dk)
       ↓
Bugün sekmesi
  Koç mesajı · Bugünün görevi · Hafta şeridi · Yolculuk ilerleme çizgisi
```

## 4. Hedef ve süre modeli

Birden çok hedef seçildiyse **ilk hedef süreyi belirler**, diğerleri haftalık plana blok ekler.

| Hedef | Ölçü | Süre | Kontrol testleri |
|---|---|---|---|
| Kilo vermek | Hedef kilo (isteğe bağlı) | Kilo farkı ÷ 0,5 kg/hafta; aralık olarak gösterilir, en fazla 26 hafta, sonra Sürdürme | Kilo (isteğe bağlı), 30 sn otur-kalk, 1 dk yerinde koşu ritmi |
| Kas geliştirmek | Güç testleri | 16 hafta | Şınav (seviyeye göre duvar/diz/tam), 30 sn otur-kalk, plank süresi |
| Daha iyi duruş | Dayanıklılık ve mobilite | 8 hafta | Plank, YTW tekrar, duvar melek hareketi kontrolü |
| Esneklik | Hareket açıklığı | 8 hafta | Otur-uzan (kendi bildirimi), kalça mobilitesi |
| Kondisyon | Dayanıklılık | 12 hafta | 1 dk yerinde koşu, 30 sn otur-kalk, seans sonrası efor |
| Denge | Denge süresi | 8 hafta | Tek ayak duruş (sn), 30 sn otur-kalk |

- Kilo hızı varsayılanı haftada 0,5 kg; vücut ağırlığının haftada %1'ini geçmez.
- Ekranda her zaman: "Kilo değişimi beslenme, uyku ve günlük hareketle birlikte belirlenir.
  Hareket kısmı bizde." Hiçbir zaman söz verilmez.
- 30 sn otur-kalk (CDC STEADI) ve tek ayak duruş geçerliliği bilinen, evde güvenle yapılabilen
  testler.

## 5. Fazlar

| Faz | Amaç | Yoğunluk | İlerleme |
|---|---|---|---|
| Temel | Hareketi öğrenmek, alışkanlık | Kolay seviye, 2 set | Tekrar artar |
| Gelişim | Hacim | 2–3 set | Tekrar → set → zor varyasyon |
| Güçlenme | Yoğunluk | 3 set, zor varyasyonlar | Zor varyasyon, tempo |
| Sürdürme | Kazanımı korumak | Haftada 2–3 seans | Döngüsel |

- Her 4. hafta **toparlanma haftası**: hacim %30 düşer.
- Faz geçişinden önce kontrol testi.
- İlerleme kuralı (çift ilerleme): hedef tekrar aralığının üstü 2 seans üst üste rahat
  yapılınca bir sonraki seviye. "Zor geldi" cevabı ilerlemeyi bir seans geciktirir.

## 6. Haftalık plan şablonları

Onboarding'deki "haftada kaç gün" cevabına göre. Örnek: kilo vermek + kas.

| Gün sayısı | Plan |
|---|---|
| 2 | Tüm vücut A · Tüm vücut B + kondisyon |
| 3 | Alt vücut + core · Üst vücut (itme/çekme) · Tüm vücut + kondisyon |
| 4 | Alt vücut · Üst vücut · Kondisyon + core · Tüm vücut |
| 5 | 4 günlük plan + "aktif gün" (10–15 dk yürüyüş veya mobilite) |

- Duruş hedefinde günler "Sırt ve kürek kemiği", "Boyun ve omuz", "Core ve kalça" olur.
- Denge hedefinde her güne denge bloğu eklenir.
- Gün adları ekranda görünür: "Bugün: Alt vücut + core, 24 dk".
- Bölünmüş "biceps günü" programı yok. Evde yeni başlayana haftada 2–3 kez tüm kas
  gruplarını çalıştırmak daha uygun. Gün adları amacı yine net gösterir.

## 7. Seans nasıl kurulur

Hazır şablon yerine **hareket kalıbı yuvaları**. Her güne kalıp listesi:

```
Alt vücut + core:  ısınma(2) · çömelme · kalça menteşesi · tek bacak · core (anti-ekstansiyon) · kondisyon bitişi
Üst vücut:         ısınma(2) · yatay itme · yatay çekme · dikey itme · core (anti-rotasyon) · omuz sağlığı
Tüm vücut + kond.: ısınma(2) · çömelme · itme · çekme · taşıma/fonksiyonel · kondisyon aralığı
```

- Her yuvaya o faz ve seviyedeki uygun hareketlerden biri seçilir. Haftadan haftaya
  döndürülür, aynı hareket en fazla 2 hafta üst üste gelir.
- Ekipman ve "zıplama olmasın" gibi tercihler bugünkü gibi uygulanır.
- Süre onboarding'deki dakikaya göre: yuva sayısı ve set ayarlanır.

**Gerekli içerik işi:** 97 harekete `pattern` alanı eklenecek (squat, hinge, lunge, push_h,
push_v, pull_h, core_anti_ext, core_anti_rot, carry, cardio, mobility, balance, breathing).
Taslağı ben çıkarırım, fizyoterapist onaylar.

**Kütüphane boşluğu:** ekipmansız **çekme** hareketi zayıf (superman, YTW). Ekipmansız çekme
için havluyla kürek (izometrik) gibi yeni hareketler gerekiyor.

## 8. Aksama kuralları (sürdürülebilirlik)

- Kaçan seans planı bozmaz: hafta kayar, "geride kaldın" denmez.
- 1 hafta ara: aynı yerden devam, ilk seans %20 hafif.
- 2+ hafta ara: "yeniden başlangıç haftası" önerilir, faz bir hafta geri gider.
- Seansta "bugün yorgunum" → kısa sürüm (mevcut kısa/standart/uzun yapısı).
- Ağrı ya da tıbbi soru yok; genel güvenlik notu onboarding'de kalır.

## 9. Kişisel koç mesajları (kural tabanlı)

Bugün sekmesinin en üstünde bir kart ve seans sonunda bir satır. Mesaj, duruma göre seçilen bir
şablondan oluşturulur; isim, hedef, hafta ve sayılarla kişiselleşir. Örnekler:

| Durum | Mesaj |
|---|---|
| Seans günü, sabah | "Günaydın. Bugün alt vücut günü, 24 dakika. Geçen hafta squat'ta 12 tekrara çıktın." |
| Dün seans yapıldı | "Dün 3 seansın 3'ünü tamamladın. Bugün dinlenme günü; istersen 10 dk yürüyüş." |
| Gün kaçtı | "Dün olmadı, sorun değil. Planı bir gün kaydırdım, bugün devam." |
| Test yaklaşıyor | "Bu hafta 4. hafta testi var. Başlangıçta 30 saniyede 9 kez kalkmıştın." |
| Test sonrası | "9'dan 13'e çıktın, %44 daha iyi. Gelişim fazına geçiyoruz." |
| Faz geçişi | "Temel faz bitti. Artık 3 set ve biraz daha zor varyasyonlar." |
| 2 hafta ara | "Tekrar hoş geldin. Bu hafta yeniden başlangıç haftası, hafif başlıyoruz." |
| Pazar | Haftalık özet: seans sayısı, dakika, kcal, bir sonraki hafta. |

- Yaklaşık 40 şablon, tr/en. Ton: suçlamayan, sayıyla konuşan, kısa.
- İsteğe bağlı bildirim: seans günü sabahı, kullanıcının seçtiği saatte.

## 10. Arayüzde hareket

Hepsi Flutter'ın kendi animasyonlarıyla, ek paket olmadan. "Hareketi azalt" ayarı açıksa
kapanır (`MediaQuery.disableAnimations`).

- Sayfa açılışında kartların sırayla gelmesi (kısa kayma ve belirme).
- Sayılar sayarak artar (dakika, kcal, test sonucu).
- İlerleme halkaları ve hafta şeridi dolarak çizilir.
- Yolculuk haritasında yol çizgisinin çizilmesi, bulunulan noktada nabız gibi atan işaret.
- Bugün kartındaki fotoğrafta çok yavaş yakınlaşma (Ken Burns).
- Karta basınca hafif küçülme; seans, test ve faz bitişinde sade bir kutlama.
- Mind'daki nefes dairesi bu dilin örneği; aynı his diğer sekmelere taşınır.

## 11. Ekranlar

| Ekran | Değişiklik |
|---|---|
| Onboarding | Hedef kilo adımı (yalnızca "kilo vermek" seçildiyse) |
| Yolculuğun hazır | Yeni: hedef, süre, fazlar, haftalık plan, başlangıç testi |
| Bugün | Koç mesajı + bugünün görevi + yolculuk çizgisi; "aktif program" kartı kalkar |
| Yolculuk haritası | Yeni, tam ekran: fazlar, hafta, test sonuçları, tahmini bitiş |
| Test ekranı | Yeni: 4 test, zamanlayıcı ve sayaç, sonuç kaydı |
| Body | Hazır 23 program "ek seanslar ve kısa molalar" olarak kalır |
| İlerleme | Test sonuçları grafiği eklenir |

## 12. Veri

- `Journey`: hedefler, hedef kilo, başlangıç tarihi, fazlar, hafta, haftalık plan, test sonuçları.
- Cihazda saklanır; hesap yedeğinde mevcut `progress` belgesinin içinde gider. Böylece Firestore
  kurallarını yeniden yüklemek gerekmez.
- Hedef kilo, kilo gibi yalnızca cihazda kalır.

## 13. Uygulama sırası

| Faz | İçerik | Bağımlılık |
|---|---|---|
| J1 | `pattern` etiketleri, seans üretici, faz ve ilerleme kuralları, birim testleri | Etiket onayı |
| J2 | Yolculuk oluşturma, "Yolculuğun hazır", Bugün, harita | J1 |
| J3 | Başlangıç ve kontrol testleri, İlerleme grafiği | J2 |
| J4 | Koç mesajları (+ isteğe bağlı bildirim) | J2 |
| J5 | Arayüz hareketleri, tüm sekmeler | Bağımsız, J1 ile paralel yapılabilir |

Her faz ayrı commit; emülatörde kontrol, düzen testleri.

## 14. Onayını istediğim fizyoterapi kararları

1. Faz süreleri ve hedef başına toplam süre (bölüm 4–5) uygun mu?
2. Kilo hızı varsayılanı haftada 0,5 kg, üst sınır %1 vücut ağırlığı. Uygun mu?
3. Kontrol testleri: 30 sn otur-kalk, şınav (seviyeye göre), plank, tek ayak duruş, 1 dk yerinde koşu. Ekleme ya da çıkarma?
4. Haftalık plan şablonları (bölüm 6) ve gün başına kalıp yuvaları (bölüm 7).
5. Ekipmansız çekme için eklenecek hareketler.
6. 2+ hafta arada bir hafta geri gitme kuralı.
