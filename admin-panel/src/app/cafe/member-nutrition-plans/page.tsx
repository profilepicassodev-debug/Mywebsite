"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi, membersApi, nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Utensils, User, Phone, Mail, Calendar, Search, Plus, CheckCircle, X } from "lucide-react"
import { format } from "date-fns"

export default function MemberNutritionPlansPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [plans, setPlans] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [availablePlans, setAvailablePlans] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [showAssignModal, setShowAssignModal] = useState(false)
  const [selectedMember, setSelectedMember] = useState<string>("")
  const [selectedPlan, setSelectedPlan] = useState<string>("")
  const [assigning, setAssigning] = useState(false)

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}

      const [plansResponse, membersResponse, nutritionPlansResponse] = await Promise.all([
        cafeApi.getMemberNutritionPlans(locationParams).catch(() => ({ data: [] })),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }).catch(() => ({ data: [] })),
        nutritionistApi.getNutritionPlans().catch(() => ({ data: [] }))
      ])

      let plansData: any[] = []
      if (Array.isArray(plansResponse?.data)) {
        plansData = plansResponse.data
      } else if (Array.isArray(plansResponse)) {
        plansData = plansResponse
      }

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

      let nutritionPlansData: any[] = []
      if (Array.isArray(nutritionPlansResponse?.data)) {
        nutritionPlansData = nutritionPlansResponse.data
      } else if (Array.isArray(nutritionPlansResponse)) {
        nutritionPlansData = nutritionPlansResponse
      }

      setPlans(plansData)
      setMembers(membersData)
      setAvailablePlans(nutritionPlansData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setPlans([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleAssign = async () => {
    if (!selectedMember || !selectedPlan) {
      toast.error("Please select both member and plan")
      return
    }

    try {
      setAssigning(true)
      await cafeApi.assignNutritionPlan({
        member_id: selectedMember,
        plan_id: selectedPlan
      })
      toast.success("Nutrition plan assigned successfully")
      setShowAssignModal(false)
      setSelectedMember("")
      setSelectedPlan("")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign plan")
    } finally {
      setAssigning(false)
    }
  }

  const filteredPlans = plans.filter((plan) => {
    if (!searchTerm) return true
    const memberName = (plan.member_name || '').toLowerCase()
    const planName = (plan.name || plan.plan_name || '').toLowerCase()
    return memberName.includes(searchTerm.toLowerCase()) || planName.includes(searchTerm.toLowerCase())
  })

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-4 mb-2">
          <div className="flex flex-col sm:flex-row items-start sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Member Nutrition Plans</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
          <button
            onClick={() => setShowAssignModal(true)}
            className="btn-glass-premium flex items-center justify-center gap-1.5 sm:gap-2 px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl font-bold text-gray-900 hover:scale-105 transition-transform text-xs sm:text-sm w-full sm:w-auto"
          >
            <Plus size={16} className="sm:hidden" />
            <Plus size={18} className="hidden sm:block" />
            <span>Assign Plan</span>
          </button>
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View and manage nutrition plans assigned to members
        </p>
      </div>

      {/* Search */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 sm:h-5 sm:w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search by member name or plan name..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-9 sm:pl-10 pr-3 sm:pr-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
          />
        </div>
      </div>

      {/* Plans List */}
      {loading ? (
        <div className="flex justify-center items-center h-48 sm:h-64">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : filteredPlans.length === 0 ? (
        <div className="glass-card-premium p-8 sm:p-12 text-center">
          <Utensils className="h-12 w-12 sm:h-16 sm:w-16 text-gray-400 mx-auto mb-3 sm:mb-4" />
          <p className="text-sm sm:text-base text-gray-600 font-semibold">No nutrition plans found</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          {filteredPlans.map((plan: any) => (
            <div
              key={plan.id || plan._id}
              className="glass-card-premium p-4 sm:p-6 hover:scale-[1.02] transition-transform cursor-pointer"
            >
              <div className="flex items-start justify-between mb-3 sm:mb-4 gap-2">
                <div className="flex items-center gap-2 sm:gap-3 flex-1 min-w-0">
                  <div className="p-2 sm:p-3 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 flex-shrink-0">
                    <Utensils className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <h3 className="font-bold text-gray-900 text-base sm:text-lg truncate">{plan.member_name || 'Unknown Member'}</h3>
                    <p className="text-xs sm:text-sm text-gray-600 truncate">{plan.name || plan.plan_name || 'Nutrition Plan'}</p>
                  </div>
                </div>
                <span className={`px-2 sm:px-3 py-0.5 sm:py-1 rounded-full text-[10px] sm:text-xs font-bold whitespace-nowrap flex-shrink-0 ${
                  plan.status === 'active' ? 'bg-green-100 text-green-700' :
                  plan.status === 'pending' ? 'bg-orange-100 text-orange-700' :
                  'bg-gray-100 text-gray-700'
                }`}>
                  {plan.status || 'active'}
                </span>
              </div>
              
              {plan.member_phone && (
                <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm text-gray-600 mb-2">
                  <Phone size={12} className="sm:hidden" />
                  <Phone size={14} className="hidden sm:block" />
                  <span className="truncate">{plan.member_phone}</span>
                </div>
              )}
              
              {plan.created_at && (
                <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm text-gray-600">
                  <Calendar size={12} className="sm:hidden" />
                  <Calendar size={14} className="hidden sm:block" />
                  <span className="truncate">Assigned: {format(new Date(plan.created_at), 'MMM dd, yyyy')}</span>
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {/* Assign Modal */}
      {showAssignModal && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
          <div className="glass-card-premium p-4 sm:p-6 max-w-md w-full max-h-[90vh] overflow-y-auto">
            <div className="flex items-center justify-between mb-4 sm:mb-6">
              <h2 className="text-lg sm:text-2xl font-black text-gray-900">Assign Nutrition Plan</h2>
              <button
                onClick={() => {
                  setShowAssignModal(false)
                  setSelectedMember("")
                  setSelectedPlan("")
                }}
                className="text-gray-600 hover:text-gray-900 p-1"
              >
                <X size={20} className="sm:hidden" />
                <X size={24} className="hidden sm:block" />
              </button>
            </div>

            <div className="space-y-3 sm:space-y-4">
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Member *</label>
                <select
                  value={selectedMember}
                  onChange={(e) => setSelectedMember(e.target.value)}
                  className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                >
                  <option value="">Select Member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name} {member.last_name} {member.phone ? `(${member.phone})` : ''}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Nutrition Plan *</label>
                <select
                  value={selectedPlan}
                  onChange={(e) => setSelectedPlan(e.target.value)}
                  className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                >
                  <option value="">Select Plan</option>
                  {availablePlans.map((plan: any) => (
                    <option key={plan.id || plan._id} value={plan.id || plan._id}>
                      {plan.name || plan.plan_name || 'Nutrition Plan'}
                    </option>
                  ))}
                </select>
              </div>

              <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 pt-3 sm:pt-4">
                <button
                  onClick={() => {
                    setShowAssignModal(false)
                    setSelectedMember("")
                    setSelectedPlan("")
                  }}
                  className="flex-1 px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/20 text-gray-700 font-bold hover:bg-white/30 transition-colors text-xs sm:text-sm order-2 sm:order-1"
                >
                  Cancel
                </button>
                <button
                  onClick={handleAssign}
                  disabled={assigning || !selectedMember || !selectedPlan}
                  className="flex-1 px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl bg-[#87CEEB] text-gray-900 font-bold hover:bg-[#87CEEB]/80 transition-colors disabled:opacity-50 disabled:cursor-not-allowed text-xs sm:text-sm order-1 sm:order-2"
                >
                  {assigning ? "Assigning..." : "Assign"}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
