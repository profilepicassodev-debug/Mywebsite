"use client"

import { useEffect, useState, useRef, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { cafeApi } from "@/lib/services/api.service"
import { ShoppingCart, Package, Users, DollarSign, Coffee } from "lucide-react"

export default function CafeDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    todayOrders: 0,
    pendingOrders: 0,
    lowStock: 0,
    todayRevenue: 0
  })
  const [loading, setLoading] = useState(true)
  const [recentOrders, setRecentOrders] = useState<any[]>([])
  const queryClient = useQueryClient()

  // Real-time data fetching with React Query
  const { data: dashboardData, isLoading: dashboardLoading, error: dashboardError } = useRealtimeQuery<{
    stats: {
      todayOrders: number;
      pendingOrders: number;
      lowStock: number;
      todayRevenue: number;
    };
    recentOrders: any[];
  }>(
    ['cafe-dashboard', session?.user?.location_id],
    async () => {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [ordersResponse, stockResponse] = await Promise.allSettled([
        cafeApi.getOrders(locationParams).catch(() => ({ data: [] })),
        cafeApi.getStock(locationParams).catch(() => ({ data: [] }))
      ])
      
      const ordersData = ordersResponse.status === 'fulfilled'
        ? (Array.isArray(ordersResponse.value?.data) ? ordersResponse.value.data : (Array.isArray(ordersResponse.value) ? ordersResponse.value : []))
        : []
      const stockData = stockResponse.status === 'fulfilled'
        ? (Array.isArray(stockResponse.value?.data) ? stockResponse.value.data : (Array.isArray(stockResponse.value) ? stockResponse.value : []))
        : []
      
      // Filter by location on client side as fallback
      let filteredOrders = ordersData
      let filteredStock = stockData
      
      if (userLocationId) {
        filteredOrders = ordersData.filter((o: any) => o.location_id === userLocationId)
        filteredStock = stockData.filter((s: any) => s.location_id === userLocationId)
      }
      
      const today = new Date().toISOString().split('T')[0]
      const todayOrders = filteredOrders.filter((o: any) => 
        (o.created_at?.startsWith(today) || o.createdAt?.startsWith(today) || o.order_time?.startsWith(today))
      )
      
      const sortedOrders = filteredOrders
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || a.order_time || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || b.order_time || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 5)
        .map((o: any) => ({
          order: o.items?.map((item: any) => item.name || item.item_name).join(" + ") || "Order",
          amount: `₹${o.total_amount || o.totalAmount || o.total || 0}`,
          status: o.status || "pending"
        }))
      
      return {
        stats: {
          todayOrders: todayOrders.length,
          pendingOrders: filteredOrders.filter((o: any) => o.status === "pending" || o.status === "Pending").length,
          lowStock: filteredStock.filter((s: any) => (s.quantity || 0) <= (s.reorder_level || s.reorderLevel || 0)).length,
          todayRevenue: todayOrders.reduce((sum: number, o: any) => sum + (o.total_amount || o.totalAmount || o.total || 0), 0)
        },
        recentOrders: sortedOrders
      };
    },
    {}
  )

  // Update local state when query data changes
  useEffect(() => {
    if (dashboardData) {
      setStats(dashboardData.stats)
      setRecentOrders(dashboardData.recentOrders)
    }
  }, [dashboardData])

  // Set loading state
  useEffect(() => {
    setLoading(dashboardLoading)
  }, [dashboardLoading])

  // Handle errors
  useEffect(() => {
    if (dashboardError) {
      const error: any = dashboardError
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
      }
    }
  }, [dashboardError])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
  }, [status, session, router])

  const userLocationName = (session?.user as any)?.location_name

  return (
      <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6 space-y-6">
      {/* Header */}
      <div className="mb-6 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-3 sm:gap-4 mb-3">
          <div className="h-12 w-12 sm:h-14 sm:w-14 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
            <Coffee className="h-6 w-6 sm:h-7 sm:w-7 text-white" />
          </div>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Cafe Dashboard</h1>
            {userLocationName && (
              <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1 truncate">
                Location: {userLocationName}
              </p>
            )}
          </div>
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">Orders, stock, and revenue overview</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6 mb-6 sm:mb-8">
        <StatCard title="Today's Orders" value={stats.todayOrders} icon={ShoppingCart} color="blue" />
        <StatCard title="Pending Orders" value={stats.pendingOrders} icon={Package} color="orange" />
        <StatCard title="Low Stock Items" value={stats.lowStock} icon={Package} color="red" />
        <StatCard title="Today's Revenue" value={`₹${stats.todayRevenue.toLocaleString()}`} icon={DollarSign} color="green" />
      </div>

      {/* Quick Actions & Recent Orders */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
        <QuickActions router={router} />
        <RecentOrders orders={recentOrders} loading={loading} />
      </div>
      </div>
  )
}

function StatCard({ title, value, icon: Icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' }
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
        <button onClick={() => router.push("/cafe/orders")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-sm sm:text-base text-gray-900 block truncate">Manage Orders</span>
        </button>
        <button onClick={() => router.push("/cafe/menu")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-sm sm:text-base text-gray-900 block truncate">Menu Management</span>
        </button>
        <button onClick={() => router.push("/cafe/stock")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-sm sm:text-base text-gray-900 block truncate">Stock Management</span>
        </button>
        <button onClick={() => router.push("/cafe/monthly-audit")} className="action-card-premium w-full text-left p-3 sm:p-4">
          <span className="font-bold text-sm sm:text-base text-gray-900 block truncate">Monthly Audit</span>
        </button>
      </div>
    </div>
  )
}

function RecentOrders({ orders, loading }: { orders: any[], loading: boolean }) {
  return (
    <div className="glass-card-premium p-4 sm:p-6 h-full">
      <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-4 sm:mb-6">Recent Orders</h2>
      {loading ? (
        <div className="flex justify-center items-center py-8 sm:py-12">
          <div className="animate-spin rounded-full h-8 w-8 sm:h-10 sm:w-10 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : orders.length === 0 ? (
        <div className="text-center py-8 sm:py-12">
          <Package className="h-12 w-12 sm:h-16 sm:w-16 text-gray-400 mx-auto mb-3" />
          <p className="text-sm sm:text-base text-gray-600 font-semibold">No recent orders</p>
          <p className="text-xs sm:text-sm text-gray-500 mt-1">Orders will appear here once placed</p>
        </div>
      ) : (
        <div className="space-y-3 sm:space-y-4">
          {orders.map((order, index) => (
            <OrderItem key={index} order={order.order} amount={order.amount} status={order.status} />
          ))}
        </div>
      )}
    </div>
  )
}

function OrderItem({ order, amount, status }: any) {
  const statusColors: Record<string, { bg: string; text: string; border: string }> = {
    Completed: { bg: "bg-green-100", text: "text-green-800", border: "border-green-200" },
    Preparing: { bg: "bg-[#87CEEB]/20", text: "text-[#87CEEB]", border: "border-[#87CEEB]/30" },
    Pending: { bg: "bg-yellow-100", text: "text-yellow-800", border: "border-yellow-200" }
  }
  const colors = statusColors[status as keyof typeof statusColors] || statusColors.Pending

  return (
    <div className="glass-card-subtle p-3 sm:p-4 flex items-center justify-between gap-3 hover:scale-[1.02] transition-transform">
      <div className="flex-1 min-w-0">
        <p className="text-sm sm:text-base font-black text-gray-900 truncate">{order || 'Order'}</p>
        <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1">{amount}</p>
      </div>
      <span className={`px-2 sm:px-3 py-1 sm:py-1.5 rounded-lg sm:rounded-xl text-xs font-bold border-2 whitespace-nowrap flex-shrink-0 ${colors.bg} ${colors.text} ${colors.border}`}>
        {status}
      </span>
    </div>
  )
}
