function buildFavoriteId(userId, businessId) {
  return `${userId}_${businessId}`;
}

function serializeFavorite(doc) {
  const data = doc.data ? doc.data() : doc;
  return {
    id: doc.id || data.id,
    userId: data.userId,
    businessId: data.businessId,
    createdAt: data.createdAt || null,
  };
}

module.exports = {
  buildFavoriteId,
  serializeFavorite,
};
