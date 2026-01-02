/**
 * Business Offer Routes
 */

const express = require("express");
const router = express.Router();
const BusinessOfferController = require("../controllers/businessOfferController");
const {requireAuth, optionalAuth} = require("../middleware/auth");

// Public routes
router.get("/", optionalAuth, BusinessOfferController.getActiveOffers);
router.get("/business/:businessId", optionalAuth, BusinessOfferController.getByBusiness);
router.get("/:id", optionalAuth, BusinessOfferController.getById);
router.post("/:id/click", BusinessOfferController.trackClick);

// Protected routes
router.get("/my", requireAuth, BusinessOfferController.getMyOffers);
router.post("/", requireAuth, BusinessOfferController.create);
router.put("/:id", requireAuth, BusinessOfferController.update);
router.put("/:id/deactivate", requireAuth, BusinessOfferController.deactivate);
router.put("/:id/reactivate", requireAuth, BusinessOfferController.reactivate);
router.delete("/:id", requireAuth, BusinessOfferController.delete);
router.get("/:id/stats", requireAuth, BusinessOfferController.getStats);

module.exports = router;

