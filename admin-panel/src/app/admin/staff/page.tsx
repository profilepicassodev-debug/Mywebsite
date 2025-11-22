"use client"

import { useState, useEffect, useCallback } from 'react';
import { useRouter } from "next/navigation"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { format as formatDate, parseISO } from 'date-fns'
import { staffApi } from "@/lib/services/api.service"
import { useSession } from "next-auth/react"

// UI Components
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { Checkbox } from "@/components/ui/checkbox"
import { Label } from "@/components/ui/label"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table"
import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"

// Icons
import { 
  Plus, 
  Edit, 
  Trash2, 
  Search, 
  ChevronDown, 
  ChevronLeft, 
  ChevronRight, 
  Loader2,
  User,
  Mail,
  Phone,
  Calendar,
  Clock,
  Check,
  X,
  UserPlus,
  Shield,
  UserCog,
  UserCheck,
  MoreVertical,
  Filter as FilterIcon,
  CalendarDays,
  Clock3,
  Dumbbell,
  Utensils,
  BadgeDollarSign,
  Settings
} from "lucide-react"

// Import shared types
import { StaffMember, StaffRole, StaffStatus, CreateStaffDto, UpdateStaffDto } from '@/types/staff';

// Form Schema
const staffSchema = z.object({
  id: z.string().optional(),
  name: z.string().min(2, { message: "Name must be at least 2 characters." }),
  email: z.string().email({ message: "Please enter a valid email." }),
  phone: z.string().min(10, { message: "Please enter a valid phone number." }),
  role: z.enum(['admin', 'trainer', 'front_desk', 'nutritionist', 'cafe', 'accountant', 'pt_manager', 'maintenance'] as const),
  status: z.enum(['active', 'inactive', 'on_leave', 'terminated'] as const).default('active'),
  sendCredentials: z.boolean().default(true),
  dateOfBirth: z.string().optional(),
  address: z.string().optional(),
  emergencyContact: z.string().optional(),
  emergencyPhone: z.string().optional(),
  permissions: z.array(z.string()).default([]),
  notes: z.string().optional(),
  profileImage: z.string().optional(),
  lastActive: z.string().optional(),
  authUid: z.string().optional(),
  joinDate: z.string().optional(),
  hireDate: z.string().min(1, "Hire date is required"),
  createdAt: z.string().optional(),
  updatedAt: z.string().optional()
}).refine(data => data.phone ? data.phone.length >= 10 : true, {
  message: "Phone number must be at least 10 characters",
  path: ["phone"]
});

// Define form data type with all required fields
type StaffFormData = Omit<z.infer<typeof staffSchema>, 'id' | 'createdAt' | 'updatedAt'> & {
  id?: string;
  sendCredentials: boolean;
  hireDate: string;
  joinDate?: string;
  role: StaffRole;
  status: StaffStatus;
};

// UI Configuration
const roleConfig: Record<StaffRole, { label: string; color: string; icon: JSX.Element }> = {
  admin: { 
    label: 'Administrator', 
    color: 'bg-purple-100 text-purple-800',
    icon: <Shield className="h-4 w-4" />
  },
  trainer: { 
    label: 'Trainer', 
    color: 'bg-blue-100 text-blue-800',
    icon: <Dumbbell className="h-4 w-4" />
  },
  front_desk: { 
    label: 'Front Desk', 
    color: 'bg-green-100 text-green-800',
    icon: <UserCheck className="h-4 w-4" />
  },
  nutritionist: { 
    label: 'Nutritionist', 
    color: 'bg-yellow-100 text-yellow-800',
    icon: <Utensils className="h-4 w-4" />
  },
  cafe: {
    label: 'Cafe Staff',
    color: 'bg-amber-100 text-amber-800',
    icon: <Utensils className="h-4 w-4" />
  },
  accountant: {
    label: 'Accountant',
    color: 'bg-emerald-100 text-emerald-800',
    icon: <BadgeDollarSign className="h-4 w-4" />
  },
  pt_manager: {
    label: 'PT Manager',
    color: 'bg-indigo-100 text-indigo-800',
    icon: <UserCog className="h-4 w-4" />
  },
  cafe: {
    label: 'Cafe Staff',
    color: 'bg-amber-100 text-amber-800',
    icon: <Utensils className="h-4 w-4" />
  },
  maintenance: {
    label: 'Maintenance',
    color: 'bg-gray-100 text-gray-800',
    icon: <Settings className="h-4 w-4" />
  }
}

// Status configurations
const statusConfig: Record<StaffStatus, { label: string; color: string; dot: string }> = {
  active: {
    label: 'Active',
    color: 'bg-green-100 text-green-800',
    dot: 'bg-green-500'
  },
  inactive: {
    label: 'Inactive',
    color: 'bg-yellow-100 text-yellow-800',
    dot: 'bg-yellow-500'
  },
  on_leave: {
    label: 'On Leave',
    color: 'bg-blue-100 text-blue-800',
    dot: 'bg-blue-500'
  },
  terminated: {
    label: 'Terminated',
    color: 'bg-red-100 text-red-800',
    dot: 'bg-red-500'
  }
}

// Available permissions
const availablePermissions = [
  { id: 'manage_members', label: 'Manage Members', description: 'Add, edit, and delete member profiles' },
  { id: 'view_members', label: 'View Members', description: 'View member information and profiles' },
  { id: 'manage_staff', label: 'Manage Staff', description: 'Add, edit, and deactivate staff accounts' },
  { id: 'view_staff', label: 'View Staff', description: 'View staff information and schedules' },
  { id: 'manage_workouts', label: 'Manage Workouts', description: 'Create and edit workout plans' },
  { id: 'manage_nutrition_plans', label: 'Manage Nutrition', description: 'Create and edit nutrition plans' },
  { id: 'manage_schedule', label: 'Manage Schedule', description: 'Create and edit class schedules' },
  { id: 'view_schedule', label: 'View Schedule', description: 'View class schedules' },
  { id: 'process_payments', label: 'Process Payments', description: 'Process payments and invoices' },
  { id: 'manage_finances', label: 'Manage Finances', description: 'Access financial reports' },
  { id: 'view_reports', label: 'View Reports', description: 'View business reports' },
  { id: 'manage_inventory', label: 'Manage Inventory', description: 'Track equipment and supplies' },
  { id: 'manage_marketing', label: 'Manage Marketing', description: 'Manage marketing campaigns' },
  { id: 'manage_settings', label: 'Manage Settings', description: 'Modify system settings' }
]

export default function StaffManagement() {
  const router = useRouter()
  const { data: session, status } = useSession()
  
  // State management
  const [staff, setStaff] = useState<StaffMember[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [filteredStaff, setFilteredStaff] = useState<StaffMember[]>([]);
  const [selectedStaff, setSelectedStaff] = useState<StaffMember | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [roleFilter, setRoleFilter] = useState<StaffRole | 'all'>('all');
  const [statusFilter, setStatusFilter] = useState<StaffStatus | 'all'>('all');
  const [currentPage, setCurrentPage] = useState(1);
  const [itemsPerPage] = useState(10);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [showPermissions, setShowPermissions] = useState<string | null>(null);
  const [selectedPermissions, setSelectedPermissions] = useState<string[]>([]);

  // Form handling
  const { 
    register, 
    handleSubmit, 
    reset, 
    setValue,
    watch,
    formState: { errors, isSubmitting } 
  } = useForm<StaffFormData>({
    resolver: zodResolver(staffSchema),
    defaultValues: {
      status: 'active',
      role: 'front_desk',
      permissions: []
    }
  })

  // Fetch staff members on component mount
  useEffect(() => {
    const fetchStaff = async () => {
      try {
        setIsLoading(true)
        const response = await staffApi.getAll({
          role: roleFilter !== 'all' ? roleFilter : undefined,
          status: statusFilter !== 'all' ? statusFilter : undefined,
        })
        const data = Array.isArray(response.data) ? response.data : response
        setStaff(data.map((s: any) => ({
          id: s.id || s._id,
          name: s.name || `${s.first_name || s.firstName} ${s.last_name || s.lastName}`,
          email: s.email,
          phone: s.phone || s.phone_number,
          role: s.role,
          status: s.status,
          dateOfBirth: s.date_of_birth || s.dateOfBirth,
          address: s.address,
          emergencyContact: s.emergency_contact || s.emergencyContact,
          emergencyPhone: s.emergency_phone || s.emergencyPhone,
          permissions: s.permissions || [],
          notes: s.notes,
          profileImage: s.profile_image || s.profileImage,
          lastActive: s.last_active || s.lastActive,
          authUid: s.auth_uid || s.authUid,
          joinDate: s.join_date || s.joinDate,
          hireDate: s.hire_date || s.hireDate,
          createdAt: s.created_at || s.createdAt,
          updatedAt: s.updated_at || s.updatedAt,
        })))
      } catch (err) {
        console.error('Error fetching staff:', err)
        setError('Failed to load staff members')
        toast.error('Failed to load staff members')
      } finally {
        setIsLoading(false)
      }
    }

    fetchStaff()
  }, [session, status, router, roleFilter, statusFilter])

  // Filter and search staff
  useEffect(() => {
    let result = [...staff]

    // Apply search
    if (searchTerm) {
      const term = searchTerm.toLowerCase()
      result = result.filter(member => 
        (member.name?.toLowerCase() || '').includes(term) || 
        (member.email?.toLowerCase() || '').includes(term) ||
        (member.phone || '').includes(term)
      )
    }

    // Apply role filter
    if (roleFilter !== 'all') {
      result = result.filter(member => member.role === roleFilter)
    }

    // Apply status filter
    if (statusFilter !== 'all') {
      result = result.filter(member => member.status === statusFilter)
    }

    setFilteredStaff(result)
    setCurrentPage(1) // Reset to first page when filters change
  }, [searchTerm, roleFilter, statusFilter, staff])

  // Pagination
  const indexOfLastItem = currentPage * itemsPerPage
  const indexOfFirstItem = indexOfLastItem - itemsPerPage
  const currentItems = filteredStaff.slice(indexOfFirstItem, indexOfLastItem)
  const totalPages = Math.ceil(filteredStaff.length / itemsPerPage)

  // Toggle permission for a staff member
  const togglePermission = useCallback((permissionId: string) => {
    setSelectedPermissions(prev => 
      prev.includes(permissionId)
        ? prev.filter(id => id !== permissionId)
        : [...prev, permissionId]
    );
  }, []);

  // Reset form to initial state
  const resetForm = useCallback(() => {
    const defaultFormData: Partial<StaffFormData> = {
      name: '',
      email: '',
      phone: '',
      role: 'front_desk',
      status: 'active',
      sendCredentials: true,
      permissions: [],
      hireDate: new Date().toISOString().split('T')[0],
      joinDate: new Date().toISOString().split('T')[0]
    };
    
    reset(defaultFormData as StaffFormData);
    setSelectedStaff(null);
    setIsEditing(false);
    setShowForm(false);
    setSelectedPermissions([]);
  }, [reset]);

  // Handle form submission
  const onSubmit = async (formData: StaffFormData) => {
    try {
      // Convert form data to CreateStaffDto
      const { id, sendCredentials, ...rest } = formData;
      const staffData: CreateStaffDto = {
        ...rest,
        permissions: selectedPermissions,
        role: formData.role,
        status: formData.status || 'active',
        hireDate: formData.hireDate || new Date().toISOString().split('T')[0]
      };

      if (isEditing && selectedStaff?.id) {
        // Update existing staff
        const response = await staffApi.update(selectedStaff.id, staffData as UpdateStaffDto)
        const updatedStaff = response.data || response
        setStaff(staff.map(s => s.id === selectedStaff.id ? {
          ...s,
          ...updatedStaff,
          name: updatedStaff.name || `${updatedStaff.first_name || updatedStaff.firstName} ${updatedStaff.last_name || updatedStaff.lastName}`,
        } : s));
        toast.success('Staff member updated successfully');
      } else {
        // Create new staff
        const response = await staffApi.create(staffData as CreateStaffDto)
        const newStaff = response.data || response
        setStaff([...staff, {
          ...newStaff,
          id: newStaff.id || newStaff._id,
          name: newStaff.name || `${newStaff.first_name || newStaff.firstName} ${newStaff.last_name || newStaff.lastName}`,
        }]);
        toast.success('Staff member created successfully');
      }
      
      // Reset form and close modal
      resetForm();
      setShowForm(false);
      setIsEditing(false);
    } catch (error) {
      console.error('Error saving staff:', error)
      toast.error(error instanceof Error ? error.message : 'Failed to save staff member')
    }
  }

  // Handle edit staff
  const handleEdit = (staff: StaffMember) => {
    setSelectedStaff(staff);
    setSelectedPermissions(staff.permissions || []);
    reset({
      ...staff,
      sendCredentials: true,
      status: staff.status || 'active',
      role: staff.role as StaffRole,
      joinDate: staff.joinDate || staff.hireDate || new Date().toISOString().split('T')[0]
    } as StaffFormData);
    setIsEditing(true);
    setShowForm(true);
  };

  // Handle delete staff
  const handleDelete = async (id: string) => {
    if (!confirm('Are you sure you want to delete this staff member?')) return
    
    try {
      await staffApi.delete(id)
      setStaff(staff.filter(s => s.id !== id))
      toast.success('Staff member deleted successfully')
    } catch (error) {
      console.error('Error deleting staff:', error)
      toast.error(error instanceof Error ? error.message : 'Failed to delete staff member')
    }
  }

  // Available permissions list
  const availablePermissions = [
    { id: 'manage_members', label: 'Manage Members' },
    { id: 'manage_staff', label: 'Manage Staff' },
    { id: 'manage_classes', label: 'Manage Classes' },
    { id: 'manage_payments', label: 'Manage Payments' },
    { id: 'view_reports', label: 'View Reports' },
    { id: 'manage_inventory', label: 'Manage Inventory' }
  ];

  const getPermissionLabel = (permissionId: string) => {
    const permission = availablePermissions.find(p => p.id === permissionId)
    return permission ? permission.label : permissionId
  }

  const getRoleLabel = (role: string) => {
    return roleConfig[role as keyof typeof roleConfig]?.label || role
  }

  const getStatusBadge = (status: StaffStatus) => {
    const config = statusConfig[status]
    if (!config) return null
    
    return (
      <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${config.color}`}>
        <span className={`w-2 h-2 mr-1.5 rounded-full ${config.dot}`}></span>
        {config.label}
      </span>
    )
  }

  // Render loading state
  if (isLoading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <Loader2 className="h-8 w-8 animate-spin text-blue-500" />
        <span className="ml-2">Loading staff data...</span>
      </div>
    )
  }

  return (
    <div className="container mx-auto p-4 md:p-6">
      <div className="flex flex-col md:flex-row md:items-center md:justify-between mb-6">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Staff Management</h1>
          <p className="text-sm text-gray-500 mt-1">
            Manage your gym staff members and their permissions
          </p>
        </div>
        <button
          onClick={() => {
            resetForm()
            setShowForm(!showForm)
          }}
          className="mt-4 md:mt-0 inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          <Plus className="w-4 h-4 mr-2" />
          {showForm ? 'Cancel' : 'Add Staff'}
        </button>
      </div>

      {/* Staff Form */}
      {showForm && (
        <div className="bg-white shadow overflow-hidden rounded-lg mb-6">
          <div className="px-4 py-5 sm:px-6 border-b border-gray-200">
            <h3 className="text-lg font-medium leading-6 text-gray-900">
              {isEditing ? 'Edit Staff Member' : 'Add New Staff Member'}
            </h3>
            <p className="mt-1 max-w-2xl text-sm text-gray-500">
              {isEditing ? 'Update staff details and permissions' : 'Add a new staff member to your team'}
            </p>
          </div>
          
          <div className="px-4 py-5 sm:p-6">
            <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
              <div className="grid grid-cols-1 gap-y-6 gap-x-4 sm:grid-cols-6">
                {/* Name */}
                <div className="sm:col-span-3">
                  <label htmlFor="name" className="block text-sm font-medium text-gray-700">
                    Full Name <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <input
                      type="text"
                      id="name"
                      {...register('name')}
                      className="block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm"
                    />
                    {errors.name && (
                      <p className="mt-1 text-sm text-red-600">{errors.name.message}</p>
                    )}
                  </div>
                </div>

                {/* Email */}
                <div className="sm:col-span-3">
                  <label htmlFor="email" className="block text-sm font-medium text-gray-700">
                    Email <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <input
                      type="email"
                      id="email"
                      {...register('email')}
                      className="block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm"
                    />
                    {errors.email && (
                      <p className="mt-1 text-sm text-red-600">{errors.email.message}</p>
                    )}
                  </div>
                </div>

                {/* Phone */}
                <div className="sm:col-span-3">
                  <label htmlFor="phone" className="block text-sm font-medium text-gray-700">
                    Phone <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <input
                      type="tel"
                      id="phone"
                      {...register('phone')}
                      className="block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm"
                    />
                    {errors.phone && (
                      <p className="mt-1 text-sm text-red-600">{errors.phone.message}</p>
                    )}
                  </div>
                </div>

                {/* Role */}
                <div className="sm:col-span-3">
                  <label htmlFor="role" className="block text-sm font-medium text-gray-700">
                    Role <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <select
                      id="role"
                      {...register('role')}
                      className="block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm"
                    >
                      {Object.entries(roleConfig).map(([value, config]) => (
                        <option key={value} value={value}>
                          {config.label}
                        </option>
                      ))}
                    </select>
                    {errors.role && (
                      <p className="mt-1 text-sm text-red-600">{errors.role.message}</p>
                    )}
                  </div>
                </div>

                {/* Status */}
                <div className="sm:col-span-3">
                  <label htmlFor="status" className="block text-sm font-medium text-gray-700">
                    Status <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <select
                      id="status"
                      {...register('status')}
                      className="block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm"
                    >
                      {Object.entries(statusConfig).map(([value, config]) => (
                        <option key={value} value={value}>
                          {config.label}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>

                {/* Hire Date */}
                <div className="sm:col-span-3">
                  <label htmlFor="hireDate" className="block text-sm font-medium text-gray-700">
                    Hire Date <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <input
                      type="date"
                      id="hireDate"
                      {...register('hireDate')}
                      className="block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm"
                    />
                    {errors.hireDate && (
                      <p className="mt-1 text-sm text-red-600">{errors.hireDate.message}</p>
                    )}
                  </div>
                </div>

                {/* Permissions Section */}
                <div className="sm:col-span-6 pt-4 border-t border-gray-200">
                  <div className="flex items-center justify-between mb-4">
                    <h4 className="text-sm font-medium text-gray-900">Permissions</h4>
                    <div className="flex items-center space-x-2">
                      <button
                        type="button"
                        onClick={() => setSelectedPermissions(availablePermissions.map(p => p.id))}
                        className="text-xs text-blue-600 hover:text-blue-800"
                      >
                        Select All
                      </button>
                      <span className="text-gray-300">|</span>
                      <button
                        type="button"
                        onClick={() => setSelectedPermissions([])}
                        className="text-xs text-gray-600 hover:text-gray-800"
                      >
                        Clear All
                      </button>
                    </div>
                  </div>
                  <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
                    {availablePermissions.map((permission) => (
                      <div key={permission.id} className="relative flex items-start group">
                        <div className="flex items-center h-5">
                          <input
                            id={`permission-${permission.id}`}
                            name="permissions"
                            type="checkbox"
                            checked={selectedPermissions.includes(permission.id)}
                            onChange={() => togglePermission(permission.id)}
                            className="w-4 h-4 text-blue-600 border-gray-300 rounded focus:ring-blue-500"
                            aria-describedby={`permission-${permission.id}-description`}
                          />
                        </div>
                        <div className="flex-1 min-w-0 ml-3 text-sm">
                          <label 
                            htmlFor={`permission-${permission.id}`} 
                            className="font-medium text-gray-700 cursor-pointer hover:text-gray-900"
                          >
                            {permission.label}
                          </label>
                          <p 
                            id={`permission-${permission.id}-description`}
                            className="text-gray-500 group-hover:text-gray-700 transition-colors"
                          >
                            {permission.description}
                          </p>
                        </div>
                      </div>
                    ))}
                  </div>
                  {errors.permissions && (
                    <p className="mt-2 text-sm text-red-600" id="permissions-error">
                      {errors.permissions.message}
                    </p>
                  )}
                </div>
              </div>

              {/* Form Actions */}
              <div className="flex justify-end space-x-3 pt-4 border-t border-gray-200">
                <button
                  type="button"
                  onClick={resetForm}
                  className="rounded-md border border-gray-300 bg-white py-2 px-4 text-sm font-medium text-gray-700 shadow-sm hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
                  disabled={loading || isSubmitting}
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="inline-flex justify-center rounded-md border border-transparent bg-blue-600 py-2 px-4 text-sm font-medium text-white shadow-sm hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-wait"
                  disabled={loading || isSubmitting}
                >
                  {isSubmitting ? (
                    <>
                      <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                      {isEditing ? 'Updating...' : 'Saving...'}
                    </>
                  ) : isEditing ? (
                    'Update Staff Member'
                  ) : (
                    'Add Staff Member'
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
