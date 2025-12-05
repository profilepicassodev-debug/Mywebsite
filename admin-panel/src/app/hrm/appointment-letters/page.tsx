"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { FileText, Plus, Download, Eye } from "lucide-react"
import { format } from 'date-fns'

export default function AppointmentLettersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [letters, setLetters] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    employee_name: "",
    employee_id: "",
    position: "",
    department: "",
    appointment_date: "",
    reporting_to: "",
    terms: ""
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchLetters()
  }, [session, status, router])

  const fetchLetters = async () => {
    try {
      setLoading(true)
      const response = await hrmApi.getAppointmentLetters()
      const lettersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setLetters(lettersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch appointment letters")
      setLetters([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await hrmApi.createAppointmentLetter(formData)
      setShowForm(false)
      setFormData({ employee_name: "", employee_id: "", position: "", department: "", appointment_date: "", reporting_to: "", terms: "" })
      fetchLetters()
      toast.success("Appointment letter created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create appointment letter")
    }
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">Appointment Letters</h1>
            <p className="text-base text-white/70 mt-2">
              Manage employee appointment letters
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus className="h-4 w-4 mr-2" />
            <span>Create Appointment Letter</span>
          </button>
        </div>

        {showForm && (
          <div className="glass-card-premium mb-6">
            <div className="p-6 border-b border-white/20">
              <h2 className="text-xl font-semibold text-white">Create Appointment Letter</h2>
            </div>
            <form onSubmit={handleSubmit} className="p-6 space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Employee Name</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_name}
                    onChange={(e) => setFormData({...formData, employee_name: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Employee ID</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_id}
                    onChange={(e) => setFormData({...formData, employee_id: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Position</label>
                  <input
                    type="text"
                    required
                    value={formData.position}
                    onChange={(e) => setFormData({...formData, position: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Department</label>
                  <input
                    type="text"
                    required
                    value={formData.department}
                    onChange={(e) => setFormData({...formData, department: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Appointment Date</label>
                  <input
                    type="date"
                    required
                    value={formData.appointment_date}
                    onChange={(e) => setFormData({...formData, appointment_date: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Reporting To</label>
                  <input
                    type="text"
                    value={formData.reporting_to}
                    onChange={(e) => setFormData({...formData, reporting_to: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Terms & Conditions</label>
                <textarea
                  value={formData.terms}
                  onChange={(e) => setFormData({...formData, terms: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  rows={4}
                />
              </div>
              <div className="flex space-x-2 pt-4">
                <button
                  type="submit"
                  className="btn-glass-primary font-bold"
                >
                  Create Appointment Letter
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

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB] mx-auto"></div>
          </div>
        ) : letters.length === 0 ? (
          <div className="glass-card-premium text-center py-12">
            <FileText className="mx-auto h-12 w-12 text-white/40" />
            <h3 className="mt-2 text-sm font-black text-white">No appointment letters</h3>
            <p className="mt-1 text-sm font-semibold text-white/70">
              Get started by creating a new appointment letter.
            </p>
          </div>
        ) : (
          <div className="glass-card-premium overflow-hidden">
            <table className="w-full">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Employee</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Position</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Department</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Appointment Date</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {letters.map((letter) => (
                  <tr key={letter.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-6 py-4 whitespace-nowrap text-white font-semibold">{letter.employee_name}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-white font-semibold">{letter.position}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-white font-semibold">{letter.department}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-white font-semibold">
                      {letter.appointment_date && format(new Date(letter.appointment_date), "MMM dd, yyyy")}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="flex space-x-2">
                        <button className="btn-glass-premium p-2 text-white">
                          <Eye className="h-4 w-4" />
                        </button>
                        <button className="btn-glass-success p-2">
                          <Download className="h-4 w-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

