"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { UserPlus, FileText, CheckCircle, Clock, Plus, Download, X } from "lucide-react"
import { format } from "date-fns"

export default function StaffOnboardingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [onboardings, setOnboardings] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)
  const [formData, setFormData] = useState({
    staff_id: "",
    status: "pending",
    onboarding_stage: "offer_letter",
    document_type: "offer_letter",
    issue_date: format(new Date(), 'yyyy-MM-dd'),
    effective_date: format(new Date(), 'yyyy-MM-dd'),
    position: "",
    department: "",
    salary: "",
    notes: "",
    location_id: ""
  })

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      setTimeout(() => {
        fetchOnboardings()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchOnboardings = async () => {
    try {
      setLoading(true)
      const response = await hrmApi.getStaffOnboardings().catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [ONBOARDING] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      const data = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setOnboardings(data)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch onboardings")
      }
      setOnboardings([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload if not already set
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId && !payload.location_id) {
        payload.location_id = userLocationId
      }
      
      await hrmApi.createOnboardingDocument(payload)
      toast.success("Onboarding document created successfully")
      setShowForm(false)
      setFormData({
        staff_id: "",
        status: "pending",
        onboarding_stage: "offer_letter",
        document_type: "offer_letter",
        issue_date: format(new Date(), 'yyyy-MM-dd'),
        effective_date: format(new Date(), 'yyyy-MM-dd'),
        position: "",
        department: "",
        salary: "",
        notes: "",
        location_id: ""
      })
      fetchOnboardings()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create document")
    }
  }

  const handleGenerateLetter = async (onboardingId: string, letterType: string) => {
    try {
      const response = await hrmApi.generateLetter(onboardingId, letterType)
      const blob = new Blob([response.data], { type: 'application/pdf' })
      const url = window.URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = `${letterType}-${onboardingId}.pdf`
      a.click()
      window.URL.revokeObjectURL(url)
      toast.success("Letter generated successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to generate letter")
    }
  }

  const getOnboardingProgress = (onboarding: any) => {
    const stages = ['offer_letter', 'appointment_letter', 'promotion_letter']
    const completed = stages.filter(stage => onboarding[stage]).length
    return Math.round((completed / stages.length) * 100)
  }

  return (
    <div className="space-y-6 animate-fade-in-up p-6">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Staff Onboarding</h1>
            <p className="text-base text-gray-600 font-semibold">
              Complete staff onboarding with Offer Letter, Appointment Letter, and Promotion Letter
            </p>
          </div>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center px-6 py-3"
          >
            <Plus size={18} className="mr-2" />
            Start Onboarding
          </button>
        </div>

        {showForm && (
          <div className="glass-card-premium mb-6 rounded-2xl overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <h2 className="text-xl font-black text-gray-900">Start Staff Onboarding</h2>
              <button
                onClick={() => setShowForm(false)}
                className="p-2 hover:bg-white/20 rounded-xl transition-colors"
              >
                <X className="h-5 w-5 text-gray-900" />
              </button>
            </div>
            <form onSubmit={handleSubmit} className="p-6 space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Staff ID *</label>
                  <input
                    type="text"
                    required
                    value={formData.staff_id}
                    onChange={(e) => setFormData({...formData, staff_id: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="Enter staff ID"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Document Type *</label>
                  <select
                    required
                    value={formData.document_type}
                    onChange={(e) => setFormData({...formData, document_type: e.target.value, onboarding_stage: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  >
                    <option value="offer_letter">Offer Letter</option>
                    <option value="appointment_letter">Appointment Letter</option>
                    <option value="promotion_letter">Promotion Letter</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Position *</label>
                  <input
                    type="text"
                    required
                    value={formData.position}
                    onChange={(e) => setFormData({...formData, position: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="Enter position"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Department *</label>
                  <input
                    type="text"
                    required
                    value={formData.department}
                    onChange={(e) => setFormData({...formData, department: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="Enter department"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Issue Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.issue_date}
                    onChange={(e) => setFormData({...formData, issue_date: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Effective Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.effective_date}
                    onChange={(e) => setFormData({...formData, effective_date: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Salary (₹)</label>
                  <input
                    type="number"
                    value={formData.salary}
                    onChange={(e) => setFormData({...formData, salary: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="Enter salary"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  rows={3}
                  className="block w-full px-4 py-3 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  placeholder="Additional notes..."
                />
              </div>
              <div className="flex gap-4 pt-4">
                <button type="submit" className="btn-glass-primary font-bold px-6 py-3">
                  Create Document
                </button>
                <button
                  type="button"
                  onClick={() => setShowForm(false)}
                  className="px-6 py-3 border-2 border-gray-800 rounded-xl text-sm font-bold text-gray-900 bg-white/50 backdrop-blur-sm hover:bg-white/70 transition-all"
                >
                  Cancel
                </button>
              </div>
            </form>
          </div>
        )}

        {loading ? (
          <div className="flex items-center justify-center min-h-[400px]">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
          </div>
        ) : onboardings.length === 0 ? (
          <div className="glass-card-premium text-center py-12 rounded-2xl">
            <UserPlus className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No onboardings</h3>
            <p className="mt-1 text-sm font-semibold text-gray-600">
              No staff onboarding records found
            </p>
          </div>
        ) : (
          <div className="space-y-4">
            {onboardings.map((onboarding: any) => {
              const progress = getOnboardingProgress(onboarding)
              return (
                <div key={onboarding.id || onboarding._id} className="glass-card-premium p-6 rounded-2xl hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between mb-4">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                          <UserPlus size={24} className="text-[#3B82F6]" />
                        </div>
                        <div>
                          <h3 className="font-black text-lg text-gray-900">
                            Staff ID: {onboarding.staff_id}
                          </h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {onboarding.position} • {onboarding.department}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3">
                        <div className="flex items-center justify-between mb-2">
                          <span className="text-sm font-bold text-gray-900">Onboarding Progress</span>
                          <span className="text-sm font-black text-gray-900">{progress}%</span>
                        </div>
                        <div className="w-full bg-white/20 rounded-full h-2">
                          <div
                            className="bg-gradient-to-r from-[#87CEEB] to-[#F59E0B] h-2 rounded-full transition-all"
                            style={{ width: `${progress}%` }}
                          />
                        </div>
                      </div>
                    </div>
                    <div className="ml-4 flex-shrink-0 text-right">
                      <div className="text-2xl font-black text-gray-900">{progress}%</div>
                      <div className="text-sm text-gray-600 font-semibold">Complete</div>
                    </div>
                  </div>

                  <div className="mt-4 space-y-2">
                    {[
                      { key: 'offer_letter', label: 'Offer Letter', icon: FileText },
                      { key: 'appointment_letter', label: 'Appointment Letter', icon: FileText },
                      { key: 'promotion_letter', label: 'Promotion Letter', icon: FileText },
                    ].map(({ key, label, icon: Icon }) => (
                      <div key={key} className="flex items-center justify-between p-3 glass-card-premium rounded-xl">
                        <div className="flex items-center gap-3">
                          {onboarding[key] ? (
                            <CheckCircle size={20} className="text-green-600" />
                          ) : (
                            <Clock size={20} className="text-gray-400" />
                          )}
                          <span className={`font-bold ${onboarding[key] ? 'text-gray-900' : 'text-gray-600'}`}>
                            {label}
                          </span>
                          {onboarding[key] && (
                            <span className="text-xs text-gray-600 font-semibold">
                              {format(new Date(onboarding[key].issue_date || onboarding[key].created_at || onboarding.created_at), 'MMM dd, yyyy')}
                            </span>
                          )}
                        </div>
                        <div className="flex gap-2">
                          {onboarding[key] ? (
                            <button
                              onClick={() => handleGenerateLetter(onboarding.id || onboarding._id, key)}
                              className="btn-glass-secondary text-xs font-bold px-3 py-1"
                            >
                              <Download size={14} className="mr-1" />
                              Download
                            </button>
                          ) : (
                            <button
                              onClick={() => {
                                setFormData({
                                  ...formData,
                                  staff_id: onboarding.staff_id,
                                  document_type: key,
                                  onboarding_stage: key
                                })
                                setShowForm(true)
                              }}
                              className="btn-glass-primary text-xs font-bold px-3 py-1"
                            >
                              Create
                            </button>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}
