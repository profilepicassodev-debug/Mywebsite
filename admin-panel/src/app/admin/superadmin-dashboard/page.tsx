"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { locationsApi, membersApi, usersApi, attendanceApi, frontDeskApi, dashboardApi } from "@/lib/services/api.service"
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
  Shield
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
  const [loading, setLoading] = useState(true)
  const isFetchingRef = useRef(false)
  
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

  // Get current location stats
  const currentStats = selectedLocation === 'all' 
    ? overallStats 
    : locationStats.find(s => s.locationId === selectedLocation) || overallStats

  const currentLocationName = selectedLocation === 'all' 
    ? 'All Locations' 
    : locations.find(l => l.id === selectedLocation)?.name || 'All Locations'

  const redirectingRef = useRef<string | null>(null)
  const hasCheckedRef = useRef(false)
  
  useEffect(() => {
    // Only run once when component mounts or when status changes from loading to authenticated
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    // If we've already checked, don't check again unless status changed
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    if (status === "unauthenticated") {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    // Only check role redirect once per user session
    if (status === "authenticated" && session?.user?.id && session?.user?.role) {
      const userId = session.user.id
      const userRole = session.user.role
      
      // If we've already processed redirect for this user session, skip
      if (redirectingRef.current === userId) {
        // User already redirected, just fetch data if superadmin
        if ((userRole === "super_admin" || userRole === "superadmin") && !isFetchingRef.current) {
          fetchData()
        }
        hasCheckedRef.current = true
        return
      }
      
      // Mark that we're processing redirect for this user
      redirectingRef.current = userId
      hasCheckedRef.current = true
      
      if (userRole !== "super_admin" && userRole !== "superadmin") {
        const currentPath = typeof window !== 'undefined' ? window.location.pathname : ''
        if (currentPath !== "/admin/dashboard") {
          window.location.replace("/admin/dashboard")
        }
        return
      }
      
      // If superadmin role, fetch data
      if ((userRole === "super_admin" || userRole === "superadmin") && !isFetchingRef.current) {
        fetchData()
      }
    }

    return () => {
      isFetchingRef.current = false
    }
  }, [status]) // Only depend on status, not session properties

  const fetchData = async () => {
    if (isFetchingRef.current) return
    
    try {
      isFetchingRef.current = true
      setLoading(true)
      
      // Fetch all locations
      const locationsResponse = await locationsApi.getAll()
      const locationsData = Array.isArray(locationsResponse?.data) 
        ? locationsResponse.data 
        : (Array.isArray(locationsResponse) ? locationsResponse : [])
      
      setLocations(locationsData)

      // Fetch all data
      const [membersRes, dashboardStatsRes, usersRes, enquiriesRes] = await Promise.allSettled([
        membersApi.getAll(),
        dashboardApi.getStats(), // Use eSSL-based dashboard stats
        usersApi.getAll(),
        frontDeskApi.getEnquiries()
      ])

      const allMembers = membersRes.status === 'fulfilled'
        ? (Array.isArray(membersRes.value?.data) ? membersRes.value.data : (Array.isArray(membersRes.value) ? membersRes.value : []))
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

      // Calculate stats for each location
      const stats: LocationStats[] = locationsData.map((location: any) => {
        const locationMembers = allMembers.filter((m: any) => m.location_id === location.id)
        // For location-specific attendance, we'll use the overall stats for now
        // In production, you'd want to filter by location in the backend
        const locationUsers = allUsers.filter((u: any) => u.location_id === location.id)
        const locationEnquiries = allEnquiries.filter((e: any) => e.location_id === location.id)

        return {
          locationId: location.id,
          locationName: location.name,
          totalMembers: locationMembers.length,
          activeMembers: locationMembers.filter((m: any) => m.status === "active").length,
          todayAttendance: Math.floor((dashboardStats.today_member_checkins || 0) / locationsData.length), // Approximate per location
          monthlyRevenue: locationMembers.reduce((sum: number, m: any) => 
            sum + (m.monthlyPayment || m.monthly_payment || 0), 0),
          totalStaff: locationUsers.filter((u: any) => u.role !== "member").length,
          newEnquiries: locationEnquiries.filter((e: any) => e.status === "new").length,
          pendingFollowups: locationEnquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
          expiringMemberships: locationMembers.filter((m: any) => {
            const expiry = new Date(m.membership_expiry || m.membershipExpiry)
            const now = new Date()
            const thirtyDaysFromNow = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000)
            return expiry <= thirtyDaysFromNow && expiry >= now
          }).length,
        }
      })

      setLocationStats(stats)

      // Calculate overall stats
      setOverallStats({
        totalLocations: locationsData.length,
        totalMembers: stats.reduce((sum, s) => sum + s.totalMembers, 0),
        totalActiveMembers: stats.reduce((sum, s) => sum + s.activeMembers, 0),
        totalTodayAttendance: dashboardStats.today_member_checkins || 0, // From eSSL
        totalMonthlyRevenue: stats.reduce((sum, s) => sum + s.monthlyRevenue, 0),
        totalStaff: stats.reduce((sum, s) => sum + s.totalStaff, 0),
        newEnquiries: stats.reduce((sum, s) => sum + s.newEnquiries, 0),
        pendingFollowups: dashboardStats.pending_followups || stats.reduce((sum, s) => sum + s.pendingFollowups, 0),
        expiringMemberships: stats.reduce((sum, s) => sum + s.expiringMemberships, 0),
      })
    } catch (error: any) {
      console.error("Error fetching data:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard data")
    } finally {
      setLoading(false)
      isFetchingRef.current = false
    }
  }

  const quickActions = [
    {
      id: 'new-member',
      label: 'New Member',
      icon: UserPlus,
      onClick: () => router.push('/admin/members/new'),
      color: '#3B82F6',
      bgColor: 'from-blue-600 to-blue-700'
    },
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header with Location Selector */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
              <Shield className="h-5 w-5 text-white" />
            </div>
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">
              Super Admin Dashboard
            </h1>
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Welcome back, {session?.user?.name?.split(' ')[0] || 'Super Admin'}! Here's your organization overview.
          </p>
        </div>
        
        {/* Location Selector */}
        <div className="relative">
          <button
            onClick={() => setShowLocationDropdown(!showLocationDropdown)}
            className="flex items-center gap-3 px-5 py-3 bg-white rounded-xl border-2 border-gray-200 hover:border-[#87CEEB] transition-all shadow-sm min-w-[220px]"
          >
            <div className="h-8 w-8 rounded-lg bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 flex items-center justify-center">
              {selectedLocation === 'all' ? (
                <Globe className="h-4 w-4 text-[#5FB8E8]" />
              ) : (
                <MapPin className="h-4 w-4 text-[#5FB8E8]" />
              )}
            </div>
            <div className="flex-1 text-left">
              <p className="text-xs text-gray-500 font-medium">Viewing</p>
              <p className="text-sm font-bold text-gray-900 truncate">{currentLocationName}</p>
            </div>
            <ChevronDown className={`h-4 w-4 text-gray-400 transition-transform ${showLocationDropdown ? 'rotate-180' : ''}`} />
          </button>
          
          {showLocationDropdown && (
            <div className="absolute right-0 mt-2 w-full bg-white rounded-xl border-2 border-gray-100 shadow-xl z-50 overflow-hidden">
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

      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 xl:grid-cols-6 gap-4">
        {selectedLocation === 'all' && (
          <div className="stat-card-premium group">
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Locations</p>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                  <Building2 className="h-6 w-6 text-[#8B5CF6]" />
                </div>
              </div>
              <div className="stat-number mb-1">{overallStats.totalLocations}</div>
              <p className="text-xs text-gray-500 font-medium">Active branches</p>
            </div>
          </div>
        )}

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-1">{selectedLocation === 'all' ? overallStats.totalMembers : (currentStats as LocationStats).totalMembers}</div>
            <div className="flex items-center text-xs gap-1">
              <span className="text-green-600 font-bold">{selectedLocation === 'all' ? overallStats.totalActiveMembers : (currentStats as LocationStats).activeMembers}</span>
              <span className="text-gray-500">active</span>
            </div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Attendance (eSSL)</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <Activity className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-1">{selectedLocation === 'all' ? overallStats.totalTodayAttendance : (currentStats as LocationStats).todayAttendance}</div>
            <p className="text-xs text-gray-500 font-medium">Check-ins today</p>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Monthly Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <DollarSign className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-1">₹{(selectedLocation === 'all' ? overallStats.totalMonthlyRevenue : (currentStats as LocationStats).monthlyRevenue).toLocaleString()}</div>
            <div className="flex items-center text-xs gap-1">
              <TrendingUp className="h-3 w-3 text-green-600" />
              <span className="text-green-600 font-bold">+8.2%</span>
              <span className="text-gray-500">from last month</span>
            </div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New Enquiries</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <AlertCircle className="h-6 w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number mb-1">{selectedLocation === 'all' ? overallStats.newEnquiries : (currentStats as LocationStats).newEnquiries}</div>
            <p className="text-xs text-gray-500 font-medium">Pending follow-up</p>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Staff</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <UserCheck className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-1">{selectedLocation === 'all' ? overallStats.totalStaff : (currentStats as LocationStats).totalStaff}</div>
            <p className="text-xs text-gray-500 font-medium">Active employees</p>
          </div>
        </div>
      </div>

      {/* Main Content Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Location Performance / Quick Actions */}
        <div className="lg:col-span-2 glass-card-premium p-6">
          <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-2">
            <Building2 className="h-5 w-5 text-[#87CEEB]" />
            {selectedLocation === 'all' ? 'Location Performance' : 'Quick Actions'}
          </h2>
          
          {selectedLocation === 'all' ? (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {locationStats.map((stat) => (
                <div
                  key={stat.locationId}
                  onClick={() => setSelectedLocation(stat.locationId)}
                  className="p-4 bg-white/50 rounded-xl border-2 border-gray-100 hover:border-[#87CEEB] cursor-pointer transition-all hover:shadow-lg group"
                >
                  <div className="flex items-center justify-between mb-3">
                    <div className="flex items-center gap-2">
                      <MapPin className="h-4 w-4 text-[#87CEEB]" />
                      <h3 className="font-bold text-gray-900">{stat.locationName}</h3>
                    </div>
                    <Eye className="h-4 w-4 text-gray-400 group-hover:text-[#87CEEB] transition-colors" />
                  </div>
                  <div className="grid grid-cols-3 gap-2 text-center">
                    <div className="p-2 bg-blue-50 rounded-lg">
                      <p className="text-lg font-black text-blue-600">{stat.totalMembers}</p>
                      <p className="text-xs text-gray-500">Members</p>
                    </div>
                    <div className="p-2 bg-green-50 rounded-lg">
                      <p className="text-lg font-black text-green-600">{stat.todayAttendance}</p>
                      <p className="text-xs text-gray-500">Today</p>
                    </div>
                    <div className="p-2 bg-amber-50 rounded-lg">
                      <p className="text-lg font-black text-amber-600">₹{(stat.monthlyRevenue / 1000).toFixed(0)}K</p>
                      <p className="text-xs text-gray-500">Revenue</p>
                    </div>
                  </div>
                </div>
              ))}
              {locationStats.length === 0 && (
                <div className="col-span-2 text-center py-8">
                  <Building2 className="h-12 w-12 text-gray-300 mx-auto mb-3" />
                  <p className="text-gray-500 font-medium">No locations found</p>
                  <button
                    onClick={() => router.push('/admin/locations')}
                    className="mt-3 text-[#87CEEB] font-bold text-sm hover:underline"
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
                    className={`flex flex-col items-center justify-center p-4 bg-gradient-to-r ${action.bgColor} text-white rounded-xl font-bold shadow-lg hover:shadow-xl transition-all hover:scale-[1.02]`}
                  >
                    <IconComponent className="h-6 w-6 mb-2" />
                    <span className="text-sm">{action.label}</span>
                  </button>
                )
              })}
            </div>
          )}
        </div>

        {/* Quick Actions / Recent Activity */}
        <div className="glass-card-premium p-6">
          <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-2">
            {selectedLocation === 'all' ? (
              <>
                <CreditCard className="h-5 w-5 text-[#87CEEB]" />
                Quick Actions
              </>
            ) : (
              <>
                <Clock className="h-5 w-5 text-[#87CEEB]" />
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
                    className="w-full flex items-center gap-3 p-3 bg-white/50 rounded-xl border-2 border-gray-100 hover:border-[#87CEEB] transition-all hover:shadow-md group"
                  >
                    <div 
                      className="h-10 w-10 rounded-lg flex items-center justify-center"
                      style={{ background: `linear-gradient(135deg, ${action.color}30 0%, ${action.color}20 100%)` }}
                    >
                      <IconComponent className="h-5 w-5" style={{ color: action.color }} />
                    </div>
                    <span className="font-bold text-sm text-gray-900">{action.label}</span>
                  </button>
                )
              })}
            </div>
          ) : (
            <div className="space-y-3">
              <ActivityItem text="New member registered" time="5 min ago" />
              <ActivityItem text="Payment received: ₹5,000" time="15 min ago" />
              <ActivityItem text="Staff check-in: Trainer" time="1 hour ago" />
              <ActivityItem text="Enquiry converted" time="2 hours ago" />
              <ActivityItem text="Equipment maintenance" time="3 hours ago" />
            </div>
          )}
        </div>
      </div>

      {/* Alerts Section */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        <div className="glass-card-premium p-5 border-l-4 border-amber-500">
          <div className="flex items-center gap-3">
            <div className="h-10 w-10 rounded-lg bg-amber-100 flex items-center justify-center">
              <Clock className="h-5 w-5 text-amber-600" />
            </div>
            <div>
              <p className="text-2xl font-black text-gray-900">{selectedLocation === 'all' ? overallStats.expiringMemberships : (currentStats as LocationStats).expiringMemberships || 0}</p>
              <p className="text-sm text-gray-600 font-semibold">Expiring in 30 days</p>
            </div>
          </div>
        </div>

        <div className="glass-card-premium p-5 border-l-4 border-red-500">
          <div className="flex items-center gap-3">
            <div className="h-10 w-10 rounded-lg bg-red-100 flex items-center justify-center">
              <AlertCircle className="h-5 w-5 text-red-600" />
            </div>
            <div>
              <p className="text-2xl font-black text-gray-900">{selectedLocation === 'all' ? overallStats.pendingFollowups : (currentStats as LocationStats).pendingFollowups || 0}</p>
              <p className="text-sm text-gray-600 font-semibold">Pending Follow-ups</p>
            </div>
          </div>
        </div>

        <div className="glass-card-premium p-5 border-l-4 border-green-500">
          <div className="flex items-center gap-3">
            <div className="h-10 w-10 rounded-lg bg-green-100 flex items-center justify-center">
              <TrendingUp className="h-5 w-5 text-green-600" />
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

function ActivityItem({ text, time }: { text: string; time: string }) {
  return (
    <div className="flex items-start space-x-3 p-3 rounded-xl bg-white/30 backdrop-blur-sm border border-white/50 hover:border-[#87CEEB]/50 transition-all group">
      <div className="w-2 h-2 bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] rounded-full mt-2 flex-shrink-0 shadow-lg group-hover:scale-125 transition-transform"></div>
      <div className="flex-1 min-w-0">
        <p className="text-sm text-gray-900 font-bold">{text}</p>
        <p className="text-xs text-gray-500 font-medium mt-0.5">{time}</p>
      </div>
    </div>
  )
}
