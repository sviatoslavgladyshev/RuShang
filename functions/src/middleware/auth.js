/**
 * Authentication Middleware
 * JWT-only authentication for Alibaba Cloud (Firebase removed)
 */

// Firebase Admin removed - using JWT only for Alibaba Cloud
// const admin = require("firebase-admin");
const jwt = require("jsonwebtoken");
// const functions = require("firebase-functions");

// JWT secret from environment variable only (no Firebase config)
const JWT_SECRET = process.env.JWT_SECRET || "dev-secret-change-me";

/**
 * Middleware that requires authentication
 * JWT-only (Firebase ID tokens not supported in Alibaba Cloud)
 */
const requireAuth = async (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({
      success: false,
      error: "No authorization token provided",
    });
  }

  const token = authHeader.split("Bearer ")[1];

  // First try JWT
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    if (!req.user.uid && req.user.sub) req.user.uid = req.user.sub;
    return next();
  } catch (jwtErr) {
    // JWT verification failed - Firebase ID tokens not supported in Alibaba Cloud
    console.error("JWT verification failed:", jwtErr.message);
    return res.status(401).json({
      success: false,
      error: "Invalid or expired token",
    });
  }
};

/**
 * Middleware that optionally authenticates
 * Continues even if no token is provided
 * JWT-only (no Firebase) for Alibaba Cloud
 */
const optionalAuth = async (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    req.user = null;
    return next();
  }

  const token = authHeader.split("Bearer ")[1];

  // Try JWT verification only (no Firebase)
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    if (!req.user.uid && req.user.sub) req.user.uid = req.user.sub;
  } catch (error) {
    // JWT verification failed - continue without user
    req.user = null;
  }

  next();
};

module.exports = {requireAuth, optionalAuth};

