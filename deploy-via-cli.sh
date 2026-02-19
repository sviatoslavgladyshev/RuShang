#!/bin/bash

# Function Compute 3.0 Deployment via Aliyun CLI

set -e

# Configuration
FUNCTION_NAME="api"
OSS_BUCKET="rushang-function-code"
REGION="cn-hangzhou"
ZIP_FILE="function-code.zip"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}🚀 Function Compute 3.0 Deployment${NC}"
echo ""

if ! command -v aliyun &> /dev/null; then
    echo -e "${RED}❌ Aliyun CLI not found! Install: brew install aliyun-cli${NC}"
    exit 1
fi

if [ ! -f "$ZIP_FILE" ]; then
    echo -e "${YELLOW}⚠️  ZIP file not found. Creating it...${NC}"
    cd /Volumes/DevelopmentSSD/RuShang
    ./create-function-zip.sh
    cd - > /dev/null
fi

echo -e "${GREEN}📦 Uploading ZIP to OSS...${NC}"
echo "  Bucket: oss://$OSS_BUCKET"
echo "  File: $ZIP_FILE"
echo ""

aliyun oss cp "$ZIP_FILE" \
  "oss://$OSS_BUCKET/$ZIP_FILE" \
  --region "$REGION" || {
    echo -e "${RED}❌ Upload failed!${NC}"
    exit 1
}

echo -e "${GREEN}✅ Upload complete!${NC}"
echo ""

echo -e "${GREEN}🚀 Updating FC 3.0 function: $FUNCTION_NAME${NC}"
echo ""

# FC 3.0 API - update function code (standalone function, no service)
aliyun fc PUT "/2023-03-30/functions/$FUNCTION_NAME" \
  --body "{
    \"code\": {
      \"ossBucketName\": \"$OSS_BUCKET\",
      \"ossObjectName\": \"$ZIP_FILE\"
    }
  }" \
  --region "$REGION" || {
    echo -e "${RED}❌ Function update failed!${NC}"
    exit 1
}

echo ""
echo -e "${GREEN}✅ Deployment complete!${NC}"
echo ""
echo -e "${YELLOW}📋 Test:${NC}"
echo "  curl https://api-npfxjdjidh.cn-hangzhou.fcapp.run/health"
echo ""
