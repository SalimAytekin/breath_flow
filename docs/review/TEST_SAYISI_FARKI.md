# 1811 ile 1571 test arasındaki fark (2026-12-23)

İki sürümün **bütün testleri yeniden çalıştırıldı** ve adları tek tek karşılaştırıldı.

| | Eski (`174efca`) | Üç aşamadan sonra (`9d47e7e`) | Bu değişiklikle |
|---|---|---|---|
| Normal testler | 1520 | 1571 | 1577 |
| Ekran çizimi testleri (`test/design_prototypes`) | 291 | 291, **çalıştırılmadı** | 291 |
| Toplam | **1811** | 1862 | **1868** |
| Raporda söylenen | 1811 | 1571 | |

`9d47e7e` sütunu bu değişiklikteki 6 yeni test çıkarılarak bulundu; ayrıca çalıştırılmadı.

**Neden:** Test betiği hızlandırılırken ekran çizimi testleri dışarıda bırakıldı ve rapor bunu belirtmedi. Bu 291 test silinmedi
ve devre dışı değildi, yalnız o tur çalıştırılmadı. Bu turda hepsi çalıştırıldı ve geçti.

- **Devre dışı (`skip`):** yok, iki sürümde de.
- **Silinen test dosyası:** yok.
- **Adı kalkan 29 test:** hepsi onayladığın akış değişikliğiyle yerine yenisi yazılan testler.

| Dosya | Kalkan | Yerine gelen |
|---|---|---|
| `screens_layout_test` | 24: kaldırılan iki tanıtım sayfasının ekran boyutları | 24: karşılama ve vücut bilgisi ekranları, aynı boyutlar |
| `intro_test` | 2: Bugün ve Body tanıtımları | 2: tanıtım yok; ağrı bilgisi ilk antrenmanda |
| `onboarding_flow_test` | 1: en fazla üç hedef | 2: ilk kurulumda iki hedef; sağlık kontrolü penceresi |
| `today_state_test` | 1: ilk gün test önde | 2: ilk gün antrenman önde |
| `glass_today_test` | 1: testi erteleme | 1: test antrenmanın altında |

- **Eklenen 86 test:** yukarıdaki 31, hesap 23, hesapsız kullanım 12, "Planın hazır" 10, hesap geri yükleme 4, kamera kurulumu ve karşılama 6.
