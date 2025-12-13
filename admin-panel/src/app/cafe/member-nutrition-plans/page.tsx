"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Utensils, Search } from "lucide-react"

export default function MemberNutritionPlansPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [plans, setPlans] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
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
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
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
      fetchPlans()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchPlans = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (cafe users are assigned to a location)
      // Note: Nutrition plans are filtered by member location, not directly by location_id
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await cafeApi.getMemberNutritionPlans(locationParams)
      let plansData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback (if plans have member location info)
      // This is a fallback - backend should filter by member location
      if (userLocationId && plansData.length > 0) {
        // Note: This would require member location info in the plan data
        // For now, backend should handle this filtering
      }
      
      setPlans(plansData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch nutrition plans")
      setPlans([])
    } finally {
      setLoading(false)
    }
  }

  const filteredPlans = plans.filter(plan => {
    if (!searchTerm) return true
    return plan.member_id?.toLowerCase().includes(searchTerm.toLowerCase())
  })

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Member Nutrition Plans</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          View all member nutrition plans for cafe meal preparation
        </p>
      </div>

      {/* Search */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center gap-4">
          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
            <Search className="h-5 w-5 text-[#F59E0B]" />
          </div>
          <input
            type="text"
            placeholder="Search by member ID or name..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input flex-1 px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Plans List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : filteredPlans.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <Utensils className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <h3 className="mt-2 text-sm font-bold text-gray-900">No nutrition plans</h3>
          <p className="mt-1 text-sm font-semibold text-gray-600">No nutrition plans found</p>
        </div>
      ) : (
        <div className="space-y-4">
          {filteredPlans.map((plan) => (
            <div key={plan.id || plan._id} className="glass-card-premium p-6 hover:bg-white/30 transition-all">
              <div className="flex justify-between items-start mb-4">
                <div className="flex items-center gap-3">
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                    <Utensils className="h-6 w-6 text-[#10B981]" />
                  </div>
                  <div>
                    <h3 className="text-lg font-black text-gray-900">Member: {plan.member_id || plan.member_name}</h3>
                    <div className="flex items-center gap-4 mt-2 text-sm">
                      <span className="text-gray-600 font-semibold">Plan Type: {plan.plan_type || 'Standard'}</span>
                      <span className={`glass-badge ${
                        plan.status === 'active' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                        plan.status === 'approved' ? 'bg-blue-500/20 text-blue-400 border-blue-500/30' :
                        'bg-gray-500/20 text-gray-400 border-gray-500/30'
                      }`}>
                        {plan.status || 'Active'}
                      </span>
                      {plan.approved && (
                        <span className="glass-badge bg-green-500/20 text-green-400 border-green-500/30">
                          Approved
                        </span>
                      )}
                    </div>
                  </div>
                </div>
              </div>
              {plan.meals && plan.meals.length > 0 && (
                <div className="mt-4">
                  <p className="text-sm font-bold text-gray-900 mb-3">Meals:</p>
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
                    {plan.meals.map((meal: any, index: number) => (
                      <div key={index} className="glass-list-item p-3 rounded-xl">
                        <p className="text-sm font-black text-gray-900 mb-1">{meal.meal_type || `Meal ${index + 1}`}</p>
                        <p className="text-xs text-gray-600 font-semibold">{meal.items || meal.description || "N/A"}</p>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

