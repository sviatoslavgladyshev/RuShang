/**
 * User Routes
 */

const express = require("express");
const router = express.Router();
const UserController = require("../controllers/userController");
const {requireAuth, optionalAuth} = require("../middleware/auth");

// Registration routes
router.post("/register", requireAuth, UserController.register);
router.post("/register-business", requireAuth, UserController.registerBusiness);
router.post("/upgrade-to-business", requireAuth, UserController.upgradeToBusiness);

// Profile routes
router.get("/me", requireAuth, UserController.getProfile);
router.put("/me", requireAuth, UserController.updateProfile);
router.get("/me/business", requireAuth, UserController.getBusinessProfile);
router.get("/me/dashboard", requireAuth, UserController.getDashboard);
router.get("/me/stats", requireAuth, UserController.getStats);

// Online status routes
router.put("/me/online", requireAuth, UserController.goOnline);
router.put("/me/offline", requireAuth, UserController.goOffline);
router.put("/me/heartbeat", requireAuth, UserController.heartbeat);
router.get("/:id/online-status", optionalAuth, UserController.getOnlineStatus);

// Public routes (must be last to avoid conflicts)
router.get("/:id", optionalAuth, UserController.getPublicProfile);

module.exports = router;

