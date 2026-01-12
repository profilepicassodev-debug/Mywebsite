"use client"

import React, { useState, useEffect, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { nutritionPlansApi } from "@/lib/services/api.service"
import { Search, Filter, Plus, Trash2, Edit, Utensils, Clock, User, BarChart2, Calendar, X, Check, ChevronDown, ChevronUp, ChevronRight, ChevronLeft, Loader2, MoreVertical } from "lucide-react"

type NutritionPlanStatus = 'active' | 'inactive' | 'draft'
type MealType = 'breakfast' | 'morning_snack' | 'lunch' | 'afternoon_snack' | 'dinner' | 'pre_workout' | 'post_workout' | 'other'

const mealTypeOptions = [
  { value: 'breakfast', label: 'Breakfast' },
  { value: 'morning_snack', label: 'Morning Snack' },
  { value: 'lunch', label: 'Lunch' },
  { value: 'afternoon_snack', label: 'Afternoon Snack' },
  { value: 'dinner', label: 'Dinner' },
  { value: 'pre_workout', label: 'Pre-Workout' },
  { value: 'post_workout', label: 'Post-Workout' },
  { value: 'other', label: 'Other' },
]

const nutritionPlanSchema = z.object({
  id: z.string().optional(),
  title: z.string().min(1, "Title is required"),
  description: z.string().optional(),
  status: z.enum(['active', 'inactive', 'draft']).default('draft'),
  goal: z.enum(['weight_loss', 'muscle_gain', 'maintenance', 'endurance', 'other']).default('maintenance'),
  dailyCalories: z.number().min(0, "Calories cannot be negative").optional(),
  protein: z.number().min(0, "Protein cannot be negative").optional(),
  carbs: z.number().min(0, "Carbs cannot be negative").optional(),
  fat: z.number().min(0, "Fat cannot be negative").optional(),
  meals: z.array(
    z.object({
      id: z.string().optional(),
      name: z.string().min(1, "Meal name is required"),
      type: z.enum(['breakfast', 'morning_snack', 'lunch', 'afternoon_snack', 'dinner', 'pre_workout', 'post_workout', 'other']),
      description: z.string().optional(),
      calories: z.number().min(0, "Calories cannot be negative").optional(),
      protein: z.number().min(0, "Protein cannot be negative").optional(),
      carbs: z.number().min(0, "Carbs cannot be negative").optional(),
      fat: z.number().min(0, "Fat cannot be negative").optional(),
      ingredients: z.array(
        z.object({
          id: z.string().optional(),
          name: z.string().min(1, "Ingredient name is required"),
          amount: z.string().min(1, "Amount is required"),
          unit: z.string().optional(),
          notes: z.string().optional(),
        })
      ).default([]),
      instructions: z.string().optional(),
      prepTime: z.number().min(0, "Prep time cannot be negative").optional(),
      cookTime: z.number().min(0, "Cook time cannot be negative").optional(),
      servings: z.number().min(1, "At least 1 serving is required").default(1),
      notes: z.string().optional(),
    })
  ).min(1, "At least one meal is required"),
  notes: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
  createdBy: z.string().optional(),
})

type NutritionPlan = z.infer<typeof nutritionPlanSchema>
type Meal = NutritionPlan['meals'][0]
type Ingredient = Meal['ingredients'][0]

// OLD MOCK DATA - REMOVED (now using API)
const oldMockNutritionPlans: NutritionPlan[] = [
  {
    id: "NP001",
    title: "High Protein Muscle Gain",
    description: "A high protein diet designed to support muscle growth and recovery.",
    status: "active",
    goal: "muscle_gain",
    dailyCalories: 2800,
    protein: 220,
    carbs: 250,
    fat: 80,
    meals: [
      {
        id: "M001",
        name: "Protein Oatmeal",
        type: "breakfast",
        description: "High-protein oatmeal with fruits and nuts",
        calories: 550,
        protein: 35,
        carbs: 70,
        fat: 12,
        prepTime: 5,
        cookTime: 10,
        servings: 1,
        ingredients: [
          { id: "I001", name: "Rolled oats", amount: "1/2", unit: "cup" },
          { id: "I002", name: "Protein powder", amount: "1", unit: "scoop" },
          { id: "I003", name: "Almond butter", amount: "1", unit: "tbsp" },
          { id: "I004", name: "Banana", amount: "1", unit: "medium" },
          { id: "I005", name: "Almond milk", amount: "1", unit: "cup" },
        ],
        instructions: "1. Cook oats with almond milk. 2. Stir in protein powder. 3. Top with banana and almond butter.",
      },
      {
        id: "M002",
        name: "Chicken & Rice",
        type: "lunch",
        description: "Grilled chicken with brown rice and vegetables",
        calories: 650,
        protein: 55,
        carbs: 70,
        fat: 15,
        prepTime: 10,
        cookTime: 20,
        servings: 1,
        ingredients: [
          { id: "I006", name: "Chicken breast", amount: "6", unit: "oz" },
          { id: "I007", name: "Brown rice", amount: "1", unit: "cup cooked" },
          { id: "I008", name: "Broccoli", amount: "1", unit: "cup" },
          { id: "I009", name: "Olive oil", amount: "1", unit: "tbsp" },
          { id: "I010", name: "Seasonings", amount: "to taste", notes: "Salt, pepper, garlic powder" },
        ],
        instructions: "1. Season and grill chicken. 2. Cook rice according to package. 3. Steam broccoli. 4. Combine and serve.",
      },
      {
        id: "M003",
        name: "Protein Shake",
        type: "post_workout",
        description: "Quick protein shake for recovery",
        calories: 320,
        protein: 40,
        carbs: 20,
        fat: 5,
        prepTime: 2,
        servings: 1,
        ingredients: [
          { id: "I011", name: "Protein powder", amount: "1", unit: "scoop" },
          { id: "I012", name: "Almond milk", amount: "1", unit: "cup" },
          { id: "I013", name: "Banana", amount: "1/2", unit: "medium" },
        ],
        instructions: "Blend all ingredients until smooth.",
      },
    ],
    notes: "Drink at least 3L of water per day. Adjust portion sizes based on progress.",
    createdAt: new Date("2023-03-15"),
    updatedAt: new Date("2023-03-15"),
    createdBy: "admin",
  },
  {
    id: "NP002",
    title: "Balanced Weight Loss",
    description: "A balanced diet for sustainable weight loss.",
    status: "active",
    goal: "weight_loss",
    dailyCalories: 1800,
    protein: 150,
    carbs: 180,
    fat: 50,
    meals: [
      {
        id: "M101",
        name: "Veggie Omelette",
        type: "breakfast",
        description: "Fluffy omelette with vegetables",
        calories: 320,
        protein: 25,
        carbs: 15,
        fat: 18,
        prepTime: 5,
        cookTime: 10,
        servings: 1,
        ingredients: [
          { id: "I101", name: "Eggs", amount: "3", unit: "large" },
          { id: "I102", name: "Spinach", amount: "1", unit: "cup" },
          { id: "I103", name: "Mushrooms", amount: "1/2", unit: "cup" },
          { id: "I104", name: "Feta cheese", amount: "1", unit: "oz" },
          { id: "I105", name: "Olive oil", amount: "1", unit: "tsp" },
        ],
        instructions: "1. Sauté vegetables. 2. Add beaten eggs. 3. Cook until set. 4. Add cheese and fold.",
      },
      {
        id: "M102",
        name: "Grilled Salmon & Quinoa",
        type: "dinner",
        description: "Healthy dinner with omega-3s",
        calories: 450,
        protein: 35,
        carbs: 40,
        fat: 18,
        prepTime: 10,
        cookTime: 20,
        servings: 1,
        ingredients: [
          { id: "I106", name: "Salmon fillet", amount: "5", unit: "oz" },
          { id: "I107", name: "Quinoa", amount: "1/2", unit: "cup cooked" },
          { id: "I108", name: "Asparagus", amount: "6", unit: "spears" },
          { id: "I109", name: "Lemon", amount: "1", unit: "slice" },
          { id: "I110", name: "Olive oil", amount: "1", unit: "tsp" },
        ],
        instructions: "1. Season and grill salmon. 2. Cook quinoa. 3. Roast asparagus. 4. Serve with lemon.",
      },
    ],
    notes: "Stay hydrated and aim for 10,000 steps daily.",
    createdAt: new Date("2023-04-01"),
    updatedAt: new Date("2023-04-05"),
    createdBy: "trainer1",
  },
]

export default function NutritionPlansPage(): JSX.Element {
  const router = useRouter()
  // User info from session (already defined above)
  const [nutritionPlans, setNutritionPlans] = useState<NutritionPlan[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingPlan, setEditingPlan] = useState<NutritionPlan | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [filters, setFilters] = useState({
    status: "all",
    goal: "all",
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
  } = useForm<NutritionPlan>({
    resolver: zodResolver(nutritionPlanSchema),
    defaultValues: {
      status: "draft",
      goal: "maintenance",
      meals: [
        {
          name: "",
          type: "breakfast",
          servings: 1,
          ingredients: [{ name: "", amount: "" }],
        },
      ],
    },
  })

  // Watch meals and form values
  const meals = watch("meals")
  const formValues = watch()

  const { data: session, status } = useSession()
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  // Authentication and data fetching
  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      fetchNutritionPlans()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchNutritionPlans = async () => {
    setIsLoading(true)
    try {
      const response = await nutritionPlansApi.getAll().catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [NUTRITION PLANS] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      const plansData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      const mappedPlans = plansData.map((p: any) => {
        return {
          id: p.id || p._id,
          title: p.title || p.name,
          description: p.description,
          status: p.status,
          goal: p.goal,
          dailyCalories: p.daily_calories || p.dailyCalories,
          protein: p.protein,
          carbs: p.carbs,
          fat: p.fat,
          meals: p.meals || [],
          notes: p.notes,
          createdAt: p.created_at ? new Date(p.created_at) : new Date(),
          updatedAt: p.updated_at ? new Date(p.updated_at) : new Date(),
          createdBy: p.created_by || p.createdBy,
        }
      })
      setNutritionPlans(mappedPlans)
    } catch (error: any) {
      console.error('Error fetching nutrition plans:', error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || 'Failed to fetch nutrition plans')
      }
      setNutritionPlans([])
    } finally {
      setIsLoading(false)
    }
  }

  // Handle form submission
  const onSubmit = async (data: NutritionPlan) => {
    try {
      setIsProcessing(true)
      
      if (editingPlan) {
        // Update existing plan
        await nutritionPlansApi.update(editingPlan.id!, data)
        toast.success("Nutrition plan updated successfully")
        fetchNutritionPlans()
      } else {
        // Create new plan
        await nutritionPlansApi.create(data)
        toast.success("Nutrition plan created successfully")
        fetchNutritionPlans()
      }
      
      // Reset form and close dialog
      reset()
      setEditingPlan(null)
      setIsDialogOpen(false)
    } catch (error: any) {
      console.error("Error saving nutrition plan:", error)
      toast.error(error?.response?.data?.message || "Failed to save nutrition plan")
    } finally {
      setIsProcessing(false)
    }
  }

  // Handle delete plan
  const handleDelete = async (id: string) => {
    if (window.confirm("Are you sure you want to delete this nutrition plan? This action cannot be undone.")) {
      try {
        setIsProcessing(true)
        
        await nutritionPlansApi.delete(id)
        setNutritionPlans(nutritionPlans.filter(plan => plan.id !== id))
        toast.success("Nutrition plan deleted successfully")
      } catch (error: any) {
        console.error("Error deleting nutrition plan:", error)
        toast.error(error?.response?.data?.message || "Failed to delete nutrition plan")
      } finally {
        setIsProcessing(false)
      }
    }
  }

  // Add a new meal to the form
  const addMeal = () => {
    const newMeal: Meal = {
      id: `M${Math.floor(1000 + Math.random() * 9000)}`,
      name: "",
      type: "lunch",
      servings: 1,
      ingredients: [{ id: `I${Math.floor(1000 + Math.random() * 9000)}`, name: "", amount: "" }],
    }
    setValue("meals", [...(meals || []), newMeal])
  }

  // Remove a meal from the form
  const removeMeal = (index: number) => {
    const updatedMeals = [...(meals || [])]
    updatedMeals.splice(index, 1)
    setValue("meals", updatedMeals)
  }

  // Add an ingredient to a meal
  const addIngredient = (mealIndex: number) => {
    const updatedMeals = [...(meals || [])]
    if (!updatedMeals[mealIndex].ingredients) {
      updatedMeals[mealIndex].ingredients = []
    }
    updatedMeals[mealIndex].ingredients.push({
      id: `I${Math.floor(1000 + Math.random() * 9000)}`,
      name: "",
      amount: "",
    })
    setValue("meals", updatedMeals)
  }

  // Remove an ingredient from a meal
  const removeIngredient = (mealIndex: number, ingredientIndex: number) => {
    const updatedMeals = [...(meals || [])]
    if (updatedMeals[mealIndex]?.ingredients) {
      updatedMeals[mealIndex].ingredients.splice(ingredientIndex, 1)
      setValue("meals", updatedMeals)
    }
  }

  // Filter nutrition plans (defined first to avoid forward reference issues)
  const filteredNutritionPlans = nutritionPlans.filter(plan => {
    const matchesSearch = 
      !searchTerm ||
      plan.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
      plan.description?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      plan.id?.toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesStatus = filters.status === "all" || plan.status === filters.status
    const matchesGoal = filters.goal === "all" || plan.goal === filters.goal
    
    return matchesSearch && matchesStatus && matchesGoal
  })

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
    if (selectedPlans.length === filteredNutritionPlans.length) {
      setSelectedPlans([])
    } else {
      setSelectedPlans(filteredNutritionPlans.map(plan => plan.id!))
    }
  }

  // Handle bulk status update
  const handleBulkStatusUpdate = async (status: NutritionPlanStatus) => {
    if (selectedPlans.length === 0) {
      toast.warning("Please select at least one nutrition plan")
      return
    }

    try {
      setIsProcessing(true)
      
      // In a real app, you would make an API call here
      // await api.put('/api/nutrition-plans/bulk', { ids: selectedPlans, status })
      
      // For demo purposes, update local state
      const updatedPlans: NutritionPlan[] = []
      for (const plan of nutritionPlans) {
        if (selectedPlans.includes(plan.id!)) {
          updatedPlans.push({ ...plan, status, updatedAt: new Date() })
        } else {
          updatedPlans.push(plan)
        }
      }
      
      setNutritionPlans(updatedPlans)
      setSelectedPlans([])
      setIsBulkAction(false)
      toast.success(`Updated status for ${selectedPlans.length} plan(s) to ${status}`)
    } catch (error) {
      console.error("Error updating nutrition plans in bulk:", error)
      toast.error("Failed to update nutrition plans")
    } finally {
      setIsProcessing(false)
    }
  }

  // Pagination
  const indexOfLastItem = currentPage * itemsPerPage
  const indexOfFirstItem = indexOfLastItem - itemsPerPage
  const currentItems = filteredNutritionPlans.slice(indexOfFirstItem, indexOfLastItem)
  const totalPages = Math.ceil(filteredNutritionPlans.length / itemsPerPage)

  // Format date
  const formatDate = (date?: Date) => {
    if (!date) return '--/--/----'
    return new Date(date).toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    })
  }

  // Get status badge
  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'active':
        return (<span className="px-2 inline-flex text-xs leading-5 font-bold rounded-full bg-green-500/20 text-green-700 border border-green-500/30">Active</span>)
      case 'inactive':
        return (<span className="px-2 inline-flex text-xs leading-5 font-bold rounded-full bg-gray-500/20 text-gray-700 border border-gray-500/30">Inactive</span>)
      case 'draft':
        return (<span className="px-2 inline-flex text-xs leading-5 font-bold rounded-full bg-yellow-500/20 text-yellow-700 border border-yellow-500/30">Draft</span>)
      default:
        return (<span className="px-2 inline-flex text-xs leading-5 font-bold rounded-full bg-gray-500/20 text-gray-700 border border-gray-500/30">Unknown</span>)
    }
  }

  // Get goal label
  const getGoalLabel = (goal: string) => {
    switch (goal) {
      case 'weight_loss':
        return 'Weight Loss'
      case 'muscle_gain':
        return 'Muscle Gain'
      case 'maintenance':
        return 'Maintenance'
      case 'endurance':
        return 'Endurance'
      case 'other':
        return 'Other'
      default:
        return goal
    }
  }

  // Toggle plan expansion
  const toggleExpandPlan = (id: string) => {
    setExpandedPlan(expandedPlan === id ? null : id)
  }

  // Handle edit button click
  const handleEdit = (plan: NutritionPlan) => {
    setEditingPlan(plan)
    // Set form values
    for (const key of Object.keys(plan)) {
      const value = (plan as any)[key]
      setValue(key as any, value)
    }
    setIsDialogOpen(true)
  }

  // Early return for loading state
  if (status === "loading") {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:justify-between sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Nutrition Plans</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Create and manage nutrition plans for your members
            {session?.user?.role === 'admin' && (session?.user as any)?.location_name && (
              <span className="ml-2 text-xs sm:text-sm text-[#87CEEB] font-bold">
                • {(session?.user as any)?.location_name}
              </span>
            )}
          </p>
        </div>
        <div className="w-full sm:w-auto">
          <button
            onClick={() => {
              reset()
              setEditingPlan(null)
              setIsDialogOpen(true)
            }}
            className="btn-glass-primary font-bold inline-flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus className="mr-2 h-4 w-4 sm:h-5 sm:w-5" />
            New Nutrition Plan
          </button>
        </div>
      </div>

        {/* Search and filter */}
        <div className="glass-card-premium p-6 mb-6 rounded-2xl">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
            <div className="relative">
              <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none z-10">
                <Search className="h-5 w-5 text-gray-700" style={{ top: '50%', transform: 'translateY(-50%)' }} />
              </div>
              <input
                type="text"
                placeholder="Search nutrition plans..."
                className="block w-full h-12 pl-10 pr-4 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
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
                className="block w-full h-12 pl-4 pr-10 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                value={filters.status}
                onChange={(e) => setFilters({...filters, status: e.target.value})}
              >
                <option value="all">All Statuses</option>
                <option value="active">Active</option>
                <option value="inactive">Inactive</option>
                <option value="draft">Draft</option>
              </select>
            </div>
            
            <div>
              <label htmlFor="goal-filter" className="block text-sm font-bold text-gray-900 mb-2">
                Goal
              </label>
              <select
                id="goal-filter"
                className="block w-full h-12 pl-4 pr-10 py-2.5 border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm text-gray-900 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                value={filters.goal}
                onChange={(e) => setFilters({...filters, goal: e.target.value})}
              >
                <option value="all">All Goals</option>
                <option value="weight_loss">Weight Loss</option>
                <option value="muscle_gain">Muscle Gain</option>
                <option value="maintenance">Maintenance</option>
                <option value="endurance">Endurance</option>
                <option value="other">Other</option>
              </select>
            </div>
          </div>
        
        <div className="flex justify-between items-center">
          <div className="text-sm text-gray-600 font-semibold">
            {filteredNutritionPlans.length} nutrition plans found
          </div>
          <div className="flex space-x-2">
            {isBulkAction ? (
              <div className="flex space-x-2">
                <span className="inline-flex items-center px-3 py-1.5 rounded-xl text-xs font-bold bg-[#87CEEB]/20 text-[#87CEEB] border-2 border-[#87CEEB]/30">
                  {selectedPlans.length} selected
                </span>
                <button
                  onClick={() => handleBulkStatusUpdate("active")}
                  disabled={isProcessing}
                  className="btn-glass-premium text-green-700 font-bold text-xs disabled:opacity-50"
                >
                  <Check className="h-3 w-3 mr-1" />
                  Set Active
                </button>
                <button
                  onClick={() => handleBulkStatusUpdate("inactive")}
                  disabled={isProcessing}
                  className="btn-glass-premium text-gray-700 font-bold text-xs disabled:opacity-50"
                >
                  <X className="h-3 w-3 mr-1" />
                  Set Inactive
                </button>
                <button
                  onClick={() => {
                    setSelectedPlans([])
                    setIsBulkAction(false)
                  }}
                  className="inline-flex items-center px-2.5 py-1.5 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                >
                  <X className="h-3 w-3 mr-1" />
                  Cancel
                </button>
              </div>
            ) : (
              <button
                onClick={() => setIsBulkAction(true)}
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
              >
                Bulk Actions
              </button>
            )}
          </div>
        </div>
      </div>

        {/* Nutrition plans list */}
        <div className="glass-card-premium overflow-hidden rounded-2xl">
          {isLoading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : filteredNutritionPlans.length === 0 ? (
            <div className="text-center py-12">
              <Utensils className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-lg font-black text-gray-900">No nutrition plans found</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                {searchTerm || filters.status !== 'all' || filters.goal !== 'all'
                  ? 'Try adjusting your search or filter criteria.'
                  : 'Get started by creating a new nutrition plan.'}
              </p>
              <div className="mt-6">
                <button
                  type="button"
                  onClick={() => {
                    reset()
                    setEditingPlan(null)
                    setIsDialogOpen(true)
                  }}
                  className="btn-glass-primary font-bold inline-flex items-center px-6 py-3"
                >
                  <Plus className="-ml-1 mr-2 h-5 w-5" />
                  New Nutrition Plan
                </button>
              </div>
            </div>
          ) : (
          <ul className="divide-y divide-white/20">
            {currentItems.map((plan) => (
              <li key={plan.id} className={`${selectedPlans.includes(plan.id!) ? 'bg-[#87CEEB]/20' : 'bg-white/20'} hover:bg-white/30 transition-colors`}>
                <div className="px-6 py-4">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center">
                      {isBulkAction && (
                        <input
                          type="checkbox"
                          checked={selectedPlans.includes(plan.id!)}
                          onChange={() => togglePlanSelection(plan.id!)}
                          className="h-4 w-4 text-[#87CEEB] focus:ring-[#87CEEB] border-gray-800 rounded mr-3"
                        />
                      )}
                      <div className="flex-shrink-0 h-10 w-10 rounded-full bg-[#87CEEB]/20 flex items-center justify-center text-[#87CEEB] border-2 border-[#87CEEB]/30">
                        <Utensils className="h-5 w-5" />
                      </div>
                      <div className="ml-4">
                        <div className="flex items-center">
                          <p className="text-sm font-bold text-gray-900 truncate">
                            {plan.title}
                          </p>
                          <div className="ml-2 flex space-x-1">
                            {getStatusBadge(plan.status)}
                            <span className="px-2 inline-flex text-xs leading-5 font-bold rounded-full bg-indigo-500/20 text-indigo-700 border border-indigo-500/30">
                              {getGoalLabel(plan.goal)}
                            </span>
                          </div>
                        </div>
                        <div className="mt-1 text-sm text-gray-600 font-semibold">
                          {plan.description || 'No description provided'}
                        </div>
                        <div className="mt-1 text-xs text-gray-600 font-medium">
                          <span className="mr-3">
                            <BarChart2 className="h-3 w-3 inline mr-1" />
                            {plan.dailyCalories?.toLocaleString()} cal • P: {plan.protein}g • C: {plan.carbs}g • F: {plan.fat}g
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
                      <h4 className="text-sm font-medium text-white mb-2">Meal Plan</h4>
                      <div className="space-y-4 relative">
                        {plan.meals?.map((meal, mealIndex) => (
                          <div key={meal.id || mealIndex} className="border-l-4 border-brand-light-blue/30 pl-4 py-2">
                            <div className="flex justify-between items-start">
                              <div>
                                <p className="text-sm font-medium text-white">
                                  {meal.name}
                                  <span className="ml-2 text-xs text-gray-500">
                                    ({mealTypeOptions.find(m => m.value === meal.type)?.label || meal.type})
                                  </span>
                                </p>
                                {meal.description && (
                                  <p className="text-xs text-gray-500 mt-1">{meal.description}</p>
                                )}
                              </div>
                              <div className="text-right">
                                <p className="text-sm font-medium text-white">
                                  {meal.calories} cal • P: {meal.protein}g • C: {meal.carbs}g • F: {meal.fat}g
                                </p>
                                {(meal.prepTime || meal.cookTime) && (
                                  <p className="text-xs text-gray-500">
                                    {meal.prepTime && `Prep: ${meal.prepTime}min`}
                                    {meal.cookTime && ` • Cook: ${meal.cookTime}min`}
                                    {meal.servings && ` • Serves: ${meal.servings}`}
                                  </p>
                                )}
                              </div>
                            </div>
                            
                            {meal.ingredients && meal.ingredients.length > 0 && (
                              <div className="mt-2">
                                <p className="text-xs font-medium text-gray-700">Ingredients:</p>
                                <ul className="text-xs text-gray-600 list-disc list-inside">
                                  {meal.ingredients.map((ingredient, i) => (
                                    <li key={ingredient.id || i}>
                                      {ingredient.amount} {ingredient.unit} {ingredient.name}
                                      {ingredient.notes && ` (${ingredient.notes})`}
                                    </li>
                                  ))}
                                </ul>
                              </div>
                            )}
                            
                            {meal.instructions && (
                              <div className="mt-2">
                                <p className="text-xs font-medium text-gray-700">Instructions:</p>
                                <p className="text-xs text-gray-600 whitespace-pre-line">{meal.instructions}</p>
                              </div>
                            )}
                            
                            {meal.notes && (
                              <div className="mt-1">
                                <p className="text-xs text-gray-500 italic">
                                  <span className="font-medium">Note:</span> {meal.notes}
                                </p>
                              </div>
                            )}
                          </div>
                        ))}
                      </div>
                      
                      {plan.notes && (
                        <div className="mt-4 pt-2 border-t border-gray-200">
                          <p className="text-xs font-medium text-gray-700">Additional Notes:</p>
                          <p className="text-xs text-gray-600 whitespace-pre-line">{plan.notes}</p>
                        </div>
                      )}
                      
                      <div className="mt-4 pt-4 border-t border-gray-200 flex justify-end space-x-3">
                        <button
                          type="button"
                          onClick={() => handleEdit(plan)}
                          className="inline-flex items-center px-3 py-1.5 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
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
                  )}
                </div>
              </li>
            ))}
          </ul>
        )}
        
        {/* Pagination */}
        {filteredNutritionPlans.length > itemsPerPage && (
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
                    {Math.min(indexOfLastItem, filteredNutritionPlans.length)}
                  </span>{' '}
                  of <span className="font-medium">{filteredNutritionPlans.length}</span> results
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
                          ? 'z-10 bg-brand-light-blue/20 border-brand-light-blue text-brand-light-blue'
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

      {/* Add/Edit Nutrition Plan Dialog */}
      {isDialogOpen && (
        <div className="fixed inset-0 bg-gray-500 bg-opacity-75 flex items-center justify-center p-4 z-50 overflow-y-auto">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow border border-gray-200 dark:border-gray-700-xl w-full max-w-4xl max-h-[90vh] overflow-y-auto">
            <div className="px-6 py-4 border-b border-gray-200">
              <div className="flex items-center justify-between">
                <h2 className="text-lg font-medium text-white">
                  {editingPlan ? 'Edit Nutrition Plan' : 'Create New Nutrition Plan'}
                </h2>
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingPlan(null)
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
                      Plan Title *
                    </label>
                    <div className="mt-1">
                      <input
                        type="text"
                        id="title"
                        {...register('title')}
                        className={`block w-full border ${
                          errors.title ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="e.g., High Protein Muscle Gain"
                      />
                    </div>
                    {errors.title && (
                      <p className="mt-1 text-sm text-red-600">{errors.title.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="goal" className="block text-sm font-medium text-gray-700">
                      Primary Goal *
                    </label>
                    <select
                      id="goal"
                      {...register('goal')}
                      className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                        errors.goal ? 'border-red-500' : 'border-gray-300'
                      } focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md`}
                    >
                      <option value="weight_loss">Weight Loss</option>
                      <option value="muscle_gain">Muscle Gain</option>
                      <option value="maintenance">Maintenance</option>
                      <option value="endurance">Endurance</option>
                      <option value="other">Other</option>
                    </select>
                    {errors.goal && (
                      <p className="mt-1 text-sm text-red-600">{errors.goal.message}</p>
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
                      rows={2}
                      {...register('description')}
                      className="shadow-sm focus:ring-brand-light-blue focus:border-brand-light-blue block w-full sm:text-sm border border-gray-300 rounded-md"
                      placeholder="Provide a brief description of this nutrition plan..."
                    />
                  </div>
                </div>
                
                <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
                  <div>
                    <label htmlFor="dailyCalories" className="block text-sm font-medium text-gray-700">
                      Daily Calories (kcal)
                    </label>
                    <div className="mt-1">
                      <input
                        type="number"
                        id="dailyCalories"
                        min="0"
                        step="1"
                        {...register('dailyCalories', { valueAsNumber: true })}
                        className={`block w-full border ${
                          errors.dailyCalories ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="e.g., 2000"
                      />
                    </div>
                    {errors.dailyCalories && (
                      <p className="mt-1 text-xs text-red-600">{errors.dailyCalories.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="protein" className="block text-sm font-medium text-gray-700">
                      Protein (g)
                    </label>
                    <div className="mt-1">
                      <input
                        type="number"
                        id="protein"
                        min="0"
                        step="1"
                        {...register('protein', { valueAsNumber: true })}
                        className={`block w-full border ${
                          errors.protein ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="e.g., 150"
                      />
                    </div>
                    {errors.protein && (
                      <p className="mt-1 text-xs text-red-600">{errors.protein.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="carbs" className="block text-sm font-medium text-gray-700">
                      Carbs (g)
                    </label>
                    <div className="mt-1">
                      <input
                        type="number"
                        id="carbs"
                        min="0"
                        step="1"
                        {...register('carbs', { valueAsNumber: true })}
                        className={`block w-full border ${
                          errors.carbs ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="e.g., 200"
                      />
                    </div>
                    {errors.carbs && (
                      <p className="mt-1 text-xs text-red-600">{errors.carbs.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="fat" className="block text-sm font-medium text-gray-700">
                      Fat (g)
                    </label>
                    <div className="mt-1">
                      <input
                        type="number"
                        id="fat"
                        min="0"
                        step="1"
                        {...register('fat', { valueAsNumber: true })}
                        className={`block w-full border ${
                          errors.fat ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="e.g., 60"
                      />
                    </div>
                    {errors.fat && (
                      <p className="mt-1 text-xs text-red-600">{errors.fat.message}</p>
                    )}
                  </div>
                </div>
                
                <div>
                  <div className="flex justify-between items-center">
                    <label className="block text-sm font-medium text-gray-700">
                      Meals *
                    </label>
                    <button
                      type="button"
                      onClick={addMeal}
                      className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-brand-light-blue bg-brand-light-blue/20 hover:bg-brand-light-blue/30 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                    >
                      <Plus className="h-3 w-3 mr-1" />
                      Add Meal
                    </button>
                  </div>
                  
                  <div className="mt-2 space-y-4">
                    {meals?.map((meal, mealIndex) => (
                      <div key={meal.id || mealIndex} className="border border-gray-200 rounded-md p-4">
                        <div className="flex justify-between items-start">
                          <h4 className="text-sm font-medium text-white">Meal {mealIndex + 1}</h4>
                          <button
                            type="button"
                            onClick={() => removeMeal(mealIndex)}
                            className="text-xs text-red-600 hover:text-red-800"
                          >
                            Remove Meal
                          </button>
                        </div>
                        
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-3">
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Meal Name *</label>
                            <input
                              type="text"
                              {...register(`meals.${mealIndex}.name` as const, { required: true })}
                              className={`mt-1 block w-full border ${
                                errors.meals?.[mealIndex]?.name ? 'border-red-500' : 'border-gray-300'
                              } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm`}
                              placeholder="e.g., Protein Oatmeal"
                            />
                            {errors.meals?.[mealIndex]?.name && (
                              <p className="mt-1 text-xs text-red-600">Meal name is required</p>
                            )}
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Meal Type *</label>
                            <select
                              {...register(`meals.${mealIndex}.type` as const, { required: true })}
                              className="mt-1 block w-full pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md"
                            >
                              {mealTypeOptions.map(option => (
                                <option key={option.value} value={option.value}>
                                  {option.label}
                                </option>
                              ))}
                            </select>
                          </div>
                        </div>
                        
                        <div className="mt-3">
                          <label className="block text-xs font-medium text-gray-700">Description</label>
                          <input
                            type="text"
                            {...register(`meals.${mealIndex}.description` as const)}
                            className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                            placeholder="Brief description of this meal"
                          />
                        </div>
                        
                        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mt-3">
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Calories</label>
                            <input
                              type="number"
                              min="0"
                              step="1"
                              {...register(`meals.${mealIndex}.calories` as const, { valueAsNumber: true })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 350"
                            />
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Protein (g)</label>
                            <input
                              type="number"
                              min="0"
                              step="0.1"
                              {...register(`meals.${mealIndex}.protein` as const, { valueAsNumber: true })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 25"
                            />
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Carbs (g)</label>
                            <input
                              type="number"
                              min="0"
                              step="0.1"
                              {...register(`meals.${mealIndex}.carbs` as const, { valueAsNumber: true })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 40"
                            />
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Fat (g)</label>
                            <input
                              type="number"
                              min="0"
                              step="0.1"
                              {...register(`meals.${mealIndex}.fat` as const, { valueAsNumber: true })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 12"
                            />
                          </div>
                        </div>
                        
                        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mt-3">
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Prep Time (min)</label>
                            <input
                              type="number"
                              min="0"
                              step="1"
                              {...register(`meals.${mealIndex}.prepTime` as const, { valueAsNumber: true })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 10"
                            />
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Cook Time (min)</label>
                            <input
                              type="number"
                              min="0"
                              step="1"
                              {...register(`meals.${mealIndex}.cookTime` as const, { valueAsNumber: true })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 20"
                            />
                          </div>
                          
                          <div>
                            <label className="block text-xs font-medium text-gray-700">Servings</label>
                            <input
                              type="number"
                              min="1"
                              step="1"
                              {...register(`meals.${mealIndex}.servings` as const, { valueAsNumber: true, min: 1 })}
                              className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                              placeholder="e.g., 2"
                            />
                          </div>
                        </div>
                        
                        <div className="mt-4">
                          <div className="flex justify-between items-center">
                            <label className="block text-xs font-medium text-gray-700">
                              Ingredients
                            </label>
                            <button
                              type="button"
                              onClick={() => addIngredient(mealIndex)}
                              className="text-xs text-brand-light-blue hover:text-brand-light-blue"
                            >
                              + Add Ingredient
                            </button>
                          </div>
                          
                          <div className="mt-2 space-y-2">
                            {meal.ingredients?.map((ingredient, ingIndex) => (
                              <div key={ingredient.id || ingIndex} className="grid grid-cols-1 md:grid-cols-12 gap-2 items-center">
                                <div className="md:col-span-5">
                                  <input
                                    type="text"
                                    {...register(`meals.${mealIndex}.ingredients.${ingIndex}.name` as const, { required: true })}
                                    className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                                    placeholder="Ingredient name"
                                  />
                                </div>
                                <div className="md:col-span-3">
                                  <input
                                    type="text"
                                    {...register(`meals.${mealIndex}.ingredients.${ingIndex}.amount` as const, { required: true })}
                                    className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                                    placeholder="Amount"
                                  />
                                </div>
                                <div className="md:col-span-3">
                                  <input
                                    type="text"
                                    {...register(`meals.${mealIndex}.ingredients.${ingIndex}.unit` as const)}
                                    className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                                    placeholder="Unit (e.g., cup, g, oz)"
                                  />
                                </div>
                                <div className="md:col-span-1 flex justify-end">
                                  <button
                                    type="button"
                                    onClick={() => removeIngredient(mealIndex, ingIndex)}
                                    className="text-red-500 hover:text-red-700"
                                  >
                                    <X className="h-5 w-5" />
                                  </button>
                                </div>
                              </div>
                            ))}
                          </div>
                        </div>
                        
                        <div className="mt-4">
                          <label className="block text-xs font-medium text-gray-700">Cooking Instructions</label>
                          <textarea
                            rows={3}
                            {...register(`meals.${mealIndex}.instructions` as const)}
                            className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                            placeholder="Step-by-step instructions for preparing this meal..."
                          />
                        </div>
                        
                        <div className="mt-3">
                          <label className="block text-xs font-medium text-gray-700">Notes</label>
                          <input
                            type="text"
                            {...register(`meals.${mealIndex}.notes` as const)}
                            className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                            placeholder="Any additional notes about this meal"
                          />
                        </div>
                      </div>
                    ))}
                    
                    {errors.meals?.root && (
                      <p className="mt-2 text-sm text-red-600">At least one meal is required</p>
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
                      className="shadow-sm focus:ring-brand-light-blue focus:border-brand-light-blue block w-full sm:text-sm border border-gray-300 rounded-md"
                      placeholder="Add any additional notes or instructions for this nutrition plan..."
                    />
                  </div>
                </div>
                
                <div className="flex items-center">
                  <input
                    id="status-active"
                    type="radio"
                    value="active"
                    {...register('status')}
                    className="h-4 w-4 text-brand-light-blue focus:ring-brand-light-blue border-gray-300"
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
                      className="h-4 w-4 text-brand-light-blue focus:ring-brand-light-blue border-gray-300"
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
                      className="h-4 w-4 text-brand-light-blue focus:ring-brand-light-blue border-gray-300"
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
                    setEditingPlan(null)
                    reset()
                  }}
                  className="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isProcessing}
                  className="ml-3 inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isProcessing ? (
                    <>
                      <Loader2 className="animate-spin -ml-1 mr-2 h-4 w-4 text-white" />
                      {editingPlan ? 'Saving...' : 'Creating...'}
                    </>
                  ) : editingPlan ? (
                    'Save Changes'
                  ) : (
                    'Create Nutrition Plan'
                  )}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
      </div>
    </div>
  )
}

