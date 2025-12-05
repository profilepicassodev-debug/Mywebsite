"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, accountantApi } from "@/lib/services/api.service"
import { BarChart3, TrendingUp, Users, DollarSign, Download } from "lucide-react"

export default function ReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [loading, setLoading] = useState(true)
  const [reportData, setReportData] = useState({
    totalMembers: 0,
    activeMembers: 0,
    revenue: 0,
    expenses: 0,
    newMembersThisMonth: 0,
    expiringMemberships: 0
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const [membersResponse, expensesResponse] = await Promise.allSettled([
        membersApi.getAll(),
        accountantApi.getReports({ type: 'expenses' })
      ])
      
      const membersData = membersResponse.status === 'fulfilled'
        ? (Array.isArray(membersResponse.value.data) ? membersResponse.value.data : (Array.isArray(membersResponse.value) ? membersResponse.value : []))
        : []
      const expensesData = expensesResponse.status === 'fulfilled'
        ? (Array.isArray(expensesResponse.value.data) ? expensesResponse.value.data : (Array.isArray(expensesResponse.value) ? expensesResponse.value : []))
        : []
      
      setReportData({
        totalMembers: membersData.length,
        activeMembers: membersData.filter((m: any) => m.status === "active").length,
        revenue: 250000, // TODO: Get from payments API
        expenses: expensesData.reduce((sum: number, e: any) => sum + (e.amount || 0), 0),
        newMembersThisMonth: 15, // TODO: Calculate from join dates
        expiringMemberships: 8 // TODO: Calculate from expiry dates
      })
    } catch (error: any) {
      console.error("Error:", error)
      // Only show error if it's a critical error, not on every navigation
      if (error?.response?.status !== 401 && error?.response?.status !== 403) {
        // Silently handle - don't show toast on every tab switch
      }
    } finally {
      setLoading(false)
    }
  }

  const generateReport = (type: string) => {
    alert(`Generating ${type} report...`)
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
            Reports & Analytics
          </h1>
          <p className="text-base text-gray-600 font-medium">
            Comprehensive insights into your gym operations
          </p>
        </div>
        <button className="btn-glass-premium flex items-center">
          <Download className="h-5 w-5 mr-2" />
          Export All
        </button>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number">{reportData.totalMembers}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <TrendingUp className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number">{reportData.activeMembers}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Monthly Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <DollarSign className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number">₹{reportData.revenue.toLocaleString()}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Monthly Expenses</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <BarChart3 className="h-6 w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number">₹{reportData.expenses.toLocaleString()}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New This Month</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Users className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number">{reportData.newMembersThisMonth}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Expiring Soon</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <TrendingUp className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number">{reportData.expiringMemberships}</div>
          </div>
        </div>
      </div>

      {/* Reports and Insights */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div className="glass-card-premium p-6">
          <h2 className="text-lg font-bold text-gray-900 mb-4">Generate Reports</h2>
            <div className="space-y-3">
              <ReportButton title="Member Report" onClick={() => generateReport("Member")} />
              <ReportButton title="Revenue Report" onClick={() => generateReport("Revenue")} />
              <ReportButton title="Attendance Report" onClick={() => generateReport("Attendance")} />
              <ReportButton title="PT Sessions Report" onClick={() => generateReport("PT Sessions")} />
              <ReportButton title="Expenses Report" onClick={() => generateReport("Expenses")} />
              <ReportButton title="Staff Performance" onClick={() => generateReport("Staff Performance")} />
            </div>
          </div>

        <div className="glass-card-premium p-6">
          <h2 className="text-lg font-bold text-gray-900 mb-4">Quick Insights</h2>
          <div className="space-y-4">
              <InsightItem label="Net Profit" value={`₹${(reportData.revenue - reportData.expenses).toLocaleString()}`} positive />
              <InsightItem label="Member Growth" value="+12%" positive />
              <InsightItem label="Retention Rate" value="87%" positive />
              <InsightItem label="Avg. Membership Value" value="₹15,000" />
          </div>
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-brand-light-blue",
    green: "bg-green-500",
    purple: "bg-purple-500",
    red: "bg-red-500",
    orange: "bg-orange-500",
    yellow: "bg-yellow-500"
  }

  return (
    <div className="glass-card-modern rounded-2xl p-6">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-white/70">{title}</p>
          <p className="text-2xl font-bold text-white mt-2">{value}</p>
        </div>
        <div className={`${colors[color as keyof typeof colors]} text-white p-3 rounded-lg`}>
          {icon}
        </div>
      </div>
    </div>
  )
}

function ReportButton({ title, onClick }: any) {
  return (
    <button
      onClick={onClick}
      className="w-full flex items-center justify-between px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg"
    >
      <span>{title}</span>
      <Download size={20} />
    </button>
  )
}

function InsightItem({ label, value, positive }: any) {
  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <span className="text-sm font-medium">{label}</span>
      <span className={`font-bold ${positive ? "text-green-600" : "text-white"}`}>
        {value}
      </span>
    </div>
  )
}
