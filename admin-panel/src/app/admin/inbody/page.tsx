"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { inbodyApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Activity, Plus, Settings, Users, Search, Edit, Trash2, CheckCircle, XCircle, Info, RefreshCw, FileText, Eye } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function InBodyDevicesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [devices, setDevices] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingDevice, setEditingDevice] = useState<any>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [syncing, setSyncing] = useState<string | null>(null) // device_id being synced
  const [syncResult, setSyncResult] = useState<any>(null)
  const [deviceMeasurementsCount, setDeviceMeasurementsCount] = useState<Record<string, number>>({})
  const [formData, setFormData] = useState({
    device_name: "",
    device_model: "",
    device_serial: "",
    location_id: session?.user?.location_id || "",
    api_endpoint: "",
    account_name: "",
    api_key: "",
    webhook_secret: "",
    is_active: true
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchDevices()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchDevices = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const response = await inbodyApi.getDevices(userLocationId ? { location_id: userLocationId } : {})
      let devicesData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          devicesData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          devicesData = response.data.data
        }
      } else if (Array.isArray(response)) {
        devicesData = response
      }
      setDevices(devicesData)
      
      // Fetch measurement counts for each device
      const counts: Record<string, number> = {}
      for (const device of devicesData) {
        try {
          const measurementsResponse = await inbodyApi.getMeasurements({ 
            device_id: device.id, 
            limit: 1,
            page: 1 
          })
          const pagination = measurementsResponse?.pagination
          counts[device.id] = pagination?.total || 0
        } catch (e) {
          console.warn(`Failed to get count for device ${device.id}:`, e)
          counts[device.id] = 0
        }
      }
      setDeviceMeasurementsCount(counts)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch devices")
      setDevices([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (editingDevice) {
        // Update existing device
        await inbodyApi.createDevice({ ...formData, id: editingDevice.id })
        toast.success("Device updated successfully")
      } else {
        // Create new device
        await inbodyApi.createDevice(formData)
        toast.success("Device created successfully")
      }
      setShowForm(false)
      setEditingDevice(null)
      setFormData({
        device_name: "",
        device_model: "",
        device_serial: "",
        location_id: session?.user?.location_id || "",
        api_endpoint: "",
        account_name: "",
        api_key: "",
        webhook_secret: "",
        is_active: true
      })
      fetchDevices()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save device")
    }
  }

  const handleEdit = (device: any) => {
    setEditingDevice(device)
    setFormData({
      device_name: device.device_name || "",
      device_model: device.device_model || "",
      device_serial: device.device_serial || "",
      location_id: device.location_id || session?.user?.location_id || "",
      api_endpoint: device.api_endpoint || "",
      account_name: device.account_name || "",
      api_key: device.api_key || "",
      webhook_secret: device.webhook_secret || "",
      is_active: device.is_active !== false
    })
    setShowForm(true)
  }

  const handleSync = async (deviceId?: string, date?: string, historical: boolean = false) => {
    try {
      setSyncing(deviceId || (historical ? 'historical' : 'all'))
      setSyncResult(null)
      
      if (historical) {
        // Historical sync: Get all data for all user mappings + last 30 days
        toast.info("Starting historical sync... This may take several minutes.")
        const result = await inbodyApi.syncMeasurements({
          device_id: deviceId,
          sync_historical: true,
          days_back: 30
        })
        
        setSyncResult(result)
        toast.success(result?.message || `Historical sync completed: ${result?.total_synced || 0} measurements synced`)
      } else {
        // Regular sync: Last 7 days
        const today = new Date()
        const syncDate = date || today.toISOString().split('T')[0].replace(/-/g, '') // YYYYMMDD format
        
        const result = await inbodyApi.syncMeasurements({
          device_id: deviceId,
          date: syncDate,
          sync_mode: 'date',
          days_back: 7
        })
        
        setSyncResult(result)
        toast.success(result?.message || `Synced ${result?.total_synced || 0} measurements`)
      }
      
      // Refresh devices to update last_sync timestamp
      fetchDevices()
    } catch (error: any) {
      console.error("Sync error:", error)
      toast.error(error?.response?.data?.detail || error?.message || "Failed to sync measurements")
      setSyncResult({
        success: false,
        message: error?.response?.data?.detail || error?.message || "Failed to sync measurements"
      })
    } finally {
      setSyncing(null)
    }
  }

  const filteredDevices = devices.filter(device =>
    device.device_name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    device.device_model?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    device.device_serial?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">
              InBody Devices
            </h1>
            {userLocationName && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage InBody devices and API configurations
          </p>
        </div>
        <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={() => handleSync(undefined, undefined, true)}
            disabled={syncing === 'historical' || syncing === 'all'}
            className="btn-glass-premium font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto disabled:opacity-50 disabled:cursor-not-allowed bg-gradient-to-r from-purple-500 to-pink-500 hover:from-purple-600 hover:to-pink-600"
          >
            <RefreshCw size={16} className={`sm:w-4 sm:h-4 mr-2 ${syncing === 'historical' ? 'animate-spin' : ''}`} />
            {syncing === 'historical' ? 'Syncing Historical...' : 'Sync All Historical Data'}
          </button>
          <button
            onClick={() => handleSync()}
            disabled={syncing === 'all' || syncing === 'historical'}
            className="btn-glass-premium font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto disabled:opacity-50 disabled:cursor-not-allowed"
          >
            <RefreshCw size={16} className={`sm:w-4 sm:h-4 mr-2 ${syncing === 'all' ? 'animate-spin' : ''}`} />
            {syncing === 'all' ? 'Syncing...' : 'Sync Recent (7 Days)'}
          </button>
          <button
            onClick={() => {
              setShowForm(true)
              setEditingDevice(null)
              setFormData({
                device_name: "",
                device_model: "",
                device_serial: "",
                location_id: session?.user?.location_id || "",
                api_endpoint: "",
                account_name: "",
                api_key: "",
                webhook_secret: "",
                is_active: true
              })
            }}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
            Add Device
          </button>
        </div>
      </div>

      {/* Sync Result Banner */}
      {syncResult && (
        <div className={`glass-card-premium p-4 mb-4 border-2 ${
          syncResult.success ? 'bg-green-50 border-green-200' : 'bg-red-50 border-red-200'
        }`}>
          <div className="flex items-start justify-between gap-3">
            <div className="flex-1">
              <h3 className={`font-black mb-1 ${syncResult.success ? 'text-green-900' : 'text-red-900'}`}>
                {syncResult.success ? 'Sync Successful' : 'Sync Failed'}
              </h3>
              <p className={`text-sm font-semibold ${syncResult.success ? 'text-green-800' : 'text-red-800'}`}>
                {syncResult.message}
              </p>
              {syncResult.success && syncResult.devices && (
                <div className="mt-2 space-y-1">
                  {syncResult.devices.map((device: any, idx: number) => (
                    <p key={idx} className="text-xs text-green-700">
                      {device.device_name}: {device.synced} synced, {device.errors} errors
                    </p>
                  ))}
                </div>
              )}
            </div>
            <button
              onClick={() => setSyncResult(null)}
              className="text-gray-500 hover:text-gray-700"
            >
              <XCircle className="h-5 w-5" />
            </button>
          </div>
        </div>
      )}

      {/* Info Banner */}
      <div className="glass-card-premium p-4 bg-blue-50 border-2 border-blue-200">
        <div className="flex items-start gap-3">
          <Info className="h-5 w-5 text-blue-600 flex-shrink-0 mt-0.5" />
          <div className="flex-1">
            <h3 className="font-black text-blue-900 mb-1">How Device Identification Works</h3>
            <p className="text-sm text-blue-800 font-semibold mb-2">
              The system identifies devices by their <strong>Serial Number</strong> (not model number). 
              Each InBody device must be registered with its unique serial number.
            </p>
            <ul className="text-xs text-blue-700 font-medium space-y-1 list-disc list-inside">
              <li>When a test is completed, InBody sends a webhook with the device serial number</li>
              <li>The system matches the serial number to find the registered device</li>
              <li>Device model (e.g., InBody770, InBody270) is automatically updated from webhook data</li>
              <li>You can register multiple devices - each with its own serial number</li>
              <li>Make sure the serial number matches exactly what InBody sends in webhooks</li>
            </ul>
          </div>
        </div>
      </div>

      {/* Form Modal */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">
            {editingDevice ? "Edit Device" : "Add New Device"}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label htmlFor="device_name" className="block text-sm font-bold text-gray-900 mb-2">Device Name *</label>
                <input
                  id="device_name"
                  name="device_name"
                  type="text"
                  required
                  value={formData.device_name}
                  onChange={(e) => setFormData({...formData, device_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., InBody 770 - Main Gym"
                />
              </div>
              <div>
                <label htmlFor="device_model" className="block text-sm font-bold text-gray-900 mb-2">Device Model *</label>
                <input
                  id="device_model"
                  name="device_model"
                  type="text"
                  required
                  value={formData.device_model}
                  onChange={(e) => setFormData({...formData, device_model: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., InBody770, InBody270"
                />
                <p className="text-xs text-gray-500 mt-1">Will be auto-updated from webhook if different</p>
              </div>
              <div className="md:col-span-2">
                <label htmlFor="device_serial" className="block text-sm font-bold text-gray-900 mb-2">Device Serial Number *</label>
                <input
                  id="device_serial"
                  name="device_serial"
                  type="text"
                  required
                  value={formData.device_serial}
                  onChange={(e) => setFormData({...formData, device_serial: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., CC71700163"
                />
                <p className="text-xs text-gray-500 mt-1">
                  <strong>Important:</strong> This must match exactly the serial number sent by InBody webhooks. 
                  Check your InBody dashboard or device label for the correct serial number.
                </p>
              </div>
              <div>
                <label htmlFor="api_endpoint" className="block text-sm font-bold text-gray-900 mb-2">API Endpoint *</label>
                <input
                  id="api_endpoint"
                  name="api_endpoint"
                  type="text"
                  required
                  value={formData.api_endpoint}
                  onChange={(e) => setFormData({...formData, api_endpoint: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., https://apiind.lookinbody.com"
                />
              </div>
              <div>
                <label htmlFor="account_name" className="block text-sm font-bold text-gray-900 mb-2">Account Name *</label>
                <input
                  id="account_name"
                  name="account_name"
                  type="text"
                  required
                  value={formData.account_name}
                  onChange={(e) => setFormData({...formData, account_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., thexlgym2"
                />
              </div>
              <div>
                <label htmlFor="api_key" className="block text-sm font-bold text-gray-900 mb-2">API Key *</label>
                <input
                  id="api_key"
                  name="api_key"
                  type="password"
                  required
                  value={formData.api_key}
                  onChange={(e) => setFormData({...formData, api_key: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter API key"
                />
              </div>
              <div>
                <label htmlFor="webhook_secret" className="block text-sm font-bold text-gray-900 mb-2">Webhook Secret</label>
                <input
                  id="webhook_secret"
                  name="webhook_secret"
                  type="password"
                  value={formData.webhook_secret}
                  onChange={(e) => setFormData({...formData, webhook_secret: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter webhook secret"
                />
              </div>
              <div className="flex items-center gap-3">
                <input
                  id="is_active"
                  name="is_active"
                  type="checkbox"
                  checked={formData.is_active}
                  onChange={(e) => setFormData({...formData, is_active: e.target.checked})}
                  className="w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
                />
                <label htmlFor="is_active" className="text-sm font-semibold text-gray-900">Active</label>
              </div>
            </div>
            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-3 sm:pt-4">
              <button type="submit" className="btn-glass-primary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base">
                {editingDevice ? "Update Device" : "Create Device"}
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingDevice(null)
                }}
                className="btn-glass-secondary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Search */}
      <div className="glass-card-premium p-4">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search devices..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900"
          />
        </div>
      </div>

      {/* Devices List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : filteredDevices.length === 0 ? (
            <div className="text-center py-12">
              <Activity className="h-12 w-12 text-gray-400 mx-auto mb-4" />
              <h3 className="text-lg font-black text-gray-900 mb-2">No devices found</h3>
              <p className="text-sm text-gray-600 font-semibold">
                {searchTerm ? "Try a different search term" : "Add your first InBody device to get started"}
              </p>
            </div>
          ) : (
            <div className="space-y-3">
              {filteredDevices.map((device: any) => (
                <div key={device.id} className="glass-card-subtle p-4 hover:shadow-lg transition-shadow border border-gray-200/50">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-4 flex-1 min-w-0">
                      <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
                        <Activity className="h-6 w-6 text-white" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-black text-gray-900 truncate">{device.device_name || 'Unnamed Device'}</h3>
                        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 mt-1 text-xs text-gray-600 font-semibold">
                          <span>Model: <strong>{device.device_model || 'N/A'}</strong></span>
                          <span>Serial: <strong className="font-black">{device.device_serial || 'N/A'}</strong></span>
                          {device.account_name && <span>Account: {device.account_name}</span>}
                        </div>
                        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 mt-1">
                          {deviceMeasurementsCount[device.id] !== undefined && (
                            <span className="text-xs font-bold text-[#87CEEB]">
                              {deviceMeasurementsCount[device.id]} measurement{deviceMeasurementsCount[device.id] !== 1 ? 's' : ''}
                            </span>
                          )}
                          {device.last_sync && (
                            <span className="text-xs text-gray-500">
                              Last sync: {format(new Date(device.last_sync), "MMM dd, yyyy HH:mm")}
                            </span>
                          )}
                          {device.created_at && (
                            <span className="text-xs text-gray-500">
                              Added {format(new Date(device.created_at), "MMM dd, yyyy")}
                            </span>
                          )}
                        </div>
                      </div>
                      <div className="flex items-center gap-2 flex-shrink-0">
                        {device.is_active ? (
                          <span className="inline-flex items-center gap-1 px-2 py-1 bg-green-100 text-green-800 rounded-full text-xs font-bold">
                            <CheckCircle className="h-3 w-3" />
                            Active
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1 px-2 py-1 bg-gray-100 text-gray-800 rounded-full text-xs font-bold">
                            <XCircle className="h-3 w-3" />
                            Inactive
                          </span>
                        )}
                        <Link
                          href={`/nutritionist/bc-reports?device_id=${device.id}`}
                          className="p-2 bg-purple-100 hover:bg-purple-200 rounded-lg transition-colors"
                          title="View Measurements"
                        >
                          <Eye className="h-4 w-4 text-purple-700" />
                        </Link>
                        <button
                          onClick={() => handleSync(device.id)}
                          disabled={syncing === device.id}
                          className="p-2 bg-blue-100 hover:bg-blue-200 rounded-lg transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                          title="Sync measurements from InBody API"
                        >
                          <RefreshCw size={16} className={`h-4 w-4 text-blue-700 ${syncing === device.id ? 'animate-spin' : ''}`} />
                        </button>
                        <Link
                          href={`/admin/inbody/user-mapping?device_id=${device.id}`}
                          className="p-2 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors"
                          title="Manage User Mappings"
                        >
                          <Users className="h-4 w-4 text-gray-700" />
                        </Link>
                        <button
                          onClick={() => handleEdit(device)}
                          className="p-2 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors"
                          title="Edit Device"
                        >
                          <Edit className="h-4 w-4 text-gray-700" />
                        </button>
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
