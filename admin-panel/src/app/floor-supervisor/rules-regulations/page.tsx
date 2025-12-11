"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { floorSupervisorApi, staffApi } from "@/lib/services/api.service"
import { FileText, AlertTriangle, Plus, Edit, Trash2, CheckCircle, XCircle } from "lucide-react"
import { format } from "date-fns"

export default function RulesRegulationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [rules, setRules] = useState<any[]>([])
  const [warnings, setWarnings] = useState<any[]>([])
  const [trainers, setTrainers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'rules' | 'warnings'>('rules')
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    title: "",
    content: "",
    category: "general", // general, attendance, conduct, performance
    effective_date: format(new Date(), 'yyyy-MM-dd')
  })
  const [warningFormData, setWarningFormData] = useState({
    trainer_id: "",
    warning_type: "verbal", // verbal, written, final
    reason: "",
    issued_date: format(new Date(), 'yyyy-MM-dd'),
    notes: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [rulesResponse, warningsResponse, staffResponse] = await Promise.all([
        floorSupervisorApi.getRulesRegulations(),
        floorSupervisorApi.getWarnings(),
        staffApi.getAll()
      ])
      const rulesData = Array.isArray(rulesResponse?.data) ? rulesResponse.data : (Array.isArray(rulesResponse) ? rulesResponse : [])
      const warningsData = Array.isArray(warningsResponse?.data) ? warningsResponse.data : (Array.isArray(warningsResponse) ? warningsResponse : [])
      const staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      const trainerData = staffData.filter((s: any) => 
        s.role?.toLowerCase().includes('trainer') || 
        s.department?.toLowerCase() === 'fitness'
      )
      setRules(rulesData)
      setWarnings(warningsData)
      setTrainers(trainerData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setRules([])
      setWarnings([])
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

  const handleSubmitRule = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await floorSupervisorApi.createRule(formData)
      toast.success("Rule created successfully")
      setShowForm(false)
      setFormData({
        title: "",
        content: "",
        category: "general",
        effective_date: format(new Date(), 'yyyy-MM-dd')
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create rule")
    }
  }

  const handleSubmitWarning = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await floorSupervisorApi.createWarning(warningFormData)
      toast.success("Warning issued successfully")
      setShowForm(false)
      setWarningFormData({
        trainer_id: "",
        warning_type: "verbal",
        reason: "",
        issued_date: format(new Date(), 'yyyy-MM-dd'),
        notes: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to issue warning")
    }
  }

  const getTrainerName = (trainerId: string) => {
    const trainer = trainers.find(t => (t.id || t._id) === trainerId)
    return trainer ? `${trainer.first_name || trainer.firstName} ${trainer.last_name || trainer.lastName}` : 'Unknown'
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Rules & Regulations</h1>
          <p className="text-base text-white/70 mt-2">
            Manage rules, regulations, and disciplinary actions for trainers
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          {activeTab === 'rules' ? 'Add Rule' : 'Issue Warning'}
        </button>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'rules', label: 'Rules & Regulations', count: rules.length },
              { id: 'warnings', label: 'Warnings & Disciplinary', count: warnings.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => {
                  setActiveTab(tab.id as any)
                  setShowForm(false)
                }}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  activeTab === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 glass-badge">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>
      </div>

      {/* Add Rule Form */}
      {showForm && activeTab === 'rules' && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Add Rule & Regulation</h2>
          <form onSubmit={handleSubmitRule} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Title *</label>
                <input
                  type="text"
                  required
                  value={formData.title}
                  onChange={(e) => setFormData({...formData, title: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Rule title"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Category *</label>
                <select
                  required
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="general">General</option>
                  <option value="attendance">Attendance</option>
                  <option value="conduct">Conduct</option>
                  <option value="performance">Performance</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Effective Date *</label>
                <input
                  type="date"
                  required
                  value={formData.effective_date}
                  onChange={(e) => setFormData({...formData, effective_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Content *</label>
              <textarea
                required
                value={formData.content}
                onChange={(e) => setFormData({...formData, content: e.target.value})}
                rows={8}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Rule content..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Rule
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

      {/* Issue Warning Form */}
      {showForm && activeTab === 'warnings' && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Issue Warning</h2>
          <form onSubmit={handleSubmitWarning} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Trainer *</label>
                <select
                  required
                  value={warningFormData.trainer_id}
                  onChange={(e) => setWarningFormData({...warningFormData, trainer_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select trainer</option>
                  {trainers.map((trainer: any) => (
                    <option key={trainer.id || trainer._id} value={trainer.id || trainer._id}>
                      {trainer.first_name || trainer.firstName} {trainer.last_name || trainer.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Warning Type *</label>
                <select
                  required
                  value={warningFormData.warning_type}
                  onChange={(e) => setWarningFormData({...warningFormData, warning_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="verbal">Verbal Warning</option>
                  <option value="written">Written Warning</option>
                  <option value="final">Final Warning</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Issued Date *</label>
                <input
                  type="date"
                  required
                  value={warningFormData.issued_date}
                  onChange={(e) => setWarningFormData({...warningFormData, issued_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Reason *</label>
              <textarea
                required
                value={warningFormData.reason}
                onChange={(e) => setWarningFormData({...warningFormData, reason: e.target.value})}
                rows={4}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Warning reason..."
              />
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={warningFormData.notes}
                onChange={(e) => setWarningFormData({...warningFormData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Additional notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Issue Warning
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

      {/* Rules List */}
      {activeTab === 'rules' && (
        <div className="glass-card-premium overflow-hidden">
          <div className="p-6">
            {loading ? (
              <div className="flex justify-center items-center h-64">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : rules.length === 0 ? (
              <div className="text-center py-12">
                <FileText className="mx-auto h-12 w-12 text-white/40" />
                <h3 className="mt-2 text-sm font-bold text-white">No rules</h3>
                <p className="mt-1 text-sm font-semibold text-white/70">
                  No rules and regulations defined yet
                </p>
              </div>
            ) : (
              <div className="space-y-4">
                {rules.map((rule: any) => (
                  <div key={rule.id || rule._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                            <FileText size={24} className="text-[#3B82F6]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">{rule.title}</h3>
                            <p className="text-sm text-white/70 font-semibold">
                              Effective: {format(new Date(rule.effective_date || rule.created_at), 'MMM dd, yyyy')}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3">
                          <span className={`glass-badge ${
                            rule.category === 'attendance' ? 'bg-blue-500/20 text-blue-400 border-blue-500/30' :
                            rule.category === 'conduct' ? 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30' :
                            rule.category === 'performance' ? 'bg-purple-500/20 text-purple-400 border-purple-500/30' :
                            'bg-gray-500/20 text-gray-400 border-gray-500/30'
                          }`}>
                            {rule.category}
                          </span>
                        </div>
                        <div className="mt-3 p-3 glass-list-item rounded-xl">
                          <p className="text-sm text-white/90 font-semibold whitespace-pre-wrap">{rule.content}</p>
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      )}

      {/* Warnings List */}
      {activeTab === 'warnings' && (
        <div className="glass-card-premium overflow-hidden">
          <div className="p-6">
            {loading ? (
              <div className="flex justify-center items-center h-64">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : warnings.length === 0 ? (
              <div className="text-center py-12">
                <AlertTriangle className="mx-auto h-12 w-12 text-white/40" />
                <h3 className="mt-2 text-sm font-bold text-white">No warnings</h3>
                <p className="mt-1 text-sm font-semibold text-white/70">
                  No warnings issued yet
                </p>
              </div>
            ) : (
              <div className="space-y-4">
                {warnings.map((warning: any) => (
                  <div key={warning.id || warning._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                            <AlertTriangle size={24} className="text-[#EF4444]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {getTrainerName(warning.trainer_id)}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              Issued: {format(new Date(warning.issued_date || warning.created_at), 'MMM dd, yyyy')}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3">
                          <span className={`glass-badge ${
                            warning.warning_type === 'final' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                            warning.warning_type === 'written' ? 'bg-orange-500/20 text-orange-400 border-orange-500/30' :
                            'bg-yellow-500/20 text-yellow-400 border-yellow-500/30'
                          }`}>
                            {warning.warning_type}
                          </span>
                        </div>
                        <div className="mt-3 p-3 glass-list-item rounded-xl">
                          <p className="text-sm text-white/90 font-semibold mb-2">
                            <strong>Reason:</strong> {warning.reason}
                          </p>
                          {warning.notes && (
                            <p className="text-sm text-white/70 font-semibold">{warning.notes}</p>
                          )}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  )
}

