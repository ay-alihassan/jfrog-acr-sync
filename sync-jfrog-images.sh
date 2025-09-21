#!/bin/bash

# Variables
JFROG_URL=""
JFROG_REPO=""
JFROG_USERNAME=""
JFROG_PASSWORD=""

ACR_NAME="wezuykqrsdcr001"
ACR_URL="$ACR_NAME.azurecr.io"

# Login to ACR
az acr login --name $ACR_NAME

# Get all Docker images from JFrog
IMAGES=$(curl -u $JFROG_USERNAME:$JFROG_PASSWORD -s "$JFROG_URL/api/docker/$JFROG_REPO/v2/_catalog?n=100" | jq -r '.repositories[]')

# Loop through each image
for IMAGE in $IMAGES; do
  echo "Processing image: $IMAGE"

  # Get tags for the image
  TAGS=$(curl -u $JFROG_USERNAME:$JFROG_PASSWORD -s "$JFROG_URL/api/docker/$JFROG_REPO/v2/$IMAGE/tags/list" | jq -r '.tags[]')

  for TAG in $TAGS; do
    echo "  Syncing tag: $TAG"

    # Full image paths
    SOURCE_IMAGE="$JFROG_URL/$JFROG_REPO/$IMAGE:$TAG"
    TARGET_IMAGE="$ACR_URL/$IMAGE:$TAG"

    # Pull from JFrog
    docker pull $SOURCE_IMAGE

    # Tag for ACR
    docker tag $SOURCE_IMAGE $TARGET_IMAGE

    # Push to ACR
    docker push $TARGET_IMAGE
  done
done