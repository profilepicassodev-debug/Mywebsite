"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi, paymentsApi } from "@/lib/services/api.service"
import { DollarSign, FileText, Package, TrendingUp } from "lucide-react"
import { DashboardLoader } from "@/components/dashboard-loader"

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
    <DashboardLoader isLoading={loading}>
      <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Accountant Dashboard</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">Financial overview and quick actions</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="Monthly Revenue" value={`₹${stats.monthlyRevenue.toLocaleString()}`} icon={DollarSign} color="green" />
        <StatCard title="Monthly Expenses" value={`₹${stats.monthlyExpenses.toLocaleString()}`} icon={TrendingUp} color="red" />
        <StatCard title="Pending Payments" value={stats.pendingPayments} icon={FileText} color="orange" />
        <StatCard title="Cash Balance" value={`₹${stats.cashBalance.toLocaleString()}`} icon={Package} color="blue" />
      </div>

      {/* Quick Actions & Recent Transactions */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
        <RecentTransactions />
      </div>
      </div>
    </DashboardLoader>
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
    <div className="stat-card-premium group">
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between mb-4">
          <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{title}</p>
          <div className="stat-icon" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-6 w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number mb-3">{value}</div>
      </div>
    </div>
  )
}

function QuickActions({ router }: any) {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
      <div className="space-y-3">
        <button onClick={() => router.push("/accountant/expenses")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Record Expense</span>
        </button>
        <button onClick={() => router.push("/accountant/cash-handover")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Monthly Cash Book</span>
        </button>
        <button onClick={() => router.push("/accountant/pt-sessions")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">PT Sessions</span>
        </button>
        <button onClick={() => router.push("/accountant/gym-stock")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Gym Stock</span>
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
    fetchRecentTransactions()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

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
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Recent Transactions</h2>
      {loading ? (
        <div className="flex justify-center items-center py-8">
          <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : transactions.length === 0 ? (
        <div className="text-center py-8">
          <p className="text-gray-600 font-semibold text-sm">No recent transactions</p>
        </div>
      ) : (
        <div className="space-y-4">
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
    <div className="glass-card-premium p-4 flex items-center justify-between">
      <div>
        <p className="text-sm font-black text-gray-900">{desc}</p>
        <p className="text-xs text-gray-600 font-semibold mt-1">{type === "income" ? "Income" : "Expense"}</p>
      </div>
      <span className={`font-black text-lg ${type === "income" ? "text-green-600" : "text-red-600"}`}>
        {type === "income" ? "+" : "-"}{amount}
      </span>
    </div>
  )
}
