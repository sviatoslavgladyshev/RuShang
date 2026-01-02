/**
 * Chat Service
 * Handles chat/messaging between users and businesses
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const CHATS_COLLECTION = "chats";
const MESSAGES_COLLECTION = "messages";

class ChatService {
  /**
   * Create or get existing chat between user and business
   */
  static async getOrCreateChat(userId, businessId) {
    // Check if chat already exists
    const existingChat = await db.collection(CHATS_COLLECTION)
        .where("userId", "==", userId)
        .where("businessId", "==", businessId)
        .limit(1)
        .get();

    if (!existingChat.empty) {
      const doc = existingChat.docs[0];
      return {id: doc.id, ...doc.data(), isNew: false};
    }

    // Get business details
    const businessDoc = await db.collection("businesses").doc(businessId).get();
    if (!businessDoc.exists) {
      throw new Error("Business not found");
    }
    const business = businessDoc.data();

    // Get user details
    const userDoc = await db.collection("users").doc(userId).get();
    const user = userDoc.exists ? userDoc.data() : {name: "User"};

    // Create new chat
    const now = admin.firestore.FieldValue.serverTimestamp();
    const chatData = {
      userId,
      businessId,
      businessOwnerId: business.ownerId,
      businessName: business.title,
      businessImage: business.image,
      userName: user.firstName || user.name || "User",
      userImage: user.profileImageUrl || null,
      lastMessage: null,
      lastMessageAt: now,
      unreadByUser: 0,
      unreadByBusiness: 0,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    };

    const docRef = await db.collection(CHATS_COLLECTION).add(chatData);
    return {id: docRef.id, ...chatData, isNew: true};
  }

  /**
   * Get all chats for a user
   */
  static async getUserChats(userId) {
    const snapshot = await db.collection(CHATS_COLLECTION)
        .where("userId", "==", userId)
        .where("isActive", "==", true)
        .orderBy("lastMessageAt", "desc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get all chats for a business owner
   */
  static async getBusinessChats(businessOwnerId) {
    const snapshot = await db.collection(CHATS_COLLECTION)
        .where("businessOwnerId", "==", businessOwnerId)
        .where("isActive", "==", true)
        .orderBy("lastMessageAt", "desc")
        .get();

    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
  }

  /**
   * Get a single chat by ID
   */
  static async getChatById(chatId) {
    const doc = await db.collection(CHATS_COLLECTION).doc(chatId).get();
    if (!doc.exists) {
      return null;
    }
    return {id: doc.id, ...doc.data()};
  }

  /**
   * Send a message
   */
  static async sendMessage(chatId, senderId, senderType, content, messageType = "text") {
    const chat = await this.getChatById(chatId);
    if (!chat) {
      throw new Error("Chat not found");
    }

    // Verify sender is part of this chat
    if (senderType === "user" && chat.userId !== senderId) {
      throw new Error("Unauthorized");
    }
    if (senderType === "business" && chat.businessOwnerId !== senderId) {
      throw new Error("Unauthorized");
    }

    const now = admin.firestore.FieldValue.serverTimestamp();

    // Create message
    const messageData = {
      chatId,
      senderId,
      senderType, // 'user' or 'business'
      content,
      messageType, // 'text', 'image', 'service_request', 'system'
      isRead: false,
      createdAt: now,
    };

    const messageRef = await db.collection(CHATS_COLLECTION)
        .doc(chatId)
        .collection(MESSAGES_COLLECTION)
        .add(messageData);

    // Update chat with last message
    const unreadField = senderType === "user" ? "unreadByBusiness" : "unreadByUser";
    await db.collection(CHATS_COLLECTION).doc(chatId).update({
      lastMessage: content.substring(0, 100),
      lastMessageAt: now,
      lastMessageSenderType: senderType,
      [unreadField]: admin.firestore.FieldValue.increment(1),
      updatedAt: now,
    });

    return {id: messageRef.id, ...messageData};
  }

  /**
   * Get messages for a chat
   */
  static async getMessages(chatId, limit = 50, startAfter = null) {
    let query = db.collection(CHATS_COLLECTION)
        .doc(chatId)
        .collection(MESSAGES_COLLECTION)
        .orderBy("createdAt", "desc")
        .limit(limit);

    if (startAfter) {
      const startDoc = await db.collection(CHATS_COLLECTION)
          .doc(chatId)
          .collection(MESSAGES_COLLECTION)
          .doc(startAfter)
          .get();
      if (startDoc.exists) {
        query = query.startAfter(startDoc);
      }
    }

    const snapshot = await query.get();
    return snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()})).reverse();
  }

  /**
   * Mark messages as read
   */
  static async markAsRead(chatId, readerId, readerType) {
    const chat = await this.getChatById(chatId);
    if (!chat) {
      throw new Error("Chat not found");
    }

    // Update unread messages
    const messagesQuery = await db.collection(CHATS_COLLECTION)
        .doc(chatId)
        .collection(MESSAGES_COLLECTION)
        .where("isRead", "==", false)
        .where("senderType", "!=", readerType)
        .get();

    const batch = db.batch();
    messagesQuery.docs.forEach((doc) => {
      batch.update(doc.ref, {isRead: true, readAt: admin.firestore.FieldValue.serverTimestamp()});
    });

    // Reset unread count
    const unreadField = readerType === "user" ? "unreadByUser" : "unreadByBusiness";
    batch.update(db.collection(CHATS_COLLECTION).doc(chatId), {[unreadField]: 0});

    await batch.commit();
    return {markedAsRead: messagesQuery.size};
  }

  /**
   * Get unread message count
   */
  static async getUnreadCount(userId, type = "user") {
    const field = type === "user" ? "userId" : "businessOwnerId";
    const unreadField = type === "user" ? "unreadByUser" : "unreadByBusiness";

    const snapshot = await db.collection(CHATS_COLLECTION)
        .where(field, "==", userId)
        .where("isActive", "==", true)
        .get();

    let total = 0;
    snapshot.docs.forEach((doc) => {
      total += doc.data()[unreadField] || 0;
    });

    return {unreadCount: total};
  }

  /**
   * Archive a chat
   */
  static async archiveChat(chatId, userId) {
    const chat = await this.getChatById(chatId);
    if (!chat) {
      throw new Error("Chat not found");
    }

    if (chat.userId !== userId && chat.businessOwnerId !== userId) {
      throw new Error("Unauthorized");
    }

    await db.collection(CHATS_COLLECTION).doc(chatId).update({
      isActive: false,
      archivedAt: admin.firestore.FieldValue.serverTimestamp(),
      archivedBy: userId,
    });

    return {success: true};
  }
}

module.exports = ChatService;

