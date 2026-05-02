const path = require('path');
const {spawn} = require('child_process');

let torchRuntimeState = 'unknown';

function normalizeToken(value) {
  return String(value || '')
      .trim()
      .toLowerCase();
}

function pushWeighted(counter, key, weight) {
  if (!key || !Number.isFinite(weight) || weight <= 0) return;
  counter[key] = (counter[key] || 0) + weight;
}

function buildInteractionBusinessIds({favorites = [], bookings = []}) {
  const ids = new Set();
  favorites.forEach((businessId) => {
    const normalized = normalizeToken(businessId);
    if (normalized) ids.add(normalized);
  });
  bookings.forEach((booking) => {
    const normalized = normalizeToken(booking?.businessId);
    if (normalized) ids.add(normalized);
  });
  return ids;
}

function buildPreferenceProfile({userProfile = {}, businesses = [], favorites = [], bookings = []}) {
  const businessById = new Map(
      businesses.map((business) => [normalizeToken(business.id), business]),
  );
  const categoryWeights = {};
  const attributeWeights = {};
  const interactedBusinessIds = buildInteractionBusinessIds({favorites, bookings});

  favorites.forEach((businessId) => {
    const business = businessById.get(normalizeToken(businessId));
    if (!business) return;
    pushWeighted(categoryWeights, normalizeToken(business.category), 1.7);
    [business.subcategory, business.cuisine].forEach((value) => {
      pushWeighted(attributeWeights, normalizeToken(value), 1.0);
    });
    [...(business.tags || []), ...(business.amenities || [])].forEach((value) => {
      pushWeighted(attributeWeights, normalizeToken(value), 0.85);
    });
  });

  bookings.forEach((booking) => {
    const business = businessById.get(normalizeToken(booking?.businessId));
    if (!business) return;
    pushWeighted(categoryWeights, normalizeToken(business.category), 1.35);
    [business.subcategory, business.cuisine].forEach((value) => {
      pushWeighted(attributeWeights, normalizeToken(value), 0.8);
    });
    [...(business.tags || []), ...(business.amenities || [])].forEach((value) => {
      pushWeighted(attributeWeights, normalizeToken(value), 0.65);
    });
  });

  return {
    categoryWeights,
    attributeWeights,
    interactedBusinessIds,
    accountType: normalizeToken(userProfile.accountType) || 'individual',
    targetAudience: normalizeToken(userProfile.targetAudience),
  };
}

function audienceMatchScore(accountType, userTargetAudience, businessTargetAudience) {
  const normalizedAudience = normalizeToken(businessTargetAudience);
  if (!normalizedAudience || normalizedAudience === 'both') return 0.08;
  if (userTargetAudience && normalizedAudience === userTargetAudience) return 0.2;
  if (accountType === 'individual' && normalizedAudience === 'b2c') return 0.15;
  if (accountType === 'business' && normalizedAudience === 'b2b') return 0.15;
  return -0.05;
}

function computeFallbackScore(business, profile) {
  const normalizedCategory = normalizeToken(business.category);
  const attributeTokens = [
    business.subcategory,
    business.cuisine,
    ...(business.tags || []),
    ...(business.amenities || []),
  ].map(normalizeToken).filter(Boolean);

  let score = 0;
  score += (profile.categoryWeights[normalizedCategory] || 0) * 1.6;
  attributeTokens.forEach((token) => {
    score += profile.attributeWeights[token] || 0;
  });

  const rating = Number(business.ratingAverage || business.rating || 0);
  const reviews = Number(business.ratingCount || business.reviewCount || 0);
  score += Math.max(0, rating) * 0.42;
  score += Math.log1p(Math.max(0, reviews)) * 0.18;
  score += business.isPopular ? 0.35 : 0;
  score += business.isFeatured ? 0.2 : 0;
  score += business.isRecommended ? 0.25 : 0;
  score += business.isVerified ? 0.12 : 0;
  score += audienceMatchScore(
      profile.accountType,
      profile.targetAudience,
      business.targetAudience,
  );

  return score;
}

function fallbackRankBusinesses({userProfile, businesses, favorites, bookings, limit}) {
  const profile = buildPreferenceProfile({
    userProfile,
    businesses,
    favorites,
    bookings,
  });

  const unseen = businesses.filter(
      (business) => !profile.interactedBusinessIds.has(normalizeToken(business.id)),
  );
  const pool = unseen.length >= limit ? unseen : businesses;

  return pool
      .map((business) => ({
        business,
        score: computeFallbackScore(business, profile),
      }))
      .sort((a, b) => b.score - a.score)
      .slice(0, limit)
      .map((entry) => entry.business);
}

function runTorchRanking(payload) {
  return new Promise((resolve, reject) => {
    const scriptPath = path.join(__dirname, '..', 'ml', 'torch_recommender.py');
    const child = spawn('python3', [scriptPath], {
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let stdout = '';
    let stderr = '';
    let finished = false;

    const timer = setTimeout(() => {
      if (finished) return;
      finished = true;
      child.kill('SIGKILL');
      reject(new Error('Torch recommender timed out'));
    }, 8000);

    child.stdout.on('data', (chunk) => {
      stdout += chunk.toString();
    });

    child.stderr.on('data', (chunk) => {
      stderr += chunk.toString();
    });

    child.on('error', (error) => {
      if (finished) return;
      finished = true;
      clearTimeout(timer);
      reject(error);
    });

    child.on('close', (code) => {
      if (finished) return;
      finished = true;
      clearTimeout(timer);
      if (code !== 0) {
        reject(new Error(stderr.trim() || `Torch recommender exited with code ${code}`));
        return;
      }
      try {
        const parsed = JSON.parse(stdout);
        resolve(parsed);
      } catch (error) {
        reject(error);
      }
    });

    child.stdin.end(JSON.stringify(payload));
  });
}

function isTorchRuntimeUnavailable(error) {
  const message = String(error?.message || '').toLowerCase();
  return message.includes('no module named \'torch\'') ||
    message.includes('module not found') ||
    message.includes('enoent');
}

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

  const safeLimit = Math.max(1, Math.min(Number(limit) || 12, 50));
  const torchPayload = {
    userProfile: {
      accountType: userProfile.accountType || 'individual',
      targetAudience: userProfile.targetAudience || null,
    },
    favorites,
    bookings: bookings.map((booking) => ({
      businessId: booking.businessId || null,
      createdAt: booking.createdAt || null,
    })),
    businesses: businesses.map((business) => ({
      id: business.id,
      category: business.category || '',
      subcategory: business.subcategory || '',
      cuisine: business.cuisine || '',
      tags: Array.isArray(business.tags) ? business.tags : [],
      amenities: Array.isArray(business.amenities) ? business.amenities : [],
      rating: Number(business.ratingAverage || business.rating || 0),
      reviewCount: Number(business.ratingCount || business.reviewCount || 0),
      isPopular: business.isPopular === true,
      isFeatured: business.isFeatured === true,
      isRecommended: business.isRecommended === true,
      isVerified: business.isVerified === true,
      targetAudience: business.targetAudience || null,
    })),
    limit: safeLimit,
  };

  if (torchRuntimeState !== 'unavailable') {
    try {
      const result = await runTorchRanking(torchPayload);
      torchRuntimeState = 'available';

      const orderedIds = Array.isArray(result?.recommendations)
          ? result.recommendations
              .map((entry) => normalizeToken(entry?.id))
              .filter(Boolean)
          : [];

      if (orderedIds.length > 0) {
        const businessById = new Map(
            businesses.map((business) => [normalizeToken(business.id), business]),
        );
        const orderedBusinesses = orderedIds
            .map((id) => businessById.get(id))
            .filter(Boolean);
        if (orderedBusinesses.length > 0) {
          return orderedBusinesses.slice(0, safeLimit);
        }
      }
    } catch (error) {
      if (isTorchRuntimeUnavailable(error)) {
        torchRuntimeState = 'unavailable';
      }
      console.warn('Torch recommender unavailable, falling back to heuristic ranking:', error.message);
    }
  }

  return fallbackRankBusinesses({
    userProfile,
    businesses,
    favorites,
    bookings,
    limit: safeLimit,
  });
}

module.exports = {
  rankBusinessesForUser,
};
