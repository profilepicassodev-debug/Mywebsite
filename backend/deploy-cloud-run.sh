#!/bin/bash
# Deploy backend to Google Cloud Run

PROJECT_ID="thexlgym-63422"
SERVICE_NAME="thexl-gym-backend"
REGION="us-central1"

echo "Building and deploying backend to Cloud Run..."

# Build and deploy
gcloud run deploy $SERVICE_NAME \
  --source . \
  --platform managed \
  --region $REGION \
  --project $PROJECT_ID \
  --allow-unauthenticated \
  --memory 512Mi \
  --cpu 1 \
  --timeout 300 \
  --max-instances 10 \
  --set-env-vars="PROJECT_ID=$PROJECT_ID"

echo "Deployment complete!"
echo "Get the service URL with: gcloud run services describe $SERVICE_NAME --region $REGION --format 'value(status.url)'"

