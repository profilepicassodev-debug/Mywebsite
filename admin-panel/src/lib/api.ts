import axios from "axios"
import { getSession } from "next-auth/react"

// Use the deployed backend (xlgym-backend.vercel.app)
// For production, you may want to update this to your main backend URL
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
    // Always fetch fresh session for critical requests to avoid stale tokens
    const now = Date.now()
    const isCacheExpired = !cachedSession || (now - sessionCacheTime) > SESSION_CACHE_DURATION
    
    if (isCacheExpired) {
      try {
        cachedSession = await getSession()
        sessionCacheTime = now
        
        // If session fetch failed, clear cache
        if (!cachedSession) {
          cachedSession = null
          sessionCacheTime = 0
        }
      } catch (error) {
        // If getSession fails, clear cache and continue without token
        cachedSession = null
        sessionCacheTime = 0
        if (process.env.NODE_ENV === 'development') {
          console.warn('⚠️ [API] Failed to fetch session:', error)
        }
      }
    }
    
    // Only add Authorization header if we have a valid accessToken
    // Don't add empty or undefined tokens
    if (cachedSession?.accessToken && typeof cachedSession.accessToken === 'string' && cachedSession.accessToken.length > 0) {
      config.headers.Authorization = `Bearer ${cachedSession.accessToken}`
      if (process.env.NODE_ENV === 'development') {
        console.log('✅ [API] Adding Authorization header for:', config.url, {
          hasToken: !!cachedSession.accessToken,
          tokenLength: cachedSession.accessToken.length,
          tokenPreview: cachedSession.accessToken.substring(0, 20) + '...'
        })
      }
    } else {
      // If no accessToken, don't add header - backend will return 401 and we'll handle it
      if (process.env.NODE_ENV === 'development' && !config.url?.includes('/auth/')) {
        console.warn('⚠️ [API] No accessToken available for request:', {
          url: config.url,
          hasSession: !!cachedSession,
          sessionKeys: cachedSession ? Object.keys(cachedSession) : [],
          accessToken: cachedSession?.accessToken,
          user: cachedSession?.user
        })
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
    
    // Log all errors for debugging
    if (error.response) {
      const status = error.response.status
      const url = originalRequest?.url || error.config?.url || 'unknown'
      const method = originalRequest?.method || error.config?.method || 'unknown'
      const baseURL = error.config?.baseURL || API_URL
      const fullUrl = `${baseURL}${url}`
      
      if (status === 404) {
        console.error('❌ [API] 404 Not Found:', {
          method,
          url: fullUrl,
          baseURL,
          path: url,
          response: error.response?.data,
          headers: error.response?.headers
        })
      } else if (status === 401) {
        console.warn('🔐 [API] 401 Unauthorized:', {
          method,
          url: fullUrl,
          hasToken: !!originalRequest?.headers?.Authorization
        })
      } else {
        console.error(`❌ [API] ${status} Error:`, {
          method,
          url: fullUrl,
          status,
          response: error.response?.data
        })
      }
    } else if (error.request) {
      console.error('❌ [API] Network Error - No response received:', {
        url: originalRequest?.url || error.config?.url,
        baseURL: error.config?.baseURL || API_URL,
        message: error.message
      })
    } else {
      console.error('❌ [API] Request Setup Error:', error.message)
    }
    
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
        // Always fetch fresh session for token refresh
        cachedSession = await getSession()
        sessionCacheTime = Date.now()
        
        if (process.env.NODE_ENV === 'development') {
          console.log('🔄 [API] Attempting token refresh after 401:', {
            hasSession: !!cachedSession,
            hasAccessToken: !!cachedSession?.accessToken,
            hasRefreshToken: !!cachedSession?.refreshToken,
            url: originalRequest.url
          })
        }
        
        // If session doesn't exist or doesn't have accessToken, don't try to refresh
        // This might be a timing issue right after login
        if (!cachedSession || !cachedSession.accessToken) {
          // Clear cache to force fresh fetch on next request
          cachedSession = null
          sessionCacheTime = 0
          
          // Don't log warning for auth endpoints or if it's a timing issue
          if (process.env.NODE_ENV === 'development' && !originalRequest.url?.includes('/auth/')) {
            console.warn('⚠️ [API] No session or accessToken available for refresh')
          }
          // Don't redirect - just reject the error and let component handle it
          return Promise.reject(error)
        }
        
        if (cachedSession?.refreshToken) {
          // Try to refresh the token
          const refreshResponse = await axios.post(`${API_URL}/auth/refresh`, {
            refresh_token: cachedSession.refreshToken,
          }, {
            headers: {
              'Content-Type': 'application/json',
            }
          })

          const { access_token } = refreshResponse.data
          const accessToken = access_token

          if (accessToken) {
            // Update cached session with new token
            cachedSession = { ...cachedSession, accessToken }
            sessionCacheTime = Date.now()

            if (process.env.NODE_ENV === 'development') {
              console.log('✅ [API] Token refreshed successfully, retrying request')
            }

            // Retry the original request with new token
            originalRequest.headers.Authorization = `Bearer ${accessToken}`
            
            return api(originalRequest)
          } else {
            throw new Error('No access_token in refresh response')
          }
        } else {
          throw new Error('No refreshToken available')
        }
      } catch (refreshError: any) {
        // Clear cache on refresh error
        cachedSession = null
        sessionCacheTime = 0
        
        // Don't redirect immediately - let the component handle it based on session status
        // This prevents redirects during timing issues or when session is being refetched
        if (process.env.NODE_ENV === 'development') {
          console.warn('⚠️ [API] Token refresh failed:', {
            message: refreshError?.message || 'Unknown error',
            response: refreshError?.response?.data,
            status: refreshError?.response?.status
          })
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
