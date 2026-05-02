const admin = require('firebase-admin');

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const auth = admin.auth();
const storage = admin.storage();

const collections = {
  users: () => db.collection('users'),
  businesses: () => db.collection('businesses'),
  businessServices: () => db.collection('businessServices'),
  bookings: () => db.collection('bookings'),
  coupons: () => db.collection('coupons'),
  couponRedemptions: () => db.collection('couponRedemptions'),
  businessConnections: () => db.collection('businessConnections'),
  favorites: () => db.collection('favorites'),
  availabilitySchedules: () => db.collection('availabilitySchedules'),
  availabilitySlots: () => db.collection('availabilitySlots'),
  serviceRequests: () => db.collection('serviceRequests'),
  businessOffers: () => db.collection('businessOffers'),
  b2bOffers: () => db.collection('b2bOffers'),
  chats: () => db.collection('chats'),
  notifications: () => db.collection('notifications'),
};

module.exports = {
  admin,
  auth,
  db,
  storage,
  collections,
};
