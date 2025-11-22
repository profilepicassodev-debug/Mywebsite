"use client"

import { useEffect, useState } from "react"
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

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "accountant") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Accountant Dashboard</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="Monthly Revenue" value={`₹${stats.monthlyRevenue.toLocaleString()}`} icon={<DollarSign />} color="green" />
          <StatCard title="Monthly Expenses" value={`₹${stats.monthlyExpenses.toLocaleString()}`} icon={<TrendingUp />} color="red" />
          <StatCard title="Pending Payments" value={stats.pendingPayments} icon={<FileText />} color="orange" />
          <StatCard title="Cash Balance" value={`₹${stats.cashBalance.toLocaleString()}`} icon={<Package />} color="blue" />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <RecentTransactions />
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    green: "bg-green-500",
    red: "bg-red-500",
    orange: "bg-orange-500",
    blue: "bg-blue-500"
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

function QuickActions({ router }: any) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Quick Actions</h2>
      <div className="space-y-3">
        <button onClick={() => router.push("/accountant/expenses")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Record Expense
        </button>
        <button onClick={() => router.push("/accountant/cash-book")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Monthly Cash Book
        </button>
        <button onClick={() => router.push("/accountant/pt-sessions")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          PT Sessions
        </button>
        <button onClick={() => router.push("/accountant/gym-stock")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Gym Stock
        </button>
      </div>
    </div>
  )
}

function RecentTransactions() {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Recent Transactions</h2>
      <div className="space-y-3">
        <TransactionItem desc="Membership Payment - John Doe" amount="₹5000" type="income" />
        <TransactionItem desc="Equipment Purchase" amount="₹15000" type="expense" />
        <TransactionItem desc="PT Session Payment" amount="₹2000" type="income" />
        <TransactionItem desc="Electricity Bill" amount="₹8000" type="expense" />
      </div>
    </div>
  )
}

function TransactionItem({ desc, amount, type }: any) {
  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <div>
        <p className="text-sm font-medium">{desc}</p>
        <p className="text-xs text-gray-500">{type === "income" ? "Income" : "Expense"}</p>
      </div>
      <span className={`font-semibold ${type === "income" ? "text-green-600" : "text-red-600"}`}>
        {type === "income" ? "+" : "-"}{amount}
      </span>
    </div>
  )
}
