/**
 * Business Controller
 * Handles HTTP requests for businesses
 */

const BusinessService = require("../services/businessService");

class BusinessController {
  /**
   * GET /api/businesses
   */
  static async getAll(req, res) {
    try {
      const {category, isPopular, isFeatured, isRecommended, limit} = req.query;

      const businesses = await BusinessService.getAll({
        category,
        isPopular: isPopular === "true" ? true : undefined,
        isFeatured: isFeatured === "true" ? true : undefined,
        isRecommended: isRecommended === "true" ? true : undefined,
        limit: limit ? parseInt(limit) : 50,
      });

      res.json({success: true, data: businesses});
    } catch (error) {
      console.error("Error getting businesses:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/search
   */
  static async search(req, res) {
    try {
      const {q, limit} = req.query;

      if (!q) {
        return res.status(400).json({success: false, error: "Query parameter \"q\" is required"});
      }

      const businesses = await BusinessService.search(q, limit ? parseInt(limit) : 20);
      res.json({success: true, data: businesses});
    } catch (error) {
      console.error("Error searching businesses:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/:id
   */
  static async getById(req, res) {
    try {
      const {id} = req.params;
      const business = await BusinessService.getById(id);

      if (!business) {
        return res.status(404).json({success: false, error: "Business not found"});
      }

      res.json({success: true, data: business});
    } catch (error) {
      console.error("Error getting business:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/businesses
   * Requires authentication
   */
  static async create(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const result = await BusinessService.create(req.body, userId);
      res.status(201).json({success: true, data: result});
    } catch (error) {
      console.error("Error creating business:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/businesses/:id
   * Requires authentication
   */
  static async update(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const result = await BusinessService.update(id, req.body, userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error updating business:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * DELETE /api/businesses/:id
   * Requires authentication
   */
  static async delete(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      await BusinessService.delete(id, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error deleting business:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/my
   * Get current user's businesses
   */
  static async getMyBusinesses(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const businesses = await BusinessService.getByOwner(userId);
      res.json({success: true, data: businesses});
    } catch (error) {
      console.error("Error getting my businesses:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/:id/services
   * Get services offered by a business
   */
  static async getServices(req, res) {
    try {
      const {id} = req.params;
      const services = await BusinessService.getServices(id);
      res.json({success: true, data: services});
    } catch (error) {
      console.error("Error getting services:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/businesses/:id/services
   * Add a service to a business
   */
  static async addService(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const result = await BusinessService.addService(id, req.body, userId);
      res.status(201).json({success: true, data: result});
    } catch (error) {
      console.error("Error adding service:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/businesses/:id/services/:serviceId
   * Update a service
   */
  static async updateService(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id, serviceId} = req.params;
      const result = await BusinessService.updateService(id, serviceId, req.body, userId);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error updating service:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * DELETE /api/businesses/:id/services/:serviceId
   * Delete a service
   */
  static async deleteService(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id, serviceId} = req.params;
      await BusinessService.deleteService(id, serviceId, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error deleting service:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  // ============= POSTS/UPDATES =============

  /**
   * POST /api/businesses/:id/posts
   * Post an update/announcement
   */
  static async postUpdate(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const result = await BusinessService.postUpdate(id, req.body, userId);
      res.status(201).json({success: true, data: result});
    } catch (error) {
      console.error("Error posting update:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/:id/posts
   * Get business posts
   */
  static async getPosts(req, res) {
    try {
      const {id} = req.params;
      const {limit} = req.query;
      const posts = await BusinessService.getPosts(id, {limit: limit ? parseInt(limit) : 20});
      res.json({success: true, data: posts});
    } catch (error) {
      console.error("Error getting posts:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * DELETE /api/businesses/:id/posts/:postId
   * Delete a post
   */
  static async deletePost(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id, postId} = req.params;
      await BusinessService.deletePost(id, postId, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error deleting post:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  // ============= PHOTOS =============

  /**
   * POST /api/businesses/:id/photos
   * Add a photo
   */
  static async addPhoto(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {url, caption} = req.body;

      if (!url) {
        return res.status(400).json({success: false, error: "Photo URL is required"});
      }

      const result = await BusinessService.addPhoto(id, url, caption, userId);
      res.status(201).json({success: true, data: result});
    } catch (error) {
      console.error("Error adding photo:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/:id/photos
   * Get business photos
   */
  static async getPhotos(req, res) {
    try {
      const {id} = req.params;
      const photos = await BusinessService.getPhotos(id);
      res.json({success: true, data: photos});
    } catch (error) {
      console.error("Error getting photos:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  // ============= WORKING HOURS =============

  /**
   * PUT /api/businesses/:id/working-hours
   * Update working hours
   */
  static async updateWorkingHours(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {id} = req.params;
      const {workingHours} = req.body;

      await BusinessService.updateWorkingHours(id, workingHours, userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error updating working hours:", error);
      if (error.message === "Unauthorized") {
        return res.status(403).json({success: false, error: "Forbidden"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/:id/online-status
   * Get business online status
   */
  static async getOnlineStatus(req, res) {
    try {
      const {id} = req.params;
      const business = await BusinessService.getById(id);

      if (!business) {
        return res.status(404).json({success: false, error: "Business not found"});
      }

      res.json({
        success: true,
        data: {
          isOnline: business.isOnline || false,
          lastSeenAt: business.lastSeenAt,
        },
      });
    } catch (error) {
      console.error("Error getting online status:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = BusinessController;

