/**
 * Business Offer Controller
 * Handles HTTP requests for business offers
 */

const BusinessOfferService = require("../services/businessOfferService");
const UserService = require("../services/userService");

class BusinessOfferController {
  /**
   * POST /api/business-offers
   * Create a new offer
   */
  static async create(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        return res.status(403).json({
          success: false,
          error: "Only business accounts can create offers",
        });
      }

      const offer = await BusinessOfferService.create(req.body, userId);
      res.status(201).json({success: true, data: offer});
    } catch (error) {
      console.error("Error creating offer:", error);
      if (error.message === "No business found for this user") {
        return res.status(400).json({success: false, error: error.message});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/business-offers
   * Get all active offers
   */
  static async getActiveOffers(req, res) {
    try {
      const {category, limit} = req.query;

      const offers = await BusinessOfferService.getActiveOffers({
        category,
        limit: limit ? parseInt(limit) : 20,
      });

      res.json({success: true, data: offers});
    } catch (error) {
      console.error("Error getting offers:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/business-offers/my
   * Get current user's offers
   */
  static async getMyOffers(req, res) {
    try {
      const userId = req.user?.uid;
      console.log(`[BusinessOfferController] getMyOffers called for userId: ${userId}`);

      if (!userId) {
        console.error("[BusinessOfferController] No userId found in request");
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        console.error(`[BusinessOfferController] User ${userId} is not a business account`);
        return res.status(403).json({
          success: false,
          error: "Only business accounts can access business offers",
        });
      }

      const {activeOnly} = req.query;
      console.log(`[BusinessOfferController] Query params - activeOnly: ${activeOnly}`);

      const offers = await BusinessOfferService.getByOwner(userId, {
        activeOnly: activeOnly === "true",
      });

      console.log(`[BusinessOfferController] Returning ${offers.length} offers`);
      res.json({success: true, data: offers});
    } catch (error) {
      console.error("[BusinessOfferController] Error getting my offers:", error);
      console.error("[BusinessOfferController] Error stack:", error.stack);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/business-offers/business/:businessId
   * Get offers by business
   */
  static async getByBusiness(req, res) {
    try {
      const {businessId} = req.params;
      const {activeOnly} = req.query;

      const offers = await BusinessOfferService.getByBusiness(businessId, {
        activeOnly: activeOnly !== "false", // Default to active only for public
      });

      res.json({success: true, data: offers});
    } catch (error) {
      console.error("Error getting business offers:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/business-offers/:id
   * Get a single offer
   */
  static async getById(req, res) {
    try {
      const {id} = req.params;
      const offer = await BusinessOfferService.getById(id);

      if (!offer) {
        return res.status(404).json({success: false, error: "Offer not found"});
      }

      // Increment view count
      await BusinessOfferService.incrementViews(id);

      res.json({success: true, data: offer});
    } catch (error) {
      console.error("Error getting offer:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/business-offers/:id
   * Update an offer
   */
  static async update(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        return res.status(403).json({
          success: false,
          error: "Only business accounts can update offers",
        });
      }

      const {id} = req.params;
      const result = await BusinessOfferService.update(id, req.body, userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error updating offer:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/business-offers/:id/deactivate
   * Deactivate an offer
   */
  static async deactivate(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        return res.status(403).json({
          success: false,
          error: "Only business accounts can deactivate offers",
        });
      }

      const {id} = req.params;
      await BusinessOfferService.deactivate(id, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error deactivating offer:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/business-offers/:id/reactivate
   * Reactivate an offer
   */
  static async reactivate(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        return res.status(403).json({
          success: false,
          error: "Only business accounts can reactivate offers",
        });
      }

      const {id} = req.params;
      const {newExpirationDate} = req.body;

      await BusinessOfferService.reactivate(id, userId, {newExpirationDate});
      res.json({success: true});
    } catch (error) {
      console.error("Error reactivating offer:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * DELETE /api/business-offers/:id
   * Delete an offer
   */
  static async delete(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        return res.status(403).json({
          success: false,
          error: "Only business accounts can delete offers",
        });
      }

      const {id} = req.params;
      await BusinessOfferService.delete(id, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error deleting offer:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/business-offers/:id/click
   * Track offer click
   */
  static async trackClick(req, res) {
    try {
      const {id} = req.params;
      await BusinessOfferService.incrementClicks(id);
      res.json({success: true});
    } catch (error) {
      console.error("Error tracking click:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/business-offers/:id/stats
   * Get offer statistics
   */
  static async getStats(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Verify user is a business account
      const isBusiness = await UserService.isBusiness(userId);
      if (!isBusiness) {
        return res.status(403).json({
          success: false,
          error: "Only business accounts can view offer statistics",
        });
      }

      const {id} = req.params;
      const stats = await BusinessOfferService.getStats(id, userId);
      res.json({success: true, data: stats});
    } catch (error) {
      console.error("Error getting offer stats:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = BusinessOfferController;

