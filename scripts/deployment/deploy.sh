#!/bin/bash
set -euo pipefail

echo "🚀 Deploying TechyPark Engine..."

# Configuration
ENVIRONMENT=${1:-production}
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Environment: $ENVIRONMENT${NC}"
echo -e "${YELLOW}Timestamp: $TIMESTAMP${NC}"

# Build applications
echo "📦 Building applications..."
npm run build

# Build Docker images
echo "🐳 Building Docker images..."
docker build -t techypark/backend:$TIMESTAMP ./backend
docker build -t techypark/frontend:$TIMESTAMP ./frontend

# Tag as latest
docker tag techypark/backend:$TIMESTAMP techypark/backend:latest
docker tag techypark/frontend:$TIMESTAMP techypark/frontend:latest

# Push to registry
echo "📤 Pushing to registry..."
docker push techypark/backend:$TIMESTAMP
docker push techypark/backend:latest
docker push techypark/frontend:$TIMESTAMP
docker push techypark/frontend:latest

# Deploy to Kubernetes
echo "☸️ Deploying to Kubernetes..."
kubectl apply -k kubernetes/overlays/$ENVIRONMENT

# Wait for rollout
echo "⏳ Waiting for rollout..."
kubectl rollout status deployment/backend -n techypark
kubectl rollout status deployment/frontend -n techypark

# Run migrations
echo "🔄 Running database migrations..."
kubectl exec -it deploy/backend -n techypark -- npm run migrate

echo -e "${GREEN}✅ Deployment complete!${NC}"
echo "🌐 Access your application at: https://engine.techypark.com"
