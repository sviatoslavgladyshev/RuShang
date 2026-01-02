/**
 * Service Request Triggers
 * Firestore triggers for real-time service request updates
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const NotificationService = require("../services/notificationService");
const ChatService = require("../services/chatService");

/**
 * Triggered when a new service request is created
 * Notifies the business owner
 */
const onNewServiceRequest = functions.firestore
    .document("serviceRequests/{requestId}")
    .onCreate(async (snapshot, context) => {
      const {requestId} = context.params;
      const request = snapshot.data();

      try {
      // Send push notification to business owner
        await NotificationService.notifyNewServiceRequest(
            request.businessOwnerId,
            request.userName,
            request.serviceName,
            requestId,
        );

        // Optionally create a chat message about the service request
        try {
          const chat = await ChatService.getOrCreateChat(request.userId, request.businessId);

          await ChatService.sendMessage(
              chat.id,
              request.userId,
              "user",
              `📋 New Service Request: ${request.serviceName}\n${request.description || "No additional details"}`,
              "service_request",
          );
        } catch (chatError) {
          console.error("Error creating chat message for service request:", chatError);
        }

        console.log(`Notification sent for new service request ${requestId}`);
      } catch (error) {
        console.error("Error in onNewServiceRequest trigger:", error);
      }
    });

/**
 * Triggered when a service request is updated
 * Notifies relevant parties about status changes
 */
const onServiceRequestStatusChange = functions.firestore
    .document("serviceRequests/{requestId}")
    .onUpdate(async (change, context) => {
      const {requestId} = context.params;
      const before = change.before.data();
      const after = change.after.data();

      // Check if status changed
      if (before.status === after.status) {
        return;
      }

      try {
        const db = admin.firestore();

        // Notify the user about status change
        if (after.status !== "pending") {
          await NotificationService.notifyRequestStatusChange(
              after.userId,
              after.businessName,
              after.status,
              requestId,
          );
        }

        // Create chat message about status change
        try {
          const existingChatQuery = await db.collection("chats")
              .where("userId", "==", after.userId)
              .where("businessId", "==", after.businessId)
              .limit(1)
              .get();

          if (!existingChatQuery.empty) {
            const chatId = existingChatQuery.docs[0].id;

            const statusMessages = {
              accepted: "✅ Your service request has been accepted!",
              rejected: "❌ Your service request has been declined.",
              in_progress: "🔄 Your service is now in progress.",
              completed: "🎉 Your service has been completed!",
              cancelled: "🚫 The service request was cancelled.",
            };

            const message = statusMessages[after.status];
            if (message) {
              await ChatService.sendMessage(
                  chatId,
                  after.businessOwnerId,
                  "business",
                  message,
                  "system",
              );
            }
          }
        } catch (chatError) {
          console.error("Error creating status change chat message:", chatError);
        }

        console.log(`Status change notification sent for request ${requestId}: ${before.status} -> ${after.status}`);
      } catch (error) {
        console.error("Error in onServiceRequestStatusChange trigger:", error);
      }
    });

module.exports = {
  onNewServiceRequest,
  onServiceRequestStatusChange,
};

