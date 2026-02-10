"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { ArrowLeft, Plus, User, Calendar, FileText, Save, Activity, Edit, Trash2, Eye, Search } from "lucide-react"
import { format } from "date-fns"

export default function ProgressCardPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [allMembers, setAllMembers] = useState<any[]>([])
  const [filteredMembers, setFilteredMembers] = useState<any[]>([])
  const [progressCards, setProgressCards] = useState<any[]>([])
  const [selectedMemberId, setSelectedMemberId] = useState<string | null>(null)
  const [selectedCard, setSelectedCard] = useState<any | null>(null)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [showForm, setShowForm] = useState(false)
  const [isViewMode, setIsViewMode] = useState(false)
  const [searchQuery, setSearchQuery] = useState("")
  
  const [formData, setFormData] = useState({
    // Paper header fields
    reg_no: '',
    program: '',
    duration: '',
    pin: '',
    // Health notes (paper)
    bp_pulse: '',
    sugar: '',
    cardiac_history: '',
    thyroid_function: '',
    alimentary_tract_ailments: '',
    gynecological_problems: '',
    joint_problems: [] as string[],
    joint_problems_other: '',
    surgeries: '',
    due_to_injury: '',
    due_to_injury_when: '',
    major_illness: '',
    major_illness_when: '',
    medical: '',
    medical_when: '',
    surgical: '',
    surgical_when: '',
    medication: '',
    past: '',
    present: '',
    follow_up: '',
    // Footer-like fields (optional but in paper ecosystem)
    gym_history: '',
    sports: '',
    eatout: '',
    walks: '',
    lifestyle: '',
    travel: '',
    target: '',
    precautions: '',
    suggested_exercise: '',
    next_bc_date: '',
    trainer_sign: '',
    member_sign: '',
    floor_manager_sign: '',
    date: format(new Date(), 'yyyy-MM-dd'),
    weight: '',
    height: '',
    neck: '',
    shoulder: '',
    chest: '',
    arm: '',
    forearm: '',
    waist: '',
    hips: '',
    thigh: '',
    calf: '',
    bmi: '',
    whr: '',
    muscle_control: '',
    fat_control: '',
    bmr: '',
    fitness_score: '',
    notes: ''
  })

  const userRole = session?.user?.role?.toLowerCase()
  const userId = session?.user?.id

  const isTrainer = userRole === 'trainer'
  const isPtManager = userRole === 'pt_manager'
  const isAdmin = userRole === 'admin' || userRole === 'super_admin' || userRole === 'superadmin'
  const canCreateEdit = isTrainer || isPtManager || isAdmin

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin', 'trainer']
    if (status === "unauthenticated" || !allowedRoles.includes(userRole || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, userRole])

  useEffect(() => {
    const query = searchQuery.toLowerCase()
    const filtered = allMembers.filter(member =>
      (member.first_name?.toLowerCase().includes(query) ||
      member.last_name?.toLowerCase().includes(query) ||
      member.member_id?.toLowerCase().includes(query) ||
      member.phone?.includes(query) ||
      member.email?.toLowerCase().includes(query))
    )
    setFilteredMembers(filtered)
  }, [searchQuery, allMembers])

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}

      let membersResponse: any
      let cardsResponse: any

      if (isTrainer) {
        // Trainers see members assigned to them
        const assignments = await trainerApi.getActivePT(locationParams)
        const assignedMemberIds = assignments.data?.map((a: any) => a.member_id) || []

        if (assignedMemberIds.length > 0) {
          // Fetch members individually or filter client-side since member_ids param may not be supported
          membersResponse = await membersApi.getAll({ limit: 5000, page: 1 })
          const allMembers = Array.isArray(membersResponse.data) ? membersResponse.data : []
          membersResponse = { 
            data: allMembers.filter((m: any) => assignedMemberIds.includes(m.id || m._id)) 
          }
          cardsResponse = await trainerApi.getProgressCards({ member_id: assignedMemberIds.join(','), ...locationParams, limit: 500 })
        } else {
          membersResponse = { data: [] }
          cardsResponse = []
        }
      } else {
        // PT Manager, Admin, Superadmin see all members and cards
        membersResponse = await membersApi.getAll({ limit: 5000, page: 1 })
        cardsResponse = await trainerApi.getProgressCards({ ...locationParams, limit: 500 })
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

      setAllMembers(membersData)
      setProgressCards(Array.isArray(cardsResponse) ? cardsResponse : (cardsResponse?.data || []))
    } catch (error: any) {
      console.error("Error fetching data:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setAllMembers([])
      setProgressCards([])
    } finally {
      setLoading(false)
    }
  }

  const calculateBMI = () => {
    const weight = parseFloat(formData.weight)
    const height = parseFloat(formData.height)
    if (weight && height && height > 0) {
      const heightInMeters = height / 100
      const bmi = (weight / (heightInMeters * heightInMeters)).toFixed(2)
      setFormData({ ...formData, bmi })
    }
  }

  const calculateWHR = () => {
    const waist = parseFloat(formData.waist)
    const hips = parseFloat(formData.hips)
    if (waist && hips && hips > 0) {
      const whr = (waist / hips).toFixed(2)
      setFormData({ ...formData, whr })
    }
  }

  useEffect(() => {
    if (formData.weight && formData.height) {
      calculateBMI()
    }
  }, [formData.weight, formData.height])

  useEffect(() => {
    if (formData.waist && formData.hips) {
      calculateWHR()
    }
  }, [formData.waist, formData.hips])

  const handleMemberSelect = (memberId: string) => {
    setSelectedMemberId(memberId)
    const memberCards = progressCards.filter(c => c.member_id === memberId)
    if (memberCards.length > 0) {
      setSelectedCard(memberCards[0])
      const card = memberCards[0]
      setFormData(prev => ({
        ...prev,
        date: card.date || format(new Date(), 'yyyy-MM-dd'),
        weight: card.weight?.toString() || '',
        height: card.height?.toString() || '',
        neck: card.neck?.toString() || '',
        shoulder: card.shoulder?.toString() || '',
        chest: card.chest?.toString() || '',
        arm: card.arm?.toString() || '',
        forearm: card.forearm?.toString() || '',
        waist: card.waist?.toString() || '',
        hips: card.hips?.toString() || '',
        thigh: card.thigh?.toString() || '',
        calf: card.calf?.toString() || '',
        bmi: card.bmi?.toString() || '',
        whr: card.whr?.toString() || '',
        muscle_control: card.muscle_control?.toString() || '',
        fat_control: card.fat_control?.toString() || '',
        bmr: card.bmr?.toString() || '',
        fitness_score: card.fitness_score?.toString() || '',
        notes: card.notes || ''
      }))
      setShowForm(true)
      setIsViewMode(true)
    } else {
      setSelectedCard(null)
      setFormData(prev => ({
        ...prev,
        date: format(new Date(), 'yyyy-MM-dd'),
        weight: '',
        height: '',
        neck: '',
        shoulder: '',
        chest: '',
        arm: '',
        forearm: '',
        waist: '',
        hips: '',
        thigh: '',
        calf: '',
        bmi: '',
        whr: '',
        muscle_control: '',
        fat_control: '',
        bmr: '',
        fitness_score: '',
        notes: ''
      }))
      setShowForm(true)
      setIsViewMode(false)
    }
  }

  const handleCreateNew = () => {
    setSelectedMemberId(null)
    setSelectedCard(null)
    setFormData({
      reg_no: '',
      program: '',
      duration: '',
      pin: '',
      bp_pulse: '',
      sugar: '',
      cardiac_history: '',
      thyroid_function: '',
      alimentary_tract_ailments: '',
      gynecological_problems: '',
      joint_problems: [],
      joint_problems_other: '',
      surgeries: '',
      due_to_injury: '',
      due_to_injury_when: '',
      major_illness: '',
      major_illness_when: '',
      medical: '',
      medical_when: '',
      surgical: '',
      surgical_when: '',
      medication: '',
      past: '',
      present: '',
      follow_up: '',
      gym_history: '',
      sports: '',
      eatout: '',
      walks: '',
      lifestyle: '',
      travel: '',
      target: '',
      precautions: '',
      suggested_exercise: '',
      next_bc_date: '',
      trainer_sign: '',
      member_sign: '',
      floor_manager_sign: '',
      date: format(new Date(), 'yyyy-MM-dd'),
      weight: '',
      height: '',
      neck: '',
      shoulder: '',
      chest: '',
      arm: '',
      forearm: '',
      waist: '',
      hips: '',
      thigh: '',
      calf: '',
      bmi: '',
      whr: '',
      muscle_control: '',
      fat_control: '',
      bmr: '',
      fitness_score: '',
      notes: ''
    })
    setShowForm(true)
    setIsViewMode(false)
  }

  const handleEditCard = (card: any) => {
    setSelectedMemberId(card.member_id)
    setSelectedCard(card)
    setFormData({
      reg_no: card.reg_no?.toString() || '',
      program: card.program || '',
      duration: card.duration || '',
      pin: card.pin || '',
      bp_pulse: card.bp_pulse || '',
      sugar: card.sugar || '',
      cardiac_history: card.cardiac_history || '',
      thyroid_function: card.thyroid_function || '',
      alimentary_tract_ailments: card.alimentary_tract_ailments || '',
      gynecological_problems: card.gynecological_problems || '',
      joint_problems: Array.isArray(card.joint_problems) ? card.joint_problems : [],
      joint_problems_other: card.joint_problems_other || '',
      surgeries: card.surgeries || '',
      due_to_injury: card.due_to_injury || '',
      due_to_injury_when: card.due_to_injury_when || '',
      major_illness: card.major_illness || '',
      major_illness_when: card.major_illness_when || '',
      medical: card.medical || '',
      medical_when: card.medical_when || '',
      surgical: card.surgical || '',
      surgical_when: card.surgical_when || '',
      medication: card.medication || '',
      past: card.past || '',
      present: card.present || '',
      follow_up: card.follow_up || '',
      gym_history: card.gym_history || '',
      sports: card.sports || '',
      eatout: card.eatout || '',
      walks: card.walks || '',
      lifestyle: card.lifestyle || '',
      travel: card.travel || '',
      target: card.target || '',
      precautions: card.precautions || '',
      suggested_exercise: card.suggested_exercise || '',
      next_bc_date: card.next_bc_date || '',
      trainer_sign: card.trainer_sign || '',
      member_sign: card.member_sign || '',
      floor_manager_sign: card.floor_manager_sign || '',
      date: card.date || format(new Date(), 'yyyy-MM-dd'),
      weight: card.weight?.toString() || '',
      height: card.height?.toString() || '',
      neck: card.neck?.toString() || '',
      shoulder: card.shoulder?.toString() || '',
      chest: card.chest?.toString() || '',
      arm: card.arm?.toString() || '',
      forearm: card.forearm?.toString() || '',
      waist: card.waist?.toString() || '',
      hips: card.hips?.toString() || '',
      thigh: card.thigh?.toString() || '',
      calf: card.calf?.toString() || '',
      bmi: card.bmi?.toString() || '',
      whr: card.whr?.toString() || '',
      muscle_control: card.muscle_control?.toString() || '',
      fat_control: card.fat_control?.toString() || '',
      bmr: card.bmr?.toString() || '',
      fitness_score: card.fitness_score?.toString() || '',
      notes: card.notes || ''
    })
    setShowForm(true)
    setIsViewMode(false)
  }

  const handleViewCard = (card: any) => {
    setSelectedMemberId(card.member_id)
    setSelectedCard(card)
    setFormData({
      reg_no: card.reg_no?.toString() || '',
      program: card.program || '',
      duration: card.duration || '',
      pin: card.pin || '',
      bp_pulse: card.bp_pulse || '',
      sugar: card.sugar || '',
      cardiac_history: card.cardiac_history || '',
      thyroid_function: card.thyroid_function || '',
      alimentary_tract_ailments: card.alimentary_tract_ailments || '',
      gynecological_problems: card.gynecological_problems || '',
      joint_problems: Array.isArray(card.joint_problems) ? card.joint_problems : [],
      joint_problems_other: card.joint_problems_other || '',
      surgeries: card.surgeries || '',
      due_to_injury: card.due_to_injury || '',
      due_to_injury_when: card.due_to_injury_when || '',
      major_illness: card.major_illness || '',
      major_illness_when: card.major_illness_when || '',
      medical: card.medical || '',
      medical_when: card.medical_when || '',
      surgical: card.surgical || '',
      surgical_when: card.surgical_when || '',
      medication: card.medication || '',
      past: card.past || '',
      present: card.present || '',
      follow_up: card.follow_up || '',
      gym_history: card.gym_history || '',
      sports: card.sports || '',
      eatout: card.eatout || '',
      walks: card.walks || '',
      lifestyle: card.lifestyle || '',
      travel: card.travel || '',
      target: card.target || '',
      precautions: card.precautions || '',
      suggested_exercise: card.suggested_exercise || '',
      next_bc_date: card.next_bc_date || '',
      trainer_sign: card.trainer_sign || '',
      member_sign: card.member_sign || '',
      floor_manager_sign: card.floor_manager_sign || '',
      date: card.date || format(new Date(), 'yyyy-MM-dd'),
      weight: card.weight?.toString() || '',
      height: card.height?.toString() || '',
      neck: card.neck?.toString() || '',
      shoulder: card.shoulder?.toString() || '',
      chest: card.chest?.toString() || '',
      arm: card.arm?.toString() || '',
      forearm: card.forearm?.toString() || '',
      waist: card.waist?.toString() || '',
      hips: card.hips?.toString() || '',
      thigh: card.thigh?.toString() || '',
      calf: card.calf?.toString() || '',
      bmi: card.bmi?.toString() || '',
      whr: card.whr?.toString() || '',
      muscle_control: card.muscle_control?.toString() || '',
      fat_control: card.fat_control?.toString() || '',
      bmr: card.bmr?.toString() || '',
      fitness_score: card.fitness_score?.toString() || '',
      notes: card.notes || ''
    })
    setShowForm(true)
    setIsViewMode(true)
  }

  const handleDeleteCard = async (cardId: string) => {
    if (!confirm("Are you sure you want to delete this progress card?")) return
    try {
      await trainerApi.deleteProgressCard(cardId)
      toast.success("Progress card deleted successfully")
      fetchData()
      setShowForm(false)
    } catch (error: any) {
      console.error("Error deleting card:", error)
      toast.error(error?.response?.data?.message || "Failed to delete progress card")
    }
  }

  const handleFormChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>) => {
    if (isViewMode) return
    const { name, value } = e.target
    setFormData(prev => ({ ...prev, [name]: value }))
  }

  const toggleJointProblem = (key: string) => {
    if (isViewMode) return
    setFormData(prev => {
      const current = Array.isArray((prev as any).joint_problems) ? (prev as any).joint_problems : []
      const exists = current.includes(key)
      return {
        ...prev,
        joint_problems: exists ? current.filter((x: string) => x !== key) : [...current, key],
      }
    })
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (isViewMode) {
      setShowForm(false)
      return
    }
    if (!selectedMemberId) {
      toast.error("Please select a member")
      return
    }

    try {
      setSaving(true)
      const userLocationId = session?.user?.location_id
      
      const payload: any = {
        member_id: selectedMemberId,
        reg_no: formData.reg_no || null,
        program: formData.program || null,
        duration: formData.duration || null,
        pin: formData.pin || null,
        bp_pulse: formData.bp_pulse || null,
        sugar: formData.sugar || null,
        cardiac_history: formData.cardiac_history || null,
        thyroid_function: formData.thyroid_function || null,
        alimentary_tract_ailments: formData.alimentary_tract_ailments || null,
        gynecological_problems: formData.gynecological_problems || null,
        joint_problems: Array.isArray(formData.joint_problems) ? formData.joint_problems : [],
        joint_problems_other: formData.joint_problems_other || null,
        surgeries: formData.surgeries || null,
        due_to_injury: formData.due_to_injury || null,
        due_to_injury_when: formData.due_to_injury_when || null,
        major_illness: formData.major_illness || null,
        major_illness_when: formData.major_illness_when || null,
        medical: formData.medical || null,
        medical_when: formData.medical_when || null,
        surgical: formData.surgical || null,
        surgical_when: formData.surgical_when || null,
        medication: formData.medication || null,
        past: formData.past || null,
        present: formData.present || null,
        follow_up: formData.follow_up || null,
        gym_history: formData.gym_history || null,
        sports: formData.sports || null,
        eatout: formData.eatout || null,
        walks: formData.walks || null,
        lifestyle: formData.lifestyle || null,
        travel: formData.travel || null,
        target: formData.target || null,
        precautions: formData.precautions || null,
        suggested_exercise: formData.suggested_exercise || null,
        next_bc_date: formData.next_bc_date || null,
        trainer_sign: formData.trainer_sign || null,
        member_sign: formData.member_sign || null,
        floor_manager_sign: formData.floor_manager_sign || null,
        date: formData.date,
        weight: formData.weight ? parseFloat(formData.weight) : null,
        height: formData.height ? parseFloat(formData.height) : null,
        neck: formData.neck ? parseFloat(formData.neck) : null,
        shoulder: formData.shoulder ? parseFloat(formData.shoulder) : null,
        chest: formData.chest ? parseFloat(formData.chest) : null,
        arm: formData.arm ? parseFloat(formData.arm) : null,
        forearm: formData.forearm ? parseFloat(formData.forearm) : null,
        waist: formData.waist ? parseFloat(formData.waist) : null,
        hips: formData.hips ? parseFloat(formData.hips) : null,
        thigh: formData.thigh ? parseFloat(formData.thigh) : null,
        calf: formData.calf ? parseFloat(formData.calf) : null,
        muscle_control: formData.muscle_control ? parseFloat(formData.muscle_control) : null,
        fat_control: formData.fat_control ? parseFloat(formData.fat_control) : null,
        bmr: formData.bmr ? parseFloat(formData.bmr) : null,
        fitness_score: formData.fitness_score ? parseFloat(formData.fitness_score) : null,
        notes: formData.notes || null
      }

      if (selectedCard?.id) {
        await trainerApi.updateProgressCard(selectedCard.id, payload)
        toast.success("Progress card updated successfully")
      } else {
        await trainerApi.createProgressCard(payload)
        toast.success("Progress card created successfully")
      }
      setShowForm(false)
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save progress card")
    } finally {
      setSaving(false)
    }
  }

  if (loading) {
    return (
      <div className="flex justify-center items-center min-h-[60vh]">
        <div className="animate-spin rounded-full h-16 w-16 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <button
            onClick={() => router.back()}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              Progress Card
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              Track member body measurements and fitness progress
            </p>
          </div>
        </div>
        {canCreateEdit && (
          <button
            onClick={handleCreateNew}
            className="btn-glass-primary flex items-center justify-center gap-2 px-4 py-2 text-sm font-bold w-full sm:w-auto"
          >
            <Plus className="h-4 w-4" />
            New Entry
          </button>
        )}
      </div>

      {/* Member List and Search */}
      {!showForm && (
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Select Member for Progress Card</h2>
          <div className="relative mb-4">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="text"
              placeholder="Search members by name, ID, phone, or email..."
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          </div>

          {filteredMembers.length === 0 ? (
            <p className="text-gray-600 text-center py-8">No members found or assigned.</p>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {filteredMembers.map((member: any) => {
                const memberCards = progressCards.filter(c => c.member_id === (member.id || member._id))
                const hasCard = memberCards.length > 0
                const latestCard = memberCards.sort((a, b) => new Date(b.date || b.created_at || 0).getTime() - new Date(a.date || a.created_at || 0).getTime())[0]

                return (
                  <div
                    key={member.id || member._id}
                    className="glass-card-premium p-4 rounded-xl border-2 border-white/60 flex flex-col justify-between"
                  >
                    <div>
                      <h3 className="font-bold text-gray-900 text-lg mb-1">
                        {`${member.first_name || ''} ${member.last_name || ''}`.trim()}
                      </h3>
                      <p className="text-sm text-gray-600">ID: {member.member_id || 'N/A'}</p>
                      <p className="text-sm text-gray-600">Phone: {member.phone || 'N/A'}</p>
                      {hasCard && latestCard && (
                        <div className="mt-2 text-xs text-gray-500">
                          <p>Last Entry: {format(new Date(latestCard.date || latestCard.created_at || Date.now()), 'MMM dd, yyyy')}</p>
                          <p>BMI: {latestCard.bmi || 'N/A'} | WHR: {latestCard.whr || 'N/A'}</p>
                        </div>
                      )}
                    </div>
                    <div className="mt-4 flex gap-2">
                      {hasCard ? (
                        <>
                          <button
                            onClick={() => handleViewCard(latestCard)}
                            className="btn-glass-secondary flex-1 flex items-center justify-center gap-1 text-xs px-3 py-1.5 font-bold"
                          >
                            <Eye className="h-3 w-3" /> View
                          </button>
                          {canCreateEdit && (
                            <button
                              onClick={() => handleEditCard(latestCard)}
                              className="btn-glass-primary flex-1 flex items-center justify-center gap-1 text-xs px-3 py-1.5 font-bold"
                            >
                              <Edit className="h-3 w-3" /> Edit
                            </button>
                          )}
                          {(isPtManager || isAdmin) && (
                            <button
                              onClick={() => handleDeleteCard(latestCard.id)}
                              className="btn-glass-danger flex-1 flex items-center justify-center gap-1 text-xs px-3 py-1.5 font-bold"
                            >
                              <Trash2 className="h-3 w-3" /> Delete
                            </button>
                          )}
                        </>
                      ) : (
                        canCreateEdit && (
                          <button
                            onClick={() => handleMemberSelect(member.id || member._id)}
                            className="btn-glass-primary flex-1 flex items-center justify-center gap-1 text-xs px-3 py-1.5 font-bold"
                          >
                            <Plus className="h-3 w-3" /> Create Card
                          </button>
                        )
                      )}
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      )}

      {/* Form */}
      {showForm && (
        <form onSubmit={handleSubmit} className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-black text-gray-900">{isViewMode ? 'VIEW PROGRESS CARD' : (selectedCard?.id ? 'EDIT PROGRESS CARD' : 'CREATE PROGRESS CARD')}</h2>
            <button
              type="button"
              onClick={() => setShowForm(false)}
              className="btn-glass-premium text-xs px-3 py-1.5 font-bold"
            >
              {isViewMode ? 'Close' : 'Cancel'}
            </button>
          </div>

          {/* Member Selection */}
          <div className="mb-6">
            <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
            <select
              required
              name="member_id"
              value={selectedMemberId || ''}
              onChange={(e) => setSelectedMemberId(e.target.value)}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              disabled={isViewMode || !!selectedCard?.id}
            >
              <option value="">Select Member</option>
              {allMembers.map((member: any) => (
                <option key={member.id || member._id} value={member.id || member._id}>
                  {`${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim()} 
                  {member.member_id ? ` - ${member.member_id}` : ''}
                </option>
              ))}
            </select>
          </div>

          {/* Paper Header Fields */}
          <div className="bg-yellow-50 border-4 border-yellow-300 rounded-xl p-6 mb-6">
            <h3 className="text-lg font-black text-gray-900 mb-4 text-center">Progress Card (Header)</h3>
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Reg. No.</label>
                <input
                  type="text"
                  name="reg_no"
                  value={(formData as any).reg_no}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Membership No / Reg No"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Program</label>
                <input
                  type="text"
                  name="program"
                  value={(formData as any).program}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Program"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Duration</label>
                <input
                  type="text"
                  name="duration"
                  value={(formData as any).duration}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Duration"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Pin</label>
                <input
                  type="text"
                  name="pin"
                  value={(formData as any).pin}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Pin"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
            </div>
          </div>

          {/* Health Notes (Paper) */}
          <div className="bg-yellow-50 border-4 border-yellow-300 rounded-xl p-6 mb-6">
            <h3 className="text-lg font-black text-gray-900 mb-4 text-center">Health Notes</h3>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4 mb-3 sm:mb-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">BP / Pulse</label>
                <input
                  type="text"
                  name="bp_pulse"
                  value={(formData as any).bp_pulse}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="e.g., 120/80, 72"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Sugar</label>
                <input
                  type="text"
                  name="sugar"
                  value={(formData as any).sugar}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Sugar"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Cardiac History</label>
                <input
                  type="text"
                  name="cardiac_history"
                  value={(formData as any).cardiac_history}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Cardiac history"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Thyroid Function</label>
                <input
                  type="text"
                  name="thyroid_function"
                  value={(formData as any).thyroid_function}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Thyroid function"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Alimentary Tract ailments</label>
                <input
                  type="text"
                  name="alimentary_tract_ailments"
                  value={(formData as any).alimentary_tract_ailments}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="(constipation / acidity / piles / fissures)"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Gynecological problems</label>
                <input
                  type="text"
                  name="gynecological_problems"
                  value={(formData as any).gynecological_problems}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="Gynecological problems"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
            </div>

            <div className="mb-4">
              <label className="block text-xs font-bold text-gray-700 mb-2">Joint Problems</label>
              <div className="grid grid-cols-2 md:grid-cols-3 gap-2 text-sm font-semibold text-gray-800">
                {["neck","shoulders","lower_back","hips","knees","others"].map((k) => (
                  <label key={k} className="flex items-center gap-2">
                    <input
                      type="checkbox"
                      checked={Array.isArray((formData as any).joint_problems) && (formData as any).joint_problems.includes(k)}
                      onChange={() => toggleJointProblem(k)}
                      disabled={isViewMode || !canCreateEdit}
                    />
                    <span className="capitalize">{k.replace("_", " ")}</span>
                  </label>
                ))}
              </div>
              {Array.isArray((formData as any).joint_problems) && (formData as any).joint_problems.includes("others") && (
                <div className="mt-2">
                  <label className="block text-xs font-bold text-gray-700 mb-1">Other joint problems</label>
                  <input
                    type="text"
                    name="joint_problems_other"
                    value={(formData as any).joint_problems_other}
                    onChange={handleFormChange}
                    className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="Other joint problems"
                    readOnly={isViewMode || !canCreateEdit}
                  />
                </div>
              )}
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Surgeries</label>
                <input type="text" name="surgeries" value={(formData as any).surgeries} onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit} />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Due to injury / When?</label>
                <div className="flex gap-2">
                  <input type="text" name="due_to_injury" value={(formData as any).due_to_injury} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="Injury" readOnly={isViewMode || !canCreateEdit} />
                  <input type="text" name="due_to_injury_when" value={(formData as any).due_to_injury_when} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="When?" readOnly={isViewMode || !canCreateEdit} />
                </div>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Major illness / When?</label>
                <div className="flex gap-2">
                  <input type="text" name="major_illness" value={(formData as any).major_illness} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="Major illness" readOnly={isViewMode || !canCreateEdit} />
                  <input type="text" name="major_illness_when" value={(formData as any).major_illness_when} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="When?" readOnly={isViewMode || !canCreateEdit} />
                </div>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Medical / When?</label>
                <div className="flex gap-2">
                  <input type="text" name="medical" value={(formData as any).medical} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="Medical" readOnly={isViewMode || !canCreateEdit} />
                  <input type="text" name="medical_when" value={(formData as any).medical_when} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="When?" readOnly={isViewMode || !canCreateEdit} />
                </div>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Surgical / When?</label>
                <div className="flex gap-2">
                  <input type="text" name="surgical" value={(formData as any).surgical} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="Surgical" readOnly={isViewMode || !canCreateEdit} />
                  <input type="text" name="surgical_when" value={(formData as any).surgical_when} onChange={handleFormChange}
                    className="w-1/2 px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                    placeholder="When?" readOnly={isViewMode || !canCreateEdit} />
                </div>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Medication</label>
                <input type="text" name="medication" value={(formData as any).medication} onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit} />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Past</label>
                <input type="text" name="past" value={(formData as any).past} onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit} />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Present</label>
                <input type="text" name="present" value={(formData as any).present} onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit} />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Follow-up</label>
                <input type="text" name="follow_up" value={(formData as any).follow_up} onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit} />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Next BC Date</label>
                <input type="date" name="next_bc_date" value={(formData as any).next_bc_date} onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit} />
              </div>
            </div>
          </div>

          {/* Measurements Grid - Yellow Card Style */}
          <div className="bg-yellow-50 border-4 border-yellow-300 rounded-xl p-6 mb-6">
            <h3 className="text-lg font-black text-gray-900 mb-4 text-center">Body Measurements</h3>
            
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Date *</label>
                <input
                  type="date"
                  name="date"
                  required
                  value={formData.date}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Weight (Kg)</label>
                <input
                  type="number"
                  step="0.1"
                  name="weight"
                  value={formData.weight}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Height (cm)</label>
                <input
                  type="number"
                  step="0.1"
                  name="height"
                  value={formData.height}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Neck (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="neck"
                  value={formData.neck}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Shoulder (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="shoulder"
                  value={formData.shoulder}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Chest (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="chest"
                  value={formData.chest}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Arm (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="arm"
                  value={formData.arm}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Forearm (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="forearm"
                  value={formData.forearm}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Waist (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="waist"
                  value={formData.waist}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Hips (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="hips"
                  value={formData.hips}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Thigh (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="thigh"
                  value={formData.thigh}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Calf (inches)</label>
                <input
                  type="number"
                  step="0.1"
                  name="calf"
                  value={formData.calf}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">WHR *</label>
                <input
                  type="text"
                  name="whr"
                  value={formData.whr || 'Auto-calculated'}
                  readOnly
                  className="w-full px-2 py-1.5 bg-gray-100 border-2 border-gray-300 rounded font-semibold text-sm"
                />
                <p className="text-xs text-gray-600 mt-1">Normal: Female &lt;0.8, Male &lt;0.9</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">BMI **</label>
                <input
                  type="text"
                  name="bmi"
                  value={formData.bmi || 'Auto-calculated'}
                  readOnly
                  className="w-full px-2 py-1.5 bg-gray-100 border-2 border-gray-300 rounded font-semibold text-sm"
                />
                <p className="text-xs text-gray-600 mt-1">Normal Range: 21-24</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Muscle Control</label>
                <input
                  type="number"
                  step="0.1"
                  name="muscle_control"
                  value={formData.muscle_control}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Fat Control</label>
                <input
                  type="number"
                  step="0.1"
                  name="fat_control"
                  value={formData.fat_control}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">BMR</label>
                <input
                  type="number"
                  step="0.1"
                  name="bmr"
                  value={formData.bmr}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Fitness Score</label>
                <input
                  type="number"
                  step="0.1"
                  name="fitness_score"
                  value={formData.fitness_score}
                  onChange={handleFormChange}
                  className="w-full px-2 py-1.5 bg-white border-2 border-gray-300 rounded font-semibold text-sm"
                  placeholder="0.0"
                  readOnly={isViewMode || !canCreateEdit}
                />
              </div>
            </div>

            <div className="mt-6 pt-4 border-t-2 border-gray-400">
              <p className="text-xs font-bold text-gray-700 mb-2">
                * WHR - Waist to Hip Ratio = Waist (inches) / Hip (inches)
              </p>
              <p className="text-xs font-bold text-gray-700">
                ** BMI - Body Mass Index = Weight (Kg) / Height (m)²
              </p>
            </div>
          </div>

          {/* Notes */}
          <div className="mb-6">
            <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
            <textarea
              name="notes"
              value={formData.notes}
              onChange={handleFormChange}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium min-h-[100px]"
              placeholder="Additional notes..."
              readOnly={isViewMode || !canCreateEdit}
            />
          </div>

          <div className="flex gap-3">
            {!isViewMode && canCreateEdit && (
              <button type="submit" disabled={saving} className="btn-glass-primary font-bold">
                {saving ? 'Saving...' : <><Save className="h-4 w-4 inline mr-2" />{selectedCard?.id ? 'Update Card' : 'Save Card'}</>}
              </button>
            )}
            <button type="button" onClick={() => setShowForm(false)} className="btn-glass-premium font-bold">
              {isViewMode ? 'Close' : 'Cancel'}
            </button>
          </div>
        </form>
      )}
    </div>
  )
}
