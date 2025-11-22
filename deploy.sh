#!/bin/bash

# TheXL Gym - Firebase Deployment Script
# This script deploys all Firebase services

set -e

echo "🚀 Starting Firebase deployment..."

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found. Please install it: npm install -g firebase-tools"
    exit 1
fi

# Check if logged in
if ! firebase projects:list &> /dev/null; then
    echo "❌ Not logged in to Firebase. Please run: firebase login"
    exit 1
fi

# Deploy Firestore rules and indexes
echo "📝 Deploying Firestore rules and indexes..."
firebase deploy --only firestore:rules,firestore:indexes

# Deploy Storage rules
echo "💾 Deploying Storage rules..."
firebase deploy --only storage

# Deploy Cloud Functions
echo "⚙️  Deploying Cloud Functions..."
firebase deploy --only functions

# Build and deploy Frontend
echo "🎨 Building Next.js frontend..."
cd admin-panel
npm run build:firebase
cd ..

echo "🌐 Deploying frontend to Firebase Hosting..."
firebase deploy --only hosting:admin-panel

echo "✅ Deployment complete!"
echo "📊 View your app at: https://$(firebase projects:list | grep $(cat .firebaserc | grep -o '"[^"]*"' | head -1 | tr -d '"') | awk '{print $2}').web.app"

