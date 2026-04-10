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

function serializeBooking(doc) {
  const data = doc.data ? doc.data() : doc;
  return {
    id: doc.id || data.id,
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
    slotId: data.slotId || null,
    partySize: data.partySize || 1,
    notes: data.notes || null,
    status: data.status || 'pending',
    source: data.source || 'client_app',
    couponId: data.couponId || null,
    couponCode: data.couponCode || null,
    discountSnapshot: data.discountSnapshot || null,
    cancellationReason: data.cancellationReason || null,
    cancelledBy: data.cancelledBy || null,
    confirmedAt: data.confirmedAt || null,
    completedAt: data.completedAt || null,
    cancelledAt: data.cancelledAt || null,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
    statusHistory: Array.isArray(data.statusHistory) ? data.statusHistory : [],
    serviceName: data.serviceName || 'Reservation',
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
    currency: data.discountSnapshot?.currency || 'CNY',
  };
}

function buildBookingPayload(input, context) {
  const bookingDate = normalizeIsoDate(input.bookingDate, 'bookingDate');
  const bookingTime = normalizeTime(input.bookingTime, 'bookingTime');
  const partySize = normalizeNumber(input.partySize, {min: 1, max: 50, integer: true}) || 1;

  return pickDefinedEntries({
    clientUserId: context.clientUserId,
    clientName: context.clientName,
    clientEmail: context.clientEmail,
    clientPhone: context.clientPhone,
    clientImage: context.clientImage,
    businessId: context.businessId,
    businessOwnerId: context.businessOwnerId,
    businessName: context.businessName,
    businessImage: context.businessImage,
    bookingDate,
    bookingTime,
    slotId: input.slotId ? normalizeString(input.slotId, {max: 120}) : null,
    partySize,
    notes: normalizeString(input.notes, {max: 2000, allowEmpty: true}) || null,
    status: 'pending',
    source: normalizeString(input.source, {max: 40}) || context.source || 'client_app',
    couponId: context.couponId || null,
    couponCode: context.couponCode || null,
    discountSnapshot: context.discountSnapshot || null,
    serviceName: 'Reservation',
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
  return update;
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
  serializeBooking,
  buildBookingPayload,
  assertBookingStatusAllowed,
  validateBusinessStatusTransition,
  buildStatusUpdate,
  getBookingOrThrow,
};
