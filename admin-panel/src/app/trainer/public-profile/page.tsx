"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi, staffApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { User, Clock, Calendar, Briefcase, Award, Mail, Phone, MapPin as MapPinIcon } from "lucide-react"
import { format } from "date-fns"

export default function TrainerPublicProfilePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [trainers, setTrainers] = useState<any[]>([])
  const [selectedTrainer, setSelectedTrainer] = useState<any>(null)
  const [loading, setLoading] = useState(true)

  const fetchTrainers = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await staffApi.getAll(locationParams)
      let staffData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        staffData = staffData.filter((s: any) => s.location_id === userLocationId)
      }
      
      // Filter trainers
      const trainerData = staffData.filter((staff: any) => 
        staff.role?.toLowerCase().includes('trainer') || 
        staff.department?.toLowerCase() === 'fitness' ||
        staff.position?.toLowerCase().includes('trainer')
      )
      setTrainers(trainerData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch trainers")
      setTrainers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    fetchTrainers()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status])

  const getShiftTimings = (trainer: any) => {
    if (trainer.shift_timings) {
      return trainer.shift_timings
    }
    if (trainer.shift_start && trainer.shift_end) {
      return `${trainer.shift_start} - ${trainer.shift_end}`
    }
    return "Not specified"
  }

  const getAttendanceStatus = (trainer: any) => {
    // This would typically come from attendance API
    return {
      present: true,
      late: false,
      onLeave: false
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Trainer Profiles</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPinIcon size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View trainer profiles with shift timings, attendance, and employment details
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6">
        {/* Trainers List */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-black text-gray-900 mb-4">All Trainers</h2>
              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : trainers.length === 0 ? (
                <div className="text-center py-12">
                  <User className="mx-auto h-12 w-12 text-gray-400" />
                  <h3 className="mt-2 text-sm font-bold text-gray-900">No trainers</h3>
                </div>
              ) : (
                <div className="space-y-2">
                  {trainers.map((trainer: any) => (
                    <button
                      key={trainer.id || trainer._id}
                      onClick={() => setSelectedTrainer(trainer)}
                      className={`w-full text-left p-4 rounded-xl transition-all ${
                        selectedTrainer?.id === trainer.id || selectedTrainer?._id === trainer._id
                          ? 'glass-card-premium bg-white/30'
                          : 'glass-list-item hover:bg-white/20'
                      }`}
                    >
                      <div className="flex items-center gap-3">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                          <User size={20} className="text-[#3B82F6]" />
                        </div>
                        <div className="flex-1">
                          <h3 className="font-bold text-white">
                            {trainer.first_name || trainer.firstName} {trainer.last_name || trainer.lastName}
                          </h3>
                          <p className="text-xs text-white/70 font-semibold">{trainer.position || trainer.role}</p>
                        </div>
                      </div>
                    </button>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Trainer Details */}
        <div className="lg:col-span-2">
          {selectedTrainer ? (
            <div className="space-y-6">
              {/* Profile Header */}
              <div className="glass-card-premium p-6">
                <div className="flex items-start gap-6">
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630', width: '80px', height: '80px' }}>
                    <User size={40} className="text-[#3B82F6]" />
                  </div>
                  <div className="flex-1">
                    <h2 className="text-2xl font-bold text-white mb-2">
                      {selectedTrainer.first_name || selectedTrainer.firstName} {selectedTrainer.last_name || selectedTrainer.lastName}
                    </h2>
                    <p className="text-white/70 font-semibold mb-4">{selectedTrainer.position || selectedTrainer.role}</p>
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4 text-sm">
                      {selectedTrainer.email && (
                        <div className="flex items-center gap-2 text-white/70">
                          <Mail size={16} />
                          <span>{selectedTrainer.email}</span>
                        </div>
                      )}
                      {selectedTrainer.phone && (
                        <div className="flex items-center gap-2 text-white/70">
                          <Phone size={16} />
                          <span>{selectedTrainer.phone}</span>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              </div>

              {/* Shift Timings */}
              <div className="glass-card-premium p-6">
                <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                  <Clock size={20} />
                  Shift Timings
                </h3>
                <div className="glass-list-item p-4 rounded-xl">
                  <p className="text-white font-semibold">{getShiftTimings(selectedTrainer)}</p>
                </div>
              </div>

              {/* Attendance */}
              <div className="glass-card-premium p-6">
                <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                  <Calendar size={20} />
                  Today's Attendance
                </h3>
                <div className="glass-list-item p-4 rounded-xl">
                  <div className="flex items-center justify-between">
                    <span className="text-white font-semibold">Status</span>
                    <span className="glass-badge bg-green-500/20 text-green-400 border-green-500/30">
                      Present
                    </span>
                  </div>
                </div>
              </div>

              {/* Employment Details */}
              <div className="glass-card-premium p-6">
                <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                  <Briefcase size={20} />
                  Employment Details
                </h3>
                <div className="space-y-3">
                  {selectedTrainer.employee_id && (
                    <div className="glass-list-item p-4 rounded-xl flex justify-between">
                      <span className="text-white/70 font-semibold">Employee ID</span>
                      <span className="text-white font-bold">{selectedTrainer.employee_id}</span>
                    </div>
                  )}
                  {selectedTrainer.department && (
                    <div className="glass-list-item p-4 rounded-xl flex justify-between">
                      <span className="text-white/70 font-semibold">Department</span>
                      <span className="text-white font-bold">{selectedTrainer.department}</span>
                    </div>
                  )}
                  {selectedTrainer.join_date && (
                    <div className="glass-list-item p-4 rounded-xl flex justify-between">
                      <span className="text-white/70 font-semibold">Join Date</span>
                      <span className="text-white font-bold">
                        {format(new Date(selectedTrainer.join_date), 'MMM dd, yyyy')}
                      </span>
                    </div>
                  )}
                  {selectedTrainer.salary && (
                    <div className="glass-list-item p-4 rounded-xl flex justify-between">
                      <span className="text-white/70 font-semibold">Salary</span>
                      <span className="text-white font-bold">₹{parseFloat(selectedTrainer.salary).toLocaleString()}</span>
                    </div>
                  )}
                </div>
              </div>

              {/* Terms & Conditions */}
              {selectedTrainer.terms_conditions && (
                <div className="glass-card-premium p-6">
                  <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                    <Award size={20} />
                    Terms & Conditions
                  </h3>
                  <div className="glass-list-item p-4 rounded-xl">
                    <p className="text-white/90 font-semibold whitespace-pre-wrap">
                      {selectedTrainer.terms_conditions}
                    </p>
                  </div>
                </div>
              )}

              {/* Role & Responsibilities */}
              {selectedTrainer.responsibilities && (
                <div className="glass-card-premium p-6">
                  <h3 className="text-lg font-bold text-white mb-4">Role & Responsibilities</h3>
                  <div className="glass-list-item p-4 rounded-xl">
                    <p className="text-white/90 font-semibold whitespace-pre-wrap">
                      {selectedTrainer.responsibilities}
                    </p>
                  </div>
                </div>
              )}
            </div>
          ) : (
            <div className="glass-card-premium p-12 text-center">
              <User className="mx-auto h-16 w-16 text-white/40 mb-4" />
              <h3 className="text-lg font-bold text-white mb-2">Select a Trainer</h3>
              <p className="text-white/70 font-semibold">
                Choose a trainer from the list to view their profile details
              </p>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

