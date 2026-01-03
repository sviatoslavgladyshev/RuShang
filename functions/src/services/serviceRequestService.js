/**
 * Service Request Service
 * Handles service requests/bookings/orders between users and businesses (including B2B)
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const COLLECTION = "serviceRequests";

// Status flow: pending -> accepted/rejected -> in_progress -> completed/cancelled
const VALID_STATUSES = ["pending", "accepted", "rejected", "in_progress", "completed", "cancelled"];

class ServiceRequestService {
  /**
   * Create a new service request
   * Supports both user-to-business and B2B requests
   */
  static async create(requestData, userId) {
    const {
      businessId,
      serviceId,
      serviceName,
      description,
      preferredDate,
      preferredTime,
      contactInfo,
      senderBusinessId, // For B2B requests
    } = requestData;

    const isB2B = !!senderBusinessId;

    // Get business details
    const businessDoc = await db.collection("businesses").doc(businessId).get();
    if (!businessDoc.exists) {
      throw new Error("Business not found");
    }
    const business = businessDoc.data();

    // Try to get ownerId - if missing, try to find owner by looking up users with this businessId
    let ownerId = business.ownerId;

    if (!ownerId || typeof ownerId !== "string" || ownerId.trim() === "") {
      console.warn(`Business ${businessId} is missing ownerId. Attempting to find owner...`);

      // Try to find a user who has this businessId
      const usersWithBusiness = await db.collection("users")
          .where("businessId", "==", businessId)
          .limit(1)
          .get();

      if (!usersWithBusiness.empty) {
        ownerId = usersWithBusiness.docs[0].id;
        console.log(`Found owner ${ownerId} for business ${businessId} via user lookup`);

        // Update the business document to include ownerId for future requests
        try {
          await db.collection("businesses").doc(businessId).update({
            ownerId: ownerId,
          });
          console.log(`Updated business ${businessId} with ownerId ${ownerId}`);
        } catch (updateError) {
          console.error(`Failed to update business with ownerId: ${updateError}`);
          // Continue anyway - we have the ownerId now
        }
      } else {
        // Last resort: check if business has ownerEmail and try to find user by email
        if (business.ownerEmail) {
          const usersByEmail = await db.collection("users")
              .where("email", "==", business.ownerEmail)
              .limit(1)
              .get();

          if (!usersByEmail.empty) {
            ownerId = usersByEmail.docs[0].id;
            console.log(`Found owner ${ownerId} for business ${businessId} via email lookup`);

            // Update the business document
            try {
              await db.collection("businesses").doc(businessId).update({
                ownerId: ownerId,
              });
            } catch (updateError) {
              console.error(`Failed to update business with ownerId: ${updateError}`);
            }
          }
        }
      }
    }

    // If still no ownerId, use a fallback for demo/sample data
    // This allows bookings to proceed even for businesses without ownerId
    if (!ownerId || typeof ownerId !== "string" || ownerId.trim() === "") {
      console.warn(`Business ${businessId} does not have ownerId. Using fallback for demo data.`);
      // Use a system/demo ownerId - this allows the booking to proceed
      // Business owners can still find requests by querying by businessId
      ownerId = `demo_owner_${businessId}`;
      console.log(`Using fallback ownerId: ${ownerId} for business ${businessId}`);
    }

    // Get user details
    const userDoc = await db.collection("users").doc(userId).get();
    const user = userDoc.exists ? userDoc.data() : {};

    // For B2B requests, get sender business details
    let senderBusiness = null;
    if (isB2B) {
      const senderBusinessDoc = await db.collection("businesses").doc(senderBusinessId).get();
      if (!senderBusinessDoc.exists) {
        throw new Error("Sender business not found");
      }
      senderBusiness = senderBusinessDoc.data();
    }

    const now = admin.firestore.FieldValue.serverTimestamp();

    // Helper function to remove undefined values
    const removeUndefined = (obj) => {
      const cleaned = {};
      for (const key in obj) {
        if (obj[key] !== undefined) {
          cleaned[key] = obj[key];
        }
      }
      return cleaned;
    };

    const serviceRequest = removeUndefined({
      // Request type
      requestType: isB2B ? "b2b" : "user_to_business",

      // Target business info
      businessId,
      businessOwnerId: ownerId,
      businessName: business.title || "Unknown Business",
      businessImage: business.image || null,

      // Service info
      serviceId: serviceId || null,
      serviceName: serviceName || "General Inquiry",
      description: description || null,

      // Sender info (user or business)
      userId,
      userName: isB2B ? (senderBusiness?.title || "Business") : (user.firstName || user.name || "User"),
      userEmail: isB2B ? senderBusiness?.email : (user.email || contactInfo?.email || null),
      userPhone: isB2B ? senderBusiness?.phone : (contactInfo?.phone || user.phone || null),
      userImage: isB2B ? senderBusiness?.image : (user.profileImageUrl || null),

      // B2B specific fields
      senderBusinessId: isB2B ? senderBusinessId : null,
      senderBusinessName: isB2B ? senderBusiness?.title : null,
      senderBusinessImage: isB2B ? senderBusiness?.image : null,
      senderBusinessOwnerId: isB2B ? (senderBusiness?.ownerId || userId) : null,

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
        note: isB2B ? "B2B request created" : "Request created",
      }],

      // Pricing
      estimatedPrice: null,
      finalPrice: null,
      currency: "CNY",

      // Notes
      userNotes: description || null,
      businessNotes: null,

      // Timestamps
      createdAt: now,
      updatedAt: now,
      acceptedAt: null,
      completedAt: null,
    });

    // Create the main service request document
    const docRef = db.collection(COLLECTION).doc();
    const requestId = docRef.id;

    // Use batch write to create in all three locations atomically
    const batch = db.batch();

    // 1. Main serviceRequests collection
    batch.set(docRef, serviceRequest);

    if (isB2B) {
      // For B2B: store in sender business's requests subcollection
      const senderBusinessRequestRef = db.collection("businesses").doc(senderBusinessId)
          .collection("requests").doc(requestId);
      batch.set(senderBusinessRequestRef, {
        ...serviceRequest,
        requestId: requestId,
        direction: "outgoing", // This business sent the request
      });

      // Also store in user's requests (for the business owner)
      const userRequestRef = db.collection("users").doc(userId)
          .collection("requests").doc(requestId);
      batch.set(userRequestRef, {
        ...serviceRequest,
        requestId: requestId,
      });
    } else {
      // For user-to-business: store in user's requests subcollection
      const userRequestRef = db.collection("users").doc(userId)
          .collection("requests").doc(requestId);
      batch.set(userRequestRef, {
        ...serviceRequest,
        requestId: requestId,
      });
    }

    // Target business's requests subcollection: businesses/{businessId}/requests/{requestId}
    const businessRequestRef = db.collection("businesses").doc(businessId)
        .collection("requests").doc(requestId);
    batch.set(businessRequestRef, {
      ...serviceRequest,
      requestId: requestId,
      direction: "incoming", // This business receives the request
    });

    // Commit all writes atomically
    await batch.commit();

    return {id: requestId, ...serviceRequest};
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

