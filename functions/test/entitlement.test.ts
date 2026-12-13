import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  decideEntitlement, validateRequest, parseRtdn, VerificationError,
  parseRtdnMessage, classifyNotification, RTDN, coachAllowance, claimCoach, validateSessionId, COACH_REFILL_MS,
  billingEventId, mayWriteStatus,
} from '../src/entitlement.ts';

const now = new Date('2026-12-06T12:00:00Z');
const future = '2027-01-06T12:00:00Z';
const past = '2026-11-06T12:00:00Z';

test('aktif abonelik premium verir ve onay gerektiğini bildirir', () => {
  const e = decideEntitlement(
    { subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING', lineItems: [{ productId: 'premium_monthly', expiryTime: future }] },
    'premium_monthly',
    now,
  );
  assert.equal(e.isPremium, true);
  assert.equal(e.needsAck, true);
  assert.equal(e.expiresAt?.toISOString(), new Date(future).toISOString());
});

test('süresi dolmuş veya askıdaki abonelik premium vermez', () => {
  for (const [state, exp] of [
    ['SUBSCRIPTION_STATE_ACTIVE', past],
    ['SUBSCRIPTION_STATE_EXPIRED', future],
    ['SUBSCRIPTION_STATE_ON_HOLD', future],
    ['SUBSCRIPTION_STATE_PENDING', future],
  ]) {
    const e = decideEntitlement({ subscriptionState: state, lineItems: [{ productId: 'premium_yearly', expiryTime: exp }] }, 'premium_yearly', now);
    assert.equal(e.isPremium, false, state);
  }
});

test('iptal edilmiş abonelik dönem sonuna kadar geçerli', () => {
  const e = decideEntitlement({ subscriptionState: 'SUBSCRIPTION_STATE_CANCELED', lineItems: [{ productId: 'premium_yearly', expiryTime: future }] }, 'premium_yearly', now);
  assert.equal(e.isPremium, true);
});

test('ürün uyuşmazlığı reddedilir', () => {
  assert.throws(
    () => decideEntitlement({ subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'premium_monthly', expiryTime: future }] }, 'premium_yearly', now),
    (e: unknown) => e instanceof VerificationError && e.code === 'failed-precondition',
  );
});

test('başka hesaba bağlı satın alma reddedilir', () => {
  assert.throws(
    () =>
      decideEntitlement(
        { subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'premium_monthly', expiryTime: future }], externalAccountIdentifiers: { obfuscatedExternalAccountId: 'other' } },
        'premium_monthly',
        now,
        { expectedAccount: 'me' },
      ),
    (e: unknown) => e instanceof VerificationError && e.code === 'permission-denied',
  );
});

test('test satın almaları üretimde reddedilir, açıkça izin verilirse kabul edilir', () => {
  const sub = { subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', testPurchase: {}, lineItems: [{ productId: 'premium_monthly', expiryTime: future }] };
  assert.throws(() => decideEntitlement(sub, 'premium_monthly', now));
  assert.equal(decideEntitlement(sub, 'premium_monthly', now, { allowTestPurchases: true }).testPurchase, true);
});

test('istek doğrulama', () => {
  assert.deepEqual(validateRequest({ productId: 'premium_monthly', purchaseToken: 'x'.repeat(20) }).productId, 'premium_monthly');
  assert.throws(() => validateRequest({ productId: 'free_forever', purchaseToken: 'x'.repeat(20) }));
  assert.throws(() => validateRequest({ productId: 'premium_monthly', purchaseToken: 'short' }));
  assert.throws(() => validateRequest(null));
});

test('RTDN çözümleme', () => {
  const msg = Buffer.from(JSON.stringify({ packageName: 'com.breatheflow.app', subscriptionNotification: { purchaseToken: 'tok', subscriptionId: 'premium_monthly', notificationType: 4 } })).toString('base64');
  assert.deepEqual(parseRtdn(msg), { packageName: 'com.breatheflow.app', purchaseToken: 'tok', subscriptionId: 'premium_monthly', notificationType: 4 });
  assert.equal(parseRtdn('not-json'), null);
});

// ───── deneme aşaması, RTDN olayları, kamera hakkı ─────

const day = 24 * 60 * 60 * 1000;
const b64 = (o: unknown) => Buffer.from(JSON.stringify(o)).toString('base64');

test('deneme aşaması: inTrial yalnız freeTrial fiyat aşamasında', () => {
  const trial = decideEntitlement(
    { subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'premium_yearly', expiryTime: future, offerPhase: { freeTrial: {} } }] },
    'premium_yearly',
    now,
  );
  assert.equal(trial.isPremium, true);
  assert.equal(trial.inTrial, true);
  const paid = decideEntitlement(
    { subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'premium_yearly', expiryTime: future, offerPhase: { basePrice: {} } }] },
    'premium_yearly',
    now,
  );
  assert.equal(paid.inTrial, false);
});

test('ödemesiz dönem premium sürer, askı (hold) ve bitiş premium kapatır', () => {
  const grace = decideEntitlement({ subscriptionState: 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD', lineItems: [{ productId: 'premium_monthly', expiryTime: future }] }, 'premium_monthly', now);
  assert.equal(grace.isPremium, true);
  for (const st of ['SUBSCRIPTION_STATE_ON_HOLD', 'SUBSCRIPTION_STATE_EXPIRED', 'SUBSCRIPTION_STATE_PAUSED', 'SUBSCRIPTION_STATE_PENDING']) {
    assert.equal(decideEntitlement({ subscriptionState: st, lineItems: [{ productId: 'premium_monthly', expiryTime: future }] }, 'premium_monthly', now).isPremium, false, st);
  }
});

test('RTDN mesaj türleri: abonelik, iade (voided), test', () => {
  assert.deepEqual(parseRtdnMessage(b64({ packageName: 'p', eventTimeMillis: '1765000000000', subscriptionNotification: { purchaseToken: 't', subscriptionId: 'premium_yearly', notificationType: 2 } })), {
    kind: 'subscription', packageName: 'p', purchaseToken: 't', subscriptionId: 'premium_yearly', notificationType: 2, eventTimeMillis: 1765000000000,
  });
  assert.deepEqual(parseRtdnMessage(b64({ packageName: 'p', voidedPurchaseNotification: { purchaseToken: 't', orderId: 'GPA.1', productType: 1, refundType: 1 } })), {
    kind: 'voided', packageName: 'p', purchaseToken: 't', orderId: 'GPA.1', refundType: 1, eventTimeMillis: null,
  });
  assert.deepEqual(parseRtdnMessage(b64({ packageName: 'p', testNotification: { version: '1.0' } })), { kind: 'test', packageName: 'p' });
  assert.equal(parseRtdnMessage(b64({ hello: 1 })), null);
  assert.equal(parseRtdnMessage('%%%'), null);
});

test('bildirim → olay: deneme satış sayılmaz; denemeden sonra yenileme = dönüşüm', () => {
  const trial = { inTrial: true }, paid = { inTrial: false };
  assert.equal(classifyNotification(RTDN.PURCHASED, false, trial), 'trial_started');
  assert.equal(classifyNotification(RTDN.PURCHASED, false, paid), 'subscription_started');
  assert.equal(classifyNotification(RTDN.RENEWED, true, paid), 'trial_converted');
  assert.equal(classifyNotification(RTDN.RENEWED, false, paid), 'subscription_renewed');
  assert.equal(classifyNotification(RTDN.CANCELED, true, trial), 'subscription_cancelled');
  assert.equal(classifyNotification(RTDN.EXPIRED, true, paid), 'trial_expired');
  assert.equal(classifyNotification(RTDN.EXPIRED, false, paid), 'subscription_expired');
  assert.equal(classifyNotification(RTDN.REVOKED, false, paid), 'subscription_refunded');
  assert.equal(classifyNotification(RTDN.ON_HOLD, false, paid), 'subscription_on_hold');
  assert.equal(classifyNotification(RTDN.IN_GRACE_PERIOD, false, paid), 'subscription_in_grace');
  assert.equal(classifyNotification(RTDN.PENDING_PURCHASE_CANCELED, false, paid), null);
});

test('kamera hakkı: 2 seans, sonra son seanstan 7 gün sonra 1 seans; birikmez', () => {
  const t0 = new Date('2026-12-01T10:00:00Z');
  let ledger = claimCoach([], 'a'.repeat(32), t0, false).ledger;
  ledger = claimCoach(ledger, 'b'.repeat(32), new Date(t0.getTime() + day), false).ledger;
  const a = coachAllowance(ledger, new Date(t0.getTime() + 2 * day));
  assert.equal(a.available, false);
  assert.equal(a.nextAt?.getTime(), t0.getTime() + day + COACH_REFILL_MS);
  assert.equal(coachAllowance(ledger, new Date(t0.getTime() + 60 * day)).available, true);
  const after = claimCoach(ledger, 'c'.repeat(32), new Date(t0.getTime() + 60 * day), false).ledger;
  assert.equal(coachAllowance(after, new Date(t0.getTime() + 61 * day)).available, false, 'bekleme birikmez');
});

test('kamera hakkı: aynı oturum bir kez; premium hak harcamaz; hak yoksa reddetmez', () => {
  const t0 = new Date('2026-12-01T10:00:00Z');
  const sid = 'd'.repeat(32);
  const once = claimCoach([], sid, t0, false);
  const twice = claimCoach(once.ledger, sid, new Date(t0.getTime() + 1000), false);
  assert.equal(twice.consumed, false);
  assert.equal(twice.ledger.length, 1);
  const prem = claimCoach(once.ledger, 'e'.repeat(32), t0, true);
  assert.equal(prem.consumed, false);
  assert.equal(prem.ledger.length, 1);
  const full = claimCoach(claimCoach(once.ledger, 'f'.repeat(32), t0, false).ledger, '1'.repeat(32), t0, false);
  assert.equal(full.allowedBefore, false);
  assert.equal(full.consumed, true, 'kayıt tutulur, seans engellenmez');
  assert.equal(full.ledger[0].clock, 'server');
});

test('oturum kimliği doğrulama', () => {
  assert.equal(validateSessionId({ sessionId: 'ab'.repeat(16) }), 'ab'.repeat(16));
  assert.throws(() => validateSessionId({ sessionId: 'kısa' }));
  assert.throws(() => validateSessionId({ sessionId: '../../x'.repeat(4) }));
  assert.throws(() => validateSessionId(null));
});

test('olay kimliği: aynı olay farklı Pub/Sub mesajıyla gelse de tek kimlik', () => {
  const m = { kind: 'subscription' as const, packageName: 'p', purchaseToken: 't', subscriptionId: 'x', notificationType: 2, eventTimeMillis: 1765000000000 };
  const h = 'a'.repeat(64);
  assert.equal(billingEventId(h, m, 'msg-1'), billingEventId(h, m, 'msg-2'));
  assert.notEqual(billingEventId(h, m, 'msg-1'), billingEventId(h, { ...m, notificationType: 3 }, 'msg-1'));
  assert.notEqual(billingEventId(h, m, 'msg-1'), billingEventId(h, { ...m, eventTimeMillis: 1765000000001 }, 'msg-1'));
  assert.equal(billingEventId(h, { ...m, eventTimeMillis: null }, 'msg-9'), 'm_msg-9');
});

test('gecikmiş bildirim: eski token yeni aboneliği ezmez', () => {
  const now = Date.parse('2026-12-13T12:00:00Z');
  const active = { tokenHash: 'new', isPremium: true, expiresAtMs: now + 30 * day };
  // yükseltmeden sonra eski token'ın "bitti" bildirimi
  assert.equal(mayWriteStatus(active, { tokenHash: 'old', isPremium: false }, true, now), false);
  assert.equal(mayWriteStatus(active, { tokenHash: 'old', isPremium: false }, false, now), false);
  // aynı token: her zaman güncel durum yazılır (iptal, iade, bitiş)
  assert.equal(mayWriteStatus(active, { tokenHash: 'new', isPremium: false }, false, now), true);
  // mevcut premium bitmişse başka token yazabilir; iyileştiren sonuç her zaman
  assert.equal(mayWriteStatus({ ...active, expiresAtMs: now - 1 }, { tokenHash: 'old', isPremium: false }, false, now), true);
  assert.equal(mayWriteStatus({ ...active, isPremium: false }, { tokenHash: 'other', isPremium: true }, false, now), true);
  assert.equal(mayWriteStatus(null, { tokenHash: 'x', isPremium: false }, false, now), true);
});
