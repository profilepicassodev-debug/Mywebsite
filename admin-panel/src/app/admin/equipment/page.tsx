"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { equipmentApi } from "@/lib/services/api.service"
import { Plus, Edit, Trash2, Search, AlertCircle, CheckCircle2, Clock, XCircle } from "lucide-react"

// Define the equipment schema
const equipmentSchema = z.object({
  id: z.string().optional(),
  name: z.string().min(2, "Name must be at least 2 characters"),
  brand: z.string().min(1, "Brand is required"),
  model: z.string().min(1, "Model is required"),
  serialNumber: z.string().optional(),
  purchaseDate: z.string().or(z.date()).optional(),
  purchasePrice: z.number().min(0, "Price must be a positive number").optional(),
  location: z.string().min(1, "Location is required"),
  status: z.enum(["operational", "maintenance", "out_of_service"]).default("operational"),
  lastMaintenanceDate: z.string().or(z.date()).optional(),
  nextMaintenanceDate: z.string().or(z.date()).optional(),
  maintenanceNotes: z.string().optional(),
  warrantyExpiry: z.string().or(z.date()).optional(),
  image: z.string().optional(),
  qrCode: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
})

type Equipment = z.infer<typeof equipmentSchema>

type SortConfig = {
  key: keyof Equipment
  direction: 'asc' | 'desc'
}

export default function EquipmentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [equipment, setEquipment] = useState<Equipment[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingEquipment, setEditingEquipment] = useState<Equipment | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [statusFilter, setStatusFilter] = useState<string>("all")
  const [sortConfig, setSortConfig] = useState<SortConfig>({ key: 'name', direction: 'asc' })
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [equipmentToDelete, setEquipmentToDelete] = useState<string | null>(null)
  const [maintenanceDialogOpen, setMaintenanceDialogOpen] = useState(false)
  const [selectedEquipment, setSelectedEquipment] = useState<Equipment | null>(null)
  const [maintenanceForm, setMaintenanceForm] = useState<{
    date: string;
    notes: string;
    status: "operational" | "maintenance" | "out_of_service";
  }>({
    date: new Date().toISOString().split('T')[0],
    notes: "",
    status: "operational",
  })

  const {
    register,
    handleSubmit,
    reset,
    setValue,
    watch,
    formState: { errors },
  } = useForm<Equipment>({
    resolver: zodResolver(equipmentSchema),
    defaultValues: {
      name: "",
      brand: "",
      model: "",
      status: "operational",
      location: "Main Gym Area",
    },
  })

  // Check authentication and admin status
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'maintenance']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchEquipment()
  }, [session, status, router, statusFilter])

  const fetchEquipment = async () => {
    try {
      setIsLoading(true)
      const response = await equipmentApi.getAll({
        status: statusFilter !== "all" ? statusFilter : undefined,
        search: searchTerm || undefined,
      })

      const equipmentData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      setEquipment(equipmentData.map((e: any) => ({
        id: e.id || e._id,
        name: e.name,
        brand: e.brand,
        model: e.model,
        serialNumber: e.serial_number || e.serialNumber,
        purchaseDate: e.purchase_date || e.purchaseDate,
        purchasePrice: e.purchase_price || e.purchasePrice,
        location: e.location,
        status: e.status,
        lastMaintenanceDate: e.last_maintenance_date || e.lastMaintenanceDate,
        nextMaintenanceDate: e.next_maintenance_date || e.nextMaintenanceDate,
        maintenanceNotes: e.maintenance_notes || e.maintenanceNotes,
        warrantyExpiry: e.warranty_expiry || e.warrantyExpiry,
        image: e.image || e.image_url,
        qrCode: e.qr_code || e.qrCode,
        createdAt: e.created_at ? new Date(e.created_at) : new Date(),
        updatedAt: e.updated_at ? new Date(e.updated_at) : new Date(),
      })))
    } catch (error: any) {
      console.error("Error fetching equipment:", error)
      toast.error(error?.response?.data?.message || "Failed to load equipment")
      setEquipment([])
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'maintenance']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchEquipment()
  }, [session, status, router, statusFilter])

  // Handle form submission
  const onSubmit = async (data: Equipment) => {
    try {
      setIsLoading(true)
      
      if (editingEquipment) {
        await equipmentApi.update(editingEquipment.id!, data)
        const updatedEquipment = { 
          ...data, 
          id: editingEquipment.id, 
          updatedAt: new Date(),
          createdAt: editingEquipment.createdAt || new Date()
        }
        setEquipment(equipment.map(eq => eq.id === editingEquipment.id ? updatedEquipment : eq))
        toast.success("Equipment updated successfully")
      } else {
        const response = await equipmentApi.create({
          ...data,
          qrCode: `EQ-${Math.floor(10000 + Math.random() * 90000)}`,
        })
        const newEquipment = {
          ...data,
          id: response.id || response.data?.id || Date.now().toString(),
          createdAt: new Date(),
          updatedAt: new Date(),
          qrCode: `EQ-${Math.floor(10000 + Math.random() * 90000)}`,
        }
        setEquipment([...equipment, newEquipment])
        toast.success("Equipment added successfully")
      }
      
      // Reset form and close dialog
      reset()
      setEditingEquipment(null)
      setIsDialogOpen(false)
    } catch (error: any) {
      console.error("Error saving equipment:", error)
      toast.error(error?.response?.data?.message || "Failed to save equipment")
    } finally {
      setIsLoading(false)
    }
  }

  // Handle edit equipment
  const handleEdit = (eq: Equipment) => {
    setEditingEquipment(eq)
    Object.entries(eq).forEach(([key, value]) => {
      setValue(key as keyof Equipment, value as any)
    })
    setIsDialogOpen(true)
  }

  // Handle delete equipment
  const handleDelete = async (id: string) => {
    setEquipmentToDelete(id)
    setDeleteDialogOpen(true)
  }

  // Confirm delete
  const confirmDelete = async () => {
    if (equipmentToDelete) {
      try {
        setIsLoading(true)
        await equipmentApi.delete(equipmentToDelete)
        setEquipment(equipment.filter(eq => eq.id !== equipmentToDelete))
        toast.success("Equipment deleted successfully")
      } catch (error: any) {
        console.error("Error deleting equipment:", error)
        toast.error(error?.response?.data?.message || "Failed to delete equipment")
      } finally {
        setDeleteDialogOpen(false)
        setEquipmentToDelete(null)
        setIsLoading(false)
      }
    }
  }

  // Open maintenance dialog
  const openMaintenanceDialog = (eq: Equipment) => {
    setSelectedEquipment(eq)
    setMaintenanceForm({
      date: new Date().toISOString().split('T')[0],
      notes: "",
      status: "operational" as const,
    })
    setMaintenanceDialogOpen(true)
  }

  // Handle maintenance form submission
  const handleMaintenanceSubmit = () => {
    if (!selectedEquipment) return
    
    try {
      setIsLoading(true)
      const updatedEquipment = {
        ...selectedEquipment,
        status: maintenanceForm.status,
        lastMaintenanceDate: maintenanceForm.date,
        nextMaintenanceDate: new Date(
          new Date(maintenanceForm.date).setMonth(
            new Date(maintenanceForm.date).getMonth() + 3
          )
        ).toISOString().split('T')[0],
        maintenanceNotes: maintenanceForm.notes,
        updatedAt: new Date(),
      }
      
      setEquipment(equipment.map(eq => 
        eq.id === selectedEquipment.id ? updatedEquipment : eq
      ))
      
      toast.success("Maintenance record updated successfully")
      setMaintenanceDialogOpen(false)
    } catch (error) {
      console.error("Error updating maintenance record:", error)
      toast.error("Failed to update maintenance record")
    } finally {
      setIsLoading(false)
    }
  }

  // Handle sorting
  const requestSort = (key: keyof Equipment) => {
    setSortConfig(prevConfig => ({
      key,
      direction: prevConfig.key === key && prevConfig.direction === 'asc' ? 'desc' : 'asc'
    }))
  }

  // Apply sorting and filtering
  const filteredAndSortedEquipment = [...equipment]
    .filter(eq => {
      const matchesSearch = 
        eq.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        eq.brand.toLowerCase().includes(searchTerm.toLowerCase()) ||
        eq.model.toLowerCase().includes(searchTerm.toLowerCase()) ||
        eq.serialNumber?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        eq.location.toLowerCase().includes(searchTerm.toLowerCase())
      
      const matchesStatus = statusFilter === "all" || eq.status === statusFilter
      
      return matchesSearch && matchesStatus
    })
    .sort((a, b) => {
      let aValue = a[sortConfig.key]
      let bValue = b[sortConfig.key]
      
      // Handle dates and undefined values
      if (aValue instanceof Date) aValue = aValue.getTime()
      if (bValue instanceof Date) bValue = bValue.getTime()
      if (aValue === undefined) aValue = ""
      if (bValue === undefined) bValue = ""
      
      if (aValue < bValue) {
        return sortConfig.direction === 'asc' ? -1 : 1
      }
      if (aValue > bValue) {
        return sortConfig.direction === 'asc' ? 1 : -1
      }
      return 0
    })

  // Get status badge
  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'operational':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
            <CheckCircle2 className="h-3.5 w-3.5 mr-1" />
            Operational
          </span>
        )
      case 'maintenance':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
            <Clock className="h-3.5 w-3.5 mr-1" />
            Maintenance
          </span>
        )
      case 'out_of_service':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
            <XCircle className="h-3.5 w-3.5 mr-1" />
            Out of Service
          </span>
        )
      default:
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
            <AlertCircle className="h-3.5 w-3.5 mr-1" />
            Unknown
          </span>
        )
    }
  }

  // Format date
  const formatDate = (dateString: string | Date | undefined) => {
    if (!dateString) return 'N/A'
    
    const date = new Date(dateString)
    return date.toLocaleDateString('en-IN', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    })
  }

  // Format currency
  const formatCurrency = (amount: number | undefined) => {
    if (amount === undefined) return 'N/A'
    
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0,
    }).format(amount)
  }

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin', 'maintenance']
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
            Gym Equipment
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-medium">
            Manage all gym equipment and maintenance
          </p>
        </div>
        <button
          onClick={() => {
            reset()
            setEditingEquipment(null)
            setIsDialogOpen(true)
          }}
          className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
          Add Equipment
        </button>
      </div>

      {/* Search and filter */}
      <div className="glass-card-premium p-8">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none z-10">
              <Search className="h-5 w-5 text-gray-400" />
            </div>
            <input
              type="text"
              placeholder="Search equipment..."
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
              <option value="operational">Operational</option>
              <option value="maintenance">Under Maintenance</option>
              <option value="out_of_service">Out of Service</option>
            </select>
          </div>
          
          <div className="flex items-end">
            <button
              onClick={() => {
                setSearchTerm("")
                setStatusFilter("all")
              }}
              className="w-full btn-glass-premium h-12"
            >
              Clear Filters
            </button>
          </div>
        </div>
      </div>

      {/* Equipment summary cards */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider mb-4">Total Equipment</p>
            <div className="stat-number">{equipment.length}</div>
          </div>
        </div>
        
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider mb-4">Operational</p>
            <div className="stat-number text-[#10B981]">
              {equipment.filter(eq => eq.status === 'operational').length}
            </div>
          </div>
        </div>
        
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider mb-4">Under Maintenance</p>
            <div className="stat-number text-[#F59E0B]">
              {equipment.filter(eq => eq.status === 'maintenance').length}
            </div>
          </div>
        </div>
        
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider mb-4">Out of Service</p>
            <div className="stat-number text-[#EF4444]">
              {equipment.filter(eq => eq.status === 'out_of_service').length}
            </div>
          </div>
        </div>
      </div>

      {/* Equipment table */}
      <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 overflow-hidden sm:rounded-lg">
        <div className="overflow-x-auto">
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-50">
              <tr>
                <th
                  scope="col"
                  className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer"
                  onClick={() => requestSort('name')}
                >
                  <div className="flex items-center">
                    Name
                    {sortConfig.key === 'name' && (
                      <span className="ml-1">
                        {sortConfig.direction === 'asc' ? '↑' : '↓'}
                      </span>
                    )}
                  </div>
                </th>
                <th
                  scope="col"
                  className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                >
                  Brand/Model
                </th>
                <th
                  scope="col"
                  className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                >
                  Location
                </th>
                <th
                  scope="col"
                  className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer"
                  onClick={() => requestSort('status')}
                >
                  <div className="flex items-center">
                    Status
                    {sortConfig.key === 'status' && (
                      <span className="ml-1">
                        {sortConfig.direction === 'asc' ? '↑' : '↓'}
                      </span>
                    )}
                  </div>
                </th>
                <th
                  scope="col"
                  className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                >
                  Last Maintenance
                </th>
                <th scope="col" className="relative px-6 py-3">
                  <span className="sr-only">Actions</span>
                </th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {isLoading ? (
                <tr>
                  <td colSpan={6} className="px-6 py-4 text-center">
                    <div className="flex justify-center">
                      <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue"></div>
                    </div>
                  </td>
                </tr>
              ) : filteredAndSortedEquipment.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-4 text-center text-gray-500">
                    No equipment found. Try adjusting your search or add a new equipment.
                  </td>
                </tr>
              ) : (
                filteredAndSortedEquipment.map((eq) => (
                  <tr key={eq.id} className="hover:bg-gray-50">
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="flex items-center">
                        <div className="flex-shrink-0 h-10 w-10 rounded-md bg-gray-200 flex items-center justify-center">
                          {eq.image ? (
                            <img
                              className="h-10 w-10 rounded-md object-cover"
                              src={eq.image}
                              alt={eq.name}
                            />
                          ) : (
                            <div className="text-gray-400">
                              <svg
                                className="h-6 w-6"
                                fill="none"
                                viewBox="0 0 24 24"
                                stroke="currentColor"
                              >
                                <path
                                  strokeLinecap="round"
                                  strokeLinejoin="round"
                                  strokeWidth={1.5}
                                  d="M4 5a1 1 0 011-1h14a1 1 0 011 1v14a1 1 0 01-1 1H5a1 1 0 01-1-1V5z"
                                />
                              </svg>
                            </div>
                          )}
                        </div>
                        <div className="ml-4">
                          <div className="text-sm font-medium text-white">{eq.name}</div>
                          <div className="text-xs text-gray-500">SN: {eq.serialNumber || 'N/A'}</div>
                        </div>
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="text-sm text-white">{eq.brand}</div>
                      <div className="text-xs text-gray-500">{eq.model}</div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="text-sm text-white">{eq.location}</div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      {getStatusBadge(eq.status)}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                      {eq.lastMaintenanceDate ? formatDate(eq.lastMaintenanceDate) : 'N/A'}
                      {eq.nextMaintenanceDate && (
                        <div className="text-xs mt-1">
                          <span className="text-gray-500">Next: </span>
                          <span className={new Date(eq.nextMaintenanceDate) < new Date() ? 'text-red-600 font-medium' : ''}>
                            {formatDate(eq.nextMaintenanceDate)}
                          </span>
                        </div>
                      )}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                      <div className="flex space-x-2 justify-end">
                        <button
                          onClick={() => openMaintenanceDialog(eq)}
                          className="text-yellow-600 hover:text-yellow-900"
                          title="Maintenance"
                        >
                          <svg
                            className="h-5 w-5"
                            fill="none"
                            viewBox="0 0 24 24"
                            stroke="currentColor"
                          >
                            <path
                              strokeLinecap="round"
                              strokeLinejoin="round"
                              strokeWidth={1.5}
                              d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"
                            />
                          </svg>
                        </button>
                        <button
                          onClick={() => handleEdit(eq)}
                          className="text-brand-light-blue hover:text-brand-light-blue/80"
                          title="Edit"
                        >
                          <Edit className="h-5 w-5" />
                        </button>
                        <button
                          onClick={() => handleDelete(eq.id!)}
                          className="text-red-600 hover:text-red-900"
                          title="Delete"
                        >
                          <Trash2 className="h-5 w-5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Add/Edit Equipment Dialog */}
      {isDialogOpen && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow-xl w-full max-w-4xl max-h-[90vh] overflow-y-auto border border-gray-200 dark:border-gray-700">
            <div className="p-6">
              <div className="flex justify-between items-center mb-4">
                <h2 className="text-xl font-bold text-white">
                  {editingEquipment ? 'Edit Equipment' : 'Add New Equipment'}
                </h2>
                <button
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingEquipment(null)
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
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-4 relative">
                    <div>
                      <label
                        htmlFor="name"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Equipment Name *
                      </label>
                      <input
                        type="text"
                        id="name"
                        {...register('name')}
                        className={`mt-1 block w-full border ${
                          errors.name ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="e.g., Treadmill Pro 2000"
                      />
                      {errors.name && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.name.message}
                        </p>
                      )}
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="brand"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Brand *
                        </label>
                        <input
                          type="text"
                          id="brand"
                          {...register('brand')}
                          className={`mt-1 block w-full border ${
                            errors.brand ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                          placeholder="e.g., FitnessPlus"
                        />
                        {errors.brand && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.brand.message}
                          </p>
                        )}
                      </div>

                      <div>
                        <label
                          htmlFor="model"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Model *
                        </label>
                        <input
                          type="text"
                          id="model"
                          {...register('model')}
                          className={`mt-1 block w-full border ${
                            errors.model ? 'border-red-500' : 'border-gray-300'
                          } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                          placeholder="e.g., TP-2000"
                        />
                        {errors.model && (
                          <p className="mt-1 text-sm text-red-600">
                            {errors.model.message}
                          </p>
                        )}
                      </div>
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="serialNumber"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Serial Number
                        </label>
                        <input
                          type="text"
                          id="serialNumber"
                          {...register('serialNumber')}
                          className={`mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                          placeholder="e.g., TP2000-12345"
                        />
                      </div>

                      <div>
                        <label
                          htmlFor="purchaseDate"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Purchase Date
                        </label>
                        <input
                          type="date"
                          id="purchaseDate"
                          {...register('purchaseDate')}
                          className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        />
                      </div>
                    </div>

                    <div>
                      <label
                        htmlFor="purchasePrice"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Purchase Price (₹)
                      </label>
                      <div className="mt-1 relative rounded-md shadow-sm">
                        <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                          <span className="text-gray-500 sm:text-sm">₹</span>
                        </div>
                        <input
                          type="number"
                          id="purchasePrice"
                          {...register('purchasePrice', { valueAsNumber: true })}
                          className="focus:ring-brand-light-blue focus:border-brand-light-blue block w-full pl-7 pr-12 sm:text-sm border-gray-300 rounded-md"
                          placeholder="0.00"
                          min="0"
                          step="1"
                        />
                      </div>
                    </div>

                    <div>
                      <label
                        htmlFor="warrantyExpiry"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Warranty Expiry
                      </label>
                      <input
                        type="date"
                        id="warrantyExpiry"
                        {...register('warrantyExpiry')}
                        className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                      />
                    </div>
                  </div>

                  <div className="space-y-4 relative">
                    <div>
                      <label
                        htmlFor="location"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Location *
                      </label>
                      <select
                        id="location"
                        {...register('location')}
                        className={`mt-1 block w-full border ${
                          errors.location ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                      >
                        <option value="Main Gym Area">Main Gym Area</option>
                        <option value="Cardio Zone">Cardio Zone</option>
                        <option value="Strength Training Area">Strength Training Area</option>
                        <option value="Free Weights Area">Free Weights Area</option>
                        <option value="Functional Training Zone">Functional Training Zone</option>
                        <option value="Group Exercise Studio">Group Exercise Studio</option>
                        <option value="Locker Room">Locker Room</option>
                        <option value="Reception">Reception</option>
                        <option value="Other">Other</option>
                      </select>
                      {errors.location && (
                        <p className="mt-1 text-sm text-red-600">
                          {errors.location.message}
                        </p>
                      )}
                    </div>

                    <div>
                      <label className="block text-sm font-medium text-gray-700">
                        Status
                      </label>
                      <div className="mt-1 space-y-2">
                        <label className="inline-flex items-center">
                          <input
                            type="radio"
                            className="form-radio h-4 w-4 text-green-600"
                            value="operational"
                            {...register('status')}
                          />
                          <span className="ml-2 text-sm text-gray-700">Operational</span>
                        </label>
                        <label className="inline-flex items-center ml-4">
                          <input
                            type="radio"
                            className="form-radio h-4 w-4 text-yellow-500"
                            value="maintenance"
                            {...register('status')}
                          />
                          <span className="ml-2 text-sm text-gray-700">Under Maintenance</span>
                        </label>
                        <label className="inline-flex items-center">
                          <input
                            type="radio"
                            className="form-radio h-4 w-4 text-red-600"
                            value="out_of_service"
                            {...register('status')}
                          />
                          <span className="ml-2 text-sm text-gray-700">Out of Service</span>
                        </label>
                      </div>
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label
                          htmlFor="lastMaintenanceDate"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Last Maintenance
                        </label>
                        <input
                          type="date"
                          id="lastMaintenanceDate"
                          {...register('lastMaintenanceDate')}
                          className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        />
                      </div>

                      <div>
                        <label
                          htmlFor="nextMaintenanceDate"
                          className="block text-sm font-medium text-gray-700"
                        >
                          Next Maintenance
                        </label>
                        <input
                          type="date"
                          id="nextMaintenanceDate"
                          {...register('nextMaintenanceDate')}
                          className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        />
                      </div>
                    </div>

                    <div>
                      <label
                        htmlFor="maintenanceNotes"
                        className="block text-sm font-medium text-gray-700"
                      >
                        Maintenance Notes
                      </label>
                      <textarea
                        id="maintenanceNotes"
                        {...register('maintenanceNotes')}
                        rows={3}
                        className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        placeholder="Any maintenance notes or issues..."
                      ></textarea>
                    </div>

                    <div>
                      <label className="block text-sm font-medium text-gray-700">
                        Equipment Image
                      </label>
                      <div className="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-md">
                        <div className="space-y-1 text-center">
                          <svg
                            className="mx-auto h-12 w-12 text-gray-400"
                            stroke="currentColor"
                            fill="none"
                            viewBox="0 0 48 48"
                            aria-hidden="true"
                          >
                            <path
                              d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02"
                              strokeWidth={2}
                              strokeLinecap="round"
                              strokeLinejoin="round"
                            />
                          </svg>
                          <div className="flex text-sm text-gray-600">
                            <label
                              htmlFor="file-upload"
                              className="relative cursor-pointer bg-white rounded-md font-medium text-brand-light-blue hover:text-brand-light-blue/80 focus-within:outline-none focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-brand-light-blue"
                            >
                              <span>Upload an image</span>
                              <input
                                id="file-upload"
                                name="file-upload"
                                type="file"
                                className="sr-only"
                                accept="image/*"
                                onChange={(e) => {
                                  const file = e.target.files?.[0]
                                  if (file) {
                                    const reader = new FileReader()
                                    reader.onloadend = () => {
                                      setValue('image', reader.result as string)
                                    }
                                    reader.readAsDataURL(file)
                                  }
                                }}
                              />
                            </label>
                            <p className="pl-1">or drag and drop</p>
                          </div>
                          <p className="text-xs text-gray-500">
                            PNG, JPG, GIF up to 5MB
                          </p>
                        </div>
                      </div>
                      {watch('image') && (
                        <div className="mt-2 flex items-center">
                          <img
                            src={watch('image')}
                            alt="Preview"
                            className="h-16 w-16 object-cover rounded-md"
                          />
                          <button
                            type="button"
                            onClick={() => setValue('image', '')}
                            className="ml-2 text-red-600 hover:text-red-800 text-sm"
                          >
                            Remove
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                </div>

                <div className="mt-6 flex justify-end space-x-3">
                  <button
                    type="button"
                    onClick={() => {
                      setIsDialogOpen(false)
                      setEditingEquipment(null)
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
                        {editingEquipment ? 'Saving...' : 'Creating...'}
                      </>
                    ) : editingEquipment ? (
                      'Save Changes'
                    ) : (
                      'Add Equipment'
                    )}
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Maintenance Dialog */}
      {maintenanceDialogOpen && selectedEquipment && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow-xl w-full max-w-md border border-gray-200 dark:border-gray-700">
            <div className="p-6">
              <div className="flex justify-between items-center mb-4">
                <h2 className="text-xl font-bold text-white">Update Maintenance</h2>
                <button
                  onClick={() => setMaintenanceDialogOpen(false)}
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

              <div className="space-y-4 relative">
                <div>
                  <h3 className="text-lg font-semibold text-white">{selectedEquipment.name}</h3>
                  <p className="text-sm text-gray-500">{selectedEquipment.brand} {selectedEquipment.model}</p>
                </div>

                <div>
                  <label
                    htmlFor="maintenance-date"
                    className="block text-sm font-medium text-gray-700"
                  >
                    Maintenance Date
                  </label>
                  <input
                    type="date"
                    id="maintenance-date"
                    value={maintenanceForm.date}
                    onChange={(e) =>
                      setMaintenanceForm({ ...maintenanceForm, date: e.target.value })
                    }
                    className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Status
                  </label>
                  <div className="space-y-2">
                    <label className="inline-flex items-center">
                      <input
                        type="radio"
                        className="form-radio h-4 w-4 text-green-600"
                        checked={maintenanceForm.status === 'operational'}
                        onChange={() =>
                          setMaintenanceForm({ ...maintenanceForm, status: 'operational' })
                        }
                      />
                      <span className="ml-2 text-sm text-gray-700">Operational</span>
                    </label>
                    <label className="inline-flex items-center ml-4">
                      <input
                        type="radio"
                        className="form-radio h-4 w-4 text-yellow-500"
                        checked={maintenanceForm.status === 'maintenance'}
                        onChange={() =>
                          setMaintenanceForm({ ...maintenanceForm, status: 'maintenance' })
                        }
                      />
                      <span className="ml-2 text-sm text-gray-700">Under Maintenance</span>
                    </label>
                    <label className="inline-flex items-center">
                      <input
                        type="radio"
                        className="form-radio h-4 w-4 text-red-600"
                        checked={maintenanceForm.status === 'out_of_service'}
                        onChange={() =>
                          setMaintenanceForm({ ...maintenanceForm, status: 'out_of_service' })
                        }
                      />
                      <span className="ml-2 text-sm text-gray-700">Out of Service</span>
                    </label>
                  </div>
                </div>

                <div>
                  <label
                    htmlFor="maintenance-notes"
                    className="block text-sm font-medium text-gray-700"
                  >
                    Notes
                  </label>
                  <textarea
                    id="maintenance-notes"
                    rows={3}
                    value={maintenanceForm.notes}
                    onChange={(e) =>
                      setMaintenanceForm({ ...maintenanceForm, notes: e.target.value })
                    }
                    className="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                    placeholder="Describe the maintenance performed or issues found..."
                  ></textarea>
                </div>
              </div>

              <div className="mt-6 flex justify-end space-x-3">
                <button
                  type="button"
                  onClick={() => setMaintenanceDialogOpen(false)}
                  className="bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                >
                  Cancel
                </button>
                <button
                  type="button"
                  onClick={handleMaintenanceSubmit}
                  disabled={isLoading}
                  className="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isLoading ? 'Saving...' : 'Save Maintenance'}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Delete Confirmation Dialog */}
      {deleteDialogOpen && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow-xl w-full max-w-md border border-gray-200 dark:border-gray-700">
            <div className="p-6">
              <div className="flex items-start">
                <div className="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-red-100 sm:mx-0 sm:h-10 sm:w-10">
                  <Trash2 className="h-6 w-6 text-red-600" aria-hidden="true" />
                </div>
                <div className="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left">
                  <h3 className="text-lg leading-6 font-medium text-white">
                    Delete Equipment
                  </h3>
                  <div className="mt-2">
                    <p className="text-sm text-gray-500">
                      Are you sure you want to delete this equipment? This action cannot be
                      undone.
                    </p>
                  </div>
                </div>
              </div>
              <div className="mt-5 sm:mt-4 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-red-600 text-base font-medium text-white hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={confirmDelete}
                >
                  Delete
                </button>
                <button
                  type="button"
                  className="mt-3 w-full inline-flex justify-center rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-base font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue sm:mt-0 sm:w-auto sm:text-sm"
                  onClick={() => {
                    setDeleteDialogOpen(false)
                    setEquipmentToDelete(null)
                  }}
                >
                  Cancel
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

