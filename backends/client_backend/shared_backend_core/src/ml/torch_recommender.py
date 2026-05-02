#!/usr/bin/env python3
import json
import math
import sys
from typing import Dict, List

import torch
import torch.nn.functional as F


def normalize_token(value) -> str:
    return str(value or "").strip().lower()


def build_interacted_ids(favorites: List[str], bookings: List[dict]) -> set:
    interacted = set()
    for business_id in favorites:
        normalized = normalize_token(business_id)
        if normalized:
            interacted.add(normalized)
    for booking in bookings:
        normalized = normalize_token(booking.get("businessId"))
        if normalized:
            interacted.add(normalized)
    return interacted


def build_trait_vocab(businesses: List[dict]) -> Dict[str, int]:
    vocab = {}
    for business in businesses:
        tokens = [
            business.get("category"),
            business.get("subcategory"),
            business.get("cuisine"),
            business.get("targetAudience"),
        ]
        tokens.extend(business.get("tags") or [])
        tokens.extend(business.get("amenities") or [])
        for token in tokens:
            normalized = normalize_token(token)
            if normalized and normalized not in vocab:
                vocab[normalized] = len(vocab)
    return vocab


def business_traits_tensor(businesses: List[dict], vocab: Dict[str, int]) -> torch.Tensor:
    if not vocab:
        return torch.zeros((len(businesses), 1), dtype=torch.float32)

    matrix = torch.zeros((len(businesses), len(vocab)), dtype=torch.float32)
    for row, business in enumerate(businesses):
        weighted_tokens = {
            normalize_token(business.get("category")): 1.6,
            normalize_token(business.get("subcategory")): 1.0,
            normalize_token(business.get("cuisine")): 0.95,
            normalize_token(business.get("targetAudience")): 0.75,
        }

        for token in business.get("tags") or []:
            normalized = normalize_token(token)
            if normalized:
                weighted_tokens[normalized] = max(weighted_tokens.get(normalized, 0.0), 0.8)

        for token in business.get("amenities") or []:
            normalized = normalize_token(token)
            if normalized:
                weighted_tokens[normalized] = max(weighted_tokens.get(normalized, 0.0), 0.65)

        for token, weight in weighted_tokens.items():
            if token in vocab:
                matrix[row, vocab[token]] = weight
    return matrix


def business_quality_tensor(businesses: List[dict], user_profile: dict) -> torch.Tensor:
    rows = []
    account_type = normalize_token(user_profile.get("accountType")) or "individual"
    target_audience = normalize_token(user_profile.get("targetAudience"))

    for business in businesses:
        rating = max(float(business.get("rating") or 0.0), 0.0) / 5.0
        review_count = math.log1p(max(float(business.get("reviewCount") or 0.0), 0.0)) / 6.0
        business_audience = normalize_token(business.get("targetAudience"))
        audience_match = 0.0
        if not business_audience or business_audience == "both":
            audience_match = 0.08
        elif target_audience and business_audience == target_audience:
            audience_match = 0.2
        elif account_type == "individual" and business_audience == "b2c":
            audience_match = 0.15
        elif account_type == "business" and business_audience == "b2b":
            audience_match = 0.15
        else:
            audience_match = -0.05

        rows.append([
            rating,
            review_count,
            1.0 if business.get("isPopular") else 0.0,
            1.0 if business.get("isFeatured") else 0.0,
            1.0 if business.get("isRecommended") else 0.0,
            1.0 if business.get("isVerified") else 0.0,
            audience_match,
        ])
    return torch.tensor(rows, dtype=torch.float32)


def build_user_embedding(
    businesses: List[dict],
    trait_matrix: torch.Tensor,
    favorites: List[str],
    bookings: List[dict],
) -> torch.Tensor:
    business_index = {
        normalize_token(business.get("id")): idx
        for idx, business in enumerate(businesses)
    }
    accumulator = torch.zeros(trait_matrix.shape[1], dtype=torch.float32)
    total_weight = 0.0

    for business_id in favorites:
        idx = business_index.get(normalize_token(business_id))
        if idx is None:
            continue
        accumulator += trait_matrix[idx] * 1.8
        total_weight += 1.8

    for booking in bookings:
        idx = business_index.get(normalize_token(booking.get("businessId")))
        if idx is None:
            continue
        accumulator += trait_matrix[idx] * 1.35
        total_weight += 1.35

    if total_weight == 0.0:
        if trait_matrix.shape[0] == 0:
            return torch.ones(trait_matrix.shape[1], dtype=torch.float32)
        return trait_matrix.mean(dim=0)

    return accumulator / max(total_weight, 1e-6)


def rank_businesses(payload: dict) -> List[dict]:
    businesses = payload.get("businesses") or []
    favorites = payload.get("favorites") or []
    bookings = payload.get("bookings") or []
    user_profile = payload.get("userProfile") or {}
    limit = max(1, min(int(payload.get("limit") or 12), 50))

    if not businesses:
        return []

    vocab = build_trait_vocab(businesses)
    trait_matrix = business_traits_tensor(businesses, vocab)
    quality_matrix = business_quality_tensor(businesses, user_profile)
    user_embedding = build_user_embedding(businesses, trait_matrix, favorites, bookings)
    user_embedding = F.normalize(user_embedding.unsqueeze(0), dim=1)
    normalized_traits = F.normalize(trait_matrix + 1e-6, dim=1)

    similarity_scores = torch.matmul(normalized_traits, user_embedding.t()).squeeze(1)
    quality_weights = torch.tensor([0.36, 0.18, 0.18, 0.09, 0.12, 0.04, 0.03], dtype=torch.float32)
    quality_scores = torch.matmul(quality_matrix, quality_weights)
    final_scores = (similarity_scores * 0.72) + (quality_scores * 0.28)

    interacted_ids = build_interacted_ids(favorites, bookings)
    candidates = []
    for index, business in enumerate(businesses):
        business_id = normalize_token(business.get("id"))
        penalty = 0.18 if business_id in interacted_ids else 0.0
        candidates.append({
            "id": business.get("id"),
            "score": float(final_scores[index].item() - penalty),
            "alreadyInteracted": business_id in interacted_ids,
        })

    unseen = [item for item in candidates if not item["alreadyInteracted"]]
    ranked_pool = unseen if len(unseen) >= limit else candidates
    ranked_pool.sort(key=lambda item: item["score"], reverse=True)
    return ranked_pool[:limit]


def main() -> None:
    payload = json.load(sys.stdin)
    recommendations = rank_businesses(payload)
    json.dump({"recommendations": recommendations}, sys.stdout)


if __name__ == "__main__":
    main()
