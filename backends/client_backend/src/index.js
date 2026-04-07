const {onRequest} = require("firebase-functions/v2/https");
const {
  asyncHandler,
  collections,
  createFirebaseHttpApp,
  requireAuth,
} = require("@rushang/shared-backend-core");

const app = createFirebaseHttpApp();

app.use("/client", requireAuth);

app.get("/client/profile", asyncHandler(async (req, res) => {
  const userDoc = await collections.users().doc(req.user.uid).get();
  const bookingSnapshot = await collections.serviceRequests()
      .where("userId", "==", req.user.uid)
      .get();
  const unreadNotifications = await collections.notifications()
      .where("recipientId", "==", req.user.uid)
      .where("read", "==", false)
      .get();

  res.json({
    success: true,
    data: {
      id: req.user.uid,
      ...userDoc.data(),
      bookingCount: bookingSnapshot.size,
      unreadNotifications: unreadNotifications.size,
    },
  });
}));

app.get("/client/recommendations", asyncHandler(async (req, res) => {
  const limit = Number.parseInt(req.query.limit, 10) || 12;
  const snapshot = await collections.businesses()
      .where("isRecommended", "==", true)
      .limit(limit)
      .get();

  const items = snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  res.json({success: true, data: items});
}));

app.get("/client/bookings", asyncHandler(async (req, res) => {
  const snapshot = await collections.serviceRequests()
      .where("userId", "==", req.user.uid)
      .get();

  const items = snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  res.json({success: true, data: items});
}));

exports.clientApi = onRequest({region: "asia-east2"}, app);
