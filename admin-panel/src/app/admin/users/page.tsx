"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { usersApi, locationsApi } from "@/lib/services/api.service"
import { apiClient } from "@/lib/api-client"
import { useLocation } from "@/contexts/LocationContext"
import { Users, UserPlus, Shield, Mail, Phone, Search, Filter, Edit, MapPin, Calendar, CheckCircle, XCircle, Loader2, Trash2 } from "lucide-react"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog"
import { Label } from "@/components/ui/label"
import { format } from "date-fns"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"
import { textSizes } from "@/lib/responsive-utils"

interface User {
  id: string
  name: string
  email: string
  phone?: string
  role: string
  location_id?: string
  location_name?: string
  is_active: boolean
  last_login?: string
  created_at?: string
}

export default function AdminUsersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()
  const [users, setUsers] = useState<User[]>([])
  const [locations, setLocations] = useState<any[]>([])
  const [roles, setRoles] = useState<Array<{role_code: string, role_name: string}>>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [roleFilter, setRoleFilter] = useState("all")
  const [statusFilter, setStatusFilter] = useState("all")
  const [locationFilter, setLocationFilter] = useState("all")
  const [editingUser, setEditingUser] = useState<User | null>(null)
  const [showEditModal, setShowEditModal] = useState(false)
  const [showCreateDialog, setShowCreateDialog] = useState(false)
  const [isCreating, setIsCreating] = useState(false)
  const [deletingUserId, setDeletingUserId] = useState<string | null>(null)
  const [createFormData, setCreateFormData] = useState({
    name: "",
    email: "",
    password: "",
    confirmPassword: "",
    role: "front_desk",
    phone: "",
    location_id: "",
    is_active: true,
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchRoles()
    fetchLocations()
  }, [session, status, router])

  // Fetch users when filters change
  useEffect(() => {
    if (status === "loading" || status === "unauthenticated") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (!allowedRoles.includes(session?.user?.role || '')) return
    fetchUsers()
  }, [searchTerm, roleFilter, statusFilter, locationFilter, isSuperAdmin, session])

  const fetchRoles = async () => {
    try {
      const response = await apiClient.get('/roles/dropdown?include_member=true')
      if (response.data && Array.isArray(response.data)) {
        setRoles(response.data)
      } else {
        // Fallback roles if API fails
        setRoles([
          { role_code: 'superadmin', role_name: 'Super Admin' },
          { role_code: 'admin', role_name: 'Admin' },
          { role_code: 'front_desk', role_name: 'Front Desk' },
          { role_code: 'back_office', role_name: 'Back Office' },
          { role_code: 'accountant', role_name: 'Accountant' },
          { role_code: 'pt_manager', role_name: 'PT Manager' },
          { role_code: 'trainer', role_name: 'Trainer' },
          { role_code: 'nutritionist', role_name: 'Nutritionist' },
          { role_code: 'cafe', role_name: 'Cafe' },
          { role_code: 'cafe_staff', role_name: 'Cafe Staff' },
          { role_code: 'operations', role_name: 'Operations' },
          { role_code: 'maintenance', role_name: 'Maintenance' },
          { role_code: 'member', role_name: 'Member' },
        ])
      }
    } catch (error) {
      console.error("Error fetching roles:", error)
      // Fallback roles
      setRoles([
        { role_code: 'superadmin', role_name: 'Super Admin' },
        { role_code: 'admin', role_name: 'Admin' },
        { role_code: 'front_desk', role_name: 'Front Desk' },
        { role_code: 'back_office', role_name: 'Back Office' },
        { role_code: 'accountant', role_name: 'Accountant' },
        { role_code: 'pt_manager', role_name: 'PT Manager' },
        { role_code: 'trainer', role_name: 'Trainer' },
        { role_code: 'nutritionist', role_name: 'Nutritionist' },
        { role_code: 'cafe', role_name: 'Cafe' },
        { role_code: 'operations', role_name: 'Operations' },
        { role_code: 'maintenance', role_name: 'Maintenance' },
        { role_code: 'member', role_name: 'Member' },
      ])
    }
  }

  const fetchLocations = async () => {
    try {
      const response = await locationsApi.getAll()
      const locationsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setLocations(locationsData)
    } catch (error: any) {
      console.error("Error fetching locations:", error)
    }
  }

  const fetchUsers = async () => {
    try {
      setLoading(true)
      // Get location_id: For location admins, use session location_id; for superadmins, use locationFilter dropdown
      const userLocationId = session?.user?.location_id || null
      
      // For superadmin: use locationFilter dropdown if set to a specific location, otherwise show ALL users
      // For regular admin: always use their location_id from session
      let apiLocationId: string | undefined = undefined
      if (!isSuperAdmin && userLocationId) {
        // Regular admin: filter by their location
        apiLocationId = userLocationId
      } else if (isSuperAdmin && locationFilter && locationFilter !== 'all') {
        // Superadmin: only filter if locationFilter dropdown is set to a specific location
        apiLocationId = locationFilter
      }
      // If superadmin and locationFilter is 'all', apiLocationId stays undefined = show ALL users
      
      console.log('🔍 [USERS] Fetching users with filters:', { 
        roleFilter, 
        statusFilter, 
        locationFilter, 
        selectedLocation,
        searchTerm, 
        apiLocationId, 
        isSuperAdmin,
        userLocationId 
      })
      
      const response = await usersApi.getAll({
        role: roleFilter !== 'all' ? roleFilter : undefined,
        search: searchTerm || undefined,
        location_id: apiLocationId,
      })
      
      console.log('✅ [USERS] API Response:', { 
        status: response?.status,
        hasData: !!response?.data,
        dataType: typeof response?.data,
        isArray: Array.isArray(response?.data),
        dataLength: Array.isArray(response?.data) ? response.data.length : 'N/A',
      })
      
      let usersData: any[] = []
      if (Array.isArray(response.data)) {
        usersData = response.data
      } else if (Array.isArray(response)) {
        usersData = response
      } else if (response?.data && Array.isArray(response.data)) {
        usersData = response.data
      }
      
      // Map users with location names
      let mappedUsers = usersData.map((u: any) => {
        const location = locations.find((loc: any) => loc.id === u.location_id)
        return {
          id: u.id || u._id,
          name: u.name || `${u.first_name || u.firstName || ''} ${u.last_name || u.lastName || ''}`.trim() || 'Unknown',
          email: u.email,
          phone: u.phone,
          role: u.role,
          location_id: u.location_id,
          location_name: location?.name || location?.location_name || 'Unassigned',
          is_active: u.is_active !== false,
          last_login: u.last_login,
          created_at: u.created_at,
        }
      })
      
      // Apply client-side filters (only for status and search, location is handled by API)
      // Status filter
      if (statusFilter !== 'all') {
        mappedUsers = mappedUsers.filter((u: User) => {
          if (statusFilter === 'active') return u.is_active
          if (statusFilter === 'inactive') return !u.is_active
          return true
        })
      }
      
      // Search filter (client-side for better UX)
      if (searchTerm) {
        const searchLower = searchTerm.toLowerCase()
        mappedUsers = mappedUsers.filter((u: User) => 
          u.name.toLowerCase().includes(searchLower) ||
          u.email.toLowerCase().includes(searchLower) ||
          (u.phone && u.phone.includes(searchTerm))
        )
      }
      
      // Note: Location filtering is done by the API, not client-side to avoid conflicts
      
      setUsers(mappedUsers)
      console.log('📊 [USERS] Processed users:', { count: mappedUsers.length, firstUser: mappedUsers[0] })
    } catch (error: any) {
      console.error("❌ [USERS] Error fetching users:", {
        error,
        message: error?.message,
        response: error?.response,
        status: error?.response?.status,
      })
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view users.')
      } else if (error?.response?.status === 401) {
        toast.error('Authentication failed. Please log in again.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch users")
      }
      setUsers([])
    } finally {
      setLoading(false)
    }
  }

  const handleRoleChange = async (userId: string, newRole: string, locationId?: string) => {
    try {
      await usersApi.setUserRole(userId, newRole, locationId)
      toast.success('User role updated successfully')
      fetchUsers()
    } catch (error: any) {
      console.error("Error updating user role:", error)
      toast.error(error?.response?.data?.detail || error?.response?.data?.message || "Failed to update user role")
    }
  }

  const handleLocationChange = async (userId: string, locationId: string) => {
    try {
      await usersApi.setUserLocation(userId, locationId)
      toast.success('User location updated successfully')
      fetchUsers()
    } catch (error: any) {
      console.error("Error updating user location:", error)
      toast.error(error?.response?.data?.detail || error?.response?.data?.message || "Failed to update user location")
    }
  }

  const handleDeleteUser = async (userId: string, userName: string) => {
    if (!window.confirm(`Are you sure you want to delete user "${userName}"? This action cannot be undone.`)) {
      return
    }

    try {
      setDeletingUserId(userId)
      await usersApi.delete(userId)
      toast.success('User deleted successfully')
      fetchUsers()
    } catch (error: any) {
      console.error("Error deleting user:", error)
      toast.error(error?.response?.data?.detail || error?.response?.data?.message || "Failed to delete user")
    } finally {
      setDeletingUserId(null)
    }
  }

  const handleCreateUser = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Validate required fields
    if (!createFormData.name || !createFormData.name.trim()) {
      toast.error("Name is required")
      return
    }
    
    if (!createFormData.email || !createFormData.email.trim()) {
      toast.error("Email is required")
      return
    }
    
    if (!createFormData.password) {
      toast.error("Password is required")
      return
    }
    
    if (!createFormData.role) {
      toast.error("Role is required")
      return
    }
    
    // Validate password match
    if (createFormData.password !== createFormData.confirmPassword) {
      toast.error("Passwords do not match")
      return
    }
    
    // Validate password strength
    if (createFormData.password.length < 6) {
      toast.error("Password must be at least 6 characters")
      return
    }
    
    try {
      setIsCreating(true)
      const { confirmPassword, ...userData } = createFormData
      
      // Clean up location_id - remove if empty string or "unassigned"
      let finalUserData: any = { ...userData }
      if (userData.location_id === "" || userData.location_id === "unassigned") {
        const { location_id, ...cleanUserData } = userData as any
        finalUserData = cleanUserData
      }
      
      // Set location_id if not provided and user is not superadmin
      if (!finalUserData.location_id && !isSuperAdmin && selectedLocation) {
        finalUserData.location_id = selectedLocation
      }
      
      console.log('🔍 [USERS] Creating user with data:', { ...finalUserData, password: '***' })
      
      const response = await usersApi.create(finalUserData as any)
      console.log('✅ [USERS] User created successfully:', response)
      
      toast.success('System user created successfully')
      setShowCreateDialog(false)
      setCreateFormData({
        name: "",
        email: "",
        password: "",
        confirmPassword: "",
        role: "front_desk",
        phone: "",
        location_id: "",
        is_active: true,
      })
      fetchUsers()
    } catch (error: any) {
      console.error("❌ [USERS] Error creating user:", {
        error,
        message: error?.message,
        response: error?.response,
        status: error?.response?.status,
        statusText: error?.response?.statusText,
        data: error?.response?.data,
        url: error?.config?.url,
      })
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || error?.message || "Failed to create user"
      toast.error(errorMessage)
    } finally {
      setIsCreating(false)
    }
  }

  const getRoleBadgeColor = (role: string) => {
    const roleLower = role.toLowerCase()
    if (roleLower === 'superadmin' || roleLower === 'super_admin') {
      return 'bg-purple-500/20 text-purple-700 border-purple-500/30'
    }
    if (roleLower === 'admin') {
      return 'bg-blue-500/20 text-blue-700 border-blue-500/30'
    }
    if (roleLower === 'front_desk') {
      return 'bg-green-500/20 text-green-700 border-green-500/30'
    }
    if (roleLower === 'trainer' || roleLower === 'nutritionist') {
      return 'bg-orange-500/20 text-orange-700 border-orange-500/30'
    }
    return 'bg-gray-500/20 text-gray-700 border-gray-500/30'
  }

  const filteredUsers = users

  if (status === "loading" || loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="flex flex-col items-center gap-4">
          <Loader2 className="h-8 w-8 animate-spin text-[#87CEEB]" />
          <p className="text-gray-600 font-semibold">Loading users...</p>
        </div>
      </div>
    )
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">System Users & Access Control</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage user roles, permissions, and system access
          </p>
        </div>
        <button 
          onClick={() => setShowCreateDialog(true)}
          className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <UserPlus className="mr-2 h-4 w-4 sm:h-5 sm:w-5" />
          Create System User
        </button>
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">System Users</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{users.length}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Access</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <CheckCircle className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">
              {users.filter((u) => u.is_active).length}
            </div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">System Admins</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Shield className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3">
              {users.filter((u) => {
                const role = (u.role || '').toLowerCase()
                return role === 'admin' || role === 'super_admin' || role === 'superadmin'
              }).length}
            </div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-orange opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Recent Logins</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F9731630 0%, #F9731620 100%)', border: '1px solid #F9731630' }}>
                <Calendar className="h-6 w-6 text-[#F97316]" />
              </div>
            </div>
            <div className="stat-number mb-3">
              {users.filter((u) => u.last_login && new Date(u.last_login) > new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)).length}
            </div>
          </div>
        </div>
      </div>

      {/* Search and Filters */}
      <div className="glass-card-premium p-4 sm:p-6">
        <div className="flex flex-col sm:flex-row gap-3 sm:gap-4">
          <div className="flex-1 relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 sm:h-5 sm:w-5 text-gray-400" />
            <Input
              id="search_users"
              name="search_users"
              type="text"
              autoComplete="off"
              placeholder="Search by name, email, or phone..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-9 sm:pl-10 text-sm sm:text-base bg-white/50 border-white/20 focus:bg-white/70 rounded-xl"
            />
          </div>
          <Select value={roleFilter} onValueChange={setRoleFilter}>
            <SelectTrigger className="w-full sm:w-[180px] bg-white/50 border-white/20 rounded-xl">
              <Filter className="mr-2 h-4 w-4" />
              <SelectValue placeholder="All Roles" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">All Roles</SelectItem>
              <SelectItem value="superadmin">Super Admin</SelectItem>
              <SelectItem value="admin">Admin</SelectItem>
              <SelectItem value="front_desk">Front Desk</SelectItem>
              <SelectItem value="trainer">Trainer</SelectItem>
              <SelectItem value="nutritionist">Nutritionist</SelectItem>
            </SelectContent>
          </Select>
          <Select value={statusFilter} onValueChange={setStatusFilter}>
            <SelectTrigger className="w-full sm:w-[180px] bg-white/50 border-white/20 rounded-xl">
              <SelectValue placeholder="All Status" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">All Status</SelectItem>
              <SelectItem value="active">Active</SelectItem>
              <SelectItem value="inactive">Inactive</SelectItem>
            </SelectContent>
          </Select>
          {isSuperAdmin && (
            <Select value={locationFilter} onValueChange={setLocationFilter}>
              <SelectTrigger className="w-full sm:w-[180px] bg-white/50 border-white/20 rounded-xl">
                <SelectValue placeholder="All Locations" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Locations</SelectItem>
                {locations.map((loc) => (
                  <SelectItem key={loc.id} value={loc.id}>
                    {loc.name || loc.location_name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          )}
        </div>
      </div>

      {/* Users Table */}
      <div className="glass-card-premium p-4 sm:p-6">
        {filteredUsers.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-8 sm:py-12 text-center">
            <Users className="h-12 w-12 sm:h-16 sm:w-16 text-gray-300 mb-4" />
            <h3 className="text-base sm:text-lg font-bold text-gray-900 mb-2">No users found</h3>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              {searchTerm || roleFilter !== 'all' || statusFilter !== 'all' || locationFilter !== 'all'
                ? 'Try adjusting your filters'
                : 'Get started by adding a new user'}
            </p>
          </div>
        ) : (
          <ResponsiveTable>
            <Table>
              <TableHeader>
                <TableRow className="border-white/10 hover:bg-white/5">
                  <TableHead className="font-black text-gray-900">User</TableHead>
                  <TableHead className="font-black text-gray-900">Role & Permissions</TableHead>
                  <TableHead className="font-black text-gray-900">Location</TableHead>
                  <TableHead className="font-black text-gray-900">Access Status</TableHead>
                  <TableHead className="font-black text-gray-900">Last Login</TableHead>
                  <TableHead className="font-black text-gray-900 text-right">Manage</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {filteredUsers.map((user) => (
                  <TableRow key={user.id} className="border-white/10 hover:bg-white/5">
                    <TableCell>
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 flex items-center justify-center border-2 border-[#87CEEB]/30">
                          <Users className="h-5 w-5 text-[#87CEEB]" />
                        </div>
                        <div>
                          <p className="font-black text-gray-900">{user.name}</p>
                          <div className="flex items-center gap-2 text-sm text-gray-600 font-semibold mt-1">
                            <Mail className="h-3 w-3" />
                            <span>{user.email}</span>
                          </div>
                          {user.phone && (
                            <div className="flex items-center gap-2 text-xs text-gray-500 font-semibold mt-1">
                              <Phone className="h-3 w-3" />
                              <span>{user.phone}</span>
                            </div>
                          )}
                        </div>
                      </div>
                    </TableCell>
                    <TableCell>
                      <Select
                        value={user.role}
                        onValueChange={(newRole) => {
                          if (newRole !== user.role) {
                            handleRoleChange(user.id, newRole, user.location_id)
                          }
                        }}
                      >
                        <SelectTrigger className="w-[140px] h-8 bg-white/50 border-white/20 rounded-xl text-xs">
                          <Shield className="h-3 w-3 mr-1" />
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          {roles.length > 0 ? (
                            roles.map((role) => (
                              <SelectItem key={role.role_code} value={role.role_code}>
                                {role.role_name}
                              </SelectItem>
                            ))
                          ) : (
                            <>
                              <SelectItem value="superadmin">Super Admin</SelectItem>
                              <SelectItem value="admin">Admin</SelectItem>
                              <SelectItem value="front_desk">Front Desk</SelectItem>
                              <SelectItem value="back_office">Back Office</SelectItem>
                              <SelectItem value="trainer">Trainer</SelectItem>
                              <SelectItem value="pt_manager">PT Manager</SelectItem>
                              <SelectItem value="nutritionist">Nutritionist</SelectItem>
                              <SelectItem value="operations">Operations</SelectItem>
                              <SelectItem value="accountant">Accountant</SelectItem>
                              <SelectItem value="cafe">Cafe</SelectItem>
                              <SelectItem value="maintenance">Maintenance</SelectItem>
                              <SelectItem value="member">Member</SelectItem>
                            </>
                          )}
                        </SelectContent>
                      </Select>
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center gap-2 text-sm font-semibold text-gray-700">
                        <MapPin className="h-4 w-4" />
                        <span>{user.location_name || 'Unassigned'}</span>
                      </div>
                    </TableCell>
                    <TableCell>
                      {user.is_active ? (
                        <Badge className="bg-green-500/20 text-green-700 border-green-500/30 font-bold">
                          <CheckCircle className="h-3 w-3 mr-1" />
                          Active
                        </Badge>
                      ) : (
                        <Badge className="bg-red-500/20 text-red-700 border-red-500/30 font-bold">
                          <XCircle className="h-3 w-3 mr-1" />
                          Inactive
                        </Badge>
                      )}
                    </TableCell>
                    <TableCell>
                      {user.last_login ? (
                        <div className="flex items-center gap-2 text-sm font-semibold text-gray-600">
                          <Calendar className="h-4 w-4" />
                          <span>{format(new Date(user.last_login), 'MMM dd, yyyy')}</span>
                        </div>
                      ) : (
                        <span className="text-sm text-gray-400 font-semibold">Never</span>
                      )}
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="flex items-center justify-end gap-2">
                        {isSuperAdmin && (
                          <Select
                            value={user.location_id || "unassigned"}
                            onValueChange={(newLocationId) => {
                              if (newLocationId === "unassigned") {
                                toast.info("To unassign location, please use the edit function")
                                return
                              }
                              if (newLocationId && newLocationId !== user.location_id && newLocationId !== "unassigned") {
                                handleLocationChange(user.id, newLocationId)
                              }
                            }}
                          >
                            <SelectTrigger className="w-[140px] h-8 bg-white/50 border-white/20 rounded-xl text-xs">
                              <MapPin className="h-3 w-3 mr-1" />
                              <SelectValue placeholder="Location" />
                            </SelectTrigger>
                            <SelectContent>
                              <SelectItem value="unassigned">Unassigned</SelectItem>
                              {locations.map((loc) => (
                                <SelectItem key={loc.id} value={loc.id}>
                                  {loc.name || loc.location_name}
                                </SelectItem>
                              ))}
                            </SelectContent>
                          </Select>
                        )}
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => handleDeleteUser(user.id, user.name)}
                          disabled={deletingUserId === user.id || (user.id === session?.user?.id)}
                          className="h-8 w-8 p-0 text-red-600 hover:text-red-700 hover:bg-red-50"
                          title={user.id === session?.user?.id ? "Cannot delete your own account" : "Delete user"}
                        >
                          {deletingUserId === user.id ? (
                            <Loader2 className="h-4 w-4 animate-spin" />
                          ) : (
                            <Trash2 className="h-4 w-4" />
                          )}
                        </Button>
                      </div>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </ResponsiveTable>
        )}
      </div>

      {/* Create User Dialog */}
      <Dialog open={showCreateDialog} onOpenChange={setShowCreateDialog}>
        <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto glass-card-premium border-2 border-white/60 rounded-2xl">
          <DialogHeader className="relative">
            <div className="absolute top-0 right-0 w-24 h-24 gradient-orb-blue opacity-30"></div>
            <DialogTitle className="text-2xl font-black text-gray-900 relative z-10">
              Create System User
            </DialogTitle>
            <DialogDescription className="text-gray-600 font-medium relative z-10">
              Create a new system user with role and access permissions.
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleCreateUser} className="relative z-10">
            <div className="grid gap-5 py-4">
              <div className="grid gap-2">
                <Label htmlFor="name" className="text-sm font-bold text-gray-700">Full Name *</Label>
                <Input
                  id="name"
                  name="name"
                  type="text"
                  autoComplete="name"
                  value={createFormData.name}
                  onChange={(e) => setCreateFormData({ ...createFormData, name: e.target.value })}
                  required
                  className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                  placeholder="Enter full name"
                />
              </div>
              
              <div className="grid gap-2">
                <Label htmlFor="email" className="text-sm font-bold text-gray-700">Email *</Label>
                <Input
                  id="email"
                  name="email"
                  type="email"
                  autoComplete="username"
                  value={createFormData.email}
                  onChange={(e) => setCreateFormData({ ...createFormData, email: e.target.value.toLowerCase() })}
                  required
                  className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                  placeholder="user@example.com"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="password" className="text-sm font-bold text-gray-700">Password *</Label>
                  <Input
                    id="password"
                    name="password"
                    type="password"
                    autoComplete="new-password"
                    value={createFormData.password}
                    onChange={(e) => setCreateFormData({ ...createFormData, password: e.target.value })}
                    required
                    minLength={6}
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Minimum 6 characters"
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="confirmPassword" className="text-sm font-bold text-gray-700">Confirm Password *</Label>
                  <Input
                    id="confirmPassword"
                    name="confirmPassword"
                    type="password"
                    autoComplete="new-password"
                    value={createFormData.confirmPassword}
                    onChange={(e) => setCreateFormData({ ...createFormData, confirmPassword: e.target.value })}
                    required
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Re-enter password"
                  />
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="role" className="text-sm font-bold text-gray-700">Role *</Label>
                  <Select
                    value={createFormData.role}
                    onValueChange={(value) => setCreateFormData({ ...createFormData, role: value })}
                  >
                    <SelectTrigger id="role" name="role" className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60">
                      <SelectValue placeholder="Select role" />
                    </SelectTrigger>
                    <SelectContent>
                      {roles.length > 0 ? (
                        roles.map((role) => (
                          <SelectItem key={role.role_code} value={role.role_code}>
                            {role.role_name}
                          </SelectItem>
                        ))
                      ) : (
                        <>
                          <SelectItem value="superadmin">Super Admin</SelectItem>
                          <SelectItem value="admin">Admin</SelectItem>
                          <SelectItem value="front_desk">Front Desk</SelectItem>
                          <SelectItem value="back_office">Back Office</SelectItem>
                          <SelectItem value="trainer">Trainer</SelectItem>
                          <SelectItem value="pt_manager">PT Manager</SelectItem>
                          <SelectItem value="nutritionist">Nutritionist</SelectItem>
                          <SelectItem value="operations">Operations</SelectItem>
                          <SelectItem value="accountant">Accountant</SelectItem>
                          <SelectItem value="cafe">Cafe</SelectItem>
                          <SelectItem value="maintenance">Maintenance</SelectItem>
                          <SelectItem value="member">Member</SelectItem>
                        </>
                      )}
                    </SelectContent>
                  </Select>
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="phone" className="text-sm font-bold text-gray-700">Phone</Label>
                  <Input
                    id="phone"
                    name="phone"
                    type="tel"
                    autoComplete="tel"
                    value={createFormData.phone}
                    onChange={(e) => setCreateFormData({ ...createFormData, phone: e.target.value })}
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="+91 1234567890"
                  />
                </div>
              </div>

              {isSuperAdmin && (
                <div className="grid gap-2">
                  <Label htmlFor="location_id" className="text-sm font-bold text-gray-700">Location</Label>
                  <Select
                    value={createFormData.location_id || "unassigned"}
                    onValueChange={(value) => setCreateFormData({ ...createFormData, location_id: value === "unassigned" ? "" : value })}
                  >
                    <SelectTrigger id="location_id" name="location_id" className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60">
                      <SelectValue placeholder="Select location (optional)" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="unassigned">Unassigned</SelectItem>
                      {locations.map((loc) => (
                        <SelectItem key={loc.id} value={loc.id}>
                          {loc.name || loc.location_name}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              )}

              <div className="flex items-center gap-2">
                <input
                  type="checkbox"
                  id="is_active"
                  checked={createFormData.is_active}
                  onChange={(e) => setCreateFormData({ ...createFormData, is_active: e.target.checked })}
                  className="h-4 w-4 rounded border-gray-300"
                />
                <Label htmlFor="is_active" className="text-sm font-bold text-gray-700 cursor-pointer">
                  Active (User can login immediately)
                </Label>
              </div>
            </div>
            <DialogFooter className="gap-3 mt-6">
              <Button 
                type="button" 
                variant="outline" 
                onClick={() => setShowCreateDialog(false)}
                className="glass-card-subtle rounded-xl border-2 border-gray-200/50 hover:border-gray-300/50 font-bold px-6 py-2"
                disabled={isCreating}
              >
                Cancel
              </Button>
              <Button 
                type="submit"
                className="btn-glass-primary flex items-center disabled:opacity-50 disabled:cursor-not-allowed"
                disabled={isCreating}
              >
                {isCreating ? (
                  <>
                    <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                    Creating...
                  </>
                ) : (
                  "Create User"
                )}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  )
}
