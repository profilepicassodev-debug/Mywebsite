"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { workoutPlansApi } from "@/lib/services/api.service"
import { Search, Filter, Plus, Trash2, Edit, Dumbbell, Clock, User, BarChart2, Calendar, X, Check, ChevronDown, ChevronUp, ChevronRight, ChevronLeft, Loader2, MoreVertical } from "lucide-react"

type WorkoutDifficulty = 'beginner' | 'intermediate' | 'advanced' | 'expert'
type WorkoutType = 'strength' | 'cardio' | 'hiit' | 'flexibility' | 'recovery' | 'other'
type WorkoutStatus = 'active' | 'inactive' | 'draft'

const exerciseSchema = z.object({
  id: z.string().optional(),
  name: z.string().min(1, "Exercise name is required"),
  description: z.string().optional(),
  sets: z.number().int().min(1, "At least 1 set is required"),
  reps: z.string().min(1, "Reps or duration is required"),
  restBetweenSets: z.string().optional(),
  notes: z.string().optional(),
  videoUrl: z.string().url("Must be a valid URL").or(z.literal("")).optional(),
})

const workoutPlanSchema = z.object({
  id: z.string().optional(),
  title: z.string().min(1, "Workout plan title is required"),
  description: z.string().optional(),
  difficulty: z.enum(['beginner', 'intermediate', 'advanced', 'expert']).default('beginner'),
  type: z.enum(['strength', 'cardio', 'hiit', 'flexibility', 'recovery', 'other']).default('strength'),
  status: z.enum(['active', 'inactive', 'draft']).default('draft'),
  durationWeeks: z.number().int().min(1, "Duration must be at least 1 week"),
  sessionsPerWeek: z.number().int().min(1, "At least 1 session per week is required"),
  exercises: z.array(exerciseSchema).min(1, "At least one exercise is required"),
  notes: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
  createdBy: z.string().optional(),
})

type Exercise = z.infer<typeof exerciseSchema>
type WorkoutPlan = z.infer<typeof workoutPlanSchema>

// OLD MOCK DATA - REMOVED (now using API)
const oldMockWorkoutPlans: WorkoutPlan[] = [
  {
    id: "WP001",
    title: "12-Week Strength Builder",
    description: "A comprehensive strength training program focused on building muscle mass and increasing strength.",
    difficulty: "intermediate",
    type: "strength",
    status: "active",
    durationWeeks: 12,
    sessionsPerWeek: 4,
    createdAt: new Date("2023-01-15"),
    updatedAt: new Date("2023-01-15"),
    createdBy: "admin",
    exercises: [
      {
        id: "EX001",
        name: "Barbell Squat",
        description: "Compound lower body exercise",
        sets: 4,
        reps: "8-10",
        restBetweenSets: "90s",
        notes: "Keep chest up and knees tracking over toes"
      },
      {
        id: "EX002",
        name: "Bench Press",
        description: "Upper body compound movement",
        sets: 4,
        reps: "8-10",
        restBetweenSets: "90s",
        notes: "Keep shoulder blades retracted"
      },
      {
        id: "EX003",
        name: "Bent Over Rows",
        description: "Back development exercise",
        sets: 3,
        reps: "10-12",
        restBetweenSets: "60s",
        notes: "Maintain flat back"
      }
    ]
  },
  {
    id: "WP002",
    title: "8-Week Fat Burn HIIT",
    description: "High-Intensity Interval Training program for fat loss and cardiovascular health.",
    difficulty: "intermediate",
    type: "hiit",
    status: "active",
    durationWeeks: 8,
    sessionsPerWeek: 3,
    createdAt: new Date("2023-02-10"),
    updatedAt: new Date("2023-02-10"),
    createdBy: "trainer1",
    exercises: [
      {
        id: "EX101",
        name: "Burpees",
        description: "Full body exercise",
        sets: 1,
        reps: "30s",
        restBetweenSets: "30s",
        notes: "As many reps as possible"
      },
      {
        id: "EX102",
        name: "Mountain Climbers",
        description: "Core and cardio",
        sets: 1,
        reps: "45s",
        restBetweenSets: "15s",
        notes: "Keep core tight"
      }
    ]
  },
  {
    id: "WP003",
    title: "Beginner's Yoga Flow",
    description: "Gentle yoga routine for beginners to improve flexibility and relaxation.",
    difficulty: "beginner",
    type: "flexibility",
    status: "active",
    durationWeeks: 4,
    sessionsPerWeek: 2,
    createdAt: new Date("2023-03-05"),
    updatedAt: new Date("2023-03-05"),
    createdBy: "trainer2",
    exercises: [
      {
        id: "EX201",
        name: "Downward Dog",
        description: "Full body stretch",
        sets: 3,
        reps: "30s hold",
        notes: "Focus on deep breathing"
      },
      {
        id: "EX202",
        name: "Warrior II",
        description: "Leg and core strength",
        sets: 2,
        reps: "30s per side",
        notes: "Keep front knee at 90 degrees"
      }
    ]
  },
  {
    id: "WP004",
    title: "Advanced Powerlifting",
    description: "For experienced lifters looking to increase their one-rep max on the big three lifts.",
    difficulty: "expert",
    type: "strength",
    status: "active",
    durationWeeks: 16,
    sessionsPerWeek: 5,
    createdAt: new Date("2023-01-20"),
    updatedAt: new Date("2023-01-20"),
    createdBy: "admin",
    exercises: [
      {
        id: "EX301",
        name: "Deadlift",
        description: "Heavy compound lift",
        sets: 5,
        reps: "3-5",
        restBetweenSets: "3-5min",
        notes: "Maintain neutral spine"
      },
      {
        id: "EX302",
        name: "Overhead Press",
        description: "Shoulder strength",
        sets: 4,
        reps: "4-6",
        restBetweenSets: "2-3min",
        notes: "Engage core"
      }
    ]
  },
  {
    id: "WP005",
    title: "Post-Workout Stretching",
    description: "Cool down and recovery stretches to improve flexibility and reduce muscle soreness.",
    difficulty: "beginner",
    type: "flexibility",
    status: "active",
    durationWeeks: 0, // Ongoing
    sessionsPerWeek: 7, // Can be done daily
    createdAt: new Date("2023-03-15"),
    updatedAt: new Date("2023-03-15"),
    createdBy: "trainer1",
    exercises: [
      {
        id: "EX401",
        name: "Hamstring Stretch",
        description: "Seated forward fold",
        sets: 2,
        reps: "30s per leg",
        notes: "Reach for toes, keep back straight"
      },
      {
        id: "EX402",
        name: "Chest Opener",
        description: "Doorway stretch",
        sets: 2,
        reps: "30s hold",
        notes: "Gently lean forward"
      }
    ]
  }
]

export default function WorkoutPlansPage() {
  const router = useRouter()
  // User info from session (already defined above)
  const [workoutPlans, setWorkoutPlans] = useState<WorkoutPlan[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingWorkoutPlan, setEditingWorkoutPlan] = useState<WorkoutPlan | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [filters, setFilters] = useState({
    difficulty: "all",
    type: "all",
    status: "all",
  })
  const [expandedPlan, setExpandedPlan] = useState<string | null>(null)
  const [isProcessing, setIsProcessing] = useState(false)
  const [selectedPlans, setSelectedPlans] = useState<string[]>([])
  const [isBulkAction, setIsBulkAction] = useState(false)
  const [currentPage, setCurrentPage] = useState(1)
  const [itemsPerPage] = useState(5)

  const {
    register,
    handleSubmit,
    reset,
    setValue,
    watch,
    control,
    formState: { errors },
  } = useForm<WorkoutPlan>({
    resolver: zodResolver(workoutPlanSchema),
    defaultValues: {
      status: "draft",
      difficulty: "beginner",
      type: "strength",
      exercises: [
        {
          name: "",
          sets: 3,
          reps: "8-12",
          description: "",
        },
      ],
    },
  })

  // Watch exercises to detect changes
  const exercises = watch("exercises")

  const { data: session, status } = useSession()

  // Load mock data
  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
      router.push("/login")
      return
    }

    fetchWorkoutPlans()
  }, [session, status, router])

  const fetchWorkoutPlans = async () => {
    setIsLoading(true)
    try {
      const response = await workoutPlansApi.getAll()
      const plansData = Array.isArray(response.data) ? response.data : response
      setWorkoutPlans(plansData.map((p: any) => ({
        id: p.id || p._id,
        title: p.title || p.name,
        description: p.description,
        difficulty: p.difficulty,
        type: p.type || p.workout_type,
        status: p.status,
        durationWeeks: p.duration_weeks || p.durationWeeks,
        sessionsPerWeek: p.sessions_per_week || p.sessionsPerWeek,
        exercises: p.exercises || [],
        notes: p.notes,
        createdAt: p.created_at ? new Date(p.created_at) : new Date(),
        updatedAt: p.updated_at ? new Date(p.updated_at) : new Date(),
        createdBy: p.created_by || p.createdBy,
      })))
    } catch (error: any) {
      console.error('Error fetching workout plans:', error)
      toast.error(error?.response?.data?.message || 'Failed to fetch workout plans')
      setWorkoutPlans([])
    } finally {
      setIsLoading(false)
    }
  }

  // Handle form submission
  const onSubmit = async (data: WorkoutPlan) => {
    try {
      setIsProcessing(true)
      
      if (editingWorkoutPlan) {
        await workoutPlansApi.update(editingWorkoutPlan.id!, data)
        const updatedPlan = { 
          ...data, 
          id: editingWorkoutPlan.id,
          updatedAt: new Date(),
          createdBy: editingWorkoutPlan.createdBy || session?.user?.email || "admin",
        }
        setWorkoutPlans(workoutPlans.map(p => p.id === editingWorkoutPlan.id ? updatedPlan : p))
        toast.success("Workout plan updated successfully")
      } else {
        const response = await workoutPlansApi.create(data)
        const newPlan = {
          ...data,
          id: response.id || response.data?.id || `WP${Math.floor(1000 + Math.random() * 9000)}`,
          createdAt: new Date(),
          updatedAt: new Date(),
          createdBy: session?.user?.email || "admin",
        }
        
        setWorkoutPlans([newPlan, ...workoutPlans])
        toast.success("Workout plan created successfully")
      }
      
      // Reset form and close dialog
      reset()
      setEditingWorkoutPlan(null)
      setIsDialogOpen(false)
    } catch (error: any) {
      console.error("Error saving workout plan:", error)
      toast.error(error?.response?.data?.message || "Failed to save workout plan")
    } finally {
      setIsProcessing(false)
    }
  }

  // Handle delete workout plan
  const handleDelete = async (id: string) => {
    if (window.confirm("Are you sure you want to delete this workout plan? This action cannot be undone.")) {
      try {
        setIsProcessing(true)
        
        await workoutPlansApi.delete(id)
        setWorkoutPlans(workoutPlans.filter(plan => plan.id !== id))
        toast.success("Workout plan deleted successfully")
      } catch (error: any) {
        console.error("Error deleting workout plan:", error)
        toast.error(error?.response?.data?.message || "Failed to delete workout plan")
      } finally {
        setIsProcessing(false)
      }
    }
  }

  // Add a new exercise to the form
  const addExercise = () => {
    const newExercise: Exercise = {
      id: `EX${Math.floor(1000 + Math.random() * 9000)}`,
      name: "",
      description: "",
      sets: 3,
      reps: "8-12",
      restBetweenSets: "60s",
      notes: "",
    }
    setValue("exercises", [...(exercises || []), newExercise])
  }

  // Remove an exercise from the form
  const removeExercise = (index: number) => {
    const updatedExercises = [...(exercises || [])]
    updatedExercises.splice(index, 1)
    setValue("exercises", updatedExercises)
  }

  // Toggle plan selection for bulk actions
  const togglePlanSelection = (id: string) => {
    setSelectedPlans(prev => 
      prev.includes(id)
        ? prev.filter(planId => planId !== id)
        : [...prev, id]
    )
  }

  // Toggle select all plans
  const toggleSelectAllPlans = () => {
    if (selectedPlans.length === filteredWorkoutPlans.length) {
      setSelectedPlans([])
    } else {
      setSelectedPlans(filteredWorkoutPlans.map(plan => plan.id!))
    }
  }

  // Handle bulk status update
  const handleBulkStatusUpdate = async (status: WorkoutStatus) => {
    if (selectedPlans.length === 0) {
      toast.warning("Please select at least one workout plan")
      return
    }

    try {
      setIsProcessing(true)
      
      // In a real app, you would make an API call here
      // await api.put('/api/workout-plans/bulk', { ids: selectedPlans, status })
      
      // For demo purposes, update local state
      const updatedPlans = workoutPlans.map(plan => 
        selectedPlans.includes(plan.id!)
          ? { ...plan, status, updatedAt: new Date() }
          : plan
      )
      
      setWorkoutPlans(updatedPlans)
      setSelectedPlans([])
      setIsBulkAction(false)
      toast.success(`Updated status for ${selectedPlans.length} plan(s) to ${status}`)
    } catch (error) {
      console.error("Error updating workout plans in bulk:", error)
      toast.error("Failed to update workout plans")
    } finally {
      setIsProcessing(false)
    }
  }

  // Filter workout plans
  const filteredWorkoutPlans = workoutPlans.filter(plan => {
    const matchesSearch = 
      !searchTerm ||
      plan.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
      plan.description?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      plan.id?.toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesDifficulty = filters.difficulty === "all" || plan.difficulty === filters.difficulty
    const matchesType = filters.type === "all" || plan.type === filters.type
    const matchesStatus = filters.status === "all" || plan.status === filters.status
    
    return matchesSearch && matchesDifficulty && matchesType && matchesStatus
  })

  // Pagination
  const indexOfLastItem = currentPage * itemsPerPage
  const indexOfFirstItem = indexOfLastItem - itemsPerPage
  const currentItems = filteredWorkoutPlans.slice(indexOfFirstItem, indexOfLastItem)
  const totalPages = Math.ceil(filteredWorkoutPlans.length / itemsPerPage)

  // Format date
  const formatDate = (date?: Date) => {
    if (!date) return '--/--/----'
    return new Date(date).toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    })
  }

  // Get difficulty badge
  const getDifficultyBadge = (difficulty: string) => {
    switch (difficulty) {
      case 'beginner':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-800">Beginner</span>
      case 'intermediate':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-blue-100 text-blue-800">Intermediate</span>
      case 'advanced':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-yellow-100 text-yellow-800">Advanced</span>
      case 'expert':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-red-100 text-red-800">Expert</span>
      default:
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-gray-100 text-gray-800">Unknown</span>
    }
  }

  // Get type badge
  const getTypeBadge = (type: string) => {
    const typeMap: Record<string, { bg: string; text: string; label: string }> = {
      strength: { bg: 'bg-indigo-100', text: 'text-indigo-800', label: 'Strength' },
      cardio: { bg: 'bg-purple-100', text: 'text-purple-800', label: 'Cardio' },
      hiit: { bg: 'bg-pink-100', text: 'text-pink-800', label: 'HIIT' },
      flexibility: { bg: 'bg-teal-100', text: 'text-teal-800', label: 'Flexibility' },
      recovery: { bg: 'bg-blue-100', text: 'text-blue-800', label: 'Recovery' },
      other: { bg: 'bg-gray-100', text: 'text-gray-800', label: 'Other' },
    }
    
    const typeInfo = typeMap[type] || { bg: 'bg-gray-100', text: 'text-gray-800', label: type }
    
    return (
      <span className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${typeInfo.bg} ${typeInfo.text}`}>
        {typeInfo.label}
      </span>
    )
  }

  // Get status badge
  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'active':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-800">Active</span>
      case 'inactive':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-gray-100 text-gray-800">Inactive</span>
      case 'draft':
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-yellow-100 text-yellow-800">Draft</span>
      default:
        return <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-gray-100 text-gray-800">Unknown</span>
    }
  }

  // Toggle plan expansion
  const toggleExpandPlan = (id: string) => {
    setExpandedPlan(expandedPlan === id ? null : id)
  }

  // Handle edit button click
  const handleEdit = (plan: WorkoutPlan) => {
    setEditingWorkoutPlan(plan)
    // Set form values
    Object.entries(plan).forEach(([key, value]) => {
      setValue(key as any, value)
    })
    setIsDialogOpen(true)
  }

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
    return null
  }

  return (
    <div className="container mx-auto px-4 py-8">
      <div className="flex flex-col md:flex-row md:justify-between md:items-center mb-6">
        <div>
          <h1 className="text-2xl font-bold">Workout Plans</h1>
          <p className="text-gray-500">Create and manage workout plans for your members</p>
        </div>
        <div className="mt-4 md:mt-0">
          <button
            onClick={() => {
              reset()
              setEditingWorkoutPlan(null)
              setIsDialogOpen(true)
            }}
            className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
          >
            <Plus className="-ml-1 mr-2 h-5 w-5" />
            New Workout Plan
          </button>
        </div>
      </div>

      {/* Search and filter */}
      <div className="bg-white rounded-lg shadow p-4 mb-6">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-4">
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
              <Search className="h-5 w-5 text-gray-400" />
            </div>
            <input
              type="text"
              placeholder="Search workout plans..."
              className="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          <div>
            <label htmlFor="difficulty-filter" className="block text-sm font-medium text-gray-700 mb-1">
              Difficulty
            </label>
            <select
              id="difficulty-filter"
              className="block w-full pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm rounded-md"
              value={filters.difficulty}
              onChange={(e) => setFilters({...filters, difficulty: e.target.value})}
            >
              <option value="all">All Difficulties</option>
              <option value="beginner">Beginner</option>
              <option value="intermediate">Intermediate</option>
              <option value="advanced">Advanced</option>
              <option value="expert">Expert</option>
            </select>
          </div>
          
          <div>
            <label htmlFor="type-filter" className="block text-sm font-medium text-gray-700 mb-1">
              Type
            </label>
            <select
              id="type-filter"
              className="block w-full pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm rounded-md"
              value={filters.type}
              onChange={(e) => setFilters({...filters, type: e.target.value})}
            >
              <option value="all">All Types</option>
              <option value="strength">Strength</option>
              <option value="cardio">Cardio</option>
              <option value="hiit">HIIT</option>
              <option value="flexibility">Flexibility</option>
              <option value="recovery">Recovery</option>
              <option value="other">Other</option>
            </select>
          </div>
          
          <div>
            <label htmlFor="status-filter" className="block text-sm font-medium text-gray-700 mb-1">
              Status
            </label>
            <select
              id="status-filter"
              className="block w-full pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm rounded-md"
              value={filters.status}
              onChange={(e) => setFilters({...filters, status: e.target.value as WorkoutStatus})}
            >
              <option value="all">All Statuses</option>
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
              <option value="draft">Draft</option>
            </select>
          </div>
        </div>
        
        <div className="flex justify-between items-center">
          <div className="text-sm text-gray-500">
            {filteredWorkoutPlans.length} workout plans found
          </div>
          <div className="flex space-x-2">
            {isBulkAction ? (
              <div className="flex space-x-2">
                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                  {selectedPlans.length} selected
                </span>
                <button
                  onClick={() => handleBulkStatusUpdate("active")}
                  disabled={isProcessing}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-green-700 bg-green-100 hover:bg-green-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 disabled:opacity-50"
                >
                  <Check className="h-3 w-3 mr-1" />
                  Set Active
                </button>
                <button
                  onClick={() => handleBulkStatusUpdate("inactive")}
                  disabled={isProcessing}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-gray-700 bg-gray-100 hover:bg-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500 disabled:opacity-50"
                >
                  <X className="h-3 w-3 mr-1" />
                  Set Inactive
                </button>
                <button
                  onClick={() => {
                    setSelectedPlans([])
                    setIsBulkAction(false)
                  }}
                  className="inline-flex items-center px-2.5 py-1.5 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
                >
                  <X className="h-3 w-3 mr-1" />
                  Cancel
                </button>
              </div>
            ) : (
              <button
                onClick={() => setIsBulkAction(true)}
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                Bulk Actions
              </button>
            )}
          </div>
        </div>
      </div>

      {/* Workout plans list */}
      <div className="bg-white shadow overflow-hidden sm:rounded-md">
        {isLoading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500"></div>
          </div>
        ) : filteredWorkoutPlans.length === 0 ? (
          <div className="text-center py-12">
            <Dumbbell className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-sm font-medium text-gray-900">No workout plans found</h3>
            <p className="mt-1 text-sm text-gray-500">
              {searchTerm || filters.difficulty !== 'all' || filters.type !== 'all' || filters.status !== 'all'
                ? 'Try adjusting your search or filter criteria.'
                : 'Get started by creating a new workout plan.'}
            </p>
            <div className="mt-6">
              <button
                type="button"
                onClick={() => {
                  reset()
                  setEditingWorkoutPlan(null)
                  setIsDialogOpen(true)
                }}
                className="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                <Plus className="-ml-1 mr-2 h-5 w-5" />
                New Workout Plan
              </button>
            </div>
          </div>
        ) : (
          <ul className="divide-y divide-gray-200">
            {currentItems.map((plan) => (
              <li key={plan.id} className={`${selectedPlans.includes(plan.id!) ? 'bg-blue-50' : 'bg-white'} hover:bg-gray-50`}>
                <div className="px-4 py-4 sm:px-6">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center">
                      {isBulkAction && (
                        <input
                          type="checkbox"
                          checked={selectedPlans.includes(plan.id!)}
                          onChange={() => togglePlanSelection(plan.id!)}
                          className="h-4 w-4 text-blue-600 focus:ring-blue-500 border-gray-300 rounded mr-3"
                        />
                      )}
                      <div className="flex-shrink-0 h-10 w-10 rounded-full bg-blue-100 flex items-center justify-center text-blue-600">
                        <Dumbbell className="h-5 w-5" />
                      </div>
                      <div className="ml-4">
                        <div className="flex items-center">
                          <p className="text-sm font-medium text-blue-600 truncate">
                            {plan.title}
                          </p>
                          <div className="ml-2 flex space-x-1">
                            {getDifficultyBadge(plan.difficulty)}
                            {getTypeBadge(plan.type)}
                            {getStatusBadge(plan.status)}
                          </div>
                        </div>
                        <div className="mt-1 text-sm text-gray-500">
                          {plan.description || 'No description provided'}
                        </div>
                        <div className="mt-1 text-xs text-gray-400">
                          <span className="mr-3">
                            <Clock className="h-3 w-3 inline mr-1" />
                            {plan.durationWeeks} weeks • {plan.sessionsPerWeek} sessions/week
                          </span>
                          <span className="mr-3">
                            <User className="h-3 w-3 inline mr-1" />
                            {plan.exercises?.length || 0} exercises
                          </span>
                          <span>
                            <Calendar className="h-3 w-3 inline mr-1" />
                            Updated {formatDate(plan.updatedAt)}
                          </span>
                        </div>
                      </div>
                    </div>
                    <div className="ml-2 flex-shrink-0 flex">
                      <button
                        type="button"
                        onClick={() => toggleExpandPlan(plan.id!)}
                        className="text-gray-400 hover:text-gray-500"
                      >
                        {expandedPlan === plan.id ? (
                          <ChevronUp className="h-5 w-5" />
                        ) : (
                          <ChevronDown className="h-5 w-5" />
                        )}
                      </button>
                    </div>
                  </div>
                  
                  {/* Expanded view */}
                  {expandedPlan === plan.id && (
                    <div className="mt-4 pl-14">
                      <h4 className="text-sm font-medium text-gray-900 mb-2">Exercises</h4>
                      <div className="bg-gray-50 rounded-lg p-4">
                        <div className="space-y-4">
                          {plan.exercises?.map((exercise, index) => (
                            <div key={exercise.id || index} className="border-l-4 border-blue-200 pl-4 py-2">
                              <div className="flex justify-between items-start">
                                <div>
                                  <p className="text-sm font-medium text-gray-900">{exercise.name}</p>
                                  {exercise.description && (
                                    <p className="text-xs text-gray-500 mt-1">{exercise.description}</p>
                                  )}
                                </div>
                                <div className="text-right">
                                  <p className="text-sm font-medium text-gray-900">
                                    {exercise.sets} × {exercise.reps}
                                  </p>
                                  {exercise.restBetweenSets && (
                                    <p className="text-xs text-gray-500">Rest: {exercise.restBetweenSets}</p>
                                  )}
                                </div>
                              </div>
                              {exercise.notes && (
                                <p className="text-xs text-gray-500 mt-1 italic">Note: {exercise.notes}</p>
                              )}
                            </div>
                          ))}
                        </div>
                        
                        <div className="mt-4 pt-4 border-t border-gray-200 flex justify-end space-x-3">
                          <button
                            type="button"
                            onClick={() => handleEdit(plan)}
                            className="inline-flex items-center px-3 py-1.5 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
                          >
                            <Edit className="h-3 w-3 mr-1" />
                            Edit
                          </button>
                          <button
                            type="button"
                            onClick={() => handleDelete(plan.id!)}
                            className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded text-red-700 bg-red-100 hover:bg-red-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                          >
                            <Trash2 className="h-3 w-3 mr-1" />
                            Delete
                          </button>
                        </div>
                      </div>
                    </div>
                  )}
                </div>
              </li>
            ))}
          </ul>
        )}
        
        {/* Pagination */}
        {filteredWorkoutPlans.length > itemsPerPage && (
          <div className="bg-white px-4 py-3 flex items-center justify-between border-t border-gray-200 sm:px-6">
            <div className="flex-1 flex justify-between sm:hidden">
              <button
                onClick={() => setCurrentPage(prev => Math.max(prev - 1, 1))}
                disabled={currentPage === 1}
                className="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Previous
              </button>
              <button
                onClick={() => setCurrentPage(prev => Math.min(prev + 1, totalPages))}
                disabled={currentPage === totalPages}
                className="ml-3 relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Next
              </button>
            </div>
            <div className="hidden sm:flex-1 sm:flex sm:items-center sm:justify-between">
              <div>
                <p className="text-sm text-gray-700">
                  Showing <span className="font-medium">{indexOfFirstItem + 1}</span> to{' '}
                  <span className="font-medium">
                    {Math.min(indexOfLastItem, filteredWorkoutPlans.length)}
                  </span>{' '}
                  of <span className="font-medium">{filteredWorkoutPlans.length}</span> results
                </p>
              </div>
              <div>
                <nav className="relative z-0 inline-flex rounded-md shadow-sm -space-x-px" aria-label="Pagination">
                  <button
                    onClick={() => setCurrentPage(prev => Math.max(prev - 1, 1))}
                    disabled={currentPage === 1}
                    className="relative inline-flex items-center px-2 py-2 rounded-l-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    <span className="sr-only">Previous</span>
                    <ChevronLeft className="h-5 w-5" aria-hidden="true" />
                  </button>
                  
                  {Array.from({ length: totalPages }, (_, i) => i + 1).map((page) => (
                    <button
                      key={page}
                      onClick={() => setCurrentPage(page)}
                      className={`relative inline-flex items-center px-4 py-2 border ${
                        currentPage === page
                          ? 'z-10 bg-blue-50 border-blue-500 text-blue-600'
                          : 'bg-white border-gray-300 text-gray-500 hover:bg-gray-50'
                      } text-sm font-medium`}
                    >
                      {page}
                    </button>
                  ))}
                  
                  <button
                    onClick={() => setCurrentPage(prev => Math.min(prev + 1, totalPages))}
                    disabled={currentPage === totalPages}
                    className="relative inline-flex items-center px-2 py-2 rounded-r-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    <span className="sr-only">Next</span>
                    <ChevronRight className="h-5 w-5" aria-hidden="true" />
                  </button>
                </nav>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Add/Edit Workout Plan Dialog */}
      {isDialogOpen && (
        <div className="fixed inset-0 bg-gray-500 bg-opacity-75 flex items-center justify-center p-4 z-50 overflow-y-auto">
          <div className="bg-white rounded-lg shadow-xl w-full max-w-4xl max-h-[90vh] overflow-y-auto">
            <div className="px-6 py-4 border-b border-gray-200">
              <div className="flex items-center justify-between">
                <h2 className="text-lg font-medium text-gray-900">
                  {editingWorkoutPlan ? 'Edit Workout Plan' : 'Create New Workout Plan'}
                </h2>
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingWorkoutPlan(null)
                    reset()
                  }}
                  className="text-gray-400 hover:text-gray-500"
                >
                  <span className="sr-only">Close</span>
                  <X className="h-6 w-6" />
                </button>
              </div>
            </div>
            
            <form onSubmit={handleSubmit(onSubmit)} className="divide-y divide-gray-200">
              <div className="px-6 py-4 space-y-6">
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label htmlFor="title" className="block text-sm font-medium text-gray-700">
                      Workout Plan Title *
                    </label>
                    <div className="mt-1">
                      <input
                        type="text"
                        id="title"
                        {...register('title')}
                        className={`block w-full border ${
                          errors.title ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm`}
                        placeholder="e.g., 12-Week Strength Program"
                      />
                    </div>
                    {errors.title && (
                      <p className="mt-1 text-sm text-red-600">{errors.title.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="type" className="block text-sm font-medium text-gray-700">
                      Workout Type *
                    </label>
                    <select
                      id="type"
                      {...register('type')}
                      className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                        errors.type ? 'border-red-500' : 'border-gray-300'
                      } focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm rounded-md`}
                    >
                      <option value="strength">Strength Training</option>
                      <option value="cardio">Cardio</option>
                      <option value="hiit">HIIT</option>
                      <option value="flexibility">Flexibility</option>
                      <option value="recovery">Recovery</option>
                      <option value="other">Other</option>
                    </select>
                    {errors.type && (
                      <p className="mt-1 text-sm text-red-600">{errors.type.message}</p>
                    )}
                  </div>
                </div>
                
                <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                  <div>
                    <label htmlFor="difficulty" className="block text-sm font-medium text-gray-700">
                      Difficulty Level *
                    </label>
                    <select
                      id="difficulty"
                      {...register('difficulty')}
                      className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                        errors.difficulty ? 'border-red-500' : 'border-gray-300'
                      } focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm rounded-md`}
                    >
                      <option value="beginner">Beginner</option>
                      <option value="intermediate">Intermediate</option>
                      <option value="advanced">Advanced</option>
                      <option value="expert">Expert</option>
                    </select>
                    {errors.difficulty && (
                      <p className="mt-1 text-sm text-red-600">{errors.difficulty.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="durationWeeks" className="block text-sm font-medium text-gray-700">
                      Duration (Weeks) *
                    </label>
                    <div className="mt-1">
                      <input
                        type="number"
                        id="durationWeeks"
                        min="1"
                        {...register('durationWeeks', { valueAsNumber: true })}
                        className={`block w-full border ${
                          errors.durationWeeks ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm`}
                        placeholder="e.g., 8"
                      />
                    </div>
                    {errors.durationWeeks && (
                      <p className="mt-1 text-sm text-red-600">{errors.durationWeeks.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="sessionsPerWeek" className="block text-sm font-medium text-gray-700">
                      Sessions Per Week *
                    </label>
                    <div className="mt-1">
                      <input
                        type="number"
                        id="sessionsPerWeek"
                        min="1"
                        max="14"
                        {...register('sessionsPerWeek', { valueAsNumber: true })}
                        className={`block w-full border ${
                          errors.sessionsPerWeek ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm`}
                        placeholder="e.g., 4"
                      />
                    </div>
                    {errors.sessionsPerWeek && (
                      <p className="mt-1 text-sm text-red-600">{errors.sessionsPerWeek.message}</p>
                    )}
                  </div>
                </div>
                
                <div>
                  <label htmlFor="description" className="block text-sm font-medium text-gray-700">
                    Description
                  </label>
                  <div className="mt-1">
                    <textarea
                      id="description"
                      rows={3}
                      {...register('description')}
                      className="shadow-sm focus:ring-blue-500 focus:border-blue-500 block w-full sm:text-sm border border-gray-300 rounded-md"
                      placeholder="Provide a brief description of this workout plan..."
                    />
                  </div>
                </div>
                
                <div>
                  <div className="flex justify-between items-center">
                    <label className="block text-sm font-medium text-gray-700">
                      Exercises *
                    </label>
                    <button
                      type="button"
                      onClick={addExercise}
                      className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-blue-700 bg-blue-100 hover:bg-blue-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
                    >
                      <Plus className="h-3 w-3 mr-1" />
                      Add Exercise
                    </button>
                  </div>
                  
                  <div className="mt-2 space-y-4">
                    {exercises?.map((exercise, index) => (
                      <div key={index} className="border border-gray-200 rounded-md p-4">
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Exercise Name *</label>
                            <input
                              type="text"
                              {...register(`exercises.${index}.name` as const, { required: true })}
                              className={`mt-1 block w-full border ${
                                errors.exercises?.[index]?.name ? 'border-red-500' : 'border-gray-300'
                              } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 text-sm`}
                              placeholder="e.g., Barbell Squat"
                            />
                            {errors.exercises?.[index]?.name && (
                              <p className="mt-1 text-xs text-red-600">Exercise name is required</p>
                            )}
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Description</label>
                            <input
                              type="text"
                              {...register(`exercises.${index}.description` as const)}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 text-sm"
                              placeholder="e.g., Compound lower body movement"
                            />
                          </div>
                        </div>
                        
                        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mt-3">
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Sets *</label>
                            <input
                              type="number"
                              min="1"
                              {...register(`exercises.${index}.sets` as const, { valueAsNumber: true, min: 1 })}
                              className={`mt-1 block w-full border ${
                                errors.exercises?.[index]?.sets ? 'border-red-500' : 'border-gray-300'
                              } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 text-sm`}
                              placeholder="e.g., 3"
                            />
                            {errors.exercises?.[index]?.sets && (
                              <p className="mt-1 text-xs text-red-600">At least 1 set is required</p>
                            )}
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Reps/Duration *</label>
                            <input
                              type="text"
                              {...register(`exercises.${index}.reps` as const, { required: true })}
                              className={`mt-1 block w-full border ${
                                errors.exercises?.[index]?.reps ? 'border-red-500' : 'border-gray-300'
                              } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 text-sm`}
                              placeholder="e.g., 8-12 or 30s"
                            />
                            {errors.exercises?.[index]?.reps && (
                              <p className="mt-1 text-xs text-red-600">Reps or duration is required</p>
                            )}
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Rest Between Sets</label>
                            <input
                              type="text"
                              {...register(`exercises.${index}.restBetweenSets` as const)}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 text-sm"
                              placeholder="e.g., 60s or 1-2min"
                            />
                          </div>
                        </div>
                        
                        <div className="mt-3">
                          <label className="block text-xs font-medium text-gray-700">Notes</label>
                          <input
                            type="text"
                            {...register(`exercises.${index}.notes` as const)}
                            className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-blue-500 focus:border-blue-500 text-sm"
                            placeholder="e.g., Keep back straight, chest up"
                          />
                        </div>
                        
                        <div className="mt-2 flex justify-end">
                          <button
                            type="button"
                            onClick={() => removeExercise(index)}
                            className="text-xs text-red-600 hover:text-red-800"
                          >
                            Remove Exercise
                          </button>
                        </div>
                      </div>
                    ))}
                    
                    {errors.exercises?.root && (
                      <p className="mt-2 text-sm text-red-600">At least one exercise is required</p>
                    )}
                  </div>
                </div>
                
                <div>
                  <label htmlFor="notes" className="block text-sm font-medium text-gray-700">
                    Additional Notes
                  </label>
                  <div className="mt-1">
                    <textarea
                      id="notes"
                      rows={3}
                      {...register('notes')}
                      className="shadow-sm focus:ring-blue-500 focus:border-blue-500 block w-full sm:text-sm border border-gray-300 rounded-md"
                      placeholder="Add any additional notes or instructions for this workout plan..."
                    />
                  </div>
                </div>
                
                <div className="flex items-center">
                  <input
                    id="status-active"
                    type="radio"
                    value="active"
                    {...register('status')}
                    className="h-4 w-4 text-blue-600 focus:ring-blue-500 border-gray-300"
                  />
                  <label htmlFor="status-active" className="ml-2 block text-sm text-gray-700">
                    Active
                  </label>
                  
                  <div className="ml-6 flex items-center">
                    <input
                      id="status-inactive"
                      type="radio"
                      value="inactive"
                      {...register('status')}
                      className="h-4 w-4 text-blue-600 focus:ring-blue-500 border-gray-300"
                    />
                    <label htmlFor="status-inactive" className="ml-2 block text-sm text-gray-700">
                      Inactive
                    </label>
                  </div>
                  
                  <div className="ml-6 flex items-center">
                    <input
                      id="status-draft"
                      type="radio"
                      value="draft"
                      {...register('status')}
                      className="h-4 w-4 text-blue-600 focus:ring-blue-500 border-gray-300"
                    />
                    <label htmlFor="status-draft" className="ml-2 block text-sm text-gray-700">
                      Draft
                    </label>
                  </div>
                </div>
              </div>
              
              <div className="px-6 py-3 bg-gray-50 text-right border-t border-gray-200">
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingWorkoutPlan(null)
                    reset()
                  }}
                  className="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isProcessing}
                  className="ml-3 inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isProcessing ? (
                    <>
                      <Loader2 className="animate-spin -ml-1 mr-2 h-4 w-4 text-white" />
                      {editingWorkoutPlan ? 'Saving...' : 'Creating...'}
                    </>
                  ) : editingWorkoutPlan ? (
                    'Save Changes'
                  ) : (
                    'Create Workout Plan'
                  )}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
