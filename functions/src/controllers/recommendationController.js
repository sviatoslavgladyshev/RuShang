/**
 * Recommendation Controller
 * Handles HTTP requests for recommendations
 */

const RecommendationService = require("../services/recommendationService");
const MatchingService = require("../services/matchingService");

class RecommendationController {
  /**
   * GET /api/recommendations/for-user
   * Get personalized business recommendations for the current user
   */
  static async getForUser(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {limit, excludeIds} = req.query;

      const recommendations = await RecommendationService.getRecommendationsForUser(
          userId,
          {
            limit: limit ? parseInt(limit) : 10,
            excludeIds: excludeIds ? excludeIds.split(",") : [],
          },
      );

      res.json({success: true, data: recommendations});
    } catch (error) {
      console.error("Error getting user recommendations:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/recommendations/for-business/:businessId
   * Get B2B partnership recommendations for a business
   */
  static async getForBusiness(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {businessId} = req.params;
      const {limit} = req.query;

      const recommendations = await RecommendationService.getB2BRecommendationsForBusiness(
          businessId,
          {limit: limit ? parseInt(limit) : 10},
      );

      res.json({success: true, data: recommendations});
    } catch (error) {
      console.error("Error getting B2B recommendations:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/recommendations/trending
   * Get trending businesses
   */
  static async getTrending(req, res) {
    try {
      const {category, limit, days} = req.query;

      const trending = await RecommendationService.getTrending({
        category,
        limit: limit ? parseInt(limit) : 10,
        timeframeDays: days ? parseInt(days) : 7,
      });

      res.json({success: true, data: trending});
    } catch (error) {
      console.error("Error getting trending:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/recommendations/similar/:businessId
   * Get similar businesses
   */
  static async getSimilar(req, res) {
    try {
      const {businessId} = req.params;
      const {limit} = req.query;

      const similar = await RecommendationService.getSimilarBusinesses(
          businessId,
          {limit: limit ? parseInt(limit) : 6},
      );

      res.json({success: true, data: similar});
    } catch (error) {
      console.error("Error getting similar businesses:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/recommendations/services
   * Get recommended services for the current user
   */
  static async getRecommendedServices(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {limit} = req.query;

      const services = await RecommendationService.getRecommendedServices(
          userId,
          {limit: limit ? parseInt(limit) : 10},
      );

      res.json({success: true, data: services});
    } catch (error) {
      console.error("Error getting recommended services:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/recommendations/match-businesses
   * Find businesses matching specific criteria (for offers/requests)
   */
  static async matchBusinesses(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {category, subcategory, location, radiusKm, minRating, limit} = req.body;

      const matches = await MatchingService.findMatchingBusinesses({
        category,
        subcategory,
        location,
        radiusKm,
        minRating,
        limit: limit || 20,
      });

      res.json({success: true, data: matches});
    } catch (error) {
      console.error("Error matching businesses:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/recommendations/match-users
   * Find users matching specific criteria (for targeted offers)
   */
  static async matchUsers(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {category, location, radiusKm, limit} = req.body;

      const matches = await MatchingService.findMatchingUsers({
        category,
        location,
        radiusKm,
        limit: limit || 50,
      });

      res.json({success: true, data: matches});
    } catch (error) {
      console.error("Error matching users:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = RecommendationController;

