"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { CheckCircle, Circle, ClipboardList, User, Calendar } from "lucide-react"
import { format } from "date-fns"

type ChecklistItem = {
  id: string
  label: string
  completed: boolean
  completed_date?: string
  assigned_to?: string
}

export default function NewMemberChecklistPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [members, setMembers] = useState<any[]>([])
  const [selectedMember, setSelectedMember] = useState<string | null>(null)
  const [loading, setLoading] = useState(true)
  const [checklistTemplate, setChecklistTemplate] = useState<ChecklistItem[]>([])
  const [templateLoading, setTemplateLoading] = useState(true)

  // Fetch checklist template dynamically
  useEffect(() => {
    const fetchChecklistTemplate = async () => {
      try {
        setTemplateLoading(true)
        const userLocationId = session?.user?.location_id || null
        const params = {
          template_type: 'new_member',
          ...(userLocationId && { location_id: userLocationId })
        }
        
        const { configurationApi } = await import('@/lib/services/api.service')
        const templates = await configurationApi.getChecklistTemplates(params)
        
        if (templates && templates.length > 0) {
          // Use the first active template
          const template = templates[0]
          const items = Array.isArray(template.items) ? template.items : JSON.parse(template.items || '[]')
          setChecklistTemplate(items.map((item: any) => ({
            id: item.id,
            label: item.label,
            completed: false,
            description: item.description
          })))
        } else {
          // Fallback to default checklist
          setChecklistTemplate([
            { id: 'bc', label: 'BC (Body Composition)', completed: false },
            { id: 'nutrition', label: 'Nutrition Counselling', completed: false },
            { id: 'workout_card', label: 'Workout Card', completed: false },
            { id: 'diet_plan', label: 'Diet Plan', completed: false },
          ])
        }
      } catch (error) {
        console.error('Error fetching checklist template:', error)
        // Fallback to default checklist
        setChecklistTemplate([
          { id: 'bc', label: 'BC (Body Composition)', completed: false },
          { id: 'nutrition', label: 'Nutrition Counselling', completed: false },
          { id: 'workout_card', label: 'Workout Card', completed: false },
          { id: 'diet_plan', label: 'Diet Plan', completed: false },
        ])
      } finally {
        setTemplateLoading(false)
      }
    }

    if (session) {
      fetchChecklistTemplate()
    }
  }, [session])

  const fetchMembers = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          membersData = response.data.data
        }
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      // Filter members who joined in last 30 days
      const recentMembers = membersData.filter((m: any) => {
        const joinDate = new Date(m.join_date || m.created_at)
        const daysSinceJoin = (new Date().getTime() - joinDate.getTime()) / (1000 * 60 * 60 * 24)
        return daysSinceJoin <= 30
      })
      setMembers(recentMembers)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchMembers()
  }, [session, status, router])

  const getMemberChecklist = (member: any): ChecklistItem[] => {
    // If member already has a checklist, return it
    if (member.new_member_checklist && Array.isArray(member.new_member_checklist) && member.new_member_checklist.length > 0) {
      return member.new_member_checklist
    }
    
    // Return default checklist (will be initialized on first toggle)
    return checklistTemplate.map(item => ({
      ...item,
      completed: false
    }))
  }

  const initializeChecklistIfNeeded = async (member: any): Promise<ChecklistItem[]> => {
    // If member already has a checklist, return it
    if (member.new_member_checklist && Array.isArray(member.new_member_checklist) && member.new_member_checklist.length > 0) {
      return member.new_member_checklist
    }
    
    // If no checklist exists, initialize it in the database
    const initialChecklist = checklistTemplate.map(item => ({
      ...item,
      completed: false
    }))
    
    try {
      const userLocationId = session?.user?.location_id
      const updateData: any = {
        new_member_checklist: initialChecklist
      }
      if (userLocationId) {
        updateData.location_id = userLocationId
      }
      
      // Initialize checklist in database
      await membersApi.update(member.id || member._id, updateData)
      
      // Return the initialized checklist
      return initialChecklist
    } catch (error: any) {
      console.error("Error initializing checklist:", error)
      // Return default checklist even if save fails
      return initialChecklist
    }
  }

  const toggleChecklistItem = async (memberId: string, itemId: string) => {
    try {
      const member = members.find(m => (m.id || m._id) === memberId)
      if (!member) {
        toast.error("Member not found")
        return
      }

      // Initialize checklist if needed, then get it
      const checklist = await initializeChecklistIfNeeded(member)
      const itemToToggle = checklist.find(item => item.id === itemId)
      if (!itemToToggle) {
        toast.error("Checklist item not found")
        return
      }

      const isCurrentlyCompleted = itemToToggle.completed
      const updatedChecklist = checklist.map(item => 
        item.id === itemId 
          ? { 
              ...item, 
              completed: !isCurrentlyCompleted,
              completed_date: !isCurrentlyCompleted ? new Date().toISOString() : undefined,
              assigned_to: !isCurrentlyCompleted ? (session?.user?.email || session?.user?.name) : undefined
            }
          : item
      )

      const userLocationId = session?.user?.location_id
      const updateData: any = {
        new_member_checklist: updatedChecklist
      }
      if (userLocationId) {
        updateData.location_id = userLocationId
      }
      
      await membersApi.update(memberId, updateData)

      toast.success(`Checklist item ${!isCurrentlyCompleted ? 'completed' : 'unchecked'}`)
      await fetchMembers()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to update checklist")
    }
  }

  const getCompletionPercentage = (checklist: ChecklistItem[]) => {
    const completed = checklist.filter(item => item.completed).length
    return Math.round((completed / checklist.length) * 100)
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">New Member Checklist</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Track completion of BC, Nutrition Counselling, Workout Card, and Diet Plan for new members
        </p>
      </div>

      {/* Members List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Recent New Members (Last 30 Days)</h2>
        {loading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            <p className="ml-4 text-gray-600 font-semibold">Loading members...</p>
          </div>
        ) : members.length === 0 ? (
          <div className="text-center py-12">
            <ClipboardList className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No new members</h3>
            <p className="mt-1 text-sm text-gray-600 font-semibold">
              No members found who joined in the last 30 days
            </p>
          </div>
        ) : (
          <div className="space-y-4">
            {members.map((member: any) => {
              // Get checklist synchronously for display (will be initialized if needed on first click)
              const checklist = member.new_member_checklist && Array.isArray(member.new_member_checklist) && member.new_member_checklist.length > 0
                ? member.new_member_checklist
                : checklistTemplate.map(item => ({ ...item, completed: false }))
              const completion = getCompletionPercentage(checklist)

              return (
                <div key={member.id || member._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                  <div className="flex items-start justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                        <User size={20} className="text-[#10B981]" />
                      </div>
                      <div>
                        <h3 className="font-black text-lg text-gray-900">
                          {member.first_name || member.firstName} {member.last_name || member.lastName}
                        </h3>
                        <p className="text-sm text-gray-600 font-semibold">
                          Joined: {format(new Date(member.join_date || member.created_at), 'MMM dd, yyyy')}
                        </p>
                      </div>
                    </div>
                    <div className="text-right">
                      <div className="text-2xl font-black text-gray-900">{completion}%</div>
                      <div className="text-sm text-gray-600 font-semibold">Complete</div>
                    </div>
                  </div>

                  {/* Progress Bar */}
                  <div className="mb-4">
                    <div className="w-full bg-gray-200 rounded-full h-2.5">
                      <div 
                        className="bg-gradient-to-r from-[#87CEEB] to-[#5BA8D3] h-2.5 rounded-full transition-all"
                        style={{ width: `${completion}%` }}
                      />
                    </div>
                  </div>

                  {/* Checklist Items */}
                  <div className="space-y-2">
                    {checklist.map((item: ChecklistItem) => (
                      <div 
                        key={item.id} 
                        className="flex items-center justify-between p-3 glass-card-subtle rounded-xl cursor-pointer hover:border-[#87CEEB]/50 transition-all"
                        onClick={() => toggleChecklistItem(member.id || member._id, item.id)}
                      >
                        <div className="flex items-center gap-3">
                          {item.completed ? (
                            <CheckCircle size={20} className="text-green-600" />
                          ) : (
                            <Circle size={20} className="text-gray-400" />
                          )}
                          <span className={`font-bold ${item.completed ? 'text-gray-600 line-through' : 'text-gray-900'}`}>
                            {item.label}
                          </span>
                        </div>
                        {item.completed && item.completed_date && (
                          <span className="text-xs text-gray-600 font-semibold">
                            {format(new Date(item.completed_date), 'MMM dd')}
                          </span>
                        )}
                      </div>
                    ))}
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}

