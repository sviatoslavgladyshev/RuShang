/**
 * User Service
 * Handles user-related database operations including business registration
 * NOTE: This service uses Firebase Firestore and is NOT available in Alibaba Cloud deployment
 */

// Lazy-load Firebase only when needed (for Alibaba Cloud compatibility)
let admin, db;

function getFirebase() {
  if (!admin) {
    try {
      admin = require("firebase-admin");
      if (!admin.apps || admin.apps.length === 0) {
        try {
          admin.initializeApp();
        } catch (initError) {
          admin = null;
          db = null;
          throw new Error("Firebase not configured - services not available in Alibaba Cloud deployment");
        }
      }
      if (admin) {
        db = admin.firestore();
      }
    } catch (e) {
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

const COLLECTION = "users";

class UserService {
  /**
   * Get user by ID
   */
  static async getById(userId) {
    const { db } = getFirebase();
    const doc = await db.collection(COLLECTION).doc(userId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Create or update user profile
   */
  static async upsert(userId, userData) {
    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();
    const existingUser = await this.getById(userId);

    if (existingUser) {
      await db.collection(COLLECTION).doc(userId).update({
        ...userData,
        updatedAt: now,
      });
    } else {
      await db.collection(COLLECTION).doc(userId).set({
        ...userData,
        accountType: userData.accountType || "individual",
        createdAt: now,
        updatedAt: now,
        fcmTokens: [],
        isOnline: false,
        lastSeenAt: now,
      });
    }

    return {id: userId};
  }

  /**
   * Register a new user (individual)
   */
  static async registerIndividual(userId, {email, firstName, lastName, phone, profileImageUrl}) {
    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();

    await db.collection(COLLECTION).doc(userId).set({
      email,
      firstName,
      lastName,
      phone: phone || null,
      profileImageUrl: profileImageUrl || null,
      accountType: "individual",
      isOnline: true,
      lastSeenAt: now,
      fcmTokens: [],
      createdAt: now,
      updatedAt: now,
    });

    return {id: userId, accountType: "individual"};
  }

  /**
   * Register a new business user
   */
  static async registerBusiness(userId, {
    email,
    firstName,
    lastName,
    phone,
    businessName,
    businessCategory,
    businessDescription,
    businessAddress,
    businessPhone,
    businessWebsite,
    businessImage,
  }) {
    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();

    // Create user document
    // For business accounts, save businessName instead of firstName/lastName
    await db.collection(COLLECTION).doc(userId).set({
      email,
      businessName: businessName, // Save business name for business accounts
      phone: phone || null,
      accountType: "business",
      isOnline: true,
      lastSeenAt: now,
      fcmTokens: [],
      createdAt: now,
      updatedAt: now,
    });

    // Create business document
    const businessRef = await db.collection("businesses").add({
      ownerId: userId,
      ownerEmail: email,
      ownerName: `${firstName} ${lastName}`,
      title: businessName,
      category: businessCategory,
      description: businessDescription || "",
      address: businessAddress || null,
      phone: businessPhone || phone || null,
      website: businessWebsite || null,
      image: businessImage || null,
      rating: 0,
      reviewCount: 0,
      isPopular: false,
      isFeatured: false,
      isRecommended: false,
      isActive: true,
      isVerified: false,
      isOnline: true,
      lastSeenAt: now,
      workingHours: null,
      createdAt: now,
      updatedAt: now,
    });

    // Update user with business reference and mark tutorial as completed
    await db.collection(COLLECTION).doc(userId).update({
      businessId: businessRef.id,
      tutorialCompleted: true,
    });

    return {
      id: userId,
      accountType: "business",
      businessId: businessRef.id,
    };
  }

  /**
   * Upgrade individual account to business
   */
  static async upgradeToBusiness(userId, businessData) {
    const { admin, db } = getFirebase();
    const user = await this.getById(userId);
    if (!user) {
      throw new Error("User not found");
    }

    if (user.accountType === "business") {
      throw new Error("User is already a business account");
    }

    const now = admin.firestore.FieldValue.serverTimestamp();

    // Create business document
    const businessRef = await db.collection("businesses").add({
      ownerId: userId,
      ownerEmail: user.email,
      ownerName: `${user.firstName || ""} ${user.lastName || ""}`.trim(),
      title: businessData.businessName,
      category: businessData.businessCategory,
      description: businessData.businessDescription || "",
      address: businessData.businessAddress || null,
      phone: businessData.businessPhone || user.phone || null,
      website: businessData.businessWebsite || null,
      image: businessData.businessImage || null,
      rating: 0,
      reviewCount: 0,
      isPopular: false,
      isFeatured: false,
      isRecommended: false,
      isActive: true,
      isVerified: false,
      isOnline: user.isOnline || false,
      lastSeenAt: now,
      workingHours: null,
      createdAt: now,
      updatedAt: now,
    });

    // Update user to business type
    // For business accounts, save businessName instead of firstName/lastName
    await db.collection(COLLECTION).doc(userId).update({
      accountType: "business",
      businessName: businessData.businessName, // Save business name for business accounts
      businessId: businessRef.id,
      tutorialCompleted: true, // Mark tutorial as completed when upgrading
      updatedAt: now,
    });

    return {
      id: userId,
      accountType: "business",
      businessId: businessRef.id,
    };
  }

  /**
   * Update user profile
   */
  static async update(userId, updateData) {
    const { admin, db } = getFirebase();
    await db.collection(COLLECTION).doc(userId).update({
      ...updateData,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {id: userId};
  }

  /**
   * Get user's business profile
   */
  static async getBusinessProfile(userId) {
    const { db } = getFirebase();
    const snapshot = await db.collection("businesses")
        .where("ownerId", "==", userId)
        .limit(1)
        .get();

    if (snapshot.empty) {
      return null;
    }

    const doc = snapshot.docs[0];
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Check if user is a business owner
   */
  static async isBusiness(userId) {
    const user = await this.getById(userId);
    return user?.accountType === "business";
  }

  // ============= ONLINE STATUS =============

  /**
   * Update user online status
   */
  static async setOnlineStatus(userId, isOnline) {
    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();

    // Update user status
    await db.collection(COLLECTION).doc(userId).update({
      isOnline,
      lastSeenAt: now,
    });

    // Also update business status if user owns a business
    const user = await this.getById(userId);
    if (user?.businessId) {
      await db.collection("businesses").doc(user.businessId).update({
        isOnline,
        lastSeenAt: now,
      });
    }

    return {success: true};
  }

  /**
   * Mark user as online (call on app open)
   */
  static async goOnline(userId) {
    return this.setOnlineStatus(userId, true);
  }

  /**
   * Mark user as offline (call on app close)
   */
  static async goOffline(userId) {
    return this.setOnlineStatus(userId, false);
  }

  /**
   * Update heartbeat (call periodically while app is open)
   */
  static async heartbeat(userId) {
    const { admin, db } = getFirebase();
    const now = admin.firestore.FieldValue.serverTimestamp();

    await db.collection(COLLECTION).doc(userId).update({
      isOnline: true,
      lastSeenAt: now,
    });

    // Also update business
    const user = await this.getById(userId);
    if (user?.businessId) {
      await db.collection("businesses").doc(user.businessId).update({
        isOnline: true,
        lastSeenAt: now,
      });
    }

    return {success: true};
  }

  /**
   * Get online status for a user
   */
  static async getOnlineStatus(userId) {
    const user = await this.getById(userId);
    if (!user) {
      return null;
    }

    return {
      isOnline: user.isOnline || false,
      lastSeenAt: user.lastSeenAt,
    };
  }

  /**
   * Get online status for a business
   */
  static async getBusinessOnlineStatus(businessId) {
    const { db } = getFirebase();
    const doc = await db.collection("businesses").doc(businessId).get();
    if (!doc.exists) {
      return null;
    }

    const business = doc.data();
    return {
      isOnline: business.isOnline || false,
      lastSeenAt: business.lastSeenAt,
    };
  }

  // ============= STATISTICS =============

  /**
   * Get user statistics
   */
  static async getStats(userId) {
    const { db } = getFirebase();
    const [serviceRequests, chats] = await Promise.all([
      db.collection("serviceRequests").where("userId", "==", userId).get(),
      db.collection("chats").where("userId", "==", userId).get(),
    ]);

    const requestsByStatus = {};
    serviceRequests.docs.forEach((doc) => {
      const status = doc.data().status;
      requestsByStatus[status] = (requestsByStatus[status] || 0) + 1;
    });

    return {
      totalRequests: serviceRequests.size,
      requestsByStatus,
      totalChats: chats.size,
    };
  }

  /**
   * Get business owner statistics
   */
  static async getBusinessStats(userId) {
    const { db } = getFirebase();
    const [serviceRequests, chats, reviews, offers] = await Promise.all([
      db.collection("serviceRequests").where("businessOwnerId", "==", userId).get(),
      db.collection("chats").where("businessOwnerId", "==", userId).get(),
      db.collection("reviews").where("businessOwnerId", "==", userId).get(),
      db.collection("businessOffers").where("ownerId", "==", userId).get(),
    ]);

    const requestsByStatus = {};
    serviceRequests.docs.forEach((doc) => {
      const status = doc.data().status;
      requestsByStatus[status] = (requestsByStatus[status] || 0) + 1;
    });

    let totalRating = 0;
    reviews.docs.forEach((doc) => {
      totalRating += doc.data().rating || 0;
    });

    const activeOffers = offers.docs.filter((doc) => doc.data().isActive).length;

    return {
      totalRequests: serviceRequests.size,
      pendingRequests: requestsByStatus.pending || 0,
      requestsByStatus,
      totalChats: chats.size,
      totalReviews: reviews.size,
      averageRating: reviews.size > 0 ? (totalRating / reviews.size).toFixed(1) : 0,
      totalOffers: offers.size,
      activeOffers,
    };
  }
}

module.exports = UserService;
