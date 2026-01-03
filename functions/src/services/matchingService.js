/**
 * Matching Service
 * Intelligently matches offers, requests, and businesses with relevant recipients
 * Uses category matching, location proximity, preferences, and activity history
 */

const admin = require("firebase-admin");
const db = admin.firestore();

class MatchingService {
  /**
   * Find businesses that match a service request or offer
   * @param {Object} criteria - Matching criteria
   * @returns {Array} Matched businesses with relevance scores
   */
  static async findMatchingBusinesses(criteria) {
    const {
      category,
      subcategory,
      location,
      radiusKm = 50,
      minRating = 0,
      excludeBusinessIds = [],
      limit = 20,
    } = criteria;

    try {
      let query = db.collection("businesses")
          .where("isActive", "!=", false);

      // Filter by category if provided
      if (category) {
        query = query.where("category", "==", category);
      }

      const snapshot = await query.limit(100).get();

      const businesses = snapshot.docs
          .map((doc) => ({id: doc.id, ...doc.data()}))
          .filter((b) => !excludeBusinessIds.includes(b.id));

      // Score each business
      const scoredBusinesses = businesses.map((business) => {
        let score = 0;

        // Category match (high weight)
        if (category && business.category === category) {
          score += 30;
        }

        // Subcategory match (higher specificity)
        if (subcategory && business.subcategory === subcategory) {
          score += 20;
        }

        // Rating bonus
        if (business.rating) {
          score += Math.min(business.rating * 4, 20); // Max 20 points for 5-star
        }

        // Review count bonus (popularity indicator)
        if (business.reviewCount) {
          score += Math.min(business.reviewCount / 10, 10); // Max 10 points
        }

        // Featured/popular bonus
        if (business.isFeatured) score += 10;
        if (business.isPopular) score += 5;
        if (business.isRecommended) score += 5;

        // Location proximity (if both have coordinates)
        if (location && business.location) {
          const distance = this._calculateDistance(
              location.lat,
              location.lng,
              business.location.lat,
              business.location.lng,
          );
          if (distance <= radiusKm) {
            // Closer = higher score
            score += Math.max(0, 15 - (distance / radiusKm) * 15);
          } else {
            score -= 10; // Penalty for being outside radius
          }
        }

        // Filter by minimum rating
        if (business.rating && business.rating < minRating) {
          score -= 50;
        }

        return {...business, matchScore: score};
      });

      // Sort by score and limit
      return scoredBusinesses
          .filter((b) => b.matchScore > 0)
          .sort((a, b) => b.matchScore - a.matchScore)
          .slice(0, limit);
    } catch (error) {
      console.error("Error finding matching businesses:", error);
      return [];
    }
  }

  /**
   * Find users/individuals who might be interested in an offer
   * Based on their activity, preferences, and location
   */
  static async findMatchingUsers(criteria) {
    const {
      category,
      location,
      radiusKm = 50,
      excludeUserIds = [],
      limit = 50,
    } = criteria;

    try {
      // Get users with matching preferences
      const usersQuery = db.collection("users")
          .where("accountType", "==", "individual");

      const usersSnapshot = await usersQuery.limit(200).get();

      const users = usersSnapshot.docs
          .map((doc) => ({id: doc.id, ...doc.data()}))
          .filter((u) => !excludeUserIds.includes(u.id));

      // Score each user based on relevance
      const scoredUsers = await Promise.all(users.map(async (user) => {
        let score = 0;

        // Check user preferences
        if (user.preferences && category) {
          if (user.preferences.categories?.includes(category)) {
            score += 30;
          }
        }

        // Check user's past bookings/requests in this category
        const userRequests = await db.collection("serviceRequests")
            .where("userId", "==", user.id)
            .limit(20)
            .get();

        const categoryBookings = userRequests.docs.filter((doc) => {
          const data = doc.data();
          return data.businessCategory === category;
        }).length;

        score += Math.min(categoryBookings * 5, 25); // Max 25 points for history

        // Location proximity
        if (location && user.location) {
          const distance = this._calculateDistance(
              location.lat,
              location.lng,
              user.location.lat,
              user.location.lng,
          );
          if (distance <= radiusKm) {
            score += Math.max(0, 20 - (distance / radiusKm) * 20);
          }
        }

        // Active user bonus (recently used app)
        if (user.lastActiveAt) {
          const daysSinceActive = (Date.now() - user.lastActiveAt.toDate().getTime()) / (1000 * 60 * 60 * 24);
          if (daysSinceActive < 7) score += 15;
          else if (daysSinceActive < 30) score += 10;
          else if (daysSinceActive < 90) score += 5;
        }

        // Notification preferences check
        if (user.notificationPreferences?.offers === false) {
          score = -100; // Don't notify if user opted out
        }

        return {...user, matchScore: score};
      }));

      return scoredUsers
          .filter((u) => u.matchScore > 0)
          .sort((a, b) => b.matchScore - a.matchScore)
          .slice(0, limit);
    } catch (error) {
      console.error("Error finding matching users:", error);
      return [];
    }
  }

  /**
   * Find businesses that might benefit from a B2B partnership
   */
  static async findB2BPartnerCandidates(senderBusiness) {
    try {
      const {category, location, id: senderId} = senderBusiness;

      // Find complementary businesses
      const allBusinesses = await db.collection("businesses")
          .where("ownerId", "!=", senderBusiness.ownerId || "")
          .limit(100)
          .get();

      const candidates = allBusinesses.docs
          .map((doc) => ({id: doc.id, ...doc.data()}))
          .filter((b) => b.id !== senderId);

      const scoredCandidates = candidates.map((business) => {
        let score = 0;
        const matchReason = [];

        // Same category = potential collaboration
        if (business.category === category) {
          score += 15;
          matchReason.push("same_category");
        }

        // Complementary categories (define relationships)
        const complementaryCategories = this._getComplementaryCategories(category);
        if (complementaryCategories.includes(business.category)) {
          score += 25;
          matchReason.push("complementary_category");
        }

        // Location proximity for local partnerships
        if (location && business.location) {
          const distance = this._calculateDistance(
              location.lat,
              location.lng,
              business.location.lat,
              business.location.lng,
          );
          if (distance < 10) {
            score += 20;
            matchReason.push("nearby");
          } else if (distance < 50) {
            score += 10;
            matchReason.push("same_area");
          }
        }

        // High-rated businesses are better partners
        if (business.rating >= 4.5) {
          score += 15;
          matchReason.push("highly_rated");
        } else if (business.rating >= 4.0) {
          score += 10;
        }

        // Popular businesses
        if (business.isPopular || business.isFeatured) {
          score += 10;
          matchReason.push("popular");
        }

        return {...business, matchScore: score, matchReasons: matchReason};
      });

      return scoredCandidates
          .filter((b) => b.matchScore > 20)
          .sort((a, b) => b.matchScore - a.matchScore)
          .slice(0, 20);
    } catch (error) {
      console.error("Error finding B2B partners:", error);
      return [];
    }
  }

  /**
   * Get complementary business categories for B2B matching
   */
  static _getComplementaryCategories(category) {
    const complementaryMap = {
      "restaurant": ["hotel", "event_venue", "catering", "photography"],
      "hotel": ["restaurant", "travel", "event_venue", "spa"],
      "spa": ["hotel", "gym", "beauty_salon", "wellness"],
      "gym": ["spa", "nutrition", "sports", "wellness"],
      "beauty_salon": ["spa", "photography", "event_venue", "fashion"],
      "photography": ["event_venue", "beauty_salon", "wedding", "fashion"],
      "event_venue": ["catering", "photography", "florist", "entertainment"],
      "florist": ["event_venue", "wedding", "gift_shop"],
      "wedding": ["photography", "florist", "catering", "event_venue", "beauty_salon"],
      "travel": ["hotel", "restaurant", "photography", "adventure"],
      "retail": ["delivery", "marketing", "packaging"],
      "construction": ["architecture", "interior_design", "real_estate"],
      "technology": ["marketing", "consulting", "design"],
    };

    return complementaryMap[category?.toLowerCase()] || [];
  }

  /**
   * Calculate distance between two coordinates (Haversine formula)
   */
  static _calculateDistance(lat1, lon1, lat2, lon2) {
    if (!lat1 || !lon1 || !lat2 || !lon2) return Infinity;

    const R = 6371; // Earth's radius in km
    const dLat = this._toRad(lat2 - lat1);
    const dLon = this._toRad(lon2 - lon1);
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(this._toRad(lat1)) * Math.cos(this._toRad(lat2)) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  static _toRad(deg) {
    return deg * (Math.PI / 180);
  }

  /**
   * Create targeted notifications for matched recipients
   */
  static async notifyMatchedRecipients(recipients, notification) {
    const {
      type, // 'offer', 'b2b_offer', 'service_request'
      title,
      body,
      data,
      senderId,
    } = notification;

    const batch = db.batch();
    const now = admin.firestore.FieldValue.serverTimestamp();

    // Limit to avoid spam (max 20 targeted notifications per offer)
    const topRecipients = recipients.slice(0, 20);

    for (const recipient of topRecipients) {
      const notificationRef = db.collection("notifications").doc();
      batch.set(notificationRef, {
        recipientId: recipient.id,
        recipientType: recipient.accountType || "individual",
        type,
        title,
        body,
        data: {
          ...data,
          matchScore: recipient.matchScore,
          matchReasons: recipient.matchReasons || [],
        },
        senderId,
        read: false,
        createdAt: now,
      });
    }

    await batch.commit();
    console.log(`Sent ${topRecipients.length} targeted notifications for ${type}`);

    return topRecipients.length;
  }
}

module.exports = MatchingService;

