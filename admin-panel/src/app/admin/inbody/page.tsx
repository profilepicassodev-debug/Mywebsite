"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { inbodyApi } from "@/lib/services/api.service"
import { Activity, Download, Share2, User, Calendar, TrendingUp, FileText, UserPlus } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function InBodyPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [measurements, setMeasurements] = useState<any[]>([])
  const [stats, setStats] = useState({
    todayMeasurements: 0,
    totalMeasurements: 0,
    totalMembersWithMeasurements: 0
  })
  const [loading, setLoading] = useState(true)
  const [selectedMember, setSelectedMember] = useState<string | null>(null)

  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      setTimeout(() => {
        fetchData()
        fetchStats()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, selectedMember])

  const fetchData = async () => {
    try {
      setLoading(true)
      const params: any = { limit: 200 } // Increased limit for super admin to see all measurements
      if (selectedMember) {
        params.member_id = selectedMember
      }
      const response = await inbodyApi.getMeasurements(params).catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [INBODY] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      const data = response?.data || response || []
      setMeasurements(Array.isArray(data) ? data : [])
    } catch (error: any) {
      console.error("Error fetching InBody measurements:", error)
      // Handle 403 Forbidden specifically
      if (error?.response?.status === 403) {
        toast.error("Access denied. Please check your permissions or contact an administrator.")
      } else if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || error?.response?.data?.detail || "Failed to fetch InBody measurements")
      }
      setMeasurements([])
    } finally {
      setLoading(false)
    }
  }

  const fetchStats = async () => {
    try {
      const response = await inbodyApi.getStats()
      const data = response?.data || response || {}
      setStats({
        todayMeasurements: data.today_measurements || 0,
        totalMeasurements: data.total_measurements || 0,
        totalMembersWithMeasurements: data.total_members_with_measurements || 0
      })
    } catch (error: any) {
      console.error("Error fetching InBody stats:", error)
      // Handle 403 Forbidden specifically
      if (error?.response?.status === 403) {
        console.warn("Access denied to InBody stats - this may be a permissions issue")
        // Don't show error toast for stats as it's not critical
      }
      // Set default stats on error
      setStats({
        todayMeasurements: 0,
        totalMeasurements: 0,
        totalMembersWithMeasurements: 0
      })
    }
  }

  const handleDownload = async (measurementId: string) => {
    try {
      const measurement = measurements.find((m: any) => m.id === measurementId)
      if (measurement?.inbody_reports && measurement.inbody_reports.length > 0) {
        const report = measurement.inbody_reports[0]
        if (report.file_url) {
          window.open(report.file_url, '_blank')
          toast.success("Opening report...")
        } else {
          toast.info("Report URL not available")
        }
      } else {
        toast.info("Report not yet generated for this measurement")
      }
    } catch (error: any) {
      toast.error("Failed to download report")
    }
  }

  const handleShare = async (measurementId: string) => {
    try {
      await inbodyApi.shareReport(measurementId, { share_with_member: true })
      toast.success("Report shared with member")
      fetchData()
    } catch (error: any) {
      toast.error("Failed to share report")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">InBody BC Measurements</h1>
          <p className="text-base text-gray-600 font-semibold">Body composition data from InBody devices</p>
        </div>
        <button
          onClick={() => router.push("/admin/inbody/user-mapping")}
          className="px-4 py-2 bg-white/50 rounded-xl border-2 border-gray-200 hover:border-[#87CEEB] text-gray-900 font-bold text-sm transition-all flex items-center gap-2"
        >
          <User className="h-4 w-4" />
          Manage User Mappings
        </button>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Measurements</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Activity className="h-6 w-6" style={{ color: '#3B82F6' }} />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.todayMeasurements}</div>
          </div>
        </div>

        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Measurements</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <FileText className="h-6 w-6" style={{ color: '#10B981' }} />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.totalMeasurements}</div>
          </div>
        </div>

        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Members with Data</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <User className="h-6 w-6" style={{ color: '#8B5CF6' }} />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.totalMembersWithMeasurements}</div>
          </div>
        </div>
      </div>

      {/* Measurements List */}
      <div className="glass-card-premium p-6">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-xl font-black text-gray-900">Recent Measurements</h2>
          <button
            onClick={fetchData}
            className="px-4 py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all"
          >
            Refresh
          </button>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-[#87CEEB]"></div>
            <p className="mt-4 text-gray-600 font-semibold">Loading measurements...</p>
          </div>
        ) : measurements.length === 0 ? (
          <div className="text-center py-12">
            <Activity className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 font-semibold">No InBody measurements found</p>
          </div>
        ) : (
          <div className="space-y-3">
            {measurements.map((measurement: any) => (
              <div key={measurement.id} className="glass-card-subtle p-4">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-4 flex-1">
                    <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
                      <User className="h-6 w-6 text-white" />
                    </div>
                    <div className="flex-1 min-w-0">
                      <h3 className="font-black text-gray-900 truncate">
                        {measurement.members?.first_name} {measurement.members?.last_name}
                      </h3>
                      <div className="flex items-center gap-4 mt-1 text-sm text-gray-600 font-semibold flex-wrap">
                        <span className="flex items-center gap-1">
                          <Calendar className="h-4 w-4" />
                          {format(new Date(measurement.measurement_date), 'MMM dd, yyyy HH:mm')}
                        </span>
                        {measurement.weight && (
                          <span>Weight: {measurement.weight} kg</span>
                        )}
                        {measurement.body_fat_percentage && (
                          <span>Body Fat: {measurement.body_fat_percentage}%</span>
                        )}
                        {measurement.bmi && (
                          <span>BMI: {measurement.bmi}</span>
                        )}
                        {measurement.members?.location_id && (
                          <span className="text-xs bg-gray-200/50 px-2 py-1 rounded-full font-medium">Location ID: {measurement.members.location_id}</span>
                        )}
                      </div>
                    </div>
                  </div>
                  <div className="flex items-center gap-3">
                    <Link
                      href={`/admin/inbody/${measurement.id}`}
                      className="px-3 py-2 bg-white/50 rounded-lg border border-gray-200 hover:bg-white transition-all text-sm font-bold text-gray-900"
                    >
                      View Details
                    </Link>
                    {measurement.inbody_reports && measurement.inbody_reports.length > 0 && (
                      <>
                        <button
                          onClick={() => handleDownload(measurement.id)}
                          className="p-2 bg-blue-50 rounded-lg border border-blue-200 hover:bg-blue-100 transition-all"
                          title="Download Report"
                        >
                          <Download className="h-4 w-4 text-blue-600" />
                        </button>
                        <button
                          onClick={() => handleShare(measurement.inbody_reports[0].id)}
                          className="p-2 bg-green-50 rounded-lg border border-green-200 hover:bg-green-100 transition-all"
                          title="Share with Member"
                        >
                          <Share2 className="h-4 w-4 text-green-600" />
                        </button>
                      </>
                    )}
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}
