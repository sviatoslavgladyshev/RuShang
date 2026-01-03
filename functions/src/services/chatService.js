/**
 * Chat Service
 * Handles chat/messaging between users and businesses (including B2B)
 */

const admin = require("firebase-admin");
const db = admin.firestore();

const CHATS_COLLECTION = "chats";
const MESSAGES_COLLECTION = "messages";

class ChatService {
  /**
   * Create or get existing chat between user and business
   * Supports both user-to-business and business-to-business chats
   */
  static async getOrCreateChat(userId, businessId, options = {}) {
    const {senderBusinessId} = options; // If provided, this is a B2B chat

    // Determine chat type
    const isB2B = !!senderBusinessId;

    // Check if chat already exists
    let existingChatQuery;
    if (isB2B) {
      // B2B chat: check by senderBusinessId and targetBusinessId
      existingChatQuery = await db.collection(CHATS_COLLECTION)
          .where("chatType", "==", "b2b")
          .where("senderBusinessId", "==", senderBusinessId)
          .where("businessId", "==", businessId)
          .limit(1)
          .get();

      // Also check reverse direction
      if (existingChatQuery.empty) {
        existingChatQuery = await db.collection(CHATS_COLLECTION)
            .where("chatType", "==", "b2b")
            .where("senderBusinessId", "==", businessId)
            .where("businessId", "==", senderBusinessId)
            .limit(1)
            .get();
      }
    } else {
      // User-to-business chat
      existingChatQuery = await db.collection(CHATS_COLLECTION)
          .where("userId", "==", userId)
          .where("businessId", "==", businessId)
          .where("chatType", "in", ["user_to_business", null])
          .limit(1)
          .get();
    }

    if (!existingChatQuery.empty) {
      const doc = existingChatQuery.docs[0];
      return {id: doc.id, ...doc.data(), isNew: false};
    }

    // Get target business details
    const businessDoc = await db.collection("businesses").doc(businessId).get();
    if (!businessDoc.exists) {
      throw new Error("Business not found");
    }
    const business = businessDoc.data();

    const now = admin.firestore.FieldValue.serverTimestamp();
    let chatData;

    if (isB2B) {
      // B2B Chat
      const senderBusinessDoc = await db.collection("businesses").doc(senderBusinessId).get();
      if (!senderBusinessDoc.exists) {
        throw new Error("Sender business not found");
      }
      const senderBusiness = senderBusinessDoc.data();

      chatData = {
        chatType: "b2b",
        // Sender business (the one initiating the chat)
        senderBusinessId,
        senderBusinessOwnerId: senderBusiness.ownerId || userId,
        senderBusinessName: senderBusiness.title,
        senderBusinessImage: senderBusiness.image || null,
        // Target business
        businessId,
        businessOwnerId: business.ownerId,
        businessName: business.title,
        businessImage: business.image || null,
        // Legacy fields for compatibility (points to sender)
        userId: senderBusiness.ownerId || userId,
        userName: senderBusiness.title,
        userImage: senderBusiness.image || null,
        // Chat metadata
        lastMessage: null,
        lastMessageAt: now,
        lastMessageSenderType: null,
        unreadBySender: 0,
        unreadByReceiver: 0,
        // Keep legacy fields for backwards compatibility
        unreadByUser: 0,
        unreadByBusiness: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      };
    } else {
      // User-to-business chat
      const userDoc = await db.collection("users").doc(userId).get();
      const user = userDoc.exists ? userDoc.data() : {name: "User"};

      chatData = {
        chatType: "user_to_business",
        userId,
        businessId,
        businessOwnerId: business.ownerId,
        businessName: business.title,
        businessImage: business.image,
        userName: user.firstName || user.name || "User",
        userImage: user.profileImageUrl || null,
        lastMessage: null,
        lastMessageAt: now,
        lastMessageSenderType: null,
        unreadByUser: 0,
        unreadByBusiness: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      };
    }

    const docRef = await db.collection(CHATS_COLLECTION).add(chatData);
    return {id: docRef.id, ...chatData, isNew: true};
  }

  /**
   * Get all chats for a user (individual chats only)
   */
  static async getUserChats(userId) {
    const snapshot = await db.collection(CHATS_COLLECTION)
        .where("userId", "==", userId)
        .where("chatType", "==", "user_to_business")
        .where("isActive", "==", true)
        .orderBy("lastMessageAt", "desc")
        .get();

    // Also include legacy chats without chatType
    const legacySnapshot = await db.collection(CHATS_COLLECTION)
        .where("userId", "==", userId)
        .where("isActive", "==", true)
        .orderBy("lastMessageAt", "desc")
        .get();

    const chats = new Map();
    legacySnapshot.docs.forEach((doc) => {
      const data = doc.data();
      if (!data.chatType || data.chatType === "user_to_business") {
        chats.set(doc.id, {id: doc.id, ...data});
      }
    });
    snapshot.docs.forEach((doc) => {
      chats.set(doc.id, {id: doc.id, ...doc.data()});
    });

    return Array.from(chats.values()).sort((a, b) => {
      const aTime = a.lastMessageAt?.toDate?.() || new Date(0);
      const bTime = b.lastMessageAt?.toDate?.() || new Date(0);
      return bTime - aTime;
    });
  }

  /**
   * Get all chats for a business owner (user-to-business chats)
   */
  static async getBusinessChats(businessOwnerId) {
    const snapshot = await db.collection(CHATS_COLLECTION)
        .where("businessOwnerId", "==", businessOwnerId)
        .where("isActive", "==", true)
        .orderBy("lastMessageAt", "desc")
        .get();

    // Filter to only include user-to-business chats (not B2B)
    return snapshot.docs
        .map((doc) => ({id: doc.id, ...doc.data()}))
        .filter((chat) => !chat.chatType || chat.chatType === "user_to_business");
  }

  /**
   * Get B2B chats for a business
   */
  static async getB2BChats(userId, businessId = null) {
    // If businessId is provided, get chats for that specific business
    // Otherwise, get all B2B chats where the user owns any participating business
    const chats = [];

    if (businessId) {
      // Get chats where this business is either sender or receiver
      const asSender = await db.collection(CHATS_COLLECTION)
          .where("chatType", "==", "b2b")
          .where("senderBusinessId", "==", businessId)
          .where("isActive", "==", true)
          .get();

      const asReceiver = await db.collection(CHATS_COLLECTION)
          .where("chatType", "==", "b2b")
          .where("businessId", "==", businessId)
          .where("isActive", "==", true)
          .get();

      asSender.docs.forEach((doc) => chats.push({id: doc.id, ...doc.data()}));
      asReceiver.docs.forEach((doc) => chats.push({id: doc.id, ...doc.data()}));
    } else {
      // Get all B2B chats where user is sender or receiver business owner
      const asSenderOwner = await db.collection(CHATS_COLLECTION)
          .where("chatType", "==", "b2b")
          .where("senderBusinessOwnerId", "==", userId)
          .where("isActive", "==", true)
          .get();

      const asReceiverOwner = await db.collection(CHATS_COLLECTION)
          .where("chatType", "==", "b2b")
          .where("businessOwnerId", "==", userId)
          .where("isActive", "==", true)
          .get();

      asSenderOwner.docs.forEach((doc) => chats.push({id: doc.id, ...doc.data()}));
      asReceiverOwner.docs.forEach((doc) => chats.push({id: doc.id, ...doc.data()}));
    }

    // Remove duplicates and sort
    const uniqueChats = new Map();
    chats.forEach((chat) => uniqueChats.set(chat.id, chat));

    return Array.from(uniqueChats.values()).sort((a, b) => {
      const aTime = a.lastMessageAt?.toDate?.() || new Date(0);
      const bTime = b.lastMessageAt?.toDate?.() || new Date(0);
      return bTime - aTime;
    });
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
   * Supports both user-to-business and B2B chats
   */
  static async sendMessage(chatId, senderId, senderType, content, messageType = "text") {
    const chat = await this.getChatById(chatId);
    if (!chat) {
      throw new Error("Chat not found");
    }

    const isB2B = chat.chatType === "b2b";

    // Verify sender is part of this chat
    if (isB2B) {
      // B2B: sender must be owner of one of the businesses
      const isSenderOwner = chat.senderBusinessOwnerId === senderId;
      const isReceiverOwner = chat.businessOwnerId === senderId;
      if (!isSenderOwner && !isReceiverOwner) {
        throw new Error("Unauthorized");
      }
    } else {
      // User-to-business
      if (senderType === "user" && chat.userId !== senderId) {
        throw new Error("Unauthorized");
      }
      if (senderType === "business" && chat.businessOwnerId !== senderId) {
        throw new Error("Unauthorized");
      }
    }

    const now = admin.firestore.FieldValue.serverTimestamp();

    // Determine actual sender type for B2B
    let actualSenderType = senderType;
    let senderBusinessId = null;
    if (isB2B) {
      if (chat.senderBusinessOwnerId === senderId) {
        actualSenderType = "sender_business";
        senderBusinessId = chat.senderBusinessId;
      } else {
        actualSenderType = "receiver_business";
        senderBusinessId = chat.businessId;
      }
    }

    // Create message
    const messageData = {
      chatId,
      senderId,
      senderType: actualSenderType, // 'user', 'business', 'sender_business', 'receiver_business'
      senderBusinessId, // For B2B chats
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
    let unreadField;
    if (isB2B) {
      unreadField = chat.senderBusinessOwnerId === senderId ? "unreadByReceiver" : "unreadBySender";
    } else {
      unreadField = senderType === "user" ? "unreadByBusiness" : "unreadByUser";
    }

    await db.collection(CHATS_COLLECTION).doc(chatId).update({
      lastMessage: content.substring(0, 100),
      lastMessageAt: now,
      lastMessageSenderType: actualSenderType,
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

