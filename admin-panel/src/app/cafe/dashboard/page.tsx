"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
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
  const [recentOrders, setRecentOrders] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    // Only run once when component mounts or when status changes from loading to authenticated
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    // If we've already checked, don't check again unless status changed
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
      router.push("/login")
      }
      return
    }
    
    // Only fetch stats once when authenticated
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
    fetchStats()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status, not session or router

  const fetchStats = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (if not superadmin)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [ordersResponse, stockResponse] = await Promise.all([
        cafeApi.getOrders(locationParams).catch(() => ({ data: [] })),
        cafeApi.getStock(locationParams).catch(() => ({ data: [] }))
      ])
      
      const ordersData = Array.isArray(ordersResponse?.data) ? ordersResponse.data : (Array.isArray(ordersResponse) ? ordersResponse : [])
      const stockData = Array.isArray(stockResponse?.data) ? stockResponse.data : (Array.isArray(stockResponse) ? stockResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      const todayOrders = ordersData.filter((o: any) => 
        (o.created_at?.startsWith(today) || o.createdAt?.startsWith(today) || o.order_time?.startsWith(today))
      )
      
      // Get recent orders (last 5)
      const sortedOrders = ordersData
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
      
      setRecentOrders(sortedOrders)
      
      setStats({
        todayOrders: todayOrders.length,
        pendingOrders: ordersData.filter((o: any) => o.status === "pending" || o.status === "Pending").length,
        lowStock: stockData.filter((s: any) => (s.quantity || 0) <= (s.reorder_level || s.reorderLevel || 0)).length,
        todayRevenue: todayOrders.reduce((sum: number, o: any) => sum + (o.total_amount || o.totalAmount || o.total || 0), 0)
      })
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
      }
      setRecentOrders([])
    } finally {
      setLoading(false)
    }
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
            <Coffee className="h-5 w-5 text-white" />
          </div>
          <div>
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Cafe Dashboard</h1>
            {userLocationName && (
              <p className="text-sm text-gray-600 font-semibold mt-1">
                Location: {userLocationName}
              </p>
            )}
          </div>
        </div>
        <p className="text-base text-gray-600 font-semibold">Orders, stock, and revenue overview</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="Today's Orders" value={stats.todayOrders} icon={ShoppingCart} color="blue" />
        <StatCard title="Pending Orders" value={stats.pendingOrders} icon={Package} color="orange" />
        <StatCard title="Low Stock Items" value={stats.lowStock} icon={Package} color="red" />
        <StatCard title="Today's Revenue" value={`₹${stats.todayRevenue}`} icon={DollarSign} color="green" />
      </div>

      {/* Quick Actions & Recent Orders */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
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
        <button onClick={() => router.push("/cafe/orders")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Manage Orders</span>
        </button>
        <button onClick={() => router.push("/cafe/menu")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Menu Management</span>
        </button>
        <button onClick={() => router.push("/cafe/stock")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Stock Management</span>
        </button>
        <button onClick={() => router.push("/cafe/monthly-audit")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Monthly Audit</span>
        </button>
      </div>
    </div>
  )
}

function RecentOrders({ orders, loading }: { orders: any[], loading: boolean }) {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Recent Orders</h2>
      {loading ? (
        <div className="flex justify-center items-center py-8">
          <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : orders.length === 0 ? (
        <div className="text-center py-8">
          <p className="text-gray-600 font-semibold">No recent orders</p>
        </div>
      ) : (
        <div className="space-y-4">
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
    <div className="glass-card-premium p-4 flex items-center justify-between">
      <div>
        <p className="text-sm font-black text-gray-900">{order}</p>
        <p className="text-xs text-gray-600 font-semibold mt-1">{amount}</p>
      </div>
      <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${colors.bg} ${colors.text} ${colors.border}`}>
        {status}
      </span>
    </div>
  )
}
