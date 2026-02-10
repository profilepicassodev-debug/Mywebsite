#!/bin/bash

# Script to batch update pages for mobile responsiveness
# This script helps identify pages that need updates

echo "Finding all page.tsx files..."
find src/app -name "page.tsx" -type f | wc -l

echo "Pages found. Manual updates needed for:"
echo "1. Import ResponsiveTable"
echo "2. Wrap tables in <ResponsiveTable>"
echo "3. Update container padding"
echo "4. Update headers to stack on mobile"
echo "5. Update buttons to be full width on mobile"
echo "6. Update text sizes"
echo "7. Update icon sizes"
