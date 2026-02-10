"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { ArrowLeft, Plus, User, Calendar, Save, Dumbbell, CheckCircle, Search, Eye, Edit } from "lucide-react"
import { format } from "date-fns"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"

interface Session {
  session_no: number
  date: string
  time_in: string
  time_out: string
  workout_done: string
  trainer_sign: string
  member_sign: string
  remarks: string
}

export default function PTRecordCardPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [members, setMembers] = useState<any[]>([])
  const [filteredMembers, setFilteredMembers] = useState<any[]>([])
  const [selectedMember, setSelectedMember] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [showForm, setShowForm] = useState(false)
  const [searchTerm, setSearchTerm] = useState("")
  const [viewMode, setViewMode] = useState(false) // View-only mode for members/nutritionists
  
  const [cardData, setCardData] = useState({
    member_name: '',
    member_no: '',
    trainer_name: '',
    program: '',
    start_date: format(new Date(), 'yyyy-MM-dd'),
    expiry_date: '',
    sessions: [] as Session[]
  })

  const userRole = session?.user?.role || ''
  const canEdit = ['pt_manager', 'trainer', 'admin', 'super_admin', 'superadmin'].includes(userRole)
  const canCreate = ['pt_manager', 'trainer', 'admin', 'super_admin', 'superadmin'].includes(userRole)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin', 'trainer', 'pt_manager', 'nutritionist', 'member']
    if (status === "unauthenticated" || !allowedRoles.includes(userRole)) {
      router.push("/login")
      return
    }
    fetchMembers()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchMembers = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // For trainers, fetch only assigned members via PT sessions
      // For nutritionists, fetch only assigned members
      // For members, fetch only their own record
      // For others (pt_manager, admin), fetch all members
      
      let membersData: any[] = []
      
      if (userRole === 'trainer') {
        // Fetch assigned members from PT sessions
        try {
          const { ptSessionsApi } = await import('@/lib/services/api.service')
          const sessionsResponse = await ptSessionsApi.getAll({
            trainerId: session?.user?.email || session?.user?.id,
            ...locationParams
          }).catch(() => ({ data: [] }))
          
          const sessions = Array.isArray(sessionsResponse?.data) ? sessionsResponse.data : 
                          (Array.isArray(sessionsResponse) ? sessionsResponse : [])
          
          const memberIds = [...new Set(sessions.map((s: any) => s.member_id || s.member).filter(Boolean))]
          
          if (memberIds.length > 0) {
            const membersResponse = await membersApi.getAll({ limit: 5000, page: 1 })
            let allMembers: any[] = []
            if (membersResponse?.data) {
              if (Array.isArray(membersResponse.data)) {
                allMembers = membersResponse.data
              } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
                allMembers = membersResponse.data.data
              }
            }
            membersData = allMembers.filter((m: any) => memberIds.includes(m.id || m._id))
          }
        } catch (err) {
          console.warn("Error fetching trainer sessions, falling back to all members:", err)
          // Fallback: fetch all members if session fetch fails
          const membersResponse = await membersApi.getAll({ limit: 5000, page: 1 })
          if (membersResponse?.data) {
            if (Array.isArray(membersResponse.data)) {
              membersData = membersResponse.data
            } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
              membersData = membersResponse.data.data
            }
          }
        }
      } else if (userRole === 'nutritionist') {
        // Fetch assigned members from nutritionist assignments
        try {
          const { nutritionistApi } = await import('@/lib/services/api.service')
          const assignmentsResponse = await nutritionistApi.getMemberAssignments().catch(() => ({ data: [] }))
          
          const assignments = Array.isArray(assignmentsResponse?.data) ? assignmentsResponse.data :
                            (Array.isArray(assignmentsResponse) ? assignmentsResponse : [])
          
          const memberIds = [...new Set(assignments.map((a: any) => a.member_id).filter(Boolean))]
          
          if (memberIds.length > 0) {
            const membersResponse = await membersApi.getAll({ limit: 5000, page: 1 })
            let allMembers: any[] = []
            if (membersResponse?.data) {
              if (Array.isArray(membersResponse.data)) {
                allMembers = membersResponse.data
              } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
                allMembers = membersResponse.data.data
              }
            }
            membersData = allMembers.filter((m: any) => memberIds.includes(m.id || m._id))
          }
        } catch (err) {
          console.warn("Error fetching nutritionist assignments, falling back to all members:", err)
          // Fallback: fetch all members if assignments fetch fails
          const membersResponse = await membersApi.getAll({ limit: 5000, page: 1 })
          if (membersResponse?.data) {
            if (Array.isArray(membersResponse.data)) {
              membersData = membersResponse.data
            } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
              membersData = membersResponse.data.data
            }
          }
        }
      } else if (userRole === 'member') {
        // Fetch only the member's own record
        const memberId = session?.user?.id || (session?.user as any)?.member_id
        if (memberId) {
          try {
            const memberData = await membersApi.getById(memberId)
            if (memberData) {
              membersData = [memberData]
            }
          } catch (err) {
            console.error("Error fetching member data:", err)
          }
        }
      } else {
        // Fetch all members for pt_manager, admin, front_desk
        const response = await membersApi.getAll({ limit: 5000, page: 1 })
        if (response?.data) {
          if (Array.isArray(response.data)) {
            membersData = response.data
          } else if (response.data?.data && Array.isArray(response.data.data)) {
            membersData = response.data.data
          }
        }
      }

      setMembers(membersData)
      setFilteredMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
      setMembers([])
      setFilteredMembers([])
    } finally {
      setLoading(false)
    }
  }

  // Filter members based on search term
  useEffect(() => {
    if (!searchTerm.trim()) {
      setFilteredMembers(members)
      return
    }

    const search = searchTerm.toLowerCase()
    const filtered = members.filter((member: any) => {
      const name = `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim().toLowerCase()
      const memberId = (member.member_id || member.id || '').toString().toLowerCase()
      const phone = (member.phone || member.phone_number || '').toString().toLowerCase()
      const email = (member.email || '').toString().toLowerCase()
      
      return name.includes(search) || memberId.includes(search) || phone.includes(search) || email.includes(search)
    })
    setFilteredMembers(filtered)
  }, [searchTerm, members])

  const handleMemberSelect = (memberId: string, viewOnly: boolean = false) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    if (member) {
      setSelectedMember(memberId)
      setViewMode(viewOnly)
      const existingCard = member.pt_record_card || {}
      
      // Auto-fill trainer name for trainers/PT managers
      let trainerName = existingCard.trainer_name || ''
      if (!trainerName && (userRole === 'trainer' || userRole === 'pt_manager')) {
        trainerName = session?.user?.name || session?.user?.email || ''
      }
      
      setCardData({
        member_name: `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim(),
        member_no: member.member_id || member.id?.substring(0, 8) || '',
        trainer_name: trainerName,
        program: existingCard.program || '',
        start_date: existingCard.start_date || member.membership_start || format(new Date(), 'yyyy-MM-dd'),
        expiry_date: existingCard.expiry_date || member.membership_end || '',
        sessions: existingCard.sessions || []
      })
      setShowForm(true)
    }
  }

  const addSession = () => {
    const nextSessionNo = cardData.sessions.length + 1
    setCardData({
      ...cardData,
      sessions: [
        ...cardData.sessions,
        {
          session_no: nextSessionNo,
          date: format(new Date(), 'yyyy-MM-dd'),
          time_in: '',
          time_out: '',
          workout_done: '',
          trainer_sign: '',
          member_sign: '',
          remarks: ''
        }
      ]
    })
  }

  const updateSession = (index: number, field: keyof Session, value: string) => {
    const updated = [...cardData.sessions]
    updated[index] = { ...updated[index], [field]: value }
    setCardData({ ...cardData, sessions: updated })
  }

  const removeSession = (index: number) => {
    const updated = cardData.sessions.filter((_, i) => i !== index)
    // Renumber sessions
    const renumbered = updated.map((s, i) => ({ ...s, session_no: i + 1 }))
    setCardData({ ...cardData, sessions: renumbered })
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!selectedMember) {
      toast.error("Please select a member")
      return
    }

    try {
      setSaving(true)
      const userLocationId = session?.user?.location_id
      
      const updateData: any = {
        pt_record_card: {
          ...cardData,
          updated_at: new Date().toISOString(),
          updated_by: session?.user?.id
        }
      }

      if (userLocationId) {
        updateData.location_id = userLocationId
      }

      await membersApi.update(selectedMember, updateData)
      toast.success("PT Record Card saved successfully")
      setShowForm(false)
      fetchMembers()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save PT record card")
    } finally {
      setSaving(false)
    }
  }

  const selectedMemberData = members.find(m => (m.id || m._id) === selectedMember)
  const existingCard = selectedMemberData?.pt_record_card || {}

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
          <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <button
            onClick={() => {
              if (userRole === 'trainer') router.push("/trainer/pt-sessions")
              else if (userRole === 'nutritionist') router.push("/nutritionist")
              else if (userRole === 'member') router.push("/")
              else router.push("/front-desk/dashboard")
            }}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              Personal Training Record Card
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              {userRole === 'member' ? 'View your personal training record' :
               userRole === 'nutritionist' ? 'View personal training records for assigned members' :
               userRole === 'trainer' ? 'View and manage PT records for your members' :
               'Track personal training sessions for members'}
            </p>
          </div>
        </div>
        {canCreate && (
          <button
            onClick={() => {
              setShowForm(!showForm)
              setViewMode(false)
              setSelectedMember(null)
            }}
            className="btn-glass-primary flex items-center justify-center gap-2 px-4 py-2 text-sm font-bold w-full sm:w-auto"
          >
            <Plus className="h-4 w-4" />
            {showForm ? 'Cancel' : 'New Card'}
          </button>
        )}
      </div>

      {/* Search and Member List */}
      {!showForm && (
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="mb-4">
            <div className="relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="text"
                placeholder="Search members by name, ID, phone, or email..."
                className="w-full pl-10 pr-3 py-2 bg-white/50 border-white/20 rounded-xl focus:bg-white/70 focus:border-[#87CEEB]/60 text-sm font-semibold"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
            </div>
          </div>

          {loading ? (
            <div className="flex items-center justify-center py-12">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : filteredMembers.length === 0 ? (
            <div className="text-center py-12">
              <Dumbbell className="h-16 w-16 mx-auto mb-4 text-gray-400" />
              <p className="text-gray-600 font-semibold">
                {searchTerm ? 'No members found matching your search' : 
                 userRole === 'trainer' ? 'No assigned members found' :
                 userRole === 'nutritionist' ? 'No assigned members found' :
                 'No members found'}
              </p>
            </div>
          ) : (
            <div className="grid gap-4">
              {filteredMembers.map((member: any) => {
                const card = member.pt_record_card || {}
                const hasCard = !!card.trainer_name || !!card.sessions?.length
                return (
                  <div key={member.id || member._id} className="bg-white border-2 border-gray-300 rounded-lg p-4 hover:border-[#87CEEB]/50 transition-all">
                    <div className="flex items-center justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="p-2 bg-[#87CEEB]/20 rounded-lg">
                            <User className="h-5 w-5 text-[#87CEEB]" />
                          </div>
                          <div>
                            <h4 className="font-black text-gray-900">
                              {`${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()}
                            </h4>
                            <p className="text-sm text-gray-600 font-semibold">
                              Member ID: {member.member_id || member.id?.substring(0, 8)} | 
                              {member.phone && ` Phone: ${member.phone}`}
                            </p>
                          </div>
                        </div>
                        {hasCard && (
                          <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 sm:gap-4 text-xs sm:text-sm mt-3">
                            <div>
                              <p className="text-xs text-gray-600 font-semibold">Trainer</p>
                              <p className="font-black text-gray-900">{card.trainer_name || 'N/A'}</p>
                            </div>
                            <div>
                              <p className="text-xs text-gray-600 font-semibold">Program</p>
                              <p className="font-black text-gray-900">{card.program || 'N/A'}</p>
                            </div>
                            <div>
                              <p className="text-xs text-gray-600 font-semibold">Sessions</p>
                              <p className="font-black text-gray-900">{card.sessions?.length || 0} sessions</p>
                            </div>
                            <div>
                              <p className="text-xs text-gray-600 font-semibold">Last Session</p>
                              <p className="font-black text-gray-900">
                                {card.sessions?.length > 0 && card.sessions[card.sessions.length - 1]?.date 
                                  ? format(new Date(card.sessions[card.sessions.length - 1].date), 'dd MMM yyyy')
                                  : 'N/A'}
                              </p>
                            </div>
                          </div>
                        )}
                      </div>
                      <div className="flex gap-2 ml-4">
                        <button
                          onClick={() => handleMemberSelect(member.id || member._id, !canEdit)}
                          className="p-2 bg-[#87CEEB]/20 rounded-lg hover:bg-[#87CEEB]/30 transition-all"
                          title={hasCard ? "View Card" : "Create Card"}
                        >
                          {hasCard ? <Eye className="h-5 w-5 text-[#87CEEB]" /> : <Plus className="h-5 w-5 text-[#87CEEB]" />}
                        </button>
                        {hasCard && canEdit && (
                          <button
                            onClick={() => handleMemberSelect(member.id || member._id, false)}
                            className="p-2 bg-[#87CEEB]/20 rounded-lg hover:bg-[#87CEEB]/30 transition-all"
                            title="Edit Card"
                          >
                            <Edit className="h-5 w-5 text-[#87CEEB]" />
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      )}

      {/* Policies Section */}
      <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
        <h2 className="text-xl font-black text-gray-900 mb-4">General Policies & Procedures for Personal Training</h2>
        <div className="space-y-2 text-sm text-gray-700 font-semibold">
          <p>• One month of personal training includes 12 one-hour sessions, with additional sessions charged separately.</p>
          <p>• Members requiring daily personal training must book two slots.</p>
          <p>• Allotted days and times for sessions cannot be changed.</p>
          <p>• Members must be present 5 minutes before their allotted time.</p>
          <p>• Missed sessions by members will not be adjusted.</p>
          <p>• Sessions are only adjusted if: (i) The trainer cannot take the sessions, (ii) It's a Maintenance Day, (iii) It's a National Holiday.</p>
          <p>• Personal Training upgrades must be done within 15 days of enrollment.</p>
          <p>• No partial payments for personal training are accepted.</p>
          <p>• Members can change trainers after one month by submitting an application with valid reasons.</p>
          <p>• All sessions require the member's signature after completion. Personal training is non-transferable.</p>
          <p>• Personal training can only be transferred if a member is injured or permanently disabled and cannot use the services.</p>
          <p>• If a trainer cannot continue, remaining sessions will be transferred to another trainer in the same category.</p>
          <p>• The personal training package becomes invalid if the membership expires.</p>
          <p>• The club has the right to make rules, regulations, and restrictions for smooth operations and personal training.</p>
        </div>
      </div>

      {/* Form */}
      {showForm && (
        <form onSubmit={handleSubmit} className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          {viewMode && (
            <div className="mb-4 p-3 bg-yellow-100 border-2 border-yellow-400 rounded-lg">
              <p className="text-sm font-bold text-yellow-800">View-Only Mode</p>
            </div>
          )}
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-black text-gray-900">PERSONAL TRAINING RECORD CARD</h2>
            <div className="text-right">
              <div className="text-xs font-bold text-gray-600">the XL gym</div>
              <div className="text-xs text-gray-600">Fitness is life by the gym®</div>
            </div>
          </div>

          {/* Member Selection - Only show if creating new card */}
          {!selectedMember && canCreate && (
            <div className="mb-6">
              <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
              <select
                required
                value={selectedMember || ''}
                onChange={(e) => handleMemberSelect(e.target.value, false)}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              >
                <option value="">Select Member</option>
                {members.map((member: any) => (
                  <option key={member.id || member._id} value={member.id || member._id}>
                    {`${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()} 
                    {member.member_id ? ` - ${member.member_id}` : ''}
                  </option>
                ))}
              </select>
            </div>
          )}

          {/* Display selected member if view mode */}
          {selectedMember && viewMode && (
            <div className="mb-6 p-4 bg-blue-50 border-2 border-blue-300 rounded-lg">
              <p className="text-sm font-bold text-gray-900">Member: {cardData.member_name}</p>
              <p className="text-xs text-gray-600">Member No: {cardData.member_no}</p>
            </div>
          )}

          {/* Card Info */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4 mb-4 sm:mb-6 bg-white border-2 border-gray-300 rounded-lg p-3 sm:p-4">
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Member Name</label>
              <input
                type="text"
                value={cardData.member_name}
                onChange={(e) => setCardData({ ...cardData, member_name: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Member No.</label>
              <input
                type="text"
                value={cardData.member_no}
                onChange={(e) => setCardData({ ...cardData, member_no: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Trainer Name</label>
              <input
                type="text"
                value={cardData.trainer_name}
                onChange={(e) => setCardData({ ...cardData, trainer_name: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Program</label>
              <input
                type="text"
                value={cardData.program}
                onChange={(e) => setCardData({ ...cardData, program: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                placeholder="e.g., 3 months"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Start Date</label>
              <input
                type="date"
                value={cardData.start_date}
                onChange={(e) => setCardData({ ...cardData, start_date: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Expiry Date</label>
              <input
                type="date"
                value={cardData.expiry_date}
                onChange={(e) => setCardData({ ...cardData, expiry_date: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
          </div>

          {/* Sessions Table */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
              <div className="flex items-center justify-between mb-4">
              <h3 className="text-lg font-black text-gray-900">Training Sessions</h3>
              {!viewMode && canCreate && (
                <button
                  type="button"
                  onClick={addSession}
                  className="btn-glass-primary text-xs px-3 py-1.5 font-bold"
                >
                  <Plus className="h-3 w-3 inline mr-1" />
                  Add Session
                </button>
              )}
            </div>

            <ResponsiveTable>
              <table className="w-full text-sm min-w-[700px]">
                <thead>
                  <tr className="border-b-2 border-gray-400 bg-green-100">
                    <th className="text-left p-2 font-black text-gray-900">Session</th>
                    <th className="text-left p-2 font-black text-gray-900">Date</th>
                    <th className="text-left p-2 font-black text-gray-900">Time In</th>
                    <th className="text-left p-2 font-black text-gray-900">Time Out</th>
                    <th className="text-left p-2 font-black text-gray-900">Workout Done</th>
                    <th className="text-left p-2 font-black text-gray-900">Trainer Sign</th>
                    <th className="text-left p-2 font-black text-gray-900">Member Sign</th>
                    <th className="text-left p-2 font-black text-gray-900">Remarks</th>
                    <th className="text-left p-2 font-black text-gray-900">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {cardData.sessions.length === 0 ? (
                    <tr>
                      <td colSpan={9} className="p-4 text-center text-gray-500 font-semibold">
                        No sessions added. Click "Add Session" to add one.
                      </td>
                    </tr>
                  ) : (
                    cardData.sessions.map((session, index) => (
                      <tr key={index} className="border-b border-gray-200">
                        <td className="p-2 font-black text-gray-900">{session.session_no}</td>
                        <td className="p-2">
                          <input
                            type="date"
                            value={session.date}
                            onChange={(e) => updateSession(index, 'date', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                          />
                        </td>
                        <td className="p-2">
                          <input
                            type="time"
                            value={session.time_in}
                            onChange={(e) => updateSession(index, 'time_in', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                          />
                        </td>
                        <td className="p-2">
                          <input
                            type="time"
                            value={session.time_out}
                            onChange={(e) => updateSession(index, 'time_out', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                          />
                        </td>
                        <td className="p-2">
                          <input
                            type="text"
                            value={session.workout_done}
                            onChange={(e) => updateSession(index, 'workout_done', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                            placeholder="e.g., upper body"
                          />
                        </td>
                        <td className="p-2">
                          <input
                            type="text"
                            value={session.trainer_sign}
                            onChange={(e) => updateSession(index, 'trainer_sign', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                            placeholder="Trainer name"
                          />
                        </td>
                        <td className="p-2">
                          <input
                            type="text"
                            value={session.member_sign}
                            onChange={(e) => updateSession(index, 'member_sign', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                            placeholder="Member name"
                          />
                        </td>
                        <td className="p-2">
                          <input
                            type="text"
                            value={session.remarks}
                            onChange={(e) => updateSession(index, 'remarks', e.target.value)}
                            disabled={viewMode}
                            className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-xs ${viewMode ? 'bg-gray-100' : ''}`}
                            placeholder="Remarks"
                          />
                        </td>
                        <td className="p-2">
                          {!viewMode && canCreate && (
                            <button
                              type="button"
                              onClick={() => removeSession(index)}
                              className="text-red-600 hover:text-red-800 font-bold text-xs"
                            >
                              Remove
                            </button>
                          )}
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </ResponsiveTable>
          </div>

          {/* Footer Note */}
          <div className="mb-6 bg-yellow-50 border-2 border-yellow-300 rounded-lg p-4">
            <p className="text-xs text-gray-700 font-semibold">
              <strong>Note:</strong> This card must be handed over to the instructor before starting the workout.
            </p>
            <p className="text-xs text-gray-700 font-semibold mt-2">
              <strong>Disclaimer:</strong> Management will not be responsible for any injuries incurred during workout.
            </p>
          </div>

          {!viewMode && canCreate && (
            <div className="flex gap-3">
              <button type="submit" disabled={saving} className="btn-glass-primary font-bold">
                {saving ? 'Saving...' : <><Save className="h-4 w-4 inline mr-2" />Save Record Card</>}
              </button>
              <button type="button" onClick={() => {
                setShowForm(false)
                setSelectedMember(null)
                setViewMode(false)
              }} className="btn-glass-premium font-bold">
                {viewMode ? 'Close' : 'Cancel'}
              </button>
            </div>
          )}
          {viewMode && (
            <div className="flex gap-3">
              <button type="button" onClick={() => {
                setShowForm(false)
                setSelectedMember(null)
                setViewMode(false)
              }} className="btn-glass-premium font-bold">
                Close
              </button>
            </div>
          )}
        </form>
      )}

      {/* View Existing Cards - Removed as we now have searchable list above */}
      {false && !showForm && members.filter(m => m.pt_record_card).length > 0 && (
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
          <h3 className="text-xl font-black text-gray-900 mb-4">Existing PT Record Cards</h3>
          <div className="space-y-4">
            {members.filter(m => m.pt_record_card).map((member: any) => {
              const card = member.pt_record_card
              return (
                <div key={member.id || member._id} className="bg-white border-2 border-gray-300 rounded-lg p-4">
                  <div className="flex items-center justify-between mb-2">
                    <h4 className="font-black text-gray-900">
                      {`${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()}
                    </h4>
                    <span className="text-sm font-bold text-gray-600">Member No: {card.member_no || member.member_id}</span>
                  </div>
                  <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 sm:gap-4 text-xs sm:text-sm">
                    <div>
                      <p className="text-xs text-gray-600 font-semibold">Trainer</p>
                      <p className="font-black text-gray-900">{card.trainer_name || 'N/A'}</p>
                    </div>
                    <div>
                      <p className="text-xs text-gray-600 font-semibold">Program</p>
                      <p className="font-black text-gray-900">{card.program || 'N/A'}</p>
                    </div>
                    <div>
                      <p className="text-xs text-gray-600 font-semibold">Start Date</p>
                      <p className="font-black text-gray-900">
                        {card.start_date ? format(new Date(card.start_date), 'dd MMM yyyy') : 'N/A'}
                      </p>
                    </div>
                    <div>
                      <p className="text-xs text-gray-600 font-semibold">Sessions</p>
                      <p className="font-black text-gray-900">{card.sessions?.length || 0} sessions</p>
                    </div>
                  </div>
                </div>
              )
            })}
          </div>
        </div>
      )}
    </div>
  )
}
