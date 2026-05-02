const {admin, collections} = require('../firebase');
const {createError} = require('../utils/httpError');
const {normalizeBoolean, normalizeString, requireString, pickDefinedEntries} = require('../utils/helpers');

const CONNECTION_STATUSES = new Set(['pending', 'accepted', 'rejected', 'blocked']);
const CONNECTION_TYPES = new Set(['supplier', 'partner', 'venue', 'service_provider', 'other', 'partnership', 'collaboration', 'referral', 'service', 'wholesale']);

function serializeConnection(doc) {
  const data = doc.data ? doc.data() : doc;
  return {
    id: doc.id || data.id,
    requesterBusinessId: data.requesterBusinessId || data.sourceBusinessId,
    receiverBusinessId: data.receiverBusinessId || data.targetBusinessId,
    sourceBusinessId: data.sourceBusinessId,
    targetBusinessId: data.targetBusinessId,
    sourceBusinessTitle: data.sourceBusinessTitle || null,
    targetBusinessTitle: data.targetBusinessTitle || null,
    sourceBusinessImage: data.sourceBusinessImage || null,
    targetBusinessImage: data.targetBusinessImage || null,
    sourceBusinessOwnerId: data.sourceBusinessOwnerId || null,
    targetBusinessOwnerId: data.targetBusinessOwnerId || null,
    relationshipType: data.relationshipType || data.connectionType || 'partner',
    connectionType: data.connectionType || data.relationshipType || 'partner',
    status: data.status || 'pending',
    initiatedBy: data.initiatedBy || null,
    notes: data.notes || data.message || null,
    message: data.message || data.notes || null,
    crossPromoEnabled: data.crossPromoEnabled === true,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
    respondedAt: data.respondedAt || null,
  };
}

function buildConnectionPayload(input, context = {}) {
  const payload = pickDefinedEntries({
    sourceBusinessId: context.sourceBusinessId,
    targetBusinessId: context.targetBusinessId,
    sourceBusinessTitle: context.sourceBusinessTitle,
    targetBusinessTitle: context.targetBusinessTitle,
    sourceBusinessImage: context.sourceBusinessImage,
    targetBusinessImage: context.targetBusinessImage,
    sourceBusinessOwnerId: context.sourceBusinessOwnerId,
    targetBusinessOwnerId: context.targetBusinessOwnerId,
    requesterBusinessId: context.sourceBusinessId,
    receiverBusinessId: context.targetBusinessId,
    relationshipType: input.relationshipType !== undefined || input.connectionType !== undefined
      ? requireString(input.relationshipType ?? input.connectionType, 'relationshipType', {max: 80})
      : undefined,
    connectionType: input.connectionType !== undefined || input.relationshipType !== undefined
      ? requireString(input.connectionType ?? input.relationshipType, 'connectionType', {max: 80})
      : undefined,
    status: input.status !== undefined ? requireString(input.status, 'status', {max: 40}) : undefined,
    initiatedBy: context.initiatedBy,
    notes: input.notes !== undefined || input.message !== undefined
      ? normalizeString(input.notes ?? input.message, {max: 2000, allowEmpty: true}) || ''
      : undefined,
    message: input.message !== undefined || input.notes !== undefined
      ? normalizeString(input.message ?? input.notes, {max: 2000, allowEmpty: true}) || ''
      : undefined,
    crossPromoEnabled: input.crossPromoEnabled !== undefined ? normalizeBoolean(input.crossPromoEnabled, false) : undefined,
  });
  if (payload.status && !CONNECTION_STATUSES.has(payload.status)) {
    throw createError(400, 'invalid-connection-status', 'Unsupported connection status', {status: payload.status});
  }
  if (payload.connectionType && !CONNECTION_TYPES.has(payload.connectionType)) {
    payload.connectionType = 'other';
  }
  if (payload.relationshipType && !CONNECTION_TYPES.has(payload.relationshipType)) {
    payload.relationshipType = payload.connectionType || 'other';
  }
  return payload;
}

async function getConnectionOrThrow(connectionId) {
  const snapshot = await collections.businessConnections().doc(connectionId).get();
  if (!snapshot.exists) {
    throw createError(404, 'connection-not-found', 'Business connection not found', {connectionId});
  }
  return snapshot;
}

module.exports = {
  CONNECTION_STATUSES,
  serializeConnection,
  buildConnectionPayload,
  getConnectionOrThrow,
};
