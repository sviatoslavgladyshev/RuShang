const {
  admin,
  asyncHandler,
  collections,
  loadUserProfile,
  requireAccountType,
  isAdmin,
  businessesDomain,
  businessServicesDomain,
  bookingsDomain,
  couponsDomain,
  availabilityDomain,
  connectionsDomain,
  notificationsDomain,
  helpers,
  createError,
} = require('@rushang/shared-backend-core');

const {
  serializeBusiness,
  createBusiness,
  buildBusinessPatch,
  getBusinessOrThrow,
  updateBusiness,
} = businessesDomain;
const {
  serializeBusinessService,
  buildBusinessServicePayload,
  getBusinessServiceOrThrow,
  listBusinessServices,
  assertBusinessServiceIds,
  createBusinessService,
  updateBusinessService,
} = businessServicesDomain;
const {
  serializeBooking,
  buildStatusUpdate,
  getCheckInEligibility,
  assertCheckInToken,
  buildCheckInConfirmationUpdate,
  getBookingOrThrow,
} = bookingsDomain;
const {
  serializeCoupon,
  buildCouponPayload,
  getCouponOrThrow,
  isCouponDeleted,
  decrementCouponUsage,
} = couponsDomain;
const {
  getSchedulesForBusiness,
  setSchedulesForBusiness,
} = availabilityDomain;
const {
  serializeConnection,
  buildConnectionPayload,
  getConnectionOrThrow,
} = connectionsDomain;
const {
  createNotification,
  createBookingStatusNotification,
  createChatMessageNotification,
} = notificationsDomain;
const {normalizeBoolean, normalizeString} = helpers;

function sortByUpdatedDesc(items) {
  return items.sort((a, b) => {
    const aTime = new Date(a.updatedAt || a.createdAt || 0).getTime();
    const bTime = new Date(b.updatedAt || b.createdAt || 0).getTime();
    return bTime - aTime;
  });
}

function assertBusinessAccess(req, business) {
  if (isAdmin(req.userProfile) || business.ownerId === req.user.uid) {
    return;
  }
  throw createError(403, 'forbidden-business-access', 'You cannot access this business resource');
}

async function getOwnedBusinessOrThrow(req, businessId) {
  const snapshot = await getBusinessOrThrow(businessId);
  const business = serializeBusiness(snapshot);
  assertBusinessAccess(req, business);
  return {snapshot, business};
}

async function listOwnBusinesses(req) {
  const snapshot = await collections.businesses()
      .where('ownerId', '==', req.user.uid)
      .get();
  return snapshot.docs.map(serializeBusiness);
}

async function ensureCouponBusinessAccess(req, couponId) {
  const snapshot = await getCouponOrThrow(couponId);
  const coupon = serializeCoupon(snapshot);
  const {business} = await getOwnedBusinessOrThrow(req, coupon.businessId);
  return {snapshot, coupon, business};
}

async function ensureServiceBusinessAccess(req, serviceId) {
  const snapshot = await getBusinessServiceOrThrow(serviceId);
  const service = serializeBusinessService(snapshot);
  const {business} = await getOwnedBusinessOrThrow(req, service.businessId);
  return {snapshot, service, business};
}

async function findExistingConnection(sourceBusinessId, targetBusinessId) {
  const [forwardSnapshot, reverseSnapshot] = await Promise.all([
    collections.businessConnections()
        .where('sourceBusinessId', '==', sourceBusinessId)
        .where('targetBusinessId', '==', targetBusinessId)
        .limit(1)
        .get(),
    collections.businessConnections()
        .where('sourceBusinessId', '==', targetBusinessId)
        .where('targetBusinessId', '==', sourceBusinessId)
        .limit(1)
        .get(),
  ]);

  if (!forwardSnapshot.empty) return forwardSnapshot.docs[0];
  if (!reverseSnapshot.empty) return reverseSnapshot.docs[0];
  return null;
}

function registerBusinessRoutes(app) {
  app.use('/business', loadUserProfile);
  app.use('/business', requireAccountType('business'));

  app.post('/business/notifications/chat-message', asyncHandler(async (req, res) => {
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

  app.get('/business/dashboard', asyncHandler(async (req, res) => {
    const [businesses, offersSnapshot, bookingsSnapshot, connectionsSnapshot] = await Promise.all([
      listOwnBusinesses(req),
      collections.businessOffers()
          .where('ownerId', '==', req.user.uid)
          .get(),
      collections.bookings()
          .where('businessOwnerId', '==', req.user.uid)
          .get(),
      collections.businessConnections()
          .where('sourceBusinessOwnerId', '==', req.user.uid)
          .get(),
    ]);
    const inboundConnectionsSnapshot = await collections.businessConnections()
        .where('targetBusinessOwnerId', '==', req.user.uid)
        .get();

    const bookings = bookingsSnapshot.docs.map(serializeBooking);
    const totalReviews = businesses
        .reduce((sum, item) => sum + (item.ratingCount || 0), 0);
    const connections = [
      ...connectionsSnapshot.docs,
      ...inboundConnectionsSnapshot.docs,
    ]
        .map(serializeConnection)
        .filter((item, index, array) => array.findIndex((candidate) => candidate.id === item.id) === index);
    const businessIds = businesses.map((item) => item.id).filter(Boolean);
    const couponSnapshots = businessIds.length === 0
      ? []
      : await Promise.all(
          businessIds.map((businessId) => collections.coupons().where('businessId', '==', businessId).get()),
      );
    const coupons = couponSnapshots
        .flatMap((snapshot) => snapshot.docs.map(serializeCoupon))
        .filter((coupon) => !isCouponDeleted(coupon));
    const statusCounts = {
      pending: 0,
      confirmed: 0,
      completed: 0,
      cancelled: 0,
      rejected: 0,
    };
    bookings.forEach((booking) => {
      if (statusCounts[booking.status] !== undefined) {
        statusCounts[booking.status] += 1;
      }
    });

    const activeCouponBookings = bookings.filter((booking) =>
      booking.couponId && !['cancelled', 'rejected'].includes(booking.status),
    );
    const discountedBookingsCount = bookings.filter((booking) =>
      !['cancelled', 'rejected'].includes(booking.status) && (booking.discountAmount || 0) > 0,
    ).length;
    const completedRevenueBookings = bookings.filter((booking) =>
      booking.status === 'completed' && (booking.finalTotal || booking.originalSubtotal || 0) >= 0,
    );
    const totalGrossRevenue = completedRevenueBookings
        .reduce((sum, booking) => sum + (booking.originalSubtotal || 0), 0);
    const totalDiscountAmount = completedRevenueBookings
        .reduce((sum, booking) => sum + (booking.discountAmount || 0), 0);
    const totalRevenue = completedRevenueBookings
        .reduce((sum, booking) => sum + (booking.finalTotal || 0), 0);
    const uniqueCustomers = new Map();
    bookings
        .filter((booking) => booking.status === 'completed')
        .forEach((booking) => {
          const current = uniqueCustomers.get(booking.clientUserId) || 0;
          uniqueCustomers.set(booking.clientUserId, current + 1);
        });
    const repeatCustomers = Array.from(uniqueCustomers.values()).filter((count) => count > 1).length;
    const revenueSeries = Array.from(
        completedRevenueBookings.reduce((map, booking) => {
          const key = booking.bookingDate || 'unknown';
          const current = map.get(key) || {date: key, revenue: 0, bookings: 0};
          current.revenue += booking.finalTotal || 0;
          current.bookings += 1;
          map.set(key, current);
          return map;
        }, new Map()).values(),
    )
        .sort((a, b) => a.date.localeCompare(b.date))
        .slice(-7)
        .map((item) => ({
          ...item,
          revenue: Number(item.revenue.toFixed(2)),
        }));

    res.json({
      success: true,
      data: {
        businessCount: businesses.length,
        offerCount: offersSnapshot.size,
        requestCount: bookings.length,
        completedRequests: statusCounts.completed,
        totalReviews,
        activeConnections: connections.filter((item) => item.status === 'accepted').length,
        pendingConnections: connections.filter((item) => item.status === 'pending').length,
        totalBookings: bookings.length,
        pendingBookings: statusCounts.pending,
        confirmedBookings: statusCounts.confirmed,
        completedBookings: statusCounts.completed,
        cancelledBookings: statusCounts.cancelled,
        rejectedBookings: statusCounts.rejected,
        grossRevenue: Number(totalGrossRevenue.toFixed(2)),
        totalDiscountAmount: Number(totalDiscountAmount.toFixed(2)),
        totalRevenue: Number(totalRevenue.toFixed(2)),
        discountedBookingsCount,
        couponRedemptions: activeCouponBookings.length,
        averageBookingValue: completedRevenueBookings.length === 0 ? 0 : Number((totalRevenue / completedRevenueBookings.length).toFixed(2)),
        repeatCustomers,
        revenueSeries,
        activeCouponCount: coupons.filter((coupon) => coupon.status === 'active').length,
      },
    });
  }));

  app.get('/business/offers', asyncHandler(async (req, res) => {
    const snapshot = await collections.businessOffers()
        .where('ownerId', '==', req.user.uid)
        .get();

    const items = sortByUpdatedDesc(snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()})));
    res.json({success: true, data: items});
  }));

  app.get('/business/requests', asyncHandler(async (req, res) => {
    const snapshot = await collections.bookings()
        .where('businessOwnerId', '==', req.user.uid)
        .get();

    const items = sortByUpdatedDesc(snapshot.docs.map(serializeBooking));
    res.json({success: true, data: items});
  }));

  app.get('/business/partnerships', asyncHandler(async (req, res) => {
    const ownBusinesses = await listOwnBusinesses(req);
    const ownBusinessIds = new Set(ownBusinesses.map((item) => item.id));
    const allBusinesses = await collections.businesses().limit(50).get();

    const suggestions = allBusinesses.docs
        .map(serializeBusiness)
        .filter((item) => !ownBusinessIds.has(item.id))
        .filter((item) => item.isVisible !== false);

    res.json({success: true, data: suggestions});
  }));

  app.get('/business/businesses', asyncHandler(async (req, res) => {
    const items = sortByUpdatedDesc(await listOwnBusinesses(req));
    res.json({success: true, data: items});
  }));

  app.post('/business/businesses', asyncHandler(async (req, res) => {
    const business = await createBusiness(req.user.uid, req.body || {});
    res.status(201).json({success: true, data: business});
  }));

  app.get('/business/businesses/:businessId', asyncHandler(async (req, res) => {
    const {business} = await getOwnedBusinessOrThrow(req, req.params.businessId);
    const openingHours = await getSchedulesForBusiness(business.id);
    res.json({success: true, data: {...business, openingHours}});
  }));

  app.patch('/business/businesses/:businessId', asyncHandler(async (req, res) => {
    await getOwnedBusinessOrThrow(req, req.params.businessId);
    const patch = buildBusinessPatch(req.body);
    if (Object.keys(patch).length === 0) {
      throw createError(400, 'empty-business-patch', 'At least one business field must be provided');
    }
    const business = await updateBusiness(req.params.businessId, patch);
    res.json({success: true, data: business});
  }));

  app.get('/business/businesses/:businessId/availability', asyncHandler(async (req, res) => {
    await getOwnedBusinessOrThrow(req, req.params.businessId);
    const schedules = await getSchedulesForBusiness(req.params.businessId);
    res.json({success: true, data: schedules});
  }));

  app.get('/business/businesses/:businessId/services', asyncHandler(async (req, res) => {
    await getOwnedBusinessOrThrow(req, req.params.businessId);
    const items = await listBusinessServices(req.params.businessId);
    res.json({success: true, data: items});
  }));

  app.post('/business/businesses/:businessId/services', asyncHandler(async (req, res) => {
    const {business} = await getOwnedBusinessOrThrow(req, req.params.businessId);
    const service = await createBusinessService(req.body || {}, {
      businessId: business.id,
      ownerId: req.user.uid,
    });
    res.status(201).json({success: true, data: service});
  }));

  app.put('/business/businesses/:businessId/availability', asyncHandler(async (req, res) => {
    await getOwnedBusinessOrThrow(req, req.params.businessId);
    const schedules = await setSchedulesForBusiness(req.params.businessId, req.body.schedules);
    res.json({success: true, data: schedules});
  }));

  app.patch('/business/services/:serviceId', asyncHandler(async (req, res) => {
    const {service} = await ensureServiceBusinessAccess(req, req.params.serviceId);
    const patch = buildBusinessServicePayload(req.body || {}, {allowPartial: true});
    if (Object.keys(patch).length === 0) {
      throw createError(400, 'empty-service-patch', 'At least one service field must be provided');
    }
    const updated = await updateBusinessService(service.id, patch);
    res.json({success: true, data: updated});
  }));

  app.post('/business/services/:serviceId/toggle', asyncHandler(async (req, res) => {
    const {service} = await ensureServiceBusinessAccess(req, req.params.serviceId);
    const isActive = normalizeBoolean(req.body.isActive, null);
    if (isActive === null) {
      throw createError(400, 'missing-field', 'isActive must be provided');
    }
    const updated = await updateBusinessService(service.id, {isActive});
    res.json({success: true, data: updated});
  }));

  app.get('/business/bookings', asyncHandler(async (req, res) => {
    const businessId = normalizeString(req.query.businessId, {max: 120});
    const status = normalizeString(req.query.status, {max: 40});

    const snapshot = await collections.bookings()
        .where('businessOwnerId', '==', req.user.uid)
        .get();

    let items = snapshot.docs.map(serializeBooking);
    if (businessId) {
      items = items.filter((item) => item.businessId === businessId);
    }
    if (status) {
      items = items.filter((item) => item.status === status);
    }
    res.json({success: true, data: sortByUpdatedDesc(items)});
  }));

  app.get('/business/bookings/:bookingId', asyncHandler(async (req, res) => {
    const bookingDoc = await getBookingOrThrow(req.params.bookingId);
    const booking = serializeBooking(bookingDoc);
    if (!isAdmin(req.userProfile) && booking.businessOwnerId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot access this booking');
    }
    res.json({success: true, data: booking});
  }));

  app.post('/business/bookings/:bookingId/status', asyncHandler(async (req, res) => {
    const bookingDoc = await getBookingOrThrow(req.params.bookingId);
    const booking = serializeBooking(bookingDoc);
    if (!isAdmin(req.userProfile) && booking.businessOwnerId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot modify this booking');
    }

    const nextStatus = normalizeString(req.body.status, {max: 40});
    if (!nextStatus) {
      throw createError(400, 'missing-field', 'status is required');
    }

    const notes = normalizeString(req.body.notes, {max: 2000, allowEmpty: true}) || null;
    const cancellationReason =
        normalizeString(req.body.cancellationReason, {max: 500, allowEmpty: true}) || null;
    const update = buildStatusUpdate({
      booking,
      nextStatus,
      actorId: req.user.uid,
      notes,
      cancellationReason,
    });

    if (nextStatus === 'cancelled') {
      update.cancelledBy = 'business';
    }

    await admin.firestore().runTransaction(async (transaction) => {
      const bookingRef = collections.bookings().doc(booking.id);
      const freshBookingDoc = await transaction.get(bookingRef);
      const freshBooking = serializeBooking(freshBookingDoc);
      const freshUpdate = buildStatusUpdate({
        booking: freshBooking,
        nextStatus,
        actorId: req.user.uid,
        notes,
        cancellationReason,
      });

      if (nextStatus === 'cancelled') {
        freshUpdate.cancelledBy = 'business';
      }
      if (['cancelled', 'rejected'].includes(nextStatus) &&
          freshBooking.couponId &&
          !freshBookingDoc.data().couponUsageReleasedAt) {
        decrementCouponUsage(freshBooking.couponId, transaction);
        freshUpdate.couponUsageReleasedAt = admin.firestore.FieldValue.serverTimestamp();
        freshUpdate.couponUsageReleaseReason = nextStatus === 'cancelled'
          ? 'business_cancelled'
          : 'business_rejected';
      }

      transaction.set(bookingRef, freshUpdate, {merge: true});
    });

    const notificationTitles = {
      confirmed: 'Booking confirmed',
      rejected: 'Booking rejected',
      completed: 'Booking completed',
      cancelled: 'Booking cancelled',
    };
    const notificationBodies = {
      confirmed: `${booking.businessName || 'Business'} confirmed your booking`,
      rejected: `${booking.businessName || 'Business'} rejected your booking`,
      completed: `${booking.businessName || 'Business'} marked your booking as completed`,
      cancelled: `${booking.businessName || 'Business'} cancelled your booking`,
    };

    await createBookingStatusNotification({
      userId: booking.clientUserId,
      bookingId: booking.id,
      businessId: booking.businessId,
      status: nextStatus,
      title: notificationTitles[nextStatus] || 'Booking updated',
      body: notificationBodies[nextStatus] || 'Your booking status has changed',
    });

    res.json({success: true, data: {id: booking.id, status: nextStatus}});
  }));

  app.post('/business/bookings/check-in/resolve', asyncHandler(async (req, res) => {
    const bookingId = normalizeString(req.body.bookingId, {max: 120});
    const token = normalizeString(req.body.token, {max: 120});
    if (!bookingId || !token) {
      throw createError(400, 'missing-field', 'bookingId and token are required');
    }

    const bookingDoc = await getBookingOrThrow(bookingId);
    const booking = serializeBooking(bookingDoc);
    if (!isAdmin(req.userProfile) && booking.businessOwnerId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot access this booking');
    }
    assertCheckInToken(booking, token);

    res.json({
      success: true,
      data: {
        booking,
        eligibility: getCheckInEligibility(booking),
      },
    });
  }));

  app.post('/business/bookings/:bookingId/check-in', asyncHandler(async (req, res) => {
    const token = normalizeString(req.body.token, {max: 120});
    if (!token) {
      throw createError(400, 'missing-field', 'token is required');
    }

    const bookingRef = collections.bookings().doc(req.params.bookingId);
    const bookingDoc = await bookingRef.get();
    if (!bookingDoc.exists) {
      throw createError(404, 'booking-not-found', 'Booking not found');
    }
    const booking = serializeBooking(bookingDoc);
    if (!isAdmin(req.userProfile) && booking.businessOwnerId !== req.user.uid) {
      throw createError(403, 'forbidden-booking-access', 'You cannot access this booking');
    }
    assertCheckInToken(booking, token);

    await admin.firestore().runTransaction(async (transaction) => {
      const freshDoc = await transaction.get(bookingRef);
      if (!freshDoc.exists) {
        throw createError(404, 'booking-not-found', 'Booking not found');
      }
      const freshBooking = serializeBooking(freshDoc);
      if (!isAdmin(req.userProfile) && freshBooking.businessOwnerId !== req.user.uid) {
        throw createError(403, 'forbidden-booking-access', 'You cannot access this booking');
      }
      assertCheckInToken(freshBooking, token);
      const update = buildCheckInConfirmationUpdate({
        booking: freshBooking,
        actorId: req.user.uid,
      });
      transaction.set(bookingRef, update, {merge: true});
    });

    await createNotification({
      recipientId: booking.clientUserId,
      title: 'Booking checked in',
      body: `${booking.businessName || 'Business'} checked you in for your booking`,
      type: 'booking_checked_in',
      data: {bookingId: booking.id, businessId: booking.businessId},
    });

    const updatedDoc = await bookingRef.get();
    res.json({
      success: true,
      data: serializeBooking(updatedDoc),
    });
  }));

  app.get('/business/coupons', asyncHandler(async (req, res) => {
    const businessId = normalizeString(req.query.businessId, {max: 120});
    if (businessId) {
      await getOwnedBusinessOrThrow(req, businessId);
    }

    const ownBusinesses = businessId ? [businessId] : (await listOwnBusinesses(req)).map((item) => item.id);
    if (ownBusinesses.length === 0) {
      res.json({success: true, data: []});
      return;
    }

    const allSnapshots = await Promise.all(
        ownBusinesses.map((id) => collections.coupons().where('businessId', '==', id).get()),
    );
    const items = sortByUpdatedDesc(
        allSnapshots
            .flatMap((snapshot) => snapshot.docs.map(serializeCoupon)),
    ).filter((item) => !isCouponDeleted(item));
    res.json({success: true, data: items});
  }));

  app.post('/business/coupons', asyncHandler(async (req, res) => {
    const businessId = normalizeString(req.body.businessId, {max: 120});
    if (!businessId) {
      throw createError(400, 'missing-field', 'businessId is required');
    }
    await getOwnedBusinessOrThrow(req, businessId);
    const payload = buildCouponPayload(req.body, {
      businessId,
      createdBy: req.user.uid,
    });
    if (payload.applicableServiceIds) {
      await assertBusinessServiceIds(businessId, payload.applicableServiceIds);
    }

    const ref = collections.coupons().doc();
    const docPayload = {
      ...payload,
      usageCount: 0,
      isActive: payload.isActive !== false,
      isPublic: payload.isPublic !== false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    const batch = admin.firestore().batch();
    batch.set(ref, docPayload, {merge: true});
    batch.set(collections.businesses().doc(businessId).collection('coupons').doc(ref.id), docPayload, {merge: true});
    await batch.commit();

    res.status(201).json({
      success: true,
      data: serializeCoupon({
        id: ref.id,
        ...payload,
        usageCount: 0,
        isActive: payload.isActive !== false,
        isPublic: payload.isPublic !== false,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      }),
    });
  }));

  app.patch('/business/coupons/:couponId', asyncHandler(async (req, res) => {
    const {coupon} = await ensureCouponBusinessAccess(req, req.params.couponId);
    const patch = buildCouponPayload(req.body, {allowPartial: true});
    if (Object.keys(patch).length === 0) {
      throw createError(400, 'empty-coupon-patch', 'At least one coupon field must be provided');
    }
    if (patch.applicableServiceIds) {
      await assertBusinessServiceIds(coupon.businessId, patch.applicableServiceIds);
    }

    const updatePayload = {
      ...patch,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    const batch = admin.firestore().batch();
    batch.set(collections.coupons().doc(coupon.id), updatePayload, {merge: true});
    batch.set(collections.businesses().doc(coupon.businessId).collection('coupons').doc(coupon.id), updatePayload, {merge: true});
    await batch.commit();

    const updated = await collections.coupons().doc(coupon.id).get();
    res.json({success: true, data: serializeCoupon(updated)});
  }));

  app.post('/business/coupons/:couponId/toggle', asyncHandler(async (req, res) => {
    const {coupon} = await ensureCouponBusinessAccess(req, req.params.couponId);
    const isActive = normalizeBoolean(req.body.isActive, null);
    if (isActive === null) {
      throw createError(400, 'missing-field', 'isActive must be provided');
    }
    const updatePayload = {
      isActive,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    const batch = admin.firestore().batch();
    batch.set(collections.coupons().doc(coupon.id), updatePayload, {merge: true});
    batch.set(collections.businesses().doc(coupon.businessId).collection('coupons').doc(coupon.id), updatePayload, {merge: true});
    await batch.commit();
    res.json({success: true, data: {id: coupon.id, isActive}});
  }));

  app.get('/business/businesses/:businessId/coupons', asyncHandler(async (req, res) => {
    await getOwnedBusinessOrThrow(req, req.params.businessId);
    const snapshot = await collections.coupons()
        .where('businessId', '==', req.params.businessId)
        .get();
    res.json({
      success: true,
      data: sortByUpdatedDesc(snapshot.docs.map(serializeCoupon))
          .filter((item) => !isCouponDeleted(item)),
    });
  }));

  app.delete('/business/coupons/:couponId', asyncHandler(async (req, res) => {
    const {coupon} = await ensureCouponBusinessAccess(req, req.params.couponId);
    const updatePayload = {
      isActive: false,
      deletedAt: admin.firestore.FieldValue.serverTimestamp(),
      deletedBy: req.user.uid,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    const batch = admin.firestore().batch();
    batch.set(collections.coupons().doc(coupon.id), updatePayload, {merge: true});
    batch.set(collections.businesses().doc(coupon.businessId).collection('coupons').doc(coupon.id), updatePayload, {merge: true});
    await batch.commit();
    res.json({success: true, data: {id: coupon.id, deleted: true}});
  }));

  app.get('/business/connections', asyncHandler(async (req, res) => {
    const status = normalizeString(req.query.status, {max: 40});
    const businessId = normalizeString(req.query.businessId, {max: 120});

    const [outboundSnapshot, inboundSnapshot] = await Promise.all([
      collections.businessConnections()
          .where('sourceBusinessOwnerId', '==', req.user.uid)
          .get(),
      collections.businessConnections()
          .where('targetBusinessOwnerId', '==', req.user.uid)
          .get(),
    ]);

    let items = [
      ...outboundSnapshot.docs,
      ...inboundSnapshot.docs,
    ]
        .map(serializeConnection)
        .filter((item, index, array) => array.findIndex((candidate) => candidate.id === item.id) === index);

    if (businessId) {
      items = items.filter((item) =>
        item.sourceBusinessId === businessId || item.targetBusinessId === businessId,
      );
    }
    if (status) {
      items = items.filter((item) => item.status === status);
    }

    res.json({success: true, data: sortByUpdatedDesc(items)});
  }));

  app.get('/business/connections/pending', asyncHandler(async (req, res) => {
    const snapshot = await collections.businessConnections()
        .where('targetBusinessOwnerId', '==', req.user.uid)
        .where('status', '==', 'pending')
        .get();

    res.json({
      success: true,
      data: sortByUpdatedDesc(snapshot.docs.map(serializeConnection)),
    });
  }));

  app.post('/business/connections', asyncHandler(async (req, res) => {
    const sourceBusinessId = normalizeString(req.body.sourceBusinessId, {max: 120});
    const targetBusinessId = normalizeString(req.body.targetBusinessId, {max: 120});
    if (!sourceBusinessId || !targetBusinessId) {
      throw createError(400, 'missing-field', 'sourceBusinessId and targetBusinessId are required');
    }
    if (sourceBusinessId === targetBusinessId) {
      throw createError(400, 'invalid-connection-target', 'A business cannot connect to itself');
    }

    const {business: sourceBusiness} = await getOwnedBusinessOrThrow(req, sourceBusinessId);
    const targetBusiness = serializeBusiness(await getBusinessOrThrow(targetBusinessId));
    const existingConnectionDoc = await findExistingConnection(sourceBusiness.id, targetBusiness.id);
    if (existingConnectionDoc) {
      const existingConnection = serializeConnection(existingConnectionDoc);
      if (['pending', 'accepted'].includes(existingConnection.status)) {
        throw createError(409, 'connection-already-exists', 'A connection already exists between these businesses', {
          connectionId: existingConnection.id,
          status: existingConnection.status,
        });
      }
    }

    const payload = buildConnectionPayload(req.body, {
      sourceBusinessId: sourceBusiness.id,
      targetBusinessId: targetBusiness.id,
      sourceBusinessTitle: sourceBusiness.title,
      targetBusinessTitle: targetBusiness.title,
      sourceBusinessImage: sourceBusiness.image,
      targetBusinessImage: targetBusiness.image,
      sourceBusinessOwnerId: sourceBusiness.ownerId,
      targetBusinessOwnerId: targetBusiness.ownerId,
      initiatedBy: req.user.uid,
    });
    const ref = collections.businessConnections().doc();
    await ref.set({
      ...payload,
      status: 'pending',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});

    await createNotification({
      recipientId: targetBusiness.ownerId,
      title: 'New business connection request',
      body: `${sourceBusiness.title} sent you a connection request`,
      type: 'connection_request_created',
      data: {connectionId: ref.id, businessId: targetBusiness.id},
    });

    res.status(201).json({
      success: true,
      data: serializeConnection({
        id: ref.id,
        ...payload,
        status: 'pending',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      }),
    });
  }));

  app.post('/business/connections/:connectionId/respond', asyncHandler(async (req, res) => {
    const connectionDoc = await getConnectionOrThrow(req.params.connectionId);
    const connection = serializeConnection(connectionDoc);
    if (!isAdmin(req.userProfile) && connection.targetBusinessOwnerId !== req.user.uid) {
      throw createError(403, 'forbidden-connection-access', 'You cannot respond to this connection request');
    }
    if (connection.status !== 'pending') {
      throw createError(400, 'invalid-connection-state', 'Only pending connection requests can be updated');
    }

    const status = normalizeString(req.body.status, {max: 40});
    if (!['accepted', 'rejected', 'blocked'].includes(status)) {
      throw createError(400, 'invalid-connection-status', 'status must be accepted, rejected, or blocked');
    }

    const notes = normalizeString(req.body.notes, {max: 2000, allowEmpty: true}) || connection.notes || null;
    const crossPromoEnabled = req.body.crossPromoEnabled !== undefined ?
      normalizeBoolean(req.body.crossPromoEnabled, false) :
      connection.crossPromoEnabled;

    await collections.businessConnections().doc(connection.id).set({
      status,
      notes,
      crossPromoEnabled,
      respondedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});

    await createNotification({
      recipientId: connection.sourceBusinessOwnerId,
      title: status === 'accepted'
        ? 'Connection request accepted'
        : status === 'blocked'
          ? 'Connection request blocked'
          : 'Connection request rejected',
      body: `${connection.targetBusinessTitle || 'A business'} ${status} your connection request`,
      type: `connection_request_${status}`,
      data: {connectionId: connection.id, businessId: connection.sourceBusinessId, status},
    });

    res.json({success: true, data: {id: connection.id, status}});
  }));

  app.post('/business/connections/:connectionId/cancel', asyncHandler(async (req, res) => {
    const connectionDoc = await getConnectionOrThrow(req.params.connectionId);
    const connection = serializeConnection(connectionDoc);
    if (!isAdmin(req.userProfile) && connection.sourceBusinessOwnerId !== req.user.uid) {
      throw createError(403, 'forbidden-connection-access', 'You cannot cancel this connection request');
    }
    if (connection.status !== 'pending') {
      throw createError(400, 'invalid-connection-state', 'Only pending connection requests can be cancelled');
    }

    await collections.businessConnections().doc(connection.id).set({
      status: 'rejected',
      notes: normalizeString(req.body.notes, {max: 2000, allowEmpty: true}) || connection.notes || null,
      respondedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});

    await createNotification({
      recipientId: connection.targetBusinessOwnerId,
      title: 'Connection request cancelled',
      body: `${connection.sourceBusinessTitle || 'A business'} cancelled a connection request`,
      type: 'connection_request_cancelled',
      data: {connectionId: connection.id, businessId: connection.targetBusinessId, status: 'rejected'},
    });

    res.json({success: true, data: {id: connection.id, status: 'rejected'}});
  }));
}

module.exports = {
  registerBusinessRoutes,
};
