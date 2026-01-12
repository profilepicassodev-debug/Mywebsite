"use client"

import { useEffect, useState, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { Activity, Download, Search, Calendar, User, FileText, Filter, X } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function BCReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [measurements, setMeasurements] = useState<any[]>([])
  const [resultSheets, setResultSheets] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  
  // Search and filter states
  const [searchTerm, setSearchTerm] = useState("")
  const [selectedMember, setSelectedMember] = useState<string>("")
  const [dateFrom, setDateFrom] = useState<string>("")
  const [dateTo, setDateTo] = useState<string>("")
  const [activeTab, setActiveTab] = useState<"measurements" | "result-sheets">("measurements")

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status to avoid re-running on session object changes

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch all data in parallel
      const [resultSheetsResponse, membersResponse] = await Promise.all([
        nutritionistApi.getResultSheets().catch(() => ({ data: [] })),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      ])
      
      const measurementsResponse = { data: [] } // InBody integration removed
      
      let measurementsData = Array.isArray(measurementsResponse?.data) ? measurementsResponse.data : []
      let resultSheetsData = Array.isArray(resultSheetsResponse?.data) ? resultSheetsResponse.data : (Array.isArray(resultSheetsResponse) ? resultSheetsResponse : [])
      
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
      
      // Filter by location on client side (backend should already filter)
      if (userLocationId) {
        measurementsData = measurementsData.filter((m: any) => !m.members?.location_id || m.members?.location_id === userLocationId)
        resultSheetsData = resultSheetsData.filter((r: any) => {
          const member = membersData.find((mem: any) => (mem.id || mem._id) === r.member_id)
          return member && (!member.location_id || member.location_id === userLocationId)
        })
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setMeasurements(measurementsData)
      setResultSheets(resultSheetsData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error fetching data:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setMeasurements([])
      setResultSheets([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  // Filtered measurements
  const filteredMeasurements = useMemo(() => {
    let filtered = measurements

    // Filter by member name (search term)
    if (searchTerm) {
      filtered = filtered.filter((m: any) => {
        const memberName = `${m.members?.first_name || ""} ${m.members?.last_name || ""}`.toLowerCase()
        return memberName.includes(searchTerm.toLowerCase()) ||
               m.members?.phone?.includes(searchTerm) ||
               m.members?.email?.toLowerCase().includes(searchTerm.toLowerCase())
      })
    }

    // Filter by selected member
    if (selectedMember) {
      filtered = filtered.filter((m: any) => m.member_id === selectedMember)
    }

    // Filter by date range
    if (dateFrom) {
      filtered = filtered.filter((m: any) => {
        const measurementDate = new Date(m.measurement_date)
        return measurementDate >= new Date(dateFrom)
      })
    }
    if (dateTo) {
      filtered = filtered.filter((m: any) => {
        const measurementDate = new Date(m.measurement_date)
        const toDate = new Date(dateTo)
        toDate.setHours(23, 59, 59, 999) // Include entire day
        return measurementDate <= toDate
      })
    }

    return filtered
  }, [measurements, searchTerm, selectedMember, dateFrom, dateTo])

  // Filtered result sheets
  const filteredResultSheets = useMemo(() => {
    let filtered = resultSheets

    // Filter by member name (search term)
    if (searchTerm) {
      filtered = filtered.filter((r: any) => {
        const member = members.find((m: any) => (m.id || m._id) === r.member_id)
        const memberName = `${member?.first_name || ""} ${member?.last_name || ""}`.toLowerCase()
        return memberName.includes(searchTerm.toLowerCase()) ||
               member?.phone?.includes(searchTerm) ||
               member?.email?.toLowerCase().includes(searchTerm.toLowerCase())
      })
    }

    // Filter by selected member
    if (selectedMember) {
      filtered = filtered.filter((r: any) => r.member_id === selectedMember)
    }

    // Filter by date range
    if (dateFrom) {
      filtered = filtered.filter((r: any) => {
        const uploadDate = new Date(r.uploaded_at || r.created_at)
        return uploadDate >= new Date(dateFrom)
      })
    }
    if (dateTo) {
      filtered = filtered.filter((r: any) => {
        const uploadDate = new Date(r.uploaded_at || r.created_at)
        const toDate = new Date(dateTo)
        toDate.setHours(23, 59, 59, 999)
        return uploadDate <= toDate
      })
    }

    return filtered
  }, [resultSheets, members, searchTerm, selectedMember, dateFrom, dateTo])

  const handleDownloadReport = async (measurementId: string) => {
    try {
      const measurement = measurements.find((m: any) => m.id === measurementId)
      if (measurement?.inbody_reports && measurement.inbody_reports.length > 0) {
        const report = measurement.inbody_reports[0]
        if (report.file_url) {
          window.open(report.file_url, '_blank')
          toast.success("Opening report...")
        } else {
          toast.info("Report URL not available. Generate report first.")
        }
      } else {
        toast.info("Report not yet generated for this measurement")
      }
    } catch (error: any) {
      toast.error("Failed to download report")
    }
  }

  const handleDownloadResultSheet = (sheet: any) => {
    try {
      if (sheet.sheet_url) {
        window.open(sheet.sheet_url, '_blank')
        toast.success("Opening result sheet...")
      } else {
        toast.error("Result sheet URL not available")
      }
    } catch (error: any) {
      toast.error("Failed to download result sheet")
    }
  }

  const clearFilters = () => {
    setSearchTerm("")
    setSelectedMember("")
    setDateFrom("")
    setDateTo("")
  }

  const hasActiveFilters = searchTerm || selectedMember || dateFrom || dateTo

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">BC Reports</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">View and manage InBody measurements and result sheets</p>
        </div>
      </div>

      {/* Tabs */}
      <div className="flex gap-4 border-b-2 border-gray-200 mb-6">
        <button
          type="button"
          onClick={(e) => {
            e.preventDefault()
            e.stopPropagation()
            setActiveTab("measurements")
          }}
          className={`px-6 py-3 font-bold text-sm transition-colors cursor-pointer relative ${
            activeTab === "measurements"
              ? "text-[#87CEEB]"
              : "text-gray-600 hover:text-gray-900"
          }`}
          style={{
            borderBottom: activeTab === "measurements" ? "2px solid #87CEEB" : "2px solid transparent",
            marginBottom: activeTab === "measurements" ? "-2px" : "0"
          }}
        >
          <div className="flex items-center gap-2">
            <Activity className="h-4 w-4" />
            InBody Measurements ({filteredMeasurements.length})
          </div>
        </button>
        <button
          type="button"
          onClick={(e) => {
            e.preventDefault()
            e.stopPropagation()
            setActiveTab("result-sheets")
          }}
          className={`px-6 py-3 font-bold text-sm transition-colors cursor-pointer relative ${
            activeTab === "result-sheets"
              ? "text-[#87CEEB]"
              : "text-gray-600 hover:text-gray-900"
          }`}
          style={{
            borderBottom: activeTab === "result-sheets" ? "2px solid #87CEEB" : "2px solid transparent",
            marginBottom: activeTab === "result-sheets" ? "-2px" : "0"
          }}
        >
          <div className="flex items-center gap-2">
            <FileText className="h-4 w-4" />
            Result Sheets ({filteredResultSheets.length})
          </div>
        </button>
      </div>

      {/* Search and Filters */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-black text-gray-900">Search & Filter</h2>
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
          {/* Search by name/phone/email */}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Search Member</label>
            <div className="relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="text"
                placeholder="Name, phone, or email..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              />
            </div>
          </div>

          {/* Filter by member */}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Member</label>
            <select
              value={selectedMember}
              onChange={(e) => setSelectedMember(e.target.value)}
              className="w-full px-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
            >
              <option value="">All Members</option>
              {members.map((member: any) => (
                <option key={member.id || member._id} value={member.id || member._id}>
                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                </option>
              ))}
            </select>
          </div>

          {/* Date From */}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Date From</label>
            <div className="relative">
              <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="date"
                value={dateFrom}
                onChange={(e) => setDateFrom(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              />
            </div>
          </div>

          {/* Date To */}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Date To</label>
            <div className="relative">
              <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
              <input
                type="date"
                value={dateTo}
                onChange={(e) => setDateTo(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border-2 border-gray-200 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              />
            </div>
          </div>
        </div>
      </div>

      {/* Content */}
      {loading ? (
        <div className="text-center py-12">
          <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-[#87CEEB]"></div>
          <p className="mt-4 text-gray-600 font-semibold">Loading BC reports...</p>
        </div>
      ) : activeTab === "measurements" ? (
        /* Measurements List */
        <div className="glass-card-premium p-6">
          <h2 className="text-xl font-black text-gray-900 mb-6">InBody Measurements</h2>
          {filteredMeasurements.length === 0 ? (
            <div className="text-center py-12">
              <Activity className="h-12 w-12 text-gray-400 mx-auto mb-4" />
              <p className="text-gray-600 font-semibold">No measurements found</p>
            </div>
          ) : (
            <div className="space-y-3">
              {filteredMeasurements.map((measurement: any) => {
                const member = measurement.members
                return (
                  <div key={measurement.id} className="glass-card-subtle p-4 hover:shadow-lg transition-shadow">
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-4 flex-1">
                        <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
                          <Activity className="h-6 w-6 text-white" />
                        </div>
                        <div className="flex-1 min-w-0">
                          <h3 className="font-black text-gray-900 truncate">
                            {member?.first_name} {member?.last_name}
                          </h3>
                          <div className="flex items-center gap-4 mt-1 text-sm text-gray-600 font-semibold">
                            <span>{format(new Date(measurement.measurement_date), "MMM dd, yyyy HH:mm")}</span>
                            {measurement.weight && <span>Weight: {measurement.weight} kg</span>}
                            {measurement.bmi && <span>BMI: {measurement.bmi}</span>}
                            {measurement.body_fat_percentage && <span>Body Fat: {measurement.body_fat_percentage}%</span>}
                            {measurement.inbody_devices && (
                              <span>Device: {measurement.inbody_devices.device_name}</span>
                            )}
                          </div>
                        </div>
                      </div>
                      <div className="flex items-center gap-2">
                        <Link
                          href={`/admin/inbody/${measurement.id}`}
                          className="px-4 py-2 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl font-bold text-sm transition-colors"
                        >
                          View Details
                        </Link>
                        {measurement.inbody_reports && measurement.inbody_reports.length > 0 && (
                          <button
                            onClick={() => handleDownloadReport(measurement.id)}
                            className="px-4 py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all flex items-center gap-2"
                          >
                            <Download className="h-4 w-4" />
                            Download PDF
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      ) : (
        /* Result Sheets List */
        <div className="glass-card-premium p-6">
          <h2 className="text-xl font-black text-gray-900 mb-6">Result Sheets</h2>
          {filteredResultSheets.length === 0 ? (
            <div className="text-center py-12">
              <FileText className="h-12 w-12 text-gray-400 mx-auto mb-4" />
              <p className="text-gray-600 font-semibold">No result sheets found</p>
            </div>
          ) : (
            <div className="space-y-3">
              {filteredResultSheets.map((sheet: any) => {
                const member = members.find((m: any) => (m.id || m._id) === sheet.member_id)
                return (
                  <div key={sheet.id} className="glass-card-subtle p-4 hover:shadow-lg transition-shadow">
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-4 flex-1">
                        <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-orange-400 to-orange-600 flex items-center justify-center shadow-lg">
                          <FileText className="h-6 w-6 text-white" />
                        </div>
                        <div className="flex-1 min-w-0">
                          <h3 className="font-black text-gray-900 truncate">
                            {member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown Member'}
                          </h3>
                          <div className="flex items-center gap-4 mt-1 text-sm text-gray-600 font-semibold">
                            {sheet.uploaded_at && (
                              <span>{format(new Date(sheet.uploaded_at), "MMM dd, yyyy HH:mm")}</span>
                            )}
                            {sheet.notes && <span className="truncate">{sheet.notes}</span>}
                            {sheet.website_url && (
                              <a
                                href={sheet.website_url}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="text-[#87CEEB] hover:underline"
                              >
                                View on Website
                              </a>
                            )}
                          </div>
                        </div>
                      </div>
                      <div className="flex items-center gap-2">
                        {sheet.sheet_url && (
                          <button
                            onClick={() => handleDownloadResultSheet(sheet)}
                            className="px-4 py-2 bg-gradient-to-r from-orange-400 to-orange-600 text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all flex items-center gap-2"
                          >
                            <Download className="h-4 w-4" />
                            Download PDF
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      )}
    </div>
  )
}

