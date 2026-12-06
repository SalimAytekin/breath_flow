import { test } from 'node:test';
import assert from 'node:assert/strict';
import { decideEntitlement, validateRequest, parseRtdn, VerificationError } from '../src/entitlement.ts';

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
