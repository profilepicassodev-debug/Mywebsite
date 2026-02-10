"use client"

import { useEffect, useState, useRef, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { locationsApi, membersApi, usersApi, attendanceApi, frontDeskApi, dashboardApi, paymentsApi } from "@/lib/services/api.service"
import { 
  Users, 
  MapPin, 
  DollarSign, 
  Activity,
  TrendingUp,
  Building2,
  UserCheck,
  UserPlus,
  ClipboardList,
  CheckCircle,
  AlertCircle,
  Clock,
  CreditCard,
  Settings,
  ChevronDown,
  Globe,
  Eye,
  Shield,
  Phone,
  Target,
  ArrowRight
} from "lucide-react"

interface Location {
  id: string;
  name: string;
  address?: string;
  city?: string;
}

interface LocationStats {
  locationId: string;
  locationName: string;
  totalMembers: number;
  activeMembers: number;
  todayAttendance: number;
  monthlyRevenue: number;
  totalStaff: number;
  newEnquiries: number;
  pendingFollowups: number;
  expiringMemberships: number;
}

export default function SuperAdminDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [locations, setLocations] = useState<Location[]>([])
  const [selectedLocation, setSelectedLocation] = useState<string>('all')
  const [locationStats, setLocationStats] = useState<LocationStats[]>([])
  const [showLocationDropdown, setShowLocationDropdown] = useState(false)
  const queryClient = useQueryClient()
  
  const [overallStats, setOverallStats] = useState({
    totalLocations: 0,
    totalMembers: 0,
    totalActiveMembers: 0,
    totalTodayAttendance: 0,
    totalMonthlyRevenue: 0,
    totalStaff: 0,
    newEnquiries: 0,
    pendingFollowups: 0,
    expiringMemberships: 0,
  })
  const [salesStats, setSalesStats] = useState<any>(null)
  const [topPerformers, setTopPerformers] = useState<any[]>([])
  const [locationSalesStats, setLocationSalesStats] = useState<any[]>([])
  const [recentActivity, setRecentActivity] = useState<Array<{ text: string; time: string }>>([])

  // Get current location stats
  const currentStats = selectedLocation === 'all' 
    ? overallStats 
    : locationStats.find(s => s.locationId === selectedLocation) || overallStats

  const currentLocationName = selectedLocation === 'all' 
    ? 'All Locations' 
    : locations.find(l => l.id === selectedLocation)?.name || 'All Locations'

  // Real-time data fetching with React Query
  const { data: dashboardData, isLoading: dashboardLoading, error: dashboardError } = useRealtimeQuery<{
    locations: any[];
    locationStats: LocationStats[];
    overallStats: {
      totalLocations: number;
      totalMembers: number;
      totalActiveMembers: number;
      totalTodayAttendance: number;
      totalMonthlyRevenue: number;
      totalStaff: number;
      newEnquiries: number;
      pendingFollowups: number;
      expiringMemberships: number;
    };
  }>(
    ['superadmin-dashboard'],
    async () => {
      // Try the new superadmin overview endpoint first
      let overviewResponse
      try {
        overviewResponse = await dashboardApi.getSuperadminOverview()
      } catch (error: any) {
        console.warn("Superadmin overview endpoint not available, using fallback:", error?.response?.status)
        overviewResponse = null
      }

      if (overviewResponse?.data || overviewResponse) {
        const overviewData = overviewResponse?.data || overviewResponse || {}
        const locationStatsData = Array.isArray(overviewData?.locations) ? overviewData.locations : []
        const overallData = overviewData?.overall || {}

        if (locationStatsData.length > 0) {
          const accurateTotalCountRes = await membersApi.getCount().catch(() => ({ count: 0 }))
          const accurateTotalCount = accurateTotalCountRes?.count || 0
          
          const locationCountPromises = locationStatsData.map((loc: any) => 
            membersApi.getCount({ location_id: loc.locationId }).catch(() => ({ count: 0 }))
          )
          const locationCounts = await Promise.all(locationCountPromises)
          const locationCountMap = new Map<string, number>()
          locationStatsData.forEach((loc: any, index: number) => {
            const count = locationCounts[index]?.count || 0
            locationCountMap.set(loc.locationId, count)
          })

          const mappedLocations = locationStatsData.map((loc: any) => ({
            id: loc.locationId,
            name: loc.locationName,
            city: loc.city,
          }))

          const mappedStats: LocationStats[] = locationStatsData.map((s: any) => {
            const accurateCount = locationCountMap.get(s.locationId) || s.totalMembers || 0
            return {
              locationId: s.locationId,
              locationName: s.locationName,
              totalMembers: accurateCount,
              activeMembers: s.activeMembers || 0,
              todayAttendance: s.todayAttendance || 0,
              monthlyRevenue: s.monthlyRevenue || 0,
              totalStaff: s.totalStaff || 0,
              newEnquiries: s.newEnquiries || 0,
              pendingFollowups: s.pendingFollowups || 0,
              expiringMemberships: s.expiringMemberships || 0,
            }
          })

          return {
            locations: mappedLocations,
            locationStats: mappedStats,
            overallStats: {
              totalLocations: overallData.totalLocations ?? mappedLocations.length,
              totalMembers: accurateTotalCount || overallData.totalMembers || mappedStats.reduce((sum, s) => sum + s.totalMembers, 0),
              totalActiveMembers: overallData.totalActiveMembers ?? mappedStats.reduce((sum, s) => sum + s.activeMembers, 0),
              totalTodayAttendance: overallData.totalTodayAttendance ?? mappedStats.reduce((sum, s) => sum + s.todayAttendance, 0),
              totalMonthlyRevenue: overallData.totalMonthlyRevenue ?? mappedStats.reduce((sum, s) => sum + s.monthlyRevenue, 0),
              totalStaff: overallData.totalStaff ?? mappedStats.reduce((sum, s) => sum + s.totalStaff, 0),
              newEnquiries: overallData.newEnquiries ?? mappedStats.reduce((sum, s) => sum + s.newEnquiries, 0),
              pendingFollowups: overallData.pendingFollowups ?? mappedStats.reduce((sum, s) => sum + s.pendingFollowups, 0),
              expiringMemberships: overallData.expiringMemberships ?? mappedStats.reduce((sum, s) => sum + s.expiringMemberships, 0),
            }
          };
        }
      }

      // Fallback to legacy method
      const locationsResponse = await locationsApi.getAll()
      const locationsData = Array.isArray(locationsResponse?.data) 
        ? locationsResponse.data 
        : (Array.isArray(locationsResponse) ? locationsResponse : [])
      
      const [membersCountRes, membersRes, dashboardStatsRes, usersRes, enquiriesRes] = await Promise.allSettled([
        membersApi.getCount(),
        membersApi.getAll({ limit: 5000, page: 1 }),
        dashboardApi.getStats(),
        usersApi.getAll(),
        frontDeskApi.getEnquiries()
      ])

      const totalMembersCount = membersCountRes.status === 'fulfilled' 
        ? (membersCountRes.value?.count || 0)
        : 0

      const allMembers = membersRes.status === 'fulfilled'
        ? (Array.isArray(membersRes.value?.data?.data) ? membersRes.value.data.data : 
           (Array.isArray(membersRes.value?.data) ? membersRes.value.data : 
           (Array.isArray(membersRes.value) ? membersRes.value : [])))
        : []
      const dashboardStats = dashboardStatsRes.status === 'fulfilled'
        ? (dashboardStatsRes.value?.data || dashboardStatsRes.value || {})
        : {}
      const allUsers = usersRes.status === 'fulfilled'
        ? (Array.isArray(usersRes.value?.data) ? usersRes.value.data : (Array.isArray(usersRes.value) ? usersRes.value : []))
        : []
      const allEnquiries = enquiriesRes.status === 'fulfilled'
        ? (Array.isArray(enquiriesRes.value?.data) ? enquiriesRes.value.data : (Array.isArray(enquiriesRes.value) ? enquiriesRes.value : []))
        : []

      const locationCountPromises = locationsData.map((location: any) => 
        membersApi.getCount({ location_id: location.id }).catch(() => ({ count: 0 }))
      )
      const locationCounts = await Promise.all(locationCountPromises)
      const locationCountMap = new Map<string, number>()
      locationsData.forEach((location: any, index: number) => {
        const count = locationCounts[index]?.count || 0
        locationCountMap.set(location.id, count)
      })

      const stats: LocationStats[] = locationsData.map((location: any) => {
        const locationMembers = allMembers.filter((m: any) => m.location_id === location.id)
        const locationUsers = allUsers.filter((u: any) => u.location_id === location.id)
        const locationEnquiries = allEnquiries.filter((e: any) => e.location_id === location.id)
        const accurateTotalCount = locationCountMap.get(location.id) || locationMembers.length

        return {
          locationId: location.id,
          locationName: location.name,
          totalMembers: accurateTotalCount,
          activeMembers: locationMembers.filter((m: any) => (m.status || m.membership_status) === "active").length,
          todayAttendance: Math.floor((dashboardStats.today_member_checkins || 0) / Math.max(locationsData.length, 1)),
          monthlyRevenue: locationMembers.reduce((sum: number, m: any) => 
            sum + (m.amount || m.monthlyPayment || m.monthly_payment || 0), 0),
          totalStaff: locationUsers.filter((u: any) => u.role !== "member").length,
          newEnquiries: locationEnquiries.filter((e: any) => e.status === "new").length,
          pendingFollowups: locationEnquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
          expiringMemberships: locationMembers.filter((m: any) => {
            const expiryRaw = m.end_date || m.membership_expiry || m.membershipExpiry
            if (!expiryRaw) return false
            const expiry = new Date(expiryRaw)
            const now = new Date()
            const thirtyDaysFromNow = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000)
            return expiry <= thirtyDaysFromNow && expiry >= now
          }).length,
        }
      })

      return {
        locations: locationsData,
        locationStats: stats,
        overallStats: {
          totalLocations: locationsData.length,
          totalMembers: totalMembersCount || stats.reduce((sum, s) => sum + s.totalMembers, 0),
          totalActiveMembers: stats.reduce((sum, s) => sum + s.activeMembers, 0),
          totalTodayAttendance: dashboardStats.today_member_checkins || 0,
          totalMonthlyRevenue: stats.reduce((sum, s) => sum + s.monthlyRevenue, 0),
          totalStaff: stats.reduce((sum, s) => sum + s.totalStaff, 0),
          newEnquiries: stats.reduce((sum, s) => sum + s.newEnquiries, 0),
          pendingFollowups: dashboardStats.pending_followups || stats.reduce((sum, s) => sum + s.pendingFollowups, 0),
          expiringMemberships: stats.reduce((sum, s) => sum + s.expiringMemberships, 0),
        }
      };
    },
    {
      enabled: status === "authenticated" && (session?.user?.role === "super_admin" || session?.user?.role === "superadmin"),
    }
  )

  // Update local state when query data changes
  useEffect(() => {
    if (dashboardData) {
      setLocations(dashboardData.locations)
      setLocationStats(dashboardData.locationStats)
      setOverallStats(dashboardData.overallStats)
    }
  }, [dashboardData])

  // Set loading state
  const [loading, setLoading] = useState(true)
  useEffect(() => {
    setLoading(dashboardLoading)
  }, [dashboardLoading])

  // Handle errors
  useEffect(() => {
    if (dashboardError) {
      const error: any = dashboardError
      console.error("Error fetching dashboard data:", error)
      if (error?.response?.status !== 404) {
        toast.error(error?.response?.data?.message || "Failed to fetch dashboard data")
      }
    }
  }, [dashboardError])

  // Fetch sales stats when location changes
  useEffect(() => {
    if (!dashboardLoading && dashboardData) {
      fetchSalesStats()
      if (selectedLocation !== 'all') {
        fetchRecentActivity()
      } else {
        setRecentActivity([])
      }
    }
  }, [selectedLocation, dashboardLoading, dashboardData])

  // Handle errors
  useEffect(() => {
    if (dashboardError) {
      const error: any = dashboardError
      console.error("Error fetching dashboard data:", error)
      if (error?.response?.status !== 404) {
        toast.error(error?.response?.data?.message || "Failed to fetch dashboard data")
      }
    }
  }, [dashboardError])

  // Auth check and redirects
  useEffect(() => {
    if (status === "loading") return
    
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    
    if (status === "authenticated" && session?.user?.role) {
      const userRole = session.user.role
      
      if (userRole !== "super_admin" && userRole !== "superadmin") {
        const currentPath = typeof window !== 'undefined' ? window.location.pathname : ''
        if (currentPath !== "/admin/dashboard") {
          window.location.replace("/admin/dashboard")
        }
        return
      }
    }
  }, [status, session, router])

  // OLD fetchData - replaced by React Query above
  const _old_fetchData = async () => {
    const fetchWithFallback = async () => {
      // Legacy fallback using existing endpoints
      const locationsResponse = await locationsApi.getAll()
      const locationsData = Array.isArray(locationsResponse?.data) 
        ? locationsResponse.data 
        : (Array.isArray(locationsResponse) ? locationsResponse : [])
      
      setLocations(locationsData)

      // Fetch member count for accurate stats instead of relying on fetched array length
      const [membersCountRes, membersRes, dashboardStatsRes, usersRes, enquiriesRes] = await Promise.allSettled([
        membersApi.getCount(), // Get accurate total count
        membersApi.getAll({ limit: 5000, page: 1 }), // Fetch all members for calculations (current: ~1834)
        dashboardApi.getStats(),
        usersApi.getAll(),
        frontDeskApi.getEnquiries()
      ])

      // Get accurate total count
      const totalMembersCount = membersCountRes.status === 'fulfilled' 
        ? (membersCountRes.value?.count || 0)
        : 0

      const allMembers = membersRes.status === 'fulfilled'
        ? (Array.isArray(membersRes.value?.data?.data) ? membersRes.value.data.data : 
           (Array.isArray(membersRes.value?.data) ? membersRes.value.data : 
           (Array.isArray(membersRes.value) ? membersRes.value : [])))
        : []
      const dashboardStats = dashboardStatsRes.status === 'fulfilled'
        ? (dashboardStatsRes.value?.data || dashboardStatsRes.value || {})
        : {}
      const allUsers = usersRes.status === 'fulfilled'
        ? (Array.isArray(usersRes.value?.data) ? usersRes.value.data : (Array.isArray(usersRes.value) ? usersRes.value : []))
        : []
      const allEnquiries = enquiriesRes.status === 'fulfilled'
        ? (Array.isArray(enquiriesRes.value?.data) ? enquiriesRes.value.data : (Array.isArray(enquiriesRes.value) ? enquiriesRes.value : []))
        : []

      // Fetch member counts for each location in parallel for accurate stats
      const locationCountPromises = locationsData.map((location: any) => 
        membersApi.getCount({ location_id: location.id }).catch(() => ({ count: 0 }))
      )
      const locationCounts = await Promise.all(locationCountPromises)
      const locationCountMap = new Map<string, number>()
      locationsData.forEach((location: any, index: number) => {
        const count = locationCounts[index]?.count || 0
        locationCountMap.set(location.id, count)
      })

      const stats: LocationStats[] = locationsData.map((location: any) => {
        const locationMembers = allMembers.filter((m: any) => m.location_id === location.id)
        const locationUsers = allUsers.filter((u: any) => u.location_id === location.id)
        const locationEnquiries = allEnquiries.filter((e: any) => e.location_id === location.id)

        // Use count from API for accurate total, fallback to array length
        const accurateTotalCount = locationCountMap.get(location.id) || locationMembers.length

        return {
          locationId: location.id,
          locationName: location.name,
          totalMembers: accurateTotalCount, // Use accurate count from API
          activeMembers: locationMembers.filter((m: any) => (m.status || m.membership_status) === "active").length,
          todayAttendance: Math.floor((dashboardStats.today_member_checkins || 0) / Math.max(locationsData.length, 1)),
          monthlyRevenue: locationMembers.reduce((sum: number, m: any) => 
            sum + (m.amount || m.monthlyPayment || m.monthly_payment || 0), 0),
          totalStaff: locationUsers.filter((u: any) => u.role !== "member").length,
          newEnquiries: locationEnquiries.filter((e: any) => e.status === "new").length,
          pendingFollowups: locationEnquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
          expiringMemberships: locationMembers.filter((m: any) => {
            const expiryRaw = m.end_date || m.membership_expiry || m.membershipExpiry
            if (!expiryRaw) return false
            const expiry = new Date(expiryRaw)
            const now = new Date()
            const thirtyDaysFromNow = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000)
            return expiry <= thirtyDaysFromNow && expiry >= now
          }).length,
        }
      })

      setLocationStats(stats)

      setOverallStats({
        totalLocations: locationsData.length,
        totalMembers: totalMembersCount || stats.reduce((sum, s) => sum + s.totalMembers, 0), // Use accurate total count from API
        totalActiveMembers: stats.reduce((sum, s) => sum + s.activeMembers, 0),
        totalTodayAttendance: dashboardStats.today_member_checkins || 0,
        totalMonthlyRevenue: stats.reduce((sum, s) => sum + s.monthlyRevenue, 0),
        totalStaff: stats.reduce((sum, s) => sum + s.totalStaff, 0),
        newEnquiries: stats.reduce((sum, s) => sum + s.newEnquiries, 0),
        pendingFollowups: dashboardStats.pending_followups || stats.reduce((sum, s) => sum + s.pendingFollowups, 0),
        expiringMemberships: stats.reduce((sum, s) => sum + s.expiringMemberships, 0),
      })
    }

    try {
      // isFetchingRef.current = true (removed - old function)
      setLoading(true)

      // Try the new superadmin overview endpoint first
      let overviewResponse
      try {
        overviewResponse = await dashboardApi.getSuperadminOverview()
      } catch (error: any) {
        // If endpoint doesn't exist (404) or other error, use fallback
        console.warn("Superadmin overview endpoint not available, using fallback:", error?.response?.status)
        overviewResponse = null
      }

      if (overviewResponse?.data || overviewResponse) {
        const overviewData = overviewResponse?.data || overviewResponse || {}
        const locationStatsData = Array.isArray(overviewData?.locations) ? overviewData.locations : []
        const overallData = overviewData?.overall || {}

        if (locationStatsData.length > 0) {
          // Fetch accurate member counts to override any limited data from overview endpoint
          const accurateTotalCountRes = await membersApi.getCount().catch(() => ({ count: 0 }))
          const accurateTotalCount = accurateTotalCountRes?.count || 0
          console.log('📊 [SUPERADMIN] Accurate total member count from API:', accurateTotalCount)
          console.log('📊 [SUPERADMIN] Overview endpoint totalMembers:', overallData.totalMembers)
          
          // Fetch counts for each location
          const locationCountPromises = locationStatsData.map((loc: any) => 
            membersApi.getCount({ location_id: loc.locationId }).catch(() => ({ count: 0 }))
          )
          const locationCounts = await Promise.all(locationCountPromises)
          const locationCountMap = new Map<string, number>()
          locationStatsData.forEach((loc: any, index: number) => {
            const count = locationCounts[index]?.count || 0
            locationCountMap.set(loc.locationId, count)
          })

          const mappedLocations = locationStatsData.map((loc: any) => ({
            id: loc.locationId,
            name: loc.locationName,
            city: loc.city,
          }))
          setLocations(mappedLocations)

          const mappedStats: LocationStats[] = locationStatsData.map((s: any) => {
            // Use accurate count from API, fallback to overview data
            const accurateCount = locationCountMap.get(s.locationId) || s.totalMembers || 0
            return {
              locationId: s.locationId,
              locationName: s.locationName,
              totalMembers: accurateCount, // Use accurate count from API
              activeMembers: s.activeMembers || 0,
              todayAttendance: s.todayAttendance || 0,
              monthlyRevenue: s.monthlyRevenue || 0,
              totalStaff: s.totalStaff || 0,
              newEnquiries: s.newEnquiries || 0,
              pendingFollowups: s.pendingFollowups || 0,
              expiringMemberships: s.expiringMemberships || 0,
            }
          })

          setLocationStats(mappedStats)
          setOverallStats({
            totalLocations: overallData.totalLocations ?? mappedLocations.length,
            totalMembers: accurateTotalCount || overallData.totalMembers || mappedStats.reduce((sum, s) => sum + s.totalMembers, 0), // Use accurate count from API
            totalActiveMembers: overallData.totalActiveMembers ?? mappedStats.reduce((sum, s) => sum + s.activeMembers, 0),
            totalTodayAttendance: overallData.totalTodayAttendance ?? mappedStats.reduce((sum, s) => sum + s.todayAttendance, 0),
            totalMonthlyRevenue: overallData.totalMonthlyRevenue ?? mappedStats.reduce((sum, s) => sum + s.monthlyRevenue, 0),
            totalStaff: overallData.totalStaff ?? mappedStats.reduce((sum, s) => sum + s.totalStaff, 0),
            newEnquiries: overallData.newEnquiries ?? mappedStats.reduce((sum, s) => sum + s.newEnquiries, 0),
            pendingFollowups: overallData.pendingFollowups ?? mappedStats.reduce((sum, s) => sum + s.pendingFollowups, 0),
            expiringMemberships: overallData.expiringMemberships ?? mappedStats.reduce((sum, s) => sum + s.expiringMemberships, 0),
          })
          return
        }
      }

      // Fallback to legacy method if new endpoint didn't work
      console.log("Using fallback data fetching method")
      await fetchWithFallback()
    } catch (error: any) {
      console.error("Error fetching dashboard data:", error)
      // Don't show toast for 404 errors (endpoint not deployed yet)
      if (error?.response?.status !== 404) {
        toast.error(error?.response?.data?.message || "Failed to fetch dashboard data")
      }
      // Always try fallback
      try {
        await fetchWithFallback()
      } catch (fallbackError: any) {
        console.error("Fallback also failed:", fallbackError)
        toast.error("Failed to load dashboard data. Please refresh the page.")
        // Set empty stats to prevent crashes
        setOverallStats({
          totalLocations: 0,
          totalMembers: 0,
          totalActiveMembers: 0,
          totalTodayAttendance: 0,
          totalMonthlyRevenue: 0,
          totalStaff: 0,
          newEnquiries: 0,
          pendingFollowups: 0,
          expiringMemberships: 0,
        })
        setLocationStats([])
      }
    } finally {
      setLoading(false)
      // isFetchingRef.current = false (removed - old function)
      // hasFetchedRef.current = true (removed - old function)
    }
    
    // Fetch sales stats (non-blocking)
    fetchSalesStats()
  }
  
  const fetchSalesStats = async () => {
    try {
      const today = new Date()
      const [overallResponse, topPerformersResponse, locationStatsResponse] = await Promise.all([
        frontDeskApi.getOverallSalesStats({
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear(),
          location_id: selectedLocation === 'all' ? undefined : selectedLocation
        }).catch(() => null),
        frontDeskApi.getTopPerformers({
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear(),
          limit: 10,
          sort_by: "revenue",
          location_id: selectedLocation === 'all' ? undefined : selectedLocation
        }).catch(() => null),
        frontDeskApi.getLocationSalesStats({
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear()
        }).catch(() => null)
      ])
      
      if (overallResponse?.data || overallResponse) {
        setSalesStats(overallResponse?.data || overallResponse)
      }
      if (topPerformersResponse?.data || topPerformersResponse) {
        setTopPerformers((topPerformersResponse?.data || topPerformersResponse)?.top_performers || [])
      }
      if (locationStatsResponse?.data || locationStatsResponse) {
        setLocationSalesStats((locationStatsResponse?.data || locationStatsResponse)?.location_stats || [])
      }
    } catch (error: any) {
      console.error("Error fetching sales stats:", error)
      // Don't show error toast - sales stats are optional
    }
  }
  
  const fetchRecentActivity = async () => {
    try {
      if (selectedLocation === 'all') return // Only show activity for specific locations
      
      const locationId = selectedLocation
      const locationParams = { location_id: locationId }
      
      const [membersRes, paymentsRes, enquiriesRes, attendanceRes] = await Promise.allSettled([
        membersApi.getAll({ limit: 5000, page: 1 }), // Fetch all members for accurate stats (current: ~1834)
        paymentsApi.getAll({ dateFrom: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0], ...locationParams }),
        frontDeskApi.getEnquiries(locationParams),
        attendanceApi.getAll({ date: new Date().toISOString().split('T')[0], ...locationParams })
      ])
      
      // Handle members response - both paginated and array formats
      let members: any[] = []
      if (membersRes.status === 'fulfilled') {
        if (membersRes.value?.data) {
          if (Array.isArray(membersRes.value.data)) {
            members = membersRes.value.data
          } else if (membersRes.value.data?.data && Array.isArray(membersRes.value.data.data)) {
            members = membersRes.value.data.data
          }
        } else if (Array.isArray(membersRes.value)) {
          members = membersRes.value
        }
      }
      const payments = paymentsRes.status === 'fulfilled'
        ? (Array.isArray(paymentsRes.value?.data) ? paymentsRes.value.data : (Array.isArray(paymentsRes.value) ? paymentsRes.value : []))
        : []
      const enquiries = enquiriesRes.status === 'fulfilled'
        ? (Array.isArray(enquiriesRes.value?.data) ? enquiriesRes.value.data : (Array.isArray(enquiriesRes.value) ? enquiriesRes.value : []))
        : []
      const attendance = attendanceRes.status === 'fulfilled'
        ? (Array.isArray(attendanceRes.value?.data) ? attendanceRes.value.data : (Array.isArray(attendanceRes.value) ? attendanceRes.value : []))
        : []
      
      const activities: Array<{ text: string; time: string; timestamp: number }> = []
      
      // Recent members
      const recentMembers = [...members]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 3)
      
      recentMembers.forEach((member: any) => {
        const memberName = `${member.first_name || ''} ${member.last_name || ''}`.trim() || 'Unknown Member'
        const timestamp = new Date(member.created_at || member.createdAt || 0).getTime()
        const timeAgo = formatTimeAgo(member.created_at || member.createdAt)
        activities.push({
          text: `New member registered: ${memberName}`,
          time: timeAgo,
          timestamp
        })
      })
      
      // Recent payments
      const recentPayments = [...payments]
        .filter((p: any) => p.status === 'completed')
        .sort((a: any, b: any) => {
          const dateA = new Date(a.payment_date || a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.payment_date || b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 2)
      
      recentPayments.forEach((payment: any) => {
        const amount = payment.amount || payment.total_amount || 0
        const timestamp = new Date(payment.payment_date || payment.created_at || payment.createdAt || 0).getTime()
        const timeAgo = formatTimeAgo(payment.payment_date || payment.created_at || payment.createdAt)
        activities.push({
          text: `Payment received: ₹${parseFloat(amount).toLocaleString()}`,
          time: timeAgo,
          timestamp
        })
      })
      
      // Recent enquiries
      const recentEnquiries = [...enquiries]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 2)
      
      recentEnquiries.forEach((enquiry: any) => {
        const timestamp = new Date(enquiry.created_at || enquiry.createdAt || 0).getTime()
        const timeAgo = formatTimeAgo(enquiry.created_at || enquiry.createdAt)
        activities.push({
          text: `New enquiry created`,
          time: timeAgo,
          timestamp
        })
      })
      
      // Sort and limit
      const sortedActivities = activities
        .sort((a, b) => b.timestamp - a.timestamp)
        .slice(0, 5)
        .map(({ text, time }) => ({ text, time }))
      
      setRecentActivity(sortedActivities)
    } catch (error: any) {
      console.error("Error fetching recent activity:", error)
      setRecentActivity([])
    }
  }
  
  const formatTimeAgo = (dateString: string | undefined): string => {
    if (!dateString) return 'Unknown time'
    try {
      const date = new Date(dateString)
      const now = new Date()
      const diffMs = now.getTime() - date.getTime()
      const diffMins = Math.floor(diffMs / 60000)
      const diffHours = Math.floor(diffMs / 3600000)
      const diffDays = Math.floor(diffMs / 86400000)
      
      if (diffMins < 1) return 'Just now'
      if (diffMins < 60) return `${diffMins} min ago`
      if (diffHours < 24) return `${diffHours} hour${diffHours > 1 ? 's' : ''} ago`
      if (diffDays < 7) return `${diffDays} day${diffDays > 1 ? 's' : ''} ago`
      return date.toLocaleDateString()
    } catch {
      return 'Unknown time'
    }
  }
  
  useEffect(() => {
    if (selectedLocation) {
      fetchSalesStats()
      if (selectedLocation !== 'all') {
        fetchRecentActivity()
      } else {
        setRecentActivity([])
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [selectedLocation])

  const quickActions = [
    {
      id: 'new-enquiry',
      label: 'New Enquiry',
      icon: ClipboardList,
      onClick: () => router.push('/admin/enquiries/new'),
      color: '#EF4444',
      bgColor: 'from-red-500 to-red-600'
    },
    {
      id: 'manage-locations',
      label: 'Locations',
      icon: Building2,
      onClick: () => router.push('/admin/locations'),
      color: '#8B5CF6',
      bgColor: 'from-purple-500 to-purple-600'
    },
    {
      id: 'manage-users',
      label: 'Users',
      icon: Users,
      onClick: () => router.push('/admin/users'),
      color: '#10B981',
      bgColor: 'from-green-500 to-green-600'
    },
    {
      id: 'view-reports',
      label: 'Reports',
      icon: TrendingUp,
      onClick: () => router.push('/admin/reports'),
      color: '#F59E0B',
      bgColor: 'from-amber-500 to-amber-600'
    },
    {
      id: 'settings',
      label: 'Settings',
      icon: Settings,
      onClick: () => router.push('/admin/settings'),
      color: '#6B7280',
      bgColor: 'from-gray-500 to-gray-600'
    },
  ]

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header with Location Selector */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-2 sm:gap-3 mb-2">
            <div className="h-8 w-8 sm:h-10 sm:w-10 rounded-lg sm:rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
              <Shield className="h-4 w-4 sm:h-5 sm:w-5 text-white" />
            </div>
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">
              Super Admin Dashboard
            </h1>
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Welcome back, {session?.user?.name?.split(' ')[0] || 'Super Admin'}! Here's your organization overview.
          </p>
        </div>
        
        {/* Location Selector */}
        <div className="relative w-full lg:w-auto">
          <button
            onClick={() => setShowLocationDropdown(!showLocationDropdown)}
            className="glass-card-premium flex items-center gap-2 sm:gap-3 px-3 sm:px-5 py-2 sm:py-3 rounded-lg sm:rounded-2xl border-2 border-white/60 hover:border-[#87CEEB]/60 transition-all shadow-lg hover:shadow-xl w-full lg:min-w-[220px]"
          >
            <div className="h-6 w-6 sm:h-8 sm:w-8 rounded-lg bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 flex items-center justify-center flex-shrink-0">
              {selectedLocation === 'all' ? (
                <Globe className="h-3 w-3 sm:h-4 sm:w-4 text-[#5FB8E8]" />
              ) : (
                <MapPin className="h-3 w-3 sm:h-4 sm:w-4 text-[#5FB8E8]" />
              )}
            </div>
            <div className="flex-1 text-left min-w-0">
              <p className="text-xs text-gray-500 font-medium">Viewing</p>
              <p className="text-xs sm:text-sm font-bold text-gray-900 truncate">{currentLocationName}</p>
            </div>
            <ChevronDown className={`h-3 w-3 sm:h-4 sm:w-4 text-gray-400 transition-transform flex-shrink-0 ${showLocationDropdown ? 'rotate-180' : ''}`} />
          </button>
          
          {showLocationDropdown && (
            <div className="glass-card-premium absolute right-0 mt-2 w-full rounded-2xl border-2 border-white/60 shadow-2xl z-50 overflow-hidden backdrop-blur-xl">
              <div 
                className={`px-4 py-3 cursor-pointer hover:bg-gray-50 flex items-center gap-3 ${selectedLocation === 'all' ? 'bg-[#87CEEB]/10 border-l-4 border-[#87CEEB]' : ''}`}
                onClick={() => { setSelectedLocation('all'); setShowLocationDropdown(false); }}
              >
                <Globe className="h-4 w-4 text-[#5FB8E8]" />
                <span className="font-semibold text-sm">All Locations</span>
                {selectedLocation === 'all' && <CheckCircle className="h-4 w-4 text-[#5FB8E8] ml-auto" />}
              </div>
              <div className="border-t border-gray-100"></div>
              {locations.map((location) => (
                <div
                  key={location.id}
                  className={`px-4 py-3 cursor-pointer hover:bg-gray-50 flex items-center gap-3 ${selectedLocation === location.id ? 'bg-[#87CEEB]/10 border-l-4 border-[#87CEEB]' : ''}`}
                  onClick={() => { setSelectedLocation(location.id); setShowLocationDropdown(false); }}
                >
                  <MapPin className="h-4 w-4 text-gray-400" />
                  <div className="flex-1">
                    <span className="font-semibold text-sm">{location.name}</span>
                    {location.city && <span className="text-xs text-gray-500 ml-2">{location.city}</span>}
                  </div>
                  {selectedLocation === location.id && <CheckCircle className="h-4 w-4 text-[#5FB8E8]" />}
                </div>
              ))}
            </div>
          )}
        </div>
      </div>

      {/* Stats Grid - CLICKABLE */}
      <div className={`grid grid-cols-1 sm:grid-cols-2 ${selectedLocation === 'all' ? 'lg:grid-cols-3 xl:grid-cols-6' : 'lg:grid-cols-5'} gap-4 auto-rows-fr`}>
        {selectedLocation === 'all' && (
          <div 
            onClick={() => router.push('/admin/locations')}
            className="stat-card-premium group h-full cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
          >
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50 group-hover:opacity-70 transition-opacity"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Locations</p>
                <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                  <Building2 className="h-6 w-6 text-[#8B5CF6]" />
                </div>
              </div>
              <div className="stat-number mb-1 flex items-center gap-2">
                {overallStats.totalLocations}
                <ArrowRight className="h-4 w-4 opacity-0 group-hover:opacity-100 transition-opacity text-[#8B5CF6]" />
              </div>
              <p className="text-xs text-gray-500 font-medium">Active branches</p>
            </div>
          </div>
        )}

        <div 
          onClick={() => router.push('/admin/members')}
          className="stat-card-premium group h-full cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-1 flex items-center gap-2">
              {selectedLocation === 'all' ? overallStats.totalMembers : (currentStats as LocationStats).totalMembers}
              <ArrowRight className="h-4 w-4 opacity-0 group-hover:opacity-100 transition-opacity text-[#3B82F6]" />
            </div>
            <div className="flex items-center text-xs gap-1">
              <span className="text-green-600 font-bold">{selectedLocation === 'all' ? overallStats.totalActiveMembers : (currentStats as LocationStats).activeMembers}</span>
              <span className="text-gray-500">active</span>
            </div>
          </div>
        </div>

        <div 
          onClick={() => router.push('/admin/attendance')}
          className="stat-card-premium group h-full cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Attendance</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <Activity className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-1 flex items-center gap-2">
              {selectedLocation === 'all' ? overallStats.totalTodayAttendance : (currentStats as LocationStats).todayAttendance}
              <ArrowRight className="h-4 w-4 opacity-0 group-hover:opacity-100 transition-opacity text-[#10B981]" />
            </div>
            <p className="text-xs text-gray-500 font-medium">Check-ins today</p>
          </div>
        </div>

        <div 
          onClick={() => router.push('/admin/payments')}
          className="stat-card-premium group h-full cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Monthly Revenue</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <DollarSign className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-1 flex items-center gap-2">
              ₹{(selectedLocation === 'all' ? overallStats.totalMonthlyRevenue : (currentStats as LocationStats).monthlyRevenue).toLocaleString()}
              <ArrowRight className="h-4 w-4 opacity-0 group-hover:opacity-100 transition-opacity text-[#F59E0B]" />
            </div>
            <div className="flex items-center text-xs gap-1">
              <TrendingUp className="h-3 w-3 text-green-600" />
              <span className="text-green-600 font-bold">+8.2%</span>
              <span className="text-gray-500">from last month</span>
            </div>
          </div>
        </div>

        <div 
          onClick={() => router.push('/admin/enquiries')}
          className="stat-card-premium group h-full cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New Enquiries</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <AlertCircle className="h-6 w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number mb-1 flex items-center gap-2">
              {selectedLocation === 'all' ? overallStats.newEnquiries : (currentStats as LocationStats).newEnquiries}
              <ArrowRight className="h-4 w-4 opacity-0 group-hover:opacity-100 transition-opacity text-[#EF4444]" />
            </div>
            <p className="text-xs text-gray-500 font-medium">Pending follow-up</p>
          </div>
        </div>

        <div 
          onClick={() => router.push('/admin/users')}
          className="stat-card-premium group h-full cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Staff</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <UserCheck className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-1 flex items-center gap-2">
              {selectedLocation === 'all' ? overallStats.totalStaff : (currentStats as LocationStats).totalStaff}
              <ArrowRight className="h-4 w-4 opacity-0 group-hover:opacity-100 transition-opacity text-[#8B5CF6]" />
            </div>
            <p className="text-xs text-gray-500 font-medium">Active employees</p>
          </div>
        </div>
      </div>

      {/* Sales Performance Section - Only for Super Admin */}
      <div className="mb-6">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-black text-gray-900">Overall Sales Performance</h2>
          {/* Operations dashboard removed - admins handle individual locations */}
        </div>
        
        {/* Overall Stats Cards */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6">
          <PerformanceCard
            title="Enquiries Created"
            current={salesStats?.enquiries_created || 0}
            target={0}
            icon={Phone}
            color="blue"
          />
          <PerformanceCard
            title="Members Registered"
            current={salesStats?.members_registered || 0}
            target={0}
            icon={UserPlus}
            color="green"
          />
          <PerformanceCard
            title="Conversions"
            current={salesStats?.enquiries_converted || 0}
            target={0}
            icon={Target}
            color="purple"
          />
          <PerformanceCard
            title="Revenue"
            current={salesStats?.total_revenue || 0}
            target={0}
            icon={DollarSign}
            color="orange"
            isCurrency
          />
        </div>
        
        {salesStats?.conversion_rate !== undefined && (
          <div className="mb-6 glass-card-premium p-4 rounded-xl">
            <p className="text-sm font-bold text-gray-600">
              Overall Conversion Rate: <span className="text-gray-900">{salesStats.conversion_rate}%</span>
            </p>
          </div>
        )}
        
        {/* Top Performers and Location Stats Grid */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
          {/* Top Performers */}
          {topPerformers.length > 0 ? (
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <TrendingUp className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Top Performers
              </h3>
              <div className="space-y-3">
                {topPerformers.slice(0, 5).map((performer: any, index: number) => (
                  <div key={performer.user_id} className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-3">
                        <div className="h-8 w-8 rounded-lg flex items-center justify-center font-black text-white text-sm"
                          style={{
                            background: index === 0 ? 'linear-gradient(135deg, #F59E0B 0%, #D97706 100%)' :
                                       index === 1 ? 'linear-gradient(135deg, #6B7280 0%, #4B5563 100%)' :
                                       index === 2 ? 'linear-gradient(135deg, #CD7F32 0%, #A0522D 100%)' :
                                       'linear-gradient(135deg, #87CEEB 0%, #5FB8E8 100%)'
                          }}>
                          {index + 1}
                        </div>
                        <div>
                          <p className="font-bold text-gray-900">{performer.name}</p>
                          <p className="text-xs text-gray-500">{performer.location_name}</p>
                        </div>
                      </div>
                      <div className="text-right">
                        <p className="font-black text-gray-900">₹{performer.revenue.toLocaleString()}</p>
                        <p className="text-xs text-gray-500">{performer.members_registered} members</p>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <TrendingUp className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Top Performers
              </h3>
              <p className="text-gray-500 text-sm">No performance data available</p>
            </div>
          )}
          
          {/* Location Sales Stats */}
          {locationSalesStats.length > 0 ? (
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <MapPin className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Location Sales Stats
              </h3>
              <div className="space-y-3">
                {locationSalesStats.map((location: any) => (
                  <div key={location.location_id} className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                    <div className="flex items-center justify-between mb-2">
                      <p className="font-black text-gray-900">{location.location_name}</p>
                      <p className="font-black text-[#87CEEB]">₹{location.revenue.toLocaleString()}</p>
                    </div>
                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 text-xs">
                      <div>
                        <p className="text-gray-500">Enquiries</p>
                        <p className="font-bold text-gray-900">{location.enquiries_created}</p>
                      </div>
                      <div>
                        <p className="text-gray-500">Members</p>
                        <p className="font-bold text-gray-900">{location.members_registered}</p>
                      </div>
                      <div>
                        <p className="text-gray-500">Conversion</p>
                        <p className="font-bold text-gray-900">{location.conversion_rate}%</p>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <MapPin className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Location Sales Stats
              </h3>
              <p className="text-gray-500 text-sm">No location data available</p>
            </div>
          )}
        </div>
      </div>

      {/* Main Content Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6">
        {/* Location Performance / Quick Actions */}
        <div className="lg:col-span-2 glass-card-premium p-6 rounded-2xl border-2 border-white/60">
          <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
            <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
              <Building2 className="h-5 w-5 text-[#87CEEB]" />
            </div>
            {selectedLocation === 'all' ? 'Location Performance' : 'Quick Actions'}
          </h2>
          
          {selectedLocation === 'all' ? (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6 auto-rows-fr">
              {locationStats.map((stat) => (
                <div
                  key={stat.locationId}
                  onClick={() => setSelectedLocation(stat.locationId)}
                  className="glass-card-premium p-6 rounded-2xl cursor-pointer transition-all duration-300 hover:shadow-2xl hover:scale-[1.02] hover:-translate-y-1 group relative overflow-hidden border-2 border-white/60 h-full flex flex-col"
                >
                  {/* Gradient orb background */}
                  <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-40 group-hover:opacity-60 transition-opacity"></div>
                  
                  {/* Shimmer effect */}
                  <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-1000"></div>
                  
                  <div className="relative z-10 flex flex-col flex-1">
                    {/* Header */}
                    <div className="flex items-center justify-between mb-5">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border-2 border-[#87CEEB]/40 group-hover:border-[#87CEEB]/60 transition-all group-hover:scale-110 group-hover:rotate-6">
                          <MapPin className="h-5 w-5 text-[#87CEEB] group-hover:scale-110 transition-transform" />
                        </div>
                        <div>
                          <h3 className="font-black text-gray-900 text-lg group-hover:text-[#87CEEB] transition-colors">{stat.locationName}</h3>
                          <p className="text-xs text-gray-500 font-medium">Click to view details</p>
                        </div>
                      </div>
                      <div className="h-8 w-8 rounded-lg glass-card-subtle flex items-center justify-center border border-gray-200/50 group-hover:border-[#87CEEB]/50 group-hover:bg-[#87CEEB]/10 transition-all">
                        <Eye className="h-4 w-4 text-gray-400 group-hover:text-[#87CEEB] transition-colors" />
                      </div>
                    </div>
                    
                    {/* Metrics Grid - Expanded to show more data */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-2 sm:gap-3 flex-1">
                      {/* Members Metric */}
                      <div className="glass-card-subtle p-4 rounded-2xl text-center border-2 border-blue-200/40 hover:border-blue-300/60 transition-all group-hover:scale-105 relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-blue-400 to-blue-600 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                        <div className="relative z-10">
                          <p className="text-2xl font-black text-blue-600 mb-1 group-hover:scale-110 transition-transform inline-block">{stat.totalMembers}</p>
                          <p className="text-xs text-gray-600 font-bold uppercase tracking-wide mt-1">Members</p>
                          <p className="text-xs text-green-600 font-semibold mt-1">{stat.activeMembers} active</p>
                        </div>
                      </div>
                      
                      {/* Today Attendance Metric */}
                      <div className="glass-card-subtle p-4 rounded-2xl text-center border-2 border-green-200/40 hover:border-green-300/60 transition-all group-hover:scale-105 relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-green-400 to-green-600 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                        <div className="relative z-10">
                          <p className="text-2xl font-black text-green-600 mb-1 group-hover:scale-110 transition-transform inline-block">{stat.todayAttendance}</p>
                          <p className="text-xs text-gray-600 font-bold uppercase tracking-wide mt-1">Today</p>
                          <p className="text-xs text-gray-500 font-medium mt-1">Check-ins</p>
                        </div>
                      </div>
                      
                      {/* Revenue Metric */}
                      <div className="glass-card-subtle p-4 rounded-2xl text-center border-2 border-amber-200/40 hover:border-amber-300/60 transition-all group-hover:scale-105 relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-amber-400 to-amber-600 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                        <div className="relative z-10">
                          <p className="text-2xl font-black text-amber-600 mb-1 group-hover:scale-110 transition-transform inline-block">₹{(stat.monthlyRevenue / 1000).toFixed(0)}K</p>
                          <p className="text-xs text-gray-600 font-bold uppercase tracking-wide mt-1">Revenue</p>
                          <p className="text-xs text-gray-500 font-medium mt-1">Monthly</p>
                        </div>
                      </div>
                      
                      {/* Staff Metric */}
                      <div className="glass-card-subtle p-4 rounded-2xl text-center border-2 border-purple-200/40 hover:border-purple-300/60 transition-all group-hover:scale-105 relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-purple-400 to-purple-600 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                        <div className="relative z-10">
                          <p className="text-2xl font-black text-purple-600 mb-1 group-hover:scale-110 transition-transform inline-block">{stat.totalStaff}</p>
                          <p className="text-xs text-gray-600 font-bold uppercase tracking-wide mt-1">Staff</p>
                          <p className="text-xs text-gray-500 font-medium mt-1">Employees</p>
                        </div>
                      </div>
                      
                      {/* Enquiries Metric */}
                      <div className="glass-card-subtle p-4 rounded-2xl text-center border-2 border-red-200/40 hover:border-red-300/60 transition-all group-hover:scale-105 relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-red-400 to-red-600 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                        <div className="relative z-10">
                          <p className="text-2xl font-black text-red-600 mb-1 group-hover:scale-110 transition-transform inline-block">{stat.newEnquiries}</p>
                          <p className="text-xs text-gray-600 font-bold uppercase tracking-wide mt-1">Enquiries</p>
                          <p className="text-xs text-orange-600 font-semibold mt-1">{stat.pendingFollowups} pending</p>
                        </div>
                      </div>
                      
                      {/* Expiring Memberships Metric */}
                      <div className="glass-card-subtle p-4 rounded-2xl text-center border-2 border-orange-200/40 hover:border-orange-300/60 transition-all group-hover:scale-105 relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-orange-400 to-orange-600 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                        <div className="relative z-10">
                          <p className="text-2xl font-black text-orange-600 mb-1 group-hover:scale-110 transition-transform inline-block">{stat.expiringMemberships}</p>
                          <p className="text-xs text-gray-600 font-bold uppercase tracking-wide mt-1">Expiring</p>
                          <p className="text-xs text-gray-500 font-medium mt-1">30 days</p>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              ))}
              {locationStats.length === 0 && (
                <div className="col-span-2 glass-card-subtle rounded-2xl text-center py-12 px-6 border-2 border-dashed border-gray-200/50">
                  <div className="h-16 w-16 rounded-2xl glass-card-subtle flex items-center justify-center mx-auto mb-4 border border-gray-200/50">
                    <Building2 className="h-8 w-8 text-gray-400" />
                  </div>
                  <p className="text-gray-600 font-bold text-lg mb-2">No locations found</p>
                  <p className="text-gray-500 text-sm mb-4">Get started by adding your first location</p>
                  <button
                    onClick={() => router.push('/admin/locations')}
                    className="btn-glass-primary px-6 py-2 rounded-xl font-bold text-sm hover:scale-105 transition-transform"
                  >
                    + Add your first location
                  </button>
                </div>
              )}
            </div>
          ) : (
            <div className="grid grid-cols-2 md:grid-cols-3 gap-4">
              {quickActions.map((action) => {
                const IconComponent = action.icon
                return (
                  <button
                    key={action.id}
                    onClick={action.onClick}
                    className="action-card-premium flex flex-col items-center justify-center p-5 rounded-2xl font-bold transition-all group relative overflow-hidden"
                    style={{ 
                      background: `linear-gradient(135deg, ${action.color}15 0%, ${action.color}08 100%)`,
                      border: `2px solid ${action.color}30`
                    }}
                  >
                    <div 
                      className="h-12 w-12 rounded-xl flex items-center justify-center mb-3 transition-transform group-hover:scale-110"
                      style={{ 
                        background: `linear-gradient(135deg, ${action.color}30 0%, ${action.color}20 100%)`,
                        boxShadow: `0 4px 12px ${action.color}20`
                      }}
                    >
                      <IconComponent className="h-6 w-6" style={{ color: action.color }} />
                    </div>
                    <span className="text-sm text-gray-900 font-bold">{action.label}</span>
                  </button>
                )
              })}
            </div>
          )}
        </div>

        {/* Quick Actions / Recent Activity */}
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
          <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
            {selectedLocation === 'all' ? (
              <>
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <CreditCard className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Quick Actions
              </>
            ) : (
              <>
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <Clock className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Recent Activity
              </>
            )}
          </h2>
          
          {selectedLocation === 'all' ? (
            <div className="space-y-3">
              {quickActions.slice(0, 4).map((action) => {
                const IconComponent = action.icon
                return (
                  <button
                    key={action.id}
                    onClick={action.onClick}
                    className="action-card-premium w-full flex items-center gap-3 p-4 rounded-2xl transition-all group relative overflow-hidden"
                    style={{ 
                      background: `linear-gradient(135deg, rgba(255, 255, 255, 0.9) 0%, rgba(255, 255, 255, 0.7) 100%)`,
                      border: `2px solid rgba(255, 255, 255, 0.6)`
                    }}
                  >
                    <div 
                      className="h-12 w-12 rounded-xl flex items-center justify-center transition-transform group-hover:scale-110 group-hover:rotate-6"
                      style={{ 
                        background: `linear-gradient(135deg, ${action.color}30 0%, ${action.color}20 100%)`,
                        boxShadow: `0 4px 12px ${action.color}20`
                      }}
                    >
                      <IconComponent className="h-5 w-5" style={{ color: action.color }} />
                    </div>
                    <span className="font-bold text-sm text-gray-900 group-hover:text-[#87CEEB] transition-colors">{action.label}</span>
                  </button>
                )
              })}
            </div>
          ) : (
            <div className="space-y-3">
              {recentActivity.length > 0 ? (
                recentActivity.map((activity, index) => (
                  <ActivityItem key={index} text={activity.text} time={activity.time} />
                ))
              ) : (
                <p className="text-gray-500 text-sm text-center py-4">No recent activity</p>
              )}
            </div>
          )}
        </div>
      </div>

      {/* Alerts Section */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        <div className="glass-card-premium p-5 rounded-2xl relative overflow-hidden border-l-4 border-amber-500/60 hover:border-amber-500 transition-all">
          <div className="absolute top-0 right-0 w-20 h-20 gradient-orb-yellow opacity-40"></div>
          <div className="relative z-10 flex items-center gap-4">
            <div className="h-12 w-12 rounded-xl glass-card-subtle flex items-center justify-center border border-amber-200/50">
              <Clock className="h-6 w-6 text-amber-600" />
            </div>
            <div>
              <p className="text-2xl font-black text-gray-900">{selectedLocation === 'all' ? overallStats.expiringMemberships : (currentStats as LocationStats).expiringMemberships || 0}</p>
              <p className="text-sm text-gray-600 font-semibold">Expiring in 30 days</p>
            </div>
          </div>
        </div>

        <div className="glass-card-premium p-5 rounded-2xl relative overflow-hidden border-l-4 border-red-500/60 hover:border-red-500 transition-all">
          <div className="absolute top-0 right-0 w-20 h-20 gradient-orb-red opacity-40"></div>
          <div className="relative z-10 flex items-center gap-4">
            <div className="h-12 w-12 rounded-xl glass-card-subtle flex items-center justify-center border border-red-200/50">
              <AlertCircle className="h-6 w-6 text-red-600" />
            </div>
            <div>
              <p className="text-2xl font-black text-gray-900">{selectedLocation === 'all' ? overallStats.pendingFollowups : (currentStats as LocationStats).pendingFollowups || 0}</p>
              <p className="text-sm text-gray-600 font-semibold">Pending Follow-ups</p>
            </div>
          </div>
        </div>

        <div className="glass-card-premium p-5 rounded-2xl relative overflow-hidden border-l-4 border-green-500/60 hover:border-green-500 transition-all">
          <div className="absolute top-0 right-0 w-20 h-20 gradient-orb-green opacity-40"></div>
          <div className="relative z-10 flex items-center gap-4">
            <div className="h-12 w-12 rounded-xl glass-card-subtle flex items-center justify-center border border-green-200/50">
              <TrendingUp className="h-6 w-6 text-green-600" />
            </div>
            <div>
              <p className="text-2xl font-black text-gray-900">+12%</p>
              <p className="text-sm text-gray-600 font-semibold">Growth this month</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function PerformanceCard({ title, current, target, icon: Icon, color, isCurrency = false }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' }
  }
  const colors = colorMap[color] || colorMap.blue
  const percentage = target > 0 ? Math.min((current / target) * 100, 100) : 0
  const displayValue = isCurrency ? `₹${current.toLocaleString()}` : current
  const displayTarget = isCurrency ? `₹${target.toLocaleString()}` : target

  return (
    <div className="stat-card-premium group">
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between mb-4">
          <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{title}</p>
          <div className="stat-icon" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-6 w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number mb-2">{displayValue}</div>
        {target > 0 && (
          <>
            <div className="text-xs text-gray-600 font-semibold mb-2">Target: {displayTarget}</div>
            <div className="w-full bg-gray-200 rounded-full h-2">
              <div
                className={`h-2 rounded-full transition-all`}
                style={{
                  width: `${percentage}%`,
                  background: `linear-gradient(90deg, ${colors.iconColor} 0%, ${colors.iconColor}80 100%)`
                }}
              ></div>
            </div>
            <div className="text-xs text-gray-600 font-bold mt-1">{percentage.toFixed(1)}% of target</div>
          </>
        )}
      </div>
    </div>
  )
}

function ActivityItem({ text, time }: { text: string; time: string }) {
  return (
    <div className="glass-card-subtle flex items-start space-x-3 p-4 rounded-2xl border border-white/50 hover:border-[#87CEEB]/50 transition-all group cursor-pointer hover:shadow-lg">
      <div className="w-3 h-3 bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] rounded-full mt-1.5 flex-shrink-0 shadow-lg group-hover:scale-125 transition-transform"></div>
      <div className="flex-1 min-w-0">
        <p className="text-sm text-gray-900 font-bold group-hover:text-[#87CEEB] transition-colors">{text}</p>
        <p className="text-xs text-gray-500 font-medium mt-0.5">{time}</p>
      </div>
    </div>
  )
}
