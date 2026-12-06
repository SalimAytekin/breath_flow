# Veri haritası ve hesap senkronu

_Güncelleme: 2026-12-06 · dal `feat/evenly-app`_

Uygulama **önce cihazda** çalışır (giriş isteğe bağlı). Veri SharedPreferences'ta durur. Giriş yapılınca
Firestore'daki `users/{uid}/…` altına yedeklenir ve başka cihazla birleştirilir. Sunucuda hesaplama yok:
Analiz/İlerleme ekranları cihazdaki veriden hesaplanır. Bu bilinçli bir seçim: hassas veri (uyku, rüya)
sunucuda işlenmez ve uygulama çevrimdışı çalışır.

## 1. Ne nerede

| Veri | Cihaz (SharedPreferences) | Hesap (Firestore) | Kim kullanır | Birleştirme |
|---|---|---|---|---|
| Seans geçmişi (Body + Mind nefes), plan ilerlemesi, aktif plan, yoğunluk | `evenly_body_progress_v1` | `evenly/progress` | Bugün, İlerleme, Mind özeti | geçmiş birleşir; ilerleme büyük olan; plan/yoğunluk son değişen |
| Body profili (hedef, süre, ekipman, onboarding) | `evenly_body_profile_v1` | `evenly/profile` | Bugün, Body, İlerleme | son değişen |
| Koç seans özetleri (yalnız sayılar, görüntü yok) | `evenly_coach_history_v1` | `evenly/coach` | Koç, İlerleme | birleşir (en fazla 100) |
| Uyku kayıtları | `sleep_entries` (+ `sleep_deleted_v1`) | `sleep_entries/{YYYY-MM-DD}` | Uyku merkezi, analiz | gün başına son değişen, silme işaretli |
| Rüya günlüğü | `journal_entries` (+ `journal_deleted_v1`) | `journal_entries/{YYYY-MM-DD}` | Rüya günlüğü | gün başına son değişen, silme işaretli |
| Tercihler, favoriler, günlük hedef, hatırlatıcı | `UserPreferencesProvider` anahtarları | `preferences`, `favorites`, `stats`, `activities` | Profil, Mind | değişmedi (eski mantık) |
| Premium | `PremiumProvider` | `premium`, `users/{uid}` | her yer | **değişmedi** — sunucu doğrulaması önerisi `docs/security/SECURITY_REVIEW.md` |
| Koç deneme hakkı | `evenly_coach_trials_used` | — | Koç | yalnız cihaz |

Kod: `lib/core/sync/` (gün anahtarlı birleştirme), `lib/evenly/sync/` (Evenly yedeği),
`lib/services/user_data_sync_service.dart` (`CloudStore` Firestore uygulaması).
Bağlantı: `lib/main.dart` → `_setupSyncCallbacks` (giriş: tam senkron, çıkış: temizlik).

## 2. Düzeltilen hatalar

1. **Silinen uyku/günlük kaydı geri geliyordu.** Silme yalnız cihazdan yapılıyordu ya da hesaptaki belge
   siliniyordu; diğer cihaz ya da sonraki senkron kaydı geri yüklüyordu. Artık hesapta `deleted: true` +
   `updatedAt` işareti kalır (eski alanlar korunur, mağazadaki eski sürüm belgeyi okumaya devam eder).
   Çevrimdışı silme cihazda işaretli tutulur, bağlanınca yazılır.
2. **Birleştirmede hep cihaz kazanıyordu.** Başka cihazdaki düzenleme ezilirdi. Artık her kayıtta
   `updatedAt` var; en yeni kazanır. Zamanı olmayan eski belgeler en eski sayılır.
3. **Hesaptan yalnız son 30 gün (uyku) / 90 gün (günlük) okunuyordu.** Yeni telefonda eski geçmiş
   gelmiyordu, analiz eksik kalıyordu. Artık tüm koleksiyon okunur.
4. **Rüya günlüğü iki yerde tutuluyordu** (eski ekranın `sleep_journal_entries` kopyası ve
   `JournalProvider`). Tek kaynak `JournalProvider`; eski kopya bir kez taşınır (anahtar yedek olarak kalır,
   çıkışta silinir).
5. **Body/Mind seansları, plan ilerlemesi, Koç özetleri ve Body profili hiç yedeklenmiyordu.**
   Telefon değişince ya da uygulama silinince İlerleme ekranı sıfırlanıyordu. Artık `evenly/*` belgelerine
   yedekleniyor.
6. Senkron sürerken eklenen kayıt senkron bitince kaybolabiliyordu; çağrılar artık sıraya giriyor.

## 3. Hesap değişimi ve çıkış

- Çıkış: uyku, günlük, tercihler, premium (eski davranış) ve Evenly ilerlemesi/Koç kayıtları cihazdan silinir.
  Evenly'de hesaba yazılamamış değişiklik varsa (çevrimdışı) **silinmez**; aynı hesap girince yüklenir,
  başka hesap girerse o zaman silinir. Body profili cihaz ayarı gibi kalır.
- Girişsiz yapılan seanslar ilk giren hesaba eklenir.

## 4. Firestore kuralları

- `users/{uid}/evenly/{progress|profile|coach}`: yalnız sahibi; yalnız `{v, json, updatedAt}`; `json`
  metin ve 900 KB'den küçük. `firestore.rules` (canlı dosya) ve `firebase/proposed/firestore.rules`
  (premium sıkılaştırmalı öneri) ikisine de eklendi.
- Testler (emülatör, bu oturumda çalıştırıldı ve geçti):

```bash
cd functions && npm install
```
```bash
npm run test:rules:live
```
```bash
npm run test:rules
```

## 5. Yayına alma (ürün sahibi yapar)

Yeni sürüm `evenly/*` belgelerine yazar; canlı kurallar bu yolu bilmediği için **kurallar deploy
edilmeden** yazmalar reddedilir (uygulama çalışır, yalnız yedek olmaz). Sıra:

1. Kuralları yayınla (yalnız `firestore.rules`; premium önerisi ayrı iş, `SECURITY_REVIEW.md` §4):
```bash
firebase deploy --only firestore:rules --project breathe-flow-app
```
2. Uygulamanın yeni sürümünü yayınla. Eski sürüm yeni belge biçimini okuyabilir (fazladan alanlar
   yok sayılır); eski sürümün yazdığı zamansız belgeler yeni sürümde en eski sayılır.

İndeks gerekmez (tüm sorgular tek koleksiyon okuması ya da belge okuması).

## 6. Telefonda bakılacaklar

1. Girişli iki cihaz (ya da sil-yükle): birinde uyku kaydı ekle → ötekinde Uyku merkezine gir → kayıt geldi mi?
   Birinde sil → ötekinde açınca gitti mi, tekrar açınca geri gelmiyor mu?
2. Rüya günlüğünde eski kayıtların hepsi görünüyor mu (taşıma), yinelenen kayıt var mı?
3. Bir Body seansı ve bir Mind nefesi bitir → uygulamayı sil, yükle, aynı hesapla gir → İlerleme ve
   aktif plan geri geldi mi? (Kurallar deploy edilmiş olmalı.)
4. Çıkış yap → İlerleme boş mu? Başka hesapla gir → önceki hesabın seansları görünmüyor mu?
5. Uçak modunda seans bitir → çıkış yap → seans hâlâ cihazda mı; bağlanıp aynı hesapla girince hesaba yazıldı mı?
