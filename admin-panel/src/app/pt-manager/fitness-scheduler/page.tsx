"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, trainerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { ArrowLeft, Plus, User, Calendar, Save, Dumbbell, Edit, Eye, Trash2, Search } from "lucide-react"
import { format } from "date-fns"

interface Exercise {
  name: string
  weight: string
  reps: string
  sets: string
}

export default function FitnessSchedulerPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [members, setMembers] = useState<any[]>([])
  const [filteredMembers, setFilteredMembers] = useState<any[]>([])
  const [schedules, setSchedules] = useState<any[]>([])
  const [selectedMember, setSelectedMember] = useState<string | null>(null)
  const [selectedSchedule, setSelectedSchedule] = useState<string | null>(null)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [showForm, setShowForm] = useState(false)
  const [searchTerm, setSearchTerm] = useState("")
  const [viewMode, setViewMode] = useState(false)
  
  const [formData, setFormData] = useState({
    member_id: '',
    membership_no: '',
    name: '',
    age: '',
    weight: '',
    height: '',
    facility: '',
    start_date: format(new Date(), 'yyyy-MM-dd'),
    end_date: '',
    warmup: '',
    section1: [] as Exercise[],
    section2: [] as Exercise[],
    section3: [] as Exercise[],
    section4: [] as Exercise[],
    cardio: {
      prog_mnl: '',
      level_gd: '',
      rpm_step: '',
      min_km: '',
      kcal: '',
      thr: ''
    },
    special_instructions: {
      abs_priority: [] as Exercise[]
    },
    cool_down: '',
    // Paper template footer fields
    gym_history: '',
    sports: '',
    eatout: '',
    walks: '',
    lifestyle: '',
    travel: '',
    target: '',
    health_problems: '',
    precautions: '',
    suggested_exercise: '',
    next_bc_date: '',
    instructor_sign: '',
    member_sign: '',
    floor_manager_sign: ''
  })

  const userRole = session?.user?.role || ''
  const canEdit = ['pt_manager', 'trainer', 'admin', 'super_admin', 'superadmin'].includes(userRole)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'trainer', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(userRole)) {
      router.push("/login")
      return
    }
    fetchMembers()
    fetchSchedules()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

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
      
      return name.includes(search) || memberId.includes(search) || phone.includes(search)
    })
    setFilteredMembers(filtered)
  }, [searchTerm, members])

  const fetchMembers = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      let membersData: any[] = []
      
      if (userRole === 'trainer') {
        // For trainers, fetch only assigned members via PT sessions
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
            const membersResponse = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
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
          const membersResponse = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
          if (membersResponse?.data) {
            if (Array.isArray(membersResponse.data)) {
              membersData = membersResponse.data
            } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
              membersData = membersResponse.data.data
            }
          }
        }
      } else {
        // For PT Managers and admins, fetch all members
        const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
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

  const fetchSchedules = async () => {
    try {
      const response = await trainerApi.getFitnessSchedules({ limit: 100 })
      setSchedules(Array.isArray(response) ? response : (response?.data || []))
    } catch (error: any) {
      console.error("Error fetching schedules:", error)
      // Don't show error toast as schedules might be empty initially
    }
  }

  const handleMemberSelect = (memberId: string, scheduleId?: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    if (member) {
      setSelectedMember(memberId)
      setSelectedSchedule(scheduleId || null)
      
      if (scheduleId) {
        // Load existing schedule
        const schedule = schedules.find(s => s.id === scheduleId)
        if (schedule) {
          setFormData({
            member_id: schedule.member_id,
            membership_no: schedule.membership_no || member.member_id || '',
            name: schedule.member_name || `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim(),
            age: schedule.age || '',
            weight: schedule.weight || '',
            height: schedule.height || '',
            facility: schedule.facility || '',
            start_date: schedule.start_date || format(new Date(), 'yyyy-MM-dd'),
            end_date: schedule.end_date || '',
            warmup: schedule.warmup || '',
            section1: schedule.section1 || [],
            section2: schedule.section2 || [],
            section3: schedule.section3 || [],
            section4: schedule.section4 || [],
            cardio: schedule.cardio || {
              prog_mnl: '',
              level_gd: '',
              rpm_step: '',
              min_km: '',
              kcal: '',
              thr: ''
            },
            special_instructions: schedule.special_instructions || { abs_priority: [] },
            cool_down: schedule.cool_down || '',
            gym_history: schedule.gym_history || '',
            sports: schedule.sports || '',
            eatout: schedule.eatout || '',
            walks: schedule.walks || '',
            lifestyle: schedule.lifestyle || '',
            travel: schedule.travel || '',
            target: schedule.target || '',
            health_problems: schedule.health_problems || '',
            precautions: schedule.precautions || '',
            suggested_exercise: schedule.suggested_exercise || '',
            next_bc_date: schedule.next_bc_date || '',
            instructor_sign: schedule.instructor_sign || '',
            member_sign: schedule.member_sign || '',
            floor_manager_sign: schedule.floor_manager_sign || ''
          })
          setViewMode(false)
        }
      } else {
        // New schedule - pre-fill with member info
        setFormData({
          ...formData,
          member_id: memberId,
          membership_no: member.member_id || member.id?.substring(0, 8) || '',
          name: `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim(),
          age: member.age?.toString() || '',
          weight: member.weight?.toString() || '',
          height: member.height?.toString() || '',
          facility: member.membership_type || member.membership_plan || '',
          start_date: member.membership_start || member.start_date || format(new Date(), 'yyyy-MM-dd'),
          end_date: member.membership_end || member.end_date || '',
          gym_history: '',
          sports: '',
          eatout: '',
          walks: '',
          lifestyle: '',
          travel: '',
          target: '',
          health_problems: '',
          precautions: '',
          suggested_exercise: '',
          next_bc_date: '',
          instructor_sign: session?.user?.name || session?.user?.email || '',
          member_sign: '',
          floor_manager_sign: ''
        })
        setViewMode(false)
      }
      setShowForm(true)
    }
  }

  const handleViewSchedule = (scheduleId: string) => {
    const schedule = schedules.find(s => s.id === scheduleId)
    if (schedule) {
      const member = members.find(m => (m.id || m._id) === schedule.member_id)
      if (member) {
        setSelectedMember(schedule.member_id)
        setSelectedSchedule(scheduleId)
        setViewMode(true)
        setFormData({
          member_id: schedule.member_id,
          membership_no: schedule.membership_no || member.member_id || '',
          name: schedule.member_name || `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim(),
          age: schedule.age || '',
          weight: schedule.weight || '',
          height: schedule.height || '',
          facility: schedule.facility || '',
          start_date: schedule.start_date || format(new Date(), 'yyyy-MM-dd'),
          end_date: schedule.end_date || '',
          warmup: schedule.warmup || '',
          section1: schedule.section1 || [],
          section2: schedule.section2 || [],
          section3: schedule.section3 || [],
          section4: schedule.section4 || [],
          cardio: schedule.cardio || {
            prog_mnl: '',
            level_gd: '',
            rpm_step: '',
            min_km: '',
            kcal: '',
            thr: ''
          },
          special_instructions: schedule.special_instructions || { abs_priority: [] },
          cool_down: schedule.cool_down || '',
          gym_history: schedule.gym_history || '',
          sports: schedule.sports || '',
          eatout: schedule.eatout || '',
          walks: schedule.walks || '',
          lifestyle: schedule.lifestyle || '',
          travel: schedule.travel || '',
          target: schedule.target || '',
          health_problems: schedule.health_problems || '',
          precautions: schedule.precautions || '',
          suggested_exercise: schedule.suggested_exercise || '',
          next_bc_date: schedule.next_bc_date || '',
          instructor_sign: schedule.instructor_sign || '',
          member_sign: schedule.member_sign || '',
          floor_manager_sign: schedule.floor_manager_sign || ''
        })
        setShowForm(true)
      }
    }
  }

  const addExercise = (section: 'section1' | 'section2' | 'section3' | 'section4' | 'abs_priority') => {
    if (section === 'abs_priority') {
      setFormData({
        ...formData,
        special_instructions: {
          ...formData.special_instructions,
          abs_priority: [...formData.special_instructions.abs_priority, { name: '', weight: '', reps: '', sets: '' }]
        }
      })
    } else {
      setFormData({
        ...formData,
        [section]: [...formData[section], { name: '', weight: '', reps: '', sets: '' }]
      })
    }
  }

  const updateExercise = (section: 'section1' | 'section2' | 'section3' | 'section4' | 'abs_priority', index: number, field: keyof Exercise, value: string) => {
    if (section === 'abs_priority') {
      const updated = [...formData.special_instructions.abs_priority]
      updated[index] = { ...updated[index], [field]: value }
      setFormData({
        ...formData,
        special_instructions: {
          ...formData.special_instructions,
          abs_priority: updated
        }
      })
    } else {
      const updated = [...formData[section]]
      updated[index] = { ...updated[index], [field]: value }
      setFormData({
        ...formData,
        [section]: updated
      })
    }
  }

  const removeExercise = (section: 'section1' | 'section2' | 'section3' | 'section4' | 'abs_priority', index: number) => {
    if (section === 'abs_priority') {
      const updated = formData.special_instructions.abs_priority.filter((_, i) => i !== index)
      setFormData({
        ...formData,
        special_instructions: {
          ...formData.special_instructions,
          abs_priority: updated
        }
      })
    } else {
      const updated = formData[section].filter((_, i) => i !== index)
      setFormData({
        ...formData,
        [section]: updated
      })
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!formData.member_id) {
      toast.error("Please select a member")
      return
    }

    try {
      setSaving(true)
      
      const scheduleData = {
        ...formData,
        member_id: formData.member_id,
        member_name: formData.name,
      }

      if (selectedSchedule) {
        // Update existing schedule
        await trainerApi.updateFitnessSchedule(selectedSchedule, scheduleData)
        toast.success("Fitness schedule updated successfully")
      } else {
        // Create new schedule
        await trainerApi.createFitnessSchedule(scheduleData)
        toast.success("Fitness schedule created successfully")
      }
      
      setShowForm(false)
      setSelectedMember(null)
      setSelectedSchedule(null)
      setViewMode(false)
      setFormData({
        member_id: '',
        membership_no: '',
        name: '',
        age: '',
        weight: '',
        height: '',
        facility: '',
        start_date: format(new Date(), 'yyyy-MM-dd'),
        end_date: '',
        warmup: '',
        section1: [],
        section2: [],
        section3: [],
        section4: [],
        cardio: {
          prog_mnl: '',
          level_gd: '',
          rpm_step: '',
          min_km: '',
          kcal: '',
          thr: ''
        },
        special_instructions: {
          abs_priority: []
        },
        cool_down: '',
        gym_history: '',
        sports: '',
        eatout: '',
        walks: '',
        lifestyle: '',
        travel: '',
        target: '',
        health_problems: '',
        precautions: '',
        suggested_exercise: '',
        next_bc_date: '',
        instructor_sign: '',
        member_sign: '',
        floor_manager_sign: ''
      })
      fetchSchedules()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save fitness schedule")
    } finally {
      setSaving(false)
    }
  }

  const handleDelete = async (scheduleId: string) => {
    if (!confirm("Are you sure you want to delete this fitness schedule?")) return
    
    try {
      await trainerApi.deleteFitnessSchedule(scheduleId)
      toast.success("Fitness schedule deleted successfully")
      fetchSchedules()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete fitness schedule")
    }
  }

  const renderExerciseSection = (
    title: string,
    section: 'section1' | 'section2' | 'section3' | 'section4' | 'abs_priority',
    exercises: Exercise[]
  ) => {
    return (
      <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-lg font-black text-gray-900">{title}</h3>
          {!viewMode && canEdit && (
            <button
              type="button"
              onClick={() => addExercise(section)}
              className="btn-glass-primary text-xs px-3 py-1.5 font-bold"
            >
              <Plus className="h-3 w-3 inline mr-1" />
              Add Exercise
            </button>
          )}
        </div>
        
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b-2 border-gray-400">
                <th className="text-left p-2 font-black text-gray-900">Exercise Routine</th>
                <th className="text-left p-2 font-black text-gray-900">Wt.</th>
                <th className="text-left p-2 font-black text-gray-900">Rep.</th>
                <th className="text-left p-2 font-black text-gray-900">Set.</th>
                {!viewMode && canEdit && (
                  <th className="text-left p-2 font-black text-gray-900">Actions</th>
                )}
              </tr>
            </thead>
            <tbody>
              {exercises.length === 0 ? (
                <tr>
                  <td colSpan={viewMode ? 4 : 5} className="p-4 text-center text-gray-500 font-semibold">
                    No exercises added.
                  </td>
                </tr>
              ) : (
                exercises.map((exercise, index) => (
                  <tr key={index} className="border-b border-gray-200">
                    <td className="p-2">
                      {viewMode ? (
                        <span className="font-semibold text-sm">{exercise.name || '-'}</span>
                      ) : (
                        <input
                          type="text"
                          value={exercise.name}
                          onChange={(e) => updateExercise(section, index, 'name', e.target.value)}
                          disabled={viewMode}
                          className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                          placeholder="Exercise name"
                        />
                      )}
                    </td>
                    <td className="p-2">
                      {viewMode ? (
                        <span className="font-semibold text-sm">{exercise.weight || '-'}</span>
                      ) : (
                        <input
                          type="text"
                          value={exercise.weight}
                          onChange={(e) => updateExercise(section, index, 'weight', e.target.value)}
                          disabled={viewMode}
                          className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                          placeholder="Weight"
                        />
                      )}
                    </td>
                    <td className="p-2">
                      {viewMode ? (
                        <span className="font-semibold text-sm">{exercise.reps || '-'}</span>
                      ) : (
                        <input
                          type="text"
                          value={exercise.reps}
                          onChange={(e) => updateExercise(section, index, 'reps', e.target.value)}
                          disabled={viewMode}
                          className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                          placeholder="Reps"
                        />
                      )}
                    </td>
                    <td className="p-2">
                      {viewMode ? (
                        <span className="font-semibold text-sm">{exercise.sets || '-'}</span>
                      ) : (
                        <input
                          type="text"
                          value={exercise.sets}
                          onChange={(e) => updateExercise(section, index, 'sets', e.target.value)}
                          disabled={viewMode}
                          className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                          placeholder="Sets"
                        />
                      )}
                    </td>
                    {!viewMode && canEdit && (
                      <td className="p-2">
                        <button
                          type="button"
                          onClick={() => removeExercise(section, index)}
                          className="text-red-600 hover:text-red-800 font-bold text-xs"
                        >
                          Remove
                        </button>
                      </td>
                    )}
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    )
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <button
            onClick={() => {
              if (userRole === 'trainer') router.push("/trainer/pt-sessions")
              else router.push("/pt-manager/sessions")
            }}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              Fitness Scheduler
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              {userRole === 'trainer' ? 'Create and manage workout schedules for your assigned members' : 'Create and manage workout schedules for members'}
            </p>
          </div>
        </div>
        {canEdit && (
          <button
            onClick={() => {
              setShowForm(!showForm)
              setViewMode(false)
              setSelectedMember(null)
              setSelectedSchedule(null)
            }}
            className="btn-glass-primary flex items-center justify-center gap-2 px-4 py-2 text-sm font-bold w-full sm:w-auto"
          >
            <Plus className="h-4 w-4" />
            {showForm ? 'Cancel' : 'New Scheduler'}
          </button>
        )}
      </div>

      {/* Member List & Schedules */}
      {!showForm && (
        <div className="space-y-6">
          {/* Search */}
          <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
            <div className="relative mb-4">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="text"
                placeholder="Search members by name, ID, or phone..."
                className="w-full pl-10 pr-3 py-2 bg-white/50 border-white/20 rounded-xl focus:bg-white/70 focus:border-[#87CEEB]/60 text-sm font-semibold"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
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
                   userRole === 'trainer' ? 'No assigned members found' : 'No members found'}
                </p>
              </div>
            ) : (
              <div className="grid gap-4">
                {filteredMembers.map((member: any) => {
                  const memberSchedules = schedules.filter(s => s.member_id === (member.id || member._id))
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
                          {memberSchedules.length > 0 && (
                            <div className="mt-3">
                              <p className="text-xs text-gray-600 font-semibold mb-2">Existing Schedules:</p>
                              <div className="flex flex-wrap gap-2">
                                {memberSchedules.map((schedule: any) => (
                                  <div key={schedule.id} className="flex items-center gap-2 bg-gray-50 rounded px-2 py-1 text-xs">
                                    <span className="font-semibold text-gray-900">
                                      {schedule.start_date ? format(new Date(schedule.start_date), 'MMM dd, yyyy') : 'No date'}
                                    </span>
                                    {!viewMode && canEdit && (
                                      <>
                                        <button
                                          onClick={() => handleViewSchedule(schedule.id)}
                                          className="text-[#87CEEB] hover:text-[#87CEEB]/70"
                                          title="View"
                                        >
                                          <Eye className="h-3 w-3" />
                                        </button>
                                        <button
                                          onClick={() => handleMemberSelect(member.id || member._id, schedule.id)}
                                          className="text-blue-600 hover:text-blue-800"
                                          title="Edit"
                                        >
                                          <Edit className="h-3 w-3" />
                                        </button>
                                        <button
                                          onClick={() => handleDelete(schedule.id)}
                                          className="text-red-600 hover:text-red-800"
                                          title="Delete"
                                        >
                                          <Trash2 className="h-3 w-3" />
                                        </button>
                                      </>
                                    )}
                                  </div>
                                ))}
                              </div>
                            </div>
                          )}
                        </div>
                        <div className="flex gap-2 ml-4">
                          {canEdit && (
                            <button
                              onClick={() => handleMemberSelect(member.id || member._id)}
                              className="p-2 bg-[#87CEEB]/20 rounded-lg hover:bg-[#87CEEB]/30 transition-all"
                              title="Create New Schedule"
                            >
                              <Plus className="h-5 w-5 text-[#87CEEB]" />
                            </button>
                          )}
                          {memberSchedules.length > 0 && (
                            <button
                              onClick={() => handleViewSchedule(memberSchedules[0].id)}
                              className="p-2 bg-[#87CEEB]/20 rounded-lg hover:bg-[#87CEEB]/30 transition-all"
                              title="View Latest Schedule"
                            >
                              <Eye className="h-5 w-5 text-[#87CEEB]" />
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
        </div>
      )}

      {/* Form */}
      {showForm && (
        <form onSubmit={handleSubmit} className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          {viewMode && (
            <div className="mb-4 p-3 bg-yellow-100 border-2 border-yellow-400 rounded-lg">
              <p className="text-sm font-bold text-yellow-800">View-Only Mode</p>
            </div>
          )}
          
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-black text-gray-900">FITNESS SCHEDULER</h2>
            <div className="text-right">
              <div className="text-2xl font-black text-red-600 border-4 border-red-600 rounded-lg w-16 h-16 flex items-center justify-center">
                W
              </div>
            </div>
          </div>

          {/* Member Selection - Only show if creating new schedule */}
          {!selectedMember && canEdit && (
            <div className="mb-6">
              <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
              <select
                required
                value={formData.member_id || ''}
                onChange={(e) => handleMemberSelect(e.target.value)}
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
              <p className="text-sm font-bold text-gray-900">Member: {formData.name}</p>
              <p className="text-xs text-gray-600">Member No: {formData.membership_no}</p>
            </div>
          )}

          {/* Member Info Grid */}
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Membership No.</label>
              <input
                type="text"
                value={formData.membership_no}
                onChange={(e) => setFormData({ ...formData, membership_no: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Name (M)</label>
              <input
                type="text"
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Age</label>
              <input
                type="text"
                value={formData.age}
                onChange={(e) => setFormData({ ...formData, age: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Wt. / Ht.</label>
              <div className="flex gap-1">
                <input
                  type="text"
                  value={formData.weight}
                  onChange={(e) => setFormData({ ...formData, weight: e.target.value })}
                  disabled={viewMode}
                  className={`w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                  placeholder="Wt"
                />
                <input
                  type="text"
                  value={formData.height}
                  onChange={(e) => setFormData({ ...formData, height: e.target.value })}
                  disabled={viewMode}
                  className={`w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                  placeholder="Ht"
                />
              </div>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Facility</label>
              <input
                type="text"
                value={formData.facility}
                onChange={(e) => setFormData({ ...formData, facility: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Start Date</label>
              <input
                type="date"
                value={formData.start_date}
                onChange={(e) => setFormData({ ...formData, start_date: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">End Date</label>
              <input
                type="date"
                value={formData.end_date}
                onChange={(e) => setFormData({ ...formData, end_date: e.target.value })}
                disabled={viewMode}
                className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
              />
            </div>
          </div>

          {/* Warm-up */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-lg font-black text-gray-900 mb-3">Warm-up</h3>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Specific Warm-up</label>
              {viewMode ? (
                <p className="text-sm font-semibold text-gray-900">{formData.warmup || '-'}</p>
              ) : (
                <input
                  type="text"
                  value={formData.warmup}
                  onChange={(e) => setFormData({ ...formData, warmup: e.target.value })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="e.g., Joint Rotations 5 to 10 min"
                />
              )}
            </div>
          </div>

          {/* Exercise Sections */}
          {renderExerciseSection('Section 1', 'section1', formData.section1)}
          {renderExerciseSection('Section 2', 'section2', formData.section2)}
          {renderExerciseSection('Section 3', 'section3', formData.section3)}
          {renderExerciseSection('Section 4', 'section4', formData.section4)}

          {/* Cardio Vascular */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-lg font-black text-gray-900 mb-4">Cardio Vascular</h3>
            <div className="grid grid-cols-2 md:grid-cols-6 gap-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Prog/Mnl</label>
                {viewMode ? (
                  <p className="text-sm font-semibold text-gray-900">{formData.cardio.prog_mnl || '-'}</p>
                ) : (
                  <input
                    type="text"
                    value={formData.cardio.prog_mnl}
                    onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, prog_mnl: e.target.value } })}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  />
                )}
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Level/Gd</label>
                {viewMode ? (
                  <p className="text-sm font-semibold text-gray-900">{formData.cardio.level_gd || '-'}</p>
                ) : (
                  <input
                    type="text"
                    value={formData.cardio.level_gd}
                    onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, level_gd: e.target.value } })}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  />
                )}
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">RPM/Step</label>
                {viewMode ? (
                  <p className="text-sm font-semibold text-gray-900">{formData.cardio.rpm_step || '-'}</p>
                ) : (
                  <input
                    type="text"
                    value={formData.cardio.rpm_step}
                    onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, rpm_step: e.target.value } })}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  />
                )}
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Min/Km</label>
                {viewMode ? (
                  <p className="text-sm font-semibold text-gray-900">{formData.cardio.min_km || '-'}</p>
                ) : (
                  <input
                    type="text"
                    value={formData.cardio.min_km}
                    onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, min_km: e.target.value } })}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  />
                )}
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Kcal</label>
                {viewMode ? (
                  <p className="text-sm font-semibold text-gray-900">{formData.cardio.kcal || '-'}</p>
                ) : (
                  <input
                    type="text"
                    value={formData.cardio.kcal}
                    onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, kcal: e.target.value } })}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  />
                )}
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">THR</label>
                {viewMode ? (
                  <p className="text-sm font-semibold text-gray-900">{formData.cardio.thr || '-'}</p>
                ) : (
                  <input
                    type="text"
                    value={formData.cardio.thr}
                    onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, thr: e.target.value } })}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  />
                )}
              </div>
            </div>
          </div>

          {/* Special Instructions - Abs & Priority Training */}
          {renderExerciseSection('Special Instructions - Abs & Priority Training', 'abs_priority', formData.special_instructions.abs_priority)}

          {/* Cool Down */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-lg font-black text-gray-900 mb-3">Cool Down</h3>
            {viewMode ? (
              <p className="text-sm font-semibold text-gray-900">{formData.cool_down || '-'}</p>
            ) : (
              <input
                type="text"
                value={formData.cool_down}
                onChange={(e) => setFormData({ ...formData, cool_down: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                placeholder="e.g., Shavasan"
              />
            )}
          </div>

          {/* Member History / Health Problems / Precautions (Paper footer) */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-lg font-black text-gray-900 mb-4">Member History & Notes</h3>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Gym His</label>
                <input
                  type="text"
                  value={(formData as any).gym_history}
                  onChange={(e) => setFormData({ ...formData, gym_history: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Sports</label>
                <input
                  type="text"
                  value={(formData as any).sports}
                  onChange={(e) => setFormData({ ...formData, sports: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Eatout</label>
                <input
                  type="text"
                  value={(formData as any).eatout}
                  onChange={(e) => setFormData({ ...formData, eatout: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Walks</label>
                <input
                  type="text"
                  value={(formData as any).walks}
                  onChange={(e) => setFormData({ ...formData, walks: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Life Style</label>
                <input
                  type="text"
                  value={(formData as any).lifestyle}
                  onChange={(e) => setFormData({ ...formData, lifestyle: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Travel</label>
                <input
                  type="text"
                  value={(formData as any).travel}
                  onChange={(e) => setFormData({ ...formData, travel: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Target</label>
                <input
                  type="text"
                  value={(formData as any).target}
                  onChange={(e) => setFormData({ ...formData, target: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Health Problems</label>
                <input
                  type="text"
                  value={(formData as any).health_problems}
                  onChange={(e) => setFormData({ ...formData, health_problems: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Precautions/Suggested exercise</label>
                <input
                  type="text"
                  value={(formData as any).precautions}
                  onChange={(e) => setFormData({ ...formData, precautions: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Next BC Date</label>
                <input
                  type="date"
                  value={(formData as any).next_bc_date}
                  onChange={(e) => setFormData({ ...formData, next_bc_date: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mt-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Instructor's Sign</label>
                <input
                  type="text"
                  value={(formData as any).instructor_sign}
                  onChange={(e) => setFormData({ ...formData, instructor_sign: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Member's Sign</label>
                <input
                  type="text"
                  value={(formData as any).member_sign}
                  onChange={(e) => setFormData({ ...formData, member_sign: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Floor Manager</label>
                <input
                  type="text"
                  value={(formData as any).floor_manager_sign}
                  onChange={(e) => setFormData({ ...formData, floor_manager_sign: e.target.value } as any)}
                  disabled={viewMode}
                  className={`w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm ${viewMode ? 'bg-gray-100' : ''}`}
                />
              </div>
            </div>
          </div>

          {/* Abbreviations */}
          <div className="mb-6 bg-gray-50 border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-sm font-black text-gray-900 mb-2">Abbreviations:</h3>
            <p className="text-xs text-gray-700 font-semibold">
              BBL-Barbell, D/B-Dumbell, M/C-Machine, Sho-Shoulder, Ext-Extension, Bo-Bentover
            </p>
          </div>

          {/* Instructions */}
          <div className="mb-6 bg-yellow-50 border-2 border-yellow-300 rounded-lg p-4">
            <h3 className="text-sm font-black text-gray-900 mb-2">Note:</h3>
            <ul className="text-xs text-gray-700 font-semibold space-y-1 list-disc list-inside">
              <li>Please get your attendance regularly</li>
              <li>Please get Guidance from Dietitian.</li>
              <li>Please avoid Empty Stomach Workout.</li>
            </ul>
          </div>

          {!viewMode && canEdit && (
            <div className="flex gap-3">
              <button type="submit" disabled={saving} className="btn-glass-primary font-bold">
                {saving ? 'Saving...' : <><Save className="h-4 w-4 inline mr-2" />{selectedSchedule ? 'Update' : 'Save'} Scheduler</>}
              </button>
              <button type="button" onClick={() => {
                setShowForm(false)
                setSelectedMember(null)
                setSelectedSchedule(null)
                setViewMode(false)
              }} className="btn-glass-premium font-bold">
                Cancel
              </button>
            </div>
          )}
          {viewMode && (
            <div className="flex gap-3">
              <button type="button" onClick={() => {
                setShowForm(false)
                setSelectedMember(null)
                setSelectedSchedule(null)
                setViewMode(false)
              }} className="btn-glass-premium font-bold">
                Close
              </button>
            </div>
          )}
        </form>
      )}
    </div>
  )
}
