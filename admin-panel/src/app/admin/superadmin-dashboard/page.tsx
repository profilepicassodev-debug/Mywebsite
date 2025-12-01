"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { locationsApi, membersApi, usersApi, attendanceApi } from "@/lib/services/api.service"
import { 
  Users, 
  MapPin, 
  DollarSign, 
  Activity,
  TrendingUp,
  Building2,
  UserCheck
} from "lucide-react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"

interface LocationStats {
  locationId: string;
  locationName: string;
  totalMembers: number;
  activeMembers: number;
  todayAttendance: number;
  monthlyRevenue: number;
  totalStaff: number;
}

export default function SuperAdminDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [locations, setLocations] = useState<any[]>([])
  const [locationStats, setLocationStats] = useState<LocationStats[]>([])
  const [overallStats, setOverallStats] = useState({
    totalLocations: 0,
    totalMembers: 0,
    totalActiveMembers: 0,
    totalTodayAttendance: 0,
    totalMonthlyRevenue: 0,
    totalStaff: 0,
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    
    if (session?.user?.role !== "super_admin") {
      router.push("/admin/dashboard")
      return
    }
    
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      
      // Fetch all locations
      const locationsResponse = await locationsApi.getAll()
      const locationsData = Array.isArray(locationsResponse?.data) 
        ? locationsResponse.data 
        : (Array.isArray(locationsResponse) ? locationsResponse : [])
      
      setLocations(locationsData)
      setOverallStats(prev => ({ ...prev, totalLocations: locationsData.length }))

      // Fetch stats for each location
      const statsPromises = locationsData.map(async (location: any) => {
        try {
          // Note: In a real implementation, you'd have location-specific endpoints
          // For now, we'll fetch all data and filter by location_id
          const [membersRes, attendanceRes, usersRes] = await Promise.allSettled([
            membersApi.getAll(),
            attendanceApi.getAll({ date: new Date().toISOString().split('T')[0] }),
            usersApi.getAll()
          ])

          const allMembers = membersRes.status === 'fulfilled'
            ? (Array.isArray(membersRes.value?.data) ? membersRes.value.data : (Array.isArray(membersRes.value) ? membersRes.value : []))
            : []
          const allAttendance = attendanceRes.status === 'fulfilled'
            ? (Array.isArray(attendanceRes.value?.data) ? attendanceRes.value.data : (Array.isArray(attendanceRes.value) ? attendanceRes.value : []))
            : []
          const allUsers = usersRes.status === 'fulfilled'
            ? (Array.isArray(usersRes.value?.data) ? usersRes.value.data : (Array.isArray(usersRes.value) ? usersRes.value : []))
            : []

          // Filter by location
          const locationMembers = allMembers.filter((m: any) => m.location_id === location.id)
          const locationAttendance = allAttendance.filter((a: any) => a.location_id === location.id)
          const locationUsers = allUsers.filter((u: any) => u.location_id === location.id)

          return {
            locationId: location.id,
            locationName: location.name,
            totalMembers: locationMembers.length,
            activeMembers: locationMembers.filter((m: any) => m.status === "active").length,
            todayAttendance: locationAttendance.length,
            monthlyRevenue: locationMembers.reduce((sum: number, m: any) => 
              sum + (m.monthlyPayment || m.monthly_payment || 0), 0),
            totalStaff: locationUsers.filter((u: any) => u.role !== "member").length,
          }
        } catch (error) {
          console.error(`Error fetching stats for location ${location.id}:`, error)
          return {
            locationId: location.id,
            locationName: location.name,
            totalMembers: 0,
            activeMembers: 0,
            todayAttendance: 0,
            monthlyRevenue: 0,
            totalStaff: 0,
          }
        }
      })

      const stats = await Promise.all(statsPromises)
      setLocationStats(stats)

      // Calculate overall stats
      setOverallStats({
        totalLocations: locationsData.length,
        totalMembers: stats.reduce((sum, s) => sum + s.totalMembers, 0),
        totalActiveMembers: stats.reduce((sum, s) => sum + s.activeMembers, 0),
        totalTodayAttendance: stats.reduce((sum, s) => sum + s.todayAttendance, 0),
        totalMonthlyRevenue: stats.reduce((sum, s) => sum + s.monthlyRevenue, 0),
        totalStaff: stats.reduce((sum, s) => sum + s.totalStaff, 0),
      })
    } catch (error: any) {
      console.error("Error fetching data:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard data")
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return (
      <div className="p-6">
        <div className="text-center">Loading...</div>
      </div>
    )
  }

  return (
    <div className="space-y-6 p-6">
      <div>
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold tracking-tight">Super Admin Dashboard</h1>
            <p className="text-muted-foreground">
              Overview of all gym locations and organization-wide statistics
            </p>
          </div>
          <div className="flex items-center gap-2">
            <MapPin className="h-5 w-5 text-muted-foreground" />
            <span className="text-sm text-muted-foreground">All Locations</span>
          </div>
        </div>
      </div>

      {/* Overall Statistics */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-6">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Locations</CardTitle>
            <Building2 className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{overallStats.totalLocations}</div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Members</CardTitle>
            <Users className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{overallStats.totalMembers}</div>
            <p className="text-xs text-muted-foreground">
              {overallStats.totalActiveMembers} active
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Today's Attendance</CardTitle>
            <Activity className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{overallStats.totalTodayAttendance}</div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Monthly Revenue</CardTitle>
            <DollarSign className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              ₹{overallStats.totalMonthlyRevenue.toLocaleString()}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Staff</CardTitle>
            <UserCheck className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{overallStats.totalStaff}</div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Avg per Location</CardTitle>
            <TrendingUp className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {overallStats.totalLocations > 0 
                ? Math.round(overallStats.totalMembers / overallStats.totalLocations)
                : 0}
            </div>
            <p className="text-xs text-muted-foreground">members</p>
          </CardContent>
        </Card>
      </div>

      {/* Location-wise Statistics */}
      <div>
        <h2 className="text-2xl font-semibold mb-4">Location-wise Statistics</h2>
        <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
          {locationStats.map((stat) => (
            <Card key={stat.locationId} className="hover:shadow-lg transition-shadow">
              <CardHeader>
                <CardTitle className="flex items-center gap-2">
                  <MapPin className="h-5 w-5" />
                  {stat.locationName}
                </CardTitle>
              </CardHeader>
              <CardContent>
                <div className="space-y-2">
                  <div className="flex justify-between">
                    <span className="text-sm text-muted-foreground">Total Members:</span>
                    <span className="font-semibold">{stat.totalMembers}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-sm text-muted-foreground">Active Members:</span>
                    <span className="font-semibold text-green-600">{stat.activeMembers}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-sm text-muted-foreground">Today's Attendance:</span>
                    <span className="font-semibold">{stat.todayAttendance}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-sm text-muted-foreground">Monthly Revenue:</span>
                    <span className="font-semibold text-green-600">
                      ₹{stat.monthlyRevenue.toLocaleString()}
                    </span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-sm text-muted-foreground">Staff:</span>
                    <span className="font-semibold">{stat.totalStaff}</span>
                  </div>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>

      {/* Quick Actions */}
      <div>
        <h2 className="text-2xl font-semibold mb-4">Quick Actions</h2>
        <div className="grid gap-4 md:grid-cols-3">
          <Card 
            className="hover:bg-accent/50 transition-colors cursor-pointer"
            onClick={() => router.push('/admin/locations')}
          >
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Building2 className="h-5 w-5" />
                Manage Locations
              </CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-sm text-muted-foreground">
                Create, edit, or delete gym locations
              </p>
            </CardContent>
          </Card>

          <Card 
            className="hover:bg-accent/50 transition-colors cursor-pointer"
            onClick={() => router.push('/admin/users')}
          >
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Users className="h-5 w-5" />
                Manage Users
              </CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-sm text-muted-foreground">
                Assign users to locations and manage roles
              </p>
            </CardContent>
          </Card>

          <Card 
            className="hover:bg-accent/50 transition-colors cursor-pointer"
            onClick={() => router.push('/admin/reports')}
          >
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <TrendingUp className="h-5 w-5" />
                View Reports
              </CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-sm text-muted-foreground">
                View organization-wide analytics and reports
              </p>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}

