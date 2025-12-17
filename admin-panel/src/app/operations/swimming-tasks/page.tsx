"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Waves, Plus, CheckCircle, Clock, AlertCircle } from "lucide-react"
import { format } from "date-fns"

export default function SwimmingTasksPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [tasks, setTasks] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [filter, setFilter] = useState<'all' | 'pending' | 'completed'>('all')
  const [formData, setFormData] = useState({
    task_type: "cleaning", // cleaning, maintenance, inspection, chemical_balance
    description: "",
    scheduled_date: format(new Date(), 'yyyy-MM-dd'),
    scheduled_time: "",
    priority: "normal", // low, normal, high, urgent
    assigned_to: "",
    notes: ""
  })

  const fetchTasks = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await operationsApi.getSwimmingTasks({ status: filter === 'all' ? undefined : filter, ...locationParams })
      let data = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        data = data.filter((t: any) => t.location_id === userLocationId)
      }
      
      setTasks(data)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view swimming tasks.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch tasks")
      }
      setTasks([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchTasks()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, filter])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = {
        ...formData,
        status: 'pending'
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await operationsApi.createSwimmingTask(payload)
      toast.success("Swimming task created successfully")
      setShowForm(false)
      setFormData({
        task_type: "cleaning",
        description: "",
        scheduled_date: format(new Date(), 'yyyy-MM-dd'),
        scheduled_time: "",
        priority: "normal",
        assigned_to: "",
        notes: ""
      })
      fetchTasks()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create swimming tasks.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to create task")
      }
    }
  }

  const handleUpdateStatus = async (taskId: string, newStatus: string) => {
    try {
      await operationsApi.updateSwimmingTask(taskId, { status: newStatus })
      toast.success("Task status updated successfully")
      fetchTasks()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to update swimming tasks.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to update task")
      }
    }
  }

  const pendingTasks = tasks.filter((t: any) => t.status === 'pending')
  const completedTasks = tasks.filter((t: any) => t.status === 'completed')

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Swimming Tank Management</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage swimming tank tasks, maintenance, and operations
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Create Task
        </button>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'all', label: 'All Tasks', count: tasks.length },
              { id: 'pending', label: 'Pending', count: pendingTasks.length },
              { id: 'completed', label: 'Completed', count: completedTasks.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setFilter(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  filter === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 glass-badge">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>
      </div>

      {/* Create Task Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Create Swimming Task</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Task Type *</label>
                <select
                  required
                  value={formData.task_type}
                  onChange={(e) => setFormData({...formData, task_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="cleaning">Cleaning</option>
                  <option value="maintenance">Maintenance</option>
                  <option value="inspection">Inspection</option>
                  <option value="chemical_balance">Chemical Balance</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Priority *</label>
                <select
                  required
                  value={formData.priority}
                  onChange={(e) => setFormData({...formData, priority: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="low">Low</option>
                  <option value="normal">Normal</option>
                  <option value="high">High</option>
                  <option value="urgent">Urgent</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Scheduled Date *</label>
                <input
                  type="date"
                  required
                  value={formData.scheduled_date}
                  onChange={(e) => setFormData({...formData, scheduled_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Scheduled Time</label>
                <input
                  type="time"
                  value={formData.scheduled_time}
                  onChange={(e) => setFormData({...formData, scheduled_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Assigned To</label>
                <input
                  type="text"
                  value={formData.assigned_to}
                  onChange={(e) => setFormData({...formData, assigned_to: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Staff name"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Description *</label>
              <textarea
                required
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                rows={4}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Task description..."
              />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Additional notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Task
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

      {/* Tasks List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : tasks.length === 0 ? (
            <div className="text-center py-12">
              <Waves className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No tasks</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No swimming tasks {filter === 'all' ? 'found' : filter === 'pending' ? 'pending' : 'completed'}
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {tasks.map((task: any) => (
                <div key={task.id || task._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #06B6D430 0%, #06B6D420 100%)', border: '1px solid #06B6D430' }}>
                          <Waves size={24} className="text-[#06B6D4]" />
                        </div>
                        <div>
                          <h3 className="font-black text-lg text-gray-900">{task.description}</h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {format(new Date(task.scheduled_date || task.created_at), 'MMM dd, yyyy')}
                            {task.scheduled_time && ` • ${task.scheduled_time}`}
                            {task.assigned_to && ` • Assigned to: ${task.assigned_to}`}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                        <span className="glass-badge bg-blue-500/20 text-blue-400 border-blue-500/30">
                          {task.task_type}
                        </span>
                        <span className={`glass-badge ${
                          task.priority === 'urgent' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                          task.priority === 'high' ? 'bg-orange-500/20 text-orange-400 border-orange-500/30' :
                          task.priority === 'low' ? 'bg-gray-500/20 text-gray-400 border-gray-500/30' :
                          'bg-yellow-500/20 text-yellow-400 border-yellow-500/30'
                        }`}>
                          {task.priority}
                        </span>
                        <span className={`glass-badge ${
                          task.status === 'completed' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                          'bg-yellow-500/20 text-yellow-400 border-yellow-500/30'
                        }`}>
                          {task.status}
                        </span>
                      </div>
                      {task.notes && (
                        <p className="mt-2 text-sm text-gray-600 font-semibold">{task.notes}</p>
                      )}
                    </div>
                    {task.status === 'pending' && (
                      <div className="ml-4 flex-shrink-0">
                        <button
                          onClick={() => handleUpdateStatus(task.id || task._id, 'completed')}
                          className="btn-glass-success text-xs font-bold px-4 py-2"
                        >
                          <CheckCircle size={14} className="mr-1" />
                          Mark Complete
                        </button>
                      </div>
                    )}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

