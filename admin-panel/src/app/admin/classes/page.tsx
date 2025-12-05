"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { classesApi, staffApi, membersApi } from "@/lib/services/api.service"
import { Plus, Edit, Trash2, Search, Clock, Users, Calendar, Clock4, User, X, Check, XCircle, CheckCircle } from "lucide-react"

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
  capacity: z.number().min(1, "Capacity must be at least 1"),
  location: z.string().min(1, "Location is required"),
  status: z.enum(["upcoming", "ongoing", "completed", "cancelled"]).default("upcoming"),
  attendees: z.array(z.string()).default([]),
  waitlist: z.array(z.string()).default([]),
  notes: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
})

type Class = z.infer<typeof classSchema>

const classTypes = [
  { value: "yoga", label: "Yoga" },
  { value: "hiit", label: "HIIT" },
  { value: "pilates", label: "Pilates" },
  { value: "spinning", label: "Spinning" },
  { value: "zumba", label: "Zumba" },
  { value: "crossfit", label: "CrossFit" },
  { value: "boxing", label: "Boxing" },
  { value: "dance", label: "Dance" },
  { value: "other", label: "Other" },
]


export default function ClassesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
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

  // Load data from API
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'studio_manager']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    setIsLoading(true)
    try {
      const [classesResponse, trainersResponse, membersResponse] = await Promise.all([
        classesApi.getAll(),
        staffApi.getAll({ role: 'trainer' }),
        membersApi.getAll()
      ])

      const classesData = Array.isArray(classesResponse.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      const trainersData = Array.isArray(trainersResponse.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])
      const membersData = Array.isArray(membersResponse.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])

      setClasses(classesData.map((c: any) => ({
        id: c.id || c._id,
        title: c.title || c.name,
        description: c.description,
        type: c.type || c.class_type,
        trainer: c.trainer || c.trainer_id,
        date: c.date || c.class_date,
        startTime: c.start_time || c.startTime,
        endTime: c.end_time || c.endTime,
        capacity: c.capacity,
        location: c.location,
        status: c.status,
        attendees: c.attendees || c.member_ids || [],
        waitlist: c.waitlist || [],
        notes: c.notes,
        createdAt: c.created_at ? new Date(c.created_at) : new Date(),
        updatedAt: c.updated_at ? new Date(c.updated_at) : new Date(),
      })))

      // Update trainers list
      setTrainers(trainersData.map((t: any) => ({
        id: t.id || t._id,
        name: `${t.first_name || t.firstName} ${t.last_name || t.lastName}`,
      })))

      // Update members list
      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName} ${m.last_name || m.lastName}`,
        email: m.email,
      })))
    } catch (error: any) {
      console.error('Error fetching classes:', error)
      toast.error(error?.response?.data?.message || 'Failed to fetch classes')
      setClasses([])
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'studio_manager']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchData()
  }, [session, status, router])

  // Handle form submission
  const onSubmit = async (data: Class) => {
    try {
      setIsLoading(true)
      
      if (editingClass) {
        // Update existing class
        const updatedClass = { 
          ...data, 
          id: editingClass.id,
          updatedAt: new Date(),
          createdAt: editingClass.createdAt || new Date(),
        }
        setClasses(classes.map(c => c.id === editingClass.id ? updatedClass : c))
        toast.success("Class updated successfully")
      } else {
        // Create new class
        const newClass = {
          ...data,
          id: Date.now().toString(),
          attendees: [],
          waitlist: [],
          status: "upcoming" as const,
          createdAt: new Date(),
          updatedAt: new Date(),
        }
        setClasses([...classes, newClass])
        toast.success("Class created successfully")
      }
      
      // Reset form and close dialog
      reset()
      setEditingClass(null)
      setIsDialogOpen(false)
    } catch (error) {
      console.error("Error saving class:", error)
      toast.error("Failed to save class")
    } finally {
      setIsLoading(false)
    }
  }

  // Handle edit class
  const handleEdit = (classItem: Class) => {
    setEditingClass(classItem)
    Object.entries(classItem).forEach(([key, value]) => {
      setValue(key as keyof Class, value as any)
    })
    setSelectedMembers([...classItem.attendees, ...classItem.waitlist])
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
      const matchesSearch = 
        cls.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
        cls.description.toLowerCase().includes(searchTerm.toLowerCase()) ||
        trainers.find(t => t.id === cls.trainer)?.name.toLowerCase().includes(searchTerm.toLowerCase())
      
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
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin', 'studio_manager']
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
            Fitness Classes
          </h1>
          <p className="text-base text-gray-600 font-medium">
            Manage and schedule group fitness classes
          </p>
        </div>
        <button
          onClick={() => {
            reset()
            setEditingClass(null)
            setSelectedMembers([])
            setIsDialogOpen(true)
          }}
          className="btn-glass-primary flex items-center"
        >
          <Plus className="h-5 w-5 mr-2" />
          Schedule Class
        </button>
      </div>

      {/* Search and filter */}
      <div className="glass-card-premium p-8">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none z-10">
              <Search className="h-5 w-5 text-gray-400" />
            </div>
            <input
              type="text"
              placeholder="Search classes..."
              className="block w-full pl-12 pr-4 h-12 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm placeholder-gray-500 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          <div>
            <label htmlFor="status-filter" className="block text-sm font-bold text-gray-900 mb-2">
              Status
            </label>
            <select
              id="status-filter"
              className="block w-full h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-semibold transition-all"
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
          
          <div>
            <label htmlFor="type-filter" className="block text-sm font-bold text-gray-900 mb-2">
              Class Type
            </label>
            <select
              id="type-filter"
              className="block w-full h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-semibold transition-all"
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
          
          <div>
            <label htmlFor="date-filter" className="block text-sm font-bold text-gray-900 mb-2">
              Date
            </label>
            <div className="flex gap-2">
              <input
                type="date"
                id="date-filter"
                className="flex-1 h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
                value={dateFilter}
                onChange={(e) => setDateFilter(e.target.value)}
              />
              {dateFilter && (
                <button
                  type="button"
                  onClick={() => setDateFilter("")}
                  className="btn-glass-premium px-4 h-12"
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
        <div className="bg-white dark:bg-gray-800 rounded-lg shadow border border-gray-200 dark:border-gray-700 p-8 text-center">
          <Calendar className="mx-auto h-12 w-12 text-gray-400" />
          <h3 className="mt-2 text-lg font-medium text-white">No classes found</h3>
          <p className="mt-1 text-sm text-gray-500">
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
                setIsDialogOpen(true)
              }}
              className="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
            >
              <Plus className="-ml-1 mr-2 h-5 w-5" />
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
              <div key={cls.id} className="bg-white rounded-lg shadow overflow-hidden border border-gray-200 hover:shadow-md transition-shadow duration-200">
                <div className="p-6">
                  <div className="flex justify-between items-start">
                    <div>
                      <h3 className="text-lg font-semibold text-white">{cls.title}</h3>
                      <p className="mt-1 text-sm text-gray-500">{cls.description}</p>
                    </div>
                    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${getTypeColor(cls.type)}`}>
                      {classTypes.find(t => t.value === cls.type)?.label || 'Other'}
                    </span>
                  </div>
                  
                  <div className="mt-4 space-y-2">
                    <div className="flex items-center text-sm text-gray-500">
                      <Calendar className="flex-shrink-0 mr-2 h-4 w-4 text-gray-400" />
                      <span>{formatDate(cls.date)}</span>
                    </div>
                    <div className="flex items-center text-sm text-gray-500">
                      <Clock4 className="flex-shrink-0 mr-2 h-4 w-4 text-gray-400" />
                      <span>{formatTime(cls.startTime)} - {formatTime(cls.endTime)}</span>
                    </div>
                    <div className="flex items-center text-sm text-gray-500">
                      <User className="flex-shrink-0 mr-2 h-4 w-4 text-gray-400" />
                      <span>{trainer}</span>
                    </div>
                    <div className="flex items-center text-sm text-gray-500">
                      <Users className="flex-shrink-0 mr-2 h-4 w-4 text-gray-400" />
                      <span>
                        {isFull ? (
                          <span className="text-red-600 font-medium">Class Full</span>
                        ) : (
                          <span>{availableSpots} of {cls.capacity} spots available</span>
                        )}
                        {cls.waitlist?.length > 0 && (
                          <span className="text-yellow-600 ml-2">({cls.waitlist.length} on waitlist)</span>
                        )}
                      </span>
                    </div>
                  </div>
                  
                  <div className="mt-4 flex items-center justify-between">
                    {getStatusBadge(cls.status)}
                    
                    <div className="flex space-x-2">
                      <button
                        onClick={() => handleEdit(cls)}
                        className="text-brand-light-blue hover:text-brand-light-blue"
                        title="Edit"
                      >
                        <Edit className="h-5 w-5" />
                      </button>
                      <button
                        onClick={() => handleDelete(cls.id!)}
                        className="text-red-600 hover:text-red-900"
                        title="Delete"
                      >
                        <Trash2 className="h-5 w-5" />
                      </button>
                    </div>
                  </div>
                </div>
                
                <div className="bg-gray-50 px-6 py-3 flex justify-between items-center border-t border-gray-200">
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
                      <span className="text-sm text-gray-500">No attendees yet</span>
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
      {isDialogOpen && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50 overflow-y-auto">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow border border-gray-200 dark:border-gray-700-xl w-full max-w-4xl max-h-[90vh] overflow-y-auto">
            <div className="p-6">
              <div className="flex justify-between items-center mb-4">
                <h2 className="text-xl font-bold text-white">
                  {editingClass ? 'Edit Class' : 'Schedule New Class'}
                </h2>
                <button
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingClass(null)
                    setShowMemberSelector(false)
                    reset()
                  }}
                  className="text-gray-400 hover:text-gray-500"
                >
                  <span className="sr-only">Close</span>
                  <X className="h-6 w-6" />
                </button>
              </div>

              <form onSubmit={handleSubmit(onSubmit)}>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-4 relative">
                    <div>
                      <label
                        htmlFor="title"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Class Title *
                      </label>
                      <input
                        type="text"
                        id="title"
                        {...register('title')}
                        className={`mt-1 block w-full border ${
                          errors.title ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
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
                        className="block text-sm font-medium text-gray-700"
                      >
                        Description *
                      </label>
                      <textarea
                        id="description"
                        {...register('description')}
                        rows={3}
                        className={`mt-1 block w-full border ${
                          errors.description ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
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
                          className="block text-sm font-medium text-gray-700"
                        >
                          Class Type *
                        </label>
                        <select
                          id="type"
                          {...register('type')}
                          className={`mt-1 block w-full border ${
                            errors.type ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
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
                          className="block text-sm font-medium text-gray-700"
                        >
                          Trainer *
                        </label>
                        <select
                          id="trainer"
                          {...register('trainer')}
                          className={`mt-1 block w-full border ${
                            errors.trainer ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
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
                          className="block text-sm font-medium text-gray-700"
                        >
                          Date *
                        </label>
                        <input
                          type="date"
                          id="date"
                          {...register('date')}
                          className={`mt-1 block w-full border ${
                            errors.date ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        />
                        {errors.date && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.date.message}
                          </p>
                        )}
                      </div>

                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-1">
                          Time *
                        </label>
                        <div className="flex space-x-2">
                          <div className="flex-1">
                            <input
                              type="time"
                              id="startTime"
                              {...register('startTime')}
                              className={`block w-full border ${
                                errors.startTime ? 'border-red-500' : 'border-gray-300'
                              } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                            />
                          </div>
                          <span className="flex items-center">to</span>
                          <div className="flex-1">
                            <input
                              type="time"
                              id="endTime"
                              {...register('endTime')}
                              className={`block w-full border ${
                                errors.endTime ? 'border-red-500' : 'border-gray-300'
                              } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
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

                  <div className="space-y-4 relative">
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="capacity"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Capacity *
                        </label>
                        <input
                          type="number"
                          id="capacity"
                          min="1"
                          {...register('capacity', { valueAsNumber: true })}
                          className={`mt-1 block w-full border ${
                            errors.capacity ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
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
                          className="block text-sm font-medium text-gray-700"
                        >
                          Location *
                        </label>
                        <input
                          type="text"
                          id="location"
                          {...register('location')}
                          className={`mt-1 block w-full border ${
                            errors.location ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                          placeholder="e.g., Main Studio"
                        />
                        {errors.location && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.location.message}
                          </p>
                        )}
                      </div>
                    </div>

                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-2">
                        Status
                      </label>
                      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                        {[
                          { value: 'upcoming', label: 'Upcoming' },
                          { value: 'ongoing', label: 'In Progress' },
                          { value: 'completed', label: 'Completed' },
                          { value: 'cancelled', label: 'Cancelled' },
                        ].map((status) => (
                          <label
                            key={status.value}
                            className={`relative flex cursor-pointer rounded-lg border bg-white p-4 shadow-sm focus:outline-none ${
                              watch('status') === status.value
                                ? 'ring-2 ring-blue-500 border-transparent'
                                : 'border-gray-300 hover:border-gray-400'
                            }`}
                          >
                            <input
                              type="radio"
                              className="sr-only"
                              {...register('status')}
                              value={status.value}
                            />
                            <span className="flex flex-1">
                              <span className="flex flex-col">
                                <span className="block text-sm font-medium text-white">
                                  {status.label}
                                </span>
                              </span>
                            </span>
                            {watch('status') === status.value && (
                              <Check className="h-5 w-5 text-brand-light-blue" aria-hidden="true" />
                            )}
                            <span
                              className={`pointer-events-none absolute -inset-px rounded-lg ${
                                watch('status') === status.value ? 'border-2' : 'border'
                              }`}
                              aria-hidden="true"
                            />
                          </label>
                        ))}
                      </div>
                    </div>

                    {!showMemberSelector ? (
                      <div className="pt-4">
                        <button
                          type="button"
                          onClick={() => setShowMemberSelector(true)}
                          className="w-full flex justify-center items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                        >
                          <Users className="-ml-1 mr-2 h-5 w-5 text-gray-400" />
                          {editingClass ? 'Manage Attendees' : 'Add Attendees'}
                        </button>
                      </div>
                    ) : (
                      <div className="border border-gray-200 rounded-md p-4">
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

                    <div className={`${showMemberSelector ? 'pt-2' : 'pt-4'}`}>
                      <label
                        htmlFor="notes"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Notes
                      </label>
                      <textarea
                        id="notes"
                        {...register('notes')}
                        rows={2}
                        className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        placeholder="Any additional notes..."
                      ></textarea>
                    </div>
                  </div>
                </div>

                <div className="mt-6 flex justify-end space-x-3">
                  <button
                    type="button"
                    onClick={() => {
                      setIsDialogOpen(false)
                      setEditingClass(null)
                      setShowMemberSelector(false)
                      reset()
                    }}
                    className="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    disabled={isLoading}
                    className="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed"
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
        </div>
      )}
    </div>
  )
}
