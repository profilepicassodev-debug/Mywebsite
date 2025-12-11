"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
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
      const [expensesResponse, cashbookResponse] = await Promise.all([
        accountantApi.getExpenses(),
        accountantApi.getCashHandover()
      ])
      const expensesData = Array.isArray(expensesResponse?.data) ? expensesResponse.data : (Array.isArray(expensesResponse) ? expensesResponse : [])
      const cashbookData = Array.isArray(cashbookResponse?.data) ? cashbookResponse.data : (Array.isArray(cashbookResponse) ? cashbookResponse : [])
      
      setStats({
        monthlyRevenue: 250000, // TODO: Get from payments API
        monthlyExpenses: expensesData.reduce((sum: number, e: any) => sum + (e.amount || 0), 0),
        pendingPayments: 5, // TODO: Get from payments API
        cashBalance: cashbookData.reduce((sum: number, c: any) => sum + (c.amount || 0), 0)
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Accountant Dashboard</h1>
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
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Recent Transactions</h2>
      <div className="space-y-4">
        <TransactionItem desc="Membership Payment - John Doe" amount="₹5000" type="income" />
        <TransactionItem desc="Equipment Purchase" amount="₹15000" type="expense" />
        <TransactionItem desc="Monthly Subscription" amount="₹8000" type="income" />
      </div>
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
