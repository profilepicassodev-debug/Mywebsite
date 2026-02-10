"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { Mail, Save, Plus, Trash2, X } from "lucide-react"

export default function EmailTemplatesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [templates, setTemplates] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    name: "",
    subject: "",
    body: "",
    type: "welcome"
  })
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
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
      fetchTemplates()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchTemplates = async () => {
    try {
      setLoading(true)
      // TODO: Add email templates API endpoint
      setTemplates([
        { id: 1, name: "Welcome Email", subject: "Welcome to TheXL Gym", type: "welcome" },
        { id: 2, name: "Payment Reminder", subject: "Payment Due Reminder", type: "payment_reminder" },
        { id: 3, name: "Membership Expiry", subject: "Your Membership is Expiring", type: "expiry" }
      ])
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch templates")
      }
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // TODO: Add email template API endpoint
      toast.success("Email template saved successfully")
      setShowForm(false)
      setFormData({ name: "", subject: "", body: "", type: "welcome" })
      fetchTemplates()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save template")
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Email Templates</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">Manage email templates for automated communications</p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 h-auto sm:h-12 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 mr-2" />
          <span>New Template</span>
        </button>
      </div>

      {showForm && (
        <div className="glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60 mb-4 sm:mb-6">
          <div className="flex justify-between items-center mb-4 sm:mb-6">
            <h2 className="text-lg sm:text-xl font-black text-gray-900">Create Email Template</h2>
            <button
              onClick={() => {
                setShowForm(false)
                setFormData({ name: "", subject: "", body: "", type: "welcome" })
              }}
              className="text-gray-500 hover:text-gray-700"
            >
              <X size={18} className="h-4 w-4 sm:h-5 sm:w-5" />
            </button>
          </div>
          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Template Name</label>
              <input
                type="text"
                required
                value={formData.name}
                onChange={(e) => setFormData({...formData, name: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Welcome Email"
              />
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Type</label>
              <select
                required
                value={formData.type}
                onChange={(e) => setFormData({...formData, type: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium appearance-none"
              >
                <option value="welcome">Welcome</option>
                <option value="payment_reminder">Payment Reminder</option>
                <option value="expiry">Membership Expiry</option>
                <option value="renewal">Renewal</option>
              </select>
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Subject</label>
              <input
                type="text"
                required
                value={formData.subject}
                onChange={(e) => setFormData({...formData, subject: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Email subject"
              />
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Body</label>
              <textarea
                required
                value={formData.body}
                onChange={(e) => setFormData({...formData, body: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={8}
                placeholder="Email body content"
              />
            </div>

            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold flex items-center justify-center px-4 sm:px-6 py-2.5 sm:py-3 h-10 sm:h-12 w-full sm:w-auto text-sm sm:text-base"
              >
                <Save className="h-4 w-4 mr-2" />
                <span>Save Template</span>
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setFormData({ name: "", subject: "", body: "", type: "welcome" })
                }}
                className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2.5 sm:py-3 h-10 sm:h-12 w-full sm:w-auto text-sm sm:text-base"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
        {templates.map((template) => (
          <div key={template.id} className="glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60">
            <div className="flex items-center justify-between mb-4">
              <div className="flex items-center space-x-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <Mail className="h-5 w-5 text-[#87CEEB]" />
                </div>
                <h3 className="text-lg font-black text-gray-900">{template.name}</h3>
              </div>
              <button className="text-red-600 hover:text-red-700 p-2 rounded-xl hover:bg-red-50 transition-colors">
                <Trash2 className="h-4 w-4" />
              </button>
            </div>
            <p className="text-sm text-gray-600 font-semibold mb-3">{template.subject}</p>
            <span className="inline-block px-3 py-1.5 text-xs font-bold bg-[#87CEEB]/20 text-[#87CEEB] border-2 border-[#87CEEB]/30 rounded-xl">
              {template.type}
            </span>
          </div>
        ))}
      </div>
    </div>
  )
}
