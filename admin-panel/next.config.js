/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: false, // Disable strict mode to prevent double renders and Fast Refresh loops
  env: {
    // Use deployed backend by default, fallback to localhost for local development
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'https://xlgym-backend.vercel.app',
  },
  // Disable Fast Refresh in development if it's causing issues
  webpack: (config, { dev, isServer }) => {
    if (dev && !isServer) {
      // Reduce Fast Refresh sensitivity
      config.watchOptions = {
        poll: false,
        aggregateTimeout: 300,
        ignored: /node_modules/,
      }
    }
    return config
  },
}

module.exports = nextConfig
