"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { PlayCircle, CheckCircle, Clock, MapPin } from "lucide-react"
import { format } from 'date-fns'

export default function PTTrialPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [trials, setTrials] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'all' | 'pending' | 'completed' | 'converted'>('all')

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchTrials()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, filter])

  const fetchTrials = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId, status: filter !== 'all' ? filter : undefined } : { status: filter !== 'all' ? filter : undefined }
      const response = await ptManagerApi.getTrials(locationParams)
      let filtered = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])

      // Client-side filtering as fallback
      if (userLocationId) {
        filtered = filtered.filter((t: any) => t.location_id === userLocationId)
      }

      if (filter === 'pending') {
        filtered = filtered.filter((t: any) => t.status === "pending")
      } else if (filter === 'completed') {
        filtered = filtered.filter((t: any) => t.status === "completed")
      } else if (filter === 'converted') {
        filtered = filtered.filter((t: any) => t.status === "converted")
      }

      setTrials(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch PT trials")
      setTrials([])
    } finally {
      setLoading(false)
    }
  }

  const handleContinue = async (trialId: string) => {
    try {
      await ptManagerApi.continueTrial(trialId)
      fetchTrials()
      toast.success("PT trial continued successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to continue PT trial")
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">PT Trial Management</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Manage PT trial sessions and conversions
        </p>
      </div>

      <div className="mb-4 sm:mb-6 flex flex-wrap gap-2 sm:gap-4">
        {(['all', 'pending', 'completed', 'converted'] as const).map((f) => (
          <button
            key={f}
            onClick={() => setFilter(f)}
            className={`glass-tab-button ${filter === f ? 'glass-tab-button-active' : ''} font-bold`}
          >
            {f.charAt(0).toUpperCase() + f.slice(1)}
          </button>
        ))}
      </div>

      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : trials.length === 0 ? (
        <div className="glass-card-premium text-center py-12">
          <PlayCircle className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No PT trials found</p>
        </div>
      ) : (
        <div className="space-y-4 relative">
          {trials.map((trial) => (
            <div key={trial.id} className="glass-card-modern rounded-2xl p-6">
              <div className="flex justify-between items-start mb-4">
                <div>
                  <h3 className="text-lg font-semibold">Member: {trial.member_id}</h3>
                  <p className="text-sm text-gray-500">Trainer: {trial.trainer_id}</p>
                  {trial.trial_date && (
                    <p className="text-sm text-gray-500">
                      Trial Date: {format(new Date(trial.trial_date), "MMM dd, yyyy")}
                    </p>
                  )}
                </div>
                <span className={`px-2 py-1 rounded text-xs ${
                  trial.status === "converted" ? "bg-green-100 text-green-800" :
                  trial.status === "completed" ? "bg-brand-light-blue/20 text-brand-light-blue" :
                  "bg-yellow-100 text-yellow-800"
                }`}>
                  {trial.status}
                </span>
              </div>
              {trial.status === "completed" && (
                <button
                  onClick={() => handleContinue(trial.id)}
                  className="mt-4 px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 flex items-center space-x-2"
                >
                  <CheckCircle className="h-4 w-4" />
                  <span>Continue to Full PT</span>
                </button>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

