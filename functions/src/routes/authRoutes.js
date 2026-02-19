const express = require("express");
const router = express.Router();
const AuthController = require("../controllers/authController");

// Send OTP to phone (body: { phone })
router.post("/send-otp", AuthController.sendOtp);

// Verify OTP and get JWT (body: { phone, code })
router.post("/verify-otp", AuthController.verifyOtp);

// Email/password registration + login (server-side)
const {
  sendEmailCode,
  verifyEmailCode,
  registerEmail,
  loginEmail,
  forgotPassword,
  resetPassword,
  changePassword,
  deleteAccount,
} = require("../controllers/authEmailController");

// Email verification codes (signup flow)
router.post("/send-email-code", sendEmailCode);
router.post("/verify-email-code", verifyEmailCode);

router.post("/register", registerEmail);
router.post("/login", loginEmail);

// Password management
router.post("/forgot-password", forgotPassword);
router.post("/reset-password", resetPassword);
router.post("/change-password", changePassword);

// Resend OTP (same as send-otp but semantically clearer)
router.post("/resend-otp", AuthController.sendOtp);

// Account
router.get("/me", AuthController.me);
router.delete("/account", deleteAccount);

module.exports = router;
