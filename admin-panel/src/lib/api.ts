import axios from "axios"
import { getSession } from "next-auth/react"

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8080"

export const api = axios.create({
  baseURL: API_URL,
  headers: {
    "Content-Type": "application/json",
  },
})

// Add JWT token to requests
api.interceptors.request.use(
  async (config) => {
    const session = await getSession()
    
    if (session?.accessToken) {
      config.headers.Authorization = `Bearer ${session.accessToken}`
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

    // If error is 401 and we haven't tried to refresh yet
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true

      try {
        const session = await getSession()
        
        if (session?.refreshToken) {
          // Try to refresh the token
          const response = await axios.post(`${API_URL}/auth/refresh`, {
            refresh_token: session.refreshToken,
          })

          const { access_token } = response.data
          const accessToken = access_token

          // Retry the original request with new token
          originalRequest.headers.Authorization = `Bearer ${accessToken}`
          
          return api(originalRequest)
        }
      } catch (refreshError) {
        // Refresh failed, redirect to login
        if (typeof window !== 'undefined') {
          window.location.href = '/login'
        }
        return Promise.reject(refreshError)
      }
    }

    // If error is 401 and we've already tried to refresh, redirect to login
    if (error.response?.status === 401) {
      if (typeof window !== 'undefined') {
        window.location.href = '/login'
      }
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
