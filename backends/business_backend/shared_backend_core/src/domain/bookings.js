const crypto = require('crypto');
const {admin, collections} = require('../firebase');
const {createError} = require('../utils/httpError');
const {
  normalizeNumber,
  normalizeString,
  normalizeTime,
  normalizeIsoDate,
  pickDefinedEntries,
} = require('../utils/helpers');

const BOOKING_STATUSES = new Set(['pending', 'confirmed', 'rejected', 'completed', 'cancelled']);
const BOOKING_CHECK_IN_STATUSES = new Set(['pending', 'checked_in', 'invalidated']);
const DEFAULT_BOOKING_CURRENCY = 'CNY';

function buildIssuedCheckIn() {
  return {
    token: crypto.randomBytes(24).toString('hex'),
    status: 'pending',
    issuedAt: null,
    checkedInAt: null,
    checkedInBy: null,
    invalidatedAt: null,
    invalidatedReason: null,
  };
}

function extractCheckIn(data = {}) {
  const raw = data.checkIn && typeof data.checkIn === 'object' ? data.checkIn : {};
  const status = BOOKING_CHECK_IN_STATUSES.has(raw.status) ? raw.status : 'pending';
  return {
    token: raw.token || null,
    status,
    issuedAt: raw.issuedAt || null,
    checkedInAt: raw.checkedInAt || null,
    checkedInBy: raw.checkedInBy || null,
    invalidatedAt: raw.invalidatedAt || null,
    invalidatedReason: raw.invalidatedReason || null,
  };
}

function roundCurrency(value) {
  return Math.round((Number(value) + Number.EPSILON) * 100) / 100;
}

function extractPricing(data = {}) {
  const rawPricing = data.pricing && typeof data.pricing === 'object'
    ? data.pricing
    : {};
  const originalSubtotal = Number(
      rawPricing.originalSubtotal ??
      data.originalSubtotal ??
      rawPricing.subtotal ??
      data.subtotal ??
      data.estimatedPrice ??
      0,
  );
  const discountAmount = Number(rawPricing.discountAmount ?? data.discountAmount ?? 0);
  const finalTotal = Number(
      rawPricing.finalTotal ??
      data.finalTotal ??
      data.finalPrice ??
      Math.max(originalSubtotal - discountAmount, 0),
  );

  return {
    currency: rawPricing.currency || data.currency || DEFAULT_BOOKING_CURRENCY,
    partySize: Number(rawPricing.partySize ?? data.partySize ?? 1) || 1,
    pricingModel: rawPricing.pricingModel || data.pricingModel || 'per_booking',
    unitPrice: Number(rawPricing.unitPrice ?? rawPricing.baseUnitPrice ?? data.unitPrice ?? data.baseUnitPrice ?? 0) || 0,
    baseUnitPrice: Number(rawPricing.unitPrice ?? rawPricing.baseUnitPrice ?? data.unitPrice ?? data.baseUnitPrice ?? 0) || 0,
    originalSubtotal: roundCurrency(Math.max(originalSubtotal, 0)),
    discountAmount: roundCurrency(Math.max(discountAmount, 0)),
    finalTotal: roundCurrency(Math.max(finalTotal, 0)),
    priceSource: rawPricing.priceSource || data.priceSource || 'unknown',
  };
}

function calculateDiscountAmount({coupon, subtotal}) {
  if (!coupon) return 0;
  if (coupon.type === 'fixed') {
    return roundCurrency(Math.min(coupon.value || 0, subtotal));
  }
  if (coupon.type === 'percentage') {
    return roundCurrency(Math.min(subtotal, subtotal * ((coupon.value || 0) / 100)));
  }
  throw createError(400, 'unsupported-coupon-type', 'Only fixed and percentage coupons can be applied to bookings', {
    couponType: coupon.type,
  });
}

function buildBookingPricing({service, partySize, coupon = null}) {
  const normalizedPartySize = normalizeNumber(partySize, {
    min: 1,
    max: 50,
    integer: true,
  }) || 1;
  const pricingModel = service.pricingModel || 'per_booking';
  const unitPrice = roundCurrency(Number(service.price || 0));
  const multiplier = pricingModel === 'per_person' ? normalizedPartySize : 1;
  const originalSubtotal = roundCurrency(unitPrice * multiplier);
  const discountAmount = calculateDiscountAmount({coupon, subtotal: originalSubtotal});
  const finalTotal = roundCurrency(Math.max(originalSubtotal - discountAmount, 0));

  return {
    currency: service.currency || DEFAULT_BOOKING_CURRENCY,
    partySize: normalizedPartySize,
    pricingModel,
    unitPrice,
    baseUnitPrice: unitPrice,
    originalSubtotal,
    discountAmount,
    finalTotal,
    priceSource: 'business_service',
  };
}

function buildServiceSnapshot(service) {
  return {
    id: service.id,
    name: service.name,
    description: service.description || null,
    price: roundCurrency(service.price || 0),
    currency: service.currency || DEFAULT_BOOKING_CURRENCY,
    pricingModel: service.pricingModel || 'per_booking',
    durationMinutes: Number(service.durationMinutes || 60),
    requiresApproval: service.requiresApproval !== false,
    maxBookingsPerSlot: Number(service.maxBookingsPerSlot || 1),
  };
}

function buildAppliedCouponSnapshot(coupon, pricing = null) {
  if (!coupon) return null;
  return {
    id: coupon.id,
    code: coupon.code,
    title: coupon.title || null,
    type: coupon.type,
    value: coupon.value,
    currency: pricing?.currency || DEFAULT_BOOKING_CURRENCY,
    discountAmount: pricing?.discountAmount ?? null,
  };
}

function serializeBooking(doc) {
  const data = doc.data ? doc.data() : doc;
  const pricing = extractPricing(data);
  const appliedCoupon = data.appliedCoupon || data.discountSnapshot || null;
  const serviceSnapshot = data.serviceSnapshot || null;
  const serviceName = data.serviceName || serviceSnapshot?.name || 'Booking';
  const checkIn = extractCheckIn(data);
  return {
    id: doc.id || data.id,
    clientId: data.clientId || data.clientUserId,
    clientUserId: data.clientUserId,
    clientName: data.clientName || data.userName || null,
    clientEmail: data.clientEmail || data.userEmail || null,
    clientPhone: data.clientPhone || data.userPhone || null,
    clientImage: data.clientImage || data.userImage || null,
    businessId: data.businessId,
    businessOwnerId: data.businessOwnerId || null,
    businessName: data.businessName || null,
    businessImage: data.businessImage || null,
    bookingDate: data.bookingDate,
    bookingTime: data.bookingTime,
    startTime: data.startTime || null,
    endTime: data.endTime || null,
    timezone: data.timezone || null,
    durationMinutes: data.durationMinutes ?? serviceSnapshot?.durationMinutes ?? null,
    partySize: data.partySize || 1,
    notes: data.notes || null,
    status: data.status || 'pending',
    source: data.source || 'client_app',
    serviceId: data.serviceId || serviceSnapshot?.id || null,
    serviceSnapshot,
    couponId: data.couponId || null,
    couponCode: data.couponCode || null,
    appliedCoupon,
    discountSnapshot: data.discountSnapshot || null,
    cancellationReason: data.cancellationReason || null,
    cancelledBy: data.cancelledBy || null,
    confirmedAt: data.confirmedAt || null,
    completedAt: data.completedAt || null,
    cancelledAt: data.cancelledAt || null,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
    statusHistory: Array.isArray(data.statusHistory) ? data.statusHistory : [],
    serviceName,
    description: data.notes || data.description || null,
    preferredDate: data.bookingDate,
    preferredTime: data.bookingTime,
    scheduledDate: data.bookingDate,
    scheduledTime: data.bookingTime,
    userId: data.clientUserId,
    userName: data.clientName || data.userName || null,
    userEmail: data.clientEmail || data.userEmail || null,
    userPhone: data.clientPhone || data.userPhone || null,
    userImage: data.clientImage || data.userImage || null,
    businessNotes: data.businessNotes || null,
    checkIn,
    pricing,
    originalSubtotal: pricing.originalSubtotal,
    priceBeforeDiscount: data.priceBeforeDiscount ?? pricing.originalSubtotal,
    discountAmount: pricing.discountAmount,
    finalTotal: pricing.finalTotal,
    estimatedPrice: pricing.originalSubtotal,
    finalPrice: pricing.finalTotal,
    currency: pricing.currency,
  };
}

function buildBookingPayload(input, context) {
  const bookingDate = normalizeIsoDate(input.bookingDate, 'bookingDate');
  const bookingTime = normalizeTime(input.bookingTime, 'bookingTime');
  const partySize = normalizeNumber(input.partySize, {min: 1, max: 50, integer: true}) || 1;
  const serviceName = normalizeString(context.serviceName || input.serviceName, {max: 160}) || 'Booking';
  const pricing = context.pricing || null;
  const appliedCoupon = context.appliedCoupon || null;
  const checkIn = context.checkIn || buildIssuedCheckIn();

  return pickDefinedEntries({
    clientUserId: context.clientUserId,
    userId: context.clientUserId,
    clientId: context.clientUserId,
    clientName: context.clientName,
    clientEmail: context.clientEmail,
    clientPhone: context.clientPhone,
    clientImage: context.clientImage,
    businessId: context.businessId,
    businessOwnerId: context.businessOwnerId,
    businessName: context.businessName,
    businessImage: context.businessImage,
    bookingDate,
    date: bookingDate,
    bookingTime,
    startTime: context.startTime,
    endTime: context.endTime,
    timezone: context.timezone,
    durationMinutes: context.durationMinutes,
    partySize,
    notes: normalizeString(input.notes, {max: 2000, allowEmpty: true}) || null,
    status: 'pending',
    requestedAt: admin.firestore.FieldValue.serverTimestamp(),
    source: normalizeString(input.source, {max: 40}) || context.source || 'client_app',
    serviceId: context.serviceId,
    serviceName,
    serviceSnapshot: context.serviceSnapshot || null,
    couponId: context.couponId || null,
    couponCode: context.couponCode || null,
    appliedCoupon,
    discountSnapshot: context.discountSnapshot || null,
    checkIn,
    pricing,
    originalSubtotal: pricing?.originalSubtotal ?? null,
    priceBeforeDiscount: pricing?.originalSubtotal ?? null,
    discountAmount: pricing?.discountAmount ?? null,
    finalTotal: pricing?.finalTotal ?? null,
    estimatedPrice: pricing?.originalSubtotal ?? null,
    finalPrice: pricing?.finalTotal ?? null,
    statusHistory: [{
      status: 'pending',
      changedAt: new Date().toISOString(),
      changedBy: context.clientUserId,
    }],
  });
}

function assertBookingStatusAllowed(status) {
  if (!BOOKING_STATUSES.has(status)) {
    throw createError(400, 'invalid-booking-status', 'Unsupported booking status', {status});
  }
}

function validateBusinessStatusTransition(currentStatus, nextStatus) {
  assertBookingStatusAllowed(nextStatus);
  const allowed = {
    pending: new Set(['confirmed', 'rejected', 'cancelled']),
    confirmed: new Set(['completed', 'cancelled']),
    rejected: new Set([]),
    completed: new Set([]),
    cancelled: new Set([]),
  };
  if (!allowed[currentStatus]?.has(nextStatus)) {
    throw createError(400, 'invalid-booking-transition', 'Booking status transition is not allowed', {
      currentStatus,
      nextStatus,
    });
  }
}

function buildStatusUpdate({booking, nextStatus, actorId, notes, cancellationReason}) {
  validateBusinessStatusTransition(booking.status, nextStatus);
  if (booking?.checkIn?.status === 'checked_in' && nextStatus !== 'completed') {
    throw createError(400, 'invalid-booking-transition', 'Checked-in bookings can only be completed', {
      currentStatus: booking.status,
      nextStatus,
      checkInStatus: booking.checkIn.status,
    });
  }
  const update = {
    status: nextStatus,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    statusHistory: [
      ...(Array.isArray(booking.statusHistory) ? booking.statusHistory : []),
      {
        status: nextStatus,
        changedAt: new Date().toISOString(),
        changedBy: actorId,
        notes: notes || null,
      },
    ],
  };

  if (notes) {
    update.businessNotes = notes;
  }
  if (nextStatus === 'confirmed') {
    update.confirmedAt = admin.firestore.FieldValue.serverTimestamp();
  }
  if (nextStatus === 'completed') {
    update.completedAt = admin.firestore.FieldValue.serverTimestamp();
  }
  if (nextStatus === 'cancelled') {
    update.cancelledAt = admin.firestore.FieldValue.serverTimestamp();
    update.cancellationReason = cancellationReason || notes || null;
  }
  if (['rejected', 'cancelled', 'completed'].includes(nextStatus) &&
      booking?.checkIn?.status === 'pending') {
    update.checkIn = {
      ...extractCheckIn(booking),
      status: 'invalidated',
      invalidatedAt: admin.firestore.FieldValue.serverTimestamp(),
      invalidatedReason: `booking_${nextStatus}`,
    };
  }
  return update;
}

function getCheckInEligibility(booking) {
  const checkIn = extractCheckIn(booking);
  if (!checkIn.token && checkIn.status !== 'checked_in') {
    return {
      eligible: false,
      code: 'booking-check-in-unavailable',
      message: 'This booking does not have an active check-in token',
    };
  }
  if (booking.status === 'cancelled') {
    return {
      eligible: false,
      code: 'booking-cancelled',
      message: 'Cancelled bookings cannot be checked in',
    };
  }
  if (booking.status === 'rejected') {
    return {
      eligible: false,
      code: 'booking-rejected',
      message: 'Rejected bookings cannot be checked in',
    };
  }
  if (booking.status === 'completed') {
    return {
      eligible: false,
      code: 'booking-completed',
      message: 'Completed bookings cannot be checked in again',
    };
  }
  if (booking.status !== 'confirmed') {
    return {
      eligible: false,
      code: 'booking-not-confirmed',
      message: 'Only confirmed bookings can be checked in',
    };
  }
  if (checkIn.status === 'checked_in') {
    return {
      eligible: false,
      code: 'booking-already-checked-in',
      message: 'This booking has already been checked in',
    };
  }
  if (checkIn.status === 'invalidated') {
    return {
      eligible: false,
      code: 'booking-check-in-invalidated',
      message: 'This booking check-in token is no longer valid',
    };
  }
  return {
    eligible: true,
    code: 'booking-check-in-eligible',
    message: 'Booking is ready for check-in',
  };
}

function assertCheckInToken(booking, token) {
  const normalizedToken = normalizeString(token, {max: 120});
  const checkIn = extractCheckIn(booking);
  if (!normalizedToken || !checkIn.token || checkIn.token !== normalizedToken) {
    throw createError(400, 'invalid-booking-check-in-token', 'The booking check-in token is invalid');
  }
  return checkIn;
}

function buildCheckInConfirmationUpdate({booking, actorId}) {
  const eligibility = getCheckInEligibility(booking);
  if (!eligibility.eligible) {
    throw createError(400, eligibility.code, eligibility.message);
  }
  return {
    checkIn: {
      ...extractCheckIn(booking),
      status: 'checked_in',
      checkedInAt: admin.firestore.FieldValue.serverTimestamp(),
      checkedInBy: actorId,
      invalidatedAt: null,
      invalidatedReason: null,
    },
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };
}

async function getBookingOrThrow(bookingId) {
  const snapshot = await collections.bookings().doc(bookingId).get();
  if (!snapshot.exists) {
    throw createError(404, 'booking-not-found', 'Booking not found', {bookingId});
  }
  return snapshot;
}

module.exports = {
  BOOKING_STATUSES,
  BOOKING_CHECK_IN_STATUSES,
  serializeBooking,
  buildIssuedCheckIn,
  buildBookingPricing,
  buildServiceSnapshot,
  buildAppliedCouponSnapshot,
  buildBookingPayload,
  buildStatusUpdate,
  extractCheckIn,
  getCheckInEligibility,
  assertCheckInToken,
  buildCheckInConfirmationUpdate,
  getBookingOrThrow,
};
