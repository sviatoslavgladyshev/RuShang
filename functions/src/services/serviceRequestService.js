/**
 * Service Request Service
 * Handles service requests/bookings/orders between users and businesses
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const COLLECTION = "serviceRequests";

// Status flow: pending -> accepted/rejected -> in_progress -> completed/cancelled
const VALID_STATUSES = ["pending", "accepted", "rejected", "in_progress", "completed", "cancelled"];

class ServiceRequestService {
  /**
   * Create a new service request
   */
  static async create(requestData, userId) {
    const {businessId, serviceId, serviceName, description, preferredDate, preferredTime, contactInfo} = requestData;

    // Get business details
    const businessDoc = await db.collection("businesses").doc(businessId).get();
    if (!businessDoc.exists) {
      throw new Error("Business not found");
    }
    const business = businessDoc.data();

    // Get user details
    const userDoc = await db.collection("users").doc(userId).get();
    const user = userDoc.exists ? userDoc.data() : {};

    const now = admin.firestore.FieldValue.serverTimestamp();

    const serviceRequest = {
      // Request info
      businessId,
      businessOwnerId: business.ownerId,
      businessName: business.title,
      businessImage: business.image,

      // Service info
      serviceId: serviceId || null,
      serviceName: serviceName || "General Inquiry",
      description,

      // User info
      userId,
      userName: user.firstName || user.name || "User",
      userEmail: user.email || contactInfo?.email,
      userPhone: contactInfo?.phone || user.phone,
      userImage: user.profileImageUrl || null,

      // Scheduling
      preferredDate: preferredDate || null,
      preferredTime: preferredTime || null,
      scheduledDate: null,
      scheduledTime: null,

      // Status
      status: "pending",
      statusHistory: [{
        status: "pending",
        timestamp: new Date().toISOString(),
        note: "Request created",
      }],

      // Pricing
      estimatedPrice: null,
      finalPrice: null,
      currency: "CNY",

      // Notes
      userNotes: description,
      businessNotes: null,

      // Timestamps
      createdAt: now,
      updatedAt: now,
      acceptedAt: null,
      completedAt: null,
    };

    const docRef = await db.collection(COLLECTION).add(serviceRequest);
    return {id: docRef.id, ...serviceRequest};
  }

  /**
   * Get a service request by ID
   */
  static async getById(requestId) {
    const doc = await db.collection(COLLECTION).doc(requestId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Get service requests for a user
   */
  static async getByUser(userId, status = null) {
    let query = db.collection(COLLECTION)
        .where("userId", "==", userId)
        .orderBy("createdAt", "desc");

    if (status) {
      query = query.where("status", "==", status);
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get service requests for a business owner
   */
  static async getByBusinessOwner(businessOwnerId, status = null) {
    let query = db.collection(COLLECTION)
        .where("businessOwnerId", "==", businessOwnerId)
        .orderBy("createdAt", "desc");

    if (status) {
      query = query.where("status", "==", status);
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get service requests for a specific business
   */
  static async getByBusiness(businessId, status = null) {
    let query = db.collection(COLLECTION)
        .where("businessId", "==", businessId)
        .orderBy("createdAt", "desc");

    if (status) {
      query = query.where("status", "==", status);
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Update service request status
   */
  static async updateStatus(requestId, newStatus, updaterId, note = null, additionalData = {}) {
    if (!VALID_STATUSES.includes(newStatus)) {
      throw new Error(`Invalid status: ${newStatus}`);
    }

    const request = await this.getById(requestId);
    if (!request) {
      throw new Error("Service request not found");
    }

    // Verify authorization
    if (request.userId !== updaterId && request.businessOwnerId !== updaterId) {
      throw new Error("Unauthorized");
    }

    // Validate status transitions
    const currentStatus = request.status;
    const validTransitions = {
      pending: ["accepted", "rejected", "cancelled"],
      accepted: ["in_progress", "cancelled"],
      in_progress: ["completed", "cancelled"],
      rejected: [],
      completed: [],
      cancelled: [],
    };

    if (!validTransitions[currentStatus]?.includes(newStatus)) {
      throw new Error(`Cannot transition from ${currentStatus} to ${newStatus}`);
    }

    const now = admin.firestore.FieldValue.serverTimestamp();
    const statusUpdate = {
      status: newStatus,
      timestamp: new Date().toISOString(),
      updatedBy: updaterId,
      note: note || `Status changed to ${newStatus}`,
    };

    const updateData = {
      status: newStatus,
      statusHistory: admin.firestore.FieldValue.arrayUnion(statusUpdate),
      updatedAt: now,
      ...additionalData,
    };

    // Set specific timestamps
    if (newStatus === "accepted") {
      updateData.acceptedAt = now;
    } else if (newStatus === "completed") {
      updateData.completedAt = now;
    }

    await db.collection(COLLECTION).doc(requestId).update(updateData);
    return {id: requestId, status: newStatus};
  }

  /**
   * Accept a service request (business only)
   */
  static async accept(requestId, businessOwnerId, {estimatedPrice, scheduledDate, scheduledTime, businessNotes} = {}) {
    const request = await this.getById(requestId);
    if (!request || request.businessOwnerId !== businessOwnerId) {
      throw new Error("Unauthorized");
    }

    return this.updateStatus(requestId, "accepted", businessOwnerId, "Request accepted by business", {
      estimatedPrice,
      scheduledDate,
      scheduledTime,
      businessNotes,
    });
  }

  /**
   * Reject a service request (business only)
   */
  static async reject(requestId, businessOwnerId, reason = null) {
    const request = await this.getById(requestId);
    if (!request || request.businessOwnerId !== businessOwnerId) {
      throw new Error("Unauthorized");
    }

    return this.updateStatus(requestId, "rejected", businessOwnerId, reason || "Request rejected");
  }

  /**
   * Cancel a service request (user or business)
   */
  static async cancel(requestId, cancellerId, reason = null) {
    return this.updateStatus(requestId, "cancelled", cancellerId, reason || "Request cancelled");
  }

  /**
   * Mark as in progress (business only)
   */
  static async startProgress(requestId, businessOwnerId, note = null) {
    const request = await this.getById(requestId);
    if (!request || request.businessOwnerId !== businessOwnerId) {
      throw new Error("Unauthorized");
    }

    return this.updateStatus(requestId, "in_progress", businessOwnerId, note || "Service in progress");
  }

  /**
   * Complete a service request (business only)
   */
  static async complete(requestId, businessOwnerId, {finalPrice, completionNotes} = {}) {
    const request = await this.getById(requestId);
    if (!request || request.businessOwnerId !== businessOwnerId) {
      throw new Error("Unauthorized");
    }

    return this.updateStatus(requestId, "completed", businessOwnerId, completionNotes || "Service completed", {
      finalPrice: finalPrice || request.estimatedPrice,
    });
  }

  /**
   * Get pending requests count for a business owner
   */
  static async getPendingCount(businessOwnerId) {
    const snapshot = await db.collection(COLLECTION)
        .where("businessOwnerId", "==", businessOwnerId)
        .where("status", "==", "pending")
        .get();

    return {pendingCount: snapshot.size};
  }

  /**
   * Add a message/note to a service request
   */
  static async addNote(requestId, userId, note, isInternal = false) {
    const request = await this.getById(requestId);
    if (!request) {
      throw new Error("Service request not found");
    }

    if (request.userId !== userId && request.businessOwnerId !== userId) {
      throw new Error("Unauthorized");
    }

    const noteEntry = {
      text: note,
      author: userId,
      isInternal,
      timestamp: new Date().toISOString(),
    };

    await db.collection(COLLECTION).doc(requestId).update({
      notes: admin.firestore.FieldValue.arrayUnion(noteEntry),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {success: true};
  }
}

module.exports = ServiceRequestService;

