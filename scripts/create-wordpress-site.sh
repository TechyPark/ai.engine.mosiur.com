#!/bin/bash

# Create a new WordPress site

SITE_NAME=$1
SUBDOMAIN=$2
TEMPLATE=${3:-default}

if [ -z "$SITE_NAME" ] || [ -z "$SUBDOMAIN" ]; then
  echo "Usage: ./create-wordpress-site.sh <site-name> <subdomain> [template]"
  echo "Example: ./create-wordpress-site.sh 'My Blog' myblog blog"
  exit 1
fi

echo "🚀 Creating WordPress site: $SITE_NAME"
echo "📍 URL: https://$SUBDOMAIN.engine.techypark.com"
echo "🎨 Template: $TEMPLATE"

# Call API to create site
API_TOKEN=${API_TOKEN:-$(cat ~/.techypark/token)}

response=$(curl -s -X POST https://api.engine.techypark.com/api/sites \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"$SITE_NAME\",
    \"subdomain\": \"$SUBDOMAIN\",
    \"template\": \"$TEMPLATE\"
  }")

# Extract site ID from response
site_id=$(echo $response | jq -r '.id')

if [ "$site_id" != "null" ]; then
  echo "✅ Site created successfully!"
  echo "🆔 Site ID: $site_id"
  echo "🔗 Admin URL: https://$SUBDOMAIN.engine.techypark.com/wp-admin"
  echo "📧 Check your email for login credentials"
else
  echo "❌ Failed to create site"
  echo $response | jq '.'
  exit 1
fi
