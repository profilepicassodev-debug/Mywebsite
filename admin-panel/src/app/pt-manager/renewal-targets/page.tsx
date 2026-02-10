"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi, staffApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { PageContainer, PageHeader, Section } from "@/components/layout/PageContainer"
import { GlassButton } from "@/components/ui/GlassButton"
import { Target, Plus, TrendingUp, User, Calendar } from "lucide-react"
import { format, startOfMonth } from "date-fns"

export default function RenewalTargetDistributionPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [targets, setTargets] = useState<any[]>([])
  const [trainers, setTrainers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [targetMonth, setTargetMonth] = useState(startOfMonth(new Date()))
  const [formData, setFormData] = useState({
    trainer_id: "",
    target_amount: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const monthStr = format(targetMonth, 'yyyy-MM')
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [targetsResponse, trainersResponse] = await Promise.all([
        ptManagerApi.getTargets({ month: monthStr, ...locationParams }),
        staffApi.getAll({ role: 'trainer', ...locationParams })
      ])
      let targetsData = Array.isArray(targetsResponse?.data) ? targetsResponse.data : (Array.isArray(targetsResponse) ? targetsResponse : [])
      let trainersData = Array.isArray(trainersResponse?.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        targetsData = targetsData.filter((t: any) => t.location_id === userLocationId)
        trainersData = trainersData.filter((t: any) => t.location_id === userLocationId)
      }
      
      setTargets(targetsData.filter((t: any) => t.target_type === 'renewal' || !t.target_type))
      setTrainers(trainersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setTargets([])
      setTrainers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, targetMonth])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const monthStr = format(targetMonth, 'yyyy-MM')
      const payload: any = {
        ...formData,
        target_amount: parseFloat(formData.target_amount) || 0,
        target_month: monthStr,
        target_type: 'renewal'
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.createTarget(payload)
      toast.success("Renewal target assigned successfully")
      setShowForm(false)
      setFormData({
        trainer_id: "",
        target_amount: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign target")
    }
  }

  const totalTarget = targets.reduce((sum, t) => sum + (parseFloat(t.target_amount || t.target || '0') || 0), 0)
  const totalAchieved = targets.reduce((sum, t) => sum + (parseFloat(t.achieved_amount || t.achieved || '0') || 0), 0)
  const progress = totalTarget > 0 ? (totalAchieved / totalTarget) * 100 : 0

  return (
    <PageContainer
      title="Renewal Target Distribution"
      subtitle="Assign and track renewal targets for trainers"
      actions={
        <GlassButton onClick={() => setShowForm(!showForm)}>
          <Plus className="h-4 w-4 mr-2" />
          {showForm ? 'Cancel' : 'Assign Target'}
        </GlassButton>
      }
    >
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4 mb-4 sm:mb-6">
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Total Target</p>
              <p className="text-2xl font-bold text-white">₹{totalTarget.toFixed(0)}</p>
            </div>
            <Target className="h-8 w-8 text-brand-light-blue" />
          </div>
        </div>
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Achieved</p>
              <p className="text-2xl font-bold text-white">₹{totalAchieved.toFixed(0)}</p>
            </div>
            <TrendingUp className="h-8 w-8 text-green-400" />
          </div>
        </div>
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Progress</p>
              <p className="text-2xl font-bold text-white">{progress.toFixed(1)}%</p>
            </div>
            <div className="w-12 h-12 rounded-full border-4 border-green-400 border-t-transparent" style={{
              transform: 'rotate(-90deg)',
              background: `conic-gradient(green 0% ${progress}%, transparent ${progress}% 100%)`
            }}></div>
          </div>
        </div>
      </div>

      <div className="glass-card-strong p-4 mb-6 flex items-center justify-between">
        <div className="flex items-center space-x-4">
          <Calendar className="h-5 w-5 text-white/70" />
          <span className="text-white font-medium">
            Target Month: {format(targetMonth, 'MMMM yyyy')}
          </span>
        </div>
        <GlassButton
          variant="secondary"
          size="sm"
          onClick={() => {
            const newDate = new Date(targetMonth)
            newDate.setMonth(newDate.getMonth() - 1)
            setTargetMonth(newDate)
          }}
        >
          Previous
        </GlassButton>
        <GlassButton
          variant="secondary"
          size="sm"
          onClick={() => {
            const newDate = new Date(targetMonth)
            newDate.setMonth(newDate.getMonth() + 1)
            setTargetMonth(newDate)
          }}
        >
          Next
        </GlassButton>
      </div>

      {showForm && (
        <Section className="mb-6">
          <div className="glass-card-strong p-6">
            <h2 className="text-xl font-bold text-white mb-4">Assign Target</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Trainer *</label>
                <select
                  required
                  value={formData.trainer_id}
                  onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                >
                  <option value="">Select Trainer</option>
                  {trainers.map((trainer: any) => (
                    <option key={trainer.id || trainer._id} value={trainer.id || trainer._id}>
                      {trainer.name || `${trainer.first_name || ''} ${trainer.last_name || ''}`.trim()}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Target Amount (₹) *</label>
                <input
                  type="number"
                  required
                  step="0.01"
                  value={formData.target_amount}
                  onChange={(e) => setFormData({...formData, target_amount: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  placeholder="Enter target amount"
                />
              </div>
              <div className="flex gap-3">
                <GlassButton type="submit">Assign</GlassButton>
                <GlassButton type="button" variant="secondary" onClick={() => setShowForm(false)}>
                  Cancel
                </GlassButton>
              </div>
            </form>
          </div>
        </Section>
      )}

      <Section title="Trainer Targets">
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-white"></div>
          </div>
        ) : targets.length === 0 ? (
          <div className="glass-card-strong p-12 text-center">
            <Target className="h-16 w-16 mx-auto mb-4 text-white/50" />
            <p className="text-white/70">No targets assigned for this month</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {targets.map((target: any) => {
              const targetAmount = parseFloat(target.target_amount || target.target || '0') || 0
              const achievedAmount = parseFloat(target.achieved_amount || target.achieved || '0') || 0
              const progress = targetAmount > 0 ? (achievedAmount / targetAmount) * 100 : 0
              
              return (
                <div key={target.id || target._id} className="glass-card-strong p-6">
                  <div className="flex items-start justify-between mb-4">
                    <div className="flex items-start space-x-4">
                      <div className="p-3 bg-green-400/20 rounded-xl">
                        <User className="h-6 w-6 text-green-400" />
                      </div>
                      <div>
                        <h3 className="text-lg font-bold text-white mb-1">
                          {target.trainer_name || target.name || 'Unknown Trainer'}
                        </h3>
                        <p className="text-sm text-white/70">Target: ₹{targetAmount.toFixed(0)}</p>
                      </div>
                    </div>
                    <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                      progress >= 100
                        ? 'bg-green-400/20 text-green-400'
                        : progress >= 50
                        ? 'bg-yellow-400/20 text-yellow-400'
                        : 'bg-red-400/20 text-red-400'
                    }`}>
                      {progress.toFixed(0)}%
                    </span>
                  </div>
                  <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 sm:gap-4 mb-3 sm:mb-4">
                    <div>
                      <p className="text-xs text-white/70 mb-1">Target</p>
                      <p className="text-sm font-semibold text-white">₹{targetAmount.toFixed(0)}</p>
                    </div>
                    <div>
                      <p className="text-xs text-white/70 mb-1">Achieved</p>
                      <p className="text-sm font-semibold text-white">₹{achievedAmount.toFixed(0)}</p>
                    </div>
                    <div>
                      <p className="text-xs text-white/70 mb-1">Remaining</p>
                      <p className="text-sm font-semibold text-white">₹{(targetAmount - achievedAmount).toFixed(0)}</p>
                    </div>
                  </div>
                  <div className="w-full bg-white/10 rounded-full h-2">
                    <div
                      className={`h-2 rounded-full ${
                        progress >= 100
                          ? 'bg-green-400'
                          : progress >= 50
                          ? 'bg-yellow-400'
                          : 'bg-red-400'
                      }`}
                      style={{ width: `${Math.min(progress, 100)}%` }}
                    ></div>
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </Section>
    </PageContainer>
  )
}

