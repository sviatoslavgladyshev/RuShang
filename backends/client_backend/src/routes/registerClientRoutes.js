const {
  admin,
  asyncHandler,
  collections,
  loadUserProfile,
  requireAccountType,
  businessesDomain,
  bookingsDomain,
  couponsDomain,
  availabilityDomain,
  favoritesDomain,
  notificationsDomain,
  helpers,
  createError,
} = require('@rushang/shared-backend-core');

const {serializeBusiness, getBusinessOrThrow} = businessesDomain;
const {serializeBooking, buildBookingPayload} = bookingsDomain;
const {serializeCoupon, validateCouponForBooking, incrementCouponUsage} = couponsDomain;
const {validateBookingAgainstAvailability, getSchedulesForBusiness} = availabilityDomain;
const {buildFavoriteId, serializeFavorite} = favoritesDomain;
const {createNotification} = notificationsDomain;
const {normalizeBoolean, normalizeNumber, normalizeString} = helpers;

function sortByUpdatedDesc(items) {
  return items.sort((a, b) => {
    const aTime = new Date(a.updatedAt || a.createdAt || 0).getTime();
    const bTime = new Date(b.updatedAt || b.createdAt || 0).getTime();
    return bTime - aTime;
  });
}

function isBusinessVisible(item) {
  return item.isVisible !== false && item.status !== 'suspended';
}

async function findCouponForBusiness({businessId, couponId, couponCode}) {
  if (couponId) {
    const snapshot = await collections.coupons().doc(couponId).get();
    if (!snapshot.exists) {
      throw createError(404, 'coupon-not-found', 'Coupon not found', {couponId});
    }
    return snapshot;
  }

  if (!couponCode) return null;
  const normalizedCode = couponCode.trim().toUpperCase();
  const snapshot = await collections.coupons()
      .where('businessId', '==', businessId)
      .where('code', '==', normalizedCode)
      .limit(1)
      .get();
  if (snapshot.empty) {
    throw createError(404, 'coupon-not-found', 'Coupon not found', {couponCode: normalizedCode});
  }
  return snapshot.docs[0];
}

async function enrichFavorite(doc) {
  const favorite = serializeFavorite(doc);
  const businessDoc = await collections.businesses().doc(favorite.businessId).get();
  if (!businessDoc.exists) {
    return favorite;
  }
  return {
    ...favorite,
    business: serializeBusiness(businessDoc),
  };
}

function registerClientRoutes(app) {
  app.use('/client', loadUserProfile);

  app.get('/client/profile', asyncHandler(async (req, res) => {
    const bookingSnapshot = await collections.bookings()
        .where('clientUserId', '==', req.user.uid)
        .get();
    const unreadNotifications = await collections.notifications()
        .where('recipientId', '==', req.user.uid)
        .where('read', '==', false)
        .get();

    res.json({
      success: true,
      data: {
        id: req.user.uid,
        ...(req.userProfile || {}),
        bookingCount: bookingSnapshot.size,
        unreadNotifications: unreadNotifications.size,
      },
    });
  }));

  app.get('/client/recommendations', asyncHandler(async (req, res) => {
    const limit = Number.parseInt(req.query.limit, 10) || 12;
    const snapshot = await collections.businesses().limit(limit * 3).get();
    const items = snapshot.docs
        .map(serializeBusiness)
        .filter(isBusinessVisible)
        .filter((item) => item.isRecommended || item.isFeatured || item.isPopular)
        .slice(0, limit);
    res.json({success: true, data: items});
  }));

  app.get('/client/businesses', asyncHandler(async (req, res) => {
    const limit = Math.min(Number.parseInt(req.query.limit, 10) || 30, 100);
    const category = normalizeString(req.query.category, {max: 80});
    const q = normalizeString(req.query.q, {max: 120})?.toLowerCase();
    const tag = normalizeString(req.query.tag, {max: 80});
    const amenity = normalizeString(req.query.amenity, {max: 80});
    const featured = req.query.featured !== undefined ? normalizeBoolean(req.query.featured) : null;
    const recommended = req.query.recommended !== undefined ? normalizeBoolean(req.query.recommended) : null;

    let query = collections.businesses();
    if (category) {
      query = query.where('category', '==', category);
    }

    const snapshot = await query.get();
    const items = snapshot.docs
        .map(serializeBusiness)
        .filter(isBusinessVisible)
        .filter((item) => !featured || item.isFeatured)
        .filter((item) => !recommended || item.isRecommended)
        .filter((item) => !tag || item.tags.includes(tag))
        .filter((item) => !amenity || item.amenities.includes(amenity))
        .filter((item) => {
          if (!q) return true;
          return [
            item.title,
            item.category,
            item.subcategory,
            item.cuisine,
            item.description,
            item.address,
          ].filter(Boolean).some((value) => value.toLowerCase().includes(q));
        })
        .sort((a, b) => (b.ratingAverage || 0) - (a.ratingAverage || 0))
        .slice(0, limit);

    res.json({success: true, data: items});
  }));

  app.get('/client/businesses/:businessId', asyncHandler(async (req, res) => {
    const businessDoc = await getBusinessOrThrow(req.params.businessId);
    const business = serializeBusiness(businessDoc);
    const schedules = await getSchedulesForBusiness(req.params.businessId);
    const couponsSnapshot = await collections.coupons()
        .where('businessId', '==', req.params.businessId)
        .get();
    const publicCoupons = couponsSnapshot.docs
        .map(serializeCoupon)
        .filter((item) => item.isPublic && item.isActive);

    res.json({
      success: true,
      data: {
        ...business,
        openingHours: schedules,
        coupons: publicCoupons,
      },
    });
  }));

  app.get('/client/businesses/:businessId/coupons', asyncHandler(async (req, res) => {
    const snapshot = await collections.coupons()
        .where('businessId', '==', req.params.businessId)
        .get();
    const items = snapshot.docs
        .map(serializeCoupon)
        .filter((item) => item.isPublic && item.isActive);
    res.json({success: true, data: items});
  }));

  app.get('/client/businesses/:businessId/availability', asyncHandler(async (req, res) => {
    const schedules = await getSchedulesForBusiness(req.params.businessId);
    res.json({success: true, data: schedules});
  }));

  app.get('/client/bookings', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const snapshot = await collections.bookings()
        .where('clientUserId', '==', req.user.uid)
        .get();
    const items = sortByUpdatedDesc(snapshot.docs.map(serializeBooking));
    res.json({success: true, data: items});
  }));

  app.get('/client/bookings/:bookingId', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const bookingDoc = await collections.bookings().doc(req.params.bookingId).get();
    if (!bookingDoc.exists) {
      throw createError(404, 'booking-not-found', 'Booking not found');
    }
    const booking = serializeBooking(bookingDoc);
    if (booking.clientUserId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot access this booking');
    }
    res.json({success: true, data: booking});
  }));

  app.post('/client/bookings', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const businessDoc = await getBusinessOrThrow(req.body.businessId);
    const business = serializeBusiness(businessDoc);
    const availability = await validateBookingAgainstAvailability({
      businessId: business.id,
      bookingDate: req.body.bookingDate,
      bookingTime: req.body.bookingTime,
    });

    let couponDoc = null;
    let coupon = null;
    if (req.body.couponId || req.body.couponCode) {
      couponDoc = await findCouponForBusiness({
        businessId: business.id,
        couponId: req.body.couponId,
        couponCode: req.body.couponCode,
      });
      coupon = await validateCouponForBooking({
        coupon: couponDoc,
        clientUserId: req.user.uid,
        businessId: business.id,
        partySize: req.body.partySize,
      });
    }

    const bookingRef = collections.bookings().doc();
    const payload = buildBookingPayload(req.body, {
      clientUserId: req.user.uid,
      clientName: req.userProfile?.firstName || req.user.displayName || 'Client',
      clientEmail: req.userProfile?.email || req.user.email || null,
      clientPhone: req.userProfile?.phone || null,
      clientImage: req.userProfile?.profileImageUrl || null,
      businessId: business.id,
      businessOwnerId: business.ownerId,
      businessName: business.title,
      businessImage: business.image,
      couponId: coupon?.id || null,
      couponCode: coupon?.code || null,
      discountSnapshot: coupon ? {
        id: coupon.id,
        code: coupon.code,
        type: coupon.type,
        value: coupon.value,
        currency: 'CNY',
      } : null,
      source: 'client_app',
    });

    await admin.firestore().runTransaction(async (transaction) => {
      if (couponDoc) {
        const freshCouponDoc = await transaction.get(collections.coupons().doc(couponDoc.id));
        const freshCoupon = await validateCouponForBooking({
          coupon: freshCouponDoc,
          clientUserId: req.user.uid,
          businessId: business.id,
          partySize: req.body.partySize,
        });
        payload.couponId = freshCoupon.id;
        payload.couponCode = freshCoupon.code;
        payload.discountSnapshot = {
          id: freshCoupon.id,
          code: freshCoupon.code,
          type: freshCoupon.type,
          value: freshCoupon.value,
          currency: 'CNY',
        };
        incrementCouponUsage(freshCoupon.id, transaction);
      }

      transaction.set(bookingRef, {
        ...payload,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    await createNotification({
      recipientId: business.ownerId,
      title: 'New booking request',
      body: `${payload.clientName} requested a booking at ${payload.bookingDate} ${payload.bookingTime}`,
      type: 'booking_created',
      data: {bookingId: bookingRef.id, businessId: business.id},
    });

    res.status(201).json({
      success: true,
      data: serializeBooking({id: bookingRef.id, ...payload, ...availability, createdAt: new Date().toISOString(), updatedAt: new Date().toISOString()}),
    });
  }));

  app.post('/client/bookings/:bookingId/cancel', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const bookingDoc = await collections.bookings().doc(req.params.bookingId).get();
    if (!bookingDoc.exists) {
      throw createError(404, 'booking-not-found', 'Booking not found');
    }
    const booking = serializeBooking(bookingDoc);
    if (booking.clientUserId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot modify this booking');
    }
    if (!['pending', 'confirmed'].includes(booking.status)) {
      throw createError(400, 'invalid-booking-transition', 'Only pending or confirmed bookings can be cancelled');
    }

    const nextHistory = [
      ...(booking.statusHistory || []),
      {status: 'cancelled', changedAt: new Date().toISOString(), changedBy: req.user.uid},
    ];

    await collections.bookings().doc(req.params.bookingId).set({
      status: 'cancelled',
      cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
      cancelledBy: 'client',
      cancellationReason: normalizeString(req.body.cancellationReason, {max: 500}) || 'Cancelled by client',
      statusHistory: nextHistory,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});

    await createNotification({
      recipientId: booking.businessOwnerId,
      title: 'Booking cancelled',
      body: `${booking.clientName || 'Client'} cancelled their booking`,
      type: 'booking_cancelled',
      data: {bookingId: booking.id, businessId: booking.businessId},
    });

    res.json({success: true, data: {id: booking.id, status: 'cancelled'}});
  }));

  app.post('/client/coupons/validate', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const businessId = normalizeString(req.body.businessId, {max: 120});
    if (!businessId) {
      throw createError(400, 'missing-field', 'businessId is required');
    }
    const couponDoc = await findCouponForBusiness({
      businessId,
      couponId: req.body.couponId,
      couponCode: req.body.couponCode,
    });
    const coupon = await validateCouponForBooking({
      coupon: couponDoc,
      clientUserId: req.user.uid,
      businessId,
      partySize: normalizeNumber(req.body.partySize, {min: 1, max: 50, integer: true}) || 1,
    });
    res.json({success: true, data: coupon});
  }));

  app.get('/client/favorites', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const snapshot = await collections.favorites()
        .where('userId', '==', req.user.uid)
        .get();
    const items = await Promise.all(snapshot.docs.map(enrichFavorite));
    res.json({success: true, data: sortByUpdatedDesc(items)});
  }));

  app.post('/client/favorites', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const businessId = normalizeString(req.body.businessId, {max: 120});
    if (!businessId) {
      throw createError(400, 'missing-field', 'businessId is required');
    }
    await getBusinessOrThrow(businessId);
    const favoriteId = buildFavoriteId(req.user.uid, businessId);
    await collections.favorites().doc(favoriteId).set({
      userId: req.user.uid,
      businessId,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
    res.status(201).json({success: true, data: {id: favoriteId, businessId}});
  }));

  app.delete('/client/favorites/:businessId', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const favoriteId = buildFavoriteId(req.user.uid, req.params.businessId);
    await collections.favorites().doc(favoriteId).delete();
    res.json({success: true, data: {id: favoriteId}});
  }));
}

module.exports = {
  registerClientRoutes,
};
