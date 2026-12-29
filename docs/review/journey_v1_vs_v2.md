# Exercise Journey — V1/V2 karşılaştırması

> Otomatik üretilir: `test/review/journey_compare_test.dart`. Profiller: denetimdeki P01–P23 (değişmeden) + sınır durumları E01–E08.
> Senaryolar ve sanal kullanıcı **simülasyondur** (sabit kapasite modeli), gerçek kullanıcı davranışı değildir.

| Metrik | V1 | V2 |
|---|---|---|
| Güvenlik ihlali (tüm profil × 7 senaryo × 12 hf) | 513 | 0 |
| Tek değişken duyarlılığı (17) | 8/17 | 16/17 |
| Hedef ayrışması: kilo/kas/kondisyon en yüksek Jaccard | 1.00 | 0.73 |
| Geri bildirim monotonluğu ihlali (23 profil) | 0 | 0 |
| Dolgu oranı (odak dışı yardımcı/mobilite) | %3.1 (264/8565) | %4.0 (277/6900) |
| Aynı aileden iki hareket içeren seans | 0/1380 | 0/1380 |
| Yüklü hareket içeren kuvvet seansı (ilk 2 hf) | P02 6/6, P07 6/6, P11 2/6, P13 6/6, P17 6/6, P20 0/4, P23 6/6, E01 2/6, E02 6/6, E06 6/6 | P02 8/8, P07 8/8, P11 6/6, P13 8/8, P17 6/8, P20 0/4, P23 6/6, E01 6/6, E02 8/8, E06 8/8 |
| Süre aşımı (> seçilen dk + 30 sn) | 185/1380 | 0/1380 |
| Açıklamasız kısa seans (< %80) | 390/1380 | 0/1380 |
| Ana hareketin ortalama kesintisiz süresi (hf) | 2.5 | 6.5 |
| Aynı yardımcı hareketin en uzun üst üste hf | 12 (P04 calf_raise) | 12 (P02 dumbbell_lateral_raise) |
| S2 hep kolay: ilk basamak ilerlemesi (medyan seans) | 12 (23/23 profilde) | 10 (23/23 profilde) |
| S2: 2 kolay seansla ilerleyen profil | 0 | 0 |
| S3 hep zor: "uygun" diyenden çok basamak çıkan (23 profil) | 0 | 0 |
| S3 hep zor: toplam basamak ilerlemesi | 437 | 88 |
| S1: toplam basamak ilerlemesi (23 profil) | 437 | 199 |
| S4 aradan sonraki ilk seans hacmi (arasız aynı seansa göre) | 10 gün → 72%, 20 gün → 75%, 35 gün → 77% | 10 gün → 73%, 20 gün → 68%, 35 gün → 59% |
| Düşük kapasite (yeni + 0 gün) profillerde planlı toparlanma seansı | 103 | 0 |
| Düşük kapasite profillerde uyarlanabilir (zorluğa tepki) toparlanma seansı | 0 | 0 |
| Toparlanma seansı süresi / seçilen süre (en düşük) | %50 | — |
| Belirsiz (aynı girdi, farklı çıktı) profil | 0 | 0 |
| S6: kalıcı dışlanan hareketin yeniden görünmesi | 266 | 0 |
| S7 düşük enerji: hareket değişen ya da hacmi artan seans | 0/344 | 0/344 |
| 10 dk + çok hedef: açıklama notu olan seans | 0/38 | 38/38 |

## Ayrıntı: V1

- Güvenlik ihlalleri (ilk 25): diz başlangıç: P08 #0 squat; diz başlangıç: P08 #2 skater_step; diz başlangıç: P08 #2 squat; diz başlangıç: P08 #3 squat; diz başlangıç: P08 #5 skater_step; diz başlangıç: P08 #5 squat; diz başlangıç: P08 #6 sumo_squat; diz başlangıç: P08 #7 skater_step; diz başlangıç: P08 #8 sumo_squat; diz başlangıç: P08 #9 sumo_squat; diz başlangıç: P08 #10 skater_step; diz başlangıç: P08 #11 sumo_squat; diz başlangıç: P08 #0 squat; diz başlangıç: P08 #2 skater_step; diz başlangıç: P08 #2 squat; diz başlangıç: P08 #3 squat; diz başlangıç: P08 #5 skater_step; diz başlangıç: P08 #5 squat; diz başlangıç: P08 #6 sumo_squat; diz başlangıç: P08 #7 skater_step; diz başlangıç: P08 #8 sumo_squat; diz başlangıç: P08 #9 sumo_squat; diz başlangıç: P08 #10 skater_step; diz başlangıç: P08 #11 sumo_squat; diz başlangıç: P08 #0 squat
- Karşılaştırma "deneyim newcomer → returning": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "deneyim newcomer → regular": Jaccard 0.65, hacim farkı %0, yapı aynı → FARKLI
- Karşılaştırma "şu an aktif gün 0 → 3": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef loseWeight → conditioning": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef loseWeight → buildMuscle": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+flexibility": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+posture": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "hedef sırası: posture>flexibility → flexibility>posture": Jaccard 0.25, hacim farkı %26, yapı farklı → FARKLI
- Karşılaştırma "ekipman none → mat": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ekipman none → dumbbell": Jaccard 0.71, hacim farkı %0, yapı aynı → FARKLI
- Karşılaştırma "ekipman mat → mat+dumbbell": Jaccard 0.71, hacim farkı %0, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 10 dk": Jaccard 0.86, hacim farkı %50, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 45 dk": Jaccard 0.61, hacim farkı %101, yapı aynı → FARKLI
- Karşılaştırma "gün 3 → 4": Jaccard 0.72, hacim farkı %25, yapı farklı → FARKLI
- Karşılaştırma "tercih yok → kneeFriendly": Jaccard 0.81, hacim farkı %3, yapı aynı → aynı
- Karşılaştırma "tercih yok → noFloor": Jaccard 0.39, hacim farkı %2, yapı aynı → FARKLI
- Karşılaştırma "posture: newcomer → regular": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Programı değiştirmeyen girdiler: deneyim newcomer → returning; şu an aktif gün 0 → 3; hedef loseWeight → conditioning; hedef loseWeight → buildMuscle; ikinci hedef ekle: loseWeight → loseWeight+flexibility; ikinci hedef ekle: loseWeight → loseWeight+posture; ekipman none → mat; tercih yok → kneeFriendly; posture: newcomer → regular
- Hacim P01 (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 8 hamstrings 2 glutes 10 calves 0 core 12 · 6. hf: chest 6 back 9 shoulders 3 biceps 1.5 triceps 3 quads 9 hamstrings 1.5 glutes 15 calves 0 core 9
- Hacim P02 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 8 biceps 5 triceps 5 quads 6 hamstrings 4 glutes 16 calves 0 core 32 · 6. hf: chest 8 back 14 shoulders 8 biceps 4 triceps 10 quads 12 hamstrings 6 glutes 26 calves 0 core 48
- Hacim P03 (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 4 calves 0 core 2 · 6. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 2 glutes 4 calves 0 core 0
- Hacim P04 (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 6 hamstrings 4 glutes 16 calves 2 core 32 · 6. hf: chest 8 back 16 shoulders 4 biceps 2 triceps 4 quads 12 hamstrings 2 glutes 22 calves 4 core 32
- Hacim P05 (çalışma seti/hf) · 2. hf: chest 0 back 2 shoulders 0 biceps 0.5 triceps 0 quads 0 hamstrings 2 glutes 5 calves 0 core 6 · 6. hf: chest 0 back 2 shoulders 0 biceps 0 triceps 0 quads 0 hamstrings 2 glutes 6 calves 0 core 6
- Hacim P06 (çalışma seti/hf) · 2. hf: chest 1 back 5 shoulders 0.5 biceps 1.5 triceps 0.5 quads 1 hamstrings 2.5 glutes 7 calves 0 core 9 · 6. hf: chest 1 back 5 shoulders 0.5 biceps 0 triceps 0.5 quads 1 hamstrings 3 glutes 8 calves 0 core 9
- Hacim P07 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 4 biceps 1 triceps 3 quads 6 hamstrings 4 glutes 16 calves 2 core 32 · 6. hf: chest 8 back 14 shoulders 12 biceps 4 triceps 6 quads 12 hamstrings 4 glutes 22 calves 0 core 24
- Hacim P08 (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 4 hamstrings 4 glutes 10 calves 0 core 12 · 6. hf: chest 6 back 9 shoulders 3 biceps 1.5 triceps 3 quads 6 hamstrings 4.5 glutes 15 calves 0 core 9
- Hacim P09 (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 10 hamstrings 1 glutes 12 calves 0 core 6 · 6. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 10 hamstrings 2 glutes 12 calves 0 core 0
- Hacim P10 (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 6 hamstrings 4 glutes 16 calves 8 core 32 · 6. hf: chest 8 back 16 shoulders 4 biceps 4 triceps 4 quads 12 hamstrings 2 glutes 22 calves 4 core 56
- Hacim P11 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 8 hamstrings 1 glutes 10 calves 0 core 12 · 6. hf: chest 6 back 6 shoulders 6 biceps 1.5 triceps 4.5 quads 9 hamstrings 1.5 glutes 15 calves 0 core 6
- Hacim P12 (çalışma seti/hf) · 2. hf: chest 3 back 3 shoulders 1.5 biceps 0 triceps 1.5 quads 3 hamstrings 0.5 glutes 6 calves 0 core 4 · 6. hf: chest 3 back 3 shoulders 1.5 biceps 0 triceps 1.5 quads 3 hamstrings 0.5 glutes 6 calves 0 core 3
- Hacim P13 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 6 biceps 1 triceps 3 quads 6 hamstrings 4 glutes 16 calves 0 core 32 · 6. hf: chest 8 back 14 shoulders 8 biceps 4 triceps 10 quads 12 hamstrings 6 glutes 22 calves 0 core 24
- Hacim P14 (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 4 calves 0 core 2 · 6. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 2 glutes 4 calves 0 core 0
- Hacim P15 (çalışma seti/hf) · 2. hf: chest 4 back 8 shoulders 2 biceps 2 triceps 2 quads 4 hamstrings 4 glutes 12 calves 0 core 18 · 6. hf: chest 6 back 9 shoulders 3 biceps 0 triceps 3 quads 6 hamstrings 6 glutes 18 calves 0 core 12
- Hacim P16 (çalışma seti/hf) · 2. hf: chest 1 back 1 shoulders 0.5 biceps 0 triceps 0.5 quads 5 hamstrings 0.5 glutes 6 calves 0 core 2 · 6. hf: chest 1 back 1 shoulders 0.5 biceps 0 triceps 0.5 quads 5 hamstrings 0.5 glutes 6 calves 0 core 0
- Hacim P17 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 4 biceps 2 triceps 2 quads 4 hamstrings 4 glutes 14 calves 0 core 32 · 6. hf: chest 8 back 12 shoulders 8 biceps 4 triceps 10 quads 8 hamstrings 8 glutes 28 calves 0 core 24
- Hacim P18 (çalışma seti/hf) · 2. hf: chest 2 back 4 shoulders 1 biceps 0 triceps 1 quads 0 hamstrings 4 glutes 10 calves 0 core 8 · 6. hf: chest 0 back 4 shoulders 0 biceps 0 triceps 0 quads 0 hamstrings 2.5 glutes 10 calves 0 core 12
- Hacim P19 (çalışma seti/hf) · 2. hf: chest 3 back 5 shoulders 1.5 biceps 1 triceps 1.5 quads 5 hamstrings 2.5 glutes 8 calves 0 core 6 · 6. hf: chest 4 back 6 shoulders 2 biceps 0 triceps 2 quads 6 hamstrings 0 glutes 9 calves 0 core 10
- Hacim P20 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 4 shoulders 2 biceps 0 triceps 2 quads 6 hamstrings 1 glutes 10 calves 4 core 14 · 6. hf: chest 8 back 8 shoulders 4 biceps 0 triceps 4 quads 12 hamstrings 2 glutes 16 calves 0 core 20
- Hacim P21 (kas) (çalışma seti/hf) · 2. hf: chest 3 back 5 shoulders 1.5 biceps 1 triceps 1.5 quads 5 hamstrings 2.5 glutes 8 calves 0 core 6 · 6. hf: chest 3 back 3 shoulders 1.5 biceps 0 triceps 1.5 quads 5 hamstrings 2 glutes 12 calves 0 core 6
- Hacim P22 (kas) (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 3 calves 0 core 1 · 6. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 3 calves 0 core 0
- Hacim P23 (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 6 biceps 7 triceps 2 quads 6 hamstrings 4 glutes 18 calves 0 core 28 · 6. hf: chest 8 back 12 shoulders 12 biceps 4 triceps 6 quads 12 hamstrings 8 glutes 28 calves 0 core 36
- Hacim E01 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 4 hamstrings 4 glutes 10 calves 0 core 24 · 6. hf: chest 8 back 12 shoulders 8 biceps 2 triceps 6 quads 8 hamstrings 6 glutes 20 calves 0 core 16
- Hacim E02 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 6 biceps 7 triceps 3 quads 6 hamstrings 4 glutes 16 calves 2 core 32 · 6. hf: chest 8 back 12 shoulders 12 biceps 4 triceps 6 quads 12 hamstrings 8 glutes 22 calves 0 core 36
- Hacim E03 (kas) (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 0.5 glutes 3 calves 0 core 1 · 6. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 3 calves 0 core 2
- Hacim E04 (kas) (çalışma seti/hf) · 2. hf: chest 2 back 6 shoulders 1 biceps 1 triceps 1 quads 2 hamstrings 3 glutes 8 calves 0 core 14 · 6. hf: chest 3 back 9 shoulders 1.5 biceps 1.5 triceps 1.5 quads 3 hamstrings 3 glutes 12 calves 0 core 12
- Hacim E05 (çalışma seti/hf) · 2. hf: chest 4 back 4 shoulders 2 biceps 0 triceps 2 quads 4 hamstrings 4 glutes 14 calves 2 core 14 · 6. hf: chest 7 back 7 shoulders 3.5 biceps 0 triceps 3.5 quads 6 hamstrings 6 glutes 22 calves 3 core 13
- Hacim E06 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 6 biceps 1 triceps 3 quads 6 hamstrings 4 glutes 16 calves 0 core 32 · 6. hf: chest 8 back 14 shoulders 8 biceps 4 triceps 10 quads 12 hamstrings 6 glutes 22 calves 0 core 24
- Hacim E07 (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 4 calves 2 core 8 · 6. hf: chest 4 back 4 shoulders 2 biceps 0 triceps 2 quads 4 hamstrings 4 glutes 8 calves 0 core 8
- Hacim E08 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 6 shoulders 2 biceps 1 triceps 2 quads 6 hamstrings 4 glutes 12 calves 0 core 12 · 6. hf: chest 5 back 5 shoulders 2.5 biceps 0 triceps 2.5 quads 8 hamstrings 3.5 glutes 19 calves 0 core 9

## Ayrıntı: V2

- Karşılaştırma "deneyim newcomer → returning": Jaccard 0.31, hacim farkı %4, yapı aynı → FARKLI
- Karşılaştırma "deneyim newcomer → regular": Jaccard 0.38, hacim farkı %16, yapı aynı → FARKLI
- Karşılaştırma "şu an aktif gün 0 → 3": Jaccard 0.36, hacim farkı %14, yapı aynı → FARKLI
- Karşılaştırma "hedef loseWeight → conditioning": Jaccard 0.50, hacim farkı %11, yapı farklı → FARKLI
- Karşılaştırma "hedef loseWeight → buildMuscle": Jaccard 0.73, hacim farkı %12, yapı farklı → FARKLI
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+flexibility": Jaccard 0.67, hacim farkı %3, yapı aynı → FARKLI
- Karşılaştırma "ikinci hedef ekle: loseWeight → loseWeight+posture": Jaccard 0.80, hacim farkı %10, yapı aynı → FARKLI
- Karşılaştırma "hedef sırası: posture>flexibility → flexibility>posture": Jaccard 0.31, hacim farkı %9, yapı farklı → FARKLI
- Karşılaştırma "ekipman none → mat": Jaccard 1.00, hacim farkı %0, yapı aynı → aynı
- Karşılaştırma "ekipman none → dumbbell": Jaccard 0.50, hacim farkı %14, yapı aynı → FARKLI
- Karşılaştırma "ekipman mat → mat+dumbbell": Jaccard 0.50, hacim farkı %14, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 10 dk": Jaccard 0.60, hacim farkı %45, yapı aynı → FARKLI
- Karşılaştırma "süre 20 → 45 dk": Jaccard 0.71, hacim farkı %66, yapı aynı → FARKLI
- Karşılaştırma "gün 3 → 4": Jaccard 0.77, hacim farkı %22, yapı farklı → FARKLI
- Karşılaştırma "tercih yok → kneeFriendly": Jaccard 0.73, hacim farkı %2, yapı aynı → FARKLI
- Karşılaştırma "tercih yok → noFloor": Jaccard 0.50, hacim farkı %4, yapı aynı → FARKLI
- Karşılaştırma "posture: newcomer → regular": Jaccard 0.31, hacim farkı %15, yapı aynı → FARKLI
- Programı değiştirmeyen girdiler: ekipman none → mat
- Hacim P01 (çalışma seti/hf) · 2. hf: chest 6 back 6 shoulders 3 biceps 2 triceps 3 quads 6 hamstrings 3 glutes 12 calves 0 core 6 · 6. hf: chest 7 back 7 shoulders 3.5 biceps 2 triceps 3.5 quads 7 hamstrings 3.5 glutes 14 calves 0 core 6
- Hacim P02 (kas) (çalışma seti/hf) · 2. hf: chest 8 back 10 shoulders 14 biceps 7 triceps 11.5 quads 10 hamstrings 9 glutes 26 calves 6 core 14 · 6. hf: chest 10 back 12 shoulders 13 biceps 8.5 triceps 13.5 quads 11 hamstrings 11 glutes 25 calves 8 core 12
- Hacim P03 (çalışma seti/hf) · 2. hf: chest 0 back 6 shoulders 0 biceps 1 triceps 0 quads 2 hamstrings 0 glutes 2 calves 0 core 0 · 6. hf: chest 0 back 6 shoulders 0 biceps 1 triceps 0 quads 3 hamstrings 0 glutes 3 calves 0 core 0
- Hacim P04 (çalışma seti/hf) · 2. hf: chest 8 back 7 shoulders 4 biceps 2.5 triceps 4 quads 9 hamstrings 3.5 glutes 16 calves 0 core 10 · 6. hf: chest 9 back 8 shoulders 4.5 biceps 2.5 triceps 4.5 quads 9 hamstrings 4 glutes 19 calves 0 core 10
- Hacim P05 (çalışma seti/hf) · 2. hf: chest 0 back 6 shoulders 0 biceps 1 triceps 0 quads 0 hamstrings 1 glutes 2 calves 0 core 0 · 6. hf: chest 0 back 6 shoulders 0 biceps 1 triceps 0 quads 0 hamstrings 0 glutes 0 calves 0 core 2
- Hacim P06 (çalışma seti/hf) · 2. hf: chest 2 back 10 shoulders 1 biceps 2 triceps 1 quads 2 hamstrings 3 glutes 8 calves 0 core 0 · 6. hf: chest 2 back 10 shoulders 1 biceps 2 triceps 1 quads 2 hamstrings 1 glutes 4 calves 0 core 2
- Hacim P07 (kas) (çalışma seti/hf) · 2. hf: chest 6 back 9 shoulders 10 biceps 3.5 triceps 7.5 quads 10 hamstrings 8 glutes 21 calves 4 core 4 · 6. hf: chest 7 back 8 shoulders 11.5 biceps 4.5 triceps 9 quads 8 hamstrings 10 glutes 23 calves 6 core 4
- Hacim P08 (çalışma seti/hf) · 2. hf: chest 6 back 6 shoulders 3 biceps 2 triceps 3 quads 6 hamstrings 3 glutes 14 calves 0 core 6 · 6. hf: chest 7 back 7 shoulders 3.5 biceps 2 triceps 3.5 quads 8 hamstrings 3.5 glutes 15 calves 0 core 6
- Hacim P09 (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 1 triceps 1 quads 6 hamstrings 2 glutes 12 calves 0 core 0 · 6. hf: chest 2 back 2 shoulders 1 biceps 1 triceps 1 quads 6 hamstrings 2 glutes 12 calves 0 core 0
- Hacim P10 (çalışma seti/hf) · 2. hf: chest 9 back 12 shoulders 4.5 biceps 3 triceps 4.5 quads 12 hamstrings 3 glutes 22 calves 2 core 20 · 6. hf: chest 12 back 15 shoulders 6 biceps 4 triceps 6 quads 18 hamstrings 4 glutes 26 calves 2 core 16
- Hacim P11 (kas) (çalışma seti/hf) · 2. hf: chest 7 back 7 shoulders 3.5 biceps 0 triceps 3.5 quads 6 hamstrings 3 glutes 16 calves 0 core 6 · 6. hf: chest 6 back 6 shoulders 3 biceps 3 triceps 3 quads 7 hamstrings 3 glutes 13 calves 0 core 4
- Hacim P12 (çalışma seti/hf) · 2. hf: chest 4 back 2 shoulders 2 biceps 0 triceps 2 quads 6 hamstrings 0 glutes 8 calves 0 core 2 · 6. hf: chest 5 back 4 shoulders 2.5 biceps 0 triceps 2.5 quads 7 hamstrings 0 glutes 7 calves 0 core 0
- Hacim P13 (kas) (çalışma seti/hf) · 2. hf: chest 6 back 9 shoulders 10 biceps 3.5 triceps 7.5 quads 9 hamstrings 9 glutes 19 calves 5 core 5 · 6. hf: chest 6 back 8 shoulders 11 biceps 5.5 triceps 8.5 quads 9 hamstrings 10 glutes 20 calves 6 core 5
- Hacim P14 (çalışma seti/hf) · 2. hf: chest 0 back 2 shoulders 0 biceps 0 triceps 0 quads 2 hamstrings 1 glutes 4 calves 0 core 0 · 6. hf: chest 0 back 3 shoulders 0 biceps 0 triceps 0 quads 3 hamstrings 1 glutes 5 calves 0 core 0
- Hacim P15 (çalışma seti/hf) · 2. hf: chest 2 back 6 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 2 glutes 6 calves 0 core 6 · 6. hf: chest 2 back 10 shoulders 1 biceps 2.5 triceps 1 quads 2 hamstrings 2 glutes 6 calves 0 core 6
- Hacim P16 (çalışma seti/hf) · 2. hf: chest 2 back 0 shoulders 1 biceps 0 triceps 1 quads 4 hamstrings 2 glutes 8 calves 0 core 0 · 6. hf: chest 2 back 0 shoulders 1 biceps 0 triceps 1 quads 4 hamstrings 2 glutes 8 calves 0 core 0
- Hacim P17 (kas) (çalışma seti/hf) · 2. hf: chest 11 back 8 shoulders 5.5 biceps 0 triceps 5.5 quads 10 hamstrings 3 glutes 18 calves 0 core 8 · 6. hf: chest 13 back 10 shoulders 6.5 biceps 3 triceps 6.5 quads 12 hamstrings 4 glutes 20 calves 0 core 8
- Hacim P18 (çalışma seti/hf) · 2. hf: chest 2 back 6 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 2 glutes 8 calves 0 core 2 · 6. hf: chest 2 back 6 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 2 glutes 8 calves 0 core 2
- Hacim P19 (çalışma seti/hf) · 2. hf: chest 4 back 2 shoulders 2 biceps 1 triceps 2 quads 6 hamstrings 0 glutes 8 calves 0 core 4 · 6. hf: chest 4 back 2 shoulders 2 biceps 1 triceps 2 quads 6 hamstrings 0 glutes 6 calves 0 core 4
- Hacim P20 (kas) (çalışma seti/hf) · 2. hf: chest 8 back 9 shoulders 4 biceps 3.5 triceps 4 quads 8 hamstrings 10 glutes 20 calves 0 core 6 · 6. hf: chest 6 back 10 shoulders 3 biceps 4 triceps 3 quads 9 hamstrings 2.5 glutes 20 calves 0 core 8
- Hacim P21 (kas) (çalışma seti/hf) · 2. hf: chest 6 back 2 shoulders 3 biceps 1 triceps 3 quads 8 hamstrings 3 glutes 14 calves 0 core 2 · 6. hf: chest 8 back 2 shoulders 4 biceps 1 triceps 4 quads 8 hamstrings 3 glutes 14 calves 0 core 2
- Hacim P22 (kas) (çalışma seti/hf) · 2. hf: chest 3 back 2 shoulders 1.5 biceps 0 triceps 1.5 quads 4 hamstrings 0 glutes 4 calves 0 core 0 · 6. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 4 hamstrings 0 glutes 4 calves 0 core 2
- Hacim P23 (çalışma seti/hf) · 2. hf: chest 9 back 12 shoulders 4.5 biceps 4.5 triceps 4.5 quads 12 hamstrings 3 glutes 18 calves 2 core 10 · 6. hf: chest 12 back 14 shoulders 6 biceps 4 triceps 6 quads 15 hamstrings 4 glutes 23 calves 2 core 12
- Hacim E01 (kas) (çalışma seti/hf) · 2. hf: chest 6 back 6 shoulders 3 biceps 3 triceps 3 quads 6 hamstrings 3 glutes 12 calves 4 core 6 · 6. hf: chest 9 back 9 shoulders 4.5 biceps 4.5 triceps 4.5 quads 6 hamstrings 2 glutes 8 calves 3 core 6
- Hacim E02 (kas) (çalışma seti/hf) · 2. hf: chest 8 back 8 shoulders 10 biceps 6 triceps 10 quads 11 hamstrings 3 glutes 22 calves 6 core 15 · 6. hf: chest 10 back 12 shoulders 16 biceps 8.5 triceps 13.5 quads 11 hamstrings 11.5 glutes 26 calves 8 core 12
- Hacim E03 (kas) (çalışma seti/hf) · 2. hf: chest 4 back 2 shoulders 2 biceps 1 triceps 2 quads 4 hamstrings 1 glutes 6 calves 0 core 0 · 6. hf: chest 4 back 2 shoulders 2 biceps 1 triceps 2 quads 4 hamstrings 1 glutes 6 calves 0 core 0
- Hacim E04 (kas) (çalışma seti/hf) · 2. hf: chest 2 back 8 shoulders 1 biceps 2 triceps 1 quads 6 hamstrings 2 glutes 10 calves 0 core 4 · 6. hf: chest 2 back 10 shoulders 1 biceps 2.5 triceps 1 quads 7 hamstrings 2 glutes 11 calves 0 core 6
- Hacim E05 (çalışma seti/hf) · 2. hf: chest 6 back 6 shoulders 3 biceps 0 triceps 3 quads 6 hamstrings 3 glutes 16 calves 0 core 10 · 6. hf: chest 7 back 6 shoulders 3.5 biceps 0 triceps 3.5 quads 7 hamstrings 3 glutes 17 calves 0 core 8
- Hacim E06 (kas) (çalışma seti/hf) · 2. hf: chest 7 back 6 shoulders 5.5 biceps 2 triceps 4.5 quads 10 hamstrings 6 glutes 16 calves 2 core 8 · 6. hf: chest 9 back 8 shoulders 6.5 biceps 2.5 triceps 5.5 quads 12 hamstrings 9 glutes 23 calves 0 core 8
- Hacim E07 (çalışma seti/hf) · 2. hf: chest 2 back 2 shoulders 1 biceps 0 triceps 1 quads 2 hamstrings 1 glutes 4 calves 0 core 0 · 6. hf: chest 3 back 4 shoulders 1.5 biceps 0 triceps 1.5 quads 4 hamstrings 2 glutes 8 calves 0 core 0
- Hacim E08 (kas) (çalışma seti/hf) · 2. hf: chest 7 back 8 shoulders 3.5 biceps 2 triceps 3.5 quads 8 hamstrings 6 glutes 18 calves 2 core 4 · 6. hf: chest 8 back 9 shoulders 4 biceps 2 triceps 4 quads 8 hamstrings 5 glutes 16 calves 2 core 2
