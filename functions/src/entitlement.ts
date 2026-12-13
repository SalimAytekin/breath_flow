// Saf (yan etkisiz) yetki kararı mantığı. Firebase/Google bağımlılığı yok;
// `node --experimental-strip-types --test` ile bağımlılık kurmadan test edilir.

export const PRODUCT_IDS = ['premium_monthly', 'premium_yearly', 'premium_trial'] as const;
export type ProductId = (typeof PRODUCT_IDS)[number];

/** Google Play Developer API purchases.subscriptionsv2.get yanıtının kullanılan kısmı. */
export interface PlaySubscriptionV2 {
  subscriptionState?: string;
  acknowledgementState?: string;
  testPurchase?: unknown;
  lineItems?: Array<{
    productId?: string;
    expiryTime?: string;
    offerDetails?: { basePlanId?: string; offerId?: string };
    /** Şu anki fiyat aşaması: freeTrial / introductoryPrice / basePrice / prorationPeriod. */
    offerPhase?: { freeTrial?: object; introductoryPrice?: object; basePrice?: object; prorationPeriod?: object };
  }>;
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
  /** Ücretsiz deneme aşamasında mı (satış sayılmaz). */
  inTrial: boolean;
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
    inTrial: item.offerPhase?.freeTrial != null,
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

// ─────────────────────────── RTDN olayları ───────────────────────────

/** RTDN mesajı: abonelik bildirimi, iade (voided) ya da Play Console testi. */
export type RtdnMessage =
  | { kind: 'subscription'; packageName: string; purchaseToken: string; subscriptionId: string; notificationType: number; eventTimeMillis: number | null }
  | { kind: 'voided'; packageName: string; purchaseToken: string; orderId: string; refundType: number; eventTimeMillis: number | null }
  | { kind: 'test'; packageName: string };

export function parseRtdnMessage(base64Data: string): RtdnMessage | null {
  try {
    const json = JSON.parse(Buffer.from(base64Data, 'base64').toString('utf8'));
    if (typeof json?.packageName !== 'string') return null;
    const t = Number(json.eventTimeMillis);
    const eventTimeMillis = Number.isFinite(t) && t > 0 ? t : null;
    const n = json.subscriptionNotification;
    if (n && typeof n.purchaseToken === 'string') {
      return { kind: 'subscription', packageName: json.packageName, purchaseToken: n.purchaseToken, subscriptionId: String(n.subscriptionId ?? ''), notificationType: Number(n.notificationType), eventTimeMillis };
    }
    const v = json.voidedPurchaseNotification;
    if (v && typeof v.purchaseToken === 'string') {
      return { kind: 'voided', packageName: json.packageName, purchaseToken: v.purchaseToken, orderId: String(v.orderId ?? ''), refundType: Number(v.refundType ?? 0), eventTimeMillis };
    }
    if (json.testNotification) return { kind: 'test', packageName: json.packageName };
    return null;
  } catch {
    return null;
  }
}

/** Google Play SubscriptionNotification.notificationType değerleri. */
export const RTDN = {
  RECOVERED: 1,
  RENEWED: 2,
  CANCELED: 3,
  PURCHASED: 4,
  ON_HOLD: 5,
  IN_GRACE_PERIOD: 6,
  RESTARTED: 7,
  DEFERRED: 9,
  PAUSED: 10,
  PAUSE_SCHEDULE_CHANGED: 11,
  REVOKED: 12,
  EXPIRED: 13,
  PENDING_PURCHASE_CANCELED: 20,
} as const;

export type BillingEventType =
  | 'trial_started'
  | 'trial_converted'
  | 'trial_expired'
  | 'subscription_started'
  | 'subscription_renewed'
  | 'subscription_cancelled'
  | 'subscription_expired'
  | 'subscription_refunded'
  | 'subscription_recovered'
  | 'subscription_on_hold'
  | 'subscription_in_grace'
  | 'subscription_restarted';

/**
 * Bildirimi Analytics olayına çevirir. [prevInTrial]: sunucudaki son kayıtta
 * abonelik deneme aşamasındaydı (yenileme = denemeden ücretliye geçiş).
 * Deneme hiçbir zaman ücretli başlangıç sayılmaz.
 */
export function classifyNotification(type: number, prevInTrial: boolean, now: Pick<Entitlement, 'inTrial'>): BillingEventType | null {
  switch (type) {
    case RTDN.PURCHASED:
      return now.inTrial ? 'trial_started' : 'subscription_started';
    case RTDN.RENEWED:
      return prevInTrial ? 'trial_converted' : 'subscription_renewed';
    case RTDN.CANCELED:
      return 'subscription_cancelled';
    case RTDN.EXPIRED:
      return prevInTrial ? 'trial_expired' : 'subscription_expired';
    case RTDN.REVOKED:
      return 'subscription_refunded';
    case RTDN.RECOVERED:
      return 'subscription_recovered';
    case RTDN.ON_HOLD:
      return 'subscription_on_hold';
    case RTDN.IN_GRACE_PERIOD:
      return 'subscription_in_grace';
    case RTDN.RESTARTED:
      return 'subscription_restarted';
    default:
      return null;
  }
}

// ─────────────────────────── kamera koçu hakkı ───────────────────────────
// Uygulamadaki FreeTier ile aynı kural (lib/evenly/access/free_tier.dart).

export const COACH_INITIAL = 2;
export const COACH_REFILL_MS = 7 * 24 * 60 * 60 * 1000;
export const COACH_LEDGER_CAP = 60;

export interface CoachCreditRecord {
  sid: string;
  at: string; // ISO, sunucu saati
  clock: 'server';
}

export function coachAllowance(ledger: CoachCreditRecord[], now: Date): { available: boolean; initialLeft: number; nextAt: Date | null } {
  const ids = new Set(ledger.map((c) => c.sid));
  const initialLeft = Math.max(0, COACH_INITIAL - ids.size);
  if (initialLeft > 0) return { available: true, initialLeft, nextAt: null };
  const last = Math.max(...ledger.map((c) => Date.parse(c.at)));
  const next = last + COACH_REFILL_MS;
  return now.getTime() >= next ? { available: true, initialLeft: 0, nextAt: null } : { available: false, initialLeft: 0, nextAt: new Date(next) };
}

export function validateSessionId(input: unknown): string {
  const sid = (input as { sessionId?: unknown } | null)?.sessionId;
  if (typeof sid !== 'string' || !/^[a-f0-9]{16,64}$/.test(sid)) throw new VerificationError('invalid-argument', 'sessionId');
  return sid;
}

/**
 * Kamera oturumunu deftere yazar (sunucu saatiyle). Aynı kimlik ikinci kez
 * yazılmaz; premium kullanım ücretsiz hak harcamaz. Seans zaten başladığı için
 * hak kalmasa da reddedilmez (kamera seans ortasında kapanmaz); kayıt yine
 * tutulur ki sonraki hak doğru hesaplansın.
 */
export function claimCoach(ledger: CoachCreditRecord[], sid: string, now: Date, isPremium: boolean): { ledger: CoachCreditRecord[]; consumed: boolean; allowedBefore: boolean } {
  const allowedBefore = isPremium || coachAllowance(ledger, now).available;
  if (isPremium || ledger.some((c) => c.sid === sid)) return { ledger, consumed: false, allowedBefore };
  const next = [{ sid, at: now.toISOString(), clock: 'server' as const }, ...ledger]
    .sort((a, b) => Date.parse(b.at) - Date.parse(a.at))
    .slice(0, COACH_LEDGER_CAP);
  return { ledger: next, consumed: true, allowedBefore };
}

// ─────────────────────────── sıra ve tekrar güvenliği ───────────────────────────

/**
 * Olay kimliği: Play aynı bildirimi farklı Pub/Sub mesajlarıyla da
 * gönderebilir. Kimlik token özeti + tür + olay zamanından türetilir, böylece
 * aynı olay iki kez sayılmaz. Olay zamanı yoksa Pub/Sub mesaj kimliği kullanılır.
 */
export function billingEventId(tokenHash: string, msg: Exclude<RtdnMessage, { kind: 'test' }>, messageId: string): string {
  const kind = msg.kind === 'voided' ? 'voided' : String(msg.notificationType);
  return msg.eventTimeMillis == null ? `m_${messageId}` : `${tokenHash.slice(0, 24)}_${kind}_${msg.eventTimeMillis}`;
}

export interface StoredStatus {
  tokenHash?: string;
  isPremium?: boolean;
  expiresAtMs?: number | null;
}

/**
 * Bu token'ın sonucu hesabın premium durumunu yazabilir mi?
 * Yükseltme/yeniden abonelikte eski token'ın gecikmiş "bitti" bildirimi, yeni
 * token'la açılmış ve süresi dolmamış premium durumunu EZMEMELİ (sırası
 * değişmiş/gecikmiş bildirimler). Aynı token her zaman yazılır; yerini başka
 * token'a bırakmış (superseded) token hiçbir zaman başka token'ın durumunu ezmez.
 */
export function mayWriteStatus(existing: StoredStatus | null, incoming: { tokenHash: string; isPremium: boolean }, superseded: boolean, nowMs: number): boolean {
  if (!existing || existing.tokenHash == null || existing.tokenHash === incoming.tokenHash) return true;
  if (superseded) return false;
  const existingActive = existing.isPremium === true && existing.expiresAtMs != null && existing.expiresAtMs > nowMs;
  return incoming.isPremium || !existingActive;
}
