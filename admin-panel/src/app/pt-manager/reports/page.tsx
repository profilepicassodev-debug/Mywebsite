"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { FileText, Download, Calendar, TrendingUp, MapPin } from "lucide-react"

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
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">PT Manager Reports</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View and analyze PT session reports and statistics
        </p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6">
        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Sessions</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Calendar className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.totalSessions}</div>
          </div>
        </div>
        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Completed</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <FileText className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.completedSessions}</div>
          </div>
        </div>
        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <TrendingUp className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3">₹{stats.totalRevenue.toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Trials</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <TrendingUp className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.activeTrials}</div>
          </div>
        </div>
      </div>

      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Available Reports</h2>
        <div className="space-y-4">
          {reports.length === 0 ? (
            <div className="text-center py-12">
              <FileText className="mx-auto h-12 w-12 text-gray-400 mb-4" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No reports available</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">No reports found</p>
            </div>
          ) : (
            reports.map((report) => (
              <div key={report.id || report._id} className="glass-card-subtle p-4 flex items-center justify-between hover:bg-white/30 transition-all">
                <div>
                  <p className="font-black text-gray-900">{report.title || report.name || 'Report'}</p>
                  {report.description && (
                    <p className="text-sm text-gray-600 font-semibold mt-1">{report.description}</p>
                  )}
                  {report.createdAt && (
                    <p className="text-xs text-gray-500 font-semibold mt-1">
                      {new Date(report.createdAt).toLocaleDateString()}
                    </p>
                  )}
                </div>
                <button className="btn-glass-primary font-bold text-sm flex items-center px-4 py-2">
                  <Download className="h-4 w-4 mr-2" />
                  Download
                </button>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  )
}


