# Exercise Journey — V1/V2 karşılaştırması

> Otomatik üretilir: `test/review/journey_compare_test.dart`. Profiller: denetimdeki P01–P23 (değişmeden) + sınır durumları E01–E08.
> Senaryolar ve sanal kullanıcı **simülasyondur** (sabit kapasite modeli), gerçek kullanıcı davranışı değildir.

| Metrik | V1 |
|---|---|
| Güvenlik ihlali (tüm profil × 7 senaryo × 12 hf) | 600 |
| Tek değişken duyarlılığı (17) | 9/17 |
| Hedef ayrışması: kilo/kas/kondisyon en yüksek Jaccard | 1.00 |
| Geri bildirim monotonluğu ihlali (23 profil) | 11 |
| Dolgu oranı (odak dışı yardımcı/mobilite) | %2.9 (248/8615) |
| Aynı aileden iki hareket içeren seans | 535/1380 |
| Yüklü hareket içeren kuvvet seansı (ilk 2 hf) | P02 6/6, P07 6/6, P11 0/6, P13 6/6, P17 2/6, P20 0/4, P23 6/6, E01 0/6, E02 6/6, E06 6/6 |
| Süre aşımı (> seçilen dk + 30 sn) | 103/1380 |
| Açıklamasız kısa seans (< %80) | 341/1380 |
| Ana hareketin ortalama kesintisiz süresi (hf) | 2.9 |
| Aynı yardımcı hareketin en uzun üst üste hf | 12 (P01 wall_plank) |
| S2 hep kolay: ilk basamak ilerlemesi (medyan seans) | 16 (23/23 profilde) |
| S2: 2 kolay seansla ilerleyen profil | 0 |
| S3 hep zor: toplam basamak ilerlemesi | 435 |
| S1: toplam basamak ilerlemesi (23 profil) | 396 |
| S4 aradan sonraki ilk seans hacmi (arasız aynı seansa göre) | 10 gün → 86%, 20 gün → 90%, 35 gün → 82% |
| Düşük kapasite (yeni + 0 gün) profillerde planlı toparlanma seansı | 103 |
| Toparlanma seansı süresi / seçilen süre (en düşük) | %46 |
| Belirsiz (aynı girdi, farklı çıktı) profil | 0 |
| S6: kalıcı dışlanan hareketin yeniden görünmesi | 268 |
| S7 düşük enerji: hareket değişen ya da hacmi artan seans | 0/344 |
| 10 dk + çok hedef: açıklama notu olan seans | 0/38 |

## Ayrıntı: V1

- Güvenlik ihlalleri (ilk 25): diz başlangıç: P08 #0 squat; diz başlangıç: P08 #0 skater_step; diz başlangıç: P08 #2 skater_step; diz başlangıç: P08 #2 squat; diz başlangıç: P08 #2 sumo_squat; diz başlangıç: P08 #3 squat; diz başlangıç: P08 #3 skater_step; diz başlangıç: P08 #5 skater_step; diz başlangıç: P08 #5 squat; diz başlangıç: P08 #5 sumo_squat; diz başlangıç: P08 #6 sumo_squat; diz başlangıç: P08 #7 skater_step; diz başlangıç: P08 #8 sumo_squat; diz başlangıç: P08 #9 sumo_squat; diz başlangıç: P08 #10 skater_step; diz başlangıç: P08 #11 sumo_squat; diz başlangıç: P08 #0 squat; diz başlangıç: P08 #0 skater_step; diz başlangıç: P08 #2 skater_step; diz başlangıç: P08 #2 squat; diz başlangıç: P08 #2 sumo_squat; diz başlangıç: P08 #3 squat; diz başlangıç: P08 #3 skater_step; diz başlangıç: P08 #5 skater_step; diz başlangıç: P08 #5 squat
- Karşılaştırma "deneyim newcomer → returning": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "deneyim newcomer → regular": Jaccard 0.47, hacim farkı %2, yapı aynı → FARKLI
- Karşılaştırma "şu an aktif gün 0 → 3": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef loseWeight → conditioning": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef loseWeight → buildMuscle": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+flexibility": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+posture": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef sırası: posture>flexibility → flexibility>posture": Jaccard 0.28, hacim farkı %15, yapı farklı → FARKLI
- Karşılaştırma "ekipman none → mat": Jaccard 0.44, hacim farkı %12, yapı aynı → FARKLI
- Karşılaştırma "ekipman none → dumbbell": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ekipman mat → mat+dumbbell": Jaccard 0.87, hacim farkı %1, yapı aynı → aynı
- Karşılaştırma "süre 20 → 10 dk": Jaccard 0.75, hacim farkı %66, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 45 dk": Jaccard 0.60, hacim farkı %76, yapı aynı → FARKLI
- Karşılaştırma "gün 3 → 4": Jaccard 0.69, hacim farkı %31, yapı farklı → FARKLI
- Karşılaştırma "tercih yok → kneeFriendly": Jaccard 0.79, hacim farkı %1, yapı aynı → FARKLI
- Karşılaştırma "tercih yok → noFloor": Jaccard 0.44, hacim farkı %13, yapı aynı → FARKLI
- Karşılaştırma "posture: newcomer → regular": Jaccard 0.71, hacim farkı %9, yapı aynı → FARKLI
- Programı değiştirmeyen girdiler: deneyim newcomer → returning; şu an aktif gün 0 → 3; hedef loseWeight → conditioning; hedef loseWeight → buildMuscle; ikinci hedef ekle: loseWeight → loseWeight+flexibility; ikinci hedef ekle: loseWeight → loseWeight+posture; ekipman none → dumbbell; ekipman mat → mat+dumbbell
- Monotonluk ihlali P01: hareket sayısı kolay/uygun/zor 5/6/6, hacim 178/168/134
- Monotonluk ihlali P05: hareket sayısı kolay/uygun/zor 3/4/4, hacim 54/64/50
- Monotonluk ihlali P07: hareket sayısı kolay/uygun/zor 8/9/10, hacim 266/242/258
- Monotonluk ihlali P08: hareket sayısı kolay/uygun/zor 5/6/6, hacim 178/168/134
- Monotonluk ihlali P11: hareket sayısı kolay/uygun/zor 5/6/6, hacim 178/168/134
- Monotonluk ihlali P13: hareket sayısı kolay/uygun/zor 8/9/10, hacim 268/244/260
- Monotonluk ihlali P14: hareket sayısı kolay/uygun/zor 7/8/9, hacim 113/124/115
- Monotonluk ihlali P15: hareket sayısı kolay/uygun/zor 6/6/7, hacim 124/100/140
- Monotonluk ihlali P16: hareket sayısı kolay/uygun/zor 4/5/4, hacim 48/70/64
- Monotonluk ihlali P17: hareket sayısı kolay/uygun/zor 9/9/10, hacim 286/240/242
- Monotonluk ihlali P22: hareket sayısı kolay/uygun/zor 4/5/4, hacim 45/47/60
- Hacim P02 (set/hf) · 2. hf: quads 28 glutes 20 hamstrings 2 chest 4 back 10 shoulders 40 arms 12 core 40 · 6. hf: quads 24 glutes 28 hamstrings 4 chest 8 back 20 shoulders 44 arms 24 core 60
- Hacim P07 (set/hf) · 2. hf: quads 20 glutes 20 hamstrings 2 chest 4 back 10 shoulders 26 arms 6 core 34 · 6. hf: quads 18 glutes 23 hamstrings 4 chest 7 back 14 shoulders 30 arms 17 core 29
- Hacim P11 (set/hf) · 2. hf: quads 12 glutes 14 hamstrings 0 chest 4 back 4 shoulders 20 arms 4 core 12 · 6. hf: quads 12 glutes 18 hamstrings 0 chest 6 back 6 shoulders 24 arms 12 core 15
- Hacim P13 (set/hf) · 2. hf: quads 20 glutes 16 hamstrings 2 chest 4 back 8 shoulders 24 arms 6 core 34 · 6. hf: quads 18 glutes 23 hamstrings 4 chest 7 back 18 shoulders 23 arms 21 core 29
- Hacim P20 (set/hf) · 2. hf: quads 18 glutes 14 hamstrings 0 chest 4 back 4 shoulders 18 arms 4 core 18 · 6. hf: quads 28 glutes 20 hamstrings 4 chest 8 back 12 shoulders 32 arms 8 core 16
- Hacim P22 (set/hf) · 2. hf: quads 4 glutes 2 hamstrings 0 chest 2 back 3 shoulders 4 arms 2 core 1 · 6. hf: quads 3 glutes 3 hamstrings 0 chest 3 back 5 shoulders 7 arms 3 core 1
- Hacim E01 (set/hf) · 2. hf: quads 20 glutes 16 hamstrings 0 chest 4 back 8 shoulders 26 arms 4 core 26 · 6. hf: quads 12 glutes 24 hamstrings 4 chest 8 back 16 shoulders 44 arms 16 core 28
- Hacim E02 (set/hf) · 2. hf: quads 28 glutes 20 hamstrings 2 chest 4 back 10 shoulders 36 arms 14 core 38 · 6. hf: quads 20 glutes 24 hamstrings 4 chest 8 back 12 shoulders 56 arms 20 core 60
- Hacim E03 (set/hf) · 2. hf: quads 5 glutes 3 hamstrings 0 chest 2 back 3 shoulders 4 arms 2 core 1 · 6. hf: quads 5 glutes 3 hamstrings 0 chest 3 back 5 shoulders 8 arms 3 core 1
- Hacim E08 (set/hf) · 2. hf: quads 14 glutes 14 hamstrings 0 chest 4 back 8 shoulders 21 arms 5 core 12 · 6. hf: quads 13 glutes 15 hamstrings 0 chest 6 back 7 shoulders 19 arms 6 core 10
