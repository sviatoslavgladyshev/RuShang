/**
 * Chat Controller
 * Handles HTTP requests for chats/messaging
 */

const ChatService = require("../services/chatService");

class ChatController {
  /**
   * POST /api/chats
   * Create or get existing chat with a business
   * Supports both user-to-business and B2B chats
   */
  static async createOrGetChat(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {businessId, senderBusinessId} = req.body;
      if (!businessId) {
        return res.status(400).json({success: false, error: "businessId is required"});
      }

      // If senderBusinessId is provided, this is a B2B chat
      const options = senderBusinessId ? {senderBusinessId} : {};

      const chat = await ChatService.getOrCreateChat(userId, businessId, options);
      res.status(chat.isNew ? 201 : 200).json({success: true, data: chat});
    } catch (error) {
      console.error("Error creating chat:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/chats
   * Get all chats for the current user
   * Supports user, business, and b2b types
   */
  static async getMyChats(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {type, businessId} = req.query; // 'user', 'business', or 'b2b'

      let chats;
      if (type === "b2b") {
        // Get B2B chats
        chats = await ChatService.getB2BChats(userId, businessId);
      } else if (type === "business") {
        chats = await ChatService.getBusinessChats(userId);
      } else {
        chats = await ChatService.getUserChats(userId);
      }

      res.json({success: true, data: chats});
    } catch (error) {
      console.error("Error getting chats:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/chats/:id
   * Get a specific chat
   */
  static async getChatById(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const chat = await ChatService.getChatById(id);

      if (!chat) {
        return res.status(404).json({success: false, error: "Chat not found"});
      }

      // Verify user is part of this chat
      if (chat.userId !== userId && chat.businessOwnerId !== userId) {
        return res.status(403).json({success: false, error: "Forbidden"});
      }

      res.json({success: true, data: chat});
    } catch (error) {
      console.error("Error getting chat:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/chats/:id/messages
   * Get messages for a chat
   */
  static async getMessages(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {limit, startAfter} = req.query;

      // Verify user is part of this chat
      const chat = await ChatService.getChatById(id);
      if (!chat || (chat.userId !== userId && chat.businessOwnerId !== userId)) {
        return res.status(403).json({success: false, error: "Forbidden"});
      }

      const messages = await ChatService.getMessages(
          id,
        limit ? parseInt(limit) : 50,
        startAfter,
      );

      res.json({success: true, data: messages});
    } catch (error) {
      console.error("Error getting messages:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/chats/:id/messages
   * Send a message
   */
  static async sendMessage(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {content, messageType, senderType} = req.body;

      if (!content) {
        return res.status(400).json({success: false, error: "content is required"});
      }

      // Determine sender type based on chat
      const chat = await ChatService.getChatById(id);
      if (!chat) {
        return res.status(404).json({success: false, error: "Chat not found"});
      }

      let actualSenderType = senderType;
      if (!actualSenderType) {
        actualSenderType = chat.userId === userId ? "user" : "business";
      }

      const message = await ChatService.sendMessage(
          id,
          userId,
          actualSenderType,
          content,
          messageType || "text",
      );

      res.status(201).json({success: true, data: message});
    } catch (error) {
      console.error("Error sending message:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/chats/:id/read
   * Mark messages as read
   */
  static async markAsRead(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;

      // Determine reader type
      const chat = await ChatService.getChatById(id);
      if (!chat) {
        return res.status(404).json({success: false, error: "Chat not found"});
      }

      const readerType = chat.userId === userId ? "user" : "business";

      const result = await ChatService.markAsRead(id, userId, readerType);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error marking as read:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/chats/unread-count
   * Get total unread message count
   */
  static async getUnreadCount(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {type} = req.query; // 'user' or 'business'
      const result = await ChatService.getUnreadCount(userId, type || "user");
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error getting unread count:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * DELETE /api/chats/:id
   * Archive a chat
   */
  static async archiveChat(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      await ChatService.archiveChat(id, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error archiving chat:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = ChatController;

