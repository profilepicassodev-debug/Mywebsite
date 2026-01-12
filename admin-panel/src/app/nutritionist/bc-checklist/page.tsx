"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { ClipboardCheck, CheckCircle, Circle, Calendar, User, MapPin, Search, X } from "lucide-react"
import { format } from "date-fns"
import { useMemo } from "react"

type ChecklistItem = {
  id: string
  label: string
  completed: boolean
  completed_by?: string
  completed_at?: string
}

export default function BCChecklistPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [counsellingSessions, setCounsellingSessions] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [selectedSession, setSelectedSession] = useState<string | null>(null)
  const [checklist, setChecklist] = useState<ChecklistItem[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [membershipFilter, setMembershipFilter] = useState<string>("all") // 'all', 'gold', 'silver'

  const defaultChecklist: ChecklistItem[] = [
    { id: 'preparation', label: 'Preparation & Setup', completed: false },
    { id: 'bc_machine', label: 'BC Machine Analysis', completed: false },
    { id: 'body_measurements', label: 'Body Measurements', completed: false },
    { id: 'consultation', label: 'Initial Consultation', completed: false },
    { id: 'diet_analysis', label: 'Diet Analysis', completed: false },
    { id: 'goal_setting', label: 'Goal Setting', completed: false },
    { id: 'plan_creation', label: 'Nutrition Plan Creation', completed: false },
    { id: 'documentation', label: 'Documentation & Notes', completed: false },
    { id: 'follow_up', label: 'Follow-up Scheduled', completed: false },
  ]

  const fetchCounsellingSessions = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const today = format(new Date(), 'yyyy-MM-dd')
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await nutritionistApi.getBCCounselling(locationParams)
      let sessionsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Fetch members for enrichment
      const membersResponse = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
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

      // Enrich sessions with member data
      sessionsData = sessionsData.map((session: any) => {
        const member = membersData.find((m: any) => (m.id || m._id) === session.member_id)
        return {
          ...session,
          member_name: member ? `${member.first_name || ''} ${member.last_name || ''}`.trim() : 'Unknown',
          member_phone: member?.phone || '',
          member_email: member?.email || '',
          membership_type: member?.membership_type || 'silver',
        }
      })

      // Filter by location on client side as fallback
      if (userLocationId) {
        sessionsData = sessionsData.filter((s: any) => s.location_id === userLocationId)
      }

      // Get today's and upcoming sessions
      const todaySessions = sessionsData.filter((s: any) => {
        const sessionDate = s.created_at || s.follow_up_date
        return sessionDate && sessionDate.startsWith(today)
      })

      setCounsellingSessions(todaySessions.length > 0 ? todaySessions : sessionsData.slice(0, 20))
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch BC counselling sessions")
      setCounsellingSessions([])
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
    fetchCounsellingSessions()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  useEffect(() => {
    if (selectedSession) {
      const session = counsellingSessions.find(s => (s.id || s._id) === selectedSession)
      if (session) {
        setChecklist(session.checklist || defaultChecklist.map(item => ({ ...item, completed: false })))
      }
    }
  }, [selectedSession, counsellingSessions])

  const toggleChecklistItem = async (itemId: string) => {
    if (!selectedSession) return

    try {
      const updatedChecklist = checklist.map(item =>
        item.id === itemId
          ? {
              ...item,
              completed: !item.completed,
              completed_by: !item.completed ? session?.user?.email : undefined,
              completed_at: !item.completed ? new Date().toISOString() : undefined
            }
          : item
      )

      setChecklist(updatedChecklist)

      // Update BC counselling session with checklist
      const userLocationId = session?.user?.location_id
      const payload: any = { checklist: updatedChecklist }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await nutritionistApi.updateBCCounselling(selectedSession, payload)

      toast.success("Checklist updated")
      fetchCounsellingSessions()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to update checklist")
    }
  }

  const getCompletionPercentage = () => {
    const completed = checklist.filter(item => item.completed).length
    return Math.round((completed / checklist.length) * 100)
  }

  const filteredSessions = useMemo(() => {
    let filtered = counsellingSessions

    if (searchTerm) {
      filtered = filtered.filter(session =>
        session.member_name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        session.member_phone.includes(searchTerm) ||
        session.member_email.toLowerCase().includes(searchTerm.toLowerCase())
      )
    }

    if (membershipFilter !== "all") {
      filtered = filtered.filter(session => session.membership_type === membershipFilter)
    }

    return filtered
  }, [counsellingSessions, searchTerm, membershipFilter])

  const clearFilters = () => {
    setSearchTerm("")
    setMembershipFilter("all")
  }

  const hasActiveFilters = searchTerm !== "" || membershipFilter !== "all"

  const selectedSessionData = counsellingSessions.find(s => (s.id || s._id) === selectedSession)

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">BC Checklist</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:hidden text-gray-600" />
              <MapPin size={14} className="hidden sm:block text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Complete checklist for each BC counselling session
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6">
        {/* Sessions List */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium p-4 sm:p-6">
            <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">BC Sessions</h2>
            
            {/* Search and Filters */}
            <div className="mb-3 sm:mb-4">
              <div className="relative mb-2 sm:mb-3">
                <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 sm:h-5 sm:w-5 text-gray-400" />
                <input
                  type="text"
                  placeholder="Search member..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  className="w-full pl-9 sm:pl-10 pr-3 sm:pr-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                />
              </div>
              <div className="flex gap-2 overflow-x-auto pb-2 scrollbar-hide">
                <button
                  onClick={() => setMembershipFilter("all")}
                  className={`px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-colors whitespace-nowrap flex-shrink-0 ${
                    membershipFilter === "all"
                      ? "bg-[#87CEEB] text-gray-900"
                      : "bg-white/20 text-gray-700 hover:bg-white/30"
                  }`}
                >
                  All
                </button>
                <button
                  onClick={() => setMembershipFilter("gold")}
                  className={`px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-colors whitespace-nowrap flex-shrink-0 ${
                    membershipFilter === "gold"
                      ? "bg-yellow-500 text-gray-900"
                      : "bg-white/20 text-gray-700 hover:bg-white/30"
                  }`}
                >
                  Gold
                </button>
                <button
                  onClick={() => setMembershipFilter("silver")}
                  className={`px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-colors whitespace-nowrap flex-shrink-0 ${
                    membershipFilter === "silver"
                      ? "bg-gray-400 text-gray-900"
                      : "bg-white/20 text-gray-700 hover:bg-white/30"
                  }`}
                >
                  Silver
                </button>
              </div>
              {hasActiveFilters && (
                <button
                  onClick={clearFilters}
                  className="mt-2 text-xs sm:text-sm text-gray-600 hover:text-gray-900 font-semibold flex items-center gap-1"
                >
                  <X className="h-3.5 w-3.5 sm:h-4 sm:w-4" />
                  Clear Filters
                </button>
              )}
            </div>

            {loading ? (
              <div className="flex justify-center items-center h-48 sm:h-64">
                <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : filteredSessions.length === 0 ? (
              <div className="text-center py-8 sm:py-12">
                <User className="h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mx-auto mb-3" />
                <p className="text-xs sm:text-sm text-gray-600 font-semibold">No BC sessions found</p>
              </div>
            ) : (
              <div className="space-y-2 max-h-[400px] sm:max-h-[600px] overflow-y-auto pr-2">
                {filteredSessions.map((session: any) => {
                  const sessionChecklist = session.checklist || defaultChecklist
                  const completed = sessionChecklist.filter((item: any) => item.completed).length
                  const completion = Math.round((completed / sessionChecklist.length) * 100)
                  const isSelected = selectedSession === (session.id || session._id)
                  
                  return (
                    <button
                      key={session.id || session._id}
                      onClick={() => setSelectedSession(session.id || session._id)}
                      className={`w-full text-left p-3 sm:p-4 rounded-lg sm:rounded-xl transition-all ${
                        isSelected
                          ? 'bg-[#87CEEB]/20 border-2 border-[#87CEEB]'
                          : 'glass-card-premium hover:bg-white/30 border-2 border-transparent'
                      }`}
                    >
                      <div className="flex items-center justify-between mb-1.5 sm:mb-2 gap-2">
                        <div className="flex items-center gap-1.5 sm:gap-2 flex-1 min-w-0">
                          <User className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-[#87CEEB] flex-shrink-0" />
                          <span className="font-bold text-gray-900 text-xs sm:text-sm truncate">{session.member_name || 'Unknown Member'}</span>
                        </div>
                        <div className="flex items-center gap-1.5 sm:gap-2 flex-shrink-0">
                          <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-medium whitespace-nowrap ${
                            session.membership_type === 'gold' ? 'bg-yellow-100 text-yellow-800' : 'bg-gray-100 text-gray-800'
                          }`}>
                            {session.membership_type === 'gold' ? 'Gold' : 'Silver'}
                          </span>
                          <span className={`px-1.5 sm:px-2 py-0.5 sm:py-1 rounded-full text-[10px] sm:text-xs font-bold whitespace-nowrap ${
                            completion === 100 ? 'bg-green-100 text-green-700' : 'bg-orange-100 text-orange-700'
                          }`}>
                            {completion}%
                          </span>
                        </div>
                      </div>
                      {session.follow_up_date && (
                        <div className="flex items-center gap-1 text-[10px] sm:text-xs text-gray-600">
                          <Calendar className="h-3 w-3" />
                          <span className="truncate">{format(new Date(session.follow_up_date), 'MMM dd, yyyy')}</span>
                        </div>
                      )}
                    </button>
                  )
                })}
              </div>
            )}
          </div>
        </div>

        {/* Checklist */}
        <div className="lg:col-span-2">
          {selectedSession ? (
            <div className="glass-card-premium p-4 sm:p-6">
              <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between mb-4 sm:mb-6 gap-3">
                <div className="flex-1 min-w-0">
                  <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-1 sm:mb-2 truncate">
                    {selectedSessionData?.member_name || 'BC Session Checklist'}
                  </h2>
                  {selectedSessionData?.member_phone && (
                    <p className="text-xs sm:text-sm text-gray-600 truncate">Phone: {selectedSessionData.member_phone}</p>
                  )}
                </div>
                <div className="text-left sm:text-right flex-shrink-0">
                  <div className="text-xl sm:text-2xl font-black text-[#87CEEB] mb-0.5 sm:mb-1">{getCompletionPercentage()}%</div>
                  <div className="text-[10px] sm:text-xs text-gray-600 font-semibold">Complete</div>
                </div>
              </div>

              <div className="space-y-2 sm:space-y-3">
                {checklist.map((item) => (
                  <div
                    key={item.id}
                    className={`p-3 sm:p-4 rounded-lg sm:rounded-xl transition-all cursor-pointer ${
                      item.completed
                        ? 'bg-green-50 border-2 border-green-200'
                        : 'glass-card-premium border-2 border-transparent hover:border-[#87CEEB]/50'
                    }`}
                    onClick={() => toggleChecklistItem(item.id)}
                  >
                    <div className="flex items-center gap-2 sm:gap-3">
                      {item.completed ? (
                        <CheckCircle className="h-4 w-4 sm:h-5 sm:w-5 text-green-600 flex-shrink-0" />
                      ) : (
                        <Circle className="h-4 w-4 sm:h-5 sm:w-5 text-gray-400 flex-shrink-0" />
                      )}
                      <div className="flex-1 min-w-0">
                        <div className={`font-bold text-xs sm:text-sm ${item.completed ? 'text-gray-900 line-through' : 'text-gray-900'} break-words`}>
                          {item.label}
                        </div>
                        {item.completed && item.completed_at && (
                          <div className="text-[10px] sm:text-xs text-gray-600 mt-1 break-words">
                            Completed {format(new Date(item.completed_at), 'MMM dd, yyyy HH:mm')}
                            {item.completed_by && ` by ${item.completed_by}`}
                          </div>
                        )}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div className="glass-card-premium p-8 sm:p-12 text-center">
              <ClipboardCheck className="h-12 w-12 sm:h-16 sm:w-16 text-gray-400 mx-auto mb-3 sm:mb-4" />
              <p className="text-sm sm:text-base text-gray-600 font-semibold">Select a BC session to view checklist</p>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}