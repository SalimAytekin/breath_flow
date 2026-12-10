# Exercise Journey — V1/V2 karşılaştırması

> Otomatik üretilir: `test/review/journey_compare_test.dart`. Profiller: denetimdeki P01–P23 (değişmeden) + sınır durumları E01–E08.
> Senaryolar ve sanal kullanıcı **simülasyondur** (sabit kapasite modeli), gerçek kullanıcı davranışı değildir.

| Metrik | V1 | V2 |
|---|---|---|
| Güvenlik ihlali (tüm profil × 7 senaryo × 12 hf) | 530 | 0 |
| Tek değişken duyarlılığı (17) | 6/17 | 16/17 |
| Hedef ayrışması: kilo/kas/kondisyon en yüksek Jaccard | 1.00 | 0.80 |
| Geri bildirim monotonluğu ihlali (23 profil) | 0 | 0 |
| Dolgu oranı (odak dışı yardımcı/mobilite) | %3.1 (274/8750) | %3.4 (236/6958) |
| Aynı aileden iki hareket içeren seans | 0/1380 | 0/1380 |
| Yüklü hareket içeren kuvvet seansı (ilk 2 hf) | P02 6/6, P07 6/6, P11 0/6, P13 6/6, P17 2/6, P20 0/4, P23 6/6, E01 0/6, E02 6/6, E06 6/6 | P02 8/8, P07 8/8, P11 6/6, P13 8/8, P17 6/8, P20 0/4, P23 6/6, E01 6/6, E02 8/8, E06 8/8 |
| Süre aşımı (> seçilen dk + 30 sn) | 188/1380 | 0/1380 |
| Açıklamasız kısa seans (< %80) | 399/1380 | 0/1380 |
| Ana hareketin ortalama kesintisiz süresi (hf) | 2.4 | 7.3 |
| Aynı yardımcı hareketin en uzun üst üste hf | 12 (P04 calf_raise) | 12 (P02 dumbbell_lying_triceps_extension) |
| S2 hep kolay: ilk basamak ilerlemesi (medyan seans) | 12 (23/23 profilde) | 10 (20/23 profilde) |
| S2: 2 kolay seansla ilerleyen profil | 0 | 0 |
| S3 hep zor: toplam basamak ilerlemesi | 444 | 0 |
| S1: toplam basamak ilerlemesi (23 profil) | 444 | 157 |
| S4 aradan sonraki ilk seans hacmi (arasız aynı seansa göre) | 10 gün → 72%, 20 gün → 75%, 35 gün → 78% | 10 gün → 74%, 20 gün → 76%, 35 gün → 60% |
| Düşük kapasite (yeni + 0 gün) profillerde planlı toparlanma seansı | 103 | 0 |
| Düşük kapasite profillerde uyarlanabilir (zorluğa tepki) toparlanma seansı | 0 | 103 |
| Toparlanma seansı süresi / seçilen süre (en düşük) | %51 | %59 |
| Belirsiz (aynı girdi, farklı çıktı) profil | 0 | 0 |
| S6: kalıcı dışlanan hareketin yeniden görünmesi | 275 | 0 |
| S7 düşük enerji: hareket değişen ya da hacmi artan seans | 0/344 | 0/344 |
| 10 dk + çok hedef: açıklama notu olan seans | 0/38 | 38/38 |

## Ayrıntı: V1

- Güvenlik ihlalleri (ilk 25): diz başlangıç: P08 #0 squat; diz başlangıç: P08 #2 skater_step; diz başlangıç: P08 #2 squat; diz başlangıç: P08 #3 squat; diz başlangıç: P08 #5 skater_step; diz başlangıç: P08 #5 squat; diz başlangıç: P08 #6 sumo_squat; diz başlangıç: P08 #7 skater_step; diz başlangıç: P08 #8 sumo_squat; diz başlangıç: P08 #9 sumo_squat; diz başlangıç: P08 #10 skater_step; diz başlangıç: P08 #11 sumo_squat; diz başlangıç: P08 #0 squat; diz başlangıç: P08 #2 skater_step; diz başlangıç: P08 #2 squat; diz başlangıç: P08 #3 squat; diz başlangıç: P08 #5 skater_step; diz başlangıç: P08 #5 squat; diz başlangıç: P08 #6 sumo_squat; diz başlangıç: P08 #7 skater_step; diz başlangıç: P08 #8 sumo_squat; diz başlangıç: P08 #9 sumo_squat; diz başlangıç: P08 #10 skater_step; diz başlangıç: P08 #11 sumo_squat; diz başlangıç: P08 #0 squat
- Karşılaştırma "deneyim newcomer → returning": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "deneyim newcomer → regular": Jaccard 0.58, hacim farkı %9, yapı aynı → FARKLI
- Karşılaştırma "şu an aktif gün 0 → 3": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef loseWeight → conditioning": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef loseWeight → buildMuscle": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+flexibility": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+posture": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef sırası: posture>flexibility → flexibility>posture": Jaccard 0.20, hacim farkı %3, yapı farklı → FARKLI
- Karşılaştırma "ekipman none → mat": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ekipman none → dumbbell": Jaccard 0.87, hacim farkı %1, yapı aynı → aynı
- Karşılaştırma "ekipman mat → mat+dumbbell": Jaccard 0.87, hacim farkı %1, yapı aynı → aynı
- Karşılaştırma "süre 20 → 10 dk": Jaccard 0.86, hacim farkı %55, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 45 dk": Jaccard 0.61, hacim farkı %112, yapı aynı → FARKLI
- Karşılaştırma "gün 3 → 4": Jaccard 0.72, hacim farkı %28, yapı farklı → FARKLI
- Karşılaştırma "tercih yok → kneeFriendly": Jaccard 0.81, hacim farkı %2, yapı aynı → aynı
- Karşılaştırma "tercih yok → noFloor": Jaccard 0.44, hacim farkı %13, yapı aynı → FARKLI
- Karşılaştırma "posture: newcomer → regular": Jaccard 0.83, hacim farkı %6, yapı aynı → aynı
- Programı değiştirmeyen girdiler: deneyim newcomer → returning; şu an aktif gün 0 → 3; hedef loseWeight → conditioning; hedef loseWeight → buildMuscle; ikinci hedef ekle: loseWeight → loseWeight+flexibility; ikinci hedef ekle: loseWeight → loseWeight+posture; ekipman none → mat; ekipman none → dumbbell; ekipman mat → mat+dumbbell; tercih yok → kneeFriendly; posture: newcomer → regular
- Hacim P02 (set/hf) · 2. hf: quads 19 glutes 29 hamstrings 9 chest 6 back 7 shoulders 17 arms 14 core 39 · 6. hf: quads 28 glutes 42 hamstrings 8 chest 12 back 18 shoulders 22 arms 24 core 64
- Hacim P07 (set/hf) · 2. hf: quads 15 glutes 23 hamstrings 9 chest 6 back 7 shoulders 12 arms 9 core 39 · 6. hf: quads 20 glutes 34 hamstrings 6 chest 10 back 18 shoulders 20 arms 18 core 30
- Hacim P11 (set/hf) · 2. hf: quads 11 glutes 13 hamstrings 5 chest 4 back 4 shoulders 8 arms 4 core 19 · 6. hf: quads 15 glutes 20 hamstrings 5 chest 6 back 9 shoulders 11 arms 12 core 14
- Hacim P13 (set/hf) · 2. hf: quads 15 glutes 22 hamstrings 9 chest 6 back 7 shoulders 14 arms 8 core 39 · 6. hf: quads 20 glutes 30 hamstrings 8 chest 10 back 18 shoulders 14 arms 24 core 30
- Hacim P20 (set/hf) · 2. hf: quads 15 glutes 17 hamstrings 3 chest 4 back 4 shoulders 6 arms 4 core 16 · 6. hf: quads 24 glutes 28 hamstrings 10 chest 8 back 8 shoulders 10 arms 8 core 20
- Hacim P22 (set/hf) · 2. hf: quads 5 glutes 4 hamstrings 2 chest 2 back 2 shoulders 3 arms 2 core 1 · 6. hf: quads 4 glutes 6 hamstrings 2 chest 4 back 3 shoulders 3 arms 3 core 2
- Hacim E01 (set/hf) · 2. hf: quads 12 glutes 17 hamstrings 6 chest 4 back 4 shoulders 10 arms 4 core 31 · 6. hf: quads 12 glutes 24 hamstrings 6 chest 8 back 18 shoulders 14 arms 20 core 22
- Hacim E02 (set/hf) · 2. hf: quads 19 glutes 29 hamstrings 9 chest 6 back 7 shoulders 15 arms 15 core 39 · 6. hf: quads 28 glutes 46 hamstrings 10 chest 12 back 16 shoulders 28 arms 18 core 64
- Hacim E03 (set/hf) · 2. hf: quads 4 glutes 3 hamstrings 1 chest 2 back 2 shoulders 3 arms 2 core 1 · 6. hf: quads 3 glutes 3 hamstrings 3 chest 2 back 2 shoulders 3 arms 2 core 2
- Hacim E08 (set/hf) · 2. hf: quads 11 glutes 16 hamstrings 6 chest 5 back 5 shoulders 10 arms 4 core 19 · 6. hf: quads 15 glutes 23 hamstrings 8 chest 7 back 6 shoulders 8 arms 6 core 14

## Ayrıntı: V2

- Karşılaştırma "deneyim newcomer → returning": Jaccard 0.36, hacim farkı %11, yapı aynı → FARKLI
- Karşılaştırma "deneyim newcomer → regular": Jaccard 0.43, hacim farkı %33, yapı aynı → FARKLI
- Karşılaştırma "şu an aktif gün 0 → 3": Jaccard 0.36, hacim farkı %33, yapı aynı → FARKLI
- Karşılaştırma "hedef loseWeight → conditioning": Jaccard 0.46, hacim farkı %28, yapı farklı → FARKLI
- Karşılaştırma "hedef loseWeight → buildMuscle": Jaccard 0.80, hacim farkı %17, yapı farklı → FARKLI
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+flexibility": Jaccard 0.64, hacim farkı %1, yapı aynı → FARKLI
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+posture": Jaccard 0.64, hacim farkı %11, yapı aynı → FARKLI
- Karşılaştırma "hedef sırası: posture>flexibility → flexibility>posture": Jaccard 0.40, hacim farkı %35, yapı farklı → FARKLI
- Karşılaştırma "ekipman none → mat": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ekipman none → dumbbell": Jaccard 0.80, hacim farkı %0, yapı aynı → FARKLI
- Karşılaştırma "ekipman mat → mat+dumbbell": Jaccard 0.80, hacim farkı %0, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 10 dk": Jaccard 0.67, hacim farkı %44, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 45 dk": Jaccard 0.69, hacim farkı %50, yapı aynı → FARKLI
- Karşılaştırma "gün 3 → 4": Jaccard 0.75, hacim farkı %41, yapı farklı → FARKLI
- Karşılaştırma "tercih yok → kneeFriendly": Jaccard 0.70, hacim farkı %2, yapı aynı → FARKLI
- Karşılaştırma "tercih yok → noFloor": Jaccard 0.55, hacim farkı %5, yapı aynı → FARKLI
- Karşılaştırma "posture: newcomer → regular": Jaccard 0.33, hacim farkı %38, yapı aynı → FARKLI
- Programı değiştirmeyen girdiler: ekipman none → mat
- Hacim P02 (set/hf) · 2. hf: quads 11 glutes 24 hamstrings 11 chest 6 back 14 shoulders 16 arms 28 core 14 · 6. hf: quads 16 glutes 24 hamstrings 12 chest 7 back 14 shoulders 16 arms 37 core 14
- Hacim P07 (set/hf) · 2. hf: quads 16 glutes 21 hamstrings 8 chest 8 back 12 shoulders 15 arms 19 core 7 · 6. hf: quads 14 glutes 18 hamstrings 8 chest 7 back 12 shoulders 14 arms 23 core 9
- Hacim P11 (set/hf) · 2. hf: quads 6 glutes 15 hamstrings 5 chest 6 back 6 shoulders 4 arms 6 core 9 · 6. hf: quads 9 glutes 18 hamstrings 6 chest 8 back 8 shoulders 5 arms 8 core 10
- Hacim P13 (set/hf) · 2. hf: quads 15 glutes 23 hamstrings 10 chest 8 back 12 shoulders 14 arms 21 core 7 · 6. hf: quads 14 glutes 17 hamstrings 10 chest 7 back 12 shoulders 14 arms 25 core 9
- Hacim P20 (set/hf) · 2. hf: quads 8 glutes 16 hamstrings 5 chest 6 back 6 shoulders 3 arms 6 core 12 · 6. hf: quads 13 glutes 20 hamstrings 5 chest 7 back 9 shoulders 4 arms 8 core 14
- Hacim P22 (set/hf) · 2. hf: quads 5 glutes 5 hamstrings 0 chest 2 back 2 shoulders 2 arms 2 core 2 · 6. hf: quads 4 glutes 4 hamstrings 0 chest 4 back 2 shoulders 2 arms 4 core 0
- Hacim E01 (set/hf) · 2. hf: quads 8 glutes 14 hamstrings 3 chest 6 back 6 shoulders 4 arms 7 core 6 · 6. hf: quads 12 glutes 24 hamstrings 9 chest 9 back 11 shoulders 6 arms 14 core 11
- Hacim E02 (set/hf) · 2. hf: quads 11 glutes 21 hamstrings 6 chest 6 back 9 shoulders 10 arms 19 core 12 · 6. hf: quads 17 glutes 27 hamstrings 10 chest 7 back 15 shoulders 19 arms 35 core 12
- Hacim E03 (set/hf) · 2. hf: quads 4 glutes 6 hamstrings 2 chest 4 back 2 shoulders 2 arms 4 core 0 · 6. hf: quads 4 glutes 6 hamstrings 2 chest 4 back 2 shoulders 2 arms 4 core 0
- Hacim E08 (set/hf) · 2. hf: quads 12 glutes 19 hamstrings 8 chest 6 back 6 shoulders 3 arms 6 core 5 · 6. hf: quads 12 glutes 22 hamstrings 9 chest 7 back 8 shoulders 4 arms 9 core 4
