"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { ShoppingCart, Package, Users, DollarSign } from "lucide-react"

export default function CafeDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    todayOrders: 0,
    pendingOrders: 0,
    lowStock: 0,
    todayRevenue: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "cafe") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [ordersResponse, stockResponse] = await Promise.all([
        cafeApi.getOrders(),
        cafeApi.getStock()
      ])
      
      const ordersData = Array.isArray(ordersResponse?.data) ? ordersResponse.data : (Array.isArray(ordersResponse) ? ordersResponse : [])
      const stockData = Array.isArray(stockResponse?.data) ? stockResponse.data : (Array.isArray(stockResponse) ? stockResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      const todayOrders = ordersData.filter((o: any) => o.created_at?.startsWith(today) || o.createdAt?.startsWith(today))
      
      setStats({
        todayOrders: todayOrders.length,
        pendingOrders: ordersData.filter((o: any) => o.status === "pending").length,
        lowStock: stockData.filter((s: any) => (s.quantity || 0) <= (s.reorder_level || s.reorderLevel || 0)).length,
        todayRevenue: todayOrders.reduce((sum: number, o: any) => sum + (o.total_amount || o.totalAmount || 0), 0)
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Cafe Dashboard</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="Today's Orders" value={stats.todayOrders} icon={<ShoppingCart />} color="blue" />
          <StatCard title="Pending Orders" value={stats.pendingOrders} icon={<Package />} color="orange" />
          <StatCard title="Low Stock Items" value={stats.lowStock} icon={<Package />} color="red" />
          <StatCard title="Today's Revenue" value={`₹${stats.todayRevenue}`} icon={<DollarSign />} color="green" />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <RecentOrders />
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-blue-500",
    orange: "bg-orange-500",
    red: "bg-red-500",
    green: "bg-green-500"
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
        <button onClick={() => router.push("/cafe/orders")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Manage Orders
        </button>
        <button onClick={() => router.push("/cafe/menu")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Menu Management
        </button>
        <button onClick={() => router.push("/cafe/stock")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Stock Management
        </button>
        <button onClick={() => router.push("/cafe/audit")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Monthly Audit
        </button>
      </div>
    </div>
  )
}

function RecentOrders() {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Recent Orders</h2>
      <div className="space-y-3">
        <OrderItem order="Protein Shake + Sandwich" amount="₹250" status="Completed" />
        <OrderItem order="Green Tea + Salad" amount="₹180" status="Preparing" />
        <OrderItem order="Coffee + Brownie" amount="₹150" status="Pending" />
        <OrderItem order="Smoothie Bowl" amount="₹220" status="Completed" />
      </div>
    </div>
  )
}

function OrderItem({ order, amount, status }: any) {
  const statusColors = {
    Completed: "text-green-600 bg-green-100",
    Preparing: "text-blue-600 bg-blue-100",
    Pending: "text-orange-600 bg-orange-100"
  }

  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <div>
        <p className="text-sm font-medium">{order}</p>
        <p className="text-xs text-gray-500">{amount}</p>
      </div>
      <span className={`px-2 py-1 rounded-full text-xs ${statusColors[status as keyof typeof statusColors]}`}>
        {status}
      </span>
    </div>
  )
}
