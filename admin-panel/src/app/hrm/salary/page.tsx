"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { DollarSign, Plus, Edit } from "lucide-react"
import { format } from 'date-fns'

export default function SalaryPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [salaries, setSalaries] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingId, setEditingId] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    employee_id: "",
    employee_name: "",
    base_salary: "",
    allowances: "",
    deductions: "",
    effective_date: "",
    notes: ""
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm', 'accountant']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchSalaries()
  }, [session, status, router])

  const fetchSalaries = async () => {
    try {
      setLoading(true)
      const response = await hrmApi.getSalary()
      const salariesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setSalaries(salariesData)
    } catch (error: any) {
      console.error("Error fetching salaries:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch salaries")
      setSalaries([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const response = editingId 
        ? await hrmApi.updateSalary(editingId, formData)
        : await hrmApi.createSalary(formData)
      
      setShowForm(false)
      setEditingId(null)
      setFormData({ employee_id: "", employee_name: "", base_salary: "", allowances: "", deductions: "", effective_date: "", notes: "" })
      fetchSalaries()
      toast.success(editingId ? "Salary updated successfully" : "Salary created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save salary record")
    }
  }

  const handleEdit = (salary: any) => {
    setEditingId(salary.employee_id)
    setFormData({
      employee_id: salary.employee_id || "",
      employee_name: salary.employee_name || "",
      base_salary: salary.base_salary || "",
      allowances: salary.allowances || "",
      deductions: salary.deductions || "",
      effective_date: salary.effective_date || "",
      notes: salary.notes || ""
    })
    setShowForm(true)
  }

  const calculateNet = (base: number, allowances: number, deductions: number) => {
    return (base || 0) + (allowances || 0) - (deductions || 0)
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">Salary Management</h1>
            <p className="text-base text-white/70 mt-2">
              Manage employee salary records
            </p>
          </div>
          <button
            onClick={() => {
              setShowForm(true)
              setEditingId(null)
              setFormData({ employee_id: "", employee_name: "", base_salary: "", allowances: "", deductions: "", effective_date: "", notes: "" })
            }}
            className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
          >
            <Plus className="h-4 w-4" />
            <span>Add Salary Record</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold text-white mb-4">
              {editingId ? "Edit Salary Record" : "Add Salary Record"}
            </h2>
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
                    disabled={!!editingId}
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
                  <label className="block text-sm font-medium mb-2">Base Salary (₹)</label>
                  <input
                    type="number"
                    required
                    value={formData.base_salary}
                    onChange={(e) => setFormData({...formData, base_salary: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Allowances (₹)</label>
                  <input
                    type="number"
                    value={formData.allowances}
                    onChange={(e) => setFormData({...formData, allowances: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Deductions (₹)</label>
                  <input
                    type="number"
                    value={formData.deductions}
                    onChange={(e) => setFormData({...formData, deductions: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Effective Date</label>
                  <input
                    type="date"
                    required
                    value={formData.effective_date}
                    onChange={(e) => setFormData({...formData, effective_date: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={3}
                />
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90"
                >
                  {editingId ? "Update" : "Create"} Salary Record
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setShowForm(false)
                    setEditingId(null)
                  }}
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
        ) : (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden border border-gray-200 dark:border-gray-700">
            <table className="w-full">
              <thead className="bg-gray-50 dark:bg-gray-700">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Employee</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Base Salary</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Allowances</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Deductions</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Net Salary</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Effective Date</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                {salaries.map((salary) => (
                  <tr key={salary.employee_id || salary.id}>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div>
                        <div className="font-medium">{salary.employee_name}</div>
                        <div className="text-sm text-gray-500">{salary.employee_id}</div>
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">₹{parseFloat(salary.base_salary || 0).toLocaleString()}</td>
                    <td className="px-6 py-4 whitespace-nowrap">₹{parseFloat(salary.allowances || 0).toLocaleString()}</td>
                    <td className="px-6 py-4 whitespace-nowrap">₹{parseFloat(salary.deductions || 0).toLocaleString()}</td>
                    <td className="px-6 py-4 whitespace-nowrap font-semibold">
                      ₹{calculateNet(salary.base_salary, salary.allowances, salary.deductions).toLocaleString()}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      {salary.effective_date && format(new Date(salary.effective_date), "MMM dd, yyyy")}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <button
                        onClick={() => handleEdit(salary)}
                        className="p-2 text-brand-light-blue hover:bg-brand-light-blue/10 rounded"
                      >
                        <Edit className="h-4 w-4" />
                      </button>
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


