"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { enquiriesApi, staffApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { 
  Search, 
  Filter, 
  Plus, 
  Trash2, 
  Mail, 
  Phone, 
  MessageSquare, 
  User, 
  Calendar, 
  Clock, 
  Check, 
  X, 
  ChevronDown, 
  ChevronUp, 
  ChevronRight, 
  ChevronLeft, 
  Loader2, 
  MoreVertical,
  MailOpen,
  Archive,
  Reply,
  Tag,
  CheckCircle2,
  Clock as ClockIcon,
  AlertCircle
} from "lucide-react"
import { format, formatDistanceToNow, parseISO } from 'date-fns'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"

type EnquiryStatus = 'new' | 'in_progress' | 'resolved' | 'archived'
type EnquiryType = 'general' | 'membership' | 'classes' | 'personal_training' | 'feedback' | 'other'

interface Enquiry {
  id: string
  name: string
  email: string
  phone?: string
  subject: string
  message: string
  type: EnquiryType
  status: EnquiryStatus
  assignedTo?: string
  createdAt: string
  updatedAt: string
  notes?: string
  source: 'website' | 'email' | 'phone' | 'in_person' | 'social_media'
  priority: 'low' | 'medium' | 'high'
  lastContacted?: string
  tags?: string[]
}

// Mock data removed - using dynamic data from API


export default function EnquiriesPage() {
  const router = useRouter()
  // User info from session
  const [enquiries, setEnquiries] = useState<Enquiry[]>([])
  const [staffMembers, setStaffMembers] = useState<any[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [selectedStatus, setSelectedStatus] = useState<EnquiryStatus | 'all'>('all')
  const [selectedType, setSelectedType] = useState<EnquiryType | 'all'>('all')
  const [selectedPriority, setSelectedPriority] = useState<string>('all')
  const [selectedEnquiry, setSelectedEnquiry] = useState<Enquiry | null>(null)
  const [isDetailOpen, setIsDetailOpen] = useState(false)
  const [isProcessing, setIsProcessing] = useState(false)
  const [currentPage, setCurrentPage] = useState(1)
  const [itemsPerPage] = useState(8)
  const [isReplying, setIsReplying] = useState(false)
  const [replyMessage, setReplyMessage] = useState("")
  const [newNote, setNewNote] = useState("")
  const [selectedEnquiries, setSelectedEnquiries] = useState<string[]>([])
  const [isBulkAction, setIsBulkAction] = useState(false)

  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()

  // Load data from API
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    fetchEnquiries()
  }, [session, status, router, selectedStatus, selectedType, selectedPriority, selectedLocation])

  const fetchEnquiries = async () => {
    setIsLoading(true)
    try {
      // Get location_id: For location admins, use session location_id; for superadmins, use selectedLocation
      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      
      console.log('🔍 [ENQUIRIES] Fetching enquiries with filters:', { 
        selectedStatus, 
        selectedType, 
        searchTerm, 
        locationId,
        isSuperAdmin
      })
      
      const [enquiriesResponse, staffResponse] = await Promise.all([
        enquiriesApi.getAll({
          status: selectedStatus !== 'all' ? selectedStatus : undefined,
          type: selectedType !== 'all' ? selectedType : undefined,
          search: searchTerm || undefined,
          location_id: locationId || undefined,
        }),
        staffApi.getAll().catch((err) => {
          console.warn('⚠️ [ENQUIRIES] Failed to fetch staff, continuing without staff data:', err)
          return { data: [] }
        })
      ])

      console.log('✅ [ENQUIRIES] API Response:', { 
        status: enquiriesResponse?.status,
        hasData: !!enquiriesResponse?.data,
        dataType: typeof enquiriesResponse?.data,
        isArray: Array.isArray(enquiriesResponse?.data),
        dataLength: Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data.length : 'N/A',
      })

      let enquiriesData = Array.isArray(enquiriesResponse.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      
      console.log('📊 [ENQUIRIES] Processed data:', { 
        enquiriesCount: enquiriesData.length, 
        staffCount: staffData.length,
        firstEnquiry: enquiriesData[0] 
      })
      
      // Filter by location on client side as fallback
      // For location admins, always filter by their location_id from session
      if (!isSuperAdmin && userLocationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId);
      } else if (isSuperAdmin && locationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === locationId);
      }

      setEnquiries(enquiriesData.map((e: any) => ({
        id: e.id || e._id,
        name: e.name || `${e.first_name || ''} ${e.surname || ''}`.trim() || 'Unknown',
        email: e.email || '',
        phone: e.phone || '',
        subject: e.interest || e.subject || 'Enquiry', // Use interest as subject, fallback to subject or 'Enquiry'
        message: e.notes || e.message || e.interest || '', // Use notes or interest as message
        type: e.enquiry_type || e.type || 'general', // Map enquiry_type to type
        status: e.status || 'new',
        assignedTo: e.assigned_to || e.assigned_counselor_id || e.assignedTo,
        createdAt: e.created_at || e.createdAt || new Date().toISOString(),
        updatedAt: e.updated_at || e.updatedAt || e.created_at || new Date().toISOString(),
        notes: e.notes || '',
        source: e.source || 'website',
        priority: e.priority || 'medium',
        lastContacted: e.last_contacted || e.lastContacted,
        tags: e.tags || [],
      })))

      setStaffMembers(staffData.map((s: any) => ({
        id: s.id || s._id,
        name: `${s.first_name || s.firstName} ${s.last_name || s.lastName}`,
        role: s.role || s.job_title || 'Staff',
      })))
    } catch (error: any) {
      console.error('❌ [ENQUIRIES] Error fetching enquiries:', {
        error,
        message: error?.message,
        response: error?.response,
        status: error?.response?.status,
        statusText: error?.response?.statusText,
        data: error?.response?.data,
        url: error?.config?.url,
      })
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view enquiries.');
      } else if (error?.response?.status === 401) {
        toast.error('Authentication failed. Please log in again.');
      } else {
        const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || error?.message || 'Failed to fetch enquiries'
        toast.error(errorMessage)
        console.error('❌ [ENQUIRIES] Full error details:', errorMessage)
      }
      setEnquiries([])
    } finally {
      setIsLoading(false)
    }
  }

  // Filter enquiries based on search and filters
  const filteredEnquiries = enquiries.filter(enquiry => {
    const matchesSearch = 
      !searchTerm ||
      enquiry.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      enquiry.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
      enquiry.subject.toLowerCase().includes(searchTerm.toLowerCase()) ||
      enquiry.message.toLowerCase().includes(searchTerm.toLowerCase()) ||
      enquiry.id.toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesStatus = selectedStatus === 'all' || enquiry.status === selectedStatus
    const matchesType = selectedType === 'all' || enquiry.type === selectedType
    const matchesPriority = selectedPriority === 'all' || enquiry.priority === selectedPriority
    
    return matchesSearch && matchesStatus && matchesType && matchesPriority
  })

  // Pagination
  const indexOfLastItem = currentPage * itemsPerPage
  const indexOfFirstItem = indexOfLastItem - itemsPerPage
  const currentItems = filteredEnquiries.slice(indexOfFirstItem, indexOfLastItem)
  const totalPages = Math.ceil(filteredEnquiries.length / itemsPerPage)

  // Handle status update
  const updateEnquiryStatus = async (id: string, status: EnquiryStatus) => {
    try {
      await enquiriesApi.update(id, { status })
      setEnquiries(enquiries.map(enquiry => 
        enquiry.id === id 
          ? { 
              ...enquiry, 
              status: status as EnquiryStatus, 
              updatedAt: new Date().toISOString() 
            }
          : enquiry
      ) as Enquiry[])
      toast.success(`Enquiry marked as ${status.replace('_', ' ')}`)
    } catch (error: any) {
      toast.error(error?.response?.data?.message || 'Failed to update enquiry status')
    }
  }

  // Handle assign to staff
  const assignToStaff = async (id: string, staffId: string) => {
    try {
      await enquiriesApi.assign(id, staffId)
      const staff = staffMembers.find(s => s.id === staffId)
      setEnquiries(enquiries.map(enquiry => 
        enquiry.id === id 
          ? {
            ...enquiry,
            assignedTo: staffId || undefined,
            status: staffId ? 'in_progress' : enquiry.status,
            updatedAt: new Date().toISOString()
          }
          : enquiry
      ))
      toast.success(`Assigned to ${staff?.name}`)
    } catch (error: any) {
      toast.error(error?.response?.data?.message || 'Failed to assign enquiry')
    }
  }

  // Handle reply
  const handleReply = () => {
    if (!selectedEnquiry || !replyMessage.trim()) return
    
    setIsProcessing(true)
    
    // Simulate API call
    setTimeout(() => {
      // In a real app, you would send the reply via email/API
      const updatedEnquiry: Enquiry = {
        ...selectedEnquiry,
        status: 'in_progress',
        updatedAt: new Date().toISOString(),
        lastContacted: new Date().toISOString()
      }
      
      setEnquiries(enquiries.map(e => 
        e.id === selectedEnquiry.id ? updatedEnquiry : e
      ) as Enquiry[])
      
      if (selectedEnquiry) {
        setSelectedEnquiry(updatedEnquiry)
      }
      
      setReplyMessage("")
      setIsReplying(false)
      setIsProcessing(false)
      toast.success("Reply sent successfully")
    }, 1000)
  }

  // Add note to enquiry
  const addNote = () => {
    if (!selectedEnquiry || !newNote.trim()) return
    
    const updatedNote = `[${format(new Date(), 'MMM d, yyyy h:mm a')}] ${session?.user?.name || 'System'}: ${newNote}\n${selectedEnquiry.notes || ''}`
    
    const updatedEnquiry: Enquiry = {
      ...selectedEnquiry,
      notes: updatedNote,
      updatedAt: new Date().toISOString()
    }
    
    setEnquiries(enquiries.map(e => 
      e.id === selectedEnquiry.id ? updatedEnquiry : e
    ) as Enquiry[])
    
    setSelectedEnquiry(updatedEnquiry)
    setNewNote("")
    toast.success("Note added successfully")
  }

  // Toggle enquiry selection for bulk actions
  const toggleEnquirySelection = (id: string) => {
    setSelectedEnquiries(prev => 
      prev.includes(id)
        ? prev.filter(enquiryId => enquiryId !== id)
        : [...prev, id]
    )
  }

  // Toggle select all enquiries on current page
  const toggleSelectAll = () => {
    if (selectedEnquiries.length === currentItems.length) {
      setSelectedEnquiries([])
    } else {
      setSelectedEnquiries(currentItems.map(enquiry => enquiry.id))
    }
  }

  // Handle bulk status update
  const handleBulkStatusUpdate = (status: EnquiryStatus) => {
    if (selectedEnquiries.length === 0) {
      toast.warning("Please select at least one enquiry")
      return
    }
    
    setEnquiries(enquiries.map(enquiry => 
      selectedEnquiries.includes(enquiry.id)
        ? { 
            ...enquiry, 
            status: status as EnquiryStatus, 
            updatedAt: new Date().toISOString() 
          }
        : enquiry
    ) as Enquiry[])
    
    setSelectedEnquiries([])
    setIsBulkAction(false)
    toast.success(`Updated ${selectedEnquiries.length} enquiry(s) to ${status.replace('_', ' ')}`)
  }

  // Format date
  const formatDate = (dateString: string, includeTime = true) => {
    if (!dateString) return '--/--/----'
    const date = new Date(dateString)
    return includeTime 
      ? format(date, 'MMM d, yyyy h:mm a')
      : format(date, 'MMM d, yyyy')
  }

  // Format time ago
  const formatTimeAgo = (dateString: string) => {
    if (!dateString) return ''
    return formatDistanceToNow(new Date(dateString), { addSuffix: true })
  }

  // Get status badge
  const getStatusBadge = (status: EnquiryStatus) => {
    switch (status) {
      case 'new':
        return <span className="px-3 py-1.5 inline-flex items-center gap-1.5 text-xs font-black rounded-xl bg-cyan-500/20 text-cyan-700 border-2 border-cyan-500/30">
          <div className="h-2 w-2 rounded-full bg-cyan-600"></div>
          New
        </span>
      case 'in_progress':
        return <span className="px-3 py-1.5 inline-flex items-center gap-1.5 text-xs font-black rounded-xl bg-yellow-500/20 text-yellow-700 border-2 border-yellow-500/30">
          <div className="h-2 w-2 rounded-full bg-yellow-600"></div>
          In Progress
        </span>
      case 'resolved':
        return <span className="px-3 py-1.5 inline-flex items-center gap-1.5 text-xs font-black rounded-xl bg-green-500/20 text-green-700 border-2 border-green-500/30">
          <div className="h-2 w-2 rounded-full bg-green-600"></div>
          Resolved
        </span>
      case 'archived':
        return <span className="px-3 py-1.5 inline-flex items-center gap-1.5 text-xs font-black rounded-xl bg-gray-500/20 text-gray-700 border-2 border-gray-500/30">
          <div className="h-2 w-2 rounded-full bg-gray-600"></div>
          Archived
        </span>
      default:
        return <span className="px-3 py-1.5 inline-flex items-center gap-1.5 text-xs font-black rounded-xl bg-gray-500/20 text-gray-700 border-2 border-gray-500/30">Unknown</span>
    }
  }

  // Get priority badge
  const getPriorityBadge = (priority: string) => {
    switch (priority) {
      case 'high':
        return <span className="px-3 py-1.5 inline-flex items-center text-xs font-black rounded-xl bg-red-500/20 text-red-700 border-2 border-red-500/30">High</span>
      case 'medium':
        return <span className="px-3 py-1.5 inline-flex items-center text-xs font-black rounded-xl bg-yellow-500/20 text-yellow-700 border-2 border-yellow-500/30">Medium</span>
      case 'low':
        return <span className="px-3 py-1.5 inline-flex items-center text-xs font-black rounded-xl bg-green-500/20 text-green-700 border-2 border-green-500/30">Low</span>
      default:
        return <span className="px-3 py-1.5 inline-flex items-center text-xs font-black rounded-xl bg-gray-500/20 text-gray-700 border-2 border-gray-500/30">Unknown</span>
    }
  }

  // Get type label
  const getTypeLabel = (type: EnquiryType) => {
    switch (type) {
      case 'general':
        return 'General'
      case 'membership':
        return 'Membership'
      case 'classes':
        return 'Classes'
      case 'personal_training':
        return 'Personal Training'
      case 'feedback':
        return 'Feedback'
      case 'other':
        return 'Other'
      default:
        return type
    }
  }

  // Get source icon
  const getSourceIcon = (source: string) => {
    switch (source) {
      case 'email':
        return <Mail className="h-4 w-4 text-gray-500" />
      case 'phone':
        return <Phone className="h-4 w-4 text-brand-light-blue" />
      case 'website':
        return <MessageSquare className="h-4 w-4 text-green-500" />
      case 'in_person':
        return <User className="h-4 w-4 text-purple-500" />
      case 'social_media':
        return <MessageSquare className="h-4 w-4 text-pink-500" />
      default:
        return <MessageSquare className="h-4 w-4 text-gray-400" />
    }
  }

  if (status === "loading" || isLoading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="flex flex-col items-center gap-4">
          <Loader2 className="h-8 w-8 animate-spin text-[#87CEEB]" />
          <p className="text-gray-600 font-semibold">Loading enquiries...</p>
        </div>
      </div>
    )
  }
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin', 'front_desk']
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  // Calculate stats
  const totalEnquiries = enquiries.length
  const newEnquiries = enquiries.filter(e => e.status === 'new').length
  const inProgressEnquiries = enquiries.filter(e => e.status === 'in_progress').length
  const resolvedEnquiries = enquiries.filter(e => e.status === 'resolved').length

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
            Enquiries Management
          </h1>
          <p className="text-base text-gray-600 font-semibold">
            Manage and respond to member enquiries
          </p>
        </div>
        <button
          onClick={() => router.push('/admin/enquiries/new')}
          className="btn-glass-primary flex items-center"
        >
          <Plus className="h-5 w-5 mr-2" />
          New Enquiry
        </button>
      </div>

      {/* Stats Cards */}
      <div className="grid gap-6 md:grid-cols-4">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Enquiries</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <MessageSquare className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{totalEnquiries}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-cyan opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #06B6D430 0%, #06B6D420 100%)', border: '1px solid #06B6D430' }}>
                <MailOpen className="h-6 w-6 text-[#06B6D4]" />
              </div>
            </div>
            <div className="stat-number mb-3">{newEnquiries}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">In Progress</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <ClockIcon className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3">{inProgressEnquiries}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Resolved</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <CheckCircle2 className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">{resolvedEnquiries}</div>
          </div>
        </div>
      </div>

      {/* Search and Filters */}
      <div className="glass-card-premium p-6">
        <div className="flex flex-col sm:flex-row gap-4 mb-4">
          <div className="flex-1 relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
            <input
              type="text"
              placeholder="Search by name, email, subject, or message..."
              className="w-full pl-10 pr-3 py-2 bg-white/50 border-white/20 rounded-xl focus:bg-white/70 focus:border-[#87CEEB]/60 text-sm font-semibold"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          <select
            className="w-full sm:w-[160px] bg-white/50 border-white/20 rounded-xl px-3 py-2 text-sm font-semibold focus:bg-white/70 focus:border-[#87CEEB]/60"
            value={selectedStatus}
            onChange={(e) => setSelectedStatus(e.target.value as EnquiryStatus | 'all')}
          >
            <option value="all">All Statuses</option>
            <option value="new">New</option>
            <option value="in_progress">In Progress</option>
            <option value="resolved">Resolved</option>
            <option value="archived">Archived</option>
          </select>
          
          <select
            className="w-full sm:w-[160px] bg-white/50 border-white/20 rounded-xl px-3 py-2 text-sm font-semibold focus:bg-white/70 focus:border-[#87CEEB]/60"
            value={selectedType}
            onChange={(e) => setSelectedType(e.target.value as EnquiryType | 'all')}
          >
            <option value="all">All Types</option>
            <option value="general">General</option>
            <option value="membership">Membership</option>
            <option value="classes">Classes</option>
            <option value="personal_training">Personal Training</option>
            <option value="feedback">Feedback</option>
            <option value="other">Other</option>
          </select>
          
          <select
            className="w-full sm:w-[140px] bg-white/50 border-white/20 rounded-xl px-3 py-2 text-sm font-semibold focus:bg-white/70 focus:border-[#87CEEB]/60"
            value={selectedPriority}
            onChange={(e) => setSelectedPriority(e.target.value)}
          >
            <option value="all">All Priorities</option>
            <option value="high">High</option>
            <option value="medium">Medium</option>
            <option value="low">Low</option>
          </select>
        </div>
        
        <div className="flex justify-between items-center">
          <div className="text-sm text-gray-500">
            {filteredEnquiries.length} {filteredEnquiries.length === 1 ? 'enquiry' : 'enquiries'} found
          </div>
          <div className="flex space-x-2">
            {isBulkAction ? (
              <div className="flex space-x-2">
                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue/20 text-brand-light-blue">
                  {selectedEnquiries.length} selected
                </span>
                <button
                  onClick={() => handleBulkStatusUpdate('in_progress')}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-yellow-700 bg-yellow-100 hover:bg-yellow-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-yellow-500 disabled:opacity-50"
                  disabled={isProcessing}
                >
                  <ClockIcon className="h-3 w-3 mr-1" />
                  Mark In Progress
                </button>
                <button
                  onClick={() => handleBulkStatusUpdate('resolved')}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-green-700 bg-green-100 hover:bg-green-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 disabled:opacity-50"
                  disabled={isProcessing}
                >
                  <Check className="h-3 w-3 mr-1" />
                  Mark Resolved
                </button>
                <button
                  onClick={() => handleBulkStatusUpdate('archived')}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-gray-700 bg-gray-100 hover:bg-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500 disabled:opacity-50"
                  disabled={isProcessing}
                >
                  <Archive className="h-3 w-3 mr-1" />
                  Archive
                </button>
                <button
                  onClick={() => {
                    setSelectedEnquiries([])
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
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded shadow-sm text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
              >
                Bulk Actions
              </button>
            )}
          </div>
        </div>
      </div>

      {/* Enquiries List */}
      <div className="glass-card-premium p-6">
        {filteredEnquiries.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-12 text-center">
            <MessageSquare className="h-16 w-16 text-gray-300 mb-4" />
            <h3 className="text-lg font-bold text-gray-900 mb-2">No enquiries found</h3>
            <p className="text-gray-600 font-semibold">
              {searchTerm || selectedStatus !== 'all' || selectedType !== 'all' || selectedPriority !== 'all'
                ? 'Try adjusting your filters'
                : 'Get started by creating a new enquiry'}
            </p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <Table>
              <TableHeader>
                <TableRow className="border-white/10 hover:bg-white/5">
                  <TableHead className="font-black text-gray-900">
                    <input
                      type="checkbox"
                      className="h-4 w-4 text-[#87CEEB] focus:ring-[#87CEEB] border-gray-300 rounded"
                      checked={selectedEnquiries.length === currentItems.length && currentItems.length > 0}
                      onChange={toggleSelectAll}
                    />
                  </TableHead>
                  <TableHead className="font-black text-gray-900">Enquiry</TableHead>
                  <TableHead className="font-black text-gray-900">Status</TableHead>
                  <TableHead className="font-black text-gray-900">Priority</TableHead>
                  <TableHead className="font-black text-gray-900">Date</TableHead>
                  <TableHead className="font-black text-gray-900 text-right">Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {currentItems.map((enquiry) => (
                  <TableRow 
                    key={enquiry.id} 
                    className={`border-white/10 hover:bg-white/5 cursor-pointer ${selectedEnquiry?.id === enquiry.id ? 'bg-[#87CEEB]/10' : ''}`}
                    onClick={() => {
                      setSelectedEnquiry(enquiry)
                      setIsDetailOpen(true)
                    }}
                  >
                    <TableCell onClick={(e) => e.stopPropagation()}>
                      <input
                        type="checkbox"
                        className="h-4 w-4 text-[#87CEEB] focus:ring-[#87CEEB] border-gray-300 rounded"
                        checked={selectedEnquiries.includes(enquiry.id)}
                        onChange={() => toggleEnquirySelection(enquiry.id)}
                        onClick={(e) => e.stopPropagation()}
                      />
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 flex items-center justify-center border-2 border-[#87CEEB]/30">
                          {enquiry.source === 'email' ? (
                            <Mail className="h-5 w-5 text-[#87CEEB]" />
                          ) : enquiry.source === 'phone' ? (
                            <Phone className="h-5 w-5 text-[#87CEEB]" />
                          ) : (
                            <MessageSquare className="h-5 w-5 text-[#87CEEB]" />
                          )}
                        </div>
                        <div>
                          <div className="font-black text-gray-900">{enquiry.subject}</div>
                          <div className="text-sm text-gray-600 font-semibold">{enquiry.name}</div>
                          <div className="text-xs text-gray-500 font-semibold">{getTypeLabel(enquiry.type)}</div>
                        </div>
                      </div>
                    </TableCell>
                    <TableCell>
                      {getStatusBadge(enquiry.status)}
                    </TableCell>
                    <TableCell>
                      {getPriorityBadge(enquiry.priority)}
                    </TableCell>
                    <TableCell>
                      <div className="text-sm font-semibold text-gray-700">{formatDate(enquiry.createdAt, false)}</div>
                      <div className="text-xs text-gray-500 font-semibold">{formatTimeAgo(enquiry.createdAt)}</div>
                    </TableCell>
                    <TableCell className="text-right">
                      <Button
                        variant="ghost"
                        size="sm"
                        onClick={(e) => {
                          e.stopPropagation()
                          setSelectedEnquiry(enquiry)
                          setIsDetailOpen(true)
                        }}
                        className="btn-glass-premium text-gray-700 font-bold text-xs"
                      >
                        View
                      </Button>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </div>
        )}
        
        {/* Pagination */}
        {filteredEnquiries.length > itemsPerPage && (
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
                    {Math.min(indexOfLastItem, filteredEnquiries.length)}
                  </span>{' '}
                  of <span className="font-medium">{filteredEnquiries.length}</span> results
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
                  
                  {Array.from({ length: Math.min(5, totalPages) }, (_, i) => {
                    // Show first page, last page, and pages around current page
                    let pageNum: number
                    if (totalPages <= 5) {
                      pageNum = i + 1
                    } else if (currentPage <= 3) {
                      pageNum = i + 1
                    } else if (currentPage >= totalPages - 2) {
                      pageNum = totalPages - 4 + i
                    } else {
                      pageNum = currentPage - 2 + i
                    }
                    
                    return (
                      <button
                        key={pageNum}
                        onClick={() => setCurrentPage(pageNum)}
                        className={`relative inline-flex items-center px-4 py-2 border ${
                          currentPage === pageNum
                            ? 'z-10 bg-brand-light-blue/20 border-brand-light-blue text-brand-light-blue'
                            : 'bg-white border-gray-300 text-gray-500 hover:bg-gray-50'
                        } text-sm font-medium`}
                      >
                        {pageNum}
                      </button>
                    )
                  })}
                  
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

      {/* Enquiry Detail Side Panel */}
      {selectedEnquiry && (
        <div className={`fixed inset-0 overflow-hidden z-50 ${isDetailOpen ? 'block' : 'hidden'}`}>
          <div className="absolute inset-0 overflow-hidden">
            <div 
              className="absolute inset-0 bg-gray-500 bg-opacity-75 transition-opacity" 
              onClick={() => {
                setIsDetailOpen(false)
                setIsReplying(false)
              }}
            ></div>
            <div className="fixed inset-y-0 right-0 pl-10 max-w-full flex">
              <div className="w-screen max-w-2xl">
                <div className="h-full flex flex-col bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700-xl overflow-y-scroll">
                  <div className="flex-1 py-6 overflow-y-auto">
                    <div className="px-4 sm:px-6">
                      <div className="flex items-start justify-between">
                        <h2 className="text-lg font-medium text-white">Enquiry Details</h2>
                        <div className="ml-3 h-7 flex items-center">
                          <button
                            type="button"
                            className="bg-white rounded-md text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                            onClick={() => {
                              setIsDetailOpen(false)
                              setIsReplying(false)
                            }}
                          >
                            <span className="sr-only">Close panel</span>
                            <X className="h-6 w-6" aria-hidden="true" />
                          </button>
                        </div>
                      </div>
                    </div>

                    <div className="mt-8">
                      <div className="px-4 sm:px-6">
                        <div className="bg-white overflow-hidden">
                          <div className="px-4 py-5 sm:px-6 border-b border-gray-200">
                            <div className="flex justify-between items-start">
                              <div>
                                <h3 className="text-lg leading-6 font-medium text-white">
                                  {selectedEnquiry.subject}
                                </h3>
                                <p className="mt-1 max-w-2xl text-sm text-gray-500">
                                  From {selectedEnquiry.name} • {formatDate(selectedEnquiry.createdAt)}
                                </p>
                              </div>
                              <div className="flex space-x-2">
                                {getStatusBadge(selectedEnquiry.status)}
                                {getPriorityBadge(selectedEnquiry.priority)}
                              </div>
                            </div>
                          </div>
                          
                          <div className="px-4 py-5 sm:p-6">
                            <div className="grid grid-cols-1 gap-x-4 gap-y-4 sm:grid-cols-2">
                              <div>
                                <dt className="text-sm font-medium text-gray-500">From</dt>
                                <dd className="mt-1 text-sm text-white">{selectedEnquiry.name}</dd>
                              </div>
                              <div>
                                <dt className="text-sm font-medium text-gray-500">Email</dt>
                                <dd className="mt-1 text-sm text-white">{selectedEnquiry.email}</dd>
                              </div>
                              {selectedEnquiry.phone && (
                                <div>
                                  <dt className="text-sm font-medium text-gray-500">Phone</dt>
                                  <dd className="mt-1 text-sm text-white">{selectedEnquiry.phone}</dd>
                                </div>
                              )}
                              <div>
                                <dt className="text-sm font-medium text-gray-500">Type</dt>
                                <dd className="mt-1 text-sm text-white">{getTypeLabel(selectedEnquiry.type)}</dd>
                              </div>
                              <div>
                                <dt className="text-sm font-medium text-gray-500">Source</dt>
                                <dd className="mt-1 text-sm text-white flex items-center">
                                  {getSourceIcon(selectedEnquiry.source)}
                                  <span className="ml-2 capitalize">{selectedEnquiry.source.replace('_', ' ')}</span>
                                </dd>
                              </div>
                              <div>
                                <dt className="text-sm font-medium text-gray-500">Created</dt>
                                <dd className="mt-1 text-sm text-white">
                                  {formatDate(selectedEnquiry.createdAt)}
                                  <span className="text-gray-500 ml-2">({formatTimeAgo(selectedEnquiry.createdAt)})</span>
                                </dd>
                              </div>
                              {selectedEnquiry.lastContacted && (
                                <div>
                                  <dt className="text-sm font-medium text-gray-500">Last Contacted</dt>
                                  <dd className="mt-1 text-sm text-white">
                                    {formatDate(selectedEnquiry.lastContacted)}
                                    <span className="text-gray-500 ml-2">({formatTimeAgo(selectedEnquiry.lastContacted)})</span>
                                  </dd>
                                </div>
                              )}
                              {selectedEnquiry.assignedTo && (
                                <div>
                                  <dt className="text-sm font-medium text-gray-500">Assigned To</dt>
                                  <dd className="mt-1 text-sm text-white">
                                    {staffMembers.find(s => s.id === selectedEnquiry.assignedTo)?.name || selectedEnquiry.assignedTo}
                                  </dd>
                                </div>
                              )}
                            </div>
                            
                            <div className="mt-6">
                              <dt className="text-sm font-medium text-gray-500">Message</dt>
                              <dd className="mt-1 text-sm text-white whitespace-pre-line">
                                {selectedEnquiry.message}
                              </dd>
                            </div>
                            
                            {selectedEnquiry.tags && selectedEnquiry.tags.length > 0 && (
                              <div className="mt-4">
                                <dt className="text-sm font-medium text-gray-500">Tags</dt>
                                <dd className="mt-1">
                                  <div className="flex flex-wrap gap-2">
                                    {selectedEnquiry.tags.map((tag, index) => (
                                      <span key={index} className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                                        {tag}
                                      </span>
                                    ))}
                                  </div>
                                </dd>
                              </div>
                            )}
                            
                            <div className="mt-6">
                              <div className="flex justify-between items-center">
                                <h3 className="text-sm font-medium text-white">Notes</h3>
                                <button
                                  type="button"
                                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-brand-light-blue bg-brand-light-blue/20 hover:bg-brand-light-blue/30 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                                  onClick={(e) => {
                                    e.stopPropagation()
                                    const note = prompt('Add a note:')
                                    if (note) {
                                      const updatedNote = `[${format(new Date(), 'MMM d, yyyy h:mm a')}] ${session?.user?.name || 'System'}: ${note}\n${selectedEnquiry.notes || ''}`
                                      const updatedEnquiry = {
                                        ...selectedEnquiry,
                                        notes: updatedNote,
                                        updatedAt: new Date().toISOString()
                                      }
                                      setEnquiries(enquiries.map(e => 
                                        e.id === selectedEnquiry.id ? updatedEnquiry : e
                                      ))
                                      setSelectedEnquiry(updatedEnquiry)
                                      toast.success("Note added successfully")
                                    }
                                  }}
                                >
                                  <Plus className="h-3 w-3 mr-1" />
                                  Add Note
                                </button>
                              </div>
                              <div className="mt-2 bg-gray-50 p-3 rounded-md max-h-40 overflow-y-auto">
                                {selectedEnquiry.notes ? (
                                  <div className="text-sm text-gray-700 whitespace-pre-line">
                                    {selectedEnquiry.notes}
                                  </div>
                                ) : (
                                  <p className="text-sm text-gray-500 italic">No notes yet</p>
                                )}
                              </div>
                            </div>
                          </div>
                          
                          <div className="px-4 py-4 sm:px-6 border-t border-gray-200 bg-gray-50">
                            <div className="flex flex-wrap justify-between gap-2">
                              <div className="flex space-x-2">
                                <select
                                  value={selectedEnquiry.status}
                                  onChange={(e) => {
                                    const status = e.target.value as EnquiryStatus
                                    const updatedEnquiry = {
                                      ...selectedEnquiry,
                                      status,
                                      updatedAt: new Date().toISOString()
                                    }
                                    setEnquiries(enquiries.map(e => 
                                      e.id === selectedEnquiry.id ? updatedEnquiry : e
                                    ))
                                    setSelectedEnquiry(updatedEnquiry)
                                    toast.success(`Status updated to ${status.replace('_', ' ')}`)
                                  }}
                                  className="block pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md"
                                >
                                  <option value="new">New</option>
                                  <option value="in_progress">In Progress</option>
                                  <option value="resolved">Resolved</option>
                                  <option value="archived">Archived</option>
                                </select>
                                
                                <select
                                  value={selectedEnquiry.assignedTo || ''}
                                  onChange={(e) => {
                                    const staffId = e.target.value
                                    const staff = staffMembers.find(s => s.id === staffId)
                                    const updatedEnquiry = {
                                      ...selectedEnquiry,
                                      assignedTo: staffId || undefined,
                                      status: staffId ? 'in_progress' : selectedEnquiry.status,
                                      updatedAt: new Date().toISOString()
                                    }
                                    setEnquiries(enquiries.map(e => 
                                      e.id === selectedEnquiry.id ? updatedEnquiry : e
                                    ))
                                    setSelectedEnquiry(updatedEnquiry)
                                    toast.success(`Assigned to ${staff?.name || 'Unassigned'}`)
                                  }}
                                  className="block pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md"
                                >
                                  <option value="">Assign to...</option>
                                  {staffMembers.map(staff => (
                                    <option key={staff.id} value={staff.id}>
                                      {staff.name} ({staff.role})
                                    </option>
                                  ))}
                                </select>
                                
                                <select
                                  value={selectedEnquiry.priority}
                                  onChange={(e) => {
                                    const priority = e.target.value as 'low' | 'medium' | 'high'
                                    const updatedEnquiry = {
                                      ...selectedEnquiry,
                                      priority,
                                      updatedAt: new Date().toISOString()
                                    }
                                    setEnquiries(enquiries.map(e => 
                                      e.id === selectedEnquiry.id ? updatedEnquiry : e
                                    ))
                                    setSelectedEnquiry(updatedEnquiry)
                                    toast.success(`Priority updated to ${priority}`)
                                  }}
                                  className="block pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md"
                                >
                                  <option value="low">Low Priority</option>
                                  <option value="medium">Medium Priority</option>
                                  <option value="high">High Priority</option>
                                </select>
                              </div>
                              
                              <div className="flex space-x-2">
                                <button
                                  type="button"
                                  onClick={() => {
                                    if (confirm('Are you sure you want to delete this enquiry? This action cannot be undone.')) {
                                      setEnquiries(enquiries.filter(e => e.id !== selectedEnquiry.id))
                                      setIsDetailOpen(false)
                                      toast.success('Enquiry deleted successfully')
                                    }
                                  }}
                                  className="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-red-700 bg-red-100 hover:bg-red-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                                >
                                  <Trash2 className="h-4 w-4 mr-1" />
                                  Delete
                                </button>
                                
                                <button
                                  type="button"
                                  onClick={() => {
                                    setIsReplying(!isReplying)
                                    setReplyMessage(`\n\n--\nOriginal message:\n${selectedEnquiry.message}`)
                                  }}
                                  className="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                                >
                                  <Reply className="h-4 w-4 mr-1" />
                                  {isReplying ? 'Cancel Reply' : 'Reply'}
                                </button>
                              </div>
                            </div>
                            
                            {isReplying && (
                              <div className="mt-4">
                                <label htmlFor="reply-message" className="block text-sm font-medium text-gray-700">
                                  Your Reply
                                </label>
                                <div className="mt-1">
                                  <textarea
                                    id="reply-message"
                                    rows={6}
                                    className="shadow-sm focus:ring-brand-light-blue focus:border-brand-light-blue block w-full sm:text-sm border border-gray-300 rounded-md"
                                    placeholder="Type your reply here..."
                                    value={replyMessage}
                                    onChange={(e) => setReplyMessage(e.target.value)}
                                  />
                                </div>
                                <div className="mt-2 flex justify-end space-x-3">
                                  <button
                                    type="button"
                                    onClick={() => setIsReplying(false)}
                                    className="inline-flex items-center px-3 py-2 border border-gray-300 shadow-sm text-sm leading-4 font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                                  >
                                    Cancel
                                  </button>
                                  <button
                                    type="button"
                                    onClick={handleReply}
                                    disabled={isProcessing || !replyMessage.trim()}
                                    className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed"
                                  >
                                    {isProcessing ? (
                                      <>
                                        <Loader2 className="animate-spin -ml-1 mr-2 h-4 w-4" />
                                        Sending...
                                      </>
                                    ) : (
                                      <>
                                        <Mail className="-ml-1 mr-2 h-4 w-4" />
                                        Send Reply
                                      </>
                                    )}
                                  </button>
                                </div>
                              </div>
                            )}
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
