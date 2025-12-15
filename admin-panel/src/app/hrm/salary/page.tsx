"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { DollarSign, Plus, Edit, X } from "lucide-react"
import { format } from 'date-fns'

export default function SalaryPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [salaries, setSalaries] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingId, setEditingId] = useState<string | null>(null)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)
  const [formData, setFormData] = useState({
    employee_id: "",
    employee_name: "",
    base_salary: "",
    allowances: "",
    deductions: "",
    effective_date: "",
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
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm', 'accountant']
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
        fetchSalaries()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchSalaries = async () => {
    try {
      setLoading(true)
      const response = await hrmApi.getSalary().catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [SALARY] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      const salariesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setSalaries(salariesData)
    } catch (error: any) {
      console.error("Error fetching salaries:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch salaries")
      }
      setSalaries([])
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
      
      const response = editingId 
        ? await hrmApi.updateSalary(editingId, payload)
        : await hrmApi.createSalary(payload)
      
      setShowForm(false)
      setEditingId(null)
      setFormData({ employee_id: "", employee_name: "", base_salary: "", allowances: "", deductions: "", effective_date: "", notes: "", location_id: "" })
      fetchSalaries()
      toast.success(editingId ? "Salary updated successfully" : "Salary created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save salary record")
    }
  }

  const handleEdit = (salary: any) => {
    setEditingId(salary.employee_id || salary.id)
    setFormData({
      employee_id: salary.employee_id || "",
      employee_name: salary.employee_name || "",
      base_salary: salary.base_salary || "",
      allowances: salary.allowances || "",
      deductions: salary.deductions || "",
      effective_date: salary.effective_date || "",
      notes: salary.notes || "",
      location_id: salary.location_id || ""
    })
    setShowForm(true)
  }

  const calculateNet = (base: number, allowances: number, deductions: number) => {
    return (base || 0) + (allowances || 0) - (deductions || 0)
  }

  return (
    <div className="space-y-6 animate-fade-in-up p-6">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Salary Management</h1>
            <p className="text-base text-gray-600 font-semibold">
              Manage employee salary records
            </p>
          </div>
          <button
            onClick={() => {
              setShowForm(true)
              setEditingId(null)
              setFormData({ employee_id: "", employee_name: "", base_salary: "", allowances: "", deductions: "", effective_date: "", notes: "", location_id: "" })
            }}
            className="btn-glass-primary font-bold flex items-center px-6 py-3"
          >
            <Plus className="h-4 w-4 mr-2" />
            <span>Add Salary Record</span>
          </button>
        </div>

        {showForm && (
          <div className="glass-card-premium mb-6 rounded-2xl overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <h2 className="text-xl font-black text-gray-900">
                {editingId ? "Edit Salary Record" : "Add Salary Record"}
              </h2>
              <button
                onClick={() => {
                  setShowForm(false)
                  setEditingId(null)
                }}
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
                    disabled={!!editingId}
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
                  <label className="block text-sm font-bold text-gray-900 mb-2">Base Salary (₹) *</label>
                  <input
                    type="number"
                    required
                    value={formData.base_salary}
                    onChange={(e) => setFormData({...formData, base_salary: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="e.g., 25000"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Allowances (₹)</label>
                  <input
                    type="number"
                    value={formData.allowances}
                    onChange={(e) => setFormData({...formData, allowances: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="e.g., 5000"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Deductions (₹)</label>
                  <input
                    type="number"
                    value={formData.deductions}
                    onChange={(e) => setFormData({...formData, deductions: e.target.value})}
                    className="block w-full h-12 px-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                    placeholder="e.g., 2000"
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
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="block w-full px-4 py-3 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                  rows={3}
                  placeholder="Additional notes..."
                />
              </div>
              <div className="flex space-x-3 pt-4">
                <button
                  type="submit"
                  className="btn-glass-primary font-bold px-6 py-3"
                >
                  {editingId ? "Update" : "Create"} Salary Record
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setShowForm(false)
                    setEditingId(null)
                  }}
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
        ) : salaries.length === 0 ? (
          <div className="glass-card-premium text-center py-12 rounded-2xl">
            <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No salary records</h3>
            <p className="mt-1 text-sm font-semibold text-gray-600">
              Get started by creating a new salary record.
            </p>
          </div>
        ) : (
          <div className="glass-card-premium overflow-hidden rounded-2xl">
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-white/20">
                <thead className="bg-white/30 backdrop-blur-sm">
                  <tr>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Employee</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Base Salary</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Allowances</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Deductions</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Net Salary</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Effective Date</th>
                    <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                  </tr>
                </thead>
                <tbody className="bg-white/20 divide-y divide-white/20">
                  {salaries.map((salary) => (
                    <tr key={salary.employee_id || salary.id} className="hover:bg-white/30 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div>
                          <div className="font-bold text-gray-900">{salary.employee_name}</div>
                          <div className="text-sm text-gray-600 font-medium">{salary.employee_id}</div>
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">₹{parseFloat(salary.base_salary || 0).toLocaleString('en-IN')}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">₹{parseFloat(salary.allowances || 0).toLocaleString('en-IN')}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">₹{parseFloat(salary.deductions || 0).toLocaleString('en-IN')}</td>
                      <td className="px-6 py-4 whitespace-nowrap font-bold text-gray-900">
                        ₹{calculateNet(salary.base_salary, salary.allowances, salary.deductions).toLocaleString('en-IN')}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-gray-900 font-semibold">
                        {salary.effective_date && format(new Date(salary.effective_date), "MMM dd, yyyy")}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <button
                          onClick={() => handleEdit(salary)}
                          className="p-2 rounded-xl bg-white/50 hover:bg-white/70 border-2 border-gray-800 transition-all"
                          title="Edit Salary"
                        >
                          <Edit className="h-4 w-4 text-gray-900" />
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
