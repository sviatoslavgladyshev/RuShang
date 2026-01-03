/**
 * B2B Offer Controller
 * Handles HTTP requests for B2B partnership/collaboration offers
 */

const B2BOfferService = require("../services/b2bOfferService");

class B2BOfferController {
  /**
   * POST /api/b2b-offers
   * Create a new B2B offer
   */
  static async create(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const offerData = req.body;
      if (!offerData.targetBusinessId || !offerData.senderBusinessId) {
        return res.status(400).json({
          success: false,
          error: "targetBusinessId and senderBusinessId are required",
        });
      }

      if (!offerData.offerType) {
        return res.status(400).json({
          success: false,
          error: "offerType is required",
        });
      }

      const offer = await B2BOfferService.create(offerData, userId);
      res.status(201).json({success: true, data: offer});
    } catch (error) {
      console.error("Error creating B2B offer:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/b2b-offers
   * Get B2B offers for the current user
   */
  static async getMyOffers(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {status} = req.query;
      const offers = await B2BOfferService.getByUser(userId, status);
      res.json({success: true, data: offers});
    } catch (error) {
      console.error("Error getting B2B offers:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/b2b-offers/business/:businessId
   * Get B2B offers for a specific business
   */
  static async getByBusiness(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {businessId} = req.params;
      const {direction, status} = req.query;

      const offers = await B2BOfferService.getByBusiness(businessId, direction || "all", status);
      res.json({success: true, data: offers});
    } catch (error) {
      console.error("Error getting B2B offers:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/b2b-offers/:id
   * Get a specific B2B offer
   */
  static async getById(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const offer = await B2BOfferService.getById(id);

      if (!offer) {
        return res.status(404).json({success: false, error: "Offer not found"});
      }

      // Verify user is part of this offer
      if (offer.senderBusinessOwnerId !== userId && offer.targetBusinessOwnerId !== userId) {
        return res.status(403).json({success: false, error: "Forbidden"});
      }

      res.json({success: true, data: offer});
    } catch (error) {
      console.error("Error getting B2B offer:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/b2b-offers/:id/accept
   * Accept a B2B offer
   */
  static async accept(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {responseMessage} = req.body;

      const result = await B2BOfferService.accept(id, userId, responseMessage);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error accepting B2B offer:", error);
      if (error.message.includes("Only the target")) {
        return res.status(403).json({success: false, error: error.message});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/b2b-offers/:id/reject
   * Reject a B2B offer
   */
  static async reject(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {responseMessage} = req.body;

      const result = await B2BOfferService.reject(id, userId, responseMessage);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error rejecting B2B offer:", error);
      if (error.message.includes("Only the target")) {
        return res.status(403).json({success: false, error: error.message});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/b2b-offers/:id/cancel
   * Cancel a B2B offer (by sender)
   */
  static async cancel(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {reason} = req.body;

      const result = await B2BOfferService.cancel(id, userId, reason);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error cancelling B2B offer:", error);
      if (error.message.includes("Only the sender")) {
        return res.status(403).json({success: false, error: error.message});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/b2b-offers/pending-count
   * Get pending offer count
   */
  static async getPendingCount(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const result = await B2BOfferService.getPendingCount(userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error getting pending count:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = B2BOfferController;

