/**
 * Service Request Routes
 */

const express = require("express");
const router = express.Router();
const ServiceRequestController = require("../controllers/serviceRequestController");
const {requireAuth} = require("../middleware/auth");

// All service request routes require authentication
router.use(requireAuth);

router.post("/", ServiceRequestController.create);
router.get("/", ServiceRequestController.getMyRequests);
router.get("/pending-count", ServiceRequestController.getPendingCount);
router.get("/:id", ServiceRequestController.getById);
router.put("/:id/accept", ServiceRequestController.accept);
router.put("/:id/reject", ServiceRequestController.reject);
router.put("/:id/cancel", ServiceRequestController.cancel);
router.put("/:id/start", ServiceRequestController.startProgress);
router.put("/:id/complete", ServiceRequestController.complete);
router.post("/:id/notes", ServiceRequestController.addNote);

module.exports = router;

