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
  dayOfWeek: weekday % 7,
  isOpen: false,
  openTime: null,
  closeTime: null,
  breaks: [],
  timezone: 'Asia/Shanghai',
}));

function serializeSchedule(doc) {
  const data = doc.data ? doc.data() : doc;
  const weekday = data.weekday ?? (data.dayOfWeek === 0 ? 7 : data.dayOfWeek);
  const breaks = Array.isArray(data.breaks)
    ? data.breaks
        .map((item) => ({
          startTime: item.startTime || item.breakStart || null,
          endTime: item.endTime || item.breakEnd || null,
        }))
        .filter((item) => item.startTime && item.endTime)
    : (data.breakStart && data.breakEnd
      ? [{startTime: data.breakStart, endTime: data.breakEnd}]
      : []);
  return {
    id: doc.id || data.id,
    businessId: data.businessId,
    weekday,
    dayOfWeek: data.dayOfWeek ?? (weekday % 7),
    isOpen: data.isOpen === true,
    openTime: data.openTime || null,
    closeTime: data.closeTime || null,
    breaks,
    breakStart: breaks[0]?.startTime || null,
    breakEnd: breaks[0]?.endTime || null,
    timezone: data.timezone || 'Asia/Shanghai',
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
  };
}

function validateScheduleEntry(input) {
  const weekday = input.weekday !== undefined
    ? normalizeNumber(input.weekday, {min: 1, max: 7, integer: true})
    : ((normalizeNumber(input.dayOfWeek, {min: 0, max: 6, integer: true}) || 0) || 7);
  const dayOfWeek = input.dayOfWeek !== undefined
    ? normalizeNumber(input.dayOfWeek, {min: 0, max: 6, integer: true})
    : weekday % 7;
  const isOpen = normalizeBoolean(input.isOpen, false);
  const openTime = isOpen ? normalizeTime(input.openTime, 'openTime') : null;
  const closeTime = isOpen ? normalizeTime(input.closeTime, 'closeTime') : null;
  const rawBreaks = Array.isArray(input.breaks)
    ? input.breaks
    : (input.breakStart || input.breakEnd
      ? [{startTime: input.breakStart, endTime: input.breakEnd}]
      : []);
  const breaks = isOpen
    ? rawBreaks.map((item, index) => ({
      startTime: normalizeTime(item.startTime || item.breakStart, `breaks[${index}].startTime`),
      endTime: normalizeTime(item.endTime || item.breakEnd, `breaks[${index}].endTime`),
    }))
    : [];

  if (isOpen) {
    if (timeToMinutes(openTime) >= timeToMinutes(closeTime)) {
      throw createError(400, 'invalid-schedule-window', 'openTime must be earlier than closeTime', {weekday});
    }
    for (const item of breaks) {
      const openMinutes = timeToMinutes(openTime);
      const closeMinutes = timeToMinutes(closeTime);
      const breakStartMinutes = timeToMinutes(item.startTime);
      const breakEndMinutes = timeToMinutes(item.endTime);
      if (breakStartMinutes >= breakEndMinutes) {
        throw createError(400, 'invalid-break-window', 'breakStart must be earlier than breakEnd', {weekday});
      }
      if (breakStartMinutes < openMinutes || breakEndMinutes > closeMinutes) {
        throw createError(400, 'invalid-break-window', 'Break window must be fully inside the open window', {weekday});
      }
    }
  }

  return pickDefinedEntries({
    weekday,
    dayOfWeek,
    isOpen,
    openTime,
    closeTime,
    breaks,
    breakStart: breaks[0]?.startTime || null,
    breakEnd: breaks[0]?.endTime || null,
    timezone: input.timezone || 'Asia/Shanghai',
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
    const payload = {
      businessId,
      ...entry,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    batch.set(ref, payload, {merge: true});
    batch.set(collections.businesses().doc(businessId).collection('businessHours').doc(String(entry.dayOfWeek)), payload, {merge: true});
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
  for (const item of schedule.breaks || []) {
    const breakStart = timeToMinutes(item.startTime);
    const breakEnd = timeToMinutes(item.endTime);
    if (target >= breakStart && target < breakEnd) return false;
  }
  return true;
}

function minutesToTime(value) {
  const hours = Math.floor(value / 60).toString().padStart(2, '0');
  const minutes = (value % 60).toString().padStart(2, '0');
  return `${hours}:${minutes}`;
}

function hasBreakOverlap(schedule, startMinutes, endMinutes) {
  return (schedule.breaks || []).some((item) => {
    const breakStart = timeToMinutes(item.startTime);
    const breakEnd = timeToMinutes(item.endTime);
    return startMinutes < breakEnd && endMinutes > breakStart;
  });
}

function isScheduleOpenForWindow(schedule, bookingTime, durationMinutes) {
  if (!schedule || schedule.isOpen !== true) return false;
  const start = timeToMinutes(bookingTime);
  const end = start + durationMinutes;
  const open = timeToMinutes(schedule.openTime);
  const close = timeToMinutes(schedule.closeTime);
  if (start < open || end > close) return false;
  return !hasBreakOverlap(schedule, start, end);
}

function buildSlotDateTime(bookingDate, time) {
  return new Date(`${bookingDate}T${time}:00.000Z`).toISOString();
}

function bookingWindowFromBooking(booking) {
  if (booking.startTime && booking.endTime) {
    return {
      start: new Date(booking.startTime).getTime(),
      end: new Date(booking.endTime).getTime(),
    };
  }
  if (booking.bookingDate && booking.bookingTime) {
    const start = new Date(`${booking.bookingDate}T${booking.bookingTime}:00.000Z`).getTime();
    const duration = Number(booking.durationMinutes ?? booking.serviceSnapshot?.durationMinutes ?? 60);
    return {start, end: start + duration * 60 * 1000};
  }
  return {start: 0, end: 0};
}

function windowsOverlap(aStart, aEnd, bStart, bEnd) {
  return aStart < bEnd && aEnd > bStart;
}

async function getActiveBookingsForDate({businessId, serviceId, bookingDate, transaction = null}) {
  let query = collections.bookings()
      .where('businessId', '==', businessId)
      .where('serviceId', '==', serviceId)
      .where('bookingDate', '==', bookingDate);
  const snapshot = transaction ? await transaction.get(query) : await query.get();
  return snapshot.docs
      .map((doc) => ({id: doc.id, ...doc.data()}))
      .filter((booking) => ['pending', 'confirmed'].includes(booking.status));
}

function countOverlappingBookings(bookings, startIso, endIso) {
  const start = new Date(startIso).getTime();
  const end = new Date(endIso).getTime();
  return bookings.filter((booking) => {
    const window = bookingWindowFromBooking(booking);
    return windowsOverlap(start, end, window.start, window.end);
  }).length;
}

async function generateAvailableSlots({
  businessId,
  service,
  bookingDate,
  intervalMinutes = 15,
  transaction = null,
}) {
  const normalizedDate = normalizeIsoDate(bookingDate, 'bookingDate');
  const durationMinutes = Number(service.durationMinutes || 60);
  const capacity = Number(service.maxBookingsPerSlot || 1);
  const weekday = weekdayFromDate(normalizedDate);
  const schedules = await getSchedulesForBusiness(businessId);
  const schedule = schedules.find((item) => item.weekday === weekday);
  if (!schedule || schedule.isOpen !== true) return [];

  const existingBookings = await getActiveBookingsForDate({
    businessId,
    serviceId: service.id,
    bookingDate: normalizedDate,
    transaction,
  });
  const open = timeToMinutes(schedule.openTime);
  const close = timeToMinutes(schedule.closeTime);
  const step = Math.max(5, Number(intervalMinutes || 15));
  const slots = [];

  for (let cursor = open; cursor + durationMinutes <= close; cursor += step) {
    const time = minutesToTime(cursor);
    if (!isScheduleOpenForWindow(schedule, time, durationMinutes)) continue;
    const startTime = buildSlotDateTime(normalizedDate, time);
    const endTime = buildSlotDateTime(normalizedDate, minutesToTime(cursor + durationMinutes));
    const overlappingBookings = countOverlappingBookings(existingBookings, startTime, endTime);
    if (overlappingBookings >= capacity) continue;
    slots.push({
      bookingDate: normalizedDate,
      bookingTime: time,
      startTime,
      endTime,
      timezone: schedule.timezone || 'Asia/Shanghai',
      remainingCapacity: capacity - overlappingBookings,
    });
  }

  return slots;
}

async function validateBookingAgainstAvailability({businessId, bookingDate, bookingTime, service, transaction = null}) {
  const normalizedDate = normalizeIsoDate(bookingDate, 'bookingDate');
  const normalizedTime = normalizeTime(bookingTime, 'bookingTime');
  const durationMinutes = Number(service?.durationMinutes || 60);
  const capacity = Number(service?.maxBookingsPerSlot || 1);
  const weekday = weekdayFromDate(normalizedDate);
  const schedules = await getSchedulesForBusiness(businessId);
  const schedule = schedules.find((item) => item.weekday === weekday);

  if (!schedule || !isScheduleOpenForWindow(schedule, normalizedTime, durationMinutes)) {
    throw createError(400, 'booking-time-unavailable', 'The selected booking time is outside the business availability window', {
      bookingDate: normalizedDate,
      bookingTime: normalizedTime,
      weekday,
    });
  }

  const startMinutes = timeToMinutes(normalizedTime);
  const startTime = buildSlotDateTime(normalizedDate, normalizedTime);
  const endTime = buildSlotDateTime(normalizedDate, minutesToTime(startMinutes + durationMinutes));
  if (service) {
    const existingBookings = await getActiveBookingsForDate({
      businessId,
      serviceId: service.id,
      bookingDate: normalizedDate,
      transaction,
    });
    const overlappingBookings = countOverlappingBookings(existingBookings, startTime, endTime);
    if (overlappingBookings >= capacity) {
      throw createError(409, 'booking-slot-full', 'The selected booking slot is no longer available', {
        bookingDate: normalizedDate,
        bookingTime: normalizedTime,
        capacity,
      });
    }
  }

  return {
    bookingDate: normalizedDate,
    bookingTime: normalizedTime,
    startTime,
    endTime,
    timezone: schedule.timezone || 'Asia/Shanghai',
    durationMinutes,
    weekday,
    schedule,
  };
}

module.exports = {
  serializeSchedule,
  validateScheduleEntry,
  getSchedulesForBusiness,
  setSchedulesForBusiness,
  generateAvailableSlots,
  validateBookingAgainstAvailability,
};
