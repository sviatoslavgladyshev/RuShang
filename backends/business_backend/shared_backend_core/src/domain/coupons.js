const {admin, collections} = require('../firebase');
const {createError} = require('../utils/httpError');
const {
  normalizeBoolean,
  normalizeNumber,
  normalizeObject,
  normalizeString,
  normalizeStringArray,
  requireString,
  pickDefinedEntries,
} = require('../utils/helpers');

const COUPON_TYPES = new Set(['percentage', 'fixed']);
const COUPON_STATUS_ACTIVE = 'active';

function isCouponDeleted(coupon) {
  return coupon.deletedAt !== null && coupon.deletedAt !== undefined;
}

function getCouponStatus(coupon, now = new Date()) {
  if (isCouponDeleted(coupon)) return 'deleted';
  if (coupon.isActive === false) return 'inactive';
  if (coupon.validFrom && new Date(coupon.validFrom) > now) return 'scheduled';
  if (coupon.validUntil && new Date(coupon.validUntil) < now) return 'expired';
  if (coupon.totalRedemptionLimit !== null && coupon.usageCount >= coupon.totalRedemptionLimit) {
    return 'limit_reached';
  }
  return COUPON_STATUS_ACTIVE;
}

function serializeCoupon(doc) {
  const data = doc.data ? doc.data() : doc;
  const applicableServiceIds = Array.isArray(data.applicableServiceIds)
    ? data.applicableServiceIds
    : (Array.isArray(data.applicableServices) ? data.applicableServices : []);
  const coupon = {
    id: doc.id || data.id,
    businessId: data.businessId,
    title: data.title,
    description: data.description || null,
    code: data.code,
    type: data.type || data.discountType,
    discountType: data.discountType || data.type,
    value: data.value ?? data.discountValue,
    discountValue: data.discountValue ?? data.value,
    minimumSpend: data.minimumSpend ?? data.minSpend ?? null,
    minSpend: data.minSpend ?? data.minimumSpend ?? null,
    minimumBookingRequirement: data.minimumBookingRequirement ?? null,
    validFrom: data.validFrom || null,
    validUntil: data.validUntil || null,
    totalRedemptionLimit: data.totalRedemptionLimit ?? data.maxRedemptions ?? null,
    maxRedemptions: data.maxRedemptions ?? data.totalRedemptionLimit ?? null,
    perUserRedemptionLimit: data.perUserRedemptionLimit ?? data.maxRedemptionsPerUser ?? null,
    maxRedemptionsPerUser: data.maxRedemptionsPerUser ?? data.perUserRedemptionLimit ?? null,
    usageCount: data.usageCount ?? 0,
    isActive: data.isActive !== false,
    isPublic: data.isPublic !== false,
    firstTimeCustomerOnly: data.firstTimeCustomerOnly === true,
    applicableServiceIds,
    applicableServices: applicableServiceIds,
    conditions: data.conditions || {},
    createdBy: data.createdBy || null,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
    deletedAt: data.deletedAt || null,
    deletedBy: data.deletedBy || null,
  };
  return {
    ...coupon,
    status: getCouponStatus(coupon),
  };
}

function buildCouponPayload(input, {businessId, createdBy, allowPartial = false} = {}) {
  const title = input.title !== undefined ? normalizeString(input.title, {max: 160}) : null;
  const code = input.code !== undefined ? normalizeString(input.code, {max: 60}) : null;
  const type = input.type !== undefined || input.discountType !== undefined
    ? normalizeString(input.type ?? input.discountType, {max: 40})
    : null;

  if (!allowPartial) {
    if (!title) throw createError(400, 'missing-field', 'title is required', {field: 'title'});
    if (!code) throw createError(400, 'missing-field', 'code is required', {field: 'code'});
    if (!type) throw createError(400, 'missing-field', 'type is required', {field: 'type'});
  }

  if (type && !COUPON_TYPES.has(type)) {
    throw createError(400, 'invalid-coupon-type', 'Only fixed and percentage coupons are supported', {type});
  }

  const value = input.value !== undefined || input.discountValue !== undefined
    ? normalizeNumber(input.value ?? input.discountValue, {min: 0})
    : undefined;
  if (!allowPartial && value === undefined) {
    throw createError(400, 'missing-field', 'value is required', {field: 'value'});
  }
  if (type === 'percentage' && value !== undefined && value > 100) {
    throw createError(400, 'invalid-coupon-value', 'Percentage coupons cannot exceed 100%', {value});
  }

  const applicableServiceIds = input.applicableServiceIds !== undefined
    ? normalizeStringArray(input.applicableServiceIds, {maxItems: 30, itemMax: 120})
    : (input.applicableServices !== undefined
      ? normalizeStringArray(input.applicableServices, {maxItems: 30, itemMax: 120})
      : undefined);

  return pickDefinedEntries({
    businessId,
    title,
    description: input.description !== undefined ? normalizeString(input.description, {max: 3000, allowEmpty: true}) || '' : undefined,
    code: code ? code.toUpperCase() : undefined,
    type,
    discountType: type,
    value,
    discountValue: value,
    minimumSpend: input.minimumSpend !== undefined || input.minSpend !== undefined
      ? normalizeNumber(input.minimumSpend ?? input.minSpend, {min: 0})
      : undefined,
    minSpend: input.minimumSpend !== undefined || input.minSpend !== undefined
      ? normalizeNumber(input.minimumSpend ?? input.minSpend, {min: 0})
      : undefined,
    minimumBookingRequirement: input.minimumBookingRequirement !== undefined ? normalizeNumber(input.minimumBookingRequirement, {min: 1, integer: true}) : undefined,
    validFrom: input.validFrom !== undefined ? requireString(input.validFrom, 'validFrom') : undefined,
    validUntil: input.validUntil !== undefined ? requireString(input.validUntil, 'validUntil') : undefined,
    totalRedemptionLimit: input.totalRedemptionLimit !== undefined || input.maxRedemptions !== undefined
      ? normalizeNumber(input.totalRedemptionLimit ?? input.maxRedemptions, {min: 1, integer: true})
      : undefined,
    maxRedemptions: input.totalRedemptionLimit !== undefined || input.maxRedemptions !== undefined
      ? normalizeNumber(input.totalRedemptionLimit ?? input.maxRedemptions, {min: 1, integer: true})
      : undefined,
    perUserRedemptionLimit: input.perUserRedemptionLimit !== undefined || input.maxRedemptionsPerUser !== undefined
      ? normalizeNumber(input.perUserRedemptionLimit ?? input.maxRedemptionsPerUser, {min: 1, integer: true})
      : undefined,
    maxRedemptionsPerUser: input.perUserRedemptionLimit !== undefined || input.maxRedemptionsPerUser !== undefined
      ? normalizeNumber(input.perUserRedemptionLimit ?? input.maxRedemptionsPerUser, {min: 1, integer: true})
      : undefined,
    usageCount: input.usageCount !== undefined ? normalizeNumber(input.usageCount, {min: 0, integer: true}) : undefined,
    isActive: input.isActive !== undefined ? normalizeBoolean(input.isActive, true) : undefined,
    isPublic: input.isPublic !== undefined ? normalizeBoolean(input.isPublic, true) : undefined,
    firstTimeCustomerOnly: input.firstTimeCustomerOnly !== undefined ? normalizeBoolean(input.firstTimeCustomerOnly, false) : undefined,
    applicableServiceIds,
    conditions: input.conditions !== undefined ? normalizeObject(input.conditions, {}) : undefined,
    createdBy,
    deletedAt: input.deletedAt !== undefined ? input.deletedAt : undefined,
    deletedBy: input.deletedBy !== undefined ? normalizeString(input.deletedBy, {max: 120}) : undefined,
  });
}

function isCouponActiveNow(coupon, now = new Date()) {
  return getCouponStatus(coupon, now) === COUPON_STATUS_ACTIVE;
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
  return snapshot.docs
      .map((doc) => doc.data())
      .filter((booking) => !booking.couponUsageReleasedAt)
      .length;
}

async function countUserBusinessBookings({businessId, clientUserId}) {
  const snapshot = await collections.bookings()
      .where('businessId', '==', businessId)
      .where('clientUserId', '==', clientUserId)
      .get();
  return snapshot.docs
      .map((doc) => doc.data())
      .filter((booking) => !['cancelled', 'rejected'].includes(booking.status))
      .length;
}

async function validateCouponForBooking({
  coupon,
  clientUserId,
  businessId,
  partySize,
  subtotal,
  serviceId,
}) {
  const normalized = serializeCoupon(coupon);
  if (normalized.businessId !== businessId) {
    throw createError(400, 'coupon-business-mismatch', 'Coupon does not belong to the selected business');
  }
  if (isCouponDeleted(normalized)) {
    throw createError(404, 'coupon-not-found', 'Coupon not found');
  }

  const status = getCouponStatus(normalized);
  if (status === 'inactive') {
    throw createError(400, 'coupon-inactive', 'Coupon is not currently active');
  }
  if (status === 'scheduled') {
    throw createError(400, 'coupon-not-active-yet', 'Coupon is not active yet');
  }
  if (status === 'expired') {
    throw createError(400, 'coupon-expired', 'Coupon has expired');
  }
  if (normalized.totalRedemptionLimit !== null && normalized.usageCount >= normalized.totalRedemptionLimit) {
    throw createError(400, 'coupon-limit-reached', 'Coupon redemption limit has been reached');
  }
  if (normalized.minimumBookingRequirement !== null && (partySize || 1) < normalized.minimumBookingRequirement) {
    throw createError(400, 'coupon-minimum-booking', 'Booking does not satisfy the coupon minimum booking requirement');
  }
  if (normalized.minimumSpend !== null && Number(subtotal || 0) < normalized.minimumSpend) {
    throw createError(400, 'coupon-minimum-spend', 'Booking does not satisfy the coupon minimum spend', {
      minimumSpend: normalized.minimumSpend,
    });
  }
  if (normalized.applicableServiceIds.length > 0) {
    if (!serviceId || !normalized.applicableServiceIds.includes(serviceId)) {
      throw createError(400, 'coupon-not-applicable', 'Coupon does not apply to the selected service', {
        serviceId,
      });
    }
  }
  if (normalized.firstTimeCustomerOnly) {
    const priorBookings = await countUserBusinessBookings({businessId, clientUserId});
    if (priorBookings > 0) {
      throw createError(400, 'coupon-first-time-only', 'Coupon is only available to first-time customers');
    }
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

async function decrementCouponUsage(couponId, transaction = null) {
  const ref = collections.coupons().doc(couponId);
  if (transaction) {
    transaction.set(ref, {
      usageCount: admin.firestore.FieldValue.increment(-1),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
    return;
  }
  await ref.set({
    usageCount: admin.firestore.FieldValue.increment(-1),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
}

module.exports = {
  COUPON_TYPES,
  COUPON_STATUS_ACTIVE,
  serializeCoupon,
  buildCouponPayload,
  getCouponStatus,
  isCouponDeleted,
  isCouponActiveNow,
  getCouponOrThrow,
  validateCouponForBooking,
  incrementCouponUsage,
  decrementCouponUsage,
};
