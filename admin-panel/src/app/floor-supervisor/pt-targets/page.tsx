"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { floorSupervisorApi, ptManagerApi } from "@/lib/services/api.service"
import { Target, Users, Calendar, TrendingUp, Plus } from "lucide-react"
import { format } from "date-fns"

export default function PTTargetsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [targets, setTargets] = useState<any[]>([])
  const [trainers, setTrainers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'pt' | 'renewals'>('pt')
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    trainer_id: "",
    target_type: "pt", // pt, renewals
    target_value: "",
    month: format(new Date(), 'yyyy-MM'),
    notes: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [targetsResponse, trainersResponse] = await Promise.all([
        ptManagerApi.getTargets(),
        floorSupervisorApi.getTrainers()
      ])
      const targetsData = Array.isArray(targetsResponse?.data) ? targetsResponse.data : (Array.isArray(targetsResponse) ? targetsResponse : [])
      const trainersData = Array.isArray(trainersResponse?.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])
      setTargets(targetsData)
      setTrainers(trainersData)
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view targets.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setTargets([])
      setTrainers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['operations', 'floor_supervisor', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await ptManagerApi.createTarget(formData)
      toast.success("Target created successfully")
      setShowForm(false)
      setFormData({
        trainer_id: "",
        target_type: "pt",
        target_value: "",
        month: format(new Date(), 'yyyy-MM'),
        notes: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create targets.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to create target")
      }
    }
  }

  const getTrainerName = (trainerId: string) => {
    const trainer = trainers.find(t => (t.id || t._id) === trainerId)
    return trainer ? trainer.name || `${trainer.first_name} ${trainer.last_name}` : 'Unknown'
  }

  const ptTargets = targets.filter(t => t.target_type === 'pt')
  const renewalTargets = targets.filter(t => t.target_type === 'renewals')

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Floor Targets</h1>
          <p className="text-base text-white/70 mt-2">
            Manage Personal Training and Renewal targets for trainers
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Set Target
        </button>
      </div>

      {/* New Target Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Set Floor Target</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Trainer *</label>
                <select
                  required
                  value={formData.trainer_id}
                  onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select trainer</option>
                  {trainers.map((trainer: any) => (
                    <option key={trainer.id || trainer._id} value={trainer.id || trainer._id}>
                      {trainer.name || `${trainer.first_name} ${trainer.last_name}`}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Target Type *</label>
                <select
                  required
                  value={formData.target_type}
                  onChange={(e) => setFormData({...formData, target_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="pt">Personal Training</option>
                  <option value="renewals">Renewals</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Target Value *</label>
                <input
                  type="number"
                  required
                  value={formData.target_value}
                  onChange={(e) => setFormData({...formData, target_value: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter target value"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Month *</label>
                <input
                  type="month"
                  required
                  value={formData.month}
                  onChange={(e) => setFormData({...formData, month: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Target notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Set Target
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            <button
              onClick={() => setActiveTab('pt')}
              className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                activeTab === 'pt'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Target size={16} />
                <span>Personal Training</span>
                <span className="ml-1 glass-badge">{ptTargets.length}</span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('renewals')}
              className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                activeTab === 'renewals'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <TrendingUp size={16} />
                <span>Renewals</span>
                <span className="ml-1 glass-badge">{renewalTargets.length}</span>
              </div>
            </button>
          </nav>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : (activeTab === 'pt' ? ptTargets : renewalTargets).length === 0 ? (
            <div className="text-center py-12">
              <Target className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No targets</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No {activeTab === 'pt' ? 'PT' : 'renewal'} targets set
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {(activeTab === 'pt' ? ptTargets : renewalTargets).map((target: any) => {
                const progress = target.achieved ? (target.achieved / target.target_value) * 100 : 0
                return (
                  <div key={target.id || target._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                            <Users size={24} className="text-[#8B5CF6]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {getTrainerName(target.trainer_id)}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {format(new Date(target.month + '-01'), 'MMMM yyyy')}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3">
                          <div className="flex items-center justify-between mb-2">
                            <span className="text-sm font-semibold text-white/70">
                              Target: {target.target_value}
                            </span>
                            <span className="text-sm font-bold text-white">
                              Achieved: {target.achieved || 0} ({Math.round(progress)}%)
                            </span>
                          </div>
                          <div className="w-full bg-white/20 rounded-full h-2">
                            <div 
                              className="bg-gradient-to-r from-brand-light-blue to-brand-yellow h-2 rounded-full transition-all"
                              style={{ width: `${Math.min(progress, 100)}%` }}
                            />
                          </div>
                        </div>
                        {target.notes && (
                          <p className="mt-2 text-sm text-white/70 font-semibold">{target.notes}</p>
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
    </div>
  )
}

