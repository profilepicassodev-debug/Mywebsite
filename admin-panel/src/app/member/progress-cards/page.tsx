"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi } from "@/lib/services/api.service"
import { ArrowLeft, Activity, Eye, Calendar } from "lucide-react"
import { format } from "date-fns"

export default function MemberProgressCardsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [progressCards, setProgressCards] = useState<any[]>([])
  const [selectedCard, setSelectedCard] = useState<any | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== 'member') {
      router.push("/login")
      return
    }
    fetchProgressCards()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchProgressCards = async () => {
    try {
      setLoading(true)
      // Backend will auto-detect member_id from user email/id
      const response = await trainerApi.getProgressCards({ limit: 100 })
      const cardsData = Array.isArray(response) ? response : (response?.data || [])
      
      // Sort by date (newest first)
      cardsData.sort((a: any, b: any) => {
        const dateA = new Date(a.date || a.created_at || 0).getTime()
        const dateB = new Date(b.date || b.created_at || 0).getTime()
        return dateB - dateA
      })
      
      setProgressCards(cardsData)
    } catch (error: any) {
      console.error("Error fetching progress cards:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch progress cards")
      setProgressCards([])
    } finally {
      setLoading(false)
    }
  }

  const handleViewCard = (card: any) => {
    setSelectedCard(card)
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[60vh]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <button
            onClick={() => router.push("/profile")}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              My Progress Cards
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              View your body measurements and fitness progress
            </p>
          </div>
        </div>
      </div>

      {selectedCard ? (
        /* Card Detail View */
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="flex items-center justify-between mb-6">
            <div>
              <h2 className="text-xl font-black text-gray-900">PROGRESS CARD</h2>
              <p className="text-sm text-gray-600 font-semibold">
                Date: {selectedCard.date ? format(new Date(selectedCard.date), 'MMM dd, yyyy') : 'N/A'}
              </p>
            </div>
            <button
              onClick={() => setSelectedCard(null)}
              className="btn-glass-premium text-xs px-3 py-1.5 font-bold"
            >
              Back to List
            </button>
          </div>

          {/* Measurements Grid - Yellow Card Style */}
          <div className="bg-yellow-50 border-4 border-yellow-300 rounded-xl p-6 mb-6">
            <h3 className="text-lg font-black text-gray-900 mb-4 text-center">Body Measurements</h3>
            
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Date</label>
                <p className="font-semibold text-sm text-gray-900">
                  {selectedCard.date ? format(new Date(selectedCard.date), 'dd/MM/yyyy') : '-'}
                </p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Weight (Kg)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.weight || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Height (cm)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.height || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Neck (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.neck || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Shoulder (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.shoulder || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Chest (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.chest || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Arm (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.arm || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Forearm (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.forearm || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Waist (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.waist || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Hips (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.hips || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Thigh (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.thigh || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Calf (inches)</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.calf || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">WHR *</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.whr || '-'}</p>
                <p className="text-xs text-gray-600 mt-1">Normal: Female &lt;0.8, Male &lt;0.9</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">BMI **</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.bmi || '-'}</p>
                <p className="text-xs text-gray-600 mt-1">Normal Range: 21-24</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Muscle Control</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.muscle_control || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Fat Control</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.fat_control || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">BMR</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.bmr || '-'}</p>
              </div>
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">Fitness Score</label>
                <p className="font-semibold text-sm text-gray-900">{selectedCard.fitness_score || '-'}</p>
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

          {/* Health Notes (Paper) */}
          {(selectedCard.bp_pulse ||
            selectedCard.sugar ||
            selectedCard.cardiac_history ||
            selectedCard.thyroid_function ||
            selectedCard.alimentary_tract_ailments ||
            selectedCard.gynecological_problems ||
            (Array.isArray(selectedCard.joint_problems) && selectedCard.joint_problems.length > 0) ||
            selectedCard.surgeries ||
            selectedCard.due_to_injury ||
            selectedCard.major_illness ||
            selectedCard.medical ||
            selectedCard.surgical ||
            selectedCard.medication ||
            selectedCard.past ||
            selectedCard.present ||
            selectedCard.follow_up ||
            selectedCard.next_bc_date) && (
            <div className="bg-yellow-50 border-4 border-yellow-300 rounded-xl p-6 mb-6">
              <h3 className="text-lg font-black text-gray-900 mb-4 text-center">Health Notes</h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <Info label="Reg. No." value={selectedCard.reg_no} />
                <Info label="Program" value={selectedCard.program} />
                <Info label="Duration" value={selectedCard.duration} />
                <Info label="Pin" value={selectedCard.pin} />
                <Info label="BP / Pulse" value={selectedCard.bp_pulse} />
                <Info label="Sugar" value={selectedCard.sugar} />
                <Info label="Cardiac History" value={selectedCard.cardiac_history} />
                <Info label="Thyroid Function" value={selectedCard.thyroid_function} />
                <Info label="Alimentary Tract ailments" value={selectedCard.alimentary_tract_ailments} />
                <Info label="Gynecological problems" value={selectedCard.gynecological_problems} />
                <Info
                  label="Joint Problems"
                  value={
                    Array.isArray(selectedCard.joint_problems)
                      ? selectedCard.joint_problems.join(", ")
                      : selectedCard.joint_problems
                  }
                />
                <Info label="Surgeries" value={selectedCard.surgeries} />
                <Info label="Due to injury" value={selectedCard.due_to_injury} />
                <Info label="Injury When?" value={selectedCard.due_to_injury_when} />
                <Info label="Major illness" value={selectedCard.major_illness} />
                <Info label="Major illness When?" value={selectedCard.major_illness_when} />
                <Info label="Medical" value={selectedCard.medical} />
                <Info label="Medical When?" value={selectedCard.medical_when} />
                <Info label="Surgical" value={selectedCard.surgical} />
                <Info label="Surgical When?" value={selectedCard.surgical_when} />
                <Info label="Medication" value={selectedCard.medication} />
                <Info label="Past" value={selectedCard.past} />
                <Info label="Present" value={selectedCard.present} />
                <Info label="Follow-up" value={selectedCard.follow_up} />
                <Info label="Next BC Date" value={selectedCard.next_bc_date} />
              </div>
              <p className="text-xs text-gray-600 mt-4 font-semibold">
                Insist on monthly check-up/measurements after 45 days workouts.
              </p>
            </div>
          )}

          {/* Notes */}
          {selectedCard.notes && (
            <div className="mb-6">
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <p className="glass-input w-full px-4 py-2.5 rounded-xl font-medium min-h-[100px]">
                {selectedCard.notes}
              </p>
            </div>
          )}
        </div>
      ) : progressCards.length === 0 ? (
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="text-center py-12">
            <Activity className="h-16 w-16 mx-auto mb-4 text-gray-400" />
            <p className="text-gray-600 font-semibold">
              No progress cards found. Your trainer will create progress cards for you.
            </p>
          </div>
        </div>
      ) : (
        /* Cards List */
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <h2 className="text-lg font-black text-gray-900 mb-4">My Progress History</h2>
          <div className="grid gap-4">
            {progressCards.map((card) => (
              <div key={card.id} className="bg-white border-2 border-gray-300 rounded-lg p-4 hover:border-[#87CEEB]/50 transition-all">
                <div className="flex items-center justify-between">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2">
                      <div className="p-2 bg-yellow-100 rounded-lg">
                        <Activity className="h-5 w-5 text-yellow-600" />
                      </div>
                      <div>
                        <h4 className="font-black text-gray-900">
                          Progress Card
                        </h4>
                        <p className="text-sm text-gray-600 font-semibold">
                          {card.date ? format(new Date(card.date), 'MMM dd, yyyy') : 'No date'}
                        </p>
                        <div className="flex gap-4 mt-1 text-xs text-gray-500">
                          {card.weight && <span>Weight: {card.weight} kg</span>}
                          {card.bmi && <span>BMI: {card.bmi}</span>}
                          {card.whr && <span>WHR: {card.whr}</span>}
                          {card.fitness_score && <span>Fitness Score: {card.fitness_score}</span>}
                        </div>
                      </div>
                    </div>
                  </div>
                  <div className="flex gap-2 ml-4">
                    <button
                      onClick={() => handleViewCard(card)}
                      className="p-2 bg-[#87CEEB]/20 rounded-lg hover:bg-[#87CEEB]/30 transition-all"
                      title="View Card"
                    >
                      <Eye className="h-5 w-5 text-[#87CEEB]" />
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  )
}

function Info({ label, value }: { label: string; value?: any }) {
  if (value === undefined || value === null || String(value).trim() === "") return null
  return (
    <div>
      <label className="block text-xs font-bold text-gray-700 mb-1">{label}</label>
      <p className="font-semibold text-sm text-gray-900 whitespace-pre-wrap">{String(value)}</p>
    </div>
  )
}
