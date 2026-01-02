/**
 * Chat Triggers
 * Firestore triggers for real-time chat functionality
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const NotificationService = require("../services/notificationService");

/**
 * Triggered when a new message is created
 * Sends push notification to the recipient
 */
const onNewMessage = functions.firestore
    .document("chats/{chatId}/messages/{messageId}")
    .onCreate(async (snapshot, context) => {
      const {chatId} = context.params;
      const message = snapshot.data();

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
const onMessageRead = functions.firestore
    .document("chats/{chatId}/messages/{messageId}")
    .onUpdate(async (change, context) => {
      const {chatId, messageId} = context.params;
      const before = change.before.data();
      const after = change.after.data();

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

