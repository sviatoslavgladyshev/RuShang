/**
 * Authentication Middleware
 * Verifies Firebase ID tokens
 */

const admin = require("firebase-admin");
const jwt = require("jsonwebtoken");
const functions = require("firebase-functions");

// Safe read of JWT secret
let _firebaseCfg = {};
try {
  _firebaseCfg = typeof functions.config === "function" ? functions.config() : {};
} catch (e) {
  _firebaseCfg = {};
}
const JWT_SECRET = (_firebaseCfg.auth && _firebaseCfg.auth.jwt_secret) || process.env.JWT_SECRET || "dev-secret-change-me";

/**
 * Middleware that requires authentication
 * Accepts either our JWT or Firebase ID token for compatibility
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
    req.user = decoded; // contains at least `sub`
    return next();
  } catch (jwtErr) {
    // Not a JWT — try Firebase ID token
    try {
      const decodedToken = await admin.auth().verifyIdToken(token);
      req.user = decodedToken;
      return next();
    } catch (error) {
      console.error("Error verifying token:", error);
      return res.status(401).json({
        success: false,
        error: "Invalid or expired token",
      });
    }
  }
};

/**
 * Middleware that optionally authenticates
 * Continues even if no token is provided
 */
const optionalAuth = async (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    req.user = null;
    return next();
  }

  const token = authHeader.split("Bearer ")[1];

  try {
    const decodedToken = await admin.auth().verifyIdToken(token);
    req.user = decodedToken;
  } catch (error) {
    console.error("Error verifying optional token:", error);
    req.user = null;
  }

  next();
};

module.exports = {requireAuth, optionalAuth};

