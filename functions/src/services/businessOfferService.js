/**
 * Business Offer Service
 * Handles special offers posted by businesses
 */

const admin = require("firebase-admin");
const db = admin.firestore();
const UserService = require("./userService");

const COLLECTION = "businessOffers";

class BusinessOfferService {
  /**
   * Create a new offer
   */
  static async create(offerData, ownerId) {
    console.log(`[BusinessOfferService] Creating offer for ownerId: ${ownerId}`);

    // Verify user is a business account
    const isBusiness = await UserService.isBusiness(ownerId);
    if (!isBusiness) {
      console.error(`[BusinessOfferService] User ${ownerId} is not a business account`);
      throw new Error("Only business accounts can create offers");
    }

    // Verify user owns a business
    const businessSnapshot = await db.collection("businesses")
        .where("ownerId", "==", ownerId)
        .limit(1)
        .get();

    if (businessSnapshot.empty) {
      console.error(`[BusinessOfferService] No business found for ownerId: ${ownerId}`);
      throw new Error("No business found for this user");
    }

    const business = businessSnapshot.docs[0];
    const businessData = business.data();
    console.log(`[BusinessOfferService] Found business: ${business.id}, ` +
        `ownerId: ${businessData.ownerId}`);

    const now = admin.firestore.FieldValue.serverTimestamp();

    const offer = {
      ...offerData,
      ownerId,
      businessId: business.id,
      businessName: businessData.title,
      businessImage: businessData.image,
      businessCategory: businessData.category,
      views: 0,
      clicks: 0,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    };

    // Set expiration date if provided (or default to 30 days)
    if (offerData.expiresAt) {
      offer.expiresAt = admin.firestore.Timestamp.fromDate(new Date(offerData.expiresAt));
    } else {
      const expirationDate = new Date();
      expirationDate.setDate(expirationDate.getDate() + 30);
      offer.expiresAt = admin.firestore.Timestamp.fromDate(expirationDate);
    }

    console.log(`[BusinessOfferService] Creating offer with ownerId: ` +
        `${offer.ownerId}, businessId: ${offer.businessId}`);
    const docRef = await db.collection(COLLECTION).add(offer);
    console.log(`[BusinessOfferService] Offer created with ID: ${docRef.id}`);

    return {id: docRef.id, ...offer};
  }

  /**
   * Get all active offers
   */
  static async getActiveOffers({category, limit = 20} = {}) {
    let query = db.collection(COLLECTION)
        .where("isActive", "==", true)
        .where("expiresAt", ">", admin.firestore.Timestamp.now())
        .orderBy("expiresAt", "asc")
        .orderBy("createdAt", "desc");

    if (category) {
      query = query.where("businessCategory", "==", category);
    }

    query = query.limit(limit);

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get offers by business
   */
  static async getByBusiness(businessId, {activeOnly = false} = {}) {
    let query = db.collection(COLLECTION)
        .where("businessId", "==", businessId)
        .orderBy("createdAt", "desc");

    if (activeOnly) {
      query = query.where("isActive", "==", true);
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get offers by owner
   */
  static async getByOwner(ownerId, {activeOnly = false} = {}) {
    try {
      console.log(`[BusinessOfferService] Getting offers for ownerId: ${ownerId}, ` +
          `activeOnly: ${activeOnly}`);

      const query = db.collection(COLLECTION)
          .where("ownerId", "==", ownerId)
          .orderBy("createdAt", "desc");

      const snapshot = await query.get();
      console.log(`[BusinessOfferService] Found ${snapshot.size} offers for ` +
          `ownerId: ${ownerId}`);

      let offers = snapshot.docs.map((doc) => {
        const data = doc.data();
        return {id: doc.id, ...data};
      });

      if (activeOnly) {
        const now = new Date();
        offers = offers.filter((offer) =>
          offer.isActive &&
          offer.expiresAt &&
          offer.expiresAt.toDate() > now,
        );
        console.log(`[BusinessOfferService] Filtered to ${offers.length} active offers`);
      }

      return offers;
    } catch (error) {
      console.error(`[BusinessOfferService] Error getting offers for ownerId ${ownerId}:`, error);
      // If orderBy fails, try without it
      if (error.code === 9 || error.message?.includes("index")) {
        console.log(`[BusinessOfferService] Retrying query without orderBy`);
        try {
          const query = db.collection(COLLECTION)
              .where("ownerId", "==", ownerId);
          const snapshot = await query.get();
          const offers = snapshot.docs.map((doc) => {
            const data = doc.data();
            return {id: doc.id, ...data};
          });
          // Sort manually by createdAt
          offers.sort((a, b) => {
            const aTime = a.createdAt?.toDate?.() || new Date(0);
            const bTime = b.createdAt?.toDate?.() || new Date(0);
            return bTime - aTime;
          });
          return offers;
        } catch (retryError) {
          console.error(`[BusinessOfferService] Retry also failed:`, retryError);
          throw retryError;
        }
      }
      throw error;
    }
  }

  /**
   * Get a single offer by ID
   */
  static async getById(offerId) {
    const doc = await db.collection(COLLECTION).doc(offerId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Update an offer
   */
  static async update(offerId, updateData, ownerId) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }
    if (offer.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const updates = {
      ...updateData,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Convert expiration date if provided
    if (updateData.expiresAt) {
      updates.expiresAt = admin.firestore.Timestamp.fromDate(new Date(updateData.expiresAt));
    }

    await db.collection(COLLECTION).doc(offerId).update(updates);
    return {id: offerId};
  }

  /**
   * Deactivate an offer
   */
  static async deactivate(offerId, ownerId) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }
    if (offer.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    await db.collection(COLLECTION).doc(offerId).update({
      isActive: false,
      deactivatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {success: true};
  }

  /**
   * Reactivate an offer
   */
  static async reactivate(offerId, ownerId, {newExpirationDate} = {}) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }
    if (offer.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const updates = {
      isActive: true,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    // Update expiration date
    if (newExpirationDate) {
      updates.expiresAt = admin.firestore.Timestamp.fromDate(new Date(newExpirationDate));
    } else {
      // Extend by 30 days from now
      const expirationDate = new Date();
      expirationDate.setDate(expirationDate.getDate() + 30);
      updates.expiresAt = admin.firestore.Timestamp.fromDate(expirationDate);
    }

    await db.collection(COLLECTION).doc(offerId).update(updates);

    return {success: true};
  }

  /**
   * Delete an offer
   */
  static async delete(offerId, ownerId) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }
    if (offer.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    await db.collection(COLLECTION).doc(offerId).delete();
    return {success: true};
  }

  /**
   * Increment view count
   */
  static async incrementViews(offerId) {
    await db.collection(COLLECTION).doc(offerId).update({
      views: admin.firestore.FieldValue.increment(1),
    });
    return {success: true};
  }

  /**
   * Increment click count
   */
  static async incrementClicks(offerId) {
    await db.collection(COLLECTION).doc(offerId).update({
      clicks: admin.firestore.FieldValue.increment(1),
    });
    return {success: true};
  }

  /**
   * Get offer statistics
   */
  static async getStats(offerId, ownerId) {
    const offer = await this.getById(offerId);
    if (!offer) {
      throw new Error("Offer not found");
    }
    if (offer.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    return {
      views: offer.views || 0,
      clicks: offer.clicks || 0,
      clickRate: offer.views > 0 ? ((offer.clicks / offer.views) * 100).toFixed(2) : 0,
      isActive: offer.isActive,
      expiresAt: offer.expiresAt,
      daysRemaining: offer.expiresAt ?
        Math.max(0, Math.ceil((offer.expiresAt.toDate() - new Date()) / (1000 * 60 * 60 * 24))) : 0,
    };
  }
}

module.exports = BusinessOfferService;

