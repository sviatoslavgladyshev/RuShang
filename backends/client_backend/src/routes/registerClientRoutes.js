const {
  admin,
  asyncHandler,
  collections,
  loadUserProfile,
  requireAccountType,
  businessesDomain,
  businessServicesDomain,
  bookingsDomain,
  couponsDomain,
  availabilityDomain,
  favoritesDomain,
  notificationsDomain,
  recommendationsDomain,
  helpers,
  createError,
} = require('@rushang/shared-backend-core');

const {serializeBusiness, getBusinessOrThrow} = businessesDomain;
const {
  serializeBusinessService,
  assertServiceBelongsToBusiness,
  listBusinessServices,
} = businessServicesDomain;
const {
  serializeBooking,
  buildBookingPayload,
  buildBookingPricing,
  buildServiceSnapshot,
  buildAppliedCouponSnapshot,
  extractCheckIn,
} = bookingsDomain;
const {
  serializeCoupon,
  validateCouponForBooking,
  incrementCouponUsage,
  getCouponStatus,
  isCouponDeleted,
  decrementCouponUsage,
} = couponsDomain;
const {
  validateBookingAgainstAvailability,
  getSchedulesForBusiness,
  generateAvailableSlots,
} = availabilityDomain;
const {buildFavoriteId, serializeFavorite} = favoritesDomain;
const {
  createNotification,
  createBookingRequestReceivedNotification,
  createChatMessageNotification,
} = notificationsDomain;
const {rankBusinessesForUser} = recommendationsDomain;
const {normalizeBoolean, normalizeNumber, normalizeString} = helpers;

function sortByUpdatedDesc(items) {
  return items.sort((a, b) => {
    const aTime = new Date(a.updatedAt || a.createdAt || 0).getTime();
    const bTime = new Date(b.updatedAt || b.createdAt || 0).getTime();
    return bTime - aTime;
  });
}

function isBusinessVisible(item) {
  return item.isVisible !== false && item.isActive !== false && !['inactive', 'suspended'].includes(item.status);
}

function isCouponPubliclyAvailable(item) {
  return item.isPublic && getCouponStatus(item) === 'active' && !isCouponDeleted(item);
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

async function buildBookingQuote({
  business,
  service,
  input,
  clientUserId,
  couponDoc = null,
}) {
  const partySize = normalizeNumber(input.partySize, {min: 1, max: 50, integer: true}) || 1;
  const serviceId = normalizeString(input.serviceId, {max: 120});
  if (!serviceId) {
    throw createError(400, 'missing-field', 'serviceId is required');
  }
  if (!service || service.id !== serviceId) {
    throw createError(400, 'service-not-found', 'The selected service could not be found');
  }
  let coupon = null;
  let pricing = buildBookingPricing({service, partySize});

  if (couponDoc) {
    coupon = await validateCouponForBooking({
      coupon: couponDoc,
      clientUserId,
      businessId: business.id,
      partySize,
      subtotal: pricing.originalSubtotal,
      serviceId,
    });
    pricing = buildBookingPricing({service, partySize, coupon});
  }

  return {
    serviceId,
    serviceName: service.name,
    serviceSnapshot: buildServiceSnapshot(service),
    partySize,
    coupon,
    pricing,
    appliedCoupon: buildAppliedCouponSnapshot(coupon, pricing),
  };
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

  app.post('/client/notifications/chat-message', asyncHandler(async (req, res) => {
    const recipientId = normalizeString(req.body.recipientId, {max: 120});
    const chatId = normalizeString(req.body.chatId, {max: 240});
    const messageId = normalizeString(req.body.messageId, {max: 120});
    const senderId = normalizeString(req.body.senderId, {max: 120});
    const title = normalizeString(req.body.title, {max: 140});
    const body = normalizeString(req.body.body, {max: 1000});

    if (!recipientId || !chatId || !messageId || !senderId || !title || !body) {
      throw createError(400, 'missing-field', 'recipientId, chatId, messageId, senderId, title, and body are required');
    }
    if (senderId !== req.user.uid) {
      throw createError(403, 'invalid-sender', 'senderId must match the authenticated user');
    }

    const notificationId = await createChatMessageNotification({
      recipientId,
      chatId,
      messageId,
      senderId,
      title,
      body,
    });

    res.status(201).json({success: true, data: {id: notificationId}});
  }));

  app.get('/client/recommendations', asyncHandler(async (req, res) => {
    const limit = Number.parseInt(req.query.limit, 10) || 12;
    const [businessSnapshot, favoritesSnapshot, bookingsSnapshot] = await Promise.all([
      collections.businesses().get(),
      collections.favorites()
          .where('userId', '==', req.user.uid)
          .get(),
      collections.bookings()
          .where('clientUserId', '==', req.user.uid)
          .get(),
    ]);

    const items = businessSnapshot.docs
        .map(serializeBusiness)
        .filter(isBusinessVisible)
        .filter((item) => item.id);
    const favoriteBusinessIds = favoritesSnapshot.docs
        .map(serializeFavorite)
        .map((favorite) => favorite.businessId)
        .filter(Boolean);
    const bookings = bookingsSnapshot.docs.map(serializeBooking);
    const ranked = await rankBusinessesForUser({
      userProfile: req.userProfile || {},
      businesses: items,
      favorites: favoriteBusinessIds,
      bookings,
      limit,
    });

    res.json({success: true, data: ranked});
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
    const [schedules, couponsSnapshot, services] = await Promise.all([
      getSchedulesForBusiness(req.params.businessId),
      collections.coupons()
          .where('businessId', '==', req.params.businessId)
          .get(),
      listBusinessServices(req.params.businessId, {activeOnly: true}),
    ]);
    const publicCoupons = couponsSnapshot.docs
        .map(serializeCoupon)
        .filter(isCouponPubliclyAvailable);

    res.json({
      success: true,
      data: {
        ...business,
        openingHours: schedules,
        coupons: publicCoupons,
        services,
        servicePreview: services.map((service) => service.name),
      },
    });
  }));

  app.get('/client/businesses/:businessId/services', asyncHandler(async (req, res) => {
    const items = await listBusinessServices(req.params.businessId, {activeOnly: true});
    res.json({success: true, data: items});
  }));

  app.get('/client/businesses/:businessId/coupons', asyncHandler(async (req, res) => {
    const snapshot = await collections.coupons()
        .where('businessId', '==', req.params.businessId)
        .get();
    const items = snapshot.docs
        .map(serializeCoupon)
        .filter(isCouponPubliclyAvailable);
    res.json({success: true, data: items});
  }));

  app.get('/client/businesses/:businessId/availability', asyncHandler(async (req, res) => {
    const schedules = await getSchedulesForBusiness(req.params.businessId);
    res.json({success: true, data: schedules});
  }));

  app.get('/client/businesses/:businessId/slots', asyncHandler(async (req, res) => {
    const businessDoc = await getBusinessOrThrow(req.params.businessId);
    const business = serializeBusiness(businessDoc);
    if (!isBusinessVisible(business)) {
      throw createError(404, 'business-not-found', 'Business not found');
    }
    const {service} = await assertServiceBelongsToBusiness(req.query.serviceId, business.id);
    const slots = await generateAvailableSlots({
      businessId: business.id,
      service,
      bookingDate: req.query.date || req.query.bookingDate,
      intervalMinutes: normalizeNumber(req.query.intervalMinutes, {min: 5, max: 120, integer: true}) || 15,
    });
    res.json({success: true, data: slots});
  }));

  app.get('/client/bookings', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const status = normalizeString(req.query.status, {max: 40});
    const snapshot = await collections.bookings()
        .where('clientUserId', '==', req.user.uid)
        .get();
    let items = snapshot.docs.map(serializeBooking);
    if (status) {
      items = items.filter((item) => item.status === status);
    }
    items = sortByUpdatedDesc(items);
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
    if (!isBusinessVisible(business)) {
      throw createError(400, 'business-inactive', 'This business is not accepting bookings');
    }
    const {service} = await assertServiceBelongsToBusiness(req.body.serviceId, business.id);

    let couponDoc = null;
    if (req.body.couponId || req.body.couponCode) {
      couponDoc = await findCouponForBusiness({
        businessId: business.id,
        couponId: req.body.couponId,
        couponCode: req.body.couponCode,
      });
    }

    const bookingRef = collections.bookings().doc();
    const redemptionRef = collections.couponRedemptions().doc();
    let responsePayload = null;
    let availability = null;

    await admin.firestore().runTransaction(async (transaction) => {
      const freshBusinessDoc = await transaction.get(collections.businesses().doc(business.id));
      const freshBusiness = serializeBusiness(freshBusinessDoc);
      if (!isBusinessVisible(freshBusiness)) {
        throw createError(400, 'business-inactive', 'This business is not accepting bookings');
      }
      const freshServiceDoc = await transaction.get(collections.businessServices().doc(service.id));
      if (!freshServiceDoc.exists) {
        throw createError(404, 'service-not-found', 'The selected service no longer exists', {
          serviceId: service.id,
        });
      }
      const freshService = serializeBusinessService(freshServiceDoc);
      if (freshService.businessId !== freshBusiness.id || freshService.isActive === false) {
        throw createError(400, 'service-inactive', 'The selected service is not available for booking', {
          serviceId: freshService.id,
        });
      }

      availability = await validateBookingAgainstAvailability({
        businessId: freshBusiness.id,
        bookingDate: req.body.bookingDate,
        bookingTime: req.body.bookingTime,
        service: freshService,
        transaction,
      });

      let quote = await buildBookingQuote({
        business: freshBusiness,
        service: freshService,
        input: req.body,
        clientUserId: req.user.uid,
      });

      if (couponDoc) {
        const freshCouponDoc = await transaction.get(collections.coupons().doc(couponDoc.id));
        quote = await buildBookingQuote({
          business: freshBusiness,
          service: freshService,
          input: req.body,
          clientUserId: req.user.uid,
          couponDoc: freshCouponDoc,
        });
        incrementCouponUsage(quote.coupon.id, transaction);
      }

      const payload = buildBookingPayload(req.body, {
        clientUserId: req.user.uid,
        clientName: req.userProfile?.firstName || req.user.displayName || 'Client',
        clientEmail: req.userProfile?.email || req.user.email || null,
        clientPhone: req.userProfile?.phone || null,
        clientImage: req.userProfile?.profileImageUrl || null,
        businessId: freshBusiness.id,
        businessOwnerId: freshBusiness.ownerId,
        businessName: freshBusiness.title,
        businessImage: freshBusiness.image,
        serviceId: quote.serviceId,
        serviceName: quote.serviceName,
        serviceSnapshot: quote.serviceSnapshot,
        couponId: quote.coupon?.id || null,
        couponCode: quote.coupon?.code || null,
        appliedCoupon: quote.appliedCoupon,
        discountSnapshot: quote.appliedCoupon,
        pricing: quote.pricing,
        startTime: availability.startTime,
        endTime: availability.endTime,
        timezone: availability.timezone,
        durationMinutes: availability.durationMinutes,
        source: 'client_app',
      });

      transaction.set(bookingRef, {
        ...payload,
        checkIn: {
          ...extractCheckIn(payload),
          issuedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      if (quote.coupon) {
        transaction.set(redemptionRef, {
          couponId: quote.coupon.id,
          businessId: freshBusiness.id,
          clientId: req.user.uid,
          clientUserId: req.user.uid,
          bookingId: bookingRef.id,
          redeemedAt: admin.firestore.FieldValue.serverTimestamp(),
          discountAmount: quote.pricing.discountAmount,
          couponCode: quote.coupon.code,
        });
      }
      responsePayload = payload;
    });

    await createBookingRequestReceivedNotification({
      businessOwnerId: business.ownerId,
      bookingId: bookingRef.id,
      businessId: business.id,
      title: 'New booking request',
      body: `${responsePayload.clientName} requested a booking at ${responsePayload.bookingDate} ${responsePayload.bookingTime}`,
    });

    res.status(201).json({
      success: true,
      data: serializeBooking({
        id: bookingRef.id,
        ...responsePayload,
        ...availability,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      }),
    });
  }));

  app.post('/client/bookings/:bookingId/cancel', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const bookingRef = collections.bookings().doc(req.params.bookingId);
    const bookingDoc = await bookingRef.get();
    if (!bookingDoc.exists) {
      throw createError(404, 'booking-not-found', 'Booking not found');
    }
    const booking = serializeBooking(bookingDoc);
    if (booking.clientUserId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot modify this booking');
    }
    if (booking.checkIn?.status === 'checked_in') {
      throw createError(400, 'booking-already-checked-in', 'Checked-in bookings cannot be cancelled');
    }
    if (!['pending', 'confirmed'].includes(booking.status)) {
      throw createError(400, 'invalid-booking-transition', 'Only pending or confirmed bookings can be cancelled');
    }

    const nextHistory = [
      ...(booking.statusHistory || []),
      {status: 'cancelled', changedAt: new Date().toISOString(), changedBy: req.user.uid},
    ];

    await admin.firestore().runTransaction(async (transaction) => {
      const freshBookingDoc = await transaction.get(bookingRef);
      const freshBooking = serializeBooking(freshBookingDoc);
      if (freshBooking.checkIn?.status === 'checked_in') {
        throw createError(400, 'booking-already-checked-in', 'Checked-in bookings cannot be cancelled');
      }
      if (!['pending', 'confirmed'].includes(freshBooking.status)) {
        throw createError(400, 'invalid-booking-transition', 'Only pending or confirmed bookings can be cancelled');
      }

      const update = {
        status: 'cancelled',
        cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
        cancelledBy: 'client',
        cancellationReason: normalizeString(req.body.cancellationReason, {max: 500}) || 'Cancelled by client',
        statusHistory: nextHistory,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      if (freshBooking.checkIn?.status === 'pending') {
        update.checkIn = {
          ...freshBooking.checkIn,
          status: 'invalidated',
          invalidatedAt: admin.firestore.FieldValue.serverTimestamp(),
          invalidatedReason: 'booking_cancelled',
        };
      }

      if (freshBooking.couponId && !freshBookingDoc.data().couponUsageReleasedAt) {
        decrementCouponUsage(freshBooking.couponId, transaction);
        update.couponUsageReleasedAt = admin.firestore.FieldValue.serverTimestamp();
        update.couponUsageReleaseReason = 'client_cancelled';
      }

      transaction.set(bookingRef, update, {merge: true});
    });

    await createNotification({
      recipientId: booking.businessOwnerId,
      title: 'Booking cancelled',
      body: `${booking.clientName || 'Client'} cancelled their booking`,
      type: 'booking_cancelled',
      data: {bookingId: booking.id, businessId: booking.businessId},
    });

    res.json({success: true, data: {id: booking.id, status: 'cancelled'}});
  }));

  app.post('/client/bookings/quote', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const businessDoc = await getBusinessOrThrow(req.body.businessId);
    const business = serializeBusiness(businessDoc);
    const {service} = await assertServiceBelongsToBusiness(req.body.serviceId, business.id);

    let couponDoc = null;
    if (req.body.couponId || req.body.couponCode) {
      couponDoc = await findCouponForBusiness({
        businessId: business.id,
        couponId: req.body.couponId,
        couponCode: req.body.couponCode,
      });
    }

    const quote = await buildBookingQuote({
      business,
      service,
      input: req.body,
      clientUserId: req.user.uid,
      couponDoc,
    });

    res.json({
      success: true,
      data: {
        pricing: quote.pricing,
        coupon: quote.coupon,
      },
    });
  }));

  app.post('/client/coupons/validate', requireAccountType('individual'), asyncHandler(async (req, res) => {
    const businessId = normalizeString(req.body.businessId, {max: 120});
    if (!businessId) {
      throw createError(400, 'missing-field', 'businessId is required');
    }
    const business = serializeBusiness(await getBusinessOrThrow(businessId));
    const {service} = await assertServiceBelongsToBusiness(req.body.serviceId, business.id);
    const couponDoc = await findCouponForBusiness({
      businessId,
      couponId: req.body.couponId,
      couponCode: req.body.couponCode,
    });
    const quote = await buildBookingQuote({
      business,
      service,
      input: req.body,
      clientUserId: req.user.uid,
      couponDoc,
    });
    res.json({
      success: true,
      data: {
        coupon: quote.coupon,
        pricing: quote.pricing,
      },
    });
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
