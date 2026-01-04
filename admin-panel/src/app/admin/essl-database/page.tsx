"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { esslApi, membersApi } from "@/lib/services/api.service"
import { Database, Search, Calendar, User, Download, RefreshCw, Filter, X, CheckCircle, AlertCircle } from "lucide-react"
import { format } from 'date-fns'

const DEFAULT_DB_PATH = "C:\\Program Files (x86)\\essl\\eTimeTrackLite\\eTimeTrackLite1.mdb"

export default function ESSLDatabasePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [dbPath, setDbPath] = useState(DEFAULT_DB_PATH)
  const [connectionStatus, setConnectionStatus] = useState<any>(null)
  const [attendanceRecords, setAttendanceRecords] = useState<any[]>([])
  const [dbUsers, setDbUsers] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(false)
  const [syncing, setSyncing] = useState(false)
  
  // Filters
  const [startDate, setStartDate] = useState<string>("")
  const [endDate, setEndDate] = useState<string>("")
  const [selectedUserId, setSelectedUserId] = useState<string>("")
  const [searchTerm, setSearchTerm] = useState("")

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    testConnection()
    fetchMembers()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const testConnection = async () => {
    try {
      setLoading(true)
      const response = await esslApi.testDatabaseConnection(dbPath)
      const result = response?.data || response
      setConnectionStatus(result)
      if (result.connected) {
        toast.success("Database connection successful!")
        fetchDatabaseUsers()
      } else {
        toast.error(result.error || "Failed to connect to database")
      }
    } catch (error: any) {
      console.error("Error testing connection:", error)
      toast.error(error?.response?.data?.detail || "Error testing connection")
      setConnectionStatus({ connected: false, error: error?.message || "Unknown error" })
    } finally {
      setLoading(false)
    }
  }

  const fetchDatabaseUsers = async () => {
    try {
      const response = await esslApi.getDatabaseUsers(dbPath)
      const result = response?.data || response
      setDbUsers(result.users || [])
    } catch (error: any) {
      console.error("Error fetching database users:", error)
      toast.error("Failed to fetch database users")
    }
  }

  const fetchMembers = async () => {
    try {
      const response = await membersApi.getAll({ limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          membersData = response.data.data
        }
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error fetching members:", error)
    }
  }

  const fetchAttendance = async () => {
    if (!connectionStatus?.connected) {
      toast.error("Please connect to database first")
      return
    }

    try {
      setLoading(true)
      const params: any = {
        db_path: dbPath,
        limit: 1000
      }

      if (startDate) params.start_date = startDate
      if (endDate) params.end_date = endDate
      if (selectedUserId) params.user_id = selectedUserId

      const response = await esslApi.getDatabaseAttendance(params)
      const result = response?.data || response
      setAttendanceRecords(result.records || [])
      toast.success(`Loaded ${result.records?.length || 0} attendance records`)
    } catch (error: any) {
      console.error("Error fetching attendance:", error)
      toast.error(error?.response?.data?.detail || "Failed to fetch attendance")
      setAttendanceRecords([])
    } finally {
      setLoading(false)
    }
  }

  const syncAttendance = async () => {
    if (!connectionStatus?.connected) {
      toast.error("Please connect to database first")
      return
    }

    try {
      setSyncing(true)
      const syncData: any = {
        db_path: dbPath,
        device_serial: "ESSL-DB-SYNC",
        auto_map: true // Automatically map users
      }

      if (startDate) syncData.start_date = startDate
      if (endDate) syncData.end_date = endDate

      const response = await esslApi.syncDatabaseAttendance(syncData)
      const result = response?.data || response
      
      if (result.success) {
        let message = `Synced ${result.records_processed} records to Supabase`
        if (result.mapping_result) {
          const mapping = result.mapping_result
          message += `. Mappings: ${mapping.mappings_created} created, ${mapping.mappings_failed} failed, ${mapping.mappings_skipped} skipped`
        }
        toast.success(message)
      } else {
        toast.error(result.message || "Sync failed")
      }
    } catch (error: any) {
      console.error("Error syncing attendance:", error)
      toast.error(error?.response?.data?.detail || "Failed to sync attendance")
    } finally {
      setSyncing(false)
    }
  }

  const autoMapUsers = async () => {
    if (!connectionStatus?.connected) {
      toast.error("Please connect to database first")
      return
    }

    try {
      setSyncing(true)
      const response = await esslApi.autoMapESSLUsers(dbPath, "ESSL-DB-SYNC")
      const result = response?.data || response
      
      if (result.success) {
        toast.success(`Mapped ${result.mappings_created} users. Failed: ${result.mappings_failed}, Skipped: ${result.mappings_skipped}`)
      } else {
        toast.error(result.message || "Mapping failed")
      }
    } catch (error: any) {
      console.error("Error mapping users:", error)
      toast.error(error?.response?.data?.detail || "Failed to map users")
    } finally {
      setSyncing(false)
    }
  }

  const clearFilters = () => {
    setStartDate("")
    setEndDate("")
    setSelectedUserId("")
    setSearchTerm("")
  }

  // Filter records by search term
  const filteredRecords = attendanceRecords.filter((record: any) => {
    if (!searchTerm) return true
    
    const searchLower = searchTerm.toLowerCase()
    const recordStr = JSON.stringify(record).toLowerCase()
    return recordStr.includes(searchLower)
  })

  // Get date and user ID from record (try various column names)
  const getRecordDate = (record: any): string => {
    for (const key in record) {
      if (key.toUpperCase().includes('DATE') || key.toUpperCase().includes('TIME')) {
        const value = record[key]
        if (value) {
          try {
            return format(new Date(value), "yyyy-MM-dd HH:mm:ss")
          } catch {
            return String(value)
          }
        }
      }
    }
    return "N/A"
  }

  const getRecordUserId = (record: any): string => {
    for (const key in record) {
      if (key.toUpperCase().includes('USERID') || key.toUpperCase().includes('USER') && key.toUpperCase().includes('ID')) {
        return String(record[key] || "N/A")
      }
    }
    return "N/A"
  }

  const hasActiveFilters = startDate || endDate || selectedUserId || searchTerm

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">eSSL Database Attendance</h1>
          <p className="text-base text-gray-600 font-semibold">View and sync attendance data from eSSL MS Access database</p>
        </div>
      </div>

      {/* Connection Status */}
      <div className="glass-card-premium p-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-black text-gray-900 flex items-center gap-2">
            <Database className="h-5 w-5" />
            Database Connection
          </h2>
          <button
            onClick={testConnection}
            disabled={loading}
            className="px-4 py-2 bg-[#87CEEB] hover:bg-[#5FB8E8] text-white rounded-xl font-bold text-sm transition-colors disabled:opacity-50 flex items-center gap-2"
          >
            <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
            Test Connection
          </button>
        </div>

        <div className="space-y-3">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Database Path</label>
            <input
              type="text"
              value={dbPath}
              onChange={(e) => setDbPath(e.target.value)}
              className="w-full px-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              placeholder={DEFAULT_DB_PATH}
            />
          </div>

          {connectionStatus && (
            <div className={`p-4 rounded-xl flex items-center gap-3 ${
              connectionStatus.connected 
                ? 'bg-green-50 border-2 border-green-200' 
                : 'bg-red-50 border-2 border-red-200'
            }`}>
              {connectionStatus.connected ? (
                <>
                  <CheckCircle className="h-5 w-5 text-green-600" />
                  <div>
                    <p className="font-bold text-green-900">Connected</p>
                    <p className="text-sm text-green-700">{connectionStatus.message || connectionStatus.db_path}</p>
                  </div>
                </>
              ) : (
                <>
                  <AlertCircle className="h-5 w-5 text-red-600" />
                  <div className="flex-1">
                    <p className="font-bold text-red-900">Connection Failed</p>
                    <p className="text-sm text-red-700">{connectionStatus.error || "Unknown error"}</p>
                    {connectionStatus.solution && (
                      <p className="text-xs text-red-600 mt-1">{connectionStatus.solution}</p>
                    )}
                  </div>
                </>
              )}
            </div>
          )}
        </div>
      </div>

      {/* Filters */}
      <div className="glass-card-premium p-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-black text-gray-900">Filters</h2>
          {hasActiveFilters && (
            <button
              onClick={clearFilters}
              className="text-sm text-gray-600 hover:text-gray-900 font-semibold flex items-center gap-1"
            >
              <X className="h-4 w-4" />
              Clear Filters
            </button>
          )}
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Start Date</label>
            <div className="relative">
              <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="date"
                value={startDate}
                onChange={(e) => setStartDate(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">End Date</label>
            <div className="relative">
              <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="date"
                value={endDate}
                onChange={(e) => setEndDate(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">User ID</label>
            <input
              type="text"
              value={selectedUserId}
              onChange={(e) => setSelectedUserId(e.target.value)}
              placeholder="Filter by User ID"
              className="w-full px-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
            />
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Search</label>
            <div className="relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="text"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                placeholder="Search records..."
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              />
            </div>
          </div>
        </div>

        <div className="mt-4 flex flex-wrap gap-3">
          <button
            onClick={fetchAttendance}
            disabled={loading || !connectionStatus?.connected}
            className="px-6 py-2.5 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all disabled:opacity-50 flex items-center gap-2"
          >
            <Search className="h-4 w-4" />
            {loading ? "Loading..." : "Fetch Attendance"}
          </button>
          <button
            onClick={syncAttendance}
            disabled={syncing || !connectionStatus?.connected}
            className="px-6 py-2.5 bg-gradient-to-r from-green-400 to-green-600 text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all disabled:opacity-50 flex items-center gap-2"
          >
            <RefreshCw className={`h-4 w-4 ${syncing ? 'animate-spin' : ''}`} />
            {syncing ? "Syncing..." : "Sync & Auto-Map"}
          </button>
          <button
            onClick={autoMapUsers}
            disabled={syncing || !connectionStatus?.connected}
            className="px-6 py-2.5 bg-gradient-to-r from-purple-400 to-purple-600 text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all disabled:opacity-50 flex items-center gap-2"
          >
            <User className="h-4 w-4" />
            Auto-Map Users
          </button>
        </div>
      </div>

      {/* Attendance Records */}
      <div className="glass-card-premium p-6">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-xl font-black text-gray-900">
            Attendance Records ({filteredRecords.length})
          </h2>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-[#87CEEB]"></div>
            <p className="mt-4 text-gray-600 font-semibold">Loading attendance records...</p>
          </div>
        ) : filteredRecords.length === 0 ? (
          <div className="text-center py-12">
            <Database className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 font-semibold">No attendance records found</p>
            <p className="text-sm text-gray-500 mt-2">Use the filters above to fetch records from the database</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead>
                <tr className="border-b-2 border-gray-200">
                  <th className="text-left py-3 px-4 font-black text-gray-900">User ID</th>
                  <th className="text-left py-3 px-4 font-black text-gray-900">Date/Time</th>
                  <th className="text-left py-3 px-4 font-black text-gray-900">Raw Data</th>
                </tr>
              </thead>
              <tbody>
                {filteredRecords.map((record: any, index: number) => (
                  <tr key={index} className="border-b border-gray-100 hover:bg-gray-50">
                    <td className="py-3 px-4 font-semibold text-gray-900">
                      {getRecordUserId(record)}
                    </td>
                    <td className="py-3 px-4 text-gray-700">
                      {getRecordDate(record)}
                    </td>
                    <td className="py-3 px-4">
                      <details className="cursor-pointer">
                        <summary className="text-sm text-[#87CEEB] hover:underline font-semibold">
                          View Details
                        </summary>
                        <pre className="mt-2 p-3 bg-gray-50 rounded-lg text-xs overflow-x-auto max-w-2xl">
                          {JSON.stringify(record, null, 2)}
                        </pre>
                      </details>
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

