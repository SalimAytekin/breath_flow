// Evenly — sunucu tarafı satın alma doğrulaması (Cloud Functions v2).
//
// DURUM: Kod yazıldı, DEPLOY EDİLMEDİ. Bağımlılıklar kurulmadı; yalnızca saf
// karar mantığı (entitlement.ts) yerelde test edildi. Deploy ve Play Console
// yapılandırması kullanıcı onayı gerektirir — bkz. docs/security/SECURITY_REVIEW.md.
//
// Gizli anahtar YOK: Google Play Developer API'ye fonksiyonun çalışma
// zamanı servis hesabı (Application Default Credentials) ile erişilir. Bu
// servis hesabına Play Console'da "Finansal verileri görüntüleme" ve
// "Siparişleri yönetme" izni verilmelidir.

import { createHash } from 'node:crypto';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore, FieldValue, Timestamp } from 'firebase-admin/firestore';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { defineString, defineBoolean } from 'firebase-functions/params';
import { google } from 'googleapis';
import { decideEntitlement, parseRtdn, validateRequest, VerificationError, type Entitlement, type PlaySubscriptionV2 } from './entitlement.ts';

initializeApp();
const db = getFirestore();

const PACKAGE_NAME = defineString('PLAY_PACKAGE_NAME', { default: 'com.breatheflow.app' });
const ALLOW_TEST_PURCHASES = defineBoolean('ALLOW_TEST_PURCHASES', { default: false });
const RTDN_TOPIC = 'play-rtdn';

const tokenHash = (t: string) => createHash('sha256').update(t).digest('hex');
/** İstemcinin BillingFlowParams.obfuscatedAccountId olarak göndermesi gereken değer. */
export const accountIdFor = (uid: string) => createHash('sha256').update(`evenly:${uid}`).digest('hex').slice(0, 64);

async function publisher() {
  const auth = new google.auth.GoogleAuth({ scopes: ['https://www.googleapis.com/auth/androidpublisher'] });
  return google.androidpublisher({ version: 'v3', auth });
}

async function fetchSubscription(purchaseToken: string): Promise<PlaySubscriptionV2> {
  const api = await publisher();
  const res = await api.purchases.subscriptionsv2.get({ packageName: PACKAGE_NAME.value(), token: purchaseToken });
  return res.data as PlaySubscriptionV2;
}

async function acknowledge(productId: string, purchaseToken: string) {
  const api = await publisher();
  await api.purchases.subscriptions.acknowledge({ packageName: PACKAGE_NAME.value(), subscriptionId: productId, token: purchaseToken, requestBody: {} });
}

async function writeEntitlement(uid: string, e: Entitlement, purchaseToken: string) {
  const hash = tokenHash(purchaseToken);
  await db.runTransaction(async (tx) => {
    const tokRef = db.doc(`purchase_tokens/${hash}`);
    const tok = await tx.get(tokRef);
    const owner = tok.exists ? (tok.get('uid') as string) : null;
    if (owner && owner !== uid) throw new VerificationError('permission-denied', 'token already linked to another user');
    tx.set(tokRef, { uid, productId: e.productId, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    // Ham token istemciye/kayda yazılmaz; yalnızca özeti.
    tx.set(
      db.doc(`users/${uid}/premium/status`),
      {
        isPremium: e.isPremium,
        verified: true,
        productId: e.productId,
        expiresAt: e.expiresAt ? Timestamp.fromDate(e.expiresAt) : null,
        state: e.state,
        source: e.source,
        testPurchase: e.testPurchase,
        tokenHash: hash,
        verifiedAt: FieldValue.serverTimestamp(),
      },
      { merge: false },
    );
  });
}

/** İstemci satın alma sonrası çağırır: { productId, purchaseToken } → { isPremium, expiresAt } */
export const verifyPlayPurchase = onCall({ enforceAppCheck: true, region: 'europe-west1' }, async (req) => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'sign in required');
  try {
    const { productId, purchaseToken } = validateRequest(req.data);
    const sub = await fetchSubscription(purchaseToken);
    const e = decideEntitlement(sub, productId, new Date(), { expectedAccount: accountIdFor(uid), allowTestPurchases: ALLOW_TEST_PURCHASES.value() });
    await writeEntitlement(uid, e, purchaseToken);
    if (e.needsAck) await acknowledge(productId, purchaseToken);
    return { isPremium: e.isPremium, expiresAt: e.expiresAt?.toISOString() ?? null, productId: e.productId };
  } catch (err) {
    if (err instanceof VerificationError) throw new HttpsError(err.code as 'invalid-argument', err.message);
    throw new HttpsError('internal', 'verification failed');
  }
});

/** Play RTDN: yenileme, iptal, iade, askıya alma → premium durumunu sunucuda günceller. */
export const playRtdn = onMessagePublished({ topic: RTDN_TOPIC, region: 'europe-west1' }, async (event) => {
  const msg = parseRtdn(event.data.message.data);
  if (!msg || msg.packageName !== PACKAGE_NAME.value()) return;
  const tok = await db.doc(`purchase_tokens/${tokenHash(msg.purchaseToken)}`).get();
  const uid = tok.exists ? (tok.get('uid') as string) : null;
  if (!uid) return; // henüz istemci doğrulaması yapılmamış token
  const sub = await fetchSubscription(msg.purchaseToken);
  const productId = sub.lineItems?.[0]?.productId ?? msg.subscriptionId;
  const e = decideEntitlement(sub, productId, new Date(), { allowTestPurchases: ALLOW_TEST_PURCHASES.value() });
  await writeEntitlement(uid, e, msg.purchaseToken);
});
