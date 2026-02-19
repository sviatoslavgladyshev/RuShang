/**
 * Business Service
 * Handles all business-related database operations
 */

// Lazy-load Firebase only when needed (for Alibaba Cloud compatibility)
// Don't load Firebase at module load time - only load when methods are called
let admin, db;

function getFirebase() {
  if (!admin) {
    try {
      admin = require("firebase-admin");
      // Try to initialize if not already initialized
      if (!admin.apps || admin.apps.length === 0) {
        try {
          admin.initializeApp();
        } catch (initError) {
          // Firebase not configured - this is OK for Alibaba Cloud
          admin = null;
          db = null;
          throw new Error("Firebase not configured - services not available in Alibaba Cloud deployment");
        }
      }
      if (admin) {
        db = admin.firestore();
      }
    } catch (e) {
      // Firebase not available (Alibaba Cloud deployment)
      admin = null;
      db = null;
      throw new Error("Firebase services not available in Alibaba Cloud deployment");
    }
  }
  if (!admin || !db) {
    throw new Error("Firebase services not available in Alibaba Cloud deployment");
  }
  return { admin, db };
}

const COLLECTION = "businesses";

class BusinessService {
  /**
   * Get all businesses with optional filters
   */
  static async getAll({category, isPopular, isFeatured, isRecommended, limit = 50} = {}) {
    const { db } = getFirebase();
    let query = db.collection(COLLECTION);

    if (category) {
      query = query.where("category", "==", category);
    }
    if (isPopular !== undefined) {
      query = query.where("isPopular", "==", isPopular);
    }
    if (isFeatured !== undefined) {
      query = query.where("isFeatured", "==", isFeatured);
    }
    if (isRecommended !== undefined) {
      query = query.where("isRecommended", "==", isRecommended);
    }

    query = query.orderBy("rating", "desc").limit(limit);

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get a single business by ID
   */
  static async getById(businessId) {
    const { db } = getFirebase();
    const doc = await db.collection(COLLECTION).doc(businessId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Create a new business/product/service
   * Saves to both businesses collection and users/{userId}/businesses subcollection
   */
  static async create(businessData, ownerId) {
    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();

    // Create in businesses collection
    const docRef = await db.collection(COLLECTION).add({
      ...businessData,
      ownerId,
      rating: 0,
      reviewCount: 0,
      isPopular: false,
      isFeatured: false,
      isRecommended: false,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    });

    // Also save to users/{userId}/businesses subcollection
    await db.collection("users")
        .doc(ownerId)
        .collection("businesses")
        .doc(docRef.id)
        .set({
          ...businessData,
          ownerId,
          rating: 0,
          reviewCount: 0,
          isPopular: false,
          isFeatured: false,
          isRecommended: false,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        });

    return {id: docRef.id};
  }

  /**
   * Update a business
   */
  static async update(businessId, updateData, ownerId) {
    const business = await this.getById(businessId);
    if (!business) {
      throw new Error("Business not found");
    }
    if (business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    await db.collection(COLLECTION).doc(businessId).update({
      ...updateData,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {id: businessId};
  }

  /**
   * Delete a business
   */
  static async delete(businessId, ownerId) {
    const business = await this.getById(businessId);
    if (!business) {
      throw new Error("Business not found");
    }
    if (business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { db } = getFirebase();
    await db.collection(COLLECTION).doc(businessId).delete();
    return {success: true};
  }

  /**
   * Search businesses by query
   */
  static async search(query, limit = 20) {
    const { db } = getFirebase();
    const snapshot = await db.collection(COLLECTION)
        .where("isActive", "==", true)
        .get();

    const lowerQuery = query.toLowerCase();
    return snapshot.docs
        .map((doc) => ({id: doc.id, ...doc.data()}))
        .filter((business) =>
          business.title?.toLowerCase().includes(lowerQuery) ||
        business.description?.toLowerCase().includes(lowerQuery) ||
        business.category?.toLowerCase().includes(lowerQuery),
        )
        .slice(0, limit);
  }

  /**
   * Get businesses owned by a user
   */
  static async getByOwner(ownerId) {
    const { db } = getFirebase();
    const snapshot = await db.collection(COLLECTION)
        .where("ownerId", "==", ownerId)
        .orderBy("createdAt", "desc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Update business rating based on reviews
   */
  static async updateRating(businessId) {
    const { admin, db } = getFirebase();
    const reviewsSnapshot = await db.collection("reviews")
        .where("businessId", "==", businessId)
        .get();

    if (reviewsSnapshot.empty) return;

    const ratings = reviewsSnapshot.docs.map((doc) => doc.data().rating);
    const averageRating = ratings.reduce((a, b) => a + b, 0) / ratings.length;

    await db.collection(COLLECTION).doc(businessId).update({
      rating: Math.round(averageRating * 10) / 10,
      reviewCount: ratings.length,
    });
  }

  /**
   * Get business services
   */
  static async getServices(businessId) {
    const { db } = getFirebase();
    const snapshot = await db.collection(COLLECTION)
        .doc(businessId)
        .collection("services")
        .orderBy("order", "asc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Add a service to a business
   */
  static async addService(businessId, serviceData, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    const docRef = await db.collection(COLLECTION)
        .doc(businessId)
        .collection("services")
        .add({
          ...serviceData,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

    return {id: docRef.id};
  }

  /**
   * Update a service
   */
  static async updateService(businessId, serviceId, serviceData, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    await db.collection(COLLECTION)
        .doc(businessId)
        .collection("services")
        .doc(serviceId)
        .update({
          ...serviceData,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

    return {id: serviceId};
  }

  /**
   * Delete a service
   */
  static async deleteService(businessId, serviceId, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { db } = getFirebase();
    await db.collection(COLLECTION)
        .doc(businessId)
        .collection("services")
        .doc(serviceId)
        .delete();

    return {success: true};
  }

  /**
   * Post an update/announcement for the business
   */
  static async postUpdate(businessId, updateData, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();

    const docRef = await db.collection(COLLECTION)
        .doc(businessId)
        .collection("posts")
        .add({
          ...updateData,
          type: updateData.type || "announcement", // announcement, update, news, event
          likes: 0,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        });

    return {id: docRef.id};
  }

  /**
   * Get business posts/updates
   */
  static async getPosts(businessId, {limit = 20} = {}) {
    const { db } = getFirebase();
    const snapshot = await db.collection(COLLECTION)
        .doc(businessId)
        .collection("posts")
        .where("isActive", "==", true)
        .orderBy("createdAt", "desc")
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Delete a post
   */
  static async deletePost(businessId, postId, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    await db.collection(COLLECTION)
        .doc(businessId)
        .collection("posts")
        .doc(postId)
        .update({
          isActive: false,
          deletedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

    return {success: true};
  }

  /**
   * Update working hours
   */
  static async updateWorkingHours(businessId, workingHours, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    await db.collection(COLLECTION).doc(businessId).update({
      workingHours,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {success: true};
  }

  /**
   * Add business photos
   */
  static async addPhoto(businessId, photoUrl, caption, ownerId) {
    const business = await this.getById(businessId);
    if (!business || business.ownerId !== ownerId) {
      throw new Error("Unauthorized");
    }

    const { admin, db } = getFirebase();
    const docRef = await db.collection(COLLECTION)
        .doc(businessId)
        .collection("photos")
        .add({
          url: photoUrl,
          caption: caption || null,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

    return {id: docRef.id};
  }

  /**
   * Get business photos
   */
  static async getPhotos(businessId) {
    const { db } = getFirebase();
    const snapshot = await db.collection(COLLECTION)
        .doc(businessId)
        .collection("photos")
        .orderBy("createdAt", "desc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get dashboard data for business owner
   */
  static async getDashboard(ownerId) {
    const { db } = getFirebase();
    const businessSnapshot = await db.collection(COLLECTION)
        .where("ownerId", "==", ownerId)
        .limit(1)
        .get();

    if (businessSnapshot.empty) {
      throw new Error("No business found");
    }

    const business = {id: businessSnapshot.docs[0].id, ...businessSnapshot.docs[0].data()};

    // Get counts in parallel
    const [services, posts, photos, pendingRequests, activeChats, offers] = await Promise.all([
      db.collection(COLLECTION).doc(business.id).collection("services").get(),
      db.collection(COLLECTION).doc(business.id).collection("posts").where("isActive", "==", true).get(),
      db.collection(COLLECTION).doc(business.id).collection("photos").get(),
      db.collection("serviceRequests").where("businessId", "==", business.id).where("status", "==", "pending").get(),
      db.collection("chats").where("businessId", "==", business.id).where("isActive", "==", true).get(),
      db.collection("businessOffers").where("businessId", "==", business.id).where("isActive", "==", true).get(),
    ]);

    return {
      business,
      stats: {
        servicesCount: services.size,
        postsCount: posts.size,
        photosCount: photos.size,
        pendingRequestsCount: pendingRequests.size,
        activeChatsCount: activeChats.size,
        activeOffersCount: offers.size,
        rating: business.rating || 0,
        reviewCount: business.reviewCount || 0,
      },
    };
  }
}

module.exports = BusinessService;

