// Önerilen Firestore kurallarının emülatör testleri.
// Çalıştırma (Java + emülatör gerekir):
//   cd functions && npm install && npm run test:rules        # önerilen kurallar
//   npm run test:rules:live                                   # canlı kurallar, yalnız kullanıcı verisi
const RULES = process.env.RULES_FILE ?? '../firebase/proposed/firestore.rules';
import { test, before, after } from 'node:test';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc, updateDoc, getDoc } from 'firebase/firestore';

let env: RulesTestEnvironment;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'evenly-rules-test',
    firestore: { rules: readFileSync(RULES, 'utf8') },
  });
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/alice'), { uid: 'alice', email: 'a@x.co', createdAt: 1, lastLoginAt: 1 });
    await setDoc(doc(ctx.firestore(), 'users/alice/premium/status'), { isPremium: false, verified: true });
  });
});

after(async () => env?.cleanup());

test('kullanıcı kendi premium belgesine yazamaz', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(db, 'users/alice/premium/status'), { isPremium: true, verified: true, expiresAt: new Date(2099, 1, 1) }));
});

test('kullanıcı kendi premium belgesini okuyabilir, başkasınınkini okuyamaz', async () => {
  await assertSucceeds(getDoc(doc(env.authenticatedContext('alice').firestore(), 'users/alice/premium/status')));
  await assertFails(getDoc(doc(env.authenticatedContext('bob').firestore(), 'users/alice/premium/status')));
});

test('kullanıcı profilinde isPremium alanını değiştiremez', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(updateDoc(doc(db, 'users/alice'), { isPremium: true }));
  await assertSucceeds(updateDoc(doc(db, 'users/alice'), { lastLoginAt: 2 }));
});

test('kullanıcı kendini premium olarak oluşturamaz', async () => {
  const db = env.authenticatedContext('carol').firestore();
  await assertFails(setDoc(doc(db, 'users/carol'), { uid: 'carol', email: 'c@x.co', createdAt: 1, lastLoginAt: 1, isPremium: true }));
  await assertSucceeds(setDoc(doc(db, 'users/carol'), { uid: 'carol', email: 'c@x.co', createdAt: 1, lastLoginAt: 1 }));
});

test('uygulamanın hesap açarken yazdığı belge (isPremium:false) kabul edilir', async () => {
  const db = env.authenticatedContext('dave').firestore();
  const base = { uid: 'dave', email: 'd@x.co', createdAt: 1, lastLoginAt: 1 };
  await assertFails(setDoc(doc(db, 'users/dave'), { ...base, isPremium: false, premiumExpiryDate: 5 }));
  await assertFails(setDoc(doc(db, 'users/dave'), { ...base, isPremium: false, purchaseToken: 'x' }));
  await assertSucceeds(setDoc(doc(db, 'users/dave'), { ...base, isPremium: false, premiumExpiryDate: null, streakDays: 0 }));
  // aynı belgeyi yeniden yazmak (isPremium değişmeden) güncelleme olarak geçer
  await assertSucceeds(setDoc(doc(db, 'users/dave'), { ...base, isPremium: false, premiumExpiryDate: null, streakDays: 1 }));
});

test('token eşlemeleri istemciye kapalı', async () => {
  await assertFails(getDoc(doc(env.authenticatedContext('alice').firestore(), 'purchase_tokens/abc')));
});

// ── Kullanıcı verisi (canlı kurallarla aynı) ──

test('Evenly yedeği yalnız sahibine açık', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const data = { v: 1, json: '{"history":[]}', updatedAt: '2026-12-06T10:00:00.000' };
  await assertSucceeds(setDoc(doc(alice, 'users/alice/evenly/progress'), data));
  await assertSucceeds(getDoc(doc(alice, 'users/alice/evenly/progress')));
  await assertFails(getDoc(doc(bob, 'users/alice/evenly/progress')));
  await assertFails(setDoc(doc(bob, 'users/alice/evenly/progress'), data));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'users/alice/evenly/progress')));
});

test('Evenly yedeği yalnız üç belge ve beklenen biçimde', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const ok = { v: 1, json: '[]', updatedAt: '2026-12-06T10:00:00.000' };
  await assertSucceeds(setDoc(doc(alice, 'users/alice/evenly/coach'), ok));
  await assertSucceeds(setDoc(doc(alice, 'users/alice/evenly/profile'), ok));
  await assertFails(setDoc(doc(alice, 'users/alice/evenly/other'), ok));
  await assertFails(setDoc(doc(alice, 'users/alice/evenly/progress'), { ...ok, isPremium: true }));
  await assertFails(setDoc(doc(alice, 'users/alice/evenly/progress'), { ...ok, json: 5 }));
  await assertFails(setDoc(doc(alice, 'users/alice/evenly/progress'), { ...ok, json: 'x'.repeat(900001) }));
});

test('uyku ve rüya günlüğü (silme işaretiyle) yalnız sahibine açık', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  await assertSucceeds(setDoc(doc(alice, 'users/alice/sleep_entries/2026-12-01'), { date: '2026-12-01T00:00:00.000', deleted: false }));
  await assertSucceeds(setDoc(doc(alice, 'users/alice/sleep_entries/2026-12-01'), { deleted: true, updatedAt: '2026-12-06T10:00:00.000' }, { merge: true }));
  await assertSucceeds(setDoc(doc(alice, 'users/alice/journal_entries/2026-12-01'), { dream: 'x', deleted: false }));
  await assertFails(getDoc(doc(bob, 'users/alice/sleep_entries/2026-12-01')));
  await assertFails(getDoc(doc(bob, 'users/alice/journal_entries/2026-12-01')));
  await assertFails(setDoc(doc(bob, 'users/alice/journal_entries/2026-12-02'), { dream: 'y' }));
});

test('bilinmeyen alt koleksiyon kapalı', async () => {
  await assertFails(setDoc(doc(env.authenticatedContext('alice').firestore(), 'users/alice/secret/x'), { a: 1 }));
});

test('abonelik olayları ve hak defteri: sahibi okur, kimse yazamaz', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  await assertSucceeds(getDoc(doc(alice, 'users/alice/billing_events/m1')));
  await assertFails(getDoc(doc(bob, 'users/alice/billing_events/m1')));
  await assertFails(setDoc(doc(alice, 'users/alice/billing_events/m1'), { type: 'subscription_renewed' }));
  await assertSucceeds(getDoc(doc(alice, 'users/alice/entitlements/coach')));
  await assertFails(setDoc(doc(alice, 'users/alice/entitlements/coach'), { credits: [] }));
  await assertFails(getDoc(doc(bob, 'users/alice/entitlements/coach')));
});

test('token eşlemesi ve RTDN kayıtları istemciye kapalı', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertFails(getDoc(doc(alice, 'purchase_tokens/abc')));
  await assertFails(setDoc(doc(alice, 'purchase_tokens/abc'), { uid: 'alice' }));
  await assertFails(getDoc(doc(alice, 'rtdn_events/m1')));
  await assertFails(setDoc(doc(alice, 'rtdn_events/m1'), { at: 1 }));
});
