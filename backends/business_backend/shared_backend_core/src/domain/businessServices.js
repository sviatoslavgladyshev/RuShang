const {admin, collections} = require('../firebase');
const {createError} = require('../utils/httpError');
const {
  normalizeBoolean,
  normalizeNumber,
  normalizeString,
  pickDefinedEntries,
  requireString,
} = require('../utils/helpers');

const DEFAULT_SERVICE_CURRENCY = 'CNY';
const SERVICE_PRICING_MODELS = new Set(['per_booking', 'per_person']);

function roundCurrency(value) {
  return Math.round((Number(value) + Number.EPSILON) * 100) / 100;
}

function serializeBusinessService(doc) {
  const data = doc.data ? doc.data() : doc;
  return {
    id: doc.id || data.id,
    businessId: data.businessId || null,
    ownerId: data.ownerId || null,
    name: data.name || '',
    description: data.description || null,
    durationMinutes: Number(data.durationMinutes ?? 60),
    price: roundCurrency(data.price ?? 0),
    currency: data.currency || DEFAULT_SERVICE_CURRENCY,
    pricingModel: data.pricingModel || 'per_booking',
    isActive: data.isActive !== false,
    requiresApproval: data.requiresApproval !== false,
    maxBookingsPerSlot: Number(data.maxBookingsPerSlot ?? 1),
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
  };
}

function normalizePricingModel(value, {allowUndefined = false} = {}) {
  if (value === undefined) {
    return allowUndefined ? undefined : 'per_booking';
  }
  const normalized = normalizeString(value, {max: 40});
  if (!normalized) {
    return allowUndefined ? undefined : 'per_booking';
  }
  if (!SERVICE_PRICING_MODELS.has(normalized)) {
    throw createError(400, 'invalid-pricing-model', 'Unsupported service pricing model', {
      pricingModel: normalized,
    });
  }
  return normalized;
}

function buildBusinessServicePayload(input, {businessId, ownerId, allowPartial = false} = {}) {
  const name = input.name !== undefined ? normalizeString(input.name, {max: 160}) : undefined;
  const price = input.price !== undefined ? normalizeNumber(input.price, {min: 0}) : undefined;
  const pricingModel = normalizePricingModel(input.pricingModel, {allowUndefined: allowPartial});

  if (!allowPartial) {
    if (!name) {
      throw createError(400, 'missing-field', 'name is required', {field: 'name'});
    }
    if (price === undefined || price === null) {
      throw createError(400, 'missing-field', 'price is required', {field: 'price'});
    }
  }

  return pickDefinedEntries({
    businessId,
    ownerId,
    name,
    description: input.description !== undefined ? normalizeString(input.description, {
      max: 2000,
      allowEmpty: true,
    }) || '' : undefined,
    durationMinutes: input.durationMinutes !== undefined
      ? normalizeNumber(input.durationMinutes, {min: 5, max: 1440, integer: true})
      : (allowPartial ? undefined : 60),
    price: price === undefined ? undefined : roundCurrency(price),
    currency: input.currency !== undefined
      ? requireString(input.currency, 'currency', {max: 8})
      : (allowPartial ? undefined : DEFAULT_SERVICE_CURRENCY),
    pricingModel,
    isActive: input.isActive !== undefined ? normalizeBoolean(input.isActive, true) : undefined,
    requiresApproval: input.requiresApproval !== undefined
      ? normalizeBoolean(input.requiresApproval, true)
      : (allowPartial ? undefined : true),
    maxBookingsPerSlot: input.maxBookingsPerSlot !== undefined
      ? normalizeNumber(input.maxBookingsPerSlot, {min: 1, max: 100, integer: true})
      : (allowPartial ? undefined : 1),
  });
}

async function getBusinessServiceOrThrow(serviceId) {
  const snapshot = await collections.businessServices().doc(serviceId).get();
  if (!snapshot.exists) {
    throw createError(404, 'service-not-found', 'Business service not found', {serviceId});
  }
  return snapshot;
}

async function listBusinessServices(businessId, {activeOnly = false} = {}) {
  const snapshot = await collections.businessServices()
      .where('businessId', '==', businessId)
      .get();
  let items = snapshot.docs.map(serializeBusinessService);
  if (activeOnly) {
    items = items.filter((item) => item.isActive);
  }
  return items.sort((a, b) => {
    if (a.isActive !== b.isActive) {
      return a.isActive ? -1 : 1;
    }
    return a.name.localeCompare(b.name);
  });
}

async function assertServiceBelongsToBusiness(serviceId, businessId, {allowInactive = false} = {}) {
  const normalizedServiceId = requireString(serviceId, 'serviceId', {max: 120});
  const snapshot = await getBusinessServiceOrThrow(normalizedServiceId);
  const service = serializeBusinessService(snapshot);
  if (service.businessId !== businessId) {
    throw createError(400, 'service-business-mismatch', 'The selected service does not belong to this business', {
      serviceId: normalizedServiceId,
      businessId,
    });
  }
  if (!allowInactive && service.isActive === false) {
    throw createError(400, 'service-inactive', 'The selected service is not active', {serviceId: normalizedServiceId});
  }
  return {snapshot, service};
}

async function assertBusinessServiceIds(businessId, serviceIds) {
  if (!Array.isArray(serviceIds) || serviceIds.length === 0) {
    return [];
  }
  const uniqueIds = Array.from(new Set(serviceIds.filter(Boolean)));
  const services = await Promise.all(
      uniqueIds.map(async (serviceId) => {
        const {service} = await assertServiceBelongsToBusiness(serviceId, businessId, {allowInactive: true});
        return service;
      }),
  );
  return services;
}

async function createBusinessService(input, context) {
  const payload = buildBusinessServicePayload(input, context);
  const ref = collections.businessServices().doc();
  const docPayload = {
    ...payload,
    isActive: payload.isActive !== false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  const batch = admin.firestore().batch();
  batch.set(ref, docPayload);
  batch.set(collections.businesses().doc(payload.businessId).collection('services').doc(ref.id), docPayload);
  await batch.commit();
  const created = await ref.get();
  return serializeBusinessService(created);
}

async function updateBusinessService(serviceId, patch) {
  const ref = collections.businessServices().doc(serviceId);
  await ref.set({
    ...patch,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
  const updated = await ref.get();
  const service = serializeBusinessService(updated);
  await collections.businesses().doc(service.businessId).collection('services').doc(serviceId).set({
    ...updated.data(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
  return serializeBusinessService(updated);
}

module.exports = {
  DEFAULT_SERVICE_CURRENCY,
  SERVICE_PRICING_MODELS,
  serializeBusinessService,
  buildBusinessServicePayload,
  getBusinessServiceOrThrow,
  listBusinessServices,
  assertServiceBelongsToBusiness,
  assertBusinessServiceIds,
  createBusinessService,
  updateBusinessService,
};
