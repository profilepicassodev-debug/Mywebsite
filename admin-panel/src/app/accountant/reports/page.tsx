"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { FileText, Download, DollarSign, TrendingUp } from "lucide-react"

export default function AccountantReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState({
    revenue: 0,
    expenses: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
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
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [revenueResponse, expensesResponse] = await Promise.all([
        accountantApi.getReports({ report_type: 'revenue', ...locationParams }),
        accountantApi.getReports({ report_type: 'expenses', ...locationParams })
      ])
      const revenueData = revenueResponse?.data || revenueResponse
      const expensesData = expensesResponse?.data || expensesResponse
      setReports({
        revenue: revenueData?.total || revenueData?.revenue || 0,
        expenses: expensesData?.total || expensesData?.expenses || 0
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Accountant Reports</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Generate and view financial reports
        </p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
        <StatCard title="Total Revenue" value={reports.revenue} icon={DollarSign} color="green" />
        <StatCard title="Total Expenses" value={reports.expenses} icon={TrendingUp} color="red" />
      </div>

      {/* Report Actions */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Available Reports</h2>
        <div className="space-y-3">
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">Revenue Report</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">Expenses Report</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">Monthly Sales Sheet</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">Cash Book Report</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' },
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' }
  }
  const colors = colorMap[color] || colorMap.blue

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
        <div className="stat-number mb-3">₹{value.toLocaleString()}</div>
      </div>
    </div>
  )
}

