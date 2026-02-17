const express = require("express");
const router = express.Router();
const AuthController = require("../controllers/authController");

// Send OTP to phone (body: { phone })
router.post("/send-otp", AuthController.sendOtp);

// Verify OTP and get JWT (body: { phone, code })
router.post("/verify-otp", AuthController.verifyOtp);

// Email/password registration + login (server-side)
const { registerEmail, loginEmail } = require("../controllers/authEmailController");
router.post("/register", registerEmail);
router.post("/login", loginEmail);

// Get current user (bearer token)
router.get("/me", AuthController.me);

module.exports = router;
