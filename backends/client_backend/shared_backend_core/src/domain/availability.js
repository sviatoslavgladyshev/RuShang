const {admin, collections} = require('../firebase');
const {createError} = require('../utils/httpError');
const {
  normalizeBoolean,
  normalizeIsoDate,
  normalizeNumber,
  normalizeTime,
  pickDefinedEntries,
  timeToMinutes,
  weekdayFromDate,
} = require('../utils/helpers');

const DEFAULT_WEEK_SCHEDULE = [1, 2, 3, 4, 5, 6, 7].map((weekday) => ({
  weekday,
  isOpen: false,
  openTime: null,
  closeTime: null,
  breakStart: null,
  breakEnd: null,
}));

function serializeSchedule(doc) {
  const data = doc.data ? doc.data() : doc;
  return {
    id: doc.id || data.id,
    businessId: data.businessId,
    weekday: data.weekday,
    isOpen: data.isOpen === true,
    openTime: data.openTime || null,
    closeTime: data.closeTime || null,
    breakStart: data.breakStart || null,
    breakEnd: data.breakEnd || null,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
  };
}

function validateScheduleEntry(input) {
  const weekday = normalizeNumber(input.weekday, {min: 1, max: 7, integer: true});
  const isOpen = normalizeBoolean(input.isOpen, false);
  const openTime = isOpen ? normalizeTime(input.openTime, 'openTime') : null;
  const closeTime = isOpen ? normalizeTime(input.closeTime, 'closeTime') : null;
  const breakStart = input.breakStart ? normalizeTime(input.breakStart, 'breakStart') : null;
  const breakEnd = input.breakEnd ? normalizeTime(input.breakEnd, 'breakEnd') : null;

  if (isOpen) {
    if (timeToMinutes(openTime) >= timeToMinutes(closeTime)) {
      throw createError(400, 'invalid-schedule-window', 'openTime must be earlier than closeTime', {weekday});
    }
    if ((breakStart && !breakEnd) || (!breakStart && breakEnd)) {
      throw createError(400, 'invalid-break-window', 'breakStart and breakEnd must both be set when using a break window', {weekday});
    }
    if (breakStart && breakEnd) {
      const openMinutes = timeToMinutes(openTime);
      const closeMinutes = timeToMinutes(closeTime);
      const breakStartMinutes = timeToMinutes(breakStart);
      const breakEndMinutes = timeToMinutes(breakEnd);
      if (breakStartMinutes >= breakEndMinutes) {
        throw createError(400, 'invalid-break-window', 'breakStart must be earlier than breakEnd', {weekday});
      }
      if (breakStartMinutes <= openMinutes || breakEndMinutes >= closeMinutes) {
        throw createError(400, 'invalid-break-window', 'Break window must be fully inside the open window', {weekday});
      }
    }
  }

  return pickDefinedEntries({
    weekday,
    isOpen,
    openTime,
    closeTime,
    breakStart,
    breakEnd,
  });
}

async function getSchedulesForBusiness(businessId) {
  const snapshot = await collections.availabilitySchedules()
      .where('businessId', '==', businessId)
      .get();
  const items = snapshot.docs.map(serializeSchedule);
  const merged = new Map(DEFAULT_WEEK_SCHEDULE.map((item) => [item.weekday, item]));
  items.forEach((item) => merged.set(item.weekday, item));
  return Array.from(merged.values()).sort((a, b) => a.weekday - b.weekday);
}

async function setSchedulesForBusiness(businessId, schedules) {
  if (!Array.isArray(schedules) || schedules.length === 0) {
    throw createError(400, 'missing-schedules', 'At least one schedule entry is required');
  }

  const batch = admin.firestore().batch();
  schedules.map(validateScheduleEntry).forEach((entry) => {
    const ref = collections.availabilitySchedules().doc(`${businessId}_${entry.weekday}`);
    batch.set(ref, {
      businessId,
      ...entry,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
  });
  await batch.commit();
  return getSchedulesForBusiness(businessId);
}

function isScheduleOpenAt(schedule, bookingTime) {
  if (!schedule || schedule.isOpen !== true) return false;
  const target = timeToMinutes(bookingTime);
  const open = timeToMinutes(schedule.openTime);
  const close = timeToMinutes(schedule.closeTime);
  if (target < open || target >= close) return false;
  if (schedule.breakStart && schedule.breakEnd) {
    const breakStart = timeToMinutes(schedule.breakStart);
    const breakEnd = timeToMinutes(schedule.breakEnd);
    if (target >= breakStart && target < breakEnd) return false;
  }
  return true;
}

async function validateBookingAgainstAvailability({businessId, bookingDate, bookingTime}) {
  const normalizedDate = normalizeIsoDate(bookingDate, 'bookingDate');
  const normalizedTime = normalizeTime(bookingTime, 'bookingTime');
  const weekday = weekdayFromDate(normalizedDate);
  const schedules = await getSchedulesForBusiness(businessId);
  const schedule = schedules.find((item) => item.weekday === weekday);

  if (!schedule || !isScheduleOpenAt(schedule, normalizedTime)) {
    throw createError(400, 'booking-time-unavailable', 'The selected booking time is outside the business availability window', {
      bookingDate: normalizedDate,
      bookingTime: normalizedTime,
      weekday,
    });
  }

  return {
    bookingDate: normalizedDate,
    bookingTime: normalizedTime,
    weekday,
    schedule,
  };
}

module.exports = {
  serializeSchedule,
  validateScheduleEntry,
  getSchedulesForBusiness,
  setSchedulesForBusiness,
  validateBookingAgainstAvailability,
};
