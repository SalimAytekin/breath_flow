// Saf (yan etkisiz) yetki kararı mantığı. Firebase/Google bağımlılığı yok;
// `node --experimental-strip-types --test` ile bağımlılık kurmadan test edilir.

export const PRODUCT_IDS = ['premium_monthly', 'premium_yearly', 'premium_trial'] as const;
export type ProductId = (typeof PRODUCT_IDS)[number];

/** Google Play Developer API purchases.subscriptionsv2.get yanıtının kullanılan kısmı. */
export interface PlaySubscriptionV2 {
  subscriptionState?: string;
  acknowledgementState?: string;
  testPurchase?: unknown;
  lineItems?: Array<{ productId?: string; expiryTime?: string }>;
  externalAccountIdentifiers?: { obfuscatedExternalAccountId?: string };
  linkedPurchaseToken?: string;
}

export interface Entitlement {
  isPremium: boolean;
  verified: true;
  productId: string | null;
  expiresAt: Date | null;
  state: string;
  source: 'google_play';
  testPurchase: boolean;
  needsAck: boolean;
}

export class VerificationError extends Error {
  code: string;
  constructor(code: string, message: string) {
    super(message);
    this.code = code;
  }
}

/** Abonelik bu durumlarda (ve süre dolmamışsa) premium sayılır. */
const ENTITLED_STATES = new Set([
  'SUBSCRIPTION_STATE_ACTIVE',
  'SUBSCRIPTION_STATE_IN_GRACE_PERIOD',
  // iptal edildi ama dönem sonuna kadar hak devam eder
  'SUBSCRIPTION_STATE_CANCELED',
]);

export function validateRequest(input: unknown): { productId: ProductId; purchaseToken: string } {
  if (typeof input !== 'object' || input === null) throw new VerificationError('invalid-argument', 'body');
  const { productId, purchaseToken } = input as Record<string, unknown>;
  if (typeof productId !== 'string' || !(PRODUCT_IDS as readonly string[]).includes(productId)) {
    throw new VerificationError('invalid-argument', 'productId');
  }
  if (typeof purchaseToken !== 'string' || purchaseToken.length < 10 || purchaseToken.length > 4096) {
    throw new VerificationError('invalid-argument', 'purchaseToken');
  }
  return { productId: productId as ProductId, purchaseToken };
}

/**
 * Google'ın yanıtından yetki kararı verir.
 * @param expectedAccount Satın almaya istemcinin bağladığı obfuscated hesap kimliği
 *        (uid'nin özeti). Verilirse eşleşmesi zorunludur.
 */
export function decideEntitlement(
  sub: PlaySubscriptionV2,
  requestedProductId: string,
  now: Date,
  opts: { expectedAccount?: string; allowTestPurchases?: boolean } = {},
): Entitlement {
  const state = sub.subscriptionState ?? 'SUBSCRIPTION_STATE_UNSPECIFIED';
  const items = sub.lineItems ?? [];
  const item = items.find((i) => i.productId === requestedProductId);
  if (!item) throw new VerificationError('failed-precondition', 'product mismatch');

  const acct = sub.externalAccountIdentifiers?.obfuscatedExternalAccountId;
  if (opts.expectedAccount && acct && acct !== opts.expectedAccount) {
    throw new VerificationError('permission-denied', 'purchase belongs to another account');
  }

  const isTest = sub.testPurchase != null;
  if (isTest && !opts.allowTestPurchases) {
    throw new VerificationError('failed-precondition', 'test purchase not allowed');
  }

  const expiresAt = item.expiryTime ? new Date(item.expiryTime) : null;
  const notExpired = expiresAt != null && !Number.isNaN(expiresAt.getTime()) && expiresAt.getTime() > now.getTime();
  const isPremium = ENTITLED_STATES.has(state) && notExpired;

  return {
    isPremium,
    verified: true,
    productId: requestedProductId,
    expiresAt,
    state,
    source: 'google_play',
    testPurchase: isTest,
    needsAck: isPremium && sub.acknowledgementState === 'ACKNOWLEDGEMENT_STATE_PENDING',
  };
}

/** RTDN (Real-time developer notification) mesajını çözümler. */
export function parseRtdn(base64Data: string): { packageName: string; purchaseToken: string; subscriptionId: string; notificationType: number } | null {
  try {
    const json = JSON.parse(Buffer.from(base64Data, 'base64').toString('utf8'));
    const n = json?.subscriptionNotification;
    if (!n || typeof n.purchaseToken !== 'string' || typeof json.packageName !== 'string') return null;
    return { packageName: json.packageName, purchaseToken: n.purchaseToken, subscriptionId: String(n.subscriptionId ?? ''), notificationType: Number(n.notificationType) };
  } catch {
    return null;
  }
}
