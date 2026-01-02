/**
 * Notification Controller
 * Handles HTTP requests for notifications
 */

const NotificationService = require("../services/notificationService");

class NotificationController {
  /**
   * GET /api/notifications
   * Get notifications for current user
   */
  static async getMyNotifications(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {unreadOnly, limit} = req.query;

      const notifications = await NotificationService.getByUser(userId, {
        unreadOnly: unreadOnly === "true",
        limit: limit ? parseInt(limit) : 50,
      });

      res.json({success: true, data: notifications});
    } catch (error) {
      console.error("Error getting notifications:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/notifications/:id/read
   * Mark a notification as read
   */
  static async markAsRead(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const result = await NotificationService.markAsRead(id, userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error marking as read:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/notifications/read-all
   * Mark all notifications as read
   */
  static async markAllAsRead(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const result = await NotificationService.markAllAsRead(userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error marking all as read:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/notifications/unread-count
   * Get unread notification count
   */
  static async getUnreadCount(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const result = await NotificationService.getUnreadCount(userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error getting unread count:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * DELETE /api/notifications/:id
   * Delete a notification
   */
  static async delete(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      await NotificationService.delete(id, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error deleting notification:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/notifications/register-token
   * Register FCM token for push notifications
   */
  static async registerToken(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {token} = req.body;
      if (!token) {
        return res.status(400).json({success: false, error: "token is required"});
      }

      const result = await NotificationService.registerToken(userId, token);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error registering token:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/notifications/unregister-token
   * Unregister FCM token
   */
  static async unregisterToken(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {token} = req.body;
      if (!token) {
        return res.status(400).json({success: false, error: "token is required"});
      }

      const result = await NotificationService.unregisterToken(userId, token);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error unregistering token:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = NotificationController;

