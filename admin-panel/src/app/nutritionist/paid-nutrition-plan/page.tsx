"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { DollarSign, User, Calendar, Plus, CheckCircle, Clock } from "lucide-react"
import { format } from "date-fns"

export default function PaidNutritionPlanPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [plans, setPlans] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    plan_type: "bc_nutrition", // bc_nutrition, bc_only, nutrition_only
    amount: "",
    payment_status: "pending", // pending, paid, partial
    payment_method: "cash", // cash, card, upi, online
    bc_date: format(new Date(), 'yyyy-MM-dd'),
    nutrition_date: format(new Date(), 'yyyy-MM-dd'),
    notes: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [plansResponse, membersResponse] = await Promise.all([
        nutritionistApi.getPaidNutritionPlans(locationParams),
        membersApi.getAll(locationParams)
      ])
      let plansData = Array.isArray(plansResponse?.data) ? plansResponse.data : (Array.isArray(plansResponse) ? plansResponse : [])
      let membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        plansData = plansData.filter((p: any) => p.location_id === userLocationId)
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setPlans(plansData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setPlans([])
      setMembers([])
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
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await nutritionistApi.createPaidNutritionPlan(payload)
      toast.success("Paid nutrition plan created successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        plan_type: "bc_nutrition",
        amount: "",
        payment_status: "pending",
        payment_method: "cash",
        bc_date: format(new Date(), 'yyyy-MM-dd'),
        nutrition_date: format(new Date(), 'yyyy-MM-dd'),
        notes: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create plan")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  const totalRevenue = plans
    .filter((p: any) => p.payment_status === 'paid')
    .reduce((sum, p) => sum + (parseFloat(p.amount) || 0), 0)

  const pendingPayments = plans.filter((p: any) => p.payment_status === 'pending' || p.payment_status === 'partial')

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Paid BC & Nutrition Plans</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage paid BC & Nutrition Counselling plans for basic members
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Create Paid Plan
        </button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Plans</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <User className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="stat-number mb-3">{plans.length}</div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Pending Payments</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <Clock className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
            <div className="stat-number mb-3">{pendingPayments.length}</div>
          </div>
        </div>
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
      </div>

      {/* Create Plan Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Create Paid Plan</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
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
                <label className="block text-sm font-bold text-gray-900 mb-2">Plan Type *</label>
                <select
                  required
                  value={formData.plan_type}
                  onChange={(e) => setFormData({...formData, plan_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="bc_nutrition">BC & Nutrition</option>
                  <option value="bc_only">BC Only</option>
                  <option value="nutrition_only">Nutrition Only</option>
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
                <label className="block text-sm font-bold text-gray-900 mb-2">Payment Status *</label>
                <select
                  required
                  value={formData.payment_status}
                  onChange={(e) => setFormData({...formData, payment_status: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="pending">Pending</option>
                  <option value="paid">Paid</option>
                  <option value="partial">Partial</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Payment Method</label>
                <select
                  value={formData.payment_method}
                  onChange={(e) => setFormData({...formData, payment_method: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="cash">Cash</option>
                  <option value="card">Card</option>
                  <option value="upi">UPI</option>
                  <option value="online">Online</option>
                </select>
              </div>
              {formData.plan_type !== 'nutrition_only' && (
                <div>
                  <label className="block text-sm font-bold text-white mb-2">BC Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.bc_date}
                    onChange={(e) => setFormData({...formData, bc_date: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
              )}
              {formData.plan_type !== 'bc_only' && (
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Nutrition Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.nutrition_date}
                    onChange={(e) => setFormData({...formData, nutrition_date: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Additional notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Plan
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Plans List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : plans.length === 0 ? (
            <div className="text-center py-12">
              <DollarSign className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No paid plans</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No paid BC & Nutrition plans found
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {plans.map((plan: any) => (
                <div key={plan.id || plan._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                          <DollarSign size={24} className="text-[#8B5CF6]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">
                            {getMemberName(plan.member_id || plan.memberId)}
                          </h3>
                          <p className="text-sm text-white/70 font-semibold">
                            {plan.plan_type === 'bc_nutrition' ? 'BC & Nutrition' : 
                             plan.plan_type === 'bc_only' ? 'BC Only' : 'Nutrition Only'}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                        <span className="text-white font-bold">₹{parseFloat(plan.amount || 0).toLocaleString()}</span>
                        <span className={`glass-badge ${
                          plan.payment_status === 'paid' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                          plan.payment_status === 'partial' ? 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30' :
                          'bg-red-500/20 text-red-400 border-red-500/30'
                        }`}>
                          {plan.payment_status}
                        </span>
                        {plan.payment_method && (
                          <span className="text-white/70 font-semibold">• {plan.payment_method}</span>
                        )}
                        {plan.bc_date && (
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Calendar size={14} />
                            BC: {format(new Date(plan.bc_date), 'MMM dd, yyyy')}
                          </span>
                        )}
                        {plan.nutrition_date && (
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Calendar size={14} />
                            Nutrition: {format(new Date(plan.nutrition_date), 'MMM dd, yyyy')}
                          </span>
                        )}
                      </div>
                      {plan.notes && (
                        <p className="mt-2 text-sm text-white/70 font-semibold">{plan.notes}</p>
                      )}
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

