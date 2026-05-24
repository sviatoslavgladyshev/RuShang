/**
 * Recommendations domain — ranks businesses for a given user context.
 *
 * Ranking factors (all optional; missing data degrades gracefully):
 *  - Favorited by the user         → strong positive signal
 *  - Previously booked             → moderate positive signal
 *  - isRecommended flag            → moderate positive signal
 *  - isPopular flag                → moderate positive signal
 *  - ratingAverage                 → continuous positive signal
 *  - ratingCount / reviewCount     → confidence multiplier
 *  - Category preference derived from past bookings → positive signal
 */

/**
 * @param {Object} opts
 * @param {Object}   opts.userProfile           – Firestore user document data (may be sparse)
 * @param {Array}    opts.businesses             – Array of serialized business objects
 * @param {string[]} opts.favorites              – Array of businessIds the user has favorited
 * @param {Array}    opts.bookings               – Array of serialized booking objects
 * @param {number}   opts.limit                  – Maximum number of results to return
 * @returns {Promise<Array>} Ranked slice of businesses
 */
async function rankBusinessesForUser({
  userProfile = {},
  businesses = [],
  favorites = [],
  bookings = [],
  limit = 12,
}) {
  if (!Array.isArray(businesses) || businesses.length === 0) {
    return [];
  }

  // Build a set of favorited business IDs for O(1) lookup.
  const favoritedIds = new Set(
    Array.isArray(favorites) ? favorites.filter(Boolean) : [],
  );

  // Derive category preferences from completed/confirmed bookings.
  const categoryFrequency = new Map();
  if (Array.isArray(bookings)) {
    for (const booking of bookings) {
      const cat = booking.businessCategory || booking.category;
      if (cat) {
        categoryFrequency.set(cat, (categoryFrequency.get(cat) || 0) + 1);
      }
    }
  }
  const maxCategoryFreq = categoryFrequency.size > 0
    ? Math.max(...categoryFrequency.values())
    : 0;

  // Build a set of previously-booked business IDs.
  const bookedBusinessIds = new Set(
    Array.isArray(bookings)
      ? bookings.map((b) => b.businessId).filter(Boolean)
      : [],
  );

  // Score each business.
  const scored = businesses.map((business) => {
    let score = 0;

    // Favorited by user → strongest signal.
    if (favoritedIds.has(business.id)) {
      score += 40;
    }

    // Previously booked → familiarity signal.
    if (bookedBusinessIds.has(business.id)) {
      score += 20;
    }

    // Platform-curated flags.
    if (business.isRecommended) score += 15;
    if (business.isPopular) score += 10;
    if (business.isFeatured) score += 8;
    if (business.isVerified) score += 3;

    // Rating signal (0–50 range, scaled).
    const rating = Number(business.ratingAverage || business.rating || 0);
    const ratingCount = Number(business.ratingCount || business.reviewCount || 0);
    if (rating > 0) {
      // Wilson-style confidence discount: scale down with low review counts.
      const confidence = ratingCount > 0 ? Math.min(1, ratingCount / 20) : 0;
      score += rating * 10 * confidence;
    }

    // Category preference signal.
    const cat = business.category;
    if (cat && categoryFrequency.has(cat) && maxCategoryFreq > 0) {
      const freqRatio = categoryFrequency.get(cat) / maxCategoryFreq;
      score += freqRatio * 12;
    }

    return {business, score};
  });

  // Sort descending by score, then by ratingAverage as tie-breaker.
  scored.sort((a, b) => {
    if (b.score !== a.score) return b.score - a.score;
    const ratingA = Number(a.business.ratingAverage || a.business.rating || 0);
    const ratingB = Number(b.business.ratingAverage || b.business.rating || 0);
    return ratingB - ratingA;
  });

  return scored.slice(0, limit).map(({business}) => business);
}

module.exports = {
  rankBusinessesForUser,
};
