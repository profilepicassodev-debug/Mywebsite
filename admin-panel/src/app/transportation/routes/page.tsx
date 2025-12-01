"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { transportationApi, membersApi } from "@/lib/services/api.service"
import { MapPin, Plus, Route, Users, Clock } from "lucide-react"
import { format } from "date-fns"

export default function TransportationRoutesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [routes, setRoutes] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    route_name: "",
    pickup_location: "",
    dropoff_location: "",
    pickup_time: "",
    dropoff_time: "",
    vehicle_number: "",
    driver_name: "",
    driver_phone: "",
    capacity: "",
    status: "active", // active, inactive
    notes: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [routesResponse, membersResponse] = await Promise.all([
        transportationApi.getRoutes(),
        membersApi.getAll()
      ])
      const routesData = Array.isArray(routesResponse?.data) ? routesResponse.data : (Array.isArray(routesResponse) ? routesResponse : [])
      const membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      setRoutes(routesData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setRoutes([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || !['super_admin', 'admin', 'operations'].includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await transportationApi.createRoute(formData)
      toast.success("Route created successfully")
      setShowForm(false)
      setFormData({
        route_name: "",
        pickup_location: "",
        dropoff_location: "",
        pickup_time: "",
        dropoff_time: "",
        vehicle_number: "",
        driver_name: "",
        driver_phone: "",
        capacity: "",
        status: "active",
        notes: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create route")
    }
  }

  const handleAssignMember = async (routeId: string, memberId: string) => {
    try {
      await transportationApi.assignMemberToRoute(routeId, memberId)
      toast.success("Member assigned to route successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign member")
    }
  }

  const getRouteMembers = (routeId: string) => {
    return members.filter((m: any) => 
      m.transport_route_id === routeId || 
      (m.transportation && m.transportation.route_id === routeId)
    )
  }

  const activeRoutes = routes.filter((r: any) => r.status === 'active')

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Transportation Routes</h1>
          <p className="text-base text-white/70 mt-2">
            Manage transportation routes and member assignments
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Create Route
        </button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Total Routes</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <Route className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">{routes.length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Active Routes</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <MapPin className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">{activeRoutes.length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Total Members</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <Users className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">
            {routes.reduce((sum, r) => sum + getRouteMembers(r.id || r._id).length, 0)}
          </div>
        </div>
      </div>

      {/* Create Route Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Create Route</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Route Name *</label>
                <input
                  type="text"
                  required
                  value={formData.route_name}
                  onChange={(e) => setFormData({...formData, route_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Route name"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Status *</label>
                <select
                  required
                  value={formData.status}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="active">Active</option>
                  <option value="inactive">Inactive</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Pickup Location *</label>
                <input
                  type="text"
                  required
                  value={formData.pickup_location}
                  onChange={(e) => setFormData({...formData, pickup_location: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Pickup location"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Dropoff Location *</label>
                <input
                  type="text"
                  required
                  value={formData.dropoff_location}
                  onChange={(e) => setFormData({...formData, dropoff_location: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Dropoff location"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Pickup Time *</label>
                <input
                  type="time"
                  required
                  value={formData.pickup_time}
                  onChange={(e) => setFormData({...formData, pickup_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Dropoff Time *</label>
                <input
                  type="time"
                  required
                  value={formData.dropoff_time}
                  onChange={(e) => setFormData({...formData, dropoff_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Vehicle Number *</label>
                <input
                  type="text"
                  required
                  value={formData.vehicle_number}
                  onChange={(e) => setFormData({...formData, vehicle_number: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Vehicle number"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Capacity *</label>
                <input
                  type="number"
                  required
                  value={formData.capacity}
                  onChange={(e) => setFormData({...formData, capacity: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Seating capacity"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Driver Name *</label>
                <input
                  type="text"
                  required
                  value={formData.driver_name}
                  onChange={(e) => setFormData({...formData, driver_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Driver name"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Driver Phone *</label>
                <input
                  type="tel"
                  required
                  value={formData.driver_phone}
                  onChange={(e) => setFormData({...formData, driver_phone: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Driver phone"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Route notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Route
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

      {/* Routes List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : routes.length === 0 ? (
            <div className="text-center py-12">
              <Route className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No routes</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No transportation routes created yet
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {routes.map((route: any) => {
                const routeMembers = getRouteMembers(route.id || route._id)
                return (
                  <div key={route.id || route._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                            <Route size={24} className="text-[#3B82F6]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">{route.route_name}</h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {route.pickup_location} → {route.dropoff_location}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Clock size={14} />
                            {route.pickup_time} - {route.dropoff_time}
                          </span>
                          <span className="text-white/70 font-semibold">Vehicle: {route.vehicle_number}</span>
                          <span className="text-white/70 font-semibold">Driver: {route.driver_name}</span>
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Users size={14} />
                            {routeMembers.length}/{route.capacity} members
                          </span>
                          <span className={`glass-badge ${
                            route.status === 'active' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                            'bg-gray-500/20 text-gray-400 border-gray-500/30'
                          }`}>
                            {route.status}
                          </span>
                        </div>
                        {routeMembers.length > 0 && (
                          <div className="mt-3 p-3 glass-list-item rounded-xl">
                            <p className="text-xs font-semibold text-white/70 mb-2">Assigned Members:</p>
                            <div className="flex flex-wrap gap-2">
                              {routeMembers.map((member: any) => (
                                <span key={member.id || member._id} className="glass-badge text-xs">
                                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                                </span>
                              ))}
                            </div>
                          </div>
                        )}
                        {route.notes && (
                          <p className="mt-2 text-sm text-white/70 font-semibold">{route.notes}</p>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
