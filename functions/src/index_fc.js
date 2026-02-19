/**
 * Alibaba Cloud Function Compute Entry Point
 * Adapter for Express app to work with Function Compute
 */

const express = require("express");
const cors = require("cors");

// Import routes (without Firebase-specific code)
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

// Alibaba Cloud Function Compute handler
exports.handler = (req, res) => {
  // Function Compute passes req/res directly to Express
  app(req, res);
};
