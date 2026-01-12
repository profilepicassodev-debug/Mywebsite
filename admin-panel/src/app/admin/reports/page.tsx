"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { reportsApi, membersApi, paymentsApi } from "@/lib/services/api.service"
import { BarChart3, TrendingUp, Users, DollarSign, Download, Calendar, FileText, Activity, CreditCard } from "lucide-react"
import { format } from "date-fns"

export default function ReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [loading, setLoading] = useState(true)
  const [dateRange, setDateRange] = useState({
    start: new Date(new Date().setMonth(new Date().getMonth() - 1)).toISOString().split('T')[0],
    end: new Date().toISOString().split('T')[0]
  })
  const [reportData, setReportData] = useState({
    totalMembers: 0,
    activeMembers: 0,
    revenue: 0,
    expenses: 0,
    newMembersThisMonth: 0,
    expiringMemberships: 0,
    netProfit: 0,
    profitMargin: 0
  })
  const [selectedReport, setSelectedReport] = useState<string | null>(null)
  const [reportContent, setReportContent] = useState<any>(null)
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
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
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
      fetchReports()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  useEffect(() => {
    if (hasFetchedRef.current && status === "authenticated") {
      fetchReports()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [dateRange])

  const fetchReports = async () => {
    try {
      setLoading(true)
      
      const [membersResponse, financialResponse] = await Promise.allSettled([
        membersApi.getAll({ limit: 5000, page: 1 }), // Fetch all members (current: ~1834)
        reportsApi.getFinancial({ dateFrom: dateRange.start, dateTo: dateRange.end })
      ])
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse.status === 'fulfilled') {
        if (membersResponse.value?.data) {
          if (Array.isArray(membersResponse.value.data)) {
            membersData = membersResponse.value.data
          } else if (membersResponse.value.data?.data && Array.isArray(membersResponse.value.data.data)) {
            membersData = membersResponse.value.data.data
          }
        } else if (Array.isArray(membersResponse.value)) {
          membersData = membersResponse.value
        }
      }
      
      const financialData = financialResponse.status === 'fulfilled'
        ? (financialResponse.value?.data || financialResponse.value || {})
        : {}
      
      // Calculate new members this month
      const thisMonth = new Date()
      thisMonth.setDate(1)
      const newMembersThisMonth = membersData.filter((m: any) => {
        const created = m.created_at ? new Date(m.created_at) : null
        return created && created >= thisMonth
      }).length
      
      // Calculate expiring memberships (within next 30 days)
      const thirtyDaysFromNow = new Date()
      thirtyDaysFromNow.setDate(thirtyDaysFromNow.getDate() + 30)
      const expiringMemberships = membersData.filter((m: any) => {
        const expiry = m.end_date ? new Date(m.end_date) : null
        return expiry && expiry <= thirtyDaysFromNow && expiry >= new Date()
      }).length
      
      setReportData({
        totalMembers: membersData.length,
        activeMembers: membersData.filter((m: any) => (m.status || m.membership_status) === "active").length,
        revenue: financialData.totalRevenue || financialData.total_revenue || 0,
        expenses: financialData.totalExpenses || financialData.total_expenses || 0,
        newMembersThisMonth,
        expiringMemberships,
        netProfit: financialData.netProfit || financialData.net_profit || 0,
        profitMargin: financialData.profitMargin || financialData.profit_margin || 0
      })
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401 && error?.response?.status !== 403) {
        toast.error(error?.response?.data?.message || "Failed to fetch reports")
      }
    } finally {
      setLoading(false)
    }
  }

  const generateReport = async (type: string) => {
    try {
      setSelectedReport(type)
      let report: any = {}
      
      switch(type) {
        case "Member":
          try {
            const membershipRes = await reportsApi.getMembership({ dateFrom: dateRange.start, dateTo: dateRange.end })
            report = membershipRes?.data || membershipRes || {}
          } catch (err: any) {
            if (err?.response?.status === 405) {
              toast.error("Membership report endpoint needs to be updated. Please deploy the backend.")
              return
            }
            throw err
          }
          break
        case "Financial":
        case "Revenue":
          try {
            const financialRes = await reportsApi.getFinancial({ dateFrom: dateRange.start, dateTo: dateRange.end })
            report = financialRes?.data || financialRes || {}
          } catch (err: any) {
            if (err?.response?.status === 404) {
              toast.error("Financial report endpoint not available yet. Please deploy the backend.")
              return
            }
            throw err
          }
          break
        case "Attendance":
          const attendanceRes = await reportsApi.getAttendance({ dateFrom: dateRange.start, dateTo: dateRange.end })
          report = attendanceRes?.data || attendanceRes || {}
          break
        default:
          toast.error("Report type not implemented")
          return
      }
      
      setReportContent(report)
      toast.success(`${type} report generated successfully`)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 404 && error?.response?.status !== 405) {
        toast.error(error?.response?.data?.message || `Failed to generate ${type} report`)
      }
    }
  }

  const downloadReport = (type: string, format: 'pdf' | 'html' = 'html') => {
    if (!reportContent) {
      toast.error("Please generate a report first")
      return
    }
    
    const reportHTML = generateReportHTML(type, reportContent, dateRange)
    
    if (format === 'html') {
      const blob = new Blob([reportHTML], { type: 'text/html' })
      const url = URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = `${type}_Report_${dateRange.start}_to_${dateRange.end}.html`
      document.body.appendChild(a)
      a.click()
      document.body.removeChild(a)
      URL.revokeObjectURL(url)
      toast.success("Report downloaded successfully")
    } else {
      // For PDF, open print dialog
      const printWindow = window.open('', '_blank')
      if (printWindow) {
        printWindow.document.write(reportHTML)
        printWindow.document.close()
        printWindow.print()
      }
    }
  }

  const generateReportHTML = (type: string, data: any, dates: any) => {
    const reportDate = format(new Date(), 'MMMM dd, yyyy')
    const dateRangeStr = `${format(new Date(dates.start), 'MMM dd, yyyy')} - ${format(new Date(dates.end), 'MMM dd, yyyy')}`
    
    let content = ''
    
    switch(type) {
      case "Member":
        content = `
          <h2>Membership Summary</h2>
          <p><strong>Total Members:</strong> ${data.summary?.total || 0}</p>
          <p><strong>Active:</strong> ${data.summary?.active || 0}</p>
          <p><strong>Frozen:</strong> ${data.summary?.frozen || 0}</p>
          <p><strong>Expired:</strong> ${data.summary?.expired || 0}</p>
        `
        break
      case "Financial":
      case "Revenue":
        content = `
          <h2>Financial Summary</h2>
          <p><strong>Total Revenue:</strong> ₹{(data.totalRevenue || data.total_revenue || 0).toLocaleString()}</p>
          <p><strong>Total Expenses:</strong> ₹{(data.totalExpenses || data.total_expenses || 0).toLocaleString()}</p>
          <p><strong>Net Profit:</strong> ₹{(data.netProfit || data.net_profit || 0).toLocaleString()}</p>
          <p><strong>Profit Margin:</strong> ${(data.profitMargin || data.profit_margin || 0).toFixed(2)}%</p>
        `
        break
      case "Attendance":
        content = `
          <h2>Attendance Summary</h2>
          <p><strong>Total Check-ins:</strong> ${data.totalCheckIns || data.total_check_ins || 0}</p>
          <p><strong>Average Daily Attendance:</strong> ${(data.averageDailyAttendance || data.average_daily_attendance || 0).toFixed(1)}</p>
        `
        break
    }
    
    return `
      <!DOCTYPE html>
      <html>
      <head>
        <title>${type} Report - TheXL Gym</title>
        <style>
          body { font-family: Arial, sans-serif; margin: 40px; color: #333; }
          .header { border-bottom: 3px solid #87CEEB; padding-bottom: 20px; margin-bottom: 30px; }
          .header h1 { color: #1a1a1a; margin: 0; }
          .header p { color: #666; margin: 5px 0; }
          .content { line-height: 1.8; }
          .content h2 { color: #87CEEB; border-bottom: 2px solid #87CEEB; padding-bottom: 10px; }
          .content p { margin: 10px 0; }
          .footer { margin-top: 40px; padding-top: 20px; border-top: 2px solid #eee; color: #666; font-size: 12px; }
          table { width: 100%; border-collapse: collapse; margin: 20px 0; }
          th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
          th { background-color: #87CEEB; color: white; }
        </style>
      </head>
      <body>
        <div class="header">
          <h1>TheXL Gym - ${type} Report</h1>
          <p>Date Range: ${dateRangeStr}</p>
          <p>Generated: ${reportDate}</p>
        </div>
        <div class="content">
          ${content}
        </div>
        <div class="footer">
          <p>This report was generated automatically by TheXL Gym Management System</p>
        </div>
      </body>
      </html>
    `
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Reports & Analytics</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">Comprehensive insights into your gym operations</p>
        </div>
        <button 
          onClick={() => downloadReport(selectedReport || 'Financial', 'html')}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 h-auto sm:h-12 w-full sm:w-auto"
          disabled={!selectedReport || !reportContent}
        >
          <Download size={18} className="mr-2" />
          Download Report
        </button>
      </div>

      {/* Date Range Filter */}
      <div className="glass-card-premium p-4 mb-6 rounded-2xl border-2 border-white/60">
        <div className="flex flex-col sm:flex-row items-center gap-4">
          <div className="relative w-full sm:w-auto">
            <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="date"
              value={dateRange.start}
              onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
              className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium w-full sm:w-auto"
            />
          </div>
          <span className="text-gray-600 font-bold">to</span>
          <div className="relative w-full sm:w-auto">
            <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="date"
              value={dateRange.end}
              onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
              className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium w-full sm:w-auto"
            />
          </div>
        </div>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8 auto-rows-fr">
        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-1">{reportData.totalMembers}</div>
            <p className="text-xs text-gray-500 font-medium">All locations</p>
          </div>
        </div>

        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <TrendingUp className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-1">{reportData.activeMembers}</div>
            <p className="text-xs text-gray-500 font-medium">Currently active</p>
          </div>
        </div>

        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <DollarSign className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-1 text-2xl">₹{reportData.revenue.toLocaleString()}</div>
            <p className="text-xs text-gray-500 font-medium">In date range</p>
          </div>
        </div>

        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Net Profit</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <CreditCard className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-1 text-2xl">₹{reportData.netProfit.toLocaleString()}</div>
            <p className="text-xs text-gray-500 font-medium">Profit margin: {reportData.profitMargin.toFixed(1)}%</p>
          </div>
        </div>
      </div>

      {/* Reports and Insights */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
          <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
            <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
              <FileText className="h-5 w-5 text-[#87CEEB]" />
            </div>
            Generate Reports
          </h2>
          <div className="space-y-3">
            <ReportButton title="Member Report" icon={Users} onClick={() => generateReport("Member")} />
            <ReportButton title="Financial Report" icon={DollarSign} onClick={() => generateReport("Financial")} />
            <ReportButton title="Attendance Report" icon={Activity} onClick={() => generateReport("Attendance")} />
            <ReportButton title="Revenue Report" icon={TrendingUp} onClick={() => generateReport("Revenue")} />
          </div>
        </div>

        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
          <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
            <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
              <BarChart3 className="h-5 w-5 text-[#87CEEB]" />
            </div>
            Quick Insights
          </h2>
          <div className="space-y-4">
            <InsightItem label="Net Profit" value={`₹${reportData.netProfit.toLocaleString()}`} positive={reportData.netProfit >= 0} />
            <InsightItem label="New Members This Month" value={reportData.newMembersThisMonth.toString()} positive />
            <InsightItem label="Expiring Memberships" value={reportData.expiringMemberships.toString()} positive={false} />
            <InsightItem label="Profit Margin" value={`${reportData.profitMargin.toFixed(1)}%`} positive={reportData.profitMargin >= 0} />
          </div>
        </div>
      </div>

      {/* Report Preview */}
      {selectedReport && reportContent && (
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mt-6">
          <div className="flex justify-between items-center mb-4">
            <h2 className="text-xl font-black text-gray-900">{selectedReport} Report Preview</h2>
            <div className="flex gap-2">
              <button
                onClick={() => downloadReport(selectedReport, 'html')}
                className="btn-glass-primary font-bold px-4 py-2 text-sm"
              >
                <Download size={16} className="mr-2 inline" />
                Download HTML
              </button>
              <button
                onClick={() => downloadReport(selectedReport, 'pdf')}
                className="btn-glass-premium font-bold px-4 py-2 text-sm"
              >
                <Download size={16} className="mr-2 inline" />
                Print PDF
              </button>
            </div>
          </div>
          <div className="glass-card-subtle p-4 rounded-xl border border-white/50 max-h-96 overflow-y-auto">
            <pre className="text-sm text-gray-700 whitespace-pre-wrap font-mono">
              {JSON.stringify(reportContent, null, 2)}
            </pre>
          </div>
        </div>
      )}
    </div>
  )
}

function ReportButton({ title, icon: Icon, onClick }: any) {
  return (
    <button
      onClick={onClick}
      className="w-full flex items-center justify-between px-4 py-3 glass-card-subtle rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/60 transition-all hover:shadow-lg group"
    >
      <div className="flex items-center gap-3">
        <div className="h-8 w-8 rounded-lg glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30 group-hover:border-[#87CEEB]/60">
          <Icon className="h-4 w-4 text-[#87CEEB]" />
        </div>
        <span className="font-bold text-gray-900">{title}</span>
      </div>
      <Download size={18} className="text-gray-400 group-hover:text-[#87CEEB] transition-colors" />
    </button>
  )
}

function InsightItem({ label, value, positive }: any) {
  return (
    <div className="flex items-center justify-between p-4 glass-card-subtle rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/30 transition-all">
      <span className="font-semibold text-gray-900">{label}</span>
      <span className={`font-black text-lg ${positive ? "text-green-600" : "text-red-600"}`}>
        {value}
      </span>
    </div>
  )
}
