/**
 * Chat Routes
 */

const express = require("express");
const router = express.Router();
const ChatController = require("../controllers/chatController");
const {requireAuth} = require("../middleware/auth");

// All chat routes require authentication
router.use(requireAuth);

router.post("/", ChatController.createOrGetChat);
router.get("/", ChatController.getMyChats);
router.get("/unread-count", ChatController.getUnreadCount);
router.get("/:id", ChatController.getChatById);
router.get("/:id/messages", ChatController.getMessages);
router.post("/:id/messages", ChatController.sendMessage);
router.put("/:id/read", ChatController.markAsRead);
router.delete("/:id", ChatController.archiveChat);

module.exports = router;

