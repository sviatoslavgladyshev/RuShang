/**
 * Business Routes
 */

const express = require("express");
const router = express.Router();
const BusinessController = require("../controllers/businessController");
const {optionalAuth, requireAuth} = require("../middleware/auth");

// Public routes
router.get("/", optionalAuth, BusinessController.getAll);
router.get("/search", optionalAuth, BusinessController.search);
router.get("/:id", optionalAuth, BusinessController.getById);
router.get("/:id/services", optionalAuth, BusinessController.getServices);
router.get("/:id/posts", optionalAuth, BusinessController.getPosts);
router.get("/:id/photos", optionalAuth, BusinessController.getPhotos);
router.get("/:id/online-status", optionalAuth, BusinessController.getOnlineStatus);

// Protected routes - My businesses
router.get("/my", requireAuth, BusinessController.getMyBusinesses);
router.post("/", requireAuth, BusinessController.create);
router.put("/:id", requireAuth, BusinessController.update);
router.delete("/:id", requireAuth, BusinessController.delete);

// Protected routes - Services
router.post("/:id/services", requireAuth, BusinessController.addService);
router.put("/:id/services/:serviceId", requireAuth, BusinessController.updateService);
router.delete("/:id/services/:serviceId", requireAuth, BusinessController.deleteService);

// Protected routes - Posts/Updates
router.post("/:id/posts", requireAuth, BusinessController.postUpdate);
router.delete("/:id/posts/:postId", requireAuth, BusinessController.deletePost);

// Protected routes - Photos
router.post("/:id/photos", requireAuth, BusinessController.addPhoto);

// Protected routes - Working Hours
router.put("/:id/working-hours", requireAuth, BusinessController.updateWorkingHours);

module.exports = router;

