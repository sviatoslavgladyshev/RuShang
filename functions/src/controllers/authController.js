/**
 * Auth controller
 * POST /auth/send-otp { phone }
 * POST /auth/verify-otp { phone, code }
 * GET  /auth/me  (Bearer <jwt>)
 */

const AuthService = require("../services/authService");
const jwt = require('jsonwebtoken');
const functions = require('firebase-functions');

// Safe JWT secret read (fallback to env)
let _firebaseCfg = {};
try {
  _firebaseCfg = typeof functions.config === 'function' ? functions.config() : {};
} catch (e) {
  _firebaseCfg = {};
}
const JWT_SECRET = (_firebaseCfg.auth && _firebaseCfg.auth.jwt_secret) || process.env.JWT_SECRET || 'dev-secret-change-me';

class AuthController {
  static async sendOtp(req, res) {
    try {
      const {phone} = req.body || {};
      if (!phone) return res.status(400).json({error: "Missing phone number"});
      const result = await AuthService.sendOtp(phone);
      return res.json({success: true, data: result});
    } catch (err) {
      console.error("sendOtp error:", err);
      return res.status(500).json({success: false, error: err.message});
    }
  }

  static async verifyOtp(req, res) {
    try {
      const {phone, code} = req.body || {};
      if (!phone || !code) return res.status(400).json({error: "Missing phone or code"});
      const result = await AuthService.verifyOtp(phone, code);
      return res.json({success: true, data: result});
    } catch (err) {
      console.error("verifyOtp error:", err);
      const msg = err.message || "Verification failed";
      return res.status(400).json({success: false, error: msg});
    }
  }

  static async me(req, res) {
    try {
      const authHeader = req.headers.authorization || "";
      const token = authHeader.replace(/^Bearer\s+/i, "") || null;
      if (!token) return res.status(401).json({error: "Missing token"});

      // Accept either our JWT or Firebase ID token for backwards compatibility
      try {
        // Try verifying as JWT first
        const decoded = jwt.verify(token, JWT_SECRET);
        // If JWT, return minimal user info (server may not have RDS yet)
        const userId = decoded.sub;
        // Try to resolve user from Firestore (best-effort)
        try {
          const admin = require('firebase-admin');
          const userSnap = await admin.firestore().collection('users').doc(userId).get();
          if (userSnap.exists) {
            return res.json({success: true, data: {id: userSnap.id, ...userSnap.data()}});
          }
        } catch (e) {
          // ignore
        }

        return res.json({success: true, data: {id: userId, phone: decoded.phone || decoded.email}});
      } catch (jwtErr) {
        // Not a JWT — fall back to Firebase ID token
        try {
          const admin = require('firebase-admin');
          const decodedToken = await admin.auth().verifyIdToken(token);
          // Return Firestore user doc if available
          try {
            const userSnap = await admin.firestore().collection('users').doc(decodedToken.uid).get();
            if (userSnap.exists) {
              return res.json({success: true, data: {id: userSnap.id, ...userSnap.data()}});
            }
          } catch (e) {
            // ignore
          }
          return res.json({success: true, data: decodedToken});
        } catch (fbErr) {
          return res.status(401).json({error: 'Invalid token'});
        }
      }
    } catch (err) {
      console.error("me error:", err);
      return res.status(500).json({error: err.message});
    }
  }
}

module.exports = AuthController;
