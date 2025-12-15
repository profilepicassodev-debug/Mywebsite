"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, frontDeskApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { PageContainer, PageHeader, Section } from "@/components/layout/PageContainer"
import { GlassButton } from "@/components/ui/GlassButton"
import { Dumbbell, Plus, User, Calendar, FileText, MapPin } from "lucide-react"
import { format } from "date-fns"

export default function WorkoutCardPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [workoutCards, setWorkoutCards] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    trainer_name: "",
    created_date: format(new Date(), 'yyyy-MM-dd'),
    notes: ""
  })

  const fetchWorkoutCards = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch workout cards - adjust API endpoint as needed
      const response = await membersApi.getAll(locationParams)
      let membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      // Extract workout cards from members
      const cards: any[] = []
      membersData.forEach((member: any) => {
        if (member.workout_card) {
          cards.push({
            ...member.workout_card,
            member_id: member.id || member._id,
            member_name: `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()
          })
        }
      })
      setWorkoutCards(cards)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch workout cards")
      setWorkoutCards([])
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
    fetchWorkoutCards()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Update member with workout card
      const userLocationId = session?.user?.location_id
      const updateData: any = {
        workout_card: {
          trainer_name: formData.trainer_name,
          created_date: formData.created_date,
          notes: formData.notes
        }
      }
      
      // Include location_id if available
      if (userLocationId) {
        updateData.location_id = userLocationId
      }
      
      await membersApi.update(formData.member_id, updateData)
      toast.success("Workout card created successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        trainer_name: "",
        created_date: format(new Date(), 'yyyy-MM-dd'),
        notes: ""
      })
      fetchWorkoutCards()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create workout card")
    }
  }

  return (
    <PageContainer
      title="Workout Cards"
      subtitle="Manage workout cards for new members"
      actions={
        <GlassButton onClick={() => setShowForm(!showForm)}>
          <Plus className="h-4 w-4 mr-2" />
          {showForm ? 'Cancel' : 'Create Card'}
        </GlassButton>
      }
    >
      {showForm && (
        <Section className="mb-6">
          <div className="bg-white rounded-2xl border-2 border-gray-300 p-6 shadow-lg">
            <h2 className="text-xl font-black text-gray-900 mb-6">Create Workout Card</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                >
                  <option value="" className="text-gray-900 bg-white">Select Member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id} className="text-gray-900 bg-white">
                      {`${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()} - {member.member_id || member.id}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Trainer Name *</label>
                <input
                  type="text"
                  required
                  value={formData.trainer_name}
                  onChange={(e) => setFormData({...formData, trainer_name: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                  placeholder="Enter trainer name"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Created Date *</label>
                <input
                  type="date"
                  required
                  value={formData.created_date}
                  onChange={(e) => setFormData({...formData, created_date: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                  rows={3}
                  placeholder="Enter notes"
                />
              </div>
              <div className="flex gap-3">
                <button type="submit" className="btn-glass-primary font-bold">Create</button>
                <button type="button" onClick={() => setShowForm(false)} className="btn-glass-premium font-bold">
                  Cancel
                </button>
              </div>
            </form>
          </div>
        </Section>
      )}

      <Section title="Workout Cards">
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-white"></div>
          </div>
        ) : workoutCards.length === 0 ? (
          <div className="glass-card-premium p-12 text-center rounded-2xl border-2 border-white/60">
            <Dumbbell className="h-16 w-16 mx-auto mb-4 text-gray-400" />
            <p className="text-gray-600 font-semibold">No workout cards found</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {workoutCards.map((card: any) => (
              <div key={card.id || card.member_id} className="glass-card-premium p-6 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                <div className="flex items-start justify-between">
                  <div className="flex items-start space-x-4">
                    <div className="p-3 bg-[#87CEEB]/20 rounded-xl">
                      <Dumbbell className="h-6 w-6 text-[#87CEEB]" />
                    </div>
                    <div>
                      <h3 className="text-lg font-black text-gray-900 mb-1">
                        {card.member_name || 'Unknown Member'}
                      </h3>
                      <p className="text-sm text-gray-600 font-semibold mb-2">ID: {card.member_id}</p>
                      <div className="flex flex-wrap gap-4 text-sm">
                        <div className="flex items-center space-x-2">
                          <User className="h-4 w-4 text-gray-600" />
                          <span className="text-gray-900 font-bold">Trainer: {card.trainer_name || 'N/A'}</span>
                        </div>
                        <div className="flex items-center space-x-2">
                          <Calendar className="h-4 w-4 text-gray-600" />
                          <span className="text-gray-900 font-bold">
                            Created: {card.created_date ? format(new Date(card.created_date), 'dd MMM yyyy') : 'N/A'}
                          </span>
                        </div>
                      </div>
                      {card.notes && (
                        <div className="mt-3 flex items-start space-x-2">
                          <FileText className="h-4 w-4 text-gray-600 mt-1" />
                          <p className="text-sm text-gray-600 font-semibold">{card.notes}</p>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </Section>
    </PageContainer>
  )
}

