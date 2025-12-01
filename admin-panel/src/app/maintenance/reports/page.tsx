"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { maintenanceApi } from "@/lib/services/api.service"
import { FileText, Calendar, Download } from "lucide-react"
import { format } from 'date-fns'

export default function MaintenanceReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    report_date: new Date().toISOString().split('T')[0],
    report_type: "",
    description: "",
    status: "",
    assigned_to: "",
    notes: ""
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "maintenance") {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const response = await maintenanceApi.getReports()
      const reportsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setReports(reportsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
      setReports([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await maintenanceApi.createReport(formData)
      setShowForm(false)
      setFormData({ report_date: new Date().toISOString().split('T')[0], report_type: "", description: "", status: "", assigned_to: "", notes: "" })
      fetchReports()
      toast.success("Report created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create report")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">Maintenance Reports</h1>
            <p className="text-base text-white/70 mt-2">
              Create and track maintenance reports
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
          >
            <FileText className="h-4 w-4" />
            <span>Create Report</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold text-white mb-4">Create Maintenance Report</h2>
            <form onSubmit={handleSubmit} className="space-y-4 relative">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Report Date</label>
                  <input
                    type="date"
                    required
                    value={formData.report_date}
                    onChange={(e) => setFormData({...formData, report_date: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Report Type</label>
                  <select
                    value={formData.report_type}
                    onChange={(e) => setFormData({...formData, report_type: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  >
                    <option value="">Select Type</option>
                    <option value="equipment">Equipment</option>
                    <option value="facility">Facility</option>
                    <option value="safety">Safety</option>
                    <option value="other">Other</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Status</label>
                  <select
                    value={formData.status}
                    onChange={(e) => setFormData({...formData, status: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  >
                    <option value="">Select Status</option>
                    <option value="pending">Pending</option>
                    <option value="in_progress">In Progress</option>
                    <option value="completed">Completed</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Assigned To</label>
                  <input
                    type="text"
                    value={formData.assigned_to}
                    onChange={(e) => setFormData({...formData, assigned_to: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Description</label>
                <textarea
                  required
                  value={formData.description}
                  onChange={(e) => setFormData({...formData, description: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={4}
                />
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
                  Create Report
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
        ) : (
          <div className="space-y-4 relative">
            {reports.map((report) => (
              <div key={report.id} className="glass-card-modern rounded-2xl p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-semibold">{report.report_type || "Maintenance Report"}</h3>
                    <p className="text-sm text-gray-500">
                      {report.report_date && format(new Date(report.report_date), "MMM dd, yyyy")}
                    </p>
                  </div>
                  <span className={`px-2 py-1 rounded text-xs ${
                    report.status === "completed" ? "bg-green-100 text-green-800" :
                    report.status === "in_progress" ? "bg-brand-light-blue/20 text-brand-light-blue" :
                    "bg-yellow-100 text-yellow-800"
                  }`}>
                    {report.status || "Pending"}
                  </span>
                </div>
                <p className="text-gray-600 mb-2">{report.description}</p>
                {report.assigned_to && (
                  <p className="text-sm text-gray-500">Assigned to: {report.assigned_to}</p>
                )}
                {report.notes && (
                  <div className="mt-2 p-3 bg-gray-50 dark:bg-gray-700 rounded">
                    <p className="text-sm">{report.notes}</p>
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}


