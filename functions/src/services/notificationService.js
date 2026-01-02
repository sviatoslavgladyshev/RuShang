/**
 * Notification Service
 * Handles push notifications and in-app notifications
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const COLLECTION = "notifications";

class NotificationService {
  /**
   * Create and send a notification
   */
  static async send(recipientId, notification) {
    const {title, body, type, data = {}, sendPush = true} = notification;

    const now = admin.firestore.FieldValue.serverTimestamp();

    // Create notification record
    const notificationData = {
      recipientId,
      title,
      body,
      type, // 'chat', 'service_request', 'system', 'promotion'
      data,
      read: false,
      createdAt: now,
    };

    const docRef = await db.collection(COLLECTION).add(notificationData);

    // Send push notification if enabled
    if (sendPush) {
      await this.sendPushNotification(recipientId, {title, body, data: {...data, notificationId: docRef.id}});
    }

    return {id: docRef.id, ...notificationData};
  }

  /**
   * Send push notification via FCM
   */
  static async sendPushNotification(userId, {title, body, data = {}}) {
    try {
      // Get user's FCM tokens
      const userDoc = await db.collection("users").doc(userId).get();
      if (!userDoc.exists) {
        console.log(`User ${userId} not found`);
        return {success: false, reason: "User not found"};
      }

      const userData = userDoc.data();
      const fcmTokens = userData.fcmTokens || [];

      if (fcmTokens.length === 0) {
        console.log(`No FCM tokens for user ${userId}`);
        return {success: false, reason: "No FCM tokens"};
      }

      // Send to all user's devices
      const message = {
        notification: {title, body},
        data: Object.fromEntries(
            Object.entries(data).map(([k, v]) => [k, String(v)]),
        ),
        tokens: fcmTokens,
      };

      const response = await admin.messaging().sendEachForMulticast(message);

      // Clean up invalid tokens
      if (response.failureCount > 0) {
        const invalidTokens = [];
        response.responses.forEach((resp, idx) => {
          if (!resp.success) {
            invalidTokens.push(fcmTokens[idx]);
          }
        });

        if (invalidTokens.length > 0) {
          await db.collection("users").doc(userId).update({
            fcmTokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens),
          });
        }
      }

      return {success: true, successCount: response.successCount};
    } catch (error) {
      console.error("Error sending push notification:", error);
      return {success: false, error: error.message};
    }
  }

  /**
   * Get notifications for a user
   */
  static async getByUser(userId, {unreadOnly = false, limit = 50} = {}) {
    let query = db.collection(COLLECTION)
        .where("recipientId", "==", userId)
        .orderBy("createdAt", "desc")
        .limit(limit);

    if (unreadOnly) {
      query = query.where("read", "==", false);
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Mark notification as read
   */
  static async markAsRead(notificationId, userId) {
    const doc = await db.collection(COLLECTION).doc(notificationId).get();
    if (!doc.exists) {
      throw new Error("Notification not found");
    }

    if (doc.data().recipientId !== userId) {
      throw new Error("Unauthorized");
    }

    await db.collection(COLLECTION).doc(notificationId).update({
      read: true,
      readAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {success: true};
  }

  /**
   * Mark all notifications as read for a user
   */
  static async markAllAsRead(userId) {
    const snapshot = await db.collection(COLLECTION)
        .where("recipientId", "==", userId)
        .where("read", "==", false)
        .get();

    const batch = db.batch();
    snapshot.docs.forEach((doc) => {
      batch.update(doc.ref, {
        read: true,
        readAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    await batch.commit();
    return {markedAsRead: snapshot.size};
  }

  /**
   * Get unread notification count
   */
  static async getUnreadCount(userId) {
    const snapshot = await db.collection(COLLECTION)
        .where("recipientId", "==", userId)
        .where("read", "==", false)
        .get();

    return {unreadCount: snapshot.size};
  }

  /**
   * Delete a notification
   */
  static async delete(notificationId, userId) {
    const doc = await db.collection(COLLECTION).doc(notificationId).get();
    if (!doc.exists) {
      throw new Error("Notification not found");
    }

    if (doc.data().recipientId !== userId) {
      throw new Error("Unauthorized");
    }

    await db.collection(COLLECTION).doc(notificationId).delete();
    return {success: true};
  }

  /**
   * Register FCM token for user
   */
  static async registerToken(userId, fcmToken) {
    await db.collection("users").doc(userId).update({
      fcmTokens: admin.firestore.FieldValue.arrayUnion(fcmToken),
      lastTokenUpdate: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {success: true};
  }

  /**
   * Unregister FCM token
   */
  static async unregisterToken(userId, fcmToken) {
    await db.collection("users").doc(userId).update({
      fcmTokens: admin.firestore.FieldValue.arrayRemove(fcmToken),
    });

    return {success: true};
  }

  // ============= Notification Templates =============

  /**
   * Send new message notification
   */
  static async notifyNewMessage(recipientId, senderName, messagePreview, chatId) {
    return this.send(recipientId, {
      title: `New message from ${senderName}`,
      body: messagePreview.substring(0, 100),
      type: "chat",
      data: {chatId, action: "open_chat"},
    });
  }

  /**
   * Send new service request notification (to business)
   */
  static async notifyNewServiceRequest(businessOwnerId, userName, serviceName, requestId) {
    return this.send(businessOwnerId, {
      title: "New Service Request",
      body: `${userName} requested: ${serviceName}`,
      type: "service_request",
      data: {requestId, action: "open_request"},
    });
  }

  /**
   * Send service request status update (to user)
   */
  static async notifyRequestStatusChange(userId, businessName, newStatus, requestId) {
    const statusMessages = {
      accepted: `${businessName} accepted your request!`,
      rejected: `${businessName} declined your request`,
      in_progress: `${businessName} started working on your request`,
      completed: `${businessName} completed your service!`,
      cancelled: "Service request was cancelled",
    };

    return this.send(userId, {
      title: "Service Request Update",
      body: statusMessages[newStatus] || `Status changed to ${newStatus}`,
      type: "service_request",
      data: {requestId, status: newStatus, action: "open_request"},
    });
  }
}

module.exports = NotificationService;

