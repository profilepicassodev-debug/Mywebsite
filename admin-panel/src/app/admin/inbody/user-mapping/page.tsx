"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { inbodyApi, membersApi } from "@/lib/services/api.service"
import { UserPlus, User, Phone, Search, RefreshCw, Download } from "lucide-react"

export default function InBodyUserMappingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [mappings, setMappings] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [devices, setDevices] = useState<any[]>([])
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    inbody_user_id: "",
    inbody_user_token: "",
    device_id: ""
  })
  const [searchTerm, setSearchTerm] = useState("")
  const [loading, setLoading] = useState(true)
  const [syncing, setSyncing] = useState(false)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      const [mappingsResponse, membersResponse, devicesResponse] = await Promise.all([
        inbodyApi.getUserMappings(),
        membersApi.getAll({ limit: 5000, page: 1 }), // Fetch all members (current: ~1834)
        inbodyApi.getDevices()
      ])
      setMappings(Array.isArray(mappingsResponse?.data) ? mappingsResponse.data : (Array.isArray(mappingsResponse) ? mappingsResponse : []))
      
      // Handle members response - both paginated and array formats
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
      setDevices(Array.isArray(devicesResponse?.data) ? devicesResponse.data : (Array.isArray(devicesResponse) ? devicesResponse : []))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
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
      setFormData({ member_id: "", inbody_user_id: "", inbody_user_token: "", device_id: "" })
      fetchData()
    } catch (error: any) {
      toast.error(error?.response?.data?.message || "Failed to create mapping")
    }
  }

  const handleSyncUsers = async (deviceId: string) => {
    if (!deviceId) {
      toast.error("Please select a device first")
      return
    }
    
    try {
      setSyncing(true)
      const response = await inbodyApi.syncDeviceUsers(deviceId)
      
      // Check if sync failed due to missing credentials (optional feature)
      if (response?.data?.credentials_required) {
        toast.info(
          `Sync not available for "${devices.find((d: any) => d.id === deviceId)?.device_name || 'device'}". ` +
          `Missing: ${response.data.missing_fields?.join(', ') || 'API credentials'}. ` +
          `Manual mapping is still available. ` +
          `To enable sync, configure LookinBody API credentials (Account Name and API Key from lookinbody.com).`,
          { duration: 10000 }
        )
        return
      }
      
      if (response?.data?.success !== false) {
        toast.success(`Synced successfully! Created ${response?.data?.mappings_created || 0} mappings, skipped ${response?.data?.mappings_skipped || 0}`)
        fetchData()
      } else {
        toast.info(response?.data?.message || "Sync completed with no new mappings", { duration: 5000 })
      }
    } catch (error: any) {
      console.error("Error syncing users:", error)
      if (error?.response?.status === 400) {
        const errorDetail = error?.response?.data?.detail || "Device API credentials not configured"
        toast.info(
          `Sync not available. ${errorDetail} Manual mapping is still available.`,
          { duration: 8000 }
        )
      } else {
        toast.error(error?.response?.data?.detail || "Failed to sync users from InBody device")
      }
    } finally {
      setSyncing(false)
    }
  }

  const filteredMappings = mappings.filter((m: any) => {
    const member = members.find((mem: any) => (mem.id || mem._id) === m.member_id)
    const memberName = member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : ""
    return memberName.toLowerCase().includes(searchTerm.toLowerCase()) ||
           m.inbody_user_id.toLowerCase().includes(searchTerm.toLowerCase()) ||
           (m.inbody_user_token && m.inbody_user_token.includes(searchTerm))
  })

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">InBody User Mapping</h1>
          <p className="text-base text-gray-600 font-semibold">Map InBody UserID/UserToken to members</p>
        </div>
        <div className="flex items-center gap-3">
          {devices.length > 0 && (
            <select
              id="sync-device-select"
              className="glass-input px-4 py-2 rounded-xl font-medium text-sm"
              onChange={(e) => {
                const deviceId = e.target.value
                if (deviceId) {
                  handleSyncUsers(deviceId)
                }
              }}
              disabled={syncing}
              defaultValue=""
            >
              <option value="">Sync from InBody Device (Optional)...</option>
              {devices.map((device: any) => {
                const hasCredentials = device.api_endpoint && device.account_name && device.api_key
                return (
                  <option key={device.id} value={device.id}>
                    {device.device_name} ({device.device_serial || 'No Serial'}) {hasCredentials ? '✓ Sync Available' : '📝 Manual Only'}
                  </option>
                )
              })}
            </select>
          )}
          <button
            onClick={() => setShowForm(!showForm)}
            className="px-4 py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all flex items-center gap-2"
          >
            <UserPlus className="h-4 w-4" />
            Create Mapping
          </button>
        </div>
      </div>

      {/* Create Mapping Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Create New Mapping</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName} ({member.phone || member.phone_number})
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">InBody UserID *</label>
                <input
                  type="text"
                  required
                  value={formData.inbody_user_id}
                  onChange={(e) => setFormData({...formData, inbody_user_id: e.target.value})}
                  placeholder="Enter InBody UserID"
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">InBody UserToken (Phone)</label>
                <input
                  type="text"
                  value={formData.inbody_user_token}
                  onChange={(e) => setFormData({...formData, inbody_user_token: e.target.value})}
                  placeholder="Enter phone number (for global search)"
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Device (Optional)</label>
                <select
                  value={formData.device_id}
                  onChange={(e) => setFormData({...formData, device_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select device (optional)</option>
                  {devices.map((device: any) => (
                    <option key={device.id} value={device.id}>
                      {device.device_name} ({device.device_serial})
                    </option>
                  ))}
                </select>
              </div>
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Mapping
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setFormData({ member_id: "", inbody_user_id: "", inbody_user_token: "", device_id: "" })
                }}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Search */}
      <div className="glass-card-premium p-4 mb-6">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search by member name, UserID, or phone..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-10 pr-4 py-2 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
          />
        </div>
      </div>

      {/* Mappings List */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Existing Mappings</h2>
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-[#87CEEB]"></div>
            <p className="mt-4 text-gray-600 font-semibold">Loading mappings...</p>
          </div>
        ) : filteredMappings.length === 0 ? (
          <div className="text-center py-12">
            <User className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 font-semibold">No mappings found</p>
          </div>
        ) : (
          <div className="space-y-3">
            {filteredMappings.map((mapping: any) => {
              const member = members.find((m: any) => (m.id || m._id) === mapping.member_id)
              return (
                <div key={mapping.id} className="glass-card-subtle p-4">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-4 flex-1">
                      <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
                        <User className="h-6 w-6 text-white" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-black text-gray-900 truncate">
                          {member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown Member'}
                        </h3>
                        <div className="flex items-center gap-4 mt-1 text-sm text-gray-600 font-semibold">
                          <span>UserID: {mapping.inbody_user_id}</span>
                          {mapping.inbody_user_token && <span>Token: {mapping.inbody_user_token}</span>}
                          {mapping.inbody_devices && <span>Device: {mapping.inbody_devices.device_name}</span>}
                        </div>
                      </div>
                    </div>
                    <div className="flex items-center gap-2">
                      <span className={`px-3 py-1 rounded-lg text-xs font-bold ${
                        mapping.is_active ? 'bg-green-100 text-green-700' : 'bg-gray-100 text-gray-700'
                      }`}>
                        {mapping.is_active ? 'Active' : 'Inactive'}
                      </span>
                    </div>
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}
