/**
 * Recommendation Routes
 */

const express = require("express");
const router = express.Router();
const RecommendationController = require("../controllers/recommendationController");
const {requireAuth, optionalAuth} = require("../middleware/auth");

// Public routes (trending doesn't require auth)
router.get("/trending", optionalAuth, RecommendationController.getTrending);
router.get("/similar/:businessId", optionalAuth, RecommendationController.getSimilar);

// Protected routes
router.get("/for-user", requireAuth, RecommendationController.getForUser);
router.get("/for-business/:businessId", requireAuth, RecommendationController.getForBusiness);
router.get("/services", requireAuth, RecommendationController.getRecommendedServices);
router.post("/match-businesses", requireAuth, RecommendationController.matchBusinesses);
router.post("/match-users", requireAuth, RecommendationController.matchUsers);

module.exports = router;

