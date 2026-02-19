#!/bin/bash

# Create Function Compute Function

set -e

# Configuration
SERVICE_NAME="rushang-service"
FUNCTION_NAME="api"
REGION="cn-hangzhou"
RUNTIME="custom"
HANDLER="index_fc.handler"
MEMORY_SIZE=512
TIMEOUT=60

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}🚀 Creating Function Compute Function${NC}"
echo ""
echo "Service: $SERVICE_NAME"
echo "Function: $FUNCTION_NAME"
echo "Region: $REGION"
echo ""

# Check if function already exists
echo "🔍 Checking if function already exists..."
EXISTING=$(aliyun fc-open GET "/2021-04-06/services/$SERVICE_NAME/functions/$FUNCTION_NAME" --region "$REGION" 2>/dev/null || echo "")

if [ ! -z "$EXISTING" ] && [[ ! "$EXISTING" == *"FunctionNotFound"* ]]; then
    echo -e "${YELLOW}⚠️  Function '$FUNCTION_NAME' already exists!${NC}"
    echo ""
    echo "You can update it using the deployment script."
    exit 0
fi

# Create function (requires code - use deploy-via-cli.sh instead)
echo -e "${RED}❌ Cannot create function without code!${NC}"
echo ""
echo "Use deploy-via-cli.sh instead - it will create the function with code."
echo ""
echo "Or create via web console:"
echo "  https://fcnext.console.aliyun.com/"
exit 1

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Function created successfully!${NC}"
    echo ""
    echo "Function Name: $FUNCTION_NAME"
    echo ""
    echo "📋 Next steps:"
    echo "  1. Deploy your code:"
    echo "     ./deploy-via-cli.sh"
    echo ""
    echo "  2. Configure runtime settings in web console:"
    echo "     - Startup Command: node index_fc.js"
    echo "     - Listening Port: 9000"
    echo ""
else
    echo -e "${RED}❌ Failed to create function${NC}"
    echo ""
    echo "Error: $RESULT"
    echo ""
    echo "💡 Try creating via web console instead:"
    echo "   https://fcnext.console.aliyun.com/"
    echo "   → Services → $SERVICE_NAME → Create Function"
    exit 1
fi
