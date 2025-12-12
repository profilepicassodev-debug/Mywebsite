"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi, locationsApi } from "@/lib/services/api.service"
import { XCircle, Plus, X, Eye } from "lucide-react"
import { format } from 'date-fns'
import { LetterTemplate } from "@/components/hrm/LetterTemplate"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"

export default function TerminationLettersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [letters, setLetters] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [showPreview, setShowPreview] = useState(false)
  const [previewData, setPreviewData] = useState<any>(null)
  const [locations, setLocations] = useState<any[]>([])
  const [formData, setFormData] = useState({
    employee_id: "",
    employee_name: "",
    termination_date: "",
    last_working_day: "",
    reason: "",
    notice_period: "",
    issued_by: "",
    location_id: ""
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
        fetchLocations()
        fetchLetters()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchLocations = async () => {
    try {
      const response = await locationsApi.getAll().catch(() => ({ data: [] }))
      const locationsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setLocations(locationsData)
    } catch (error: any) {
      console.error("Error fetching locations:", error)
    }
  }

  const fetchLetters = async () => {
    try {
      setLoading(true)
      const response = await hrmApi.getTerminationLetters().catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [TERMINATION LETTERS] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      const lettersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setLetters(lettersData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch termination letters")
      }
      setLetters([])
    } finally {
      setLoading(false)
    }
  }

  const handlePreview = () => {
    if (!formData.employee_name || !formData.termination_date || !formData.last_working_day || !formData.reason || !formData.location_id) {
      toast.error("Please fill in all required fields (including location) before previewing")
      return
    }
    setPreviewData(formData)
    setShowPreview(true)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await hrmApi.createTerminationLetter(formData)
      setShowForm(false)
      setFormData({ employee_id: "", employee_name: "", termination_date: "", last_working_day: "", reason: "", notice_period: "", issued_by: "", location_id: "" })
      fetchLetters()
      toast.success("Termination letter created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create termination letter")
    }
  }

  const handleViewLetter = (letter: any) => {
    setPreviewData(letter)
    setShowPreview(true)
  }

  return (
    <div className="space-y-6 animate-fade-in-up p-6">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Termination Letters</h1>
            <p className="text-base text-gray-600 font-semibold">
              Manage employee termination letters
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="btn-glass-primary font-bold flex items-center px-6 py-3"
          >
            <Plus className="h-4 w-4 mr-2" />
            <span>Issue Termination Letter</span>
          </button>
        </div>

        {showForm && (
          <div className="glass-card-premium mb-6 rounded-2xl overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <h2 className="text-xl font-black text-gray-900">Issue Termination Letter</h2>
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
                  <label className="block text-sm font-bold text-gray-900 mb-2">Employee ID *</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_id}
                    onChange={(e) => setFormData({...formData, employee_id: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="Enter employee ID"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Employee Name *</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_name}
                    onChange={(e) => setFormData({...formData, employee_name: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="Enter employee name"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Termination Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.termination_date}
                    onChange={(e) => setFormData({...formData, termination_date: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Last Working Day *</label>
                  <input
                    type="date"
                    required
                    value={formData.last_working_day}
                    onChange={(e) => setFormData({...formData, last_working_day: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Notice Period (days)</label>
                  <input
                    type="number"
                    value={formData.notice_period}
                    onChange={(e) => setFormData({...formData, notice_period: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="e.g., 30"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Issued By *</label>
                  <input
                    type="text"
                    required
                    value={formData.issued_by}
                    onChange={(e) => setFormData({...formData, issued_by: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="HR Manager"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Location *</label>
                  <Select
                    value={formData.location_id}
                    onValueChange={(value) => setFormData({...formData, location_id: value})}
                  >
                    <SelectTrigger className="h-12 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium">
                      <SelectValue placeholder="Select location" />
                    </SelectTrigger>
                    <SelectContent>
                      {locations.map((location) => (
                        <SelectItem key={location.id} value={location.id}>
                          {location.name} {location.city && `(${location.city})`}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Reason for Termination *</label>
                <textarea
                  required
                  value={formData.reason}
                  onChange={(e) => setFormData({...formData, reason: e.target.value})}
                  className="block w-full px-4 py-3 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  rows={4}
                  placeholder="Enter reason for termination"
                />
              </div>
              <div className="flex space-x-3 pt-4">
                <button
                  type="button"
                  onClick={handlePreview}
                  className="btn-glass-secondary font-bold px-6 py-3"
                >
                  Preview Letter
                </button>
                <button
                  type="submit"
                  className="btn-glass-primary font-bold px-6 py-3 bg-red-600 hover:bg-red-700"
                >
                  Issue & Save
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

        {showPreview && previewData && (
          <LetterTemplate
            type="termination"
            data={previewData}
            onClose={() => setShowPreview(false)}
            locationName={locations.find(l => l.id === previewData.location_id)?.name}
          />
        )}

        {loading ? (
          <div className="flex items-center justify-center min-h-[400px]">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
          </div>
        ) : letters.length === 0 ? (
          <div className="glass-card-premium text-center py-12 rounded-2xl">
            <XCircle className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No termination letters issued yet</h3>
            <p className="mt-1 text-sm font-semibold text-gray-600">
              Get started by creating a new termination letter.
            </p>
          </div>
        ) : (
          <div className="glass-card-premium overflow-hidden rounded-2xl">
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-white/20">
                <thead className="bg-white/30 backdrop-blur-sm">
                  <tr>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Employee</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Location</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Termination Date</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Last Working Day</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Notice Period</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Reason</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                  </tr>
                </thead>
                <tbody className="bg-white/20 divide-y divide-white/20">
                  {letters.map((letter) => (
                    <tr key={letter.id} className="hover:bg-white/30 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div>
                          <div className="font-bold text-gray-900">{letter.employee_name}</div>
                          <div className="text-sm text-gray-600 font-medium">{letter.employee_id}</div>
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">
                        {locations.find(l => l.id === letter.location_id)?.name || letter.location_id || "N/A"}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">
                        {letter.termination_date && format(new Date(letter.termination_date), "MMM dd, yyyy")}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">
                        {letter.last_working_day && format(new Date(letter.last_working_day), "MMM dd, yyyy")}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">{letter.notice_period || "N/A"} days</td>
                      <td className="px-6 py-4 text-gray-900 font-medium">{letter.reason?.substring(0, 50)}...</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <button 
                          onClick={() => handleViewLetter(letter)}
                          className="p-2 rounded-xl bg-white/50 hover:bg-white/70 border-2 border-gray-800 transition-all"
                          title="View Letter"
                        >
                          <Eye className="h-4 w-4 text-gray-900" />
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}
