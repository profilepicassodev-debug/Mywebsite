"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { User, Calendar, CheckCircle } from "lucide-react"

export default function PendingMembersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [pendingMembers, setPendingMembers] = useState<any[]>([])
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  const fetchPendingMembers = async () => {
    try {
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await nutritionistApi.getPendingMembers(locationParams).catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [PENDING MEMBERS] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      let membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setPendingMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch pending members")
      }
      setPendingMembers([])
    }
  }

  const handleAssign = async (memberId: string) => {
    try {
      await nutritionistApi.assignPendingMember(memberId)
      fetchPendingMembers()
      toast.success("Member assigned successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign member")
    }
  }

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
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
      setTimeout(() => {
        fetchPendingMembers()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Pending Members</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">Members awaiting nutrition plan assignment</p>
      </div>

      {/* Members Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {pendingMembers.length === 0 ? (
          <div className="col-span-full text-center py-12 glass-card-premium">
            <User className="mx-auto h-12 w-12 text-gray-400 mb-4" />
            <h3 className="mt-2 text-sm font-black text-gray-900">No pending members</h3>
            <p className="mt-1 text-sm font-semibold text-gray-600">No members awaiting assignment</p>
          </div>
        ) : (
          pendingMembers.map((member: any) => (
            <div key={member.id || member._id} className="glass-card-premium p-6 hover:bg-white/30 transition-all">
              <div className="flex items-center gap-4 mb-4">
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                  <User size={24} className="text-[#3B82F6]" />
                </div>
                <div>
                  <h3 className="font-black text-lg text-gray-900">{member.name || `${member.first_name || member.firstName} ${member.last_name || member.lastName}`}</h3>
                  <p className="text-sm text-gray-600 font-semibold">{member.member_id || member.id}</p>
                </div>
              </div>

              <div className="space-y-3 mb-4">
                <div className="flex items-center gap-2 text-sm">
                  <Calendar size={16} className="text-gray-600" />
                  <span className="text-gray-900 font-semibold">Joined: {member.join_date && new Date(member.join_date).toLocaleDateString()}</span>
                </div>
                <div className="text-sm">
                  <span className="font-black text-gray-900">Membership:</span> <span className="text-gray-600 font-semibold">{member.membership_type || "N/A"}</span>
                </div>
                <div className="text-sm">
                  <span className="font-black text-gray-900">Goal:</span> <span className="text-gray-600 font-semibold">{member.fitness_goal || "Not specified"}</span>
                </div>
              </div>

              <button
                onClick={() => handleAssign(member.id || member._id)}
                className="btn-glass-primary w-full font-bold flex items-center justify-center gap-2"
              >
                <CheckCircle size={20} />
                Assign to Me
              </button>
            </div>
          ))
        )}
      </div>
    </div>
  )
}

