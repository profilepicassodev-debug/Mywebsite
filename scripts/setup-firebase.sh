#!/bin/bash

# Firebase Setup Script
# This script helps set up Firebase for the first time

set -e

echo "🔥 Firebase Setup for TheXL Gym"
echo "================================"
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found."
    echo "📦 Installing Firebase CLI..."
    npm install -g firebase-tools
fi

# Check if logged in
if ! firebase projects:list &> /dev/null; then
    echo "🔐 Please login to Firebase..."
    firebase login
fi

# List projects
echo ""
echo "📋 Available Firebase Projects:"
firebase projects:list

echo ""
read -p "Enter your Firebase Project ID: " project_id

# Update .firebaserc
cat > .firebaserc << EOF
{
  "projects": {
    "default": "$project_id"
  }
}
EOF

echo "✅ Updated .firebaserc with project ID: $project_id"

# Initialize Firebase (if not already initialized)
if [ ! -f "firebase.json" ]; then
    echo "🚀 Initializing Firebase..."
    firebase init
else
    echo "✅ Firebase already initialized"
fi

echo ""
echo "📝 Next steps:"
echo "1. Update admin-panel/.env.local with your Firebase config"
echo "2. Update backend/.env with your service account credentials"
echo "3. Run 'firebase deploy' to deploy everything"
echo ""
echo "📚 See FIREBASE_SETUP.md for detailed instructions"

