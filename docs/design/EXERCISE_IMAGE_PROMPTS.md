# Öğretici hareket görselleri — ChatGPT istemleri

Bu dosya `python -X utf8 tool/assets/exercise_images.py prompts` ile üretilir; elle düzenleme.

## Nasıl
1. ChatGPT'de yeni bir sohbet aç ve **referans görseli** ekle: `assets/evenly/exercises/squat.webp`
   (aynı kişi, aynı kıyafet, aynı stüdyo kalsın diye her istekte bu görseli kullan).
2. Aşağıdaki istemi yapıştır. Görseli **hareket kimliğiyle** kaydet: `wall_plank.png`, bitiş pozu `squat_b.png`.
3. Hepsini bir klasöre indir, evde:
   ```
   python -X utf8 tool/assets/exercise_images.py import KLASOR          # deneme
   python -X utf8 tool/assets/exercise_images.py import KLASOR --apply  # yerleştir
   ```
4. Bitiş pozu (`_b`) eklenen hareket, oynatıcıda ve hareket detayında iki poz arasında yumuşakça gidip gelir.
   Bitiş pozunda **kamera, kişi ve ışık birebir aynı** olmalı; yalnızca vücut pozisyonu değişir.

## 1. Eksik başlangıç görselleri (0)

## 2. Bitiş pozları (hareketi canlandırır)

Önce en çok kullanılanlardan başla; her eklenen hareket hemen canlanır. Referans olarak o hareketin **kendi**
başlangıç görselini ekle (`assets/evenly/exercises/<id>.webp`), sonra istemi yapıştır.

Durum: 63/63 tekrarlı hareketin bitiş pozu var (tutuş, esneme ve nefes hareketleri tek pozla kalır).
