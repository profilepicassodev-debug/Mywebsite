"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { PageContainer, PageHeader, Section } from "@/components/layout/PageContainer"
import { GlassButton } from "@/components/ui/GlassButton"
import { ShoppingCart, Plus, Package, Truck, CheckCircle, Clock } from "lucide-react"
import { format } from "date-fns"

export default function SupplementOrderFormPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [orders, setOrders] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    supplement_name: "",
    quantity: "",
    unit: "",
    supplier: "",
    priority: "medium",
    order_date: format(new Date(), 'yyyy-MM-dd'),
    expected_delivery_date: "",
    notes: ""
  })

  const fetchOrders = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Using supplements API - adjust endpoint as needed
      const response = await nutritionistApi.getSupplementStock(locationParams)
      // Extract orders from response or use separate endpoint
      let ordersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      ordersData = ordersData.filter((item: any) => item.order_date || item.type === 'order')
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        ordersData = ordersData.filter((o: any) => o.location_id === userLocationId)
      }
      
      setOrders(ordersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch orders")
      setOrders([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchOrders()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = {
        ...formData,
        quantity: parseInt(formData.quantity) || 0,
        type: 'order',
        status: 'pending'
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      // Create supplement order - adjust API call as needed
      await nutritionistApi.createSupplementStock(payload)
      toast.success("Supplement order created successfully")
      setShowForm(false)
      setFormData({
        supplement_name: "",
        quantity: "",
        unit: "",
        supplier: "",
        priority: "medium",
        order_date: format(new Date(), 'yyyy-MM-dd'),
        expected_delivery_date: "",
        notes: ""
      })
      fetchOrders()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create order")
    }
  }

  const stats = {
    pending: orders.filter((o: any) => o.status === 'pending').length,
    completed: orders.filter((o: any) => o.status === 'completed').length
  }

  return (
    <PageContainer
      title="Supplement Order Form"
      subtitle="Manage supplement orders and track deliveries"
      actions={
        <GlassButton onClick={() => setShowForm(!showForm)}>
          <Plus className="h-4 w-4 mr-2" />
          {showForm ? 'Cancel' : 'New Order'}
        </GlassButton>
      }
    >
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4 mb-4 sm:mb-6">
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Pending</p>
              <p className="text-2xl font-bold text-white">{stats.pending}</p>
            </div>
            <Clock className="h-8 w-8 text-yellow-400" />
          </div>
        </div>
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Completed</p>
              <p className="text-2xl font-bold text-white">{stats.completed}</p>
            </div>
            <CheckCircle className="h-8 w-8 text-green-400" />
          </div>
        </div>
      </div>

      {showForm && (
        <Section className="mb-6">
          <div className="glass-card-strong p-6">
            <h2 className="text-xl font-bold text-white mb-4">New Order</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Supplement Name *</label>
                <input
                  type="text"
                  required
                  value={formData.supplement_name}
                  onChange={(e) => setFormData({...formData, supplement_name: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  placeholder="Enter supplement name"
                />
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Quantity *</label>
                  <input
                    type="number"
                    required
                    value={formData.quantity}
                    onChange={(e) => setFormData({...formData, quantity: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                    placeholder="Enter quantity"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Unit</label>
                  <input
                    type="text"
                    value={formData.unit}
                    onChange={(e) => setFormData({...formData, unit: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                    placeholder="e.g., bottles, boxes"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Supplier *</label>
                <input
                  type="text"
                  required
                  value={formData.supplier}
                  onChange={(e) => setFormData({...formData, supplier: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  placeholder="Enter supplier name"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Priority</label>
                <select
                  value={formData.priority}
                  onChange={(e) => setFormData({...formData, priority: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                >
                  <option value="low">Low</option>
                  <option value="medium">Medium</option>
                  <option value="high">High</option>
                </select>
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Order Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.order_date}
                    onChange={(e) => setFormData({...formData, order_date: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Expected Delivery Date</label>
                  <input
                    type="date"
                    value={formData.expected_delivery_date}
                    onChange={(e) => setFormData({...formData, expected_delivery_date: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  rows={3}
                  placeholder="Enter notes"
                />
              </div>
              <div className="flex gap-3">
                <GlassButton type="submit">Submit Order</GlassButton>
                <GlassButton type="button" variant="secondary" onClick={() => setShowForm(false)}>
                  Cancel
                </GlassButton>
              </div>
            </form>
          </div>
        </Section>
      )}

      <Section title="Orders">
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-white"></div>
          </div>
        ) : orders.length === 0 ? (
          <div className="glass-card-strong p-12 text-center">
            <ShoppingCart className="h-16 w-16 mx-auto mb-4 text-white/50" />
            <p className="text-white/70">No orders found</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {orders.map((order: any) => (
              <div key={order.id || order._id} className="glass-card-strong p-6">
                <div className="flex items-start justify-between">
                  <div className="flex items-start space-x-4">
                    <div className="p-3 bg-green-400/20 rounded-xl">
                      <Package className="h-6 w-6 text-green-400" />
                    </div>
                    <div>
                      <h3 className="text-lg font-bold text-white mb-1">
                        {order.supplement_name || order.name}
                      </h3>
                      <p className="text-sm text-white/70 mb-2">
                        {order.quantity} {order.unit}
                      </p>
                      <div className="flex flex-wrap gap-4 text-sm">
                        <span className="text-white/80">Supplier: {order.supplier || 'N/A'}</span>
                        <span className="text-white/80">
                          Order Date: {order.order_date ? format(new Date(order.order_date), 'dd MMM yyyy') : 'N/A'}
                        </span>
                        {order.expected_delivery_date && (
                          <span className="text-white/80 flex items-center">
                            <Truck className="h-4 w-4 mr-1" />
                            Expected: {format(new Date(order.expected_delivery_date), 'dd MMM yyyy')}
                          </span>
                        )}
                      </div>
                      {order.notes && (
                        <p className="text-sm text-white/70 mt-2">{order.notes}</p>
                      )}
                    </div>
                  </div>
                  <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                    order.status === 'completed'
                      ? 'bg-green-400/20 text-green-400'
                      : order.status === 'cancelled'
                      ? 'bg-red-400/20 text-red-400'
                      : 'bg-yellow-400/20 text-yellow-400'
                  }`}>
                    {order.status?.toUpperCase() || 'PENDING'}
                  </span>
                </div>
              </div>
            ))}
          </div>
        )}
      </Section>
    </PageContainer>
  )
}

