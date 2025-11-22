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
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      const [membersResponse, expensesResponse] = await Promise.all([
        membersApi.getAll(),
        accountantApi.getReports({ type: 'expenses' })
      ])
      
      const membersData = Array.isArray(membersResponse.data) ? membersResponse.data : membersResponse
      const expensesData = Array.isArray(expensesResponse.data) ? expensesResponse.data : expensesResponse
      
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
      toast.error(error?.response?.data?.message || "Failed to fetch report data")
    }
  }

  const generateReport = (type: string) => {
    alert(`Generating ${type} report...`)
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Reports & Analytics</h1>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-8">
          <StatCard title="Total Members" value={reportData.totalMembers} icon={<Users />} color="blue" />
          <StatCard title="Active Members" value={reportData.activeMembers} icon={<TrendingUp />} color="green" />
          <StatCard title="Monthly Revenue" value={`₹${reportData.revenue.toLocaleString()}`} icon={<DollarSign />} color="purple" />
          <StatCard title="Monthly Expenses" value={`₹${reportData.expenses.toLocaleString()}`} icon={<BarChart3 />} color="red" />
          <StatCard title="New This Month" value={reportData.newMembersThisMonth} icon={<Users />} color="orange" />
          <StatCard title="Expiring Soon" value={reportData.expiringMemberships} icon={<TrendingUp />} color="yellow" />
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h2 className="text-xl font-semibold mb-4">Generate Reports</h2>
            <div className="space-y-3">
              <ReportButton title="Member Report" onClick={() => generateReport("Member")} />
              <ReportButton title="Revenue Report" onClick={() => generateReport("Revenue")} />
              <ReportButton title="Attendance Report" onClick={() => generateReport("Attendance")} />
              <ReportButton title="PT Sessions Report" onClick={() => generateReport("PT Sessions")} />
              <ReportButton title="Expenses Report" onClick={() => generateReport("Expenses")} />
              <ReportButton title="Staff Performance" onClick={() => generateReport("Staff Performance")} />
            </div>
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h2 className="text-xl font-semibold mb-4">Quick Insights</h2>
            <div className="space-y-4">
              <InsightItem label="Net Profit" value={`₹${(reportData.revenue - reportData.expenses).toLocaleString()}`} positive />
              <InsightItem label="Member Growth" value="+12%" positive />
              <InsightItem label="Retention Rate" value="87%" positive />
              <InsightItem label="Avg. Membership Value" value="₹15,000" />
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-blue-500",
    green: "bg-green-500",
    purple: "bg-purple-500",
    red: "bg-red-500",
    orange: "bg-orange-500",
    yellow: "bg-yellow-500"
  }

  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 dark:text-gray-400">{title}</p>
          <p className="text-2xl font-bold mt-2">{value}</p>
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
      <span className={`font-bold ${positive ? "text-green-600" : "text-gray-900 dark:text-white"}`}>
        {value}
      </span>
    </div>
  )
}
