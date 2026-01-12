"use client"

import { useState, useEffect, useRef } from "react"
import { createPortal } from "react-dom"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { classesApi, staffApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Plus, Edit, Trash2, Search, Clock, Users, Calendar, Clock4, User, X, Check, XCircle, CheckCircle, Dumbbell } from "lucide-react"
import { api } from "@/lib/api"

type ClassStatus = "upcoming" | "ongoing" | "completed" | "cancelled"
type ClassType = "yoga" | "hiit" | "pilates" | "spinning" | "zumba" | "crossfit" | "boxing" | "dance" | "other"

const classSchema = z.object({
  id: z.string().optional(),
  title: z.string().min(2, "Title must be at least 2 characters"),
  description: z.string().min(10, "Description must be at least 10 characters"),
  type: z.enum(["yoga", "hiit", "pilates", "spinning", "zumba", "crossfit", "boxing", "dance", "other"]),
  trainer: z.string().min(1, "Trainer is required"),
  date: z.string().or(z.date()),
  startTime: z.string(),
  endTime: z.string(),
  capacity: z.number().min(1, "Capacity must be at least 1").max(100, "Capacity cannot exceed 100"),
  location: z.string().min(1, "Location is required"),
  status: z.enum(["upcoming", "ongoing", "completed", "cancelled"]).default("upcoming"),
  difficultyLevel: z.enum(["beginner", "intermediate", "advanced"]).default("intermediate"),
  equipmentNeeded: z.array(z.string()).default([]),
  attendees: z.array(z.string()).default([]),
  waitlist: z.array(z.string()).default([]),
  notes: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
})

type Class = z.infer<typeof classSchema>

export default function ClassesPage() {
  // Dynamic class types from database
  const [classTypes, setClassTypes] = useState<Array<{ value: string; label: string; name: string }>>([])
  const [classTypesLoading, setClassTypesLoading] = useState(true)
  const router = useRouter()
  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()
  const [classes, setClasses] = useState<Class[]>([])
  const [trainers, setTrainers] = useState<{ id: string; name: string }[]>([])
  const [members, setMembers] = useState<{ id: string; name: string; email: string }[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingClass, setEditingClass] = useState<Class | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [statusFilter, setStatusFilter] = useState<string>("all")
  const [typeFilter, setTypeFilter] = useState<string>("all")
  const [dateFilter, setDateFilter] = useState<string>("")
  const [selectedMembers, setSelectedMembers] = useState<string[]>([])
  const [newMember, setNewMember] = useState("")
  const [showMemberSelector, setShowMemberSelector] = useState(false)
  const [locations, setLocations] = useState<{ id: string; name: string }[]>([])
  const [instructors, setInstructors] = useState<{ id: string; name: string; specialization: string[] }[]>([])
  const [equipmentInput, setEquipmentInput] = useState("")
  const [mounted, setMounted] = useState(false)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  const {
    register,
    handleSubmit,
    reset,
    setValue,
    watch,
    formState: { errors },
  } = useForm<Class>({
    resolver: zodResolver(classSchema),
    defaultValues: {
      title: "",
      description: "",
      type: "yoga",
      trainer: "",
      date: new Date().toISOString().split('T')[0],
      startTime: "09:00",
      endTime: "10:00",
      capacity: 20,
      location: "Main Studio",
      status: "upcoming",
      difficultyLevel: "intermediate",
      equipmentNeeded: [],
      attendees: [],
      waitlist: [],
    },
  })

  const currentType = watch("type")
  const currentDate = watch("date")
  const currentStartTime = watch("startTime")
  const currentEndTime = watch("endTime")
  const currentCapacity = watch("capacity")
  const currentAttendees = watch("attendees") || []
  const currentWaitlist = watch("waitlist") || []

  // Set mounted state for portal
  useEffect(() => {
    setMounted(true)
  }, [])

  // Fetch class types dynamically
  useEffect(() => {
    const fetchClassTypes = async () => {
      try {
        setClassTypesLoading(true)
        const { configurationApi } = await import('@/lib/services/api.service')
        const types = await configurationApi.getClassTypes({ is_active: true })
        
        const formattedTypes = types.map((type: any) => ({
          value: type.value,
          label: type.name,
          name: type.name
        }))
        
        setClassTypes(formattedTypes)
      } catch (error) {
        console.error('Error fetching class types:', error)
        // Fallback to default types
        setClassTypes([
          { value: "yoga", label: "Yoga", name: "Yoga" },
          { value: "hiit", label: "HIIT", name: "HIIT" },
          { value: "pilates", label: "Pilates", name: "Pilates" },
          { value: "spinning", label: "Spinning", name: "Spinning" },
          { value: "zumba", label: "Zumba", name: "Zumba" },
          { value: "crossfit", label: "CrossFit", name: "CrossFit" },
          { value: "boxing", label: "Boxing", name: "Boxing" },
          { value: "dance", label: "Dance", name: "Dance" },
          { value: "other", label: "Other", name: "Other" },
        ])
      } finally {
        setClassTypesLoading(false)
      }
    }

    fetchClassTypes()
  }, [])

  // Load data from API with authentication check
  useEffect(() => {
    if (status === "loading" || hasCheckedRef.current) return
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'studio_manager', 'pt_manager', 'front_desk'] // Operations manager removed
    if (status === "unauthenticated" || !session || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    hasCheckedRef.current = true
    
    if (!hasFetchedRef.current) {
      hasFetchedRef.current = true
      fetchData()
    }
  }, [session, status, router])

  const fetchData = async () => {
    setIsLoading(true)
    try {
      // Get location_id: For location admins, use session location_id; for superadmins, use selectedLocation
      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      const locationParams = locationId ? { location_id: locationId } : {}
      
      const [classesResponse, trainersResponse, instructorsResponse, membersResponse, locationsResponse] = await Promise.all([
        classesApi.getAll().catch(err => {
          if (err?.response?.status !== 401) {
            console.error('Error fetching classes:', err)
          }
          return { data: [] }
        }),
        staffApi.getAll({ role: 'trainer', ...locationParams }).catch(() => ({ data: [] })),
        api.get('/crossfit_studio/instructors', { params: locationParams }).catch(() => ({ data: [] })),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }).catch(() => ({ data: [] })), // Fetch all members (current: ~1834)
        api.get('/locations').catch(() => ({ data: [] }))
      ])

      const classesData = Array.isArray(classesResponse.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      const trainersData = Array.isArray(trainersResponse.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])
      const instructorsData = Array.isArray(instructorsResponse.data) ? instructorsResponse.data : (Array.isArray(instructorsResponse) ? instructorsResponse : [])
      const locationsData = Array.isArray(locationsResponse.data) ? locationsResponse.data : (Array.isArray(locationsResponse) ? locationsResponse : [])
      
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

      // Fetch bookings for each class to get attendees
      const classesWithBookings = await Promise.all(classesData.map(async (c: any) => {
        let attendees: string[] = []
        try {
          const bookingsResponse = await api.get('/crossfit_studio/bookings', { params: { class_id: c.id } })
          const bookings = Array.isArray(bookingsResponse.data) ? bookingsResponse.data : []
          attendees = bookings
            .filter((b: any) => b.status === 'confirmed' || b.status === 'attended')
            .map((b: any) => b.member_id)
        } catch (err) {
          // Ignore booking fetch errors
        }

        return {
          id: c.id,
          title: c.class_name || c.title || c.name || 'Untitled Class',
          description: c.description || '',
          type: c.class_type || c.type || 'other',
          trainer: c.instructor_id || c.trainer || c.trainer_id || '',
          date: c.session_date || c.date || c.class_date || new Date().toISOString().split('T')[0],
          startTime: c.start_time || c.startTime || '09:00',
          endTime: c.end_time || c.endTime || '10:00',
          capacity: c.max_capacity || c.capacity || 20,
          location: c.location_id || c.location || '',
          status: c.status === 'scheduled' ? 'upcoming' : (c.status || 'upcoming'),
          difficultyLevel: c.difficulty_level || 'intermediate',
          equipmentNeeded: c.equipment_needed || [],
          attendees: attendees,
          waitlist: c.waitlist || [],
          notes: c.notes || '',
          createdAt: c.created_at ? new Date(c.created_at) : new Date(),
          updatedAt: c.updated_at ? new Date(c.updated_at) : new Date(),
        }
      }))

      setClasses(classesWithBookings)

      // Update trainers list - combine staff trainers and studio instructors
      const allTrainers = [
        ...trainersData.map((t: any) => ({
          id: t.id || t._id,
          name: `${t.first_name || t.firstName || t.name || ''} ${t.last_name || t.lastName || ''}`.trim() || 'Unknown Trainer',
        })),
        ...instructorsData.map((i: any) => ({
          id: i.id,
          name: i.name || 'Unknown Instructor',
        }))
      ]
      setTrainers(allTrainers)
      
      // Set instructors separately for specialization info
      setInstructors(instructorsData.map((i: any) => ({
        id: i.id,
        name: i.name || 'Unknown Instructor',
        specialization: i.specialization || [],
      })))

      // Update members list
      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName || ''} ${m.last_name || m.lastName || ''}`.trim() || 'Unknown Member',
        email: m.email || '',
      })))

      // Update locations list
      setLocations(locationsData.map((l: any) => ({
        id: l.id || l._id,
        name: l.name || l.location_name || '',
      })))
    } catch (error: any) {
      if (error?.response?.status !== 401) {
        console.error('Error fetching classes:', error)
        toast.error(error?.response?.data?.message || 'Failed to fetch classes')
      }
      setClasses([])
    } finally {
      setIsLoading(false)
    }
  }


  // Handle form submission
  const onSubmit = async (data: Class) => {
    try {
      setIsLoading(true)
      
      // Map frontend format to backend format
      const backendData: any = {
        class_name: data.title,
        class_type: data.type,
        instructor_id: data.trainer,
        session_date: typeof data.date === 'string' ? data.date : data.date.toISOString().split('T')[0],
        start_time: data.startTime,
        end_time: data.endTime,
        max_capacity: data.capacity,
        description: data.description,
        status: data.status === 'upcoming' ? 'scheduled' : data.status,
        difficulty_level: data.difficultyLevel || 'intermediate',
        equipment_needed: data.equipmentNeeded || [],
      }

      // Add location_id if location is a UUID, otherwise try to find by name
      // If not provided, backend will set it from user context
      if (data.location) {
        const location = locations.find(l => l.id === data.location || l.name === data.location)
        if (location) {
          backendData.location_id = location.id
        } else if (data.location.match(/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i)) {
          backendData.location_id = data.location
        }
      } else {
        // If no location selected, backend will set from user's location_id
        // For location admins, this ensures their location is used
        const userLocationId = session?.user?.location_id || null
        const locationId = isSuperAdmin ? selectedLocation : userLocationId
        if (locationId) {
          backendData.location_id = locationId
        }
      }
      
      if (editingClass) {
        // Update existing class
        await classesApi.update(editingClass.id!, backendData)
        toast.success("Class updated successfully")
        await fetchData() // Refresh data
      } else {
        // Create new class
        await classesApi.create(backendData)
        toast.success("Class created successfully")
        await fetchData() // Refresh data
      }
      
      // Reset form and close dialog
      reset()
      setEditingClass(null)
      setIsDialogOpen(false)
      setShowMemberSelector(false)
      setEquipmentInput('')
    } catch (error: any) {
      console.error("Error saving class:", error)
      toast.error(error?.response?.data?.message || "Failed to save class")
    } finally {
      setIsLoading(false)
    }
  }

  // Handle edit class
  const handleEdit = (classItem: Class) => {
    setEditingClass(classItem)
    Object.entries(classItem).forEach(([key, value]) => {
      if (key === 'equipmentNeeded' && Array.isArray(value)) {
        setValue('equipmentNeeded', value)
      } else {
        setValue(key as keyof Class, value as any)
      }
    })
    setSelectedMembers([...classItem.attendees, ...classItem.waitlist])
    setEquipmentInput('')
    setIsDialogOpen(true)
  }

  // Handle delete class
  const handleDelete = async (id: string) => {
    if (window.confirm("Are you sure you want to delete this class?")) {
      try {
        setIsLoading(true)
        await classesApi.delete(id)
        setClasses(classes.filter(c => c.id !== id))
        toast.success("Class deleted successfully")
      } catch (error: any) {
        console.error("Error deleting class:", error)
        toast.error(error?.response?.data?.message || "Failed to delete class")
      } finally {
        setIsLoading(false)
      }
    }
  }

  // Update class status
  const updateClassStatus = async (id: string, status: ClassStatus) => {
    try {
      setIsLoading(true)
      await classesApi.update(id, { status })
      setClasses(classes.map(c => 
        c.id === id ? { ...c, status, updatedAt: new Date() } : c
      ))
      toast.success(`Class marked as ${status}`)
    } catch (error: any) {
      console.error("Error updating class status:", error)
      toast.error(error?.response?.data?.message || "Failed to update class status")
    } finally {
      setIsLoading(false)
    }
  }

  // Add member to class
  const addMemberToClass = (memberId: string) => {
    if (currentAttendees.includes(memberId)) {
      // Remove from attendees
      setValue("attendees", currentAttendees.filter(id => id !== memberId))
    } else if (currentWaitlist.includes(memberId)) {
      // Remove from waitlist
      setValue("waitlist", currentWaitlist.filter(id => id !== memberId))
    } else {
      // Add to attendees if there's space, otherwise to waitlist
      if (currentAttendees.length < currentCapacity) {
        setValue("attendees", [...currentAttendees, memberId])
      } else {
        setValue("waitlist", [...currentWaitlist, memberId])
      }
    }
  }

  // Format date
  const formatDate = (dateString: string | Date) => {
    if (!dateString) return ''
    const date = new Date(dateString)
    return date.toLocaleDateString('en-US', {
      weekday: 'short',
      month: 'short',
      day: 'numeric',
    })
  }

  // Format time
  const formatTime = (timeString: string) => {
    if (!timeString) return ''
    const [hours, minutes] = timeString.split(':')
    const hour = parseInt(hours, 10)
    const ampm = hour >= 12 ? 'PM' : 'AM'
    const hour12 = hour % 12 || 12
    return `${hour12}:${minutes} ${ampm}`
  }

  // Filter and sort classes
  const filteredClasses = classes
    .filter(cls => {
      const searchLower = searchTerm.toLowerCase()
      const matchesSearch = 
        (cls.title || '').toLowerCase().includes(searchLower) ||
        (cls.description || '').toLowerCase().includes(searchLower) ||
        (trainers.find(t => t.id === cls.trainer)?.name || '').toLowerCase().includes(searchLower)
      
      const matchesStatus = statusFilter === "all" || cls.status === statusFilter
      const matchesType = typeFilter === "all" || cls.type === typeFilter
      const matchesDate = !dateFilter || cls.date === dateFilter
      
      return matchesSearch && matchesStatus && matchesType && matchesDate
    })
    .sort((a, b) => {
      const dateA = new Date(`${a.date}T${a.startTime}`).getTime()
      const dateB = new Date(`${b.date}T${b.startTime}`).getTime()
      return dateA - dateB
    })

  // Get status badge
  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'upcoming':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue/20 text-brand-light-blue">
            <Clock className="h-3.5 w-3.5 mr-1" />
            Upcoming
          </span>
        )
      case 'ongoing':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
            <Clock className="h-3.5 w-3.5 mr-1 animate-pulse" />
            In Progress
          </span>
        )
      case 'completed':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
            <CheckCircle className="h-3.5 w-3.5 mr-1" />
            Completed
          </span>
        )
      case 'cancelled':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
            <XCircle className="h-3.5 w-3.5 mr-1" />
            Cancelled
          </span>
        )
      default:
        return null
    }
  }

  // Get class type color
  const getTypeColor = (type: string) => {
    const colors: Record<string, string> = {
      yoga: 'bg-purple-100 text-purple-800',
      hiit: 'bg-red-100 text-red-800',
      pilates: 'bg-brand-light-blue/20 text-brand-light-blue',
      spinning: 'bg-indigo-100 text-indigo-800',
      zumba: 'bg-pink-100 text-pink-800',
      crossfit: 'bg-orange-100 text-orange-800',
      boxing: 'bg-amber-100 text-amber-800',
      dance: 'bg-fuchsia-100 text-fuchsia-800',
      other: 'bg-gray-100 text-gray-800',
    }
    return colors[type] || colors.other
  }

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin', 'studio_manager', 'pt_manager', 'front_desk'] // Operations manager removed
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header with Premium Glass Effect */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-2 sm:gap-3 mb-2">
            <div className="h-8 w-8 sm:h-10 sm:w-10 rounded-lg sm:rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
              <Dumbbell className="h-4 w-4 sm:h-5 sm:w-5 text-white" />
            </div>
            <div className="flex-1 min-w-0">
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">
                Fitness Classes
              </h1>
              {userLocationName && (
                <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1 truncate">
                  Location: {userLocationName}
                </p>
              )}
            </div>
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage and schedule group fitness classes
          </p>
        </div>
        <button
          onClick={() => {
            reset()
            setEditingClass(null)
            setSelectedMembers([])
            setEquipmentInput('')
            setIsDialogOpen(true)
          }}
          className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 h-auto sm:h-12 rounded-lg sm:rounded-xl font-bold w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
          Schedule Class
        </button>
      </div>

      {/* Search and filter */}
      <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 items-end">
          {/* Search Input */}
          <div className="relative">
            <label htmlFor="search-input" className="block text-sm font-bold text-gray-900 mb-2">
              Search
            </label>
            <div className="relative">
              <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none z-10">
                <Search className="h-5 w-5 text-gray-500" />
              </div>
              <input
                id="search-input"
                type="text"
                placeholder="Search classes..."
                className="glass-input block w-full pl-12 pr-4 h-12 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-medium transition-all"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
            </div>
          </div>
          
          {/* Status Filter */}
          <div>
            <label htmlFor="status-filter" className="block text-sm font-bold text-gray-900 mb-2">
              Status
            </label>
            <select
              id="status-filter"
              className="glass-input block w-full h-12 px-4 pr-10 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-semibold transition-all appearance-none cursor-pointer"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="all">All Statuses</option>
              <option value="upcoming">Upcoming</option>
              <option value="ongoing">In Progress</option>
              <option value="completed">Completed</option>
              <option value="cancelled">Cancelled</option>
            </select>
          </div>
          
          {/* Class Type Filter */}
          <div>
            <label htmlFor="type-filter" className="block text-sm font-bold text-gray-900 mb-2">
              Class Type
            </label>
            <select
              id="type-filter"
              className="glass-input block w-full h-12 px-4 pr-10 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-semibold transition-all appearance-none cursor-pointer"
              value={typeFilter}
              onChange={(e) => setTypeFilter(e.target.value)}
            >
              <option value="all">All Types</option>
              {classTypes.map((type) => (
                <option key={type.value} value={type.value}>
                  {type.label}
                </option>
              ))}
            </select>
          </div>
          
          {/* Date Filter */}
          <div>
            <label htmlFor="date-filter" className="block text-sm font-bold text-gray-900 mb-2">
              Date
            </label>
            <div className="flex gap-2 items-center">
              <input
                type="date"
                id="date-filter"
                className="glass-input flex-1 h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-medium transition-all"
                value={dateFilter}
                onChange={(e) => setDateFilter(e.target.value)}
              />
              {dateFilter && (
                <button
                  type="button"
                  onClick={() => setDateFilter("")}
                  className="btn-glass-premium px-3 h-12 rounded-xl flex items-center justify-center border-2 border-white/60 hover:border-[#87CEEB]/60 hover:bg-white/20 transition-all"
                  title="Clear date filter"
                >
                  <X className="h-5 w-5" />
                </button>
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Classes grid */}
      {isLoading ? (
        <div className="flex justify-center items-center h-64">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : filteredClasses.length === 0 ? (
        <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-8 text-center">
          <Calendar className="mx-auto h-12 w-12 text-gray-400" />
          <h3 className="mt-2 text-lg font-black text-gray-900">No classes found</h3>
          <p className="mt-1 text-sm text-gray-600 font-semibold">
            {searchTerm || statusFilter !== 'all' || typeFilter !== 'all' || dateFilter
              ? 'Try adjusting your search or filter criteria.'
              : 'Get started by scheduling a new class.'}
          </p>
          <div className="mt-6">
            <button
              type="button"
              onClick={() => {
                reset()
                setEditingClass(null)
                setSelectedMembers([])
                setEquipmentInput('')
                setIsDialogOpen(true)
              }}
              className="btn-glass-primary inline-flex items-center px-6 py-3 h-12 rounded-xl font-bold"
            >
              <Plus className="mr-2 h-5 w-5" />
              New Class
            </button>
          </div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredClasses.map((cls) => {
            const trainer = trainers.find(t => t.id === cls.trainer)?.name || 'Unknown Trainer'
            const attendeesCount = cls.attendees?.length || 0
            const isFull = attendeesCount >= cls.capacity
            const availableSpots = cls.capacity - attendeesCount
            
            return (
              <div key={cls.id} className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden hover:shadow-xl hover:border-[#87CEEB]/60 transition-all duration-300">
                <div className="p-6">
                  <div className="flex justify-between items-start">
                    <div>
                      <h3 className="text-lg font-black text-gray-900">{cls.title || 'Untitled Class'}</h3>
                      <p className="mt-1 text-sm text-gray-600 font-semibold">{cls.description || 'No description'}</p>
                    </div>
                    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${getTypeColor(cls.type)}`}>
                      {classTypes.find(t => t.value === cls.type)?.label || 'Other'}
                    </span>
                  </div>
                  
                  <div className="mt-4 space-y-2">
                    <div className="flex items-center text-sm text-gray-700">
                      <Calendar className="flex-shrink-0 mr-2 h-4 w-4 text-[#87CEEB]" />
                      <span className="font-semibold">{formatDate(cls.date)}</span>
                    </div>
                    <div className="flex items-center text-sm text-gray-700">
                      <Clock4 className="flex-shrink-0 mr-2 h-4 w-4 text-[#87CEEB]" />
                      <span className="font-semibold">{formatTime(cls.startTime)} - {formatTime(cls.endTime)}</span>
                    </div>
                    <div className="flex items-center text-sm text-gray-700">
                      <User className="flex-shrink-0 mr-2 h-4 w-4 text-[#87CEEB]" />
                      <span className="font-semibold">{trainer}</span>
                    </div>
                    <div className="flex items-center text-sm text-gray-700">
                      <Users className="flex-shrink-0 mr-2 h-4 w-4 text-[#87CEEB]" />
                      <span className="font-medium">
                        {isFull ? (
                          <span className="text-red-600 font-semibold">Class Full</span>
                        ) : (
                          <span>{availableSpots} of {cls.capacity} spots available</span>
                        )}
                        {cls.waitlist?.length > 0 && (
                          <span className="text-yellow-600 ml-2 font-semibold">({cls.waitlist.length} on waitlist)</span>
                        )}
                      </span>
                    </div>
                  </div>
                  
                  <div className="mt-4 flex items-center justify-between">
                    {getStatusBadge(cls.status)}
                    
                    <div className="flex space-x-2">
                      <button
                        onClick={() => handleEdit(cls)}
                        className="text-brand-light-blue hover:text-brand-light-blue transition-colors p-1.5 rounded-lg hover:bg-brand-light-blue/10"
                        title="Edit"
                      >
                        <Edit className="h-5 w-5" />
                      </button>
                      <button
                        onClick={() => handleDelete(cls.id!)}
                        className="text-red-600 hover:text-red-900 transition-colors p-1.5 rounded-lg hover:bg-red-50"
                        title="Delete"
                      >
                        <Trash2 className="h-5 w-5" />
                      </button>
                    </div>
                  </div>
                </div>
                
                <div className="glass-card-subtle px-6 py-3 flex justify-between items-center border-t border-white/20">
                  <div className="flex -space-x-2 overflow-hidden">
                    {cls.attendees?.slice(0, 5).map((memberId, index) => {
                      const member = members.find(m => m.id === memberId)
                      return (
                        <div
                          key={memberId}
                          className={`inline-block h-8 w-8 rounded-full ring-2 ring-white bg-gray-300 flex items-center justify-center text-xs font-medium text-gray-700`}
                          title={member?.name || 'Unknown Member'}
                        >
                          {member?.name?.charAt(0) || '?'}
                        </div>
                      )
                    })}
                    {cls.attendees?.length > 5 && (
                      <div className="inline-flex items-center justify-center h-8 w-8 rounded-full bg-gray-200 text-xs font-medium text-gray-600">
                        +{cls.attendees.length - 5}
                      </div>
                    )}
                    {cls.attendees?.length === 0 && (
                      <span className="text-sm text-gray-600 font-semibold">No attendees yet</span>
                    )}
                  </div>
                  
                  <div className="ml-2 flex-shrink-0">
                    <button
                      type="button"
                      onClick={() => {
                        setEditingClass(cls)
                        Object.entries(cls).forEach(([key, value]) => {
                          setValue(key as keyof Class, value as any)
                        })
                        setSelectedMembers([...cls.attendees, ...(cls.waitlist || [])])
                        setShowMemberSelector(true)
                      }}
                      className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                    >
                      Manage
                    </button>
                  </div>
                </div>
              </div>
            )
          })}
        </div>
      )}

      {/* Add/Edit Class Dialog */}
      {mounted && isDialogOpen && typeof window !== 'undefined' && createPortal(
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4 z-50 overflow-y-auto">
          <div className="glass-card-premium rounded-2xl shadow-2xl w-full max-w-5xl max-h-[95vh] overflow-y-auto border-2 border-white/60">
            <div className="p-6">
              <div className="flex justify-between items-center mb-6">
                <h2 className="text-2xl font-black text-gray-900 tracking-tight">
                  {editingClass ? 'Edit Class' : 'Schedule New Class'}
                </h2>
                <button
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingClass(null)
                    setShowMemberSelector(false)
                    setEquipmentInput('')
                    reset()
                  }}
                  className="text-gray-400 hover:text-gray-600 transition-colors p-2 rounded-lg hover:bg-white/10"
                >
                  <span className="sr-only">Close</span>
                  <X className="h-6 w-6" />
                </button>
              </div>

              <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
                  <div className="space-y-5">
                    <div>
                      <label
                        htmlFor="title"
                        className="block text-sm font-bold text-gray-900 mb-2"
                      >
                        Class Title *
                      </label>
                      <input
                        type="text"
                        id="title"
                        {...register('title')}
                        className={`glass-input mt-1 block w-full rounded-xl border-2 ${
                          errors.title ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                        } py-2.5 px-4 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                        placeholder="e.g., Morning Yoga"
                      />
                      {errors.title && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.title.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label
                        htmlFor="description"
                        className="block text-sm font-bold text-gray-900 mb-2"
                      >
                        Description *
                      </label>
                      <textarea
                        id="description"
                        {...register('description')}
                        rows={3}
                        className={`glass-input mt-1 block w-full rounded-xl border-2 ${
                          errors.description ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                        } py-2.5 px-4 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                        placeholder="Describe the class..."
                      ></textarea>
                      {errors.description && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.description.message}
                        </p>
                      )}
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="type"
                          className="block text-sm font-bold text-gray-900 mb-2"
                        >
                          Class Type *
                        </label>
                        <select
                          id="type"
                          {...register('type')}
                          className={`mt-1 block w-full border-2 ${
                            errors.type ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                          } glass-input rounded-xl py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                        >
                          {classTypes.map((type) => (
                            <option key={type.value} value={type.value}>
                              {type.label}
                            </option>
                          ))}
                        </select>
                        {errors.type && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.type.message}
                          </p>
                        )}
                      </div>

                      <div>
                        <label
                          htmlFor="trainer"
                          className="block text-sm font-bold text-gray-900 mb-2"
                        >
                          Trainer *
                        </label>
                        <select
                          id="trainer"
                          {...register('trainer')}
                          className={`mt-1 block w-full border-2 ${
                            errors.trainer ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                          } glass-input rounded-xl py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                        >
                          <option value="">Select a trainer</option>
                          {trainers.map((trainer) => (
                            <option key={trainer.id} value={trainer.id}>
                              {trainer.name}
                            </option>
                          ))}
                        </select>
                        {errors.trainer && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.trainer.message}
                          </p>
                        )}
                      </div>
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="date"
                          className="block text-sm font-bold text-gray-900 mb-2"
                        >
                          Date *
                        </label>
                        <input
                          type="date"
                          id="date"
                          {...register('date')}
                          className={`mt-1 block w-full border-2 ${
                            errors.date ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                          } glass-input rounded-xl py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                        />
                        {errors.date && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.date.message}
                          </p>
                        )}
                      </div>

                      <div>
                        <label className="block text-sm font-bold text-gray-900 dark:text-white mb-2">
                          Time *
                        </label>
                        <div className="flex space-x-2">
                          <div className="flex-1">
                            <input
                              type="time"
                              id="startTime"
                              {...register('startTime')}
                              className={`block w-full border-2 ${
                                errors.startTime ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                              } glass-input rounded-xl py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                            />
                          </div>
                          <span className="flex items-center text-gray-700 font-semibold">to</span>
                          <div className="flex-1">
                            <input
                              type="time"
                              id="endTime"
                              {...register('endTime')}
                              className={`block w-full border-2 ${
                                errors.endTime ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                              } glass-input rounded-xl py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                            />
                          </div>
                        </div>
                        {(errors.startTime || errors.endTime) && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.startTime?.message || errors.endTime?.message}
                          </p>
                        )}
                      </div>
                    </div>
                  </div>

                  <div className="space-y-5">
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="capacity"
                          className="block text-sm font-bold text-gray-900 mb-2"
                        >
                          Capacity *
                        </label>
                        <input
                          type="number"
                          id="capacity"
                          min="1"
                          {...register('capacity', { valueAsNumber: true })}
                          className={`mt-1 block w-full border-2 ${
                            errors.capacity ? 'border-red-500' : 'border-white/60 focus:border-[#87CEEB]/60'
                          } glass-input rounded-xl py-2.5 px-4 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 sm:text-sm font-medium transition-all`}
                          placeholder="e.g., 20"
                        />
                        {errors.capacity && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.capacity.message}
                          </p>
                        )}
                      </div>

                      <div>
                        <label
                          htmlFor="location"
                          className="block text-sm font-bold text-gray-900 mb-2"
                        >
                          Location *
                        </label>
                        <select
                          id="location"
                          {...register('location')}
                          className={`mt-1 block w-full border-2 ${
                            errors.location ? 'border-red-500' : 'border-gray-200 dark:border-gray-600'
                          } rounded-xl bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm py-2.5 px-4 text-gray-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm font-medium transition-all`}
                        >
                          <option value="">Select a location</option>
                          {locations.map((loc) => (
                            <option key={loc.id} value={loc.id}>
                              {loc.name}
                            </option>
                          ))}
                        </select>
                        {errors.location && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.location.message}
                          </p>
                        )}
                      </div>
                    </div>

                    <div>
                      <label
                        htmlFor="difficultyLevel"
                        className="block text-sm font-bold text-gray-900 mb-2"
                      >
                        Difficulty Level *
                      </label>
                      <select
                        id="difficultyLevel"
                        {...register('difficultyLevel')}
                        className={`mt-1 block w-full border-2 ${
                          errors.difficultyLevel ? 'border-red-500' : 'border-gray-200 dark:border-gray-600'
                        } rounded-xl bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm py-2.5 px-4 text-gray-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm font-medium transition-all`}
                      >
                        <option value="beginner">Beginner</option>
                        <option value="intermediate">Intermediate</option>
                        <option value="advanced">Advanced</option>
                      </select>
                      {errors.difficultyLevel && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.difficultyLevel.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label
                        htmlFor="equipmentNeeded"
                        className="block text-sm font-bold text-gray-900 mb-2"
                      >
                        Equipment Needed
                      </label>
                      <div className="space-y-3">
                        <div className="flex gap-2 items-start">
                          <input
                            type="text"
                            id="equipmentNeeded"
                            value={equipmentInput}
                            onChange={(e) => setEquipmentInput(e.target.value)}
                            onKeyPress={(e) => {
                              if (e.key === 'Enter') {
                                e.preventDefault()
                                const currentEquipment = watch('equipmentNeeded') || []
                                if (equipmentInput.trim() && !currentEquipment.includes(equipmentInput.trim())) {
                                  setValue('equipmentNeeded', [...currentEquipment, equipmentInput.trim()])
                                  setEquipmentInput('')
                                }
                              }
                            }}
                            placeholder="e.g., Yoga Mat, Dumbbells"
                            className="flex-1 border-2 border-gray-200 dark:border-gray-600 rounded-xl bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm py-2.5 px-4 text-gray-900 dark:text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm font-medium transition-all"
                          />
                          <button
                            type="button"
                            onClick={() => {
                              const currentEquipment = watch('equipmentNeeded') || []
                              if (equipmentInput.trim() && !currentEquipment.includes(equipmentInput.trim())) {
                                setValue('equipmentNeeded', [...currentEquipment, equipmentInput.trim()])
                                setEquipmentInput('')
                              }
                            }}
                            className="btn-glass-primary px-4 py-2.5 rounded-xl flex-shrink-0"
                            title="Add equipment"
                          >
                            <Plus className="h-4 w-4" />
                          </button>
                        </div>
                        {(watch('equipmentNeeded') || []).length > 0 && (
                          <div className="flex flex-wrap gap-2 min-h-[40px]">
                            {(watch('equipmentNeeded') || []).map((equipment, index) => (
                              <span
                                key={index}
                                className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-brand-light-blue/20 text-brand-light-blue rounded-lg text-xs sm:text-sm font-medium"
                              >
                                {equipment}
                                <button
                                  type="button"
                                  onClick={() => {
                                    const currentEquipment = watch('equipmentNeeded') || []
                                    setValue('equipmentNeeded', currentEquipment.filter((_, i) => i !== index))
                                  }}
                                  className="hover:text-red-600 transition-colors"
                                  title="Remove"
                                >
                                  <X className="h-3.5 w-3.5" />
                                </button>
                              </span>
                            ))}
                          </div>
                        )}
                      </div>
                    </div>

                    <div>
                      <label className="block text-sm font-bold text-gray-900 dark:text-white mb-3">
                        Status
                      </label>
                      <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 w-full">
                        {[
                          { value: 'upcoming', label: 'Upcoming' },
                          { value: 'ongoing', label: 'In Progress' },
                          { value: 'completed', label: 'Completed' },
                          { value: 'cancelled', label: 'Cancelled' },
                        ].map((status) => (
                          <label
                            key={status.value}
                            className={`relative flex flex-col items-center justify-center cursor-pointer rounded-xl border-2 bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm p-4 min-h-[70px] shadow-sm focus:outline-none transition-all w-full ${
                              watch('status') === status.value
                                ? 'ring-2 ring-brand-light-blue border-brand-light-blue bg-brand-light-blue/10'
                                : 'border-gray-300 dark:border-gray-600 hover:border-gray-400 dark:hover:border-gray-500'
                            }`}
                          >
                            <input
                              type="radio"
                              className="sr-only"
                              {...register('status')}
                              value={status.value}
                            />
                            <span className="text-sm font-bold text-gray-900 dark:text-white text-center leading-tight">
                              {status.label}
                            </span>
                            {watch('status') === status.value && (
                              <Check className="absolute top-2 right-2 h-4 w-4 text-brand-light-blue" aria-hidden="true" />
                            )}
                          </label>
                        ))}
                      </div>
                    </div>

                    {!showMemberSelector ? (
                      <div className="pt-2">
                        <button
                          type="button"
                          onClick={() => setShowMemberSelector(true)}
                          className="w-full flex justify-center items-center px-4 py-2.5 border-2 border-gray-200 dark:border-gray-600 rounded-xl bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm text-sm font-semibold text-gray-700 dark:text-gray-300 hover:bg-white/70 dark:hover:bg-gray-800/70 focus:outline-none focus:ring-2 focus:ring-brand-light-blue transition-all"
                        >
                          <Users className="mr-2 h-5 w-5" />
                          {editingClass ? 'Manage Attendees' : 'Add Attendees'}
                        </button>
                      </div>
                    ) : (
                      <div className="border-2 border-gray-200 dark:border-gray-600 rounded-xl p-4 bg-white/30 dark:bg-gray-800/30 backdrop-blur-sm">
                        <div className="flex justify-between items-center mb-3">
                          <h3 className="text-sm font-medium text-gray-700">Class Attendees</h3>
                          <button
                            type="button"
                            onClick={() => setShowMemberSelector(false)}
                            className="text-gray-400 hover:text-gray-500"
                          >
                            <X className="h-5 w-5" />
                          </button>
                        </div>
                        
                        <div className="mb-3">
                          <div className="flex">
                            <div className="relative flex-grow">
                              <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                                <Search className="h-4 w-4 text-gray-400" />
                              </div>
                              <input
                                type="text"
                                id="member-search-classes"
                                name="member-search-classes"
                                className="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                                placeholder="Search members..."
                                value={newMember}
                                onChange={(e) => setNewMember(e.target.value)}
                              />
                            </div>
                          </div>
                        </div>
                        
                        <div className="space-y-2 max-h-60 overflow-y-auto">
                          {members
                            .filter((member: any) => 
                              member.name.toLowerCase().includes(newMember.toLowerCase()) ||
                              member.email.toLowerCase().includes(newMember.toLowerCase())
                            )
                            .map((member) => {
                              const isAttending = currentAttendees?.includes(member.id)
                              const isOnWaitlist = currentWaitlist?.includes(member.id)
                              
                              return (
                                <div 
                                  key={member.id} 
                                  className="flex items-center justify-between p-2 hover:bg-gray-50 rounded-md"
                                >
                                  <div className="flex items-center">
                                    <div className="h-8 w-8 rounded-full bg-gray-200 flex items-center justify-center text-xs font-medium text-gray-700 mr-3">
                                      {member.name.charAt(0)}
                                    </div>
                                    <div>
                                      <div className="text-sm font-medium text-white">
                                        {member.name}
                                      </div>
                                      <div className="text-xs text-gray-500">
                                        {member.email}
                                      </div>
                                    </div>
                                  </div>
                                  <div className="flex items-center">
                                    {isAttending ? (
                                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                                        <Check className="h-3 w-3 mr-1" />
                                        Attending
                                      </span>
                                    ) : isOnWaitlist ? (
                                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
                                        <Clock className="h-3 w-3 mr-1" />
                                        Waitlisted
                                      </span>
                                    ) : null}
                                    <button
                                      type="button"
                                      onClick={() => addMemberToClass(member.id)}
                                      className={`ml-2 px-2.5 py-1 rounded-md text-xs font-medium ${
                                        isAttending || isOnWaitlist
                                          ? 'text-red-700 bg-red-100 hover:bg-red-200'
                                          : 'text-brand-light-blue bg-brand-light-blue/20 hover:bg-brand-light-blue/30'
                                      }`}
                                    >
                                      {isAttending || isOnWaitlist ? 'Remove' : 'Add'}
                                    </button>
                                  </div>
                                </div>
                              )
                            })}
                          
                          {members.filter(member => 
                            member.name.toLowerCase().includes(newMember.toLowerCase()) ||
                            member.email.toLowerCase().includes(newMember.toLowerCase())
                          ).length === 0 && (
                            <div className="text-center py-4 text-sm text-gray-500">
                              No members found
                            </div>
                          )}
                        </div>
                        
                        <div className="mt-4 pt-3 border-t border-gray-200">
                          <div className="flex justify-between text-sm text-gray-500 mb-1">
                            <span>Attending: {currentAttendees?.length || 0} of {watch('capacity')}</span>
                            <span>Waitlist: {currentWaitlist?.length || 0}</span>
                          </div>
                          <div className="w-full bg-gray-200 rounded-full h-2.5">
                            <div 
                              className="bg-brand-light-blue h-2.5 rounded-full" 
                              style={{ 
                                width: `${Math.min(100, ((currentAttendees?.length || 0) / watch('capacity')) * 100)}%` 
                              }}
                            ></div>
                          </div>
                        </div>
                      </div>
                    )}

                    <div className={`${showMemberSelector ? 'pt-4' : 'pt-2'}`}>
                      <label
                        htmlFor="notes"
                        className="block text-sm font-bold text-gray-900 mb-2"
                      >
                        Notes
                      </label>
                      <textarea
                        id="notes"
                        {...register('notes')}
                        rows={3}
                        className="mt-1 block w-full border-2 border-gray-200 dark:border-gray-600 rounded-xl bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm py-2.5 px-4 text-gray-900 dark:text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm font-medium transition-all"
                        placeholder="Any additional notes..."
                      ></textarea>
                    </div>
                  </div>
                </div>

                <div className="mt-8 pt-6 border-t border-gray-200 dark:border-gray-700 flex justify-end gap-3">
                  <button
                    type="button"
                    onClick={() => {
                      setIsDialogOpen(false)
                      setEditingClass(null)
                      setShowMemberSelector(false)
                      setEquipmentInput('')
                      reset()
                    }}
                    className="px-6 py-2.5 border-2 border-gray-300 dark:border-gray-600 rounded-xl bg-white/50 dark:bg-gray-800/50 backdrop-blur-sm text-sm font-semibold text-gray-700 dark:text-gray-300 hover:bg-white/70 dark:hover:bg-gray-800/70 focus:outline-none focus:ring-2 focus:ring-brand-light-blue transition-all"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    disabled={isLoading}
                    className="px-6 py-2.5 border-2 border-transparent rounded-xl shadow-sm text-sm font-semibold text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                  >
                    {isLoading ? (
                      <>
                        <svg
                          className="animate-spin -ml-1 mr-2 h-4 w-4 text-white"
                          xmlns="http://www.w3.org/2000/svg"
                          fill="none"
                          viewBox="0 0 24 24"
                        >
                          <circle
                            className="opacity-25"
                            cx="12"
                            cy="12"
                            r="10"
                            stroke="currentColor"
                            strokeWidth="4"
                          ></circle>
                          <path
                            className="opacity-75"
                            fill="currentColor"
                            d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                          ></path>
                        </svg>
                        {editingClass ? 'Saving...' : 'Creating...'}
                      </>
                    ) : editingClass ? (
                      'Save Changes'
                    ) : (
                      'Create Class'
                    )}
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>,
        document.body
      )}
    </div>
  )
}
