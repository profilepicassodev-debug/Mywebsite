"use client"

import { useEffect, useState } from "react"
import { useRouter, useParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { inbodyApi, membersApi } from "@/lib/services/api.service"
import { ArrowLeft, Activity, Download, Calendar, User, FileText, AlertCircle, CheckCircle, XCircle, RefreshCw } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function MeasurementDetailPage() {
  const router = useRouter()
  const params = useParams()
  const { data: session, status } = useSession()
  const [measurement, setMeasurement] = useState<any>(null)
  const [member, setMember] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [refreshing, setRefreshing] = useState(false)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    if (params.id) {
      fetchData()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, params.id])

  const fetchData = async () => {
    try {
      setLoading(true)
      const measurementResponse = await inbodyApi.getMeasurement(params.id as string)
      setMeasurement(measurementResponse)
      
      // Fetch member data if available
      if (measurementResponse?.member_id) {
        try {
          const memberResponse = await membersApi.getById(measurementResponse.member_id)
          setMember(memberResponse)
        } catch (e) {
          console.warn("Failed to load member data", e)
        }
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.detail || error?.response?.data?.message || "Failed to fetch measurement")
      router.push("/nutritionist/bc-reports")
    } finally {
      setLoading(false)
    }
  }

  const handleDownloadReport = async () => {
    try {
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

  const handleRefreshData = async () => {
    try {
      setRefreshing(true)
      toast.info("Fetching detailed data from InBody API...")
      const result = await inbodyApi.refreshMeasurement(params.id as string)
      
      if (result.success) {
        toast.success("Measurement data refreshed successfully!")
        // Reload measurement data
        await fetchData()
      } else {
        toast.error(result.message || "Failed to refresh data")
      }
    } catch (error: any) {
      console.error("Refresh error:", error)
      toast.error(error?.response?.data?.detail || error?.message || "Failed to refresh measurement data")
    } finally {
      setRefreshing(false)
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  if (!measurement) {
    return (
      <div className="text-center py-12">
        <p className="text-gray-600 font-semibold">Measurement not found</p>
        <button
          onClick={() => router.push("/nutritionist/bc-reports")}
          className="mt-4 px-4 py-2 bg-[#87CEEB] text-white rounded-xl font-bold"
        >
          Back to BC Reports
        </button>
      </div>
    )
  }

  const memberName = member 
    ? `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()
    : 'Unknown Member'

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <button
            onClick={() => router.push("/nutritionist/bc-reports")}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              InBody Measurement Details
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              {memberName} • {measurement.measurement_date ? format(new Date(measurement.measurement_date), "MMM dd, yyyy HH:mm") : 'N/A'}
            </p>
          </div>
        </div>
        <div className="flex gap-2">
          {(!measurement.raw_data?.Name && !measurement.raw_data?.Weight && !measurement.weight) && (
            <button
              onClick={handleRefreshData}
              disabled={refreshing}
              className="px-4 py-2 bg-gradient-to-r from-purple-500 to-pink-500 text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all flex items-center gap-2 whitespace-nowrap disabled:opacity-50"
            >
              <RefreshCw className={`h-4 w-4 ${refreshing ? 'animate-spin' : ''}`} />
              {refreshing ? 'Fetching...' : 'Fetch Full Data'}
            </button>
          )}
          {measurement.inbody_reports && measurement.inbody_reports.length > 0 && (
            <button
              onClick={handleDownloadReport}
              className="px-4 py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all flex items-center gap-2 whitespace-nowrap"
            >
              <Download className="h-4 w-4" />
              Download PDF
            </button>
          )}
        </div>
      </div>

      {/* Status Badges */}
      <div className="flex flex-wrap gap-2 mb-6">
        {measurement.needs_review && (
          <span className="inline-flex items-center gap-1 px-3 py-1 bg-yellow-100 text-yellow-800 rounded-full text-xs font-bold">
            <AlertCircle className="h-3 w-3" />
            Needs Review
          </span>
        )}
        {measurement.is_temp_data && (
          <span className="inline-flex items-center gap-1 px-3 py-1 bg-orange-100 text-orange-800 rounded-full text-xs font-bold">
            <XCircle className="h-3 w-3" />
            Temp Data
          </span>
        )}
        {!measurement.needs_review && !measurement.is_temp_data && (
          <span className="inline-flex items-center gap-1 px-3 py-1 bg-green-100 text-green-800 rounded-full text-xs font-bold">
            <CheckCircle className="h-3 w-3" />
            Verified
          </span>
        )}
      </div>

      {/* Measurement Details */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
        {/* Member Information */}
        <div className="glass-card-premium p-6">
          <div className="flex items-center gap-2 mb-4">
            <User className="h-5 w-5 text-[#87CEEB]" />
            <h2 className="text-xl font-black text-gray-900">Member Information</h2>
          </div>
          <div className="space-y-3">
            <div className="flex justify-between items-center">
              <span className="text-sm font-semibold text-gray-600">Name</span>
              <span className="text-sm font-bold text-gray-900">{memberName}</span>
            </div>
            {member?.phone && (
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-gray-600">Phone</span>
                <span className="text-sm font-bold text-gray-900">{member.phone}</span>
              </div>
            )}
            {member?.email && (
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-gray-600">Email</span>
                <span className="text-sm font-bold text-gray-900 truncate">{member.email}</span>
              </div>
            )}
            {member && (
              <Link
                href={`/admin/members/${member.id || member._id}`}
                className="block mt-4 text-sm font-bold text-[#87CEEB] hover:underline"
              >
                View Full Member Profile →
              </Link>
            )}
          </div>
        </div>

        {/* Measurement Information */}
        <div className="glass-card-premium p-6">
          <div className="flex items-center gap-2 mb-4">
            <Activity className="h-5 w-5 text-[#87CEEB]" />
            <h2 className="text-xl font-black text-gray-900">Measurement Information</h2>
          </div>
          <div className="space-y-3">
            <div className="flex justify-between items-center">
              <span className="text-sm font-semibold text-gray-600">Date</span>
              <span className="text-sm font-bold text-gray-900">
                {measurement.measurement_date ? format(new Date(measurement.measurement_date), "MMM dd, yyyy HH:mm") : 'N/A'}
              </span>
            </div>
            {measurement.inbody_devices && (
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-gray-600">Device</span>
                <span className="text-sm font-bold text-gray-900">
                  {measurement.inbody_devices.device_name || measurement.inbody_devices.device_model || 'Unknown'}
                </span>
              </div>
            )}
            {measurement.created_at && (
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-gray-600">Recorded</span>
                <span className="text-sm font-bold text-gray-900">
                  {format(new Date(measurement.created_at), "MMM dd, yyyy HH:mm")}
                </span>
              </div>
            )}
          </div>
        </div>

        {/* Body Composition Metrics */}
        <div className="glass-card-premium p-6 lg:col-span-2">
          <div className="flex items-center gap-2 mb-4">
            <Activity className="h-5 w-5 text-[#87CEEB]" />
            <h2 className="text-xl font-black text-gray-900">Body Composition Metrics</h2>
          </div>
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 sm:gap-4">
            {measurement.weight && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Weight</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.weight)).toFixed(1)} kg</p>
              </div>
            )}
            {measurement.bmi && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">BMI</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.bmi)).toFixed(1)}</p>
              </div>
            )}
            {measurement.body_fat_percentage && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Body Fat %</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.body_fat_percentage)).toFixed(1)}%</p>
              </div>
            )}
            {measurement.muscle_mass && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Muscle Mass</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.muscle_mass)).toFixed(1)} kg</p>
              </div>
            )}
            {measurement.body_fat_mass && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Body Fat Mass</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.body_fat_mass)).toFixed(1)} kg</p>
              </div>
            )}
            {measurement.skeletal_muscle_mass && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Skeletal Muscle</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.skeletal_muscle_mass)).toFixed(1)} kg</p>
              </div>
            )}
            {measurement.visceral_fat_level && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Visceral Fat</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.visceral_fat_level)).toFixed(1)}</p>
              </div>
            )}
            {measurement.basal_metabolic_rate && (
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">BMR</p>
                <p className="text-2xl font-black text-gray-900">{parseFloat(String(measurement.basal_metabolic_rate)).toFixed(0)} kcal</p>
              </div>
            )}
          </div>
        </div>

        {/* Raw Data (if available) */}
        {measurement.raw_data && (
          <div className="glass-card-premium p-6 lg:col-span-2">
            <div className="flex items-center gap-2 mb-4">
              <FileText className="h-5 w-5 text-[#87CEEB]" />
              <h2 className="text-xl font-black text-gray-900">Raw Data</h2>
            </div>
            <pre className="bg-gray-50 rounded-lg p-4 overflow-x-auto text-xs font-mono">
              {JSON.stringify(measurement.raw_data, null, 2)}
            </pre>
          </div>
        )}
      </div>
    </div>
  )
}
