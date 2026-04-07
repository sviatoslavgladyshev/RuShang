const {onRequest} = require("firebase-functions/v2/https");
const {
  asyncHandler,
  collections,
  createFirebaseHttpApp,
  requireAuth,
} = require("@rushang/shared-backend-core");

const app = createFirebaseHttpApp();

app.use("/business", requireAuth);

app.get("/business/dashboard", asyncHandler(async (req, res) => {
  const businessSnapshot = await collections.businesses()
      .where("ownerId", "==", req.user.uid)
      .get();
  const offerSnapshot = await collections.businessOffers()
      .where("ownerId", "==", req.user.uid)
      .get();
  const requestSnapshot = await collections.serviceRequests()
      .where("businessOwnerId", "==", req.user.uid)
      .get();

  const businesses = businessSnapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  const offers = offerSnapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  const requests = requestSnapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));

  const completedRequests = requests
      .filter((item) => item.status === "completed")
      .length;
  const totalReviews = businesses
      .reduce((sum, item) => sum + (item.reviewCount || 0), 0);

  res.json({
    success: true,
    data: {
      businessCount: businesses.length,
      offerCount: offers.length,
      requestCount: requests.length,
      completedRequests,
      totalReviews,
    },
  });
}));

app.get("/business/offers", asyncHandler(async (req, res) => {
  const snapshot = await collections.businessOffers()
      .where("ownerId", "==", req.user.uid)
      .get();

  const items = snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  res.json({success: true, data: items});
}));

app.get("/business/requests", asyncHandler(async (req, res) => {
  const snapshot = await collections.serviceRequests()
      .where("businessOwnerId", "==", req.user.uid)
      .get();

  const items = snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  res.json({success: true, data: items});
}));

app.get("/business/partnerships", asyncHandler(async (req, res) => {
  const ownBusinesses = await collections.businesses()
      .where("ownerId", "==", req.user.uid)
      .get();
  const ownBusinessIds = new Set(ownBusinesses.docs.map((doc) => doc.id));
  const allBusinesses = await collections.businesses().limit(50).get();

  const suggestions = allBusinesses.docs
      .filter((doc) => !ownBusinessIds.has(doc.id))
      .map((doc) => ({id: doc.id, ...doc.data()}));

  res.json({success: true, data: suggestions});
}));

exports.businessApi = onRequest({region: "asia-east2"}, app);
