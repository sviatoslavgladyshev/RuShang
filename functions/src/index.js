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
const b2bOfferRoutes = require("./routes/b2bOfferRoutes");
const recommendationRoutes = require("./routes/recommendationRoutes");
const ossRoutes = require("./routes/ossRoutes");
const dbRoutes = require("./routes/dbRoutes");
const authRoutes = require("./routes/authRoutes");

// Import triggers
const chatTriggers = require("./triggers/chatTriggers");
const serviceRequestTriggers = require("./triggers/serviceRequestTriggers");
const offerTriggers = require("./triggers/offerTriggers");
const emailTriggers = require("./triggers/emailTriggers");

// Create Express app
const app = express();

// Middleware
app.use(cors({origin: true}));
app.use(express.json());

// API Routes
app.use("/businesses", businessRoutes);
app.use("/categories", categoryRoutes);
app.use("/chats", chatRoutes);
app.use("/service-requests", serviceRequestRoutes);
app.use("/notifications", notificationRoutes);
app.use("/users", userRoutes);
app.use("/business-offers", businessOfferRoutes);
app.use("/b2b-offers", b2bOfferRoutes);
app.use("/recommendations", recommendationRoutes);
app.use("/oss", ossRoutes);
app.use("/db", dbRoutes);
app.use("/auth", authRoutes);

// Health check
app.get("/health", (req, res) => {
  res.json({status: "ok", timestamp: new Date().toISOString()});
});

// Export the Express app as a Firebase Function
exports.api = functions.https.onRequest(app);

// Export Firestore Triggers for real-time functionality
exports.onNewMessage = chatTriggers.onNewMessage;
exports.onMessageRead = chatTriggers.onMessageRead;
exports.onNewServiceRequest = serviceRequestTriggers.onNewServiceRequest;
exports.onServiceRequestStatusChange = serviceRequestTriggers.onServiceRequestStatusChange;

// Offer distribution triggers
exports.onNewBusinessOffer = offerTriggers.onNewBusinessOffer;
exports.onNewB2BOffer = offerTriggers.onNewB2BOffer;
exports.onNewServiceRequestForMatching = offerTriggers.onNewServiceRequestForMatching;

// Email triggers
exports.sendVerificationEmail = emailTriggers.sendVerificationEmail;

// Scheduled functions for cleanup
// Runs daily at 2 AM UTC
const {onSchedule} = require("firebase-functions/v2/scheduler");

exports.cleanupOldNotifications = onSchedule(
    {
      schedule: "0 2 * * *",
      timeZone: "UTC",
    },
    async (event) => {
      const db = admin.firestore();
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      try {
        const oldNotifications = await db
            .collection("notifications")
            .where("read", "==", true)
            .get();

        // Filter by date in memory since Firestore doesn't support multiple where clauses easily
        const toDelete = oldNotifications.docs.filter((doc) => {
          const createdAt = doc.data().createdAt;
          if (!createdAt) return false;
          const createdAtDate = createdAt.toDate ? createdAt.toDate() : new Date(createdAt);
          return createdAtDate < thirtyDaysAgo;
        });

        if (toDelete.length > 0) {
          const batch = db.batch();
          toDelete.forEach((doc) => {
            batch.delete(doc.ref);
          });

          await batch.commit();
          console.log(`Cleaned up ${toDelete.length} old notifications`);
        } else {
          console.log("No old notifications to clean up");
        }
      } catch (error) {
        console.error("Error cleaning up old notifications:", error);
      }
    });

