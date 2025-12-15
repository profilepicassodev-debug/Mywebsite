"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { CheckCircle, XCircle, Clock, User, FileText } from "lucide-react"
import { format } from "date-fns"

export default function ManagerApprovalPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [pendingPlans, setPendingPlans] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'pending' | 'approved' | 'rejected'>('pending')

  const fetchPendingPlans = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await nutritionistApi.getPendingPlansForApproval(locationParams)
      let plansData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        plansData = plansData.filter((p: any) => p.location_id === userLocationId)
      }
      
      setPendingPlans(plansData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch pending plans")
      setPendingPlans([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'nutrition_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchPendingPlans()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, filter])

  const handleApproval = async (planId: string, action: 'approve' | 'reject', notes?: string) => {
    try {
      await nutritionistApi.approveNutritionPlan(planId, {
        action,
        notes,
        approved_by: session?.user?.email,
        approved_at: new Date().toISOString()
      })
      toast.success(`Plan ${action === 'approve' ? 'approved' : 'rejected'} successfully`)
      fetchPendingPlans()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || `Failed to ${action} plan`)
    }
  }

  const filteredPlans = pendingPlans.filter((plan: any) => {
    if (filter === 'pending') return plan.status === 'pending_approval'
    if (filter === 'approved') return plan.status === 'approved'
    if (filter === 'rejected') return plan.status === 'rejected'
    return true
  })

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Nutrition Plan Manager Approval</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Review and approve nutrition plans before sending to members
        </p>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'pending', label: 'Pending Approval', count: pendingPlans.filter((p: any) => p.status === 'pending_approval').length },
              { id: 'approved', label: 'Approved', count: pendingPlans.filter((p: any) => p.status === 'approved').length },
              { id: 'rejected', label: 'Rejected', count: pendingPlans.filter((p: any) => p.status === 'rejected').length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setFilter(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  filter === tab.id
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
          ) : filteredPlans.length === 0 ? (
            <div className="text-center py-12">
              <FileText className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No plans</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No {filter} nutrition plans found
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {filteredPlans.map((plan: any) => (
                <div key={plan.id || plan._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <FileText size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-black text-lg text-gray-900">
                            {plan.member_name || `${plan.member?.first_name} ${plan.member?.last_name}`}
                          </h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            Created by: {plan.created_by || plan.nutritionist_name} • {format(new Date(plan.created_at), 'MMM dd, yyyy')}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3">
                        <p className="text-sm text-gray-600 font-semibold mb-2">
                          <strong className="text-gray-900">Plan Type:</strong> {plan.plan_type || 'Standard'}
                        </p>
                        {plan.notes && (
                          <p className="text-sm text-gray-600 font-semibold mb-2">
                            <strong className="text-gray-900">Notes:</strong> {plan.notes}
                          </p>
                        )}
                        {plan.approved_by && (
                          <p className="text-sm text-gray-600 font-semibold">
                            <strong className="text-gray-900">Approved by:</strong> {plan.approved_by} on {format(new Date(plan.approved_at), 'MMM dd, yyyy')}
                          </p>
                        )}
                        {plan.rejection_reason && (
                          <p className="text-sm text-red-400 font-semibold">
                            <strong>Rejection Reason:</strong> {plan.rejection_reason}
                          </p>
                        )}
                      </div>
                    </div>
                    {plan.status === 'pending_approval' && (
                      <div className="ml-4 flex-shrink-0 flex gap-2">
                        <button
                          onClick={() => handleApproval(plan.id || plan._id, 'approve')}
                          className="btn-glass-success text-xs font-bold px-4 py-2"
                        >
                          <CheckCircle size={14} className="mr-1" />
                          Approve
                        </button>
                        <button
                          onClick={() => {
                            const reason = prompt('Enter rejection reason:')
                            if (reason) handleApproval(plan.id || plan._id, 'reject', reason)
                          }}
                          className="btn-glass-danger text-xs font-bold px-4 py-2"
                        >
                          <XCircle size={14} className="mr-1" />
                          Reject
                        </button>
                      </div>
                    )}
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

