/**
 * B2B Offer Service
 * Handles partnership and collaboration offers between businesses
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const COLLECTION = "b2bOffers";

// Offer types: partnership, collaboration, wholesale, referral, other
const VALID_OFFER_TYPES = ["partnership", "collaboration", "wholesale", "referral", "service", "other"];

// Status flow: pending -> accepted/rejected/expired
// const VALID_STATUSES = ["pending", "accepted", "rejected", "expired", "cancelled"];

class B2BOfferService {
  /**
   * Create a new B2B offer
   */
  static async create(offerData, userId) {
    const {
      targetBusinessId,
      senderBusinessId,
      offerType,
      title,
      description,
      terms,
      proposedValue,
      currency,
      validUntil,
    } = offerData;

    if (!targetBusinessId || !senderBusinessId) {
      throw new Error("Both targetBusinessId and senderBusinessId are required");
    }

    if (!VALID_OFFER_TYPES.includes(offerType)) {
      throw new Error(`Invalid offer type. Must be one of: ${VALID_OFFER_TYPES.join(", ")}`);
    }

    // Get sender business details
    const senderBusinessDoc = await db.collection("businesses").doc(senderBusinessId).get();
    if (!senderBusinessDoc.exists) {
      throw new Error("Sender business not found");
    }
    const senderBusiness = senderBusinessDoc.data();

    // Verify user owns the sender business
    if (senderBusiness.ownerId !== userId) {
      throw new Error("You can only send offers from businesses you own");
    }

    // Get target business details
    const targetBusinessDoc = await db.collection("businesses").doc(targetBusinessId).get();
    if (!targetBusinessDoc.exists) {
      throw new Error("Target business not found");
    }
    const targetBusiness = targetBusinessDoc.data();

    const now = admin.firestore.FieldValue.serverTimestamp();

    const offer = {
      // Sender business info
      senderBusinessId,
      senderBusinessName: senderBusiness.title,
      senderBusinessImage: senderBusiness.image || null,
      senderBusinessOwnerId: senderBusiness.ownerId || userId,

      // Target business info
      targetBusinessId,
      targetBusinessName: targetBusiness.title,
      targetBusinessImage: targetBusiness.image || null,
      targetBusinessOwnerId: targetBusiness.ownerId,

      // Offer details
      offerType,
      title: title || `${offerType.charAt(0).toUpperCase() + offerType.slice(1)} Offer`,
      description: description || null,
      terms: terms || null,
      proposedValue: proposedValue || null,
      currency: currency || "CNY",
      validUntil: validUntil || null,

      // Status
      status: "pending",
      statusHistory: [{
        status: "pending",
        timestamp: new Date().toISOString(),
        note: "Offer created",
      }],

      // Response
      responseMessage: null,
      respondedAt: null,

      // Timestamps
      createdAt: now,
      updatedAt: now,
    };

    // Create the offer
    const docRef = await db.collection(COLLECTION).add(offer);

    // Also store in both businesses' offers subcollections
    const batch = db.batch();

    // Sender's outgoing offers
    batch.set(
        db.collection("businesses").doc(senderBusinessId).collection("b2bOffers").doc(docRef.id),
        {...offer, offerId: docRef.id, direction: "outgoing"},
    );

    // Target's incoming offers
    batch.set(
        db.collection("businesses").doc(targetBusinessId).collection("b2bOffers").doc(docRef.id),
        {...offer, offerId: docRef.id, direction: "incoming"},
    );

    await batch.commit();

    return {id: docRef.id, ...offer};
  }

  /**
   * Get offer by ID
   */
  static async getById(offerId) {
    const doc = await db.collection(COLLECTION).doc(offerId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Get offers for a business (incoming or outgoing)
   */
  static async getByBusiness(businessId, direction = "all", status = null) {
    const offers = [];

    if (direction === "all" || direction === "incoming") {
      let query = db.collection(COLLECTION)
          .where("targetBusinessId", "==", businessId);
      if (status) {
        query = query.where("status", "==", status);
      }
      const snapshot = await query.orderBy("createdAt", "desc").get();
      snapshot.docs.forEach((doc) => {
        offers.push({id: doc.id, ...doc.data(), direction: "incoming"});
      });
    }

    if (direction === "all" || direction === "outgoing") {
      let query = db.collection(COLLECTION)
          .where("senderBusinessId", "==", businessId);
      if (status) {
        query = query.where("status", "==", status);
      }
      const snapshot = await query.orderBy("createdAt", "desc").get();
      snapshot.docs.forEach((doc) => {
        offers.push({id: doc.id, ...doc.data(), direction: "outgoing"});
      });
    }

    // Sort combined results by createdAt
    return offers.sort((a, b) => {
      const aTime = a.createdAt?.toDate?.() || new Date(0);
      const bTime = b.createdAt?.toDate?.() || new Date(0);
      return bTime - aTime;
    });
  }

  /**
   * Get offers for a user (all businesses they own)
   */
  static async getByUser(userId, status = null) {
    const offers = [];

    // Get incoming offers (where user owns target business)
    let incomingQuery = db.collection(COLLECTION)
        .where("targetBusinessOwnerId", "==", userId);
    if (status) {
      incomingQuery = incomingQuery.where("status", "==", status);
    }
    const incomingSnapshot = await incomingQuery.orderBy("createdAt", "desc").get();
    incomingSnapshot.docs.forEach((doc) => {
      offers.push({id: doc.id, ...doc.data(), direction: "incoming"});
    });

    // Get outgoing offers (where user owns sender business)
    let outgoingQuery = db.collection(COLLECTION)
        .where("senderBusinessOwnerId", "==", userId);
    if (status) {
      outgoingQuery = outgoingQuery.where("status", "==", status);
    }
    const outgoingSnapshot = await outgoingQuery.orderBy("createdAt", "desc").get();
    outgoingSnapshot.docs.forEach((doc) => {
      offers.push({id: doc.id, ...doc.data(), direction: "outgoing"});
    });

    // Sort combined results by createdAt
    return offers.sort((a, b) => {
      const aTime = a.createdAt?.toDate?.() || new Date(0);
      const bTime = b.createdAt?.toDate?.() || new Date(0);
      return bTime - aTime;
    });
  }

  /**
   * Accept an offer
   */
  static async accept(offerId, userId, responseMessage = null) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }

    // Verify user owns the target business
    if (offer.targetBusinessOwnerId !== userId) {
      throw new Error("Only the target business owner can accept this offer");
    }

    if (offer.status !== "pending") {
      throw new Error(`Cannot accept offer with status: ${offer.status}`);
    }

    const now = admin.firestore.FieldValue.serverTimestamp();
    const updateData = {
      status: "accepted",
      statusHistory: admin.firestore.FieldValue.arrayUnion({
        status: "accepted",
        timestamp: new Date().toISOString(),
        note: responseMessage || "Offer accepted",
      }),
      responseMessage,
      respondedAt: now,
      updatedAt: now,
    };

    await db.collection(COLLECTION).doc(offerId).update(updateData);

    // Update subcollection copies
    const batch = db.batch();
    batch.update(
        db.collection("businesses").doc(offer.senderBusinessId).collection("b2bOffers").doc(offerId),
        updateData,
    );
    batch.update(
        db.collection("businesses").doc(offer.targetBusinessId).collection("b2bOffers").doc(offerId),
        updateData,
    );
    await batch.commit();

    return {id: offerId, status: "accepted"};
  }

  /**
   * Reject an offer
   */
  static async reject(offerId, userId, responseMessage = null) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }

    if (offer.targetBusinessOwnerId !== userId) {
      throw new Error("Only the target business owner can reject this offer");
    }

    if (offer.status !== "pending") {
      throw new Error(`Cannot reject offer with status: ${offer.status}`);
    }

    const now = admin.firestore.FieldValue.serverTimestamp();
    const updateData = {
      status: "rejected",
      statusHistory: admin.firestore.FieldValue.arrayUnion({
        status: "rejected",
        timestamp: new Date().toISOString(),
        note: responseMessage || "Offer rejected",
      }),
      responseMessage,
      respondedAt: now,
      updatedAt: now,
    };

    await db.collection(COLLECTION).doc(offerId).update(updateData);

    // Update subcollection copies
    const batch = db.batch();
    batch.update(
        db.collection("businesses").doc(offer.senderBusinessId).collection("b2bOffers").doc(offerId),
        updateData,
    );
    batch.update(
        db.collection("businesses").doc(offer.targetBusinessId).collection("b2bOffers").doc(offerId),
        updateData,
    );
    await batch.commit();

    return {id: offerId, status: "rejected"};
  }

  /**
   * Cancel an offer (by sender)
   */
  static async cancel(offerId, userId, reason = null) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }

    if (offer.senderBusinessOwnerId !== userId) {
      throw new Error("Only the sender can cancel this offer");
    }

    if (offer.status !== "pending") {
      throw new Error(`Cannot cancel offer with status: ${offer.status}`);
    }

    const now = admin.firestore.FieldValue.serverTimestamp();
    const updateData = {
      status: "cancelled",
      statusHistory: admin.firestore.FieldValue.arrayUnion({
        status: "cancelled",
        timestamp: new Date().toISOString(),
        note: reason || "Offer cancelled by sender",
      }),
      updatedAt: now,
    };

    await db.collection(COLLECTION).doc(offerId).update(updateData);

    // Update subcollection copies
    const batch = db.batch();
    batch.update(
        db.collection("businesses").doc(offer.senderBusinessId).collection("b2bOffers").doc(offerId),
        updateData,
    );
    batch.update(
        db.collection("businesses").doc(offer.targetBusinessId).collection("b2bOffers").doc(offerId),
        updateData,
    );
    await batch.commit();

    return {id: offerId, status: "cancelled"};
  }

  /**
   * Get pending offer count for a user
   */
  static async getPendingCount(userId) {
    const snapshot = await db.collection(COLLECTION)
        .where("targetBusinessOwnerId", "==", userId)
        .where("status", "==", "pending")
        .get();

    return {pendingCount: snapshot.size};
  }
}

module.exports = B2BOfferService;

