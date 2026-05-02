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

function serializeBusiness(doc) {
  const data = doc.data ? doc.data() : doc;
  const id = doc.id || data.id;
  const title = data.title || data.name || '';
  const photos = Array.isArray(data.photos) ? data.photos : (data.image ? [data.image] : []);
  const socialLinks = normalizeObject(data.socialLinks, {});

  return {
    id,
    ownerId: data.ownerId || null,
    title,
    name: title,
    category: data.category || '',
    subcategories: Array.isArray(data.subcategories) ? data.subcategories : (data.subcategory ? [data.subcategory] : []),
    subcategory: data.subcategory || null,
    cuisine: data.cuisine || null,
    description: data.description || '',
    phone: data.phone || null,
    email: data.email || null,
    website: data.website || null,
    socialLinks: {
      telegram: data.telegram || socialLinks.telegram || null,
      wechat: data.wechat || socialLinks.wechat || null,
      whatsapp: data.whatsapp || socialLinks.whatsapp || null,
      instagram: data.instagram || socialLinks.instagram || null,
      facebook: socialLinks.facebook || null,
      xiaohongshu: socialLinks.xiaohongshu || null,
    },
    address: data.address || null,
    city: data.city || null,
    geo: data.geo || (data.latitude !== undefined && data.longitude !== undefined ? {
      latitude: data.latitude,
      longitude: data.longitude,
    } : null),
    latitude: data.latitude ?? null,
    longitude: data.longitude ?? null,
    openingHours: data.openingHours || {},
    priceRange: data.priceRange || null,
    photos,
    images: Array.isArray(data.images) ? data.images : photos,
    image: data.image || photos[0] || '',
    amenities: Array.isArray(data.amenities) ? data.amenities : [],
    tags: Array.isArray(data.tags) ? data.tags : [],
    ratingAverage: data.ratingAverage ?? data.rating ?? 0,
    ratingCount: data.ratingCount ?? data.reviewCount ?? 0,
    rating: data.ratingAverage ?? data.rating ?? 0,
    reviewCount: data.ratingCount ?? data.reviewCount ?? 0,
    status: data.status || 'active',
    isVerified: data.isVerified === true,
    isActive: data.isActive !== false && data.status !== 'inactive' && data.status !== 'suspended',
    isVisible: data.isVisible !== false,
    createdAt: data.createdAt || null,
    updatedAt: data.updatedAt || null,
    isPopular: data.isPopular === true,
    isFeatured: data.isFeatured === true,
    isRecommended: data.isRecommended === true,
    targetAudience: data.targetAudience || null,
  };
}

function buildBusinessPatch(input) {
  const socialLinks = normalizeObject(input.socialLinks, {});
  const photos = normalizeStringArray(input.photos ?? input.companyPhotos, {maxItems: 12, itemMax: 1000});

  const patch = pickDefinedEntries({
    title: input.title !== undefined || input.name !== undefined ? requireString(input.title ?? input.name, 'title', {max: 160}) : undefined,
    category: input.category !== undefined ? requireString(input.category, 'category', {max: 80}) : undefined,
    subcategory: input.subcategory !== undefined ? normalizeString(input.subcategory, {max: 120}) : undefined,
    subcategories: input.subcategories !== undefined ? normalizeStringArray(input.subcategories, {maxItems: 20}) : undefined,
    cuisine: input.cuisine !== undefined ? normalizeString(input.cuisine, {max: 120}) : undefined,
    description: input.description !== undefined ? normalizeString(input.description, {max: 3000, allowEmpty: true}) || '' : undefined,
    phone: input.phone !== undefined ? normalizeString(input.phone, {max: 40}) : undefined,
    email: input.email !== undefined ? normalizeString(input.email, {max: 160}) : undefined,
    website: input.website !== undefined ? normalizeString(input.website, {max: 500}) : undefined,
    address: input.address !== undefined ? normalizeString(input.address, {max: 500}) : undefined,
    city: input.city !== undefined ? normalizeString(input.city, {max: 120}) : undefined,
    latitude: input.latitude !== undefined ? normalizeNumber(input.latitude, {min: -90, max: 90}) : undefined,
    longitude: input.longitude !== undefined ? normalizeNumber(input.longitude, {min: -180, max: 180}) : undefined,
    priceRange: input.priceRange !== undefined ? normalizeString(input.priceRange, {max: 32}) : undefined,
    photos: input.photos !== undefined || input.companyPhotos !== undefined ? photos : undefined,
    images: input.images !== undefined ? normalizeStringArray(input.images, {maxItems: 12, itemMax: 1000}) : undefined,
    image: input.image !== undefined ? normalizeString(input.image, {max: 1000}) : undefined,
    amenities: input.amenities !== undefined ? normalizeStringArray(input.amenities, {maxItems: 30}) : undefined,
    tags: input.tags !== undefined ? normalizeStringArray(input.tags, {maxItems: 30}) : undefined,
    status: input.status !== undefined ? normalizeString(input.status, {max: 40}) : undefined,
    isActive: input.isActive !== undefined ? normalizeBoolean(input.isActive, true) : undefined,
    isVerified: input.isVerified !== undefined ? normalizeBoolean(input.isVerified) : undefined,
    isVisible: input.isVisible !== undefined ? normalizeBoolean(input.isVisible, true) : undefined,
    targetAudience: input.targetAudience !== undefined ? normalizeString(input.targetAudience, {max: 160}) : undefined,
    telegram: input.telegram !== undefined ? normalizeString(input.telegram, {max: 160}) : undefined,
    wechat: input.wechat !== undefined ? normalizeString(input.wechat, {max: 160}) : undefined,
    whatsapp: input.whatsapp !== undefined ? normalizeString(input.whatsapp, {max: 160}) : undefined,
    instagram: input.instagram !== undefined ? normalizeString(input.instagram, {max: 160}) : undefined,
    socialLinks: input.socialLinks !== undefined ? {
      telegram: normalizeString(input.socialLinks?.telegram, {max: 160}),
      wechat: normalizeString(input.socialLinks?.wechat, {max: 160}),
      whatsapp: normalizeString(input.socialLinks?.whatsapp, {max: 160}),
      instagram: normalizeString(input.socialLinks?.instagram, {max: 160}),
      facebook: normalizeString(input.socialLinks?.facebook, {max: 160}),
      xiaohongshu: normalizeString(input.socialLinks?.xiaohongshu, {max: 160}),
    } : undefined,
  });

  if (patch.photos && !patch.image) {
    patch.image = patch.photos[0] || '';
  }
  if (Object.keys(socialLinks).length > 0 && !patch.socialLinks) {
    patch.socialLinks = socialLinks;
  }

  return patch;
}

function buildBusinessCreatePayload(input, ownerId) {
  const title = requireString(input.title ?? input.name, 'title', {max: 160});
  const category = requireString(input.category, 'category', {max: 80});
  const patch = buildBusinessPatch({
    ...input,
    title,
    category,
  });
  const photos = Array.isArray(patch.photos) ? patch.photos : [];
  const image = patch.image || photos[0] || '';

  return {
    ownerId,
    title,
    name: title,
    category,
    subcategory: patch.subcategory || null,
    subcategories: patch.subcategories || (patch.subcategory ? [patch.subcategory] : []),
    cuisine: patch.cuisine || null,
    description: patch.description || '',
    phone: patch.phone || null,
    email: patch.email || null,
    website: patch.website || null,
    socialLinks: patch.socialLinks || {},
    telegram: patch.telegram || null,
    wechat: patch.wechat || null,
    whatsapp: patch.whatsapp || null,
    instagram: patch.instagram || null,
    address: patch.address || null,
    city: patch.city || null,
    latitude: patch.latitude ?? null,
    longitude: patch.longitude ?? null,
    geo: patch.latitude !== undefined && patch.longitude !== undefined ? {
      latitude: patch.latitude,
      longitude: patch.longitude,
    } : null,
    openingHours: input.openingHours || {},
    priceRange: patch.priceRange || null,
    photos,
    images: patch.images || photos,
    image,
    amenities: Array.isArray(patch.amenities) ? patch.amenities : [],
    tags: Array.isArray(patch.tags) ? patch.tags : [],
    ratingAverage: 0,
    ratingCount: 0,
    rating: 0,
    reviewCount: 0,
    status: patch.status || 'active',
    isActive: patch.isActive !== false,
    isVerified: false,
    isVisible: patch.isVisible !== false,
    isPopular: false,
    isFeatured: false,
    isRecommended: false,
    targetAudience: patch.targetAudience || null,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };
}

async function getBusinessOrThrow(businessId) {
  const snapshot = await collections.businesses().doc(businessId).get();
  if (!snapshot.exists) {
    throw createError(404, 'business-not-found', 'Business not found', {businessId});
  }
  return snapshot;
}

async function updateBusiness(businessId, patch) {
  const ref = collections.businesses().doc(businessId);
  await ref.set({
    ...patch,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, {merge: true});
  const updated = await ref.get();
  return serializeBusiness(updated);
}

async function createBusiness(ownerId, input) {
  const payload = buildBusinessCreatePayload(input, ownerId);
  const ref = collections.businesses().doc();
  await ref.set(payload);
  const created = await ref.get();
  return serializeBusiness(created);
}

module.exports = {
  serializeBusiness,
  buildBusinessPatch,
  buildBusinessCreatePayload,
  getBusinessOrThrow,
  updateBusiness,
  createBusiness,
};
