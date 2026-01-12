"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Phone, Calendar, User, MessageSquare, Plus, Search, X } from "lucide-react"
import { format } from "date-fns"

export default function CafeFollowUpsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [followups, setFollowups] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [showCreateModal, setShowCreateModal] = useState(false)
  const [newFollowup, setNewFollowup] = useState({
    member_id: "",
    followup_type: "cafe",
    notes: "",
    status: "pending",
    next_followup_date: ""
  })
  const [creating, setCreating] = useState(false)

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}

      const [followupsResponse, membersResponse] = await Promise.all([
        cafeApi.getFollowups(locationParams).catch(() => ({ data: [] })),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }).catch(() => ({ data: [] }))
      ])

      let followupsData: any[] = []
      if (Array.isArray(followupsResponse?.data)) {
        followupsData = followupsResponse.data
      } else if (Array.isArray(followupsResponse)) {
        followupsData = followupsResponse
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

      setFollowups(followupsData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      setFollowups([])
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

  const handleCreate = async () => {
    if (!newFollowup.member_id || !newFollowup.notes) {
      toast.error("Please fill in all required fields")
      return
    }

    try {
      setCreating(true)
      await cafeApi.createFollowup(newFollowup)
      toast.success("Follow-up created successfully")
      setShowCreateModal(false)
      setNewFollowup({
        member_id: "",
        followup_type: "cafe",
        notes: "",
        status: "pending",
        next_followup_date: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create follow-up")
    } finally {
      setCreating(false)
    }
  }

  const filteredFollowups = followups.filter((followup) => {
    if (!searchTerm) return true
    const memberName = (followup.member_name || '').toLowerCase()
    const notes = (followup.notes || '').toLowerCase()
    return memberName.includes(searchTerm.toLowerCase()) || notes.includes(searchTerm.toLowerCase())
  })

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-4 mb-2">
          <div className="flex flex-col sm:flex-row items-start sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Follow-ups</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
          <button
            onClick={() => setShowCreateModal(true)}
            className="btn-glass-premium flex items-center justify-center gap-1.5 sm:gap-2 px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl font-bold text-gray-900 hover:scale-105 transition-transform text-xs sm:text-sm w-full sm:w-auto"
          >
            <Plus size={16} className="sm:hidden" />
            <Plus size={18} className="hidden sm:block" />
            <span>New Follow-up</span>
          </button>
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Track follow-ups with members regarding diet plans and meal compliance
        </p>
      </div>

      {/* Search */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 sm:h-5 sm:w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search by member name or notes..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-9 sm:pl-10 pr-3 sm:pr-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
          />
        </div>
      </div>

      {/* Follow-ups List */}
      {loading ? (
        <div className="flex justify-center items-center h-48 sm:h-64">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : filteredFollowups.length === 0 ? (
        <div className="glass-card-premium p-8 sm:p-12 text-center">
          <MessageSquare className="h-12 w-12 sm:h-16 sm:w-16 text-gray-400 mx-auto mb-3 sm:mb-4" />
          <p className="text-sm sm:text-base text-gray-600 font-semibold">No follow-ups found</p>
        </div>
      ) : (
        <div className="space-y-3 sm:space-y-4">
          {filteredFollowups.map((followup: any) => (
            <div
              key={followup.id || followup._id}
              className="glass-card-premium p-4 sm:p-6 hover:scale-[1.01] transition-transform"
            >
              <div className="flex items-start justify-between mb-3 sm:mb-4 gap-2">
                <div className="flex items-center gap-2 sm:gap-3 flex-1 min-w-0">
                  <div className="p-2 sm:p-3 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 flex-shrink-0">
                    <User className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <h3 className="font-bold text-gray-900 text-base sm:text-lg truncate">{followup.member_name || 'Unknown Member'}</h3>
                    <p className="text-xs sm:text-sm text-gray-600 capitalize truncate">{followup.followup_type || 'cafe'}</p>
                  </div>
                </div>
                <span className={`px-2 sm:px-3 py-0.5 sm:py-1 rounded-full text-[10px] sm:text-xs font-bold whitespace-nowrap flex-shrink-0 ${
                  followup.status === 'completed' ? 'bg-green-100 text-green-700' :
                  followup.status === 'pending' ? 'bg-orange-100 text-orange-700' :
                  'bg-gray-100 text-gray-700'
                }`}>
                  {followup.status || 'pending'}
                </span>
              </div>

              {followup.member_phone && (
                <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm text-gray-600 mb-2">
                  <Phone size={12} className="sm:hidden" />
                  <Phone size={14} className="hidden sm:block" />
                  <span className="truncate">{followup.member_phone}</span>
                </div>
              )}

              {followup.notes && (
                <div className="mb-2 sm:mb-3">
                  <p className="text-xs sm:text-sm text-gray-700 font-medium break-words">{followup.notes}</p>
                </div>
              )}

              {followup.next_followup_date && (
                <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm text-gray-600">
                  <Calendar size={12} className="sm:hidden" />
                  <Calendar size={14} className="hidden sm:block" />
                  <span className="truncate">Next follow-up: {format(new Date(followup.next_followup_date), 'MMM dd, yyyy')}</span>
                </div>
              )}

              {followup.created_at && (
                <div className="mt-2 text-[10px] sm:text-xs text-gray-500">
                  Created: {format(new Date(followup.created_at), 'MMM dd, yyyy HH:mm')}
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {/* Create Modal */}
      {showCreateModal && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
          <div className="glass-card-premium p-4 sm:p-6 max-w-md w-full max-h-[90vh] overflow-y-auto">
            <div className="flex items-center justify-between mb-4 sm:mb-6">
              <h2 className="text-lg sm:text-2xl font-black text-gray-900">Create Follow-up</h2>
              <button
                onClick={() => {
                  setShowCreateModal(false)
                  setNewFollowup({
                    member_id: "",
                    followup_type: "cafe",
                    notes: "",
                    status: "pending",
                    next_followup_date: ""
                  })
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
                  value={newFollowup.member_id}
                  onChange={(e) => setNewFollowup({ ...newFollowup, member_id: e.target.value })}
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
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Follow-up Type</label>
                <select
                  value={newFollowup.followup_type}
                  onChange={(e) => setNewFollowup({ ...newFollowup, followup_type: e.target.value })}
                  className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                >
                  <option value="cafe">Cafe</option>
                  <option value="diet_plan">Diet Plan</option>
                  <option value="meal_compliance">Meal Compliance</option>
                </select>
              </div>

              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Notes *</label>
                <textarea
                  value={newFollowup.notes}
                  onChange={(e) => setNewFollowup({ ...newFollowup, notes: e.target.value })}
                  rows={4}
                  className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                  placeholder="Enter follow-up notes..."
                />
              </div>

              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Status</label>
                <select
                  value={newFollowup.status}
                  onChange={(e) => setNewFollowup({ ...newFollowup, status: e.target.value })}
                  className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                >
                  <option value="pending">Pending</option>
                  <option value="in_progress">In Progress</option>
                  <option value="completed">Completed</option>
                </select>
              </div>

              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Next Follow-up Date</label>
                <input
                  type="date"
                  value={newFollowup.next_followup_date}
                  onChange={(e) => setNewFollowup({ ...newFollowup, next_followup_date: e.target.value })}
                  className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                />
              </div>

              <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 pt-3 sm:pt-4">
                <button
                  onClick={() => {
                    setShowCreateModal(false)
                    setNewFollowup({
                      member_id: "",
                      followup_type: "cafe",
                      notes: "",
                      status: "pending",
                      next_followup_date: ""
                    })
                  }}
                  className="flex-1 px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/20 text-gray-700 font-bold hover:bg-white/30 transition-colors text-xs sm:text-sm order-2 sm:order-1"
                >
                  Cancel
                </button>
                <button
                  onClick={handleCreate}
                  disabled={creating || !newFollowup.member_id || !newFollowup.notes}
                  className="flex-1 px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl bg-[#87CEEB] text-gray-900 font-bold hover:bg-[#87CEEB]/80 transition-colors disabled:opacity-50 disabled:cursor-not-allowed text-xs sm:text-sm order-1 sm:order-2"
                >
                  {creating ? "Creating..." : "Create"}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
