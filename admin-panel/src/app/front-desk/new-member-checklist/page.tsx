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

  const defaultChecklist: ChecklistItem[] = [
    { id: 'bc', label: 'BC (Body Composition)', completed: false },
    { id: 'nutrition', label: 'Nutrition Counselling', completed: false },
    { id: 'workout_card', label: 'Workout Card', completed: false },
    { id: 'diet_plan', label: 'Diet Plan', completed: false },
  ]

  const fetchMembers = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await membersApi.getAll(locationParams)
      let membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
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
    return member.new_member_checklist || defaultChecklist.map(item => ({
      ...item,
      completed: false
    }))
  }

  const toggleChecklistItem = async (memberId: string, itemId: string) => {
    try {
      const member = members.find(m => (m.id || m._id) === memberId)
      if (!member) return

      const checklist = getMemberChecklist(member)
      const updatedChecklist = checklist.map(item => 
        item.id === itemId 
          ? { 
              ...item, 
              completed: !item.completed,
              completed_date: !item.completed ? format(new Date(), 'yyyy-MM-dd') : undefined,
              assigned_to: !item.completed ? session?.user?.email : undefined
            }
          : item
      )

      await membersApi.update(memberId, {
        new_member_checklist: updatedChecklist
      })

      toast.success("Checklist updated")
      fetchMembers()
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
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">New Member Checklist</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Track completion of BC, Nutrition Counselling, Workout Card, and Diet Plan for new members
        </p>
      </div>

      {/* Members List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : members.length === 0 ? (
            <div className="text-center py-12">
              <ClipboardList className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No new members</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No members found who joined in the last 30 days
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {members.map((member: any) => {
                const checklist = getMemberChecklist(member)
                const completion = getCompletionPercentage(checklist)

                return (
                  <div key={member.id || member._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between mb-4">
                      <div className="flex items-center gap-3">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <User size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">
                            {member.first_name || member.firstName} {member.last_name || member.lastName}
                          </h3>
                          <p className="text-sm text-white/70 font-semibold">
                            Joined: {format(new Date(member.join_date || member.created_at), 'MMM dd, yyyy')}
                          </p>
                        </div>
                      </div>
                      <div className="text-right">
                        <div className="text-2xl font-bold text-white">{completion}%</div>
                        <div className="text-sm text-white/70 font-semibold">Complete</div>
                      </div>
                    </div>

                    {/* Progress Bar */}
                    <div className="mb-4">
                      <div className="w-full bg-white/20 rounded-full h-2">
                        <div 
                          className="bg-gradient-to-r from-brand-light-blue to-brand-yellow h-2 rounded-full transition-all"
                          style={{ width: `${completion}%` }}
                        />
                      </div>
                    </div>

                    {/* Checklist Items */}
                    <div className="space-y-2">
                      {checklist.map((item) => (
                        <div 
                          key={item.id} 
                          className="flex items-center justify-between p-3 glass-list-item rounded-xl cursor-pointer hover:bg-white/20 transition-all"
                          onClick={() => toggleChecklistItem(member.id || member._id, item.id)}
                        >
                          <div className="flex items-center gap-3">
                            {item.completed ? (
                              <CheckCircle size={20} className="text-green-400" />
                            ) : (
                              <Circle size={20} className="text-white/40" />
                            )}
                            <span className={`font-semibold ${item.completed ? 'text-white line-through' : 'text-white'}`}>
                              {item.label}
                            </span>
                          </div>
                          {item.completed && item.completed_date && (
                            <span className="text-xs text-white/70 font-semibold">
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
    </div>
  )
}

