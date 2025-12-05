"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { AlertTriangle, Plus, Download, Eye } from "lucide-react"
import { format } from 'date-fns'

export default function WarningLettersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [letters, setLetters] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    employee_id: "",
    employee_name: "",
    warning_type: "verbal",
    issue_description: "",
    warning_date: "",
    action_required: "",
    issued_by: ""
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
      const response = await hrmApi.getWarningLetters()
      const lettersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setLetters(lettersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch warning letters")
      setLetters([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await hrmApi.createWarningLetter(formData)
      setShowForm(false)
      setFormData({ employee_id: "", employee_name: "", warning_type: "verbal", issue_description: "", warning_date: "", action_required: "", issued_by: "" })
      fetchLetters()
      toast.success("Warning letter created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create warning letter")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">Warning Letters</h1>
            <p className="text-base text-white/70 mt-2">
              Manage employee warning letters and notices
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
          >
            <Plus className="h-4 w-4" />
            <span>Issue Warning Letter</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold text-white mb-4">Issue Warning Letter</h2>
            <form onSubmit={handleSubmit} className="space-y-4 relative">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Employee ID</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_id}
                    onChange={(e) => setFormData({...formData, employee_id: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Employee Name</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_name}
                    onChange={(e) => setFormData({...formData, employee_name: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Warning Type</label>
                  <select
                    value={formData.warning_type}
                    onChange={(e) => setFormData({...formData, warning_type: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  >
                    <option value="verbal">Verbal Warning</option>
                    <option value="written">Written Warning</option>
                    <option value="final">Final Warning</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Warning Date</label>
                  <input
                    type="date"
                    required
                    value={formData.warning_date}
                    onChange={(e) => setFormData({...formData, warning_date: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Issued By</label>
                  <input
                    type="text"
                    required
                    value={formData.issued_by}
                    onChange={(e) => setFormData({...formData, issued_by: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Issue Description</label>
                <textarea
                  required
                  value={formData.issue_description}
                  onChange={(e) => setFormData({...formData, issue_description: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={4}
                />
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Action Required</label>
                <textarea
                  value={formData.action_required}
                  onChange={(e) => setFormData({...formData, action_required: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={3}
                />
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90"
                >
                  Issue Warning Letter
                </button>
                <button
                  type="button"
                  onClick={() => setShowForm(false)}
                  className="px-4 py-2 bg-gray-300 dark:bg-gray-600 rounded-lg"
                >
                  Cancel
                </button>
              </div>
            </form>
          </div>
        )}

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
          </div>
        ) : letters.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <AlertTriangle className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-white/70">No warning letters issued yet</p>
          </div>
        ) : (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden border border-gray-200 dark:border-gray-700">
            <table className="w-full">
              <thead className="bg-gray-50 dark:bg-gray-700">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Employee</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Warning Type</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Issue</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Date</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Issued By</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                {letters.map((letter) => (
                  <tr key={letter.id}>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div>
                        <div className="font-medium">{letter.employee_name}</div>
                        <div className="text-sm text-gray-500">{letter.employee_id}</div>
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className={`px-2 py-1 rounded text-xs ${
                        letter.warning_type === "final" ? "bg-red-100 text-red-800" :
                        letter.warning_type === "written" ? "bg-orange-100 text-orange-800" :
                        "bg-yellow-100 text-yellow-800"
                      }`}>
                        {letter.warning_type}
                      </span>
                    </td>
                    <td className="px-6 py-4">{letter.issue_description?.substring(0, 50)}...</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      {letter.warning_date && format(new Date(letter.warning_date), "MMM dd, yyyy")}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">{letter.issued_by}</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="flex space-x-2">
                        <button className="p-2 text-brand-light-blue hover:bg-brand-light-blue/10 rounded">
                          <Eye className="h-4 w-4" />
                        </button>
                        <button className="p-2 text-green-600 hover:bg-green-50 rounded">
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

