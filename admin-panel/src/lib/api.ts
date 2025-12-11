import axios from "axios"
import { getSession } from "next-auth/react"

const API_URL = process.env.NEXT_PUBLIC_API_URL || "https://xlgym-backend.vercel.app"

export const api = axios.create({
  baseURL: API_URL,
  headers: {
    "Content-Type": "application/json",
  },
})

// Add JWT token to requests
// Cache session to avoid calling getSession() too frequently
let cachedSession: any = null
let sessionCacheTime = 0
const SESSION_CACHE_DURATION = 5000 // Cache for 5 seconds

api.interceptors.request.use(
  async (config) => {
    // Only fetch session if cache is expired
    const now = Date.now()
    if (!cachedSession || (now - sessionCacheTime) > SESSION_CACHE_DURATION) {
      cachedSession = await getSession()
      sessionCacheTime = now
    }
    
    // Only add Authorization header if we have a valid accessToken
    // Don't add empty or undefined tokens
    if (cachedSession?.accessToken && typeof cachedSession.accessToken === 'string' && cachedSession.accessToken.length > 0) {
      config.headers.Authorization = `Bearer ${cachedSession.accessToken}`
    } else {
      // If no accessToken, log warning but don't fail the request
      // The backend will return 401 and we'll handle it in the response interceptor
      if (process.env.NODE_ENV === 'development') {
        console.warn('⚠️ [API] No accessToken available for request:', config.url)
      }
    }
    
    return config
  },
  (error) => {
    return Promise.reject(error)
  }
)

// Handle errors and token refresh
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config

    // Don't redirect to login if we're already on the login page
    const isLoginPage = typeof window !== 'undefined' && window.location.pathname.includes('/login')
    
    // Handle 403 Forbidden errors
    if (error.response?.status === 403) {
      if (process.env.NODE_ENV === 'development') {
        console.error('🚫 [API] 403 Forbidden:', {
          url: originalRequest.url,
          method: originalRequest.method,
          detail: error.response?.data?.detail || error.response?.data?.message
        })
      }
      // Return the error so components can handle it appropriately
      return Promise.reject(error)
    }

    // If error is 401 and we haven't tried to refresh yet
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true

      try {
        // Use cached session if available, otherwise fetch
        const now = Date.now()
        if (!cachedSession || (now - sessionCacheTime) > SESSION_CACHE_DURATION) {
          cachedSession = await getSession()
          sessionCacheTime = now
        }
        
        // If session doesn't exist or doesn't have accessToken, don't try to refresh
        // This might be a timing issue right after login
        if (!cachedSession || !cachedSession.accessToken) {
          if (process.env.NODE_ENV === 'development') {
            console.warn('⚠️ [API] No session or accessToken available, request may be too early after login')
          }
          // Don't redirect - just reject the error and let component handle it
          return Promise.reject(error)
        }
        
        if (cachedSession?.refreshToken) {
          // Try to refresh the token
          const response = await axios.post(`${API_URL}/auth/refresh`, {
            refresh_token: cachedSession.refreshToken,
          })

          const { access_token } = response.data
          const accessToken = access_token

          // Update cached session
          cachedSession = { ...cachedSession, accessToken }
          sessionCacheTime = Date.now()

          // Retry the original request with new token
          originalRequest.headers.Authorization = `Bearer ${accessToken}`
          
          return api(originalRequest)
        }
      } catch (refreshError) {
        // Clear cache on refresh error
        cachedSession = null
        sessionCacheTime = 0
        
        // Don't redirect immediately - let the component handle it based on session status
        // This prevents redirects during timing issues or when session is being refetched
        if (process.env.NODE_ENV === 'development') {
          console.warn('⚠️ [API] Token refresh failed - component will handle redirect if needed')
        }
        
        // Just reject the error - don't redirect here
        // The component's useEffect will check session status and redirect if needed
        return Promise.reject(refreshError)
      }
    }

    // If error is 401 and we've already tried to refresh, check session before redirecting
    if (error.response?.status === 401 && originalRequest._retry) {
      // Clear cache
      cachedSession = null
      sessionCacheTime = 0
      
      // Don't redirect immediately - let the component handle it
      // This prevents redirects during timing issues or tab switches
      if (process.env.NODE_ENV === 'development') {
        console.warn('⚠️ [API] 401 error after refresh attempt - component will handle redirect')
      }
      
      // Don't redirect here - let the component's useEffect handle it based on session status
      // This prevents premature redirects
    }

    // Handle 403 Forbidden errors - log but don't redirect (might be permission issue)
    if (error.response?.status === 403) {
      console.warn('403 Forbidden:', error.response?.data?.message || 'Access denied')
      // Don't redirect on 403, let the component handle it
    }

    return Promise.reject(error)
  }
)

export default api
