"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { PlayCircle, CheckCircle, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function PTTrialPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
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
  }, [session, status, router, filter])

  const fetchTrials = async () => {
    try {
      setLoading(true)
      const response = await ptManagerApi.getTrials({ status: filter !== 'all' ? filter : undefined })
      let filtered = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])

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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-white">PT Trial Management</h1>
          <p className="text-base text-white/70 mt-2">
            Manage PT trial sessions and conversions
          </p>
        </div>

        <div className="mb-6 flex space-x-4">
          {(['all', 'pending', 'completed', 'converted'] as const).map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`px-4 py-2 rounded-lg transition-colors ${
                filter === f
                  ? 'bg-brand-light-blue text-white'
                  : 'bg-white dark:bg-gray-800 text-white/90 hover:bg-gray-100 dark:hover:bg-gray-700'
              }`}
            >
              {f.charAt(0).toUpperCase() + f.slice(1)}
            </button>
          ))}
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
          </div>
        ) : trials.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <PlayCircle className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-white/70">No PT trials found</p>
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
    </div>
  )
}

