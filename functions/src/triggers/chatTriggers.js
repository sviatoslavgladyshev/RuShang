/**
 * Chat Triggers
 * Firestore triggers for real-time chat functionality
 */

const {onDocumentCreated, onDocumentUpdated} = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");
const NotificationService = require("../services/notificationService");

/**
 * Triggered when a new message is created
 * Sends push notification to the recipient
 */
const onNewMessage = onDocumentCreated(
    "chats/{chatId}/messages/{messageId}",
    async (event) => {
      const {chatId} = event.params;
      const message = event.data.data();
      try {
        const db = admin.firestore();

        // Get chat details
        const chatDoc = await db.collection("chats").doc(chatId).get();
        if (!chatDoc.exists) {
          console.log("Chat not found:", chatId);
          return;
        }

        const chat = chatDoc.data();

        // Determine recipient
        let recipientId;
        let senderName;

        if (message.senderType === "user") {
          recipientId = chat.businessOwnerId;
          senderName = chat.userName;
        } else {
          recipientId = chat.userId;
          senderName = chat.businessName;
        }

        // Don't notify the sender
        if (recipientId === message.senderId) {
          return;
        }

        // Send push notification
        await NotificationService.notifyNewMessage(
            recipientId,
            senderName,
            message.content,
            chatId,
        );

        console.log(`Notification sent for new message in chat ${chatId}`);
      } catch (error) {
        console.error("Error in onNewMessage trigger:", error);
      }
    });

/**
 * Triggered when messages are marked as read
 * Can be used for read receipts
 */
const onMessageRead = onDocumentUpdated(
    "chats/{chatId}/messages/{messageId}",
    async (event) => {
      const {chatId, messageId} = event.params;
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Check if message was just marked as read
      if (!before.isRead && after.isRead) {
        try {
          console.log(`Message ${messageId} in chat ${chatId} was read`);

        // Could emit a webhook or update for read receipts here
        // For now, just log it
        } catch (error) {
          console.error("Error in onMessageRead trigger:", error);
        }
      }
    });

module.exports = {
  onNewMessage,
  onMessageRead,
};

