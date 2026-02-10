"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi, membersApi } from "@/lib/services/api.service"
import { DollarSign, TrendingUp, Plus, Calendar, Filter } from "lucide-react"
import { format, startOfMonth, endOfMonth } from "date-fns"

export default function SalesTrackingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [sales, setSales] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'new-sales' | 'renewals' | 'nutrition-sales'>('new-sales')
  const [dateRange, setDateRange] = useState({
    start: format(startOfMonth(new Date()), 'yyyy-MM-dd'),
    end: format(endOfMonth(new Date()), 'yyyy-MM-dd')
  })
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    sale_type: "new", // new, renewal, nutrition
    member_id: "",
    amount: "",
    sale_date: format(new Date(), 'yyyy-MM-dd'),
    payment_method: "cash", // cash, card, upi, online
    notes: "",
    location_id: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [salesResponse, membersResponse] = await Promise.all([
        operationsApi.getSales({ dateFrom: dateRange.start, dateTo: dateRange.end, ...locationParams }),
        membersApi.getAll({ limit: 5000, page: 1 }) // Fetch all members (current: ~1834)
      ])
      let salesData = Array.isArray(salesResponse?.data) ? salesResponse.data : (Array.isArray(salesResponse) ? salesResponse : [])
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        salesData = salesData.filter((s: any) => !s.location_id || s.location_id === userLocationId)
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setSales(salesData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view sales data.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setSales([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, dateRange])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await operationsApi.createSale(payload)
      toast.success("Sale recorded successfully")
      setShowForm(false)
      setFormData({
        sale_type: "new",
        member_id: "",
        amount: "",
        sale_date: format(new Date(), 'yyyy-MM-dd'),
        payment_method: "cash",
        notes: "",
        location_id: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to record sales.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to record sale")
      }
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  const newSales = sales.filter((s: any) => s.sale_type === 'new' || !s.sale_type)
  const renewals = sales.filter((s: any) => s.sale_type === 'renewal')
  const nutritionSales = sales.filter((s: any) => s.sale_type === 'nutrition')

  const totalRevenue = sales.reduce((sum, sale) => sum + (parseFloat(sale.amount) || 0), 0)
  const newSalesRevenue = newSales.reduce((sum, sale) => sum + (parseFloat(sale.amount) || 0), 0)
  const renewalsRevenue = renewals.reduce((sum, sale) => sum + (parseFloat(sale.amount) || 0), 0)
  const nutritionRevenue = nutritionSales.reduce((sum, sale) => sum + (parseFloat(sale.amount) || 0), 0)

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Sales Tracking</h1>
            {userLocationName && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Track New Sales, Renewals, and Nutrition Sales
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
          Record Sale
        </button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <DollarSign className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">₹{totalRevenue.toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New Sales</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <TrendingUp className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">₹{newSalesRevenue.toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Renewals</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <TrendingUp className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3">₹{renewalsRevenue.toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-orange opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Nutrition Sales</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <TrendingUp className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3">₹{nutritionRevenue.toLocaleString()}</div>
          </div>
        </div>
      </div>

      {/* Date Range Filter */}
      <div className="glass-card-premium p-4 mb-6">
        <div className="flex items-center gap-4">
          <div className="flex items-center gap-2">
            <Calendar size={18} className="text-gray-600" />
            <span className="text-sm font-bold text-gray-900">Date Range:</span>
          </div>
          <input
            type="date"
            value={dateRange.start}
            onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
            className="glass-input px-4 py-2 rounded-xl font-medium"
          />
          <span className="text-gray-600 font-semibold">to</span>
          <input
            type="date"
            value={dateRange.end}
            onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
            className="glass-input px-4 py-2 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Record Sale Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Record Sale</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Sale Type *</label>
                <select
                  required
                  value={formData.sale_type}
                  onChange={(e) => setFormData({...formData, sale_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="new">New Sale</option>
                  <option value="renewal">Renewal</option>
                  <option value="nutrition">Nutrition Sale</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Amount *</label>
                <input
                  type="number"
                  required
                  step="0.01"
                  value={formData.amount}
                  onChange={(e) => setFormData({...formData, amount: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter amount"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Sale Date *</label>
                <input
                  type="date"
                  required
                  value={formData.sale_date}
                  onChange={(e) => setFormData({...formData, sale_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Payment Method *</label>
                <select
                  required
                  value={formData.payment_method}
                  onChange={(e) => setFormData({...formData, payment_method: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="cash">Cash</option>
                  <option value="card">Card</option>
                  <option value="upi">UPI</option>
                  <option value="online">Online</option>
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Sale notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Record Sale
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'new-sales', label: 'New Sales', count: newSales.length },
              { id: 'renewals', label: 'Renewals', count: renewals.length },
              { id: 'nutrition-sales', label: 'Nutrition Sales', count: nutritionSales.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  activeTab === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 glass-badge">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : (
            <>
              {activeTab === 'new-sales' && (
                <div>
                  {newSales.length === 0 ? (
                    <div className="text-center py-12">
                      <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
                      <h3 className="mt-2 text-sm font-black text-gray-900">No new sales</h3>
                    </div>
                  ) : (
                    <div className="space-y-4">
                      {newSales.map((sale: any) => (
                        <div key={sale.id || sale._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                          <div className="flex items-center justify-between">
                            <div>
                              <h3 className="font-black text-lg text-gray-900">{getMemberName(sale.member_id)}</h3>
                              <p className="text-sm text-gray-600 font-semibold">
                                {format(new Date(sale.sale_date || sale.created_at), 'MMM dd, yyyy')} • {sale.payment_method}
                              </p>
                            </div>
                            <div className="text-right">
                              <p className="text-2xl font-black text-gray-900">₹{parseFloat(sale.amount || 0).toLocaleString()}</p>
                            </div>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}

              {activeTab === 'renewals' && (
                <div>
                  {renewals.length === 0 ? (
                    <div className="text-center py-12">
                      <TrendingUp className="mx-auto h-12 w-12 text-gray-400" />
                      <h3 className="mt-2 text-sm font-black text-gray-900">No renewals</h3>
                    </div>
                  ) : (
                    <div className="space-y-4">
                      {renewals.map((sale: any) => (
                        <div key={sale.id || sale._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                          <div className="flex items-center justify-between">
                            <div>
                              <h3 className="font-black text-lg text-gray-900">{getMemberName(sale.member_id)}</h3>
                              <p className="text-sm text-gray-600 font-semibold">
                                {format(new Date(sale.sale_date || sale.created_at), 'MMM dd, yyyy')} • {sale.payment_method}
                              </p>
                            </div>
                            <div className="text-right">
                              <p className="text-2xl font-black text-gray-900">₹{parseFloat(sale.amount || 0).toLocaleString()}</p>
                            </div>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}

              {activeTab === 'nutrition-sales' && (
                <div>
                  {nutritionSales.length === 0 ? (
                    <div className="text-center py-12">
                      <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
                      <h3 className="mt-2 text-sm font-black text-gray-900">No nutrition sales</h3>
                    </div>
                  ) : (
                    <div className="space-y-4">
                      {nutritionSales.map((sale: any) => (
                        <div key={sale.id || sale._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                          <div className="flex items-center justify-between">
                            <div>
                              <h3 className="font-black text-lg text-gray-900">{getMemberName(sale.member_id)}</h3>
                              <p className="text-sm text-gray-600 font-semibold">
                                {format(new Date(sale.sale_date || sale.created_at), 'MMM dd, yyyy')} • {sale.payment_method}
                              </p>
                            </div>
                            <div className="text-right">
                              <p className="text-2xl font-black text-gray-900">₹{parseFloat(sale.amount || 0).toLocaleString()}</p>
                            </div>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  )
}

