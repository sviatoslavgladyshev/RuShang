/**
 * Auth controller
 * POST /auth/send-otp { phone }
 * POST /auth/verify-otp { phone, code }
 * GET  /auth/me  (Bearer <jwt>)
 */

const AuthService = require("../services/authService");
const jwt = require('jsonwebtoken');
const Db = require('../services/dbService');

const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-change-me';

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

      try {
        const decoded = jwt.verify(token, JWT_SECRET);
        const userId = decoded.sub;

        const rows = await Db.query('SELECT * FROM users WHERE id = ? LIMIT 1', [userId]);
        if (rows && rows.length > 0) {
          return res.json({success: true, data: rows[0]});
        }

        return res.json({success: true, data: {id: userId, phone: decoded.phone || decoded.email}});
      } catch (jwtErr) {
        return res.status(401).json({error: 'Invalid token'});
      }
    } catch (err) {
      console.error("me error:", err);
      return res.status(500).json({error: err.message});
    }
  }
}

module.exports = AuthController;
