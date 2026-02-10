"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { membershipPlansApi } from "@/lib/services/api.service"
import { Plus, Edit, Trash2, ArrowUpDown, Search } from "lucide-react"

// Define the membership plan schema
const membershipPlanSchema = z.object({
  id: z.string().optional(),
  name: z.string().min(2, "Name must be at least 2 characters"),
  description: z.string().min(10, "Description must be at least 10 characters"),
  price: z.number().min(0, "Price must be a positive number"),
  duration: z.number().min(1, "Duration must be at least 1 month"),
  durationUnit: z.enum(["days", "months", "years"]),
  features: z.array(z.string()).min(1, "At least one feature is required"),
  isActive: z.boolean().default(true),
  maxEntriesPerDay: z.number().min(1, "At least 1 entry per day"),
  maxEntriesPerWeek: z.number().min(1, "At least 1 entry per week"),
  maxEntriesPerMonth: z.number().min(1, "At least 1 entry per month"),
  discount: z.number().min(0).max(100).default(0),
  isPopular: z.boolean().default(false),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
})

type MembershipPlan = z.infer<typeof membershipPlanSchema>

type SortConfig = {
  key: keyof MembershipPlan
  direction: 'asc' | 'desc'
}

export default function MembershipPlansPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [plans, setPlans] = useState<MembershipPlan[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingPlan, setEditingPlan] = useState<MembershipPlan | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [sortConfig, setSortConfig] = useState<SortConfig>({ key: 'name', direction: 'asc' })
  const [newFeature, setNewFeature] = useState("")

  const {
    register,
    handleSubmit,
    reset,
    setValue,
    watch,
    formState: { errors },
  } = useForm<MembershipPlan>({
    resolver: zodResolver(membershipPlanSchema),
    defaultValues: {
      name: "",
      description: "",
      price: 0,
      duration: 1,
      durationUnit: "months",
      features: [],
      isActive: true,
      maxEntriesPerDay: 1,
      maxEntriesPerWeek: 7,
      maxEntriesPerMonth: 30,
      discount: 0,
      isPopular: false,
    },
  })

  const features = watch("features") || []

  // Check authentication and admin status
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchPlans()
  }, [session, status, router])

  const fetchPlans = async () => {
    try {
      setIsLoading(true)
      const response = await membershipPlansApi.getAll()
      const plansData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      setPlans(plansData.map((p: any) => ({
        id: p.id || p._id,
        name: p.name,
        description: p.description,
        price: p.price,
        duration: p.duration,
        durationUnit: p.duration_unit || p.durationUnit,
        features: p.features || [],
        isActive: p.is_active !== undefined ? p.is_active : p.isActive,
        maxEntriesPerDay: p.max_entries_per_day || p.maxEntriesPerDay,
        maxEntriesPerWeek: p.max_entries_per_week || p.maxEntriesPerWeek,
        maxEntriesPerMonth: p.max_entries_per_month || p.maxEntriesPerMonth,
        discount: p.discount || 0,
        isPopular: p.is_popular !== undefined ? p.is_popular : p.isPopular,
        createdAt: p.created_at ? new Date(p.created_at) : new Date(),
        updatedAt: p.updated_at ? new Date(p.updated_at) : new Date(),
      })))
    } catch (error: any) {
      console.error('Error fetching plans:', error)
      toast.error(error?.response?.data?.message || 'Failed to fetch membership plans')
      setPlans([])
    } finally {
      setIsLoading(false)
    }
  }


  // Handle form submission
  const onSubmit = async (data: MembershipPlan) => {
    try {
      setIsLoading(true)
      
      if (editingPlan) {
        await membershipPlansApi.update(editingPlan.id!, data)
        const updatedPlan = { ...data, id: editingPlan.id, updatedAt: new Date() }
        setPlans(plans.map(plan => plan.id === editingPlan.id ? updatedPlan : plan))
        toast.success("Membership plan updated successfully")
      } else {
        const response = await membershipPlansApi.create(data)
        const newPlan = {
          ...data,
          id: (response as any).id || (response as any).data?.id || Date.now().toString(),
          createdAt: new Date(),
          updatedAt: new Date(),
        }
        setPlans([...plans, newPlan])
        toast.success("Membership plan created successfully")
      }
      
      // Reset form and close dialog
      reset()
      setEditingPlan(null)
      setIsDialogOpen(false)
    } catch (error: any) {
      console.error("Error saving membership plan:", error)
      toast.error(error?.response?.data?.message || "Failed to save membership plan")
    } finally {
      setIsLoading(false)
    }
  }

  // Handle edit plan
  const handleEdit = (plan: MembershipPlan) => {
    setEditingPlan(plan)
    Object.entries(plan).forEach(([key, value]) => {
      setValue(key as keyof MembershipPlan, value as any)
    })
    setIsDialogOpen(true)
  }

  // Handle delete plan
  const handleDelete = async (id: string) => {
    if (window.confirm("Are you sure you want to delete this plan?")) {
      try {
        setIsLoading(true)
        await membershipPlansApi.delete(id)
        setPlans(plans.filter(plan => plan.id !== id))
        toast.success("Membership plan deleted successfully")
      } catch (error: any) {
        console.error("Error deleting membership plan:", error)
        toast.error(error?.response?.data?.message || "Failed to delete membership plan")
      } finally {
        setIsLoading(false)
      }
    }
  }

  // Toggle plan status
  const togglePlanStatus = async (id: string) => {
    try {
      setIsLoading(true)
      const plan = plans.find(p => p.id === id)
      if (plan) {
        await membershipPlansApi.update(id, { isActive: !plan.isActive })
        setPlans(plans.map(plan => 
          plan.id === id ? { ...plan, isActive: !plan.isActive } : plan
        ))
        toast.success("Membership plan status updated")
      }
    } catch (error: any) {
      console.error("Error updating plan status:", error)
      toast.error(error?.response?.data?.message || "Failed to update plan status")
    } finally {
      setIsLoading(false)
    }
  }

  // Add a new feature to the list
  const addFeature = () => {
    if (newFeature.trim() && !features.includes(newFeature.trim())) {
      setValue("features", [...features, newFeature.trim()])
      setNewFeature("")
    }
  }

  // Remove a feature from the list
  const removeFeature = (featureToRemove: string) => {
    setValue(
      "features",
      features.filter((feature) => feature !== featureToRemove)
    )
  }

  // Handle sorting
  const requestSort = (key: keyof MembershipPlan) => {
    setSortConfig(prevConfig => ({
      key,
      direction: prevConfig.key === key && prevConfig.direction === 'asc' ? 'desc' : 'asc'
    }))
  }

  // Apply sorting and filtering
  const filteredAndSortedPlans = [...plans]
    .filter(plan => 
      plan.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      plan.description.toLowerCase().includes(searchTerm.toLowerCase()) ||
      plan.features.some(feature => 
        feature.toLowerCase().includes(searchTerm.toLowerCase())
      )
    )
    .sort((a, b) => {
      if (!sortConfig || !sortConfig.key) return 0
      const key = sortConfig.key
      const direction = sortConfig.direction
      const aVal = a[key as keyof typeof a]
      const bVal = b[key as keyof typeof b]
      if (aVal === undefined || bVal === undefined) return 0
      if (aVal < bVal) {
        return direction === 'asc' ? -1 : 1
      }
      if (aVal > bVal) {
        return direction === 'asc' ? 1 : -1
      }
      return 0
    })

  // Format price with currency
  const formatPrice = (price: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(price)
  }

  // Calculate effective price after discount
  const calculateEffectivePrice = (plan: MembershipPlan) => {
    return plan.price * (1 - plan.discount / 100)
  }

  // Format duration
  const formatDuration = (plan: MembershipPlan) => {
    if (plan.duration === 1) {
      return `1 ${plan.durationUnit.slice(0, -1)}` // Remove 's' for singular
    }
    return `${plan.duration} ${plan.durationUnit}`
  }

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin']
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
            Membership Plans
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-medium">
            Create and manage membership plans
          </p>
        </div>
        <button
          onClick={() => {
            reset()
            setEditingPlan(null)
            setIsDialogOpen(true)
          }}
          className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
          Add Plan
        </button>
      </div>

      {/* Search and filter */}
      <div className="glass-card-premium p-6">
        <div className="relative">
          <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
            <Search className="h-5 w-5 text-gray-400" />
          </div>
          <input
            type="text"
            placeholder="Search plans..."
            className="block w-full pl-12 pr-4 py-3 border-2 border-gray-200 rounded-xl leading-5 bg-white/50 backdrop-blur-sm placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
      </div>

      {/* Plans grid */}
      {isLoading ? (
        <div className="flex justify-center items-center h-64">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : filteredAndSortedPlans.length === 0 ? (
        <div className="text-center py-12">
          <p className="text-gray-500">No membership plans found</p>
          <button
            onClick={() => {
              reset()
              setEditingPlan(null)
              setIsDialogOpen(true)
            }}
            className="mt-4 text-brand-light-blue hover:text-brand-light-blue font-medium"
          >
            Create your first plan
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          {filteredAndSortedPlans.map((plan) => (
            <div
              key={plan.id}
              className={`bg-white rounded-lg shadow-md overflow-hidden border ${
                plan.isPopular ? 'border-2 border-yellow-400' : 'border-gray-200'
              }`}
            >
              {plan.isPopular && (
                <div className="bg-yellow-400 text-yellow-900 text-center py-1 text-sm font-medium">
                  MOST POPULAR
                </div>
              )}
              <div className="p-6">
                <div className="flex justify-between items-start">
                  <div>
                    <h3 className="text-xl font-bold text-white">{plan.name}</h3>
                    <p className="mt-1 text-sm text-gray-500">{plan.description}</p>
                  </div>
                  <div className="flex items-center">
                    <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                      {plan.isActive ? 'Active' : 'Inactive'}
                    </span>
                  </div>
                </div>

                <div className="mt-4">
                  <div className="flex items-baseline">
                    <span className="text-3xl font-extrabold">
                      {formatPrice(calculateEffectivePrice(plan))}
                    </span>
                    {plan.discount > 0 && (
                      <span className="ml-2 text-sm text-gray-500 line-through">
                        {formatPrice(plan.price)}
                      </span>
                    )}
                    <span className="ml-2 text-sm text-gray-500">
                      / {formatDuration(plan)}
                    </span>
                  </div>
                  {plan.discount > 0 && (
                    <span className="inline-block mt-1 px-2 py-0.5 text-xs font-medium bg-red-100 text-red-800 rounded-full">
                      Save {plan.discount}%
                    </span>
                  )}
                </div>

                <div className="mt-6">
                  <h4 className="text-sm font-medium text-white">Features:</h4>
                  <ul className="mt-2 space-y-2">
                    {plan.features.map((feature, index) => (
                      <li key={index} className="flex items-start">
                        <svg
                          className="h-5 w-5 text-green-500 mr-2"
                          fill="none"
                          viewBox="0 0 24 24"
                          stroke="currentColor"
                        >
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2}
                            d="M5 13l4 4L19 7"
                          />
                        </svg>
                        <span className="text-sm text-gray-600">{feature}</span>
                      </li>
                    ))}
                  </ul>
                </div>

                <div className="mt-6 grid grid-cols-3 gap-2 text-center text-xs text-gray-500">
                  <div className="bg-gray-50 p-2 rounded">
                    <div className="font-medium">{plan.maxEntriesPerDay}</div>
                    <div>per day</div>
                  </div>
                  <div className="bg-gray-50 p-2 rounded">
                    <div className="font-medium">{plan.maxEntriesPerWeek}</div>
                    <div>per week</div>
                  </div>
                  <div className="bg-gray-50 p-2 rounded">
                    <div className="font-medium">{plan.maxEntriesPerMonth}</div>
                    <div>per month</div>
                  </div>
                </div>

                <div className="mt-6 flex space-x-3">
                  <button
                    onClick={() => handleEdit(plan)}
                    className="flex-1 bg-white border border-gray-300 rounded-md py-2 px-4 text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue flex items-center justify-center gap-2"
                  >
                    <Edit size={16} />
                    Edit
                  </button>
                  <button
                    onClick={() => togglePlanStatus(plan.id!)}
                    className={`flex-1 border rounded-md py-2 px-4 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue ${
                      plan.isActive
                        ? 'bg-red-100 text-red-700 hover:bg-red-200 border-red-300'
                        : 'bg-green-100 text-green-700 hover:bg-green-200 border-green-300'
                    }`}
                  >
                    {plan.isActive ? 'Deactivate' : 'Activate'}
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Add/Edit Plan Dialog */}
      {isDialogOpen && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow border border-gray-200 dark:border-gray-700-xl w-full max-w-2xl max-h-[90vh] overflow-y-auto">
            <div className="p-6">
              <div className="flex justify-between items-center mb-4">
                <h2 className="text-xl font-bold text-white">
                  {editingPlan ? 'Edit Membership Plan' : 'Add New Membership Plan'}
                </h2>
                <button
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingPlan(null)
                    reset()
                  }}
                  className="text-gray-400 hover:text-gray-500"
                >
                  <span className="sr-only">Close</span>
                  <svg
                    className="h-6 w-6"
                    fill="none"
                    viewBox="0 0 24 24"
                    stroke="currentColor"
                  >
                    <path
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      strokeWidth={2}
                      d="M6 18L18 6M6 6l12 12"
                    />
                  </svg>
                </button>
              </div>

              <form onSubmit={handleSubmit(onSubmit)}>
                <div className="space-y-4 relative">
                  <div>
                    <label
                      htmlFor="name"
                      className="block text-sm font-medium text-gray-700"
                    >
                      Plan Name *
                    </label>
                    <input
                      type="text"
                      id="name"
                      {...register('name')}
                      className={`mt-1 block w-full border ${
                        errors.name ? 'border-red-500' : 'border-gray-300'
                      } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                      placeholder="e.g., Premium Membership"
                    />
                    {errors.name && (
                      <p className="mt-1 text-sm text-red-600">
                        {errors.name.message}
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
                      placeholder="Describe the plan benefits and features"
                    ></textarea>
                    {errors.description && (
                      <p className="mt-1 text-sm text-red-600">
                        {errors.description.message}
                      </p>
                    )}
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                    <div>
                      <label
                        htmlFor="price"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Price (INR) *
                      </label>
                      <div className="mt-1 relative rounded-md shadow-sm">
                        <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                          <span className="text-gray-500 sm:text-sm">₹</span>
                        </div>
                        <input
                          type="number"
                          id="price"
                          {...register('price', { valueAsNumber: true })}
                          className={`focus:ring-brand-light-blue focus:border-brand-light-blue block w-full pl-7 pr-12 sm:text-sm border ${
                            errors.price ? 'border-red-500' : 'border-gray-300'
                          } rounded-md py-2 px-3`}
                          placeholder="0.00"
                          step="1"
                          min="0"
                        />
                      </div>
                      {errors.price && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.price.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label
                        htmlFor="discount"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Discount (%)
                      </label>
                      <div className="mt-1 relative rounded-md shadow-sm">
                        <input
                          type="number"
                          id="discount"
                          {...register('discount', { valueAsNumber: true })}
                          className={`focus:ring-brand-light-blue focus:border-brand-light-blue block w-full sm:text-sm border ${
                            errors.discount ? 'border-red-500' : 'border-gray-300'
                          } rounded-md py-2 px-3`}
                          placeholder="0"
                          min="0"
                          max="100"
                        />
                        <div className="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none">
                          <span className="text-gray-500 sm:text-sm">%</span>
                        </div>
                      </div>
                      {errors.discount && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.discount.message}
                        </p>
                      )}
                    </div>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                    <div>
                      <label
                        htmlFor="duration"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Duration
                      </label>
                      <div className="mt-1 flex rounded-md shadow-sm">
                        <input
                          type="number"
                          id="duration"
                          {...register('duration', { valueAsNumber: true })}
                          className={`focus:ring-brand-light-blue focus:border-brand-light-blue block w-1/2 sm:text-sm border ${
                            errors.duration ? 'border-red-500' : 'border-gray-300'
                          } rounded-l-md py-2 px-3`}
                          placeholder="e.g., 1"
                          min="1"
                        />
                        <select
                          {...register('durationUnit')}
                          className="-ml-px relative inline-flex items-center px-4 py-2 border border-l-0 border-gray-300 bg-gray-50 text-gray-500 text-sm focus:outline-none focus:ring-1 focus:ring-brand-light-blue focus:border-brand-light-blue rounded-r-md"
                        >
                          <option value="days">Days</option>
                          <option value="months">Months</option>
                          <option value="years">Years</option>
                        </select>
                      </div>
                      {errors.duration && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.duration.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label className="block text-sm font-medium text-gray-700">
                        Status
                      </label>
                      <div className="mt-2 flex items-center">
                        <input
                          type="checkbox"
                          id="isActive"
                          {...register('isActive')}
                          className="h-4 w-4 text-brand-light-blue focus:ring-brand-light-blue border-gray-300 rounded"
                        />
                        <label
                          htmlFor="isActive"
                          className="ml-2 block text-sm text-gray-700"
                        >
                          Active
                        </label>

                        <div className="ml-6 flex items-center">
                          <input
                            type="checkbox"
                            id="isPopular"
                            {...register('isPopular')}
                            className="h-4 w-4 text-yellow-500 focus:ring-yellow-500 border-gray-300 rounded"
                          />
                          <label
                            htmlFor="isPopular"
                            className="ml-2 block text-sm text-gray-700"
                          >
                            Mark as Popular
                          </label>
                        </div>
                      </div>
                    </div>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
                    <div>
                      <label
                        htmlFor="maxEntriesPerDay"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Max Entries / Day
                      </label>
                      <input
                        type="number"
                        id="maxEntriesPerDay"
                        {...register('maxEntriesPerDay', { valueAsNumber: true })}
                        className={`mt-1 block w-full border ${
                          errors.maxEntriesPerDay ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        min="1"
                      />
                      {errors.maxEntriesPerDay && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.maxEntriesPerDay.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label
                        htmlFor="maxEntriesPerWeek"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Max Entries / Week
                      </label>
                      <input
                        type="number"
                        id="maxEntriesPerWeek"
                        {...register('maxEntriesPerWeek', { valueAsNumber: true })}
                        className={`mt-1 block w-full border ${
                          errors.maxEntriesPerWeek ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        min="1"
                      />
                      {errors.maxEntriesPerWeek && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.maxEntriesPerWeek.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label
                        htmlFor="maxEntriesPerMonth"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Max Entries / Month
                      </label>
                      <input
                        type="number"
                        id="maxEntriesPerMonth"
                        {...register('maxEntriesPerMonth', { valueAsNumber: true })}
                        className={`mt-1 block w-full border ${
                          errors.maxEntriesPerMonth ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        min="1"
                      />
                      {errors.maxEntriesPerMonth && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.maxEntriesPerMonth.message}
                        </p>
                      )}
                    </div>
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Features *
                    </label>
                    <div className="flex">
                      <input
                        type="text"
                        value={newFeature}
                        onChange={(e) => setNewFeature(e.target.value)}
                        onKeyDown={(e) => {
                          if (e.key === 'Enter') {
                            e.preventDefault()
                            addFeature()
                          }
                        }}
                        className="flex-1 min-w-0 block w-full px-3 py-2 rounded-l-md border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        placeholder="Add a feature"
                      />
                      <button
                        type="button"
                        onClick={addFeature}
                        className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-r-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                      >
                        Add
                      </button>
                    </div>
                    {errors.features && (
                      <p className="mt-1 text-sm text-red-600">
                        {errors.features.message}
                      </p>
                    )}
                    <div className="mt-2 flex flex-wrap gap-2">
                      {features.map((feature, index) => (
                        <span
                          key={index}
                          className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue/20 text-brand-light-blue"
                        >
                          {feature}
                          <button
                            type="button"
                            onClick={() => removeFeature(feature)}
                            className="ml-1.5 inline-flex items-center justify-center h-4 w-4 rounded-full text-brand-light-blue hover:bg-brand-light-blue/30 hover:text-brand-light-blue focus:outline-none focus:bg-brand-light-blue focus:text-white"
                          >
                            <span className="sr-only">Remove feature</span>
                            <svg
                              className="h-2 w-2"
                              stroke="currentColor"
                              fill="none"
                              viewBox="0 0 8 8"
                            >
                              <path
                                strokeLinecap="round"
                                strokeWidth="1.5"
                                d="M1 1l6 6m0-6L1 7"
                              />
                            </svg>
                          </button>
                        </span>
                      ))}
                    </div>
                  </div>
                </div>

                <div className="mt-6 flex justify-end space-x-3">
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
                        {editingPlan ? 'Updating...' : 'Creating...'}
                      </>
                    ) : editingPlan ? (
                      'Update Plan'
                    ) : (
                      'Create Plan'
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
