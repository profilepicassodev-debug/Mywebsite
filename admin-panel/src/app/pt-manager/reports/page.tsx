"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { FileText, Download, Calendar, TrendingUp, MapPin } from "lucide-react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"

export default function PTManagerReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [reports, setReports] = useState<any[]>([])
  const [stats, setStats] = useState({
    totalSessions: 0,
    completedSessions: 0,
    totalRevenue: 0,
    activeTrials: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchData = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [sessionsResponse, trialsResponse, reportsResponse] = await Promise.all([
        ptManagerApi.getSessions(locationParams),
        ptManagerApi.getTrials(locationParams),
        ptManagerApi.getReports(locationParams)
      ])
      
      let sessions = Array.isArray(sessionsResponse?.data) ? sessionsResponse.data : (Array.isArray(sessionsResponse) ? sessionsResponse : [])
      let trials = Array.isArray(trialsResponse?.data) ? trialsResponse.data : (Array.isArray(trialsResponse) ? trialsResponse : [])
      let reports = Array.isArray(reportsResponse?.data) ? reportsResponse.data : (Array.isArray(reportsResponse) ? reportsResponse : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        sessions = sessions.filter((s: any) => s.location_id === userLocationId)
        trials = trials.filter((t: any) => t.location_id === userLocationId)
        reports = reports.filter((r: any) => r.location_id === userLocationId)
      }
      
      setStats({
        totalSessions: sessions.length,
        completedSessions: sessions.filter((s: any) => s.status === "completed").length,
        totalRevenue: sessions.reduce((sum: number, s: any) => sum + (s.amount || 0), 0),
        activeTrials: trials.filter((t: any) => t.status === "active").length
      })
      
      setReports(reports)
    } catch (error: any) {
      console.error("Error fetching data:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
      setReports([])
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return <div className="p-6">Loading...</div>
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">PT Manager Reports</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-bold">
              <MapPin size={14} className="text-gray-600" />
              <span className="text-gray-900">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          View and analyze PT session reports and statistics
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Sessions</CardTitle>
            <Calendar className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">{stats.totalSessions}</div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Completed</CardTitle>
            <FileText className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">{stats.completedSessions}</div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Revenue</CardTitle>
            <TrendingUp className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">₹{stats.totalRevenue.toLocaleString()}</div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Active Trials</CardTitle>
            <TrendingUp className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">{stats.activeTrials}</div>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Available Reports</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="space-y-4 relative">
            {reports.length === 0 ? (
              <div className="text-center py-8 text-muted-foreground">
                No reports available
              </div>
            ) : (
              reports.map((report) => (
                <div key={report.id} className="flex items-center justify-between p-4 border rounded-lg">
                  <div>
                    <p className="font-medium">{report.title}</p>
                    <p className="text-sm text-muted-foreground">{report.description}</p>
                    <p className="text-xs text-muted-foreground mt-1">
                      {new Date(report.createdAt).toLocaleDateString()}
                    </p>
                  </div>
                  <Button variant="outline" size="sm">
                    <Download className="h-4 w-4 mr-2" />
                    Download
                  </Button>
                </div>
              ))
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}


