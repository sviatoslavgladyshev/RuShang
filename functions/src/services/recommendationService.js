/**
 * Recommendation Service
 * Provides personalized recommendations for businesses and individuals
 * Uses collaborative filtering, content-based filtering, and popularity signals
 */

const admin = require("firebase-admin");
const db = admin.firestore();

class RecommendationService {
  /**
   * Get personalized business recommendations for an individual user
   * Based on: preferences, past bookings, location, similar users
   */
  static async getRecommendationsForUser(userId, options = {}) {
    const {limit = 10, excludeIds = []} = options;

    try {
      // Get user data
      const userDoc = await db.collection("users").doc(userId).get();
      const user = userDoc.exists ? userDoc.data() : {};

      // Get user's booking history
      const bookingsSnapshot = await db.collection("serviceRequests")
          .where("userId", "==", userId)
          .orderBy("createdAt", "desc")
          .limit(50)
          .get();

      const bookings = bookingsSnapshot.docs.map((doc) => doc.data());

      // Extract patterns from booking history
      const categoryFrequency = {};
      const bookedBusinessIds = [];
      const priceRange = {min: Infinity, max: 0};

      bookings.forEach((booking) => {
        if (booking.businessCategory) {
          categoryFrequency[booking.businessCategory] =
            (categoryFrequency[booking.businessCategory] || 0) + 1;
        }
        if (booking.businessId) {
          bookedBusinessIds.push(booking.businessId);
        }
        if (booking.finalPrice || booking.estimatedPrice) {
          const price = booking.finalPrice || booking.estimatedPrice;
          priceRange.min = Math.min(priceRange.min, price);
          priceRange.max = Math.max(priceRange.max, price);
        }
      });

      // Determine preferred categories
      const preferredCategories = Object.entries(categoryFrequency)
          .sort((a, b) => b[1] - a[1])
          .slice(0, 5)
          .map(([cat]) => cat);

      // Also include explicit preferences
      if (user.preferences?.categories) {
        preferredCategories.push(...user.preferences.categories);
      }

      // Get all potential businesses
      const businessesSnapshot = await db.collection("businesses")
          .limit(200)
          .get();

      const businesses = businessesSnapshot.docs
          .map((doc) => ({id: doc.id, ...doc.data()}))
          .filter((b) =>
            !excludeIds.includes(b.id) &&
            !bookedBusinessIds.includes(b.id), // Exclude already booked
          );

      // Score each business
      const scoredBusinesses = businesses.map((business) => {
        let score = 0;
        const reasons = [];

        // Category match with user preferences
        if (preferredCategories.includes(business.category)) {
          const categoryRank = preferredCategories.indexOf(business.category);
          score += 30 - (categoryRank * 5); // Higher rank = more points
          reasons.push("matches_preferences");
        }

        // Rating quality
        if (business.rating) {
          score += business.rating * 5; // Up to 25 points
          if (business.rating >= 4.5) {
            reasons.push("highly_rated");
          }
        }

        // Review count (social proof)
        if (business.reviewCount) {
          score += Math.min(business.reviewCount / 5, 15);
          if (business.reviewCount > 50) {
            reasons.push("popular");
          }
        }

        // Location proximity
        if (user.location && business.location) {
          const distance = this._calculateDistance(
              user.location.lat,
              user.location.lng,
              business.location.lat,
              business.location.lng,
          );
          if (distance < 5) {
            score += 20;
            reasons.push("nearby");
          } else if (distance < 20) {
            score += 10;
            reasons.push("in_your_area");
          } else if (distance < 50) {
            score += 5;
          }
        }

        // Featured/popular flags
        if (business.isFeatured) {
          score += 10;
          reasons.push("featured");
        }
        if (business.isRecommended) {
          score += 8;
        }

        // New business bonus (for discovery)
        if (business.createdAt) {
          const daysSinceCreated = (Date.now() -
            (business.createdAt.toDate?.() || new Date(business.createdAt)).getTime()) /
            (1000 * 60 * 60 * 24);
          if (daysSinceCreated < 30) {
            score += 5;
            reasons.push("new");
          }
        }

        // Has active offers bonus
        if (business.hasActiveOffers) {
          score += 10;
          reasons.push("has_offers");
        }

        return {
          ...business,
          recommendationScore: score,
          recommendationReasons: reasons,
        };
      });

      // Sort by score and return top results
      return scoredBusinesses
          .filter((b) => b.recommendationScore > 10)
          .sort((a, b) => b.recommendationScore - a.recommendationScore)
          .slice(0, limit)
          .map((b) => ({
            id: b.id,
            title: b.title,
            image: b.image,
            category: b.category,
            rating: b.rating,
            reviewCount: b.reviewCount,
            address: b.address,
            recommendationScore: b.recommendationScore,
            recommendationReasons: b.recommendationReasons,
          }));
    } catch (error) {
      console.error("Error getting user recommendations:", error);
      return [];
    }
  }

  /**
   * Get B2B partnership recommendations for a business
   * Suggests complementary businesses for potential collaborations
   */
  static async getB2BRecommendationsForBusiness(businessId, options = {}) {
    const {limit = 10} = options;

    try {
      // Get the business data
      const businessDoc = await db.collection("businesses").doc(businessId).get();
      if (!businessDoc.exists) {
        return [];
      }
      const business = {id: businessDoc.id, ...businessDoc.data()};

      // Get existing B2B connections
      const existingOffersSnapshot = await db.collection("b2bOffers")
          .where("senderBusinessId", "==", businessId)
          .get();

      const existingPartnerIds = existingOffersSnapshot.docs.map((doc) =>
        doc.data().targetBusinessId,
      );

      // Get all other businesses
      const allBusinessesSnapshot = await db.collection("businesses")
          .limit(100)
          .get();

      const candidates = allBusinessesSnapshot.docs
          .map((doc) => ({id: doc.id, ...doc.data()}))
          .filter((b) =>
            b.id !== businessId &&
            b.ownerId !== business.ownerId &&
            !existingPartnerIds.includes(b.id),
          );

      // Score each candidate
      const scoredCandidates = candidates.map((candidate) => {
        let score = 0;
        const reasons = [];

        // Complementary category check
        const complementary = this._getComplementaryCategories(business.category);
        if (complementary.includes(candidate.category)) {
          score += 40;
          reasons.push("complementary_services");
        }

        // Same category = potential referral partnership
        if (candidate.category === business.category) {
          score += 20;
          reasons.push("same_industry");
        }

        // Location proximity
        if (business.location && candidate.location) {
          const distance = this._calculateDistance(
              business.location.lat,
              business.location.lng,
              candidate.location.lat,
              candidate.location.lng,
          );
          if (distance < 5) {
            score += 25;
            reasons.push("nearby");
          } else if (distance < 20) {
            score += 15;
            reasons.push("same_area");
          }
        }

        // Quality indicators
        if (candidate.rating >= 4.5) {
          score += 20;
          reasons.push("highly_rated");
        } else if (candidate.rating >= 4.0) {
          score += 10;
        }

        // Popularity
        if (candidate.isPopular || candidate.isFeatured) {
          score += 15;
          reasons.push("popular");
        }

        // Similar size/scale (if we have revenue/employee data)
        if (business.size && candidate.size === business.size) {
          score += 10;
          reasons.push("similar_scale");
        }

        return {
          ...candidate,
          partnerScore: score,
          partnerReasons: reasons,
        };
      });

      return scoredCandidates
          .filter((c) => c.partnerScore > 20)
          .sort((a, b) => b.partnerScore - a.partnerScore)
          .slice(0, limit)
          .map((b) => ({
            id: b.id,
            title: b.title,
            image: b.image,
            category: b.category,
            rating: b.rating,
            reviewCount: b.reviewCount,
            address: b.address,
            partnerScore: b.partnerScore,
            partnerReasons: b.partnerReasons,
          }));
    } catch (error) {
      console.error("Error getting B2B recommendations:", error);
      return [];
    }
  }

  /**
   * Get trending businesses in a category or overall
   */
  static async getTrending(options = {}) {
    const {category, limit = 10, timeframeDays = 7} = options;

    try {
      const cutoffDate = new Date();
      cutoffDate.setDate(cutoffDate.getDate() - timeframeDays);

      // Get recent service requests grouped by business
      let requestsQuery = db.collection("serviceRequests")
          .where("createdAt", ">=", cutoffDate);

      if (category) {
        requestsQuery = requestsQuery.where("businessCategory", "==", category);
      }

      const requestsSnapshot = await requestsQuery.limit(500).get();

      // Count requests per business
      const businessRequestCounts = {};
      requestsSnapshot.docs.forEach((doc) => {
        const data = doc.data();
        if (data.businessId) {
          businessRequestCounts[data.businessId] =
            (businessRequestCounts[data.businessId] || 0) + 1;
        }
      });

      // Get business details for top businesses
      const topBusinessIds = Object.entries(businessRequestCounts)
          .sort((a, b) => b[1] - a[1])
          .slice(0, limit)
          .map(([id]) => id);

      if (topBusinessIds.length === 0) {
        // Fallback to popular businesses
        let fallbackQuery = db.collection("businesses")
            .where("isPopular", "==", true);
        if (category) {
          fallbackQuery = fallbackQuery.where("category", "==", category);
        }
        const fallbackSnapshot = await fallbackQuery.limit(limit).get();
        return fallbackSnapshot.docs.map((doc) => ({
          id: doc.id,
          ...doc.data(),
          trendingReason: "popular",
        }));
      }

      const businessesPromises = topBusinessIds.map((id) =>
        db.collection("businesses").doc(id).get(),
      );
      const businessDocs = await Promise.all(businessesPromises);

      return businessDocs
          .filter((doc) => doc.exists)
          .map((doc, index) => ({
            id: doc.id,
            ...doc.data(),
            requestCount: businessRequestCounts[doc.id],
            trendingRank: index + 1,
            trendingReason: "high_demand",
          }));
    } catch (error) {
      console.error("Error getting trending businesses:", error);
      return [];
    }
  }

  /**
   * Get "You might also like" based on a specific business
   */
  static async getSimilarBusinesses(businessId, options = {}) {
    const {limit = 6} = options;

    try {
      const businessDoc = await db.collection("businesses").doc(businessId).get();
      if (!businessDoc.exists) return [];

      const business = businessDoc.data();

      // Find businesses in same category
      const query = db.collection("businesses")
          .where("category", "==", business.category);

      const snapshot = await query.limit(50).get();

      const similar = snapshot.docs
          .filter((doc) => doc.id !== businessId)
          .map((doc) => {
            const data = doc.data();
            let score = 0;

            // Same subcategory
            if (data.subcategory === business.subcategory) {
              score += 30;
            }

            // Similar rating
            if (business.rating && data.rating) {
              const ratingDiff = Math.abs(business.rating - data.rating);
              score += Math.max(0, 20 - ratingDiff * 5);
            }

            // Location proximity
            if (business.location && data.location) {
              const distance = this._calculateDistance(
                  business.location.lat,
                  business.location.lng,
                  data.location.lat,
                  data.location.lng,
              );
              if (distance < 10) score += 20;
              else if (distance < 30) score += 10;
            }

            // Similar price range
            if (business.priceRange && data.priceRange === business.priceRange) {
              score += 15;
            }

            return {
              id: doc.id,
              ...data,
              similarityScore: score,
            };
          })
          .sort((a, b) => b.similarityScore - a.similarityScore)
          .slice(0, limit);

      return similar;
    } catch (error) {
      console.error("Error getting similar businesses:", error);
      return [];
    }
  }

  /**
   * Get services recommended for a user based on their profile
   */
  static async getRecommendedServices(userId, options = {}) {
    const {limit = 10} = options;

    try {
      // Get user's past service requests
      const requestsSnapshot = await db.collection("serviceRequests")
          .where("userId", "==", userId)
          .where("status", "==", "completed")
          .orderBy("createdAt", "desc")
          .limit(20)
          .get();

      const completedServices = new Set();
      const preferredCategories = [];

      requestsSnapshot.docs.forEach((doc) => {
        const data = doc.data();
        if (data.serviceName) completedServices.add(data.serviceName);
        if (data.businessCategory) preferredCategories.push(data.businessCategory);
      });

      // Get services from popular businesses in preferred categories
      const servicesResults = [];

      for (const category of [...new Set(preferredCategories)].slice(0, 3)) {
        const businessesSnapshot = await db.collection("businesses")
            .where("category", "==", category)
            .where("isPopular", "==", true)
            .limit(5)
            .get();

        for (const businessDoc of businessesSnapshot.docs) {
          const servicesSnapshot = await db.collection("businesses")
              .doc(businessDoc.id)
              .collection("services")
              .limit(5)
              .get();

          servicesSnapshot.docs.forEach((serviceDoc) => {
            const service = serviceDoc.data();
            if (!completedServices.has(service.name)) {
              servicesResults.push({
                id: serviceDoc.id,
                businessId: businessDoc.id,
                businessName: businessDoc.data().title,
                businessImage: businessDoc.data().image,
                ...service,
                category,
              });
            }
          });
        }
      }

      return servicesResults.slice(0, limit);
    } catch (error) {
      console.error("Error getting recommended services:", error);
      return [];
    }
  }

  /**
   * Complementary categories mapping
   */
  static _getComplementaryCategories(category) {
    const map = {
      "restaurant": ["hotel", "event_venue", "catering", "photography", "entertainment"],
      "hotel": ["restaurant", "travel", "spa", "tour", "transportation"],
      "spa": ["hotel", "gym", "beauty_salon", "wellness", "yoga"],
      "gym": ["spa", "nutrition", "sports", "wellness", "physiotherapy"],
      "beauty_salon": ["spa", "photography", "fashion", "wedding"],
      "photography": ["event_venue", "beauty_salon", "wedding", "marketing"],
      "event_venue": ["catering", "photography", "florist", "entertainment", "decor"],
      "wedding": ["photography", "florist", "catering", "event_venue", "beauty_salon", "jewelry"],
      "retail": ["delivery", "marketing", "packaging", "logistics"],
      "technology": ["marketing", "consulting", "design", "training"],
      "education": ["tutoring", "books", "technology", "consulting"],
      "healthcare": ["pharmacy", "wellness", "gym", "nutrition"],
      "real_estate": ["construction", "interior_design", "moving", "legal"],
    };
    return map[category?.toLowerCase()] || [];
  }

  /**
   * Calculate distance between coordinates
   */
  static _calculateDistance(lat1, lon1, lat2, lon2) {
    if (!lat1 || !lon1 || !lat2 || !lon2) return Infinity;
    const R = 6371;
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  }
}

module.exports = RecommendationService;

