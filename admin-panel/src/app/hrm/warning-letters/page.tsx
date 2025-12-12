"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi, locationsApi } from "@/lib/services/api.service"
import { AlertTriangle, Plus, X } from "lucide-react"
import { format } from 'date-fns'
import { LetterTemplate } from "@/components/hrm/LetterTemplate"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"

export default function WarningLettersPage() {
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
    warning_type: "verbal",
    issue_description: "",
    warning_date: "",
    action_required: "",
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
      const response = await hrmApi.getWarningLetters().catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [WARNING LETTERS] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      const lettersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setLetters(lettersData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch warning letters")
      }
      setLetters([])
    } finally {
      setLoading(false)
    }
  }

  const handlePreview = () => {
    if (!formData.employee_name || !formData.warning_date || !formData.issue_description || !formData.location_id) {
      toast.error("Please fill in all required fields (including location) before previewing")
      return
    }
    setPreviewData(formData)
    setShowPreview(true)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await hrmApi.createWarningLetter(formData)
      setShowForm(false)
      setFormData({ employee_id: "", employee_name: "", warning_type: "verbal", issue_description: "", warning_date: "", action_required: "", issued_by: "", location_id: "" })
      fetchLetters()
      toast.success("Warning letter created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create warning letter")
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
            <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Warning Letters</h1>
            <p className="text-base text-gray-600 font-semibold">
              Manage employee warning letters and notices
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="btn-glass-primary font-bold flex items-center px-6 py-3"
          >
            <Plus className="h-4 w-4 mr-2" />
            <span>Issue Warning Letter</span>
          </button>
        </div>

        {showForm && (
          <div className="glass-card-premium mb-6 rounded-2xl overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <h2 className="text-xl font-black text-gray-900">Issue Warning Letter</h2>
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
                  <label className="block text-sm font-bold text-gray-900 mb-2">Warning Type *</label>
                  <select
                    value={formData.warning_type}
                    onChange={(e) => setFormData({...formData, warning_type: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  >
                    <option value="verbal">Verbal Warning</option>
                    <option value="written">Written Warning</option>
                    <option value="final">Final Warning</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Warning Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.warning_date}
                    onChange={(e) => setFormData({...formData, warning_date: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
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
                <label className="block text-sm font-bold text-gray-900 mb-2">Issue Description *</label>
                <textarea
                  required
                  value={formData.issue_description}
                  onChange={(e) => setFormData({...formData, issue_description: e.target.value})}
                  className="block w-full px-4 py-3 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  rows={4}
                  placeholder="Describe the issue or violation"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Action Required</label>
                <textarea
                  value={formData.action_required}
                  onChange={(e) => setFormData({...formData, action_required: e.target.value})}
                  className="block w-full px-4 py-3 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  rows={3}
                  placeholder="Describe the action required from the employee"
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
                  className="btn-glass-primary font-bold px-6 py-3"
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
            type="warning"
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
            <AlertTriangle className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No warning letters issued yet</h3>
            <p className="mt-1 text-sm font-semibold text-gray-600">
              Get started by creating a new warning letter.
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
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Warning Type</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Issue</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Issued By</th>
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
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-3 py-1 rounded-full text-xs font-bold ${
                          letter.warning_type === "final" ? "bg-red-100 text-red-800 border-2 border-red-300" :
                          letter.warning_type === "written" ? "bg-orange-100 text-orange-800 border-2 border-orange-300" :
                          "bg-yellow-100 text-yellow-800 border-2 border-yellow-300"
                        }`}>
                          {letter.warning_type.charAt(0).toUpperCase() + letter.warning_type.slice(1)}
                        </span>
                      </td>
                      <td className="px-6 py-4 text-gray-900 font-medium">{letter.issue_description?.substring(0, 50)}...</td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">
                        {letter.warning_date && format(new Date(letter.warning_date), "MMM dd, yyyy")}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">{letter.issued_by}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <button 
                          onClick={() => handleViewLetter(letter)}
                          className="p-2 rounded-xl bg-white/50 hover:bg-white/70 border-2 border-gray-800 transition-all"
                          title="View Letter"
                        >
                          <AlertTriangle className="h-4 w-4 text-gray-900" />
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
