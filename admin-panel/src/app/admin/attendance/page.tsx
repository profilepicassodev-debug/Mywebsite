"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { attendanceApi, membersApi } from "@/lib/services/api.service"
import { Search, Filter, User, Clock, Check, X, Calendar as CalendarIcon, Clock4, Users, CheckCircle, XCircle, MoreVertical, Loader2, Edit } from "lucide-react"

type AttendanceStatus = "present" | "absent" | "late" | "excused"

const attendanceSchema = z.object({
  id: z.string().optional(),
  memberId: z.string().min(1, "Member is required"),
  date: z.string().or(z.date()),
  checkIn: z.string().optional(),
  checkOut: z.string().optional(),
  status: z.enum(["present", "absent", "late", "excused"]).default("present"),
  notes: z.string().optional(),
  markedBy: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
  essl_transactions: z.array(z.any()).optional(),
})

type Attendance = z.infer<typeof attendanceSchema>

type Member = {
  id: string
  name: string
  email: string
  phone: string
  membershipType: string
  photoUrl?: string
}


export default function AttendancePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [attendances, setAttendances] = useState<Attendance[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isBulkMode, setIsBulkMode] = useState(false)
  const [selectedDate, setSelectedDate] = useState<string>(new Date().toISOString().split('T')[0])
  const [searchTerm, setSearchTerm] = useState("")
  const [statusFilter, setStatusFilter] = useState<string>("all")
  const [selectedMembers, setSelectedMembers] = useState<string[]>([])
  const [isMarking, setIsMarking] = useState(false)

  const {
    register,
    handleSubmit,
    reset,
    setValue,
    watch,
    formState: { errors },
  } = useForm<Attendance>({
    resolver: zodResolver(attendanceSchema),
    defaultValues: {
      date: new Date().toISOString().split('T')[0],
      status: "present",
      checkIn: new Date().toLocaleTimeString('en-US', { hour12: false, hour: '2-digit', minute: '2-digit' })
    },
  })

  // Load data from API
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'trainer']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchData()
  }, [session, status, router, selectedDate])

  const fetchData = async () => {
    setIsLoading(true)
    try {
      const [attendanceResponse, membersResponse] = await Promise.all([
        attendanceApi.getAll({ date: selectedDate }),
        membersApi.getAll({ limit: 5000, page: 1 }) // Fetch all members (current: ~1834)
      ])

      // Attendance data now includes eSSL transaction details
      const attendanceData = Array.isArray(attendanceResponse.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      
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

      // Debug logging
      console.log(`📊 [ATTENDANCE] Fetched data for ${selectedDate}:`, {
        totalMembers: membersData.length,
        attendanceRecords: attendanceData.length,
        presentCount: attendanceData.filter((a: any) => (a.status || 'present') === 'present').length,
        esslRecords: attendanceData.filter((a: any) => a.essl_transactions && a.essl_transactions.length > 0).length
      })

      setAttendances(attendanceData.map((a: any) => {
        // Extract date from check_in timestamp (format: YYYY-MM-DD)
        const checkInDate = a.check_in ? new Date(a.check_in).toISOString().split('T')[0] : a.date || selectedDate
        return {
        id: a.id || a._id,
        memberId: a.member_id || a.memberId,
          date: checkInDate, // Extract date from check_in timestamp
        checkIn: a.check_in || a.checkIn,
        checkOut: a.check_out || a.checkOut,
          status: a.status || 'present', // Default to 'present' if status not set
        notes: a.notes,
        markedBy: a.marked_by || a.markedBy || session?.user?.email,
        createdAt: a.created_at ? new Date(a.created_at) : new Date(),
        updatedAt: a.updated_at ? new Date(a.updated_at) : new Date(),
        essl_transactions: a.essl_transactions || [], // Include eSSL transaction data
        }
      }))

      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName} ${m.last_name || m.lastName}`,
        email: m.email,
        phone: m.phone || m.phone_number,
        membershipType: m.membership_type || m.membershipType || m.membership_plan?.name,
      })))
    } catch (error: any) {
      console.error('Error fetching data:', error)
      toast.error(error?.response?.data?.message || 'Failed to fetch attendance data')
      setAttendances([])
      setMembers([])
    } finally {
      setIsLoading(false)
    }
  }

  // Handle form submission
  const onSubmit = async (data: Attendance) => {
    try {
      setIsMarking(true)
      
      const response = await attendanceApi.mark({
        memberId: data.memberId,
        date: typeof data.date === 'string' ? data.date : data.date.toISOString().split('T')[0],
        checkIn: data.checkIn,
        checkOut: data.checkOut,
        status: data.status,
      })
      
      const newAttendance: Attendance = {
        ...data,
        id: response.id || response.data?.id || Date.now().toString(),
        markedBy: session?.user?.email || "admin",
        createdAt: new Date(),
        updatedAt: new Date(),
      }
      
      setAttendances([...attendances, newAttendance])
      toast.success("Attendance marked successfully")
      reset()
    } catch (error: any) {
      console.error("Error marking attendance:", error)
      toast.error(error?.response?.data?.message || "Failed to mark attendance")
    } finally {
      setIsMarking(false)
    }
  }

  // Handle bulk status update
  const handleBulkStatusUpdate = async (status: AttendanceStatus) => {
    if (selectedMembers.length === 0) {
      toast.warning("Please select at least one member")
      return
    }

    try {
      setIsMarking(true)
      
      // Bulk update attendance
      await Promise.all(
        selectedMembers.map(memberId =>
          attendanceApi.mark({
            memberId,
            date: selectedDate,
            status,
          })
        )
      )
      
      // For demo purposes, we'll just update the local state
      const updatedAttendances = [...attendances]
      
      selectedMembers.forEach(memberId => {
        const existingIndex = updatedAttendances.findIndex(
          a => a.memberId === memberId && a.date === selectedDate
        )
        
        if (existingIndex >= 0) {
          // Update existing attendance
          updatedAttendances[existingIndex] = {
            ...updatedAttendances[existingIndex],
            status,
            updatedAt: new Date(),
          }
        } else {
          // Add new attendance
          updatedAttendances.push({
            id: Date.now().toString() + memberId,
            memberId,
            date: selectedDate,
            status,
            markedBy: session?.user?.email || "admin",
            createdAt: new Date(),
            updatedAt: new Date(),
          })
        }
      })
      
      setAttendances(updatedAttendances)
      setSelectedMembers([])
      toast.success(`Marked ${selectedMembers.length} members as ${status}`)
    } catch (error) {
      console.error("Error updating attendance in bulk:", error)
      toast.error("Failed to update attendance")
    } finally {
      setIsMarking(false)
    }
  }

  // Toggle member selection for bulk actions
  const toggleMemberSelection = (memberId: string) => {
    setSelectedMembers(prev => 
      prev.includes(memberId)
        ? prev.filter(id => id !== memberId)
        : [...prev, memberId]
    )
  }

  // Toggle select all members
  const toggleSelectAll = () => {
    if (selectedMembers.length === filteredMembers.length) {
      setSelectedMembers([])
    } else {
      setSelectedMembers(filteredMembers.map((member: any) => member.id))
    }
  }

  // Get member's attendance for the selected date
  const getMemberAttendance = (memberId: string): Attendance | undefined => {
    return attendances.find(
      a => a.memberId === memberId && a.date === selectedDate
    )
  }

  // Format date
  const formatDate = (dateString: string | Date) => {
    if (!dateString) return ''
    const date = new Date(dateString)
    return date.toLocaleDateString('en-US', {
      weekday: 'short',
      month: 'short',
      day: 'numeric',
      year: 'numeric',
    })
  }

  // Format time (handles both ISO timestamps and time strings)
  const formatTime = (timeString?: string) => {
    if (!timeString) return '--:--'
    try {
      // If it's an ISO timestamp, extract time part
      let timePart = timeString
      if (timeString.includes('T')) {
        timePart = timeString.split('T')[1]?.split('.')[0] || timeString.split('T')[1] || timeString
      }
      const [hours, minutes] = timePart.split(':')
    const hour = parseInt(hours, 10)
    const ampm = hour >= 12 ? 'PM' : 'AM'
    const hour12 = hour % 12 || 12
    return `${hour12}:${minutes} ${ampm}`
    } catch {
      return '--:--'
    }
  }

  // Filter members based on search term
  const filteredMembers = members.filter((member: any) => 
    member.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.phone.includes(searchTerm)
  )

  // Filter attendances for the selected date
  const filteredAttendances = attendances.filter(
    a => a.date === selectedDate
  )

  // Get status badge
  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'present':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
            <CheckCircle className="h-3.5 w-3.5 mr-1" />
            Present
          </span>
        )
      case 'absent':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
            <XCircle className="h-3.5 w-3.5 mr-1" />
            Absent
          </span>
        )
      case 'late':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
            <Clock className="h-3.5 w-3.5 mr-1" />
            Late
          </span>
        )
      case 'excused':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue/20 text-brand-light-blue">
            <User className="h-3.5 w-3.5 mr-1" />
            Excused
          </span>
        )
      default:
        return null
    }
  }

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin', 'front_desk', 'trainer']
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
            Attendance Management
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-medium">
            Track and manage member attendance
          </p>
        </div>
        <div className="flex flex-wrap gap-2 sm:gap-3 w-full sm:w-auto">
          {isBulkMode ? (
            <div className="flex space-x-2">
              <button
                onClick={() => handleBulkStatusUpdate("present")}
                disabled={isMarking || selectedMembers.length === 0}
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-green-600 hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isMarking ? (
                  <Loader2 className="animate-spin mr-1 h-3 w-3" />
                ) : (
                  <CheckCircle className="mr-1 h-3 w-3" />
                )}
                Mark Present
              </button>
              <button
                onClick={() => handleBulkStatusUpdate("absent")}
                disabled={isMarking || selectedMembers.length === 0}
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-red-600 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isMarking ? (
                  <Loader2 className="animate-spin mr-1 h-3 w-3" />
                ) : (
                  <XCircle className="mr-1 h-3 w-3" />
                )}
                Mark Absent
              </button>
              <button
                onClick={() => handleBulkStatusUpdate("late")}
                disabled={isMarking || selectedMembers.length === 0}
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-yellow-600 hover:bg-yellow-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-yellow-500 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isMarking ? (
                  <Loader2 className="animate-spin mr-1 h-3 w-3" />
                ) : (
                  <Clock className="mr-1 h-3 w-3" />
                )}
                Mark Late
              </button>
              <button
                onClick={() => {
                  setSelectedMembers([])
                  setIsBulkMode(false)
                }}
                className="inline-flex items-center px-3 py-1.5 border border-gray-300 shadow-sm text-xs font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
              >
                <X className="mr-1 h-3 w-3" />
                Cancel
              </button>
            </div>
          ) : (
            <>
              <button
                onClick={() => setIsBulkMode(true)}
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
              >
                <Users className="mr-1 h-3 w-3" />
                Bulk Update
              </button>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                  <CalendarIcon className="h-4 w-4 text-gray-400" />
                </div>
                <input
                  type="date"
                  value={selectedDate}
                  onChange={(e) => setSelectedDate(e.target.value)}
                  className="block w-full pl-10 pr-3 py-1.5 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                />
              </div>
            </>
          )}
        </div>
      </div>

      {/* Search and filter */}
      <div className="bg-white dark:bg-gray-800 rounded-lg shadow border border-gray-200 dark:border-gray-700 p-4 mb-6">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
              <Search className="h-5 w-5 text-gray-400" />
            </div>
            <input
              type="text"
              id="member-search-attendance"
              name="member-search-attendance"
              placeholder="Search members..."
              className="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          <div>
            <label htmlFor="status-filter" className="block text-sm font-medium text-gray-700 mb-1">
              Status
            </label>
            <select
              id="status-filter"
              className="block w-full pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="all">All Statuses</option>
              <option value="present">Present</option>
              <option value="absent">Absent</option>
              <option value="late">Late</option>
              <option value="excused">Excused</option>
            </select>
          </div>
          
          <div className="flex items-end">
            <div className="bg-brand-light-blue/20 text-brand-light-blue px-4 py-2 rounded-md w-full">
              <div className="text-sm font-medium">{formatDate(selectedDate)}</div>
              <div className="text-xs">
                {filteredAttendances.filter(a => a.status === 'present').length} present • 
                {filteredAttendances.filter(a => a.status === 'absent').length} absent •
                {filteredAttendances.filter(a => a.status === 'late').length} late
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Attendance list */}
      <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 overflow-hidden sm:rounded-md">
        {isLoading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue"></div>
          </div>
        ) : filteredMembers.length === 0 ? (
          <div className="text-center py-12">
            <User className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-sm font-medium text-white">No members found</h3>
            <p className="mt-1 text-sm text-gray-500">
              {searchTerm
                ? 'Try adjusting your search or filter criteria.'
                : 'No members available.'}
            </p>
          </div>
        ) : (
          <ul className="divide-y divide-gray-200">
            {filteredMembers.map((member) => {
              const attendance = getMemberAttendance(member.id)
              const isSelected = selectedMembers.includes(member.id)
              
              return (
                <li key={member.id} className={`${isSelected ? 'bg-brand-light-blue/20' : 'bg-white'} hover:bg-gray-50`}>
                  <div className="px-4 py-4 sm:px-6">
                    <div className="flex items-center justify-between">
                      <div className="flex items-center">
                        {isBulkMode && (
                          <input
                            type="checkbox"
                            checked={isSelected}
                            onChange={() => toggleMemberSelection(member.id)}
                            className="h-4 w-4 text-brand-light-blue focus:ring-brand-light-blue border-gray-300 rounded mr-3"
                          />
                        )}
                        <div className="flex-shrink-0 h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center text-gray-600 font-medium">
                          {member.name.charAt(0)}
                        </div>
                        <div className="ml-4">
                          <div className="text-sm font-medium text-white">{member.name}</div>
                          <div className="text-sm text-gray-500">{member.email}</div>
                        </div>
                      </div>
                      <div className="flex items-center space-x-2">
                        {attendance ? (
                          <div className="flex items-center gap-2">
                            {getStatusBadge(attendance.status)}
                            {attendance.checkIn && (
                              <div className="ml-2 flex items-center text-sm text-gray-500">
                                <Clock4 className="h-4 w-4 mr-1" />
                                {formatTime(attendance.checkIn)}
                                {attendance.checkOut && ` - ${formatTime(attendance.checkOut)}`}
                              </div>
                            )}
                            {/* Show eSSL indicator if available */}
                            {attendance.essl_transactions && attendance.essl_transactions.length > 0 && (
                              <div className="flex items-center gap-1 px-2 py-1 bg-blue-50 rounded-lg border border-blue-200">
                                <svg className="h-3 w-3 text-blue-600" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" />
                                </svg>
                                <span className="text-xs font-bold text-blue-700">eSSL</span>
                              </div>
                            )}
                          </div>
                        ) : (
                          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
                            <XCircle className="h-3.5 w-3.5 mr-1" />
                            Absent
                          </span>
                        )}
                        {!isBulkMode && (
                          <button
                            type="button"
                            onClick={() => {
                              // Pre-fill form with member data
                              setValue('memberId', member.id)
                              setValue('date', selectedDate)
                              setValue('checkIn', new Date().toLocaleTimeString('en-US', { hour12: false, hour: '2-digit', minute: '2-digit' }))
                              // Open modal or show form
                              document.getElementById('attendance-form')?.scrollIntoView({ behavior: 'smooth' })
                            }}
                            className="ml-2 text-brand-light-blue hover:text-brand-light-blue"
                          >
                            <Edit className="h-5 w-5" />
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                </li>
              )
            })}
          </ul>
        )}
      </div>

      {/* Quick Attendance Form */}
      <div id="attendance-form" className="mt-8 bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 overflow-hidden sm:rounded-lg">
        <div className="px-4 py-5 sm:px-6 border-b border-gray-200">
          <h3 className="text-lg leading-6 font-medium text-white">
            {watch('memberId') ? 'Update Attendance' : 'Mark Attendance'}
          </h3>
          <p className="mt-1 max-w-2xl text-sm text-gray-500">
            {watch('memberId')
              ? `Mark attendance for ${members.find((m: any) => m.id === watch('memberId'))?.name || 'selected member'}`
              : 'Select a member from the list above or fill the form manually'}
          </p>
        </div>
        <div className="px-4 py-5 sm:p-6">
          <form onSubmit={handleSubmit(onSubmit)} className="space-y-6 relative">
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <div>
                <label htmlFor="memberId" className="block text-sm font-medium text-gray-700">
                  Member *
                </label>
                <select
                  id="memberId"
                  {...register('memberId')}
                  className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                    errors.memberId ? 'border-red-500' : 'border-gray-300'
                  } focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md`}
                  disabled={!!watch('memberId')}
                >
                  <option value="">Select a member</option>
                  {members.map((member: any) => (
                    <option key={member.id} value={member.id}>
                      {member.name} ({member.email})
                    </option>
                  ))}
                </select>
                {errors.memberId && (
                  <p className="mt-1 text-sm text-red-600">{errors.memberId.message}</p>
                )}
              </div>
              
              <div>
                <label htmlFor="date" className="block text-sm font-medium text-gray-700">
                  Date *
                </label>
                <div className="mt-1 relative rounded-md shadow-sm">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                    <CalendarIcon className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    type="date"
                    id="date"
                    {...register('date')}
                    className={`block w-full pl-10 pr-3 py-2 border ${
                      errors.date ? 'border-red-500' : 'border-gray-300'
                    } rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                  />
                </div>
                {errors.date && (
                  <p className="mt-1 text-sm text-red-600">{errors.date.message}</p>
                )}
              </div>
              
              <div>
                <label htmlFor="status" className="block text-sm font-medium text-gray-700">
                  Status *
                </label>
                <select
                  id="status"
                  {...register('status')}
                  className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                    errors.status ? 'border-red-500' : 'border-gray-300'
                  } focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md`}
                >
                  <option value="present">Present</option>
                  <option value="absent">Absent</option>
                  <option value="late">Late</option>
                  <option value="excused">Excused</option>
                </select>
                {errors.status && (
                  <p className="mt-1 text-sm text-red-600">{errors.status.message}</p>
                )}
              </div>
            </div>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label htmlFor="checkIn" className="block text-sm font-medium text-gray-700">
                  Check-in Time
                </label>
                <div className="mt-1 relative rounded-md shadow-sm">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                    <Clock className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    type="time"
                    id="checkIn"
                    {...register('checkIn')}
                    className={`block w-full pl-10 pr-3 py-2 border ${
                      errors.checkIn ? 'border-red-500' : 'border-gray-300'
                    } rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                  />
                </div>
                {errors.checkIn && (
                  <p className="mt-1 text-sm text-red-600">{errors.checkIn.message}</p>
                )}
              </div>
              
              <div>
                <label htmlFor="checkOut" className="block text-sm font-medium text-gray-700">
                  Check-out Time (Optional)
                </label>
                <div className="mt-1 relative rounded-md shadow-sm">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                    <Clock className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    type="time"
                    id="checkOut"
                    {...register('checkOut')}
                    className={`block w-full pl-10 pr-3 py-2 border ${
                      errors.checkOut ? 'border-red-500' : 'border-gray-300'
                    } rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                  />
                </div>
                {errors.checkOut && (
                  <p className="mt-1 text-sm text-red-600">{errors.checkOut.message}</p>
                )}
              </div>
            </div>
            
            <div>
              <label htmlFor="notes" className="block text-sm font-medium text-gray-700">
                Notes
              </label>
              <div className="mt-1">
                <textarea
                  id="notes"
                  rows={3}
                  {...register('notes')}
                  className="shadow-sm focus:ring-brand-light-blue focus:border-brand-light-blue block w-full sm:text-sm border border-gray-300 rounded-md"
                  placeholder="Add any notes about this attendance..."
                />
              </div>
              <p className="mt-2 text-sm text-gray-500">
                Add any additional information about this attendance record.
              </p>
            </div>
            
            <div className="flex justify-end space-x-3">
              <button
                type="button"
                onClick={() => reset()}
                className="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
              >
                Reset
              </button>
              <button
                type="submit"
                disabled={isMarking}
                className="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isMarking ? (
                  <>
                    <Loader2 className="animate-spin -ml-1 mr-2 h-4 w-4 text-white" />
                    Saving...
                  </>
                ) : (
                  'Save Attendance'
                )}
              </button>
            </div>
          </form>
        </div>
      </div>
      
      {/* Recent Attendance */}
      <div className="mt-8">
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-lg font-medium text-white">Recent Attendance</h2>
          <button
            type="button"
            className="text-sm text-brand-light-blue hover:text-brand-light-blue"
            onClick={() => {
              const today = new Date().toISOString().split('T')[0]
              setSelectedDate(today)
              document.querySelector('ul')?.scrollIntoView({ behavior: 'smooth' })
            }}
          >
            View All
          </button>
        </div>
        
        <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 overflow-hidden sm:rounded-md">
          {filteredAttendances.length === 0 ? (
            <div className="text-center py-12">
              <CalendarIcon className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-medium text-white">No attendance records</h3>
              <p className="mt-1 text-sm text-gray-500">
                No attendance has been marked for {formatDate(selectedDate)}.
              </p>
            </div>
          ) : (
            <ul className="divide-y divide-gray-200">
              {filteredAttendances.slice(0, 5).map((attendance) => {
                const member = members.find((m: any) => m.id === attendance.memberId)
                if (!member) return null
                
                return (
                  <li key={attendance.id}>
                    <div className="px-4 py-4 sm:px-6">
                      <div className="flex items-center justify-between">
                        <div className="flex items-center">
                          <div className="flex-shrink-0 h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center text-gray-600 font-medium">
                            {member.name.charAt(0)}
                          </div>
                          <div className="ml-4">
                            <div className="text-sm font-medium text-white">{member.name}</div>
                            <div className="text-sm text-gray-500">
                              {attendance.checkIn && `Checked in at ${formatTime(attendance.checkIn)}`}
                              {attendance.checkOut && ` • Out at ${formatTime(attendance.checkOut)}`}
                            </div>
                          </div>
                        </div>
                        <div className="flex items-center">
                          {getStatusBadge(attendance.status)}
                          {attendance.notes && (
                            <div className="ml-2 text-sm text-gray-500 truncate max-w-xs">
                              {attendance.notes}
                            </div>
                          )}
                        </div>
                      </div>
                    </div>
                  </li>
                )
              })}
            </ul>
          )}
        </div>
      </div>
    </div>
  )
}
