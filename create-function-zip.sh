#!/bin/bash

# Script to create Function Compute deployment ZIP

cd /Volumes/DevelopmentSSD/RuShang/functions

echo "📦 Installing fresh dependencies (no Firebase)..."
rm -rf node_modules package-lock.json
npm install --production

echo "📦 Creating Function Compute deployment ZIP..."

# Remove old ZIP first to avoid stale files being preserved
rm -f ../function-code.zip

zip -r ../function-code.zip . \
  -x "*.git*" \
  -x "node_modules/.cache/*" \
  -x "*.log" \
  -x "scripts/*" \
  -x "build/*" \
  -x ".eslintrc.js" \
  -x ".gitignore"

echo "✅ ZIP created: ../function-code.zip"
echo ""
echo "📋 ZIP includes:"
echo "  - index_fc.js"
echo "  - package.json"
echo "  - node_modules/ (dependencies - NO Firebase)"
echo "  - src/ (all routes, controllers, services)"
echo ""
echo "📤 Next: ./deploy-via-cli.sh"
