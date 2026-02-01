"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi } from "@/lib/services/api.service"
import { ArrowLeft, Dumbbell, Calendar, Eye } from "lucide-react"
import { format } from "date-fns"

interface Exercise {
  name: string
  weight: string
  reps: string
  sets: string
}

export default function MemberFitnessSchedulesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [schedules, setSchedules] = useState<any[]>([])
  const [selectedSchedule, setSelectedSchedule] = useState<any | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== 'member') {
      router.push("/login")
      return
    }
    fetchSchedules()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchSchedules = async () => {
    try {
      setLoading(true)
      // Backend will auto-detect member_id from user email/id
      const response = await trainerApi.getFitnessSchedules({ limit: 100 })
      const schedulesData = Array.isArray(response) ? response : (response?.data || [])
      
      // Sort by created_at (newest first)
      schedulesData.sort((a: any, b: any) => {
        const dateA = new Date(a.created_at || a.start_date || 0).getTime()
        const dateB = new Date(b.created_at || b.start_date || 0).getTime()
        return dateB - dateA
      })
      
      setSchedules(schedulesData)
    } catch (error: any) {
      console.error("Error fetching schedules:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch fitness schedules")
      setSchedules([])
    } finally {
      setLoading(false)
    }
  }

  const handleViewSchedule = (schedule: any) => {
    setSelectedSchedule(schedule)
  }

  const renderExerciseSection = (title: string, exercises: Exercise[]) => {
    if (!exercises || exercises.length === 0) return null

    return (
      <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
        <h3 className="text-lg font-black text-gray-900 mb-4">{title}</h3>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b-2 border-gray-400">
                <th className="text-left p-2 font-black text-gray-900">Exercise Routine</th>
                <th className="text-left p-2 font-black text-gray-900">Wt.</th>
                <th className="text-left p-2 font-black text-gray-900">Rep.</th>
                <th className="text-left p-2 font-black text-gray-900">Set.</th>
              </tr>
            </thead>
            <tbody>
              {exercises.map((exercise, index) => (
                <tr key={index} className="border-b border-gray-200">
                  <td className="p-2 font-semibold text-sm text-gray-900">{exercise.name || '-'}</td>
                  <td className="p-2 font-semibold text-sm text-gray-900">{exercise.weight || '-'}</td>
                  <td className="p-2 font-semibold text-sm text-gray-900">{exercise.reps || '-'}</td>
                  <td className="p-2 font-semibold text-sm text-gray-900">{exercise.sets || '-'}</td>
                </tr>
              ))}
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
            onClick={() => router.push("/profile")}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              My Fitness Schedules
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              View your workout routines created by your trainer
            </p>
          </div>
        </div>
      </div>

      {loading ? (
        <div className="flex items-center justify-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : selectedSchedule ? (
        /* Schedule Detail View */
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="flex items-center justify-between mb-6">
            <div>
              <h2 className="text-xl font-black text-gray-900">FITNESS SCHEDULER</h2>
              <p className="text-sm text-gray-600 font-semibold">
                Created: {selectedSchedule.created_at ? format(new Date(selectedSchedule.created_at), 'MMM dd, yyyy') : 'N/A'}
              </p>
            </div>
            <div className="text-right">
              <div className="text-2xl font-black text-red-600 border-4 border-red-600 rounded-lg w-16 h-16 flex items-center justify-center">
                W
              </div>
            </div>
            <button
              onClick={() => setSelectedSchedule(null)}
              className="btn-glass-premium text-xs px-3 py-1.5 font-bold"
            >
              Back to List
            </button>
          </div>

          {/* Member Info Grid */}
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Membership No.</label>
              <p className="font-semibold text-sm text-gray-900">{selectedSchedule.membership_no || '-'}</p>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Name (M)</label>
              <p className="font-semibold text-sm text-gray-900">{selectedSchedule.member_name || '-'}</p>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Age</label>
              <p className="font-semibold text-sm text-gray-900">{selectedSchedule.age || '-'}</p>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Wt. / Ht.</label>
              <p className="font-semibold text-sm text-gray-900">
                {selectedSchedule.weight || '-'} / {selectedSchedule.height || '-'}
              </p>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Facility</label>
              <p className="font-semibold text-sm text-gray-900">{selectedSchedule.facility || '-'}</p>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">Start Date</label>
              <p className="font-semibold text-sm text-gray-900">
                {selectedSchedule.start_date ? format(new Date(selectedSchedule.start_date), 'MMM dd, yyyy') : '-'}
              </p>
            </div>
            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">End Date</label>
              <p className="font-semibold text-sm text-gray-900">
                {selectedSchedule.end_date ? format(new Date(selectedSchedule.end_date), 'MMM dd, yyyy') : '-'}
              </p>
            </div>
          </div>

          {/* Warm-up */}
          {selectedSchedule.warmup && (
            <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
              <h3 className="text-lg font-black text-gray-900 mb-3">Warm-up</h3>
              <p className="text-sm font-semibold text-gray-900">{selectedSchedule.warmup}</p>
            </div>
          )}

          {/* Exercise Sections */}
          {selectedSchedule.section1 && selectedSchedule.section1.length > 0 && 
            renderExerciseSection('Section 1', selectedSchedule.section1)}
          {selectedSchedule.section2 && selectedSchedule.section2.length > 0 && 
            renderExerciseSection('Section 2', selectedSchedule.section2)}
          {selectedSchedule.section3 && selectedSchedule.section3.length > 0 && 
            renderExerciseSection('Section 3', selectedSchedule.section3)}
          {selectedSchedule.section4 && selectedSchedule.section4.length > 0 && 
            renderExerciseSection('Section 4', selectedSchedule.section4)}

          {/* Cardio Vascular */}
          {selectedSchedule.cardio && Object.keys(selectedSchedule.cardio).length > 0 && (
            <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
              <h3 className="text-lg font-black text-gray-900 mb-4">Cardio Vascular</h3>
              <div className="grid grid-cols-2 md:grid-cols-6 gap-4">
                {selectedSchedule.cardio.prog_mnl && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">Prog/Mnl</label>
                    <p className="font-semibold text-sm text-gray-900">{selectedSchedule.cardio.prog_mnl}</p>
                  </div>
                )}
                {selectedSchedule.cardio.level_gd && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">Level/Gd</label>
                    <p className="font-semibold text-sm text-gray-900">{selectedSchedule.cardio.level_gd}</p>
                  </div>
                )}
                {selectedSchedule.cardio.rpm_step && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">RPM/Step</label>
                    <p className="font-semibold text-sm text-gray-900">{selectedSchedule.cardio.rpm_step}</p>
                  </div>
                )}
                {selectedSchedule.cardio.min_km && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">Min/Km</label>
                    <p className="font-semibold text-sm text-gray-900">{selectedSchedule.cardio.min_km}</p>
                  </div>
                )}
                {selectedSchedule.cardio.kcal && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">Kcal</label>
                    <p className="font-semibold text-sm text-gray-900">{selectedSchedule.cardio.kcal}</p>
                  </div>
                )}
                {selectedSchedule.cardio.thr && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">THR</label>
                    <p className="font-semibold text-sm text-gray-900">{selectedSchedule.cardio.thr}</p>
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Special Instructions - Abs & Priority Training */}
          {selectedSchedule.special_instructions?.abs_priority && 
           selectedSchedule.special_instructions.abs_priority.length > 0 && 
           renderExerciseSection('Special Instructions - Abs & Priority Training', selectedSchedule.special_instructions.abs_priority)}

          {/* Cool Down */}
          {selectedSchedule.cool_down && (
            <div className="mb-6 bg-white border-2 border-gray-300 rounded-lg p-4">
              <h3 className="text-lg font-black text-gray-900 mb-3">Cool Down</h3>
              <p className="text-sm font-semibold text-gray-900">{selectedSchedule.cool_down}</p>
            </div>
          )}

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
        </div>
      ) : schedules.length === 0 ? (
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <div className="text-center py-12">
            <Dumbbell className="h-16 w-16 mx-auto mb-4 text-gray-400" />
            <p className="text-gray-600 font-semibold">
              No fitness schedules found. Your trainer will create workout routines for you.
            </p>
          </div>
        </div>
      ) : (
        /* Schedules List */
        <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 mb-6">
          <h2 className="text-lg font-black text-gray-900 mb-4">My Workout Routines</h2>
          <div className="grid gap-4">
            {schedules.map((schedule) => (
              <div key={schedule.id} className="bg-white border-2 border-gray-300 rounded-lg p-4 hover:border-[#87CEEB]/50 transition-all">
                <div className="flex items-center justify-between">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2">
                      <div className="p-2 bg-[#87CEEB]/20 rounded-lg">
                        <Dumbbell className="h-5 w-5 text-[#87CEEB]" />
                      </div>
                      <div>
                        <h4 className="font-black text-gray-900">
                          Fitness Schedule
                        </h4>
                        <p className="text-sm text-gray-600 font-semibold">
                          {schedule.start_date ? format(new Date(schedule.start_date), 'MMM dd, yyyy') : 'No start date'} - 
                          {schedule.end_date ? ` ${format(new Date(schedule.end_date), 'MMM dd, yyyy')}` : ' No end date'}
                        </p>
                        {schedule.created_at && (
                          <p className="text-xs text-gray-500 font-semibold">
                            Created: {format(new Date(schedule.created_at), 'MMM dd, yyyy')}
                          </p>
                        )}
                      </div>
                    </div>
                    {schedule.trainer_name && (
                      <p className="text-xs text-gray-600 font-semibold ml-12">
                        Trainer: {schedule.trainer_name}
                      </p>
                    )}
                  </div>
                  <div className="flex gap-2 ml-4">
                    <button
                      onClick={() => handleViewSchedule(schedule)}
                      className="p-2 bg-[#87CEEB]/20 rounded-lg hover:bg-[#87CEEB]/30 transition-all"
                      title="View Schedule"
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
