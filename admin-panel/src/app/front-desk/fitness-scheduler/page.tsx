"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { ArrowLeft, Plus, User, Calendar, Save, Dumbbell } from "lucide-react"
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
  const [selectedMember, setSelectedMember] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [showForm, setShowForm] = useState(false)
  
  const [formData, setFormData] = useState({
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
    cool_down: ''
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin', 'trainer', 'pt_manager']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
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
      
      const response = await membersApi.getAll({ limit: 5000, page: 1 })
      
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          membersData = response.data.data
        }
      }

      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  const handleMemberSelect = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    if (member) {
      setSelectedMember(memberId)
      setFormData({
        ...formData,
        membership_no: member.member_id || member.id?.substring(0, 8) || '',
        name: `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim(),
        age: member.age?.toString() || '',
        weight: member.weight?.toString() || '',
        height: member.height?.toString() || '',
        facility: member.membership_type || member.membership_plan || '',
        start_date: member.membership_start || member.start_date || format(new Date(), 'yyyy-MM-dd'),
        end_date: member.membership_end || member.end_date || ''
      })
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
    if (!selectedMember) {
      toast.error("Please select a member")
      return
    }

    try {
      setSaving(true)
      const userLocationId = session?.user?.location_id
      
      const schedulerData = {
        ...formData,
        created_at: new Date().toISOString(),
        created_by: session?.user?.id,
        location_id: userLocationId
      }

      const member = members.find(m => (m.id || m._id) === selectedMember)
      const existingSchedulers = member?.fitness_scheduler || []
      
      const updateData: any = {
        fitness_scheduler: [...(Array.isArray(existingSchedulers) ? existingSchedulers : []), schedulerData]
      }

      if (userLocationId) {
        updateData.location_id = userLocationId
      }

      await membersApi.update(selectedMember, updateData)
      toast.success("Fitness scheduler created successfully")
      setShowForm(false)
      setFormData({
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
        cool_down: ''
      })
      setSelectedMember(null)
      fetchMembers()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save fitness scheduler")
    } finally {
      setSaving(false)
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
          <button
            type="button"
            onClick={() => addExercise(section)}
            className="btn-glass-primary text-xs px-3 py-1.5 font-bold"
          >
            <Plus className="h-3 w-3 inline mr-1" />
            Add Exercise
          </button>
        </div>
        
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b-2 border-gray-400">
                <th className="text-left p-2 font-black text-gray-900">Exercise Routine</th>
                <th className="text-left p-2 font-black text-gray-900">Wt.</th>
                <th className="text-left p-2 font-black text-gray-900">Rep.</th>
                <th className="text-left p-2 font-black text-gray-900">Set.</th>
                <th className="text-left p-2 font-black text-gray-900">Actions</th>
              </tr>
            </thead>
            <tbody>
              {exercises.length === 0 ? (
                <tr>
                  <td colSpan={5} className="p-4 text-center text-gray-500 font-semibold">
                    No exercises added. Click "Add Exercise" to add one.
                  </td>
                </tr>
              ) : (
                exercises.map((exercise, index) => (
                  <tr key={index} className="border-b border-gray-200">
                    <td className="p-2">
                      <input
                        type="text"
                        value={exercise.name}
                        onChange={(e) => updateExercise(section, index, 'name', e.target.value)}
                        className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                        placeholder="Exercise name"
                      />
                    </td>
                    <td className="p-2">
                      <input
                        type="text"
                        value={exercise.weight}
                        onChange={(e) => updateExercise(section, index, 'weight', e.target.value)}
                        className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                        placeholder="Weight"
                      />
                    </td>
                    <td className="p-2">
                      <input
                        type="text"
                        value={exercise.reps}
                        onChange={(e) => updateExercise(section, index, 'reps', e.target.value)}
                        className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                        placeholder="Reps"
                      />
                    </td>
                    <td className="p-2">
                      <input
                        type="text"
                        value={exercise.sets}
                        onChange={(e) => updateExercise(section, index, 'sets', e.target.value)}
                        className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                        placeholder="Sets"
                      />
                    </td>
                    <td className="p-2">
                      <button
                        type="button"
                        onClick={() => removeExercise(section, index)}
                        className="text-red-600 hover:text-red-800 font-bold text-xs"
                      >
                        Remove
                      </button>
                    </td>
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
            onClick={() => router.push("/front-desk/dashboard")}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              Fitness Scheduler
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">Create and manage workout schedules for members</p>
          </div>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary flex items-center justify-center gap-2 px-4 py-2 text-sm font-bold w-full sm:w-auto"
        >
          <Plus className="h-4 w-4" />
          {showForm ? 'Cancel' : 'New Scheduler'}
        </button>
      </div>

      {/* Form */}
      {showForm && (
        <form onSubmit={handleSubmit} className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-black text-gray-900">FITNESS SCHEDULER</h2>
            <div className="text-right">
              <div className="text-2xl font-black text-red-600 border-4 border-red-600 rounded-lg w-16 h-16 flex items-center justify-center">
                W
              </div>
            </div>
          </div>

          {/* Member Selection */}
          <div className="mb-6">
            <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
            <select
              required
              value={selectedMember || ''}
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

          {/* Member Info Grid */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6 bg-white border-2 border-gray-300 rounded-lg p-3 sm:p-4">
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Membership No.</label>
              <input
                type="text"
                value={formData.membership_no}
                onChange={(e) => setFormData({ ...formData, membership_no: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Name (M)</label>
              <input
                type="text"
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Age</label>
              <input
                type="text"
                value={formData.age}
                onChange={(e) => setFormData({ ...formData, age: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Wt. / Ht.</label>
              <div className="flex gap-1">
                <input
                  type="text"
                  value={formData.weight}
                  onChange={(e) => setFormData({ ...formData, weight: e.target.value })}
                  className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Wt"
                />
                <input
                  type="text"
                  value={formData.height}
                  onChange={(e) => setFormData({ ...formData, height: e.target.value })}
                  className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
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
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Start Date</label>
              <input
                type="date"
                value={formData.start_date}
                onChange={(e) => setFormData({ ...formData, start_date: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">End Date</label>
              <input
                type="date"
                value={formData.end_date}
                onChange={(e) => setFormData({ ...formData, end_date: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              />
            </div>
          </div>

          {/* Warm-up */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-lg font-black text-gray-900 mb-3">Warm-up</h3>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Specific Warm-up</label>
              <input
                type="text"
                value={formData.warmup}
                onChange={(e) => setFormData({ ...formData, warmup: e.target.value })}
                className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                placeholder="e.g., Joint Rotations 5 to 10 min"
              />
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
                <input
                  type="text"
                  value={formData.cardio.prog_mnl}
                  onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, prog_mnl: e.target.value } })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Level/Gd</label>
                <input
                  type="text"
                  value={formData.cardio.level_gd}
                  onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, level_gd: e.target.value } })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">RPM/Step</label>
                <input
                  type="text"
                  value={formData.cardio.rpm_step}
                  onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, rpm_step: e.target.value } })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Min/Km</label>
                <input
                  type="text"
                  value={formData.cardio.min_km}
                  onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, min_km: e.target.value } })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Kcal</label>
                <input
                  type="text"
                  value={formData.cardio.kcal}
                  onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, kcal: e.target.value } })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">THR</label>
                <input
                  type="text"
                  value={formData.cardio.thr}
                  onChange={(e) => setFormData({ ...formData, cardio: { ...formData.cardio, thr: e.target.value } })}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                />
              </div>
            </div>
          </div>

          {/* Special Instructions - Abs & Priority Training */}
          {renderExerciseSection('Special Instructions - Abs & Priority Training', 'abs_priority', formData.special_instructions.abs_priority)}

          {/* Cool Down */}
          <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <h3 className="text-lg font-black text-gray-900 mb-3">Cool Down</h3>
            <input
              type="text"
              value={formData.cool_down}
              onChange={(e) => setFormData({ ...formData, cool_down: e.target.value })}
              className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
              placeholder="e.g., Shavasan"
            />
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

          <div className="flex gap-3">
            <button type="submit" disabled={saving} className="btn-glass-primary font-bold">
              {saving ? 'Saving...' : <><Save className="h-4 w-4 inline mr-2" />Save Scheduler</>}
            </button>
            <button type="button" onClick={() => setShowForm(false)} className="btn-glass-premium font-bold">
              Cancel
            </button>
          </div>
        </form>
      )}
    </div>
  )
}
