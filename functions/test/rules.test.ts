// Önerilen Firestore kurallarının emülatör testleri.
// ÇALIŞTIRILMADI: bağımlılık kurulumu ve Firebase emülatörü gerektirir.
//   cd functions && npm install && npm run test:rules
import { test, before, after } from 'node:test';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc, updateDoc, getDoc } from 'firebase/firestore';

let env: RulesTestEnvironment;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'evenly-rules-test',
    firestore: { rules: readFileSync('../firebase/proposed/firestore.rules', 'utf8') },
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

test('token eşlemeleri istemciye kapalı', async () => {
  await assertFails(getDoc(doc(env.authenticatedContext('alice').firestore(), 'purchase_tokens/abc')));
});
