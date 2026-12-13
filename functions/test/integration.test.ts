// Yerel emülatör entegrasyon testi (Auth + Firestore + Functions + Pub/Sub).
// Gerçek Play API'ye gidilmez; yalnız Play'e ihtiyaç duymayan yollar denenir.
// Çalıştırma: npm run test:integration (demo- projesi, yalnız yerel).
import { test, before } from 'node:test';
import assert from 'node:assert/strict';

const PROJECT = process.env.GCLOUD_PROJECT ?? 'demo-evenly-premium';
const REGION = 'europe-west1';
const AUTH = `http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1`;
const FN = `http://127.0.0.1:5001/${PROJECT}/${REGION}`;
const FS = `http://127.0.0.1:8080/v1/projects/${PROJECT}/databases/(default)/documents`;
const PUBSUB = `http://127.0.0.1:8085/v1/projects/${PROJECT}/topics/play-rtdn`;

async function signUp(): Promise<{ idToken: string; uid: string }> {
  const r = await fetch(`${AUTH}/accounts:signUp?key=fake`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ returnSecureToken: true }) });
  const j = (await r.json()) as { idToken: string; localId: string };
  return { idToken: j.idToken, uid: j.localId };
}

async function call(name: string, data: unknown, idToken?: string) {
  const r = await fetch(`${FN}/${name}`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...(idToken ? { authorization: `Bearer ${idToken}` } : {}) },
    body: JSON.stringify({ data }),
  });
  return (await r.json()) as { result?: any; error?: { status: string; message: string } };
}

// Emülatörde kuralları atlayan yönetici okuması.
async function adminGet(path: string) {
  const r = await fetch(`${FS}/${path}`, { headers: { authorization: 'Bearer owner' } });
  return r.status === 200 ? ((await r.json()) as any) : null;
}

async function adminList(path: string) {
  const r = await fetch(`${FS}/${path}`, { headers: { authorization: 'Bearer owner' } });
  return r.status === 200 ? (((await r.json()) as any).documents ?? []) : [];
}

async function publish(payload: unknown) {
  await fetch(PUBSUB, { method: 'PUT' }); // konu yoksa oluşturulur
  const r = await fetch(`${PUBSUB}:publish`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ messages: [{ data: Buffer.from(JSON.stringify(payload)).toString('base64') }] }),
  });
  return ((await r.json()) as { messageIds: string[] }).messageIds[0];
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sid = (c: string) => c.repeat(32);

let user: { idToken: string; uid: string };
before(async () => {
  user = await signUp();
});

test('oturum açmadan callable reddedilir', async () => {
  const r = await call('claimCoachSession', { sessionId: sid('a') });
  assert.equal(r.error?.status, 'UNAUTHENTICATED');
});

test('kamera hakkı: aynı oturum bir kez, sunucu saatiyle; geçersiz kimlik reddedilir', async () => {
  const a1 = await call('claimCoachSession', { sessionId: sid('a') }, user.idToken);
  const a2 = await call('claimCoachSession', { sessionId: sid('a') }, user.idToken);
  const b = await call('claimCoachSession', { sessionId: sid('b') }, user.idToken);
  assert.equal(a1.result.credits.length, 1);
  assert.equal(a2.result.credits.length, 1, 'aynı oturum ikinci kez harcanmaz');
  assert.equal(b.result.credits.length, 2);
  assert.ok(b.result.credits.every((c: any) => c.clock === 'server'));
  const doc = await adminGet(`users/${user.uid}/entitlements/coach`);
  assert.equal(doc.fields.credits.arrayValue.values.length, 2);
  const bad = await call('claimCoachSession', { sessionId: '../x' }, user.idToken);
  assert.equal(bad.error?.status, 'INVALID_ARGUMENT');
});

test('hesaplar karışmaz: başka kullanıcının defteri ayrı', async () => {
  const other = await signUp();
  const r = await call('claimCoachSession', { sessionId: sid('c') }, other.idToken);
  assert.equal(r.result.credits.length, 1);
});

test('premiumStatus: kayıt yoksa premium değil', async () => {
  const r = await call('premiumStatus', {}, user.idToken);
  assert.equal(r.result.isPremium, false);
});

test('verifyPlayPurchase: geçersiz istek Play çağrılmadan reddedilir', async () => {
  const r = await call('verifyPlayPurchase', { productId: 'free_forever', purchaseToken: 'x'.repeat(30) }, user.idToken);
  assert.equal(r.error?.status, 'INVALID_ARGUMENT');
});

test('RTDN: test bildirimi ve bağlanmamış token premium yazmaz; mesaj bir kez işaretlenir', async () => {
  await publish({ version: '1.0', packageName: 'com.breatheflow.app', eventTimeMillis: '1765000000000', testNotification: { version: '1.0' } });
  const id = await publish({
    version: '1.0',
    packageName: 'com.breatheflow.app',
    eventTimeMillis: '1765000000001',
    subscriptionNotification: { version: '1.0', notificationType: 2, purchaseToken: 'unlinked-token-' + Date.now(), subscriptionId: 'premium_yearly' },
  });
  await publish({ packageName: 'com.other.app', subscriptionNotification: { notificationType: 2, purchaseToken: 't', subscriptionId: 'x' } });
  for (let i = 0; i < 40 && !(await adminGet(`rtdn_events/${id}`)); i++) await sleep(250);
  assert.ok(await adminGet(`rtdn_events/${id}`), 'işlenen mesaj işaretlendi');
  const events = await adminList(`users/${user.uid}/billing_events`);
  assert.equal(events.length, 0, 'bağlanmamış token için olay yazılmaz');
  const status = await adminGet(`users/${user.uid}/premium/status`);
  assert.equal(status, null);
});
