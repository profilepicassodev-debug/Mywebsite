"use client"

import { useEffect, useState } from "react"
import { useRouter, useParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { inbodyApi } from "@/lib/services/api.service"
import { ArrowLeft, Download, Share2, Calendar, User, Activity, TrendingUp } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function InBodyDetailPage() {
  const router = useRouter()
  const params = useParams()
  const { data: session, status } = useSession()
  const [measurement, setMeasurement] = useState<any>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    if (params.id) {
      fetchMeasurement()
    }
  }, [session, status, router, params.id])

  const fetchMeasurement = async () => {
    try {
      setLoading(true)
      const response = await inbodyApi.getMeasurement(params.id as string)
      const data = response?.data || response
      setMeasurement(data)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch measurement")
      router.push("/admin/inbody")
    } finally {
      setLoading(false)
    }
  }

  const handleDownload = async () => {
    if (measurement?.inbody_reports && measurement.inbody_reports.length > 0) {
      try {
        const report = measurement.inbody_reports[0]
        // Try to download via API first
        try {
          const response = await inbodyApi.downloadReport(report.id)
          if (response.data) {
            const url = window.URL.createObjectURL(new Blob([response.data]))
            const link = document.createElement('a')
            link.href = url
            link.setAttribute('download', report.file_name || `InBody_Report_${measurement.id}.pdf`)
            document.body.appendChild(link)
            link.click()
            link.remove()
            toast.success("Report downloaded")
          }
        } catch {
          // Fallback to opening URL
          if (report.file_url) {
            window.open(report.file_url, '_blank')
            toast.success("Opening report...")
          }
        }
      } catch (error: any) {
        toast.error("Failed to download report")
      }
    } else {
      // Generate report first
      try {
        await inbodyApi.getMeasurement(measurement.id) // This will trigger report generation if needed
        toast.info("Generating report... Please try again in a moment.")
        setTimeout(() => fetchMeasurement(), 2000)
      } catch (error: any) {
        toast.error("Report not available")
      }
    }
  }

  const handleShare = async () => {
    if (measurement?.inbody_reports && measurement.inbody_reports.length > 0) {
      try {
        await inbodyApi.shareReport(measurement.inbody_reports[0].id, { share_with_member: true })
        toast.success("Report shared with member")
        fetchMeasurement()
      } catch (error: any) {
        toast.error("Failed to share report")
      }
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
          onClick={() => router.push("/admin/inbody")}
          className="mt-4 px-4 py-2 bg-[#87CEEB] text-white rounded-xl font-bold"
        >
          Back to Measurements
        </button>
      </div>
    )
  }

  const metrics = [
    { label: "Weight", value: measurement.weight, unit: "kg", color: "blue" },
    { label: "BMI", value: measurement.bmi, unit: "", color: "green" },
    { label: "Body Fat", value: measurement.body_fat_percentage, unit: "%", color: "red" },
    { label: "Muscle Mass", value: measurement.muscle_mass, unit: "kg", color: "purple" },
    { label: "Visceral Fat", value: measurement.visceral_fat_level, unit: "", color: "orange" },
    { label: "BMR", value: measurement.basal_metabolic_rate, unit: "kcal", color: "blue" },
    { label: "Body Water", value: measurement.body_water_percentage, unit: "%", color: "cyan" },
    { label: "Protein", value: measurement.protein, unit: "kg", color: "amber" },
  ]

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div className="flex items-center gap-4">
          <button
            onClick={() => router.push("/admin/inbody")}
            className="p-2 rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all"
          >
            <ArrowLeft className="h-5 w-5 text-gray-700" />
          </button>
          <div>
            <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">InBody Measurement Details</h1>
            <p className="text-base text-gray-600 font-semibold">
              {measurement.members?.first_name} {measurement.members?.last_name}
            </p>
          </div>
        </div>
        <div className="flex gap-3">
          {measurement.inbody_reports && measurement.inbody_reports.length > 0 && (
            <>
              <button
                onClick={handleDownload}
                className="px-4 py-2 bg-blue-600 text-white rounded-xl font-bold text-sm hover:bg-blue-700 transition-all flex items-center gap-2"
              >
                <Download className="h-4 w-4" />
                Download Report
              </button>
              <button
                onClick={handleShare}
                className="px-4 py-2 bg-green-600 text-white rounded-xl font-bold text-sm hover:bg-green-700 transition-all flex items-center gap-2"
              >
                <Share2 className="h-4 w-4" />
                Share with Member
              </button>
            </>
          )}
        </div>
      </div>

      {/* Measurement Info */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
          <div className="flex items-center gap-3">
            <Calendar className="h-5 w-5 text-[#87CEEB]" />
            <div>
              <p className="text-sm text-gray-600 font-semibold">Measurement Date</p>
              <p className="text-lg font-black text-gray-900">
                {format(new Date(measurement.measurement_date), 'MMM dd, yyyy HH:mm')}
              </p>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <User className="h-5 w-5 text-[#87CEEB]" />
            <div>
              <p className="text-sm text-gray-600 font-semibold">Member</p>
              <p className="text-lg font-black text-gray-900">
                {measurement.members?.first_name} {measurement.members?.last_name}
              </p>
            </div>
          </div>
          {measurement.inbody_devices && (
            <div className="flex items-center gap-3">
              <Activity className="h-5 w-5 text-[#87CEEB]" />
              <div>
                <p className="text-sm text-gray-600 font-semibold">Device</p>
                <p className="text-lg font-black text-gray-900">
                  {measurement.inbody_devices.device_name}
                </p>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Key Metrics Grid */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
        {metrics.filter(m => m.value != null).map((metric, idx) => (
          <div key={idx} className="stat-card-premium">
            <div className="relative z-10">
              <p className="text-xs font-bold text-gray-600 uppercase tracking-wider mb-2">{metric.label}</p>
              <div className="text-2xl font-black text-gray-900">
                {typeof metric.value === 'number' ? metric.value.toFixed(metric.unit === '%' ? 1 : 2) : metric.value} {metric.unit}
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Raw Data (Collapsible) */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-4">Raw Measurement Data</h2>
        <pre className="bg-gray-50 p-4 rounded-xl overflow-x-auto text-sm">
          {JSON.stringify(measurement.raw_data, null, 2)}
        </pre>
      </div>
    </div>
  )
}
