// Evenly — sunucu tarafı satın alma doğrulaması (Cloud Functions v2).
//
// DURUM: Kod yazıldı, DEPLOY EDİLMEDİ. Saf karar mantığı (entitlement.ts)
// yerelde test edildi; Firestore/Play çağrıları gerçek ortamda denenmedi.
// Deploy ve Play Console yapılandırması kullanıcı onayı gerektirir —
// bkz. docs/release/PREMIUM_SERVER_SETUP.md.
//
// Gizli anahtar YOK: Google Play Developer API'ye fonksiyonun çalışma
// zamanı servis hesabı (Application Default Credentials) ile erişilir. Bu
// servis hesabına Play Console'da "Finansal verileri görüntüleme" ve
// "Siparişleri yönetme" izni verilmelidir.

import { createHash } from 'node:crypto';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore, FieldValue, Timestamp, type Transaction } from 'firebase-admin/firestore';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { defineString, defineBoolean } from 'firebase-functions/params';
import { google } from 'googleapis';
import {
  billingEventId,
  mayWriteStatus,
  classifyNotification,
  claimCoach,
  decideEntitlement,
  parseRtdnMessage,
  validateRequest,
  validateSessionId,
  VerificationError,
  type BillingEventType,
  type CoachCreditRecord,
  type Entitlement,
  type PlaySubscriptionV2,
} from './entitlement.ts';

initializeApp();
const db = getFirestore();

const REGION = 'europe-west1';
const PACKAGE_NAME = defineString('PLAY_PACKAGE_NAME', { default: 'com.breatheflow.app' });
const ALLOW_TEST_PURCHASES = defineBoolean('ALLOW_TEST_PURCHASES', { default: false });
const RTDN_TOPIC = 'play-rtdn';
// App Check her ortamda zorunlu; YALNIZ yerel Firebase emülatöründe (Firebase CLI
// FUNCTIONS_EMULATOR=true ayarlar) kapalı, çünkü emülatörde gerçek App Check jetonu yok.
const ENFORCE_APP_CHECK = process.env.FUNCTIONS_EMULATOR !== 'true';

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

/**
 * Hak kaydı. Token özeti → uid eşlemesi aynı token'ın iki hesapta kullanılmasını
 * engeller. Yükseltme/yeniden abonelikte Play yeni token verir ve eskisini
 * linkedPurchaseToken ile bildirir: eski token aynı hesaba aitse devralınır,
 * başka hesaba aitse reddedilir. Ham token hiçbir belgeye yazılmaz.
 */
async function writeEntitlement(uid: string, e: Entitlement, purchaseToken: string, linkedPurchaseToken?: string, event?: { id: string; type: BillingEventType }) {
  const hash = tokenHash(purchaseToken);
  await db.runTransaction(async (tx: Transaction) => {
    const tokRef = db.doc(`purchase_tokens/${hash}`);
    const linkedRef = linkedPurchaseToken ? db.doc(`purchase_tokens/${tokenHash(linkedPurchaseToken)}`) : null;
    const statusRef = db.doc(`users/${uid}/premium/status`);
    const [tok, linked, status] = await Promise.all([tx.get(tokRef), linkedRef ? tx.get(linkedRef) : Promise.resolve(null), tx.get(statusRef)]);
    const owner = tok.exists ? (tok.get('uid') as string) : null;
    if (owner && owner !== uid) throw new VerificationError('permission-denied', 'token already linked to another user');
    const linkedOwner = linked?.exists ? (linked.get('uid') as string) : null;
    if (linkedOwner && linkedOwner !== uid) throw new VerificationError('permission-denied', 'linked token belongs to another user');
    tx.set(tokRef, { uid, productId: e.productId, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    if (linkedRef && linked?.exists) tx.set(linkedRef, { supersededBy: hash, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    // Gecikmiş/sırası değişmiş bildirim: eski token'ın sonucu yeni token'la açılmış
    // geçerli premium'u ezmez.
    const existing = status.exists
      ? { tokenHash: status.get('tokenHash') as string | undefined, isPremium: status.get('isPremium') === true, expiresAtMs: (status.get('expiresAt') as Timestamp | null)?.toMillis() ?? null }
      : null;
    const superseded = tok.exists && tok.get('supersededBy') != null;
    if (!mayWriteStatus(existing, { tokenHash: hash, isPremium: e.isPremium }, superseded, Date.now())) {
      if (event?.type === 'subscription_refunded') {
        tx.set(db.doc(`users/${uid}/billing_events/${event.id}`), { type: event.type, productId: e.productId, at: FieldValue.serverTimestamp() });
      }
      return;
    }
    tx.set(
      statusRef,
      {
        isPremium: e.isPremium,
        verified: true,
        productId: e.productId,
        expiresAt: e.expiresAt ? Timestamp.fromDate(e.expiresAt) : null,
        state: e.state,
        source: e.source,
        inTrial: e.inTrial,
        testPurchase: e.testPurchase,
        tokenHash: hash,
        verifiedAt: FieldValue.serverTimestamp(),
      },
      { merge: false },
    );
    // İstemci bu olayları okuyup Analytics'e bir kez yollar (kimlik/tutar yok).
    if (event) {
      tx.set(db.doc(`users/${uid}/billing_events/${event.id}`), { type: event.type, productId: e.productId, at: FieldValue.serverTimestamp() });
    }
  });
}

function toHttps(err: unknown): never {
  if (err instanceof VerificationError) throw new HttpsError(err.code as 'invalid-argument', err.message);
  throw new HttpsError('internal', 'request failed');
}

/** İstemci satın alma sonrası çağırır: { productId, purchaseToken } → { isPremium, expiresAt, inTrial } */
export const verifyPlayPurchase = onCall({ enforceAppCheck: ENFORCE_APP_CHECK, region: REGION }, async (req) => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'sign in required');
  try {
    const { productId, purchaseToken } = validateRequest(req.data);
    const sub = await fetchSubscription(purchaseToken);
    const e = decideEntitlement(sub, productId, new Date(), { expectedAccount: accountIdFor(uid), allowTestPurchases: ALLOW_TEST_PURCHASES.value() });
    await writeEntitlement(uid, e, purchaseToken, sub.linkedPurchaseToken);
    // Onay yalnız doğrulanmış ve hakkı olan (needsAck = isPremium && bekliyor)
    // satın almaya yapılır. Onay hatası doğrulamayı düşürmez: istemci de
    // completePurchase ile onaylar; Play 3 gün içinde onaylanmayanı iade eder.
    if (e.needsAck) await acknowledge(productId, purchaseToken).catch((err) => console.warn('acknowledge failed', String(err)));
    return { isPremium: e.isPremium, expiresAt: e.expiresAt?.toISOString() ?? null, productId: e.productId, inTrial: e.inTrial };
  } catch (err) {
    toHttps(err);
  }
});

/** Uygulama açılışında/geri yüklemede: sunucudaki güncel hak (yalnız kendi hesabı). */
export const premiumStatus = onCall({ enforceAppCheck: ENFORCE_APP_CHECK, region: REGION }, async (req) => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'sign in required');
  const snap = await db.doc(`users/${uid}/premium/status`).get();
  if (!snap.exists) return { isPremium: false, expiresAt: null, productId: null, inTrial: false };
  const expires = (snap.get('expiresAt') as Timestamp | null)?.toDate() ?? null;
  const active = snap.get('isPremium') === true && expires != null && expires.getTime() > Date.now();
  return { isPremium: active, expiresAt: expires?.toISOString() ?? null, productId: snap.get('productId') ?? null, inTrial: active && snap.get('inTrial') === true };
});

/**
 * Kamera koçu oturumu: { sessionId } → { credits: [{sid, at, clock}] }.
 * Sunucu saatiyle yazılır; aynı oturum iki kez harcanmaz; premium hak harcamaz.
 * Seansı engellemez (kamera seans ortasında kapanmaz) — yalnız defteri tutar.
 */
export const claimCoachSession = onCall({ enforceAppCheck: ENFORCE_APP_CHECK, region: REGION }, async (req) => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'sign in required');
  try {
    const sid = validateSessionId(req.data);
    const ref = db.doc(`users/${uid}/entitlements/coach`);
    const statusRef = db.doc(`users/${uid}/premium/status`);
    const credits = await db.runTransaction(async (tx: Transaction) => {
      const [doc, status] = await Promise.all([tx.get(ref), tx.get(statusRef)]);
      const ledger = ((doc.exists ? doc.get('credits') : null) as CoachCreditRecord[] | null) ?? [];
      const expires = (status.get('expiresAt') as Timestamp | null | undefined)?.toDate();
      const premium = status.exists && status.get('isPremium') === true && expires != null && expires.getTime() > Date.now();
      const out = claimCoach(ledger, sid, new Date(), premium);
      if (out.consumed) tx.set(ref, { credits: out.ledger, updatedAt: FieldValue.serverTimestamp() });
      return out.ledger;
    });
    return { credits };
  } catch (err) {
    toHttps(err);
  }
});

/**
 * Play RTDN: yenileme, iptal, iade, askı, ödemesiz dönem, bitiş → sunucudaki
 * hak güncellenir. Pub/Sub aynı mesajı birden çok kez teslim edebilir:
 * rtdn_events/{messageId} ile her mesaj bir kez işlenir.
 */
export const playRtdn = onMessagePublished({ topic: RTDN_TOPIC, region: REGION, retry: true }, async (event) => {
  const messageId = event.data.message.messageId;
  const msg = parseRtdnMessage(event.data.message.data);
  if (!msg || msg.packageName !== PACKAGE_NAME.value() || msg.kind === 'test') return;

  const seenRef = db.doc(`rtdn_events/${messageId}`);
  try {
    await seenRef.create({ at: FieldValue.serverTimestamp(), kind: msg.kind });
  } catch {
    return; // daha önce işlendi
  }

  const tok = await db.doc(`purchase_tokens/${tokenHash(msg.purchaseToken)}`).get();
  const uid = tok.exists ? (tok.get('uid') as string) : null;
  if (!uid) return; // henüz istemci doğrulaması yapılmamış token

  try {
    const prev = await db.doc(`users/${uid}/premium/status`).get();
    const prevInTrial = prev.exists && prev.get('inTrial') === true;
    const sub = await fetchSubscription(msg.purchaseToken);
    const productId = sub.lineItems?.[0]?.productId ?? (msg.kind === 'subscription' ? msg.subscriptionId : '');
    const e = decideEntitlement(sub, productId, new Date(), { allowTestPurchases: ALLOW_TEST_PURCHASES.value() });
    const type = msg.kind === 'voided' ? 'subscription_refunded' : classifyNotification(msg.notificationType, prevInTrial, e);
    const eventId = billingEventId(tokenHash(msg.purchaseToken), msg, messageId);
    await writeEntitlement(uid, e, msg.purchaseToken, sub.linkedPurchaseToken, type ? { id: eventId, type } : undefined);
  } catch (err) {
    // Kalıcı ret (ör. üretimde test satın alması, başka hesaba bağlı token):
    // yeniden denemek sonucu değiştirmez.
    if (err instanceof VerificationError) return;
    // Geçici hata: işaret kaldırılır ki Pub/Sub yeniden denediğinde işlensin.
    await seenRef.delete().catch(() => {});
    throw err;
  }
});
