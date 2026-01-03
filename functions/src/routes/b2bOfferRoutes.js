/**
 * B2B Offer Routes
 * Partnership and collaboration offers between businesses
 */

const express = require("express");
const router = express.Router();
const B2BOfferController = require("../controllers/b2bOfferController");
const {requireAuth} = require("../middleware/auth");

// All B2B offer routes require authentication
router.use(requireAuth);

router.post("/", B2BOfferController.create);
router.get("/", B2BOfferController.getMyOffers);
router.get("/pending-count", B2BOfferController.getPendingCount);
router.get("/business/:businessId", B2BOfferController.getByBusiness);
router.get("/:id", B2BOfferController.getById);
router.put("/:id/accept", B2BOfferController.accept);
router.put("/:id/reject", B2BOfferController.reject);
router.put("/:id/cancel", B2BOfferController.cancel);

module.exports = router;

