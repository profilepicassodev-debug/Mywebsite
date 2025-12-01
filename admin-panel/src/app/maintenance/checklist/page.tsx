"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { maintenanceApi } from "@/lib/services/api.service"
import { ClipboardCheck, Plus, CheckCircle } from "lucide-react"
import { format } from 'date-fns'

export default function MaintenanceChecklistPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [checklists, setChecklists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    checklist_date: new Date().toISOString().split('T')[0],
    items: [""],
    completed_by: "",
    notes: ""
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "maintenance") {
      router.push("/login")
      return
    }
    fetchChecklists()
  }, [session, status, router])

  const fetchChecklists = async () => {
    try {
      setLoading(true)
      const response = await maintenanceApi.getChecklist()
      const checklistsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setChecklists(checklistsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch checklist")
      setChecklists([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await maintenanceApi.createChecklist(formData)
      setShowForm(false)
      setFormData({ checklist_date: new Date().toISOString().split('T')[0], items: [""], completed_by: "", notes: "" })
      fetchChecklists()
      toast.success("Checklist created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create checklist")
    }
  }

  const addItem = () => {
    setFormData({...formData, items: [...formData.items, ""]})
  }

  const updateItem = (index: number, value: string) => {
    const newItems = [...formData.items]
    newItems[index] = value
    setFormData({...formData, items: newItems})
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">Maintenance Checklist</h1>
            <p className="text-base text-white/70 mt-2">
              Daily maintenance tasks and checks
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
          >
            <Plus className="h-4 w-4" />
            <span>Create Checklist</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold text-white mb-4">Create Maintenance Checklist</h2>
            <form onSubmit={handleSubmit} className="space-y-4 relative">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Checklist Date</label>
                  <input
                    type="date"
                    required
                    value={formData.checklist_date}
                    onChange={(e) => setFormData({...formData, checklist_date: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Completed By</label>
                  <input
                    type="text"
                    required
                    value={formData.completed_by}
                    onChange={(e) => setFormData({...formData, completed_by: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Checklist Items</label>
                {formData.items.map((item, index) => (
                  <div key={index} className="flex space-x-2 mb-2">
                    <input
                      type="text"
                      value={item}
                      onChange={(e) => updateItem(index, e.target.value)}
                      placeholder={`Task ${index + 1}`}
                      className="flex-1 px-4 py-2 border rounded-lg dark:bg-gray-700"
                    />
                  </div>
                ))}
                <button
                  type="button"
                  onClick={addItem}
                  className="mt-2 px-4 py-2 bg-gray-200 dark:bg-gray-600 rounded-lg text-sm"
                >
                  + Add Item
                </button>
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
                  Create Checklist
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
            {checklists.map((checklist) => (
              <div key={checklist.id} className="glass-card-modern rounded-2xl p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-semibold">
                      {checklist.checklist_date && format(new Date(checklist.checklist_date), "MMM dd, yyyy")}
                    </h3>
                    <p className="text-sm text-gray-500">Completed by: {checklist.completed_by}</p>
                  </div>
                  <CheckCircle className="h-6 w-6 text-green-600" />
                </div>
                <div className="space-y-2">
                  {checklist.items && checklist.items.map((item: string, index: number) => (
                    <div key={index} className="flex items-center space-x-2">
                      <CheckCircle className="h-4 w-4 text-green-600" />
                      <span>{item}</span>
                    </div>
                  ))}
                </div>
                {checklist.notes && (
                  <div className="mt-4 p-3 bg-gray-50 dark:bg-gray-700 rounded">
                    <p className="text-sm">{checklist.notes}</p>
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


