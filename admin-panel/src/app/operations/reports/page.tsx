"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { reportsApi } from "@/lib/services/api.service"
import { FileText, Download, Calendar } from "lucide-react"

export default function OperationsReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState<any[]>([] as any[])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchReports()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await reportsApi.getOperations(locationParams)
      let reportsData: any[] = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        reportsData = reportsData.filter((r: any) => r.location_id === userLocationId) as any[]
      }
      
      setReports(reportsData as any[])
    } catch (error: any) {
      console.error("Error fetching reports:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
      setReports([])
    } finally {
      setLoading(false)
    }
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Operations Reports</h1>
          {userLocationName && (
            <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View and download operational reports
        </p>
      </div>

      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : reports.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <FileText className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No reports available</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          {reports.map((report) => (
            <div key={report.id} className="glass-card-premium p-6 hover:bg-white/30 transition-colors">
              <div className="flex items-center space-x-3 mb-4">
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                  <FileText className="h-6 w-6 text-[#3B82F6]" />
                </div>
                <h3 className="text-lg font-black text-gray-900">{report.title || 'Untitled Report'}</h3>
              </div>
              <div className="space-y-3">
                <div className="flex items-center space-x-2 text-sm text-gray-600 font-semibold">
                  <Calendar className="h-4 w-4" />
                  <span>{report.createdAt ? new Date(report.createdAt).toLocaleDateString() : 'N/A'}</span>
                </div>
                {report.description && (
                  <p className="text-sm text-gray-600 font-semibold">{report.description}</p>
                )}
                <button className="btn-glass-primary w-full font-bold flex items-center justify-center">
                  <Download className="h-4 w-4 mr-2" />
                  Download
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

