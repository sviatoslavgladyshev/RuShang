const {admin, collections} = require('../firebase');
const {createError} = require('../utils/httpError');
const {
  normalizeBoolean,
  normalizeNumber,
  normalizeObject,
  normalizeString,
  requireString,
  pickDefinedEntries,
} = require('../utils/helpers');

const COUPON_TYPES = new Set(['percentage', 'fixed', 'special_offer', 'bundle']);

function serializeCoupon(doc) {
  const data = doc.data ? doc.data() : doc;
  return {
    id: doc.id || data.id,
    businessId: data.businessId,
    title: data.title,
    description: data.description || null,
    code: data.code,
    type: data.type,
    value: data.value,
    minimumSpend: data.minimumSpend ?? null,
    minimumBookingRequirement: data.minimumBookingRequirement ?? null,
    validFrom: data.validFrom || null,
    validUntil: data.validUntil || null,
    totalRedemptionLimit: data.totalRedemptionLimit ?? null,
    perUserRedemptionLimit: data.perUserRedemptionLimit ?? null,
    usageCount: data.usageCount ?? 0,
    isActive: data.isActive !== false,
    isPublic: data.isPublic !== false,
    conditions: data.conditions || {},
    createdBy: data.createdBy || null,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
  };
}

function buildCouponPayload(input, {businessId, createdBy, allowPartial = false} = {}) {
  const title = input.title !== undefined ? normalizeString(input.title, {max: 160}) : null;
  const code = input.code !== undefined ? normalizeString(input.code, {max: 60}) : null;
  const type = input.type !== undefined ? normalizeString(input.type, {max: 40}) : null;

  if (!allowPartial) {
    if (!title) throw createError(400, 'missing-field', 'title is required', {field: 'title'});
    if (!code) throw createError(400, 'missing-field', 'code is required', {field: 'code'});
    if (!type) throw createError(400, 'missing-field', 'type is required', {field: 'type'});
  }

  if (type && !COUPON_TYPES.has(type)) {
    throw createError(400, 'invalid-coupon-type', 'Unsupported coupon type', {type});
  }

  return pickDefinedEntries({
    businessId,
    title,
    description: input.description !== undefined ? normalizeString(input.description, {max: 3000, allowEmpty: true}) || '' : undefined,
    code: code ? code.toUpperCase() : undefined,
    type,
    value: input.value !== undefined ? normalizeNumber(input.value, {min: 0}) : undefined,
    minimumSpend: input.minimumSpend !== undefined ? normalizeNumber(input.minimumSpend, {min: 0}) : undefined,
    minimumBookingRequirement: input.minimumBookingRequirement !== undefined ? normalizeNumber(input.minimumBookingRequirement, {min: 1, integer: true}) : undefined,
    validFrom: input.validFrom !== undefined ? requireString(input.validFrom, 'validFrom') : undefined,
    validUntil: input.validUntil !== undefined ? requireString(input.validUntil, 'validUntil') : undefined,
    totalRedemptionLimit: input.totalRedemptionLimit !== undefined ? normalizeNumber(input.totalRedemptionLimit, {min: 1, integer: true}) : undefined,
    perUserRedemptionLimit: input.perUserRedemptionLimit !== undefined ? normalizeNumber(input.perUserRedemptionLimit, {min: 1, integer: true}) : undefined,
    usageCount: input.usageCount !== undefined ? normalizeNumber(input.usageCount, {min: 0, integer: true}) : undefined,
    isActive: input.isActive !== undefined ? normalizeBoolean(input.isActive, true) : undefined,
    isPublic: input.isPublic !== undefined ? normalizeBoolean(input.isPublic, true) : undefined,
    conditions: input.conditions !== undefined ? normalizeObject(input.conditions, {}) : undefined,
    createdBy,
  });
}

function isCouponActiveNow(coupon, now = new Date()) {
  if (coupon.isActive === false) return false;
  if (coupon.validFrom && new Date(coupon.validFrom) > now) return false;
  if (coupon.validUntil && new Date(coupon.validUntil) < now) return false;
  return true;
}

async function getCouponOrThrow(couponId) {
  const snapshot = await collections.coupons().doc(couponId).get();
  if (!snapshot.exists) {
    throw createError(404, 'coupon-not-found', 'Coupon not found', {couponId});
  }
  return snapshot;
}

async function countUserCouponUsage({couponId, clientUserId}) {
  const snapshot = await collections.bookings()
      .where('couponId', '==', couponId)
      .where('clientUserId', '==', clientUserId)
      .get();
  return snapshot.size;
}

async function validateCouponForBooking({coupon, clientUserId, businessId, partySize}) {
  const normalized = serializeCoupon(coupon);
  if (normalized.businessId !== businessId) {
    throw createError(400, 'coupon-business-mismatch', 'Coupon does not belong to the selected business');
  }
  if (!isCouponActiveNow(normalized)) {
    throw createError(400, 'coupon-inactive', 'Coupon is not currently active');
  }
  if (normalized.totalRedemptionLimit !== null && normalized.usageCount >= normalized.totalRedemptionLimit) {
    throw createError(400, 'coupon-limit-reached', 'Coupon redemption limit has been reached');
  }
  if (normalized.minimumBookingRequirement !== null && (partySize || 1) < normalized.minimumBookingRequirement) {
    throw createError(400, 'coupon-minimum-booking', 'Booking does not satisfy the coupon minimum booking requirement');
  }
  if (normalized.perUserRedemptionLimit !== null) {
    const userUsage = await countUserCouponUsage({couponId: normalized.id, clientUserId});
    if (userUsage >= normalized.perUserRedemptionLimit) {
      throw createError(400, 'coupon-user-limit-reached', 'You have reached the redemption limit for this coupon');
    }
  }
  return normalized;
}

async function incrementCouponUsage(couponId, transaction = null) {
  const ref = collections.coupons().doc(couponId);
  if (transaction) {
    transaction.set(ref, {
      usageCount: admin.firestore.FieldValue.increment(1),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
    return;
  }
  await ref.set({
    usageCount: admin.firestore.FieldValue.increment(1),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
}

module.exports = {
  COUPON_TYPES,
  serializeCoupon,
  buildCouponPayload,
  isCouponActiveNow,
  getCouponOrThrow,
  validateCouponForBooking,
  incrementCouponUsage,
};
