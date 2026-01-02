/**
 * Notification Routes
 */

const express = require("express");
const router = express.Router();
const NotificationController = require("../controllers/notificationController");
const {requireAuth} = require("../middleware/auth");

// All notification routes require authentication
router.use(requireAuth);

router.get("/", NotificationController.getMyNotifications);
router.get("/unread-count", NotificationController.getUnreadCount);
router.put("/read-all", NotificationController.markAllAsRead);
router.put("/:id/read", NotificationController.markAsRead);
router.delete("/:id", NotificationController.delete);
router.post("/register-token", NotificationController.registerToken);
router.post("/unregister-token", NotificationController.unregisterToken);

module.exports = router;

