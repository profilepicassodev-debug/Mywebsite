"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi, paymentsApi } from "@/lib/services/api.service"
import { DollarSign, FileText, Package, TrendingUp } from "lucide-react"

export default function AccountantDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    monthlyRevenue: 0,
    monthlyExpenses: 0,
    pendingPayments: 0,
    cashBalance: 0
  })
  const [loading, setLoading] = useState(true)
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
    
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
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
    fetchStats()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchStats = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [expensesResponse, cashbookResponse, paymentsResponse] = await Promise.all([
        accountantApi.getExpenses(locationParams).catch(() => ({ data: [] })),
        accountantApi.getCashHandover(locationParams).catch(() => ({ data: [] })),
        // Get payments for revenue calculation
        paymentsApi.getAll({ 
          ...locationParams,
          status: 'completed',
          dateFrom: new Date(new Date().getFullYear(), new Date().getMonth(), 1).toISOString().split('T')[0],
          dateTo: new Date().toISOString().split('T')[0]
        }).catch(() => ({ data: [] }))
      ])
      
      const expensesData = Array.isArray(expensesResponse?.data) ? expensesResponse.data : (Array.isArray(expensesResponse) ? expensesResponse : [])
      const cashbookData = Array.isArray(cashbookResponse?.data) ? cashbookResponse.data : (Array.isArray(cashbookResponse) ? cashbookResponse : [])
      const paymentsData = Array.isArray(paymentsResponse?.data) ? paymentsResponse.data : (Array.isArray(paymentsResponse) ? paymentsResponse : [])
      
      // Filter by location on client side as fallback
      let filteredExpenses = expensesData
      let filteredCashbook = cashbookData
      let filteredPayments = paymentsData
      
      if (userLocationId) {
        filteredExpenses = expensesData.filter((e: any) => e.location_id === userLocationId)
        filteredCashbook = cashbookData.filter((c: any) => c.location_id === userLocationId)
        filteredPayments = paymentsData.filter((p: any) => p.location_id === userLocationId)
      }
      
      const monthlyRevenue = filteredPayments.reduce((sum: number, p: any) => sum + (parseFloat(p.amount) || 0), 0)
      const pendingPayments = paymentsData.filter((p: any) => p.status === 'pending' || p.status === 'pending_payment').length
      
      setStats({
        monthlyRevenue,
        monthlyExpenses: filteredExpenses.reduce((sum: number, e: any) => sum + (parseFloat(e.amount) || 0), 0),
        pendingPayments,
        cashBalance: filteredCashbook.reduce((sum: number, c: any) => sum + (parseFloat(c.amount) || 0), 0)
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
      // Set empty stats to prevent crashes
      setStats({
        monthlyRevenue: 0,
        monthlyExpenses: 0,
        pendingPayments: 0,
        cashBalance: 0
      })
    } finally {
      setLoading(false)
    }
  }

  return (
    <>
      <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Accountant Dashboard</h1>
          {(session?.user as any)?.location_name && (
            <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">Financial overview and quick actions</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6 mb-4 sm:mb-8">
        <StatCard title="Monthly Revenue" value={`₹${stats.monthlyRevenue.toLocaleString()}`} icon={DollarSign} color="green" />
        <StatCard title="Monthly Expenses" value={`₹${stats.monthlyExpenses.toLocaleString()}`} icon={TrendingUp} color="red" />
        <StatCard title="Pending Payments" value={stats.pendingPayments} icon={FileText} color="orange" />
        <StatCard title="Cash Balance" value={`₹${stats.cashBalance.toLocaleString()}`} icon={Package} color="blue" />
      </div>

      {/* Quick Actions & Recent Transactions */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
        <QuickActions router={router} />
        <RecentTransactions />
      </div>
      </div>
    </>
  )
}

function StatCard({ title, value, icon: Icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' }
  }
  const colors = colorMap[color] || colorMap.blue

  return (
    <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
      <div className={`absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10 h-full flex flex-col">
        <div className="flex items-start justify-between mb-3 sm:mb-4">
          <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">{title}</p>
          <div className="stat-icon flex-shrink-0" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-5 w-5 sm:h-6 sm:w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">{value}</div>
      </div>
    </div>
  )
}

function QuickActions({ router }: any) {
  return (
    <div className="glass-card-premium p-4 sm:p-6 h-full">
      <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-4 sm:mb-6">Quick Actions</h2>
      <div className="space-y-2 sm:space-y-3">
        <button onClick={() => router.push("/accountant/gym-expenses")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">Record Expense</span>
        </button>
        <button onClick={() => router.push("/accountant/cash-handover")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">Monthly Cash Book</span>
        </button>
        <button onClick={() => router.push("/accountant/pt-sessions")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">PT Sessions</span>
        </button>
        <button onClick={() => router.push("/accountant/gym-stock")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">Gym Stock</span>
        </button>
        <button onClick={() => router.push("/accountant/stock-overview")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">All Stocks</span>
        </button>
        <button onClick={() => router.push("/accountant/staff-documents")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">Staff Documents</span>
        </button>
        <button onClick={() => router.push("/accountant/pending-amount")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-xs sm:text-sm text-gray-900">Pending Amount (This Month)</span>
        </button>
      </div>
    </div>
  )
}

function RecentTransactions() {
  const { data: session } = useSession()
  const [transactions, setTransactions] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (session) {
      fetchRecentTransactions()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session])

  const fetchRecentTransactions = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch recent payments and expenses
      const [paymentsResponse, expensesResponse] = await Promise.all([
        paymentsApi.getAll({ ...locationParams, status: 'completed' }).catch(() => ({ data: [] })),
        accountantApi.getExpenses({ ...locationParams }).catch(() => ({ data: [] }))
      ])
      
      const payments = Array.isArray(paymentsResponse?.data) ? paymentsResponse.data : []
      const expenses = Array.isArray(expensesResponse?.data) ? expensesResponse.data : []
      
      const transactionsList: Array<{ desc: string; amount: string; type: string; timestamp: number }> = []
      
      // Add recent payments (income)
      payments.slice(0, 3).forEach((payment: any) => {
        const memberName = payment.member_name || payment.member?.name || 'Member'
        transactionsList.push({
          desc: `Membership Payment - ${memberName}`,
          amount: `₹${(payment.amount || 0).toLocaleString()}`,
          type: 'income',
          timestamp: new Date(payment.payment_date || payment.created_at || 0).getTime()
        })
      })
      
      // Add recent expenses
      expenses.slice(0, 2).forEach((expense: any) => {
        transactionsList.push({
          desc: expense.description || expense.category || 'Expense',
          amount: `₹${(expense.amount || 0).toLocaleString()}`,
          type: 'expense',
          timestamp: new Date(expense.expense_date || expense.created_at || 0).getTime()
        })
      })
      
      // Sort by timestamp and take most recent
      const sortedTransactions = transactionsList
        .sort((a, b) => b.timestamp - a.timestamp)
        .slice(0, 5)
      
      setTransactions(sortedTransactions)
    } catch (error: any) {
      console.error('Error fetching recent transactions:', error)
      setTransactions([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="glass-card-premium p-4 sm:p-6 h-full">
      <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-4 sm:mb-6">Recent Transactions</h2>
      {loading ? (
        <div className="flex justify-center items-center py-6 sm:py-8">
          <div className="animate-spin rounded-full h-8 w-8 sm:h-10 sm:w-10 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : transactions.length === 0 ? (
        <div className="text-center py-6 sm:py-8">
          <DollarSign className="h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mx-auto mb-3" />
          <p className="text-xs sm:text-sm text-gray-600 font-semibold">No recent transactions</p>
        </div>
      ) : (
        <div className="space-y-3 sm:space-y-4">
          {transactions.map((transaction, index) => (
            <TransactionItem 
              key={index}
              desc={transaction.desc} 
              amount={transaction.amount} 
              type={transaction.type} 
            />
          ))}
        </div>
      )}
    </div>
  )
}

function TransactionItem({ desc, amount, type }: any) {
  return (
    <div className="glass-card-subtle p-3 sm:p-4 flex items-center justify-between gap-2 sm:gap-3 hover:scale-[1.02] transition-transform">
      <div className="flex-1 min-w-0">
        <p className="text-xs sm:text-sm font-black text-gray-900 truncate break-words">{desc}</p>
        <p className="text-[10px] sm:text-xs text-gray-600 font-semibold mt-1">{type === "income" ? "Income" : "Expense"}</p>
      </div>
      <span className={`font-black text-base sm:text-lg flex-shrink-0 ${type === "income" ? "text-green-600" : "text-red-600"}`}>
        {type === "income" ? "+" : "-"}{amount}
      </span>
    </div>
  )
}
