/**
 * User Controller
 * Handles HTTP requests for user operations
 */

const UserService = require("../services/userService");
const BusinessService = require("../services/businessService");

class UserController {
  // ============= REGISTRATION =============

  /**
   * POST /api/users/register
   * Register a new user (individual)
   */
  static async register(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {email, firstName, lastName, phone, profileImageUrl} = req.body;

      if (!email || !firstName) {
        return res.status(400).json({success: false, error: "Email and firstName are required"});
      }

      const result = await UserService.registerIndividual(userId, {
        email,
        firstName,
        lastName,
        phone,
        profileImageUrl,
      });

      res.status(201).json({success: true, data: result});
    } catch (error) {
      console.error("Error registering user:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/users/register-business
   * Register a new business user
   */
  static async registerBusiness(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {
        email,
        firstName,
        lastName,
        phone,
        businessName,
        businessCategory,
        businessDescription,
        businessAddress,
        businessPhone,
        businessWebsite,
        businessImage,
      } = req.body;

      if (!email || !firstName || !businessName || !businessCategory) {
        return res.status(400).json({
          success: false,
          error: "Email, firstName, businessName and businessCategory are required",
        });
      }

      const result = await UserService.registerBusiness(userId, {
        email,
        firstName,
        lastName,
        phone,
        businessName,
        businessCategory,
        businessDescription,
        businessAddress,
        businessPhone,
        businessWebsite,
        businessImage,
      });

      res.status(201).json({success: true, data: result});
    } catch (error) {
      console.error("Error registering business:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * POST /api/users/upgrade-to-business
   * Upgrade individual account to business
   */
  static async upgradeToBusiness(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {
        businessName,
        businessCategory,
        businessDescription,
        businessAddress,
        businessPhone,
        businessWebsite,
        businessImage,
      } = req.body;

      if (!businessName || !businessCategory) {
        return res.status(400).json({
          success: false,
          error: "businessName and businessCategory are required",
        });
      }

      const result = await UserService.upgradeToBusiness(userId, {
        businessName,
        businessCategory,
        businessDescription,
        businessAddress,
        businessPhone,
        businessWebsite,
        businessImage,
      });

      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error upgrading to business:", error);
      if (error.message === "User is already a business account") {
        return res.status(400).json({success: false, error: error.message});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  // ============= PROFILE =============

  /**
   * GET /api/users/me
   * Get current user profile
   */
  static async getProfile(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const user = await UserService.getById(userId);
      if (!user) {
        return res.status(404).json({success: false, error: "User not found"});
      }

      res.json({success: true, data: user});
    } catch (error) {
      console.error("Error getting profile:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/users/me
   * Update current user profile
   */
  static async updateProfile(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      // Only allow updating safe fields
      const {firstName, lastName, phone, profileImageUrl, location, preferences} = req.body;
      const updateData = {};

      if (firstName !== undefined) updateData.firstName = firstName;
      if (lastName !== undefined) updateData.lastName = lastName;
      if (phone !== undefined) updateData.phone = phone;
      if (profileImageUrl !== undefined) updateData.profileImageUrl = profileImageUrl;
      if (location !== undefined) updateData.location = location;
      if (preferences !== undefined) updateData.preferences = preferences;

      const result = await UserService.update(userId, updateData);
      res.json({success: true, data: result});
    } catch (error) {
      console.error("Error updating profile:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/users/me/business
   * Get current user's business profile
   */
  static async getBusinessProfile(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const business = await UserService.getBusinessProfile(userId);
      if (!business) {
        return res.status(404).json({success: false, error: "Business not found"});
      }

      res.json({success: true, data: business});
    } catch (error) {
      console.error("Error getting business profile:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/users/me/dashboard
   * Get business dashboard
   */
  static async getDashboard(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const dashboard = await BusinessService.getDashboard(userId);
      res.json({success: true, data: dashboard});
    } catch (error) {
      console.error("Error getting dashboard:", error);
      if (error.message === "No business found") {
        return res.status(404).json({success: false, error: "No business found"});
      }
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/users/me/stats
   * Get user statistics
   */
  static async getStats(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      const {type} = req.query; // 'user' or 'business'

      let stats;
      if (type === "business") {
        stats = await UserService.getBusinessStats(userId);
      } else {
        stats = await UserService.getStats(userId);
      }

      res.json({success: true, data: stats});
    } catch (error) {
      console.error("Error getting stats:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  // ============= ONLINE STATUS =============

  /**
   * PUT /api/users/me/online
   * Set user as online
   */
  static async goOnline(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      await UserService.goOnline(userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error going online:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/users/me/offline
   * Set user as offline
   */
  static async goOffline(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      await UserService.goOffline(userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error going offline:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * PUT /api/users/me/heartbeat
   * Update online heartbeat
   */
  static async heartbeat(req, res) {
    try {
      const userId = req.user?.uid;
      if (!userId) {
        return res.status(401).json({success: false, error: "Unauthorized"});
      }

      await UserService.heartbeat(userId);
      res.json({success: true});
    } catch (error) {
      console.error("Error heartbeat:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/users/:id/online-status
   * Get user's online status
   */
  static async getOnlineStatus(req, res) {
    try {
      const {id} = req.params;
      const status = await UserService.getOnlineStatus(id);

      if (!status) {
        return res.status(404).json({success: false, error: "User not found"});
      }

      res.json({success: true, data: status});
    } catch (error) {
      console.error("Error getting online status:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/businesses/:id/online-status
   * Get business's online status
   */
  static async getBusinessOnlineStatus(req, res) {
    try {
      const {id} = req.params;
      const status = await UserService.getBusinessOnlineStatus(id);

      if (!status) {
        return res.status(404).json({success: false, error: "Business not found"});
      }

      res.json({success: true, data: status});
    } catch (error) {
      console.error("Error getting business online status:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }

  /**
   * GET /api/users/:id
   * Get a user's public profile
   */
  static async getPublicProfile(req, res) {
    try {
      const {id} = req.params;
      const user = await UserService.getById(id);

      if (!user) {
        return res.status(404).json({success: false, error: "User not found"});
      }

      // Only return public info
      const publicProfile = {
        id: user.id,
        firstName: user.firstName,
        profileImageUrl: user.profileImageUrl,
        accountType: user.accountType,
        isOnline: user.isOnline || false,
        lastSeenAt: user.lastSeenAt,
      };

      res.json({success: true, data: publicProfile});
    } catch (error) {
      console.error("Error getting public profile:", error);
      res.status(500).json({success: false, error: error.message});
    }
  }
}

module.exports = UserController;

