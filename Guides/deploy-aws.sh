#!/bin/bash

# AWS Deployment Script - AlumniConnect Frontend
# This script builds the frontend and uploads to AWS S3 + CloudFront invalidation

set -e  # Exit on error

echo "🚀 Starting AWS Deployment Process..."

# Configuration
FRONTEND_DIR="frontend"
BUILD_OUTPUT_DIR="$FRONTEND_DIR/dist"
AWS_BUCKET="your-s3-bucket-name"  # ⚠️ CHANGE THIS
CLOUDFRONT_DIST_ID="your-distribution-id"  # ⚠️ CHANGE THIS

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}📋 Deployment Configuration:${NC}"
echo "   Frontend Directory: $FRONTEND_DIR"
echo "   Build Output: $BUILD_OUTPUT_DIR"
echo "   S3 Bucket: $AWS_BUCKET"
echo "   CloudFront ID: $CLOUDFRONT_DIST_ID"
echo ""

# Step 1: Install dependencies
echo -e "${YELLOW}📦 Step 1: Installing dependencies...${NC}"
cd "$FRONTEND_DIR"
npm install
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ npm install failed${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Dependencies installed${NC}"

# Step 2: Build frontend
echo -e "${YELLOW}🔨 Step 2: Building frontend...${NC}"
npm run build
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Build successful${NC}"

# Step 3: Check build output
if [ ! -d "$BUILD_OUTPUT_DIR" ]; then
    echo -e "${RED}❌ Build output directory not found: $BUILD_OUTPUT_DIR${NC}"
    exit 1
fi

BUILD_SIZE=$(du -sh "$BUILD_OUTPUT_DIR" | cut -f1)
FILE_COUNT=$(find "$BUILD_OUTPUT_DIR" -type f | wc -l)
echo -e "${GREEN}   Build Size: $BUILD_SIZE${NC}"
echo -e "${GREEN}   Files: $FILE_COUNT${NC}"

# Step 4: Upload to S3
echo -e "${YELLOW}☁️  Step 3: Uploading to AWS S3...${NC}"
aws s3 sync "$BUILD_OUTPUT_DIR/" "s3://$AWS_BUCKET/" --delete \
    --exclude "*.map" \
    --cache-control "public, max-age=31536000" \
    --metadata "deployment-date=$(date +%Y-%m-%d_%H:%M:%S)"

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ S3 upload failed${NC}"
    exit 1
fi
echo -e "${GREEN}✅ S3 upload successful${NC}"

# Step 5: CloudFront invalidation
echo -e "${YELLOW}🔄 Step 4: Creating CloudFront invalidation...${NC}"
INVALIDATION_ID=$(aws cloudfront create-invalidation \
    --distribution-id "$CLOUDFRONT_DIST_ID" \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text)

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ CloudFront invalidation failed${NC}"
    exit 1
fi
echo -e "${GREEN}✅ CloudFront invalidation created${NC}"
echo "   Invalidation ID: $INVALIDATION_ID"

# Step 6: Wait for invalidation
echo -e "${YELLOW}⏳ Step 5: Waiting for CloudFront invalidation to complete...${NC}"
aws cloudfront wait invalidation-completed \
    --distribution-id "$CLOUDFRONT_DIST_ID" \
    --id "$INVALIDATION_ID"

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Failed to complete invalidation${NC}"
    exit 1
fi
echo -e "${GREEN}✅ CloudFront cache cleared${NC}"

# Success message
echo ""
echo -e "${GREEN}🎉 Deployment Complete!${NC}"
echo ""
echo "📊 Summary:"
echo "   ✅ Frontend built successfully"
echo "   ✅ Uploaded to S3: s3://$AWS_BUCKET/"
echo "   ✅ CloudFront invalidation: $INVALIDATION_ID"
echo ""
echo "🌐 Your app is live at:"
echo "   https://d2uf0m4eyl0kyk.cloudfront.net"
echo ""
echo "💡 Tip: Changes should be visible within 1-5 minutes"
echo ""

cd ..
