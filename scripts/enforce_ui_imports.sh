#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

FAILED=0

echo "Checking for forbidden Cupertino imports across workspace..."
if rg -n "package:flutter/cupertino.dart" \
  --glob '!**/.dart_tool/**' \
  --glob '!**/build/**' \
  --glob '!**/ios/**' \
  --glob '!**/android/**' \
  --glob '!**/macos/**' \
  --glob '!**/linux/**' \
  --glob '!**/windows/**' \
  apps packages lib; then
  echo
  echo "ERROR: Cupertino import detected."
  FAILED=1
fi

echo "Checking migrated scope for forbidden Material imports..."
MIGRATED_FILES=(
  "packages/shared_flutter/lib/screens/home/views/home_screen.dart"
  "packages/shared_flutter/lib/screens/home/views/individual_home.dart"
  "packages/shared_flutter/lib/screens/home/views/components/partnership_suggestions_cards.dart"
)

for file in "${MIGRATED_FILES[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "ERROR: Expected migrated file not found: $file"
    FAILED=1
    continue
  fi

  if rg -n "package:flutter/material.dart" "$file"; then
    echo "ERROR: Material import detected in migrated file: $file"
    FAILED=1
  fi
done

if [[ $FAILED -ne 0 ]]; then
  echo
  echo "UI import enforcement failed."
  exit 1
fi

echo "UI import enforcement passed."
