const {createError} = require('./httpError');

function normalizeString(value, {max = 5000, allowEmpty = false} = {}) {
  if (value === undefined || value === null) return null;
  if (typeof value !== 'string') {
    throw createError(400, 'invalid-string', 'Expected a string value');
  }
  const trimmed = value.trim();
  if (!allowEmpty && trimmed.length === 0) return null;
  return trimmed.slice(0, max);
}

function requireString(value, field, options) {
  const normalized = normalizeString(value, options);
  if (!normalized) {
    throw createError(400, 'missing-field', `${field} is required`, {field});
  }
  return normalized;
}

function normalizeBoolean(value, fallback = false) {
  if (value === undefined || value === null) return fallback;
  if (typeof value === 'boolean') return value;
  if (typeof value === 'string') {
    if (value === 'true') return true;
    if (value === 'false') return false;
  }
  throw createError(400, 'invalid-boolean', 'Expected a boolean value');
}

function normalizeNumber(value, {min, max, integer = false} = {}) {
  if (value === undefined || value === null || value === '') return null;
  const parsed = Number(value);
  if (Number.isNaN(parsed)) {
    throw createError(400, 'invalid-number', 'Expected a numeric value');
  }
  if (integer && !Number.isInteger(parsed)) {
    throw createError(400, 'invalid-integer', 'Expected an integer value');
  }
  if (min !== undefined && parsed < min) {
    throw createError(400, 'number-too-small', `Value must be >= ${min}`);
  }
  if (max !== undefined && parsed > max) {
    throw createError(400, 'number-too-large', `Value must be <= ${max}`);
  }
  return parsed;
}

function normalizeStringArray(value, {maxItems = 50, itemMax = 120} = {}) {
  if (value === undefined || value === null) return [];
  if (!Array.isArray(value)) {
    throw createError(400, 'invalid-array', 'Expected an array value');
  }
  return value
      .map((item) => normalizeString(item, {max: itemMax}))
      .filter(Boolean)
      .slice(0, maxItems);
}

function normalizeObject(value, fallback = {}) {
  if (value === undefined || value === null) return fallback;
  if (typeof value !== 'object' || Array.isArray(value)) {
    throw createError(400, 'invalid-object', 'Expected an object value');
  }
  return value;
}

function normalizeIsoDate(value, field) {
  const normalized = requireString(value, field);
  const parsed = new Date(normalized);
  if (Number.isNaN(parsed.getTime())) {
    throw createError(400, 'invalid-date', `${field} must be a valid ISO date`, {field});
  }
  return parsed.toISOString().slice(0, 10);
}

function normalizeTime(value, field) {
  const normalized = requireString(value, field, {max: 5});
  if (!/^([01]\d|2[0-3]):([0-5]\d)$/.test(normalized)) {
    throw createError(400, 'invalid-time', `${field} must use HH:mm format`, {field});
  }
  return normalized;
}

function timeToMinutes(value) {
  const [hours, minutes] = value.split(':').map(Number);
  return hours * 60 + minutes;
}

function weekdayFromDate(value) {
  const date = new Date(`${value}T00:00:00.000Z`);
  if (Number.isNaN(date.getTime())) {
    throw createError(400, 'invalid-date', 'bookingDate must be a valid ISO date');
  }
  const weekday = date.getUTCDay();
  return weekday === 0 ? 7 : weekday;
}

function pickDefinedEntries(input) {
  return Object.fromEntries(
      Object.entries(input).filter(([, value]) => value !== undefined),
  );
}

module.exports = {
  normalizeString,
  requireString,
  normalizeBoolean,
  normalizeNumber,
  normalizeStringArray,
  normalizeObject,
  normalizeIsoDate,
  normalizeTime,
  timeToMinutes,
  weekdayFromDate,
  pickDefinedEntries,
};
