"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { backOfficeApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { FileText, Download, Calendar } from "lucide-react"

export default function BackOfficeReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [reports, setReports] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchReports()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await backOfficeApi.getReports(locationParams)
      let reportsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        reportsData = reportsData.filter((r: any) => r.location_id === userLocationId)
      }
      
      setReports(reportsData)
    } catch (error: any) {
      console.error("Error fetching reports:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view reports.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch reports")
      }
      setReports([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Back Office Reports</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          View and download back office reports
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        {loading ? (
          <div className="col-span-full flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
          </div>
        ) : reports.length === 0 ? (
          <div className="col-span-full glass-card-premium p-12">
            <div className="flex flex-col items-center justify-center">
              <FileText className="h-12 w-12 text-gray-400 mb-4" />
              <h3 className="text-lg font-black text-gray-900 mb-2">No reports available</h3>
              <p className="text-sm font-semibold text-gray-600">No back office reports found</p>
            </div>
          </div>
        ) : (
          reports.map((report) => (
            <div key={report.id || report._id} className="glass-card-premium p-6 hover:bg-white/30 transition-all">
              <div className="flex items-center gap-3 mb-4">
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #6366F130 0%, #6366F120 100%)', border: '1px solid #6366F130' }}>
                  <FileText className="h-6 w-6 text-[#6366F1]" />
                </div>
                <h3 className="text-lg font-black text-gray-900">{report.title || report.name || 'Report'}</h3>
              </div>
              <div className="space-y-3">
                <div className="flex items-center gap-2 text-sm text-gray-600 font-semibold">
                  <Calendar className="h-4 w-4" />
                  <span>{report.createdAt ? new Date(report.createdAt).toLocaleDateString() : report.created_at ? new Date(report.created_at).toLocaleDateString() : 'N/A'}</span>
                </div>
                {report.description && (
                  <p className="text-sm text-gray-600 font-semibold">{report.description}</p>
                )}
                <button className="btn-glass-primary w-full font-bold flex items-center justify-center mt-4">
                  <Download className="h-4 w-4 mr-2" />
                  Download
                </button>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  )
}

