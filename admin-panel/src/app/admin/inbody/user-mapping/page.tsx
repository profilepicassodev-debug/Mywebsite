"use client"

import { useEffect, useState } from "react"
import { useRouter, useSearchParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { inbodyApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Users, Plus, Search, User, Activity, X, CheckCircle } from "lucide-react"
import { format } from 'date-fns'

export default function InBodyUserMappingPage() {
  const router = useRouter()
  const searchParams = useSearchParams()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [mappings, setMappings] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [devices, setDevices] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [searchTerm, setSearchTerm] = useState("")
  const [deviceFilter, setDeviceFilter] = useState<string>(searchParams?.get('device_id') || "all")
  const [formData, setFormData] = useState({
    member_id: "",
    device_id: searchParams?.get('device_id') || "",
    inbody_user_id: "",
    inbody_user_token: "",
    is_active: true
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, deviceFilter])

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      
      // Fetch mappings
      const mappingsParams: any = {}
      if (deviceFilter !== "all") {
        mappingsParams.device_id = deviceFilter
      }
      const mappingsResponse = await inbodyApi.getUserMappings(mappingsParams)
      let mappingsData: any[] = []
      if (mappingsResponse?.data) {
        if (Array.isArray(mappingsResponse.data)) {
          mappingsData = mappingsResponse.data
        } else if (mappingsResponse.data?.data && Array.isArray(mappingsResponse.data.data)) {
          mappingsData = mappingsResponse.data.data
        }
      } else if (Array.isArray(mappingsResponse)) {
        mappingsData = mappingsResponse
      }
      
      // Filter by location if needed
      if (userLocationId) {
        mappingsData = mappingsData.filter((m: any) => 
          m.members?.location_id === userLocationId || m.inbody_devices?.location_id === userLocationId
        )
      }
      
      setMappings(mappingsData)
      
      // Fetch members
      const membersResponse = await membersApi.getAll({ 
        ...(userLocationId ? { location_id: userLocationId } : {}), 
        limit: 5000, 
        page: 1 
      })
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      setMembers(membersData)
      
      // Fetch devices
      const devicesResponse = await inbodyApi.getDevices(userLocationId ? { location_id: userLocationId } : {})
      let devicesData: any[] = []
      if (devicesResponse?.data) {
        if (Array.isArray(devicesResponse.data)) {
          devicesData = devicesResponse.data
        } else if (devicesResponse.data?.data && Array.isArray(devicesResponse.data.data)) {
          devicesData = devicesResponse.data.data
        }
      } else if (Array.isArray(devicesResponse)) {
        devicesData = devicesResponse
      }
      setDevices(devicesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setMappings([])
      setMembers([])
      setDevices([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await inbodyApi.createUserMapping(formData)
      toast.success("User mapping created successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        device_id: deviceFilter !== "all" ? deviceFilter : "",
        inbody_user_id: "",
        inbody_user_token: "",
        is_active: true
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create mapping")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() : 'Unknown'
  }

  const getDeviceName = (deviceId: string) => {
    const device = devices.find(d => d.id === deviceId)
    return device ? (device.device_name || device.device_model || 'Unknown') : 'Unknown'
  }

  const filteredMappings = mappings.filter(mapping => {
    const memberName = getMemberName(mapping.member_id).toLowerCase()
    const deviceName = getDeviceName(mapping.device_id).toLowerCase()
    return memberName.includes(searchTerm.toLowerCase()) || 
           deviceName.includes(searchTerm.toLowerCase()) ||
           mapping.inbody_user_id?.toLowerCase().includes(searchTerm.toLowerCase()) ||
           mapping.inbody_user_token?.toLowerCase().includes(searchTerm.toLowerCase())
  })

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">
              InBody User Mappings
            </h1>
            {userLocationName && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Link members to InBody UserID/UserToken for automatic measurement matching
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
          Add Mapping
        </button>
      </div>

      {/* Form Modal */}
      {showForm && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
          <div className="flex items-center justify-between mb-3 sm:mb-4">
            <h2 className="text-lg sm:text-xl font-black text-gray-900">Add User Mapping</h2>
            <button
              onClick={() => setShowForm(false)}
              className="p-2 hover:bg-gray-100 rounded-lg transition-colors"
            >
              <X className="h-5 w-5 text-gray-600" />
            </button>
          </div>
          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label htmlFor="member_id" className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  id="member_id"
                  name="member_id"
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label htmlFor="device_id_mapping" className="block text-sm font-bold text-gray-900 mb-2">Device *</label>
                <select
                  id="device_id_mapping"
                  name="device_id_mapping"
                  required
                  value={formData.device_id}
                  onChange={(e) => setFormData({...formData, device_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select device</option>
                  {devices.map((device: any) => (
                    <option key={device.id} value={device.id}>
                      {device.device_name || device.device_model}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label htmlFor="inbody_user_id" className="block text-sm font-bold text-gray-900 mb-2">InBody UserID</label>
                <input
                  id="inbody_user_id"
                  name="inbody_user_id"
                  type="text"
                  value={formData.inbody_user_id}
                  onChange={(e) => setFormData({...formData, inbody_user_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., 1234"
                />
                <p className="text-xs text-gray-500 mt-1">Local parameter for specific location</p>
              </div>
              <div>
                <label htmlFor="inbody_user_token" className="block text-sm font-bold text-gray-900 mb-2">InBody UserToken (Phone)</label>
                <input
                  id="inbody_user_token"
                  name="inbody_user_token"
                  type="text"
                  value={formData.inbody_user_token}
                  onChange={(e) => setFormData({...formData, inbody_user_token: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., 01012344733"
                />
                <p className="text-xs text-gray-500 mt-1">Global parameter for all locations</p>
              </div>
            </div>
            <div className="flex items-center gap-3 pt-2">
              <input
                id="is_active_mapping"
                name="is_active_mapping"
                type="checkbox"
                checked={formData.is_active}
                onChange={(e) => setFormData({...formData, is_active: e.target.checked})}
                className="w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
              />
              <label htmlFor="is_active_mapping" className="text-sm font-semibold text-gray-900">Active</label>
            </div>
            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-3 sm:pt-4">
              <button type="submit" className="btn-glass-primary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base">
                Create Mapping
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Filters */}
      <div className="glass-card-premium p-4">
        <div className="flex flex-col sm:flex-row gap-4">
          <div className="relative flex-1">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
            <input
              type="text"
              placeholder="Search mappings..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900"
            />
          </div>
          <select
            value={deviceFilter}
            onChange={(e) => setDeviceFilter(e.target.value)}
            className="glass-select px-4 py-2.5 rounded-xl font-medium min-w-[200px]"
          >
            <option value="all">All Devices</option>
            {devices.map((device: any) => (
              <option key={device.id} value={device.id}>
                {device.device_name || device.device_model}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Mappings List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : filteredMappings.length === 0 ? (
            <div className="text-center py-12">
              <Users className="h-12 w-12 text-gray-400 mx-auto mb-4" />
              <h3 className="text-lg font-black text-gray-900 mb-2">No mappings found</h3>
              <p className="text-sm text-gray-600 font-semibold">
                {searchTerm || deviceFilter !== "all" ? "Try adjusting your filters" : "Create mappings to link members with InBody devices"}
              </p>
            </div>
          ) : (
            <div className="space-y-3">
              {filteredMappings.map((mapping: any) => (
                <div key={mapping.id} className="glass-card-subtle p-4 hover:shadow-lg transition-shadow border border-gray-200/50">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-4 flex-1 min-w-0">
                      <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-purple-400 to-purple-600 flex items-center justify-center shadow-lg flex-shrink-0">
                        <User className="h-6 w-6 text-white" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-black text-gray-900 truncate">{getMemberName(mapping.member_id)}</h3>
                        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 mt-1 text-xs text-gray-600 font-semibold">
                          <span>Device: {getDeviceName(mapping.device_id)}</span>
                          {mapping.inbody_user_id && <span>UserID: {mapping.inbody_user_id}</span>}
                          {mapping.inbody_user_token && <span>Token: {mapping.inbody_user_token}</span>}
                        </div>
                        {mapping.created_at && (
                          <p className="text-xs text-gray-500 mt-1">
                            Created {format(new Date(mapping.created_at), "MMM dd, yyyy")}
                          </p>
                        )}
                      </div>
                      <div className="flex items-center gap-2 flex-shrink-0">
                        {mapping.is_active ? (
                          <span className="inline-flex items-center gap-1 px-2 py-1 bg-green-100 text-green-800 rounded-full text-xs font-bold">
                            <CheckCircle className="h-3 w-3" />
                            Active
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1 px-2 py-1 bg-gray-100 text-gray-800 rounded-full text-xs font-bold">
                            Inactive
                          </span>
                        )}
                      </div>
                    </div>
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
