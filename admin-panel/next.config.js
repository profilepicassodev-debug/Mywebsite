/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: false, // Disable strict mode to prevent double renders and Fast Refresh loops
  output: 'standalone', // Use standalone output for better deployment
  env: {
    // Use deployed backend by default, fallback to localhost for local development
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'https://backend-ten-phi-91.vercel.app',
  },
  // Improve chunk loading reliability
  onDemandEntries: {
    // Period (in ms) where the server will keep pages in the buffer
    maxInactiveAge: 25 * 1000,
    // Number of pages that should be kept simultaneously without being disposed
    pagesBufferLength: 2,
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
      // Improve chunk loading in development
      config.optimization = {
        ...config.optimization,
        splitChunks: {
          chunks: 'all',
          cacheGroups: {
            default: false,
            vendors: false,
          },
        },
      }
    }
    return config
  },
}

module.exports = nextConfig
