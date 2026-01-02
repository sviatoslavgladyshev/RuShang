/**
 * Service Request Controller
 * Handles HTTP requests for service requests/bookings
 */

const ServiceRequestService = require("../services/serviceRequestService");

class ServiceRequestController {
  /**
   * POST /api/service-requests
   * Create a new service request
   */
  static async create(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const request = await ServiceRequestService.create(req.body, userId);
      res.status(201).json({success: true, data: request});
    } catch (error) {
      console.error("Error creating service request:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/service-requests
   * Get service requests for current user
   */
  static async getMyRequests(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {type, status} = req.query; // type: 'user' or 'business'

      let requests;
      if (type === "business") {
        requests = await ServiceRequestService.getByBusinessOwner(userId, status);
      } else {
        requests = await ServiceRequestService.getByUser(userId, status);
      }

      res.json({success: true, data: requests});
    } catch (error) {
      console.error("Error getting service requests:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/service-requests/:id
   * Get a specific service request
   */
  static async getById(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const request = await ServiceRequestService.getById(id);

      if (!request) {
        return res.status(404).json({success: false, error: "Service request not found"});
      }

      // Verify user is part of this request
      if (request.userId !== userId && request.businessOwnerId !== userId) {
        return res.status(403).json({success: false, error: "Forbidden"});
      }

      res.json({success: true, data: request});
    } catch (error) {
      console.error("Error getting service request:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/service-requests/:id/accept
   * Accept a service request (business only)
   */
  static async accept(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {estimatedPrice, scheduledDate, scheduledTime, businessNotes} = req.body;

      const result = await ServiceRequestService.accept(id, userId, {
        estimatedPrice,
        scheduledDate,
        scheduledTime,
        businessNotes,
      });

      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error accepting request:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/service-requests/:id/reject
   * Reject a service request (business only)
   */
  static async reject(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {reason} = req.body;

      const result = await ServiceRequestService.reject(id, userId, reason);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error rejecting request:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/service-requests/:id/cancel
   * Cancel a service request
   */
  static async cancel(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {reason} = req.body;

      const result = await ServiceRequestService.cancel(id, userId, reason);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error cancelling request:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/service-requests/:id/start
   * Mark request as in progress (business only)
   */
  static async startProgress(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {note} = req.body;

      const result = await ServiceRequestService.startProgress(id, userId, note);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error starting progress:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/service-requests/:id/complete
   * Complete a service request (business only)
   */
  static async complete(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {finalPrice, completionNotes} = req.body;

      const result = await ServiceRequestService.complete(id, userId, {
        finalPrice,
        completionNotes,
      });

      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error completing request:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/service-requests/pending-count
   * Get pending request count for business owner
   */
  static async getPendingCount(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const result = await ServiceRequestService.getPendingCount(userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error getting pending count:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/service-requests/:id/notes
   * Add a note to a service request
   */
  static async addNote(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {note, isInternal} = req.body;

      if (!note) {
        return res.status(400).json({success: false, error: "note is required"});
      }

      const result = await ServiceRequestService.addNote(id, userId, note, isInternal);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error adding note:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = ServiceRequestController;

