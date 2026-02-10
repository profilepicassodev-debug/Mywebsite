"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi, usersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Target, Users, Calendar, TrendingUp, Plus } from "lucide-react"
import { format } from "date-fns"

export default function FrontOfficeTargetsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [targets, setTargets] = useState<any[]>([])
  const [frontDeskUsers, setFrontDeskUsers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [selectedPeriod, setSelectedPeriod] = useState<'monthly' | 'weekly' | 'quarterly' | 'yearly'>('monthly')
  const [selectedMonth, setSelectedMonth] = useState(new Date().getMonth() + 1)
  const [selectedYear, setSelectedYear] = useState(new Date().getFullYear())
  const [selectedWeek, setSelectedWeek] = useState(1)
  const [formData, setFormData] = useState({
    user_id: "",
    target_period: "monthly",
    target_year: new Date().getFullYear(),
    target_month: new Date().getMonth() + 1,
    target_week: 1,
    target_enquiries: "",
    target_registrations: "",
    target_conversions: "",
    target_revenue: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [targetsResponse, usersResponse] = await Promise.all([
        operationsApi.getFrontOfficeTargets({ 
          period_type: selectedPeriod, 
          month: selectedMonth, 
          year: selectedYear,
          week: selectedPeriod === 'weekly' ? selectedWeek : undefined,
          ...locationParams
        }),
        usersApi.getAll({ role: 'front_desk' })
      ])
      let targetsData = Array.isArray(targetsResponse?.data) ? targetsResponse.data : (Array.isArray(targetsResponse) ? targetsResponse : [])
      let usersData = Array.isArray(usersResponse?.data) ? usersResponse.data : (Array.isArray(usersResponse) ? usersResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        usersData = usersData.filter((u: any) => u.location_id === userLocationId)
        targetsData = targetsData.filter((t: any) => {
          const user = usersData.find((u: any) => (u.id || u._id) === t.user_id)
          return user !== undefined
        })
      }
      
      setTargets(targetsData)
      setFrontDeskUsers(usersData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view targets.')
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setTargets([])
      setFrontDeskUsers([])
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
  }, [session, status, router, selectedPeriod, selectedMonth, selectedYear, selectedWeek])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = {
        user_id: formData.user_id,
        target_period: formData.target_period,
        target_year: formData.target_year,
        target_month: formData.target_period !== 'weekly' ? formData.target_month : undefined,
        target_week: formData.target_period === 'weekly' ? formData.target_week : undefined,
        target_enquiries: parseInt(formData.target_enquiries) || 0,
        target_registrations: parseInt(formData.target_registrations) || 0,
        target_conversions: parseInt(formData.target_conversions) || 0,
        target_revenue: parseFloat(formData.target_revenue) || 0
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await operationsApi.createFrontOfficeTarget(payload)
      toast.success("Target created successfully")
      setShowForm(false)
      setFormData({
        user_id: "",
        target_period: "monthly",
        target_year: new Date().getFullYear(),
        target_month: new Date().getMonth() + 1,
        target_week: 1,
        target_enquiries: "",
        target_registrations: "",
        target_conversions: "",
        target_revenue: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create targets.')
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to create target")
      }
    }
  }

  const getUserName = (userId: string) => {
    const user = frontDeskUsers.find(u => (u.id || u._id) === userId)
    return user ? user.name || user.email : 'Unknown'
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Front Office Targets</h1>
            {userLocationName && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Set sales targets for Front Desk staff (Enquiries, Registrations, Conversions, Revenue)
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
          Set Target
        </button>
      </div>

      {/* Period Filter */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Period Type</label>
            <select
              value={selectedPeriod}
              onChange={(e) => {
                setSelectedPeriod(e.target.value as any)
                setFormData({...formData, target_period: e.target.value})
              }}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            >
              <option value="monthly">Monthly</option>
              <option value="weekly">Weekly</option>
              <option value="quarterly">Quarterly</option>
              <option value="yearly">Yearly</option>
            </select>
          </div>
          {selectedPeriod !== 'weekly' && (
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Month</label>
              <input
                type="number"
                min="1"
                max="12"
                value={selectedMonth}
                onChange={(e) => {
                  const month = parseInt(e.target.value)
                  setSelectedMonth(month)
                  setFormData({...formData, target_month: month})
                }}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>
          )}
          {selectedPeriod === 'weekly' && (
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Week</label>
              <input
                type="number"
                min="1"
                max="52"
                value={selectedWeek}
                onChange={(e) => {
                  const week = parseInt(e.target.value)
                  setSelectedWeek(week)
                  setFormData({...formData, target_week: week})
                }}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>
          )}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Year</label>
            <input
              type="number"
              min="2020"
              max="2100"
              value={selectedYear}
              onChange={(e) => {
                const year = parseInt(e.target.value)
                setSelectedYear(year)
                setFormData({...formData, target_year: year})
              }}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>
      </div>

      {/* New Target Form */}
      {showForm && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
          <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">Set Front Office Target</h2>
          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Front Desk User *</label>
                <select
                  required
                  value={formData.user_id}
                  onChange={(e) => setFormData({...formData, user_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select user</option>
                  {frontDeskUsers.map((user: any) => (
                    <option key={user.id || user._id} value={user.id || user._id}>
                      {user.name || user.email}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Target Enquiries *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.target_enquiries}
                  onChange={(e) => setFormData({...formData, target_enquiries: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter target enquiries"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Target Registrations *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.target_registrations}
                  onChange={(e) => setFormData({...formData, target_registrations: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter target registrations"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Target Conversions *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.target_conversions}
                  onChange={(e) => setFormData({...formData, target_conversions: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter target conversions"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Target Revenue (₹) *</label>
                <input
                  type="number"
                  required
                  min="0"
                  step="0.01"
                  value={formData.target_revenue}
                  onChange={(e) => setFormData({...formData, target_revenue: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter target revenue"
                />
              </div>
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Set Target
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

      {/* Targets List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : targets.length === 0 ? (
            <div className="text-center py-12">
              <Target className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No targets</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No front office targets set for this period
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {targets.map((target: any) => (
                <div key={target.id || target._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                        <Users size={24} className="text-[#3B82F6]" />
                      </div>
                      <div>
                        <h3 className="font-black text-lg text-gray-900">
                          {getUserName(target.user_id)}
                        </h3>
                        <p className="text-sm text-gray-600 font-semibold">
                          {target.target_period} • {target.target_month ? format(new Date(target.target_year, target.target_month - 1, 1), 'MMMM yyyy') : `${target.target_year}`}
                        </p>
                      </div>
                    </div>
                  </div>
                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Enquiries</p>
                      <p className="text-lg font-black text-gray-900">{target.target_enquiries || 0}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Registrations</p>
                      <p className="text-lg font-black text-gray-900">{target.target_registrations || 0}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Conversions</p>
                      <p className="text-lg font-black text-gray-900">{target.target_conversions || 0}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Revenue</p>
                      <p className="text-lg font-black text-gray-900">₹{(target.target_revenue || 0).toLocaleString()}</p>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

