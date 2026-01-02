/**
 * Orienta Backend API
 * Main entry point for Firebase Cloud Functions
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const express = require("express");
const cors = require("cors");

// Initialize Firebase Admin
admin.initializeApp();

// Import routes
const businessRoutes = require("./routes/businessRoutes");
const categoryRoutes = require("./routes/categoryRoutes");
const chatRoutes = require("./routes/chatRoutes");
const serviceRequestRoutes = require("./routes/serviceRequestRoutes");
const notificationRoutes = require("./routes/notificationRoutes");
const userRoutes = require("./routes/userRoutes");
const businessOfferRoutes = require("./routes/businessOfferRoutes");

// Import triggers
const chatTriggers = require("./triggers/chatTriggers");
const serviceRequestTriggers = require("./triggers/serviceRequestTriggers");

// Create Express app
const app = express();

// Middleware
app.use(cors({origin: true}));
app.use(express.json());

// API Routes
app.use("/api/businesses", businessRoutes);
app.use("/api/categories", categoryRoutes);
app.use("/api/chats", chatRoutes);
app.use("/api/service-requests", serviceRequestRoutes);
app.use("/api/notifications", notificationRoutes);
app.use("/api/users", userRoutes);
app.use("/api/business-offers", businessOfferRoutes);

// Health check
app.get("/api/health", (req, res) => {
  res.json({status: "ok", timestamp: new Date().toISOString()});
});

// Export the Express app as a Firebase Function
exports.api = functions.https.onRequest(app);

// Export Firestore Triggers for real-time functionality
exports.onNewMessage = chatTriggers.onNewMessage;
exports.onMessageRead = chatTriggers.onMessageRead;
exports.onNewServiceRequest = serviceRequestTriggers.onNewServiceRequest;
exports.onServiceRequestStatusChange = serviceRequestTriggers.onServiceRequestStatusChange;

// Scheduled functions for cleanup
exports.cleanupOldNotifications = functions.pubsub
    .schedule("every 24 hours")
    .onRun(async (context) => {
      const db = admin.firestore();
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      const oldNotifications = await db
          .collection("notifications")
          .where("createdAt", "<", thirtyDaysAgo)
          .where("read", "==", true)
          .get();

      const batch = db.batch();
      oldNotifications.docs.forEach((doc) => {
        batch.delete(doc.ref);
      });

      await batch.commit();
      console.log(`Cleaned up ${oldNotifications.size} old notifications`);
    });

