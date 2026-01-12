"use client"

import { useState, useEffect, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query"
import { enquiriesApi, staffApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { useDebounce } from "@/hooks/useDebounce"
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
  AlertCircle,
  UserCheck,
  Edit,
  FileText,
  Bell,
  AlertTriangle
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

interface FollowupEntry {
  id: string
  date: string
  time: string
  notes: string
  callbackDate?: string
  callbackTime?: string
  createdBy?: string
  createdAt: string
}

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
  // Follow-up fields
  callbackDate?: string
  callbackTime?: string
  followupHistory?: FollowupEntry[]
  lastFollowupAt?: string
  nextFollowupDate?: string
  completedAt?: string
  convertedToMemberId?: string
  convertedAt?: string
  // Extended form fields
  first_name?: string
  middle_name?: string
  surname?: string
  address?: string
  pin_code?: string
  date_of_birth?: string
  occupation?: string
  gender?: string
  marital_status?: string
  height?: string
  weight?: string
  bmi?: string
  contactDetails?: string
  [key: string]: any // Allow additional fields from form
}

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
  const [activeTab, setActiveTab] = useState<'details' | 'followups' | 'edit'>('details')
  const [callbackDate, setCallbackDate] = useState('')
  const [callbackTime, setCallbackTime] = useState('')
  const [followupNotes, setFollowupNotes] = useState('')
  const [followupHistory, setFollowupHistory] = useState<FollowupEntry[]>([])

  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()
  const queryClient = useQueryClient()
  
  // Debounce search term to reduce API calls
  const debouncedSearchTerm = useDebounce(searchTerm, 500)

  // Get location_id for queries
      const userLocationId = session?.user?.location_id || null
  const locationId = isSuperAdmin ? selectedLocation : userLocationId

  // Real-time data fetching with React Query and polling
  const { data: enquiriesData, isLoading: enquiriesLoading, error: enquiriesError, refetch: refetchEnquiries } = useQuery({
    queryKey: ['enquiries', selectedStatus, selectedType, debouncedSearchTerm, locationId],
    queryFn: async () => {
      const [enquiriesResponse, staffResponse] = await Promise.all([
        enquiriesApi.getAll({
          status: selectedStatus !== 'all' ? selectedStatus : undefined,
          type: selectedType !== 'all' ? selectedType : undefined,
          search: debouncedSearchTerm || undefined,
          location_id: locationId || undefined,
        }),
        staffApi.getAll().catch((err) => {
          console.warn('⚠️ [ENQUIRIES] Failed to fetch staff, continuing without staff data:', err)
          return { data: [] }
        })
      ])

      let enquiriesData = Array.isArray(enquiriesResponse.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      
      // Filter by location on client side as fallback
      if (!isSuperAdmin && userLocationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId);
      } else if (isSuperAdmin && locationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === locationId);
      }

      return {
        enquiries: enquiriesData.map((e: any) => ({
          id: e.id || e._id,
          name: e.name || `${e.first_name || ''} ${e.surname || ''}`.trim() || 'Unknown',
          email: e.email || '',
          phone: e.phone || '',
          subject: e.interest || e.subject || 'Enquiry',
          message: e.notes || e.message || e.interest || '',
          type: e.enquiry_type || e.type || 'general',
          status: e.status || 'new',
          assignedTo: e.assigned_to || e.assigned_counselor_id || e.assignedTo,
          createdAt: e.created_at || e.createdAt || new Date().toISOString(),
          updatedAt: e.updated_at || e.updatedAt || e.created_at || new Date().toISOString(),
          notes: e.notes || '',
          source: e.source || 'website',
          priority: e.priority || 'medium',
          lastContacted: e.last_contacted || e.lastContacted,
          tags: e.tags || [],
          callbackDate: e.callback_date || e.callbackDate,
          callbackTime: e.callback_time || e.callbackTime,
          followupHistory: Array.isArray(e.followup_history) ? e.followup_history : [],
          lastFollowupAt: e.last_followup_at || e.lastFollowupAt,
          nextFollowupDate: e.next_followup_date || e.nextFollowupDate,
          completedAt: e.completed_at || e.completedAt,
          convertedToMemberId: e.converted_to_member_id || e.convertedToMemberId,
          convertedAt: e.converted_at || e.convertedAt,
          first_name: e.first_name,
          middle_name: e.middle_name,
          surname: e.surname,
          address: e.address,
          pin_code: e.pin_code,
          date_of_birth: e.date_of_birth,
          occupation: e.occupation,
          gender: e.gender,
          marital_status: e.marital_status,
          height: e.height,
          weight: e.weight,
          bmi: e.bmi,
          contactDetails: e.contact_details || e.phone,
          ...e,
        })),
        staff: staffData.map((s: any) => ({
          id: s.id || s._id,
          name: `${s.first_name || s.firstName} ${s.last_name || s.lastName}`,
          role: s.role || s.job_title || 'Staff',
        }))
      }
    },
    enabled: status === "authenticated" && !!session,
    retry: 1,
  })

  // Update local state when query data changes
  useEffect(() => {
    if (enquiriesData) {
      setEnquiries(enquiriesData.enquiries)
      setStaffMembers(enquiriesData.staff)
    }
  }, [enquiriesData])

  // Set loading state
  useEffect(() => {
    setIsLoading(enquiriesLoading)
  }, [enquiriesLoading])

  // Handle errors
  useEffect(() => {
    if (enquiriesError) {
      const error: any = enquiriesError
      console.error('❌ [ENQUIRIES] Error fetching enquiries:', error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view enquiries.');
      } else if (error?.response?.status === 401) {
        toast.error('Authentication failed. Please log in again.');
      } else {
        const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || error?.message || 'Failed to fetch enquiries'
        toast.error(errorMessage)
      }
    }
  }, [enquiriesError])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'back_office']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    // Handle refresh param from form submission
    if (typeof window !== 'undefined') {
      const urlParams = new URLSearchParams(window.location.search)
      const refreshParam = urlParams.get('refresh')
      if (refreshParam) {
        refetchEnquiries()
        const url = new URL(window.location.href)
        url.searchParams.delete('refresh')
        window.history.replaceState({}, '', url.toString())
      }
    }
  }, [status, session, router, refetchEnquiries])

  // Helper function to refetch enquiries (for mutations)
  const refetchEnquiriesData = () => {
    queryClient.invalidateQueries({ queryKey: ['enquiries'] })
  }

  // Filter enquiries based on search and filters (using debounced search)
  const filteredEnquiries = useMemo(() => {
    return enquiries.filter(enquiry => {
      const matchesSearch = 
        !debouncedSearchTerm ||
        enquiry.name.toLowerCase().includes(debouncedSearchTerm.toLowerCase()) ||
        enquiry.email.toLowerCase().includes(debouncedSearchTerm.toLowerCase()) ||
        enquiry.subject.toLowerCase().includes(debouncedSearchTerm.toLowerCase()) ||
        enquiry.message.toLowerCase().includes(debouncedSearchTerm.toLowerCase()) ||
        enquiry.id.toLowerCase().includes(debouncedSearchTerm.toLowerCase())
    
      const matchesStatus = selectedStatus === 'all' || enquiry.status === selectedStatus
      const matchesType = selectedType === 'all' || enquiry.type === selectedType
      const matchesPriority = selectedPriority === 'all' || enquiry.priority === selectedPriority
      
      return matchesSearch && matchesStatus && matchesType && matchesPriority
    })
  }, [enquiries, debouncedSearchTerm, selectedStatus, selectedType, selectedPriority])

  // Pagination
  const indexOfLastItem = currentPage * itemsPerPage
  const indexOfFirstItem = indexOfLastItem - itemsPerPage
  const currentItems = filteredEnquiries.slice(indexOfFirstItem, indexOfLastItem)
  const totalPages = Math.ceil(filteredEnquiries.length / itemsPerPage)

  // Initialize followup data when enquiry is selected
  useEffect(() => {
    if (selectedEnquiry) {
      setFollowupHistory(selectedEnquiry.followupHistory || [])
      setCallbackDate(selectedEnquiry.callbackDate || '')
      setCallbackTime(selectedEnquiry.callbackTime || '')
      setActiveTab('details') // Reset to details tab when enquiry changes
    }
  }, [selectedEnquiry?.id])

  // Handle status update
  const updateEnquiryStatus = async (id: string, status: EnquiryStatus) => {
    try {
      setIsProcessing(true)
      const updateData: any = { status }
      
      // If marking as resolved, set completed_at and schedule follow-up
      if (status === 'resolved') {
        const currentEnquiry = enquiries.find(e => e.id === id)
        if (!currentEnquiry?.completedAt) {
          updateData.completed_at = new Date().toISOString()
          // Set next follow-up to 24 hours from now
          const nextFollowup = new Date()
          nextFollowup.setHours(nextFollowup.getHours() + 24)
          updateData.next_followup_date = format(nextFollowup, 'yyyy-MM-dd')
          updateData.followup_notification_sent = false
        }
      }
      
      await enquiriesApi.update(id, updateData)
      
      // Refresh data from server to ensure consistency
      refetchEnquiriesData()
      
      // Update selected enquiry if it's the one being updated
      if (selectedEnquiry && selectedEnquiry.id === id) {
        const updatedEnquiry = enquiries.find(e => e.id === id)
        if (updatedEnquiry) {
          setSelectedEnquiry(updatedEnquiry)
          if (updatedEnquiry.followupHistory) {
            setFollowupHistory(updatedEnquiry.followupHistory)
          }
        }
      }
      
      toast.success(`Enquiry marked as ${status.replace('_', ' ')}`)
    } catch (error: any) {
      console.error('Error updating enquiry status:', error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || 'Failed to update enquiry status'
      toast.error(errorMessage)
    } finally {
      setIsProcessing(false)
    }
  }

  // Handle assign to staff - use update endpoint with dynamic refresh
  const assignToStaff = async (id: string, staffId: string) => {
    try {
      setIsProcessing(true)
      const currentEnquiry = enquiries.find(e => e.id === id)
      // Use update endpoint to assign (assigned_counselor_id is the field name in backend)
      await enquiriesApi.update(id, { 
        assigned_counselor_id: staffId || null,
        status: staffId ? 'in_progress' : (currentEnquiry?.status || 'new')
      })
      
      // Refresh data from server to ensure consistency
      refetchEnquiriesData()
      
      // Update selected enquiry if it's the one being updated
      if (selectedEnquiry && selectedEnquiry.id === id) {
        const updatedEnquiry = enquiries.find(e => e.id === id)
        if (updatedEnquiry) {
          setSelectedEnquiry(updatedEnquiry)
        }
      }
      
      const staff = staffMembers.find(s => s.id === staffId)
      toast.success(`Assigned to ${staff?.name || 'Unassigned'}`)
    } catch (error: any) {
      console.error('Error assigning enquiry:', error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || 'Failed to assign enquiry'
      toast.error(errorMessage)
    } finally {
      setIsProcessing(false)
    }
  }

  // Handle reply - adds reply as a note and updates last contacted
  const handleReply = async () => {
    if (!selectedEnquiry || !replyMessage.trim()) return
    
    try {
      setIsProcessing(true)
      const replyNote = `[${format(new Date(), 'MMM d, yyyy h:mm a')}] Reply from ${session?.user?.name || 'System'}:\n${replyMessage}\n\n${selectedEnquiry.notes || ''}`
      
      // Update via API with note and status change
      await enquiriesApi.update(selectedEnquiry.id, { 
        notes: replyNote,
        status: selectedEnquiry.status === 'new' ? 'in_progress' : selectedEnquiry.status
      })
      
      // Refresh data from server
      refetchEnquiriesData()
      
      // Update selected enquiry
      const updatedEnquiry = enquiries.find(e => e.id === selectedEnquiry.id)
      if (updatedEnquiry) {
        setSelectedEnquiry(updatedEnquiry)
      }
      
      setReplyMessage("")
      setIsReplying(false)
      toast.success("Reply sent successfully")
    } catch (error: any) {
      console.error('Error sending reply:', error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || 'Failed to send reply'
      toast.error(errorMessage)
    } finally {
      setIsProcessing(false)
    }
  }

  // Add follow-up entry
  const addFollowup = async () => {
    if (!selectedEnquiry) return
    
    try {
      setIsProcessing(true)
      const followupEntry: FollowupEntry = {
        id: `followup-${Date.now()}`,
        date: format(new Date(), 'yyyy-MM-dd'),
        time: format(new Date(), 'HH:mm'),
        notes: followupNotes,
        callbackDate: callbackDate || undefined,
        callbackTime: callbackTime || undefined,
        createdBy: session?.user?.name || session?.user?.email || 'System',
        createdAt: new Date().toISOString()
      }
      
      const updatedHistory = [followupEntry, ...(selectedEnquiry.followupHistory || [])]
      const updateData: any = {
        followup_history: updatedHistory,
        last_followup_at: new Date().toISOString(),
        callback_date: callbackDate || null,
        callback_time: callbackTime || null,
      }
      
      // If callback date is set, update next follow-up date
      if (callbackDate) {
        updateData.next_followup_date = callbackDate
      }
      
      // If enquiry is completed, set completed_at and trigger 24-hour notification
      if (selectedEnquiry.status === 'resolved' || selectedEnquiry.status === 'in_progress') {
        // Check if this is marking as completed
        if (!selectedEnquiry.completedAt) {
          updateData.completed_at = new Date().toISOString()
          // Set next follow-up to 24 hours from now
          const nextFollowup = new Date()
          nextFollowup.setHours(nextFollowup.getHours() + 24)
          updateData.next_followup_date = format(nextFollowup, 'yyyy-MM-dd')
          updateData.followup_notification_sent = false
        }
      }
      
      await enquiriesApi.update(selectedEnquiry.id, updateData)
      
      const updatedEnquiry: Enquiry = {
        ...selectedEnquiry,
        followupHistory: updatedHistory,
        lastFollowupAt: new Date().toISOString(),
        callbackDate: callbackDate || undefined,
        callbackTime: callbackTime || undefined,
        nextFollowupDate: callbackDate || selectedEnquiry.nextFollowupDate,
        completedAt: updateData.completed_at || selectedEnquiry.completedAt,
        updatedAt: new Date().toISOString()
      }
      
      setEnquiries(enquiries.map(e => 
        e.id === selectedEnquiry.id ? updatedEnquiry : e
      ))
      setSelectedEnquiry(updatedEnquiry)
      setFollowupNotes('')
      setCallbackDate('')
      setCallbackTime('')
      toast.success('Follow-up added successfully')
    } catch (error: any) {
      toast.error(error?.response?.data?.message || 'Failed to add follow-up')
    } finally {
      setIsProcessing(false)
    }
  }

  // Convert enquiry to registration
  const convertToRegistration = async () => {
    if (!selectedEnquiry) return
    
    try {
      setIsProcessing(true)
      // Navigate to member registration form with enquiry data as query params
      const enquiryData = encodeURIComponent(JSON.stringify({
        enquiryId: selectedEnquiry.id,
        firstName: selectedEnquiry.first_name || selectedEnquiry.name?.split(' ')[0] || '',
        middleName: selectedEnquiry.middle_name || '',
        surname: selectedEnquiry.surname || selectedEnquiry.name?.split(' ').slice(1).join(' ') || '',
        fullName: selectedEnquiry.name || `${selectedEnquiry.first_name || ''} ${selectedEnquiry.surname || ''}`.trim(),
        email: selectedEnquiry.email || '',
        phone: selectedEnquiry.phone || selectedEnquiry.contactDetails || '',
        mobile: selectedEnquiry.phone || selectedEnquiry.contactDetails || '',
        address: selectedEnquiry.address || '',
        pinCode: selectedEnquiry.pin_code || '',
        dateOfBirth: selectedEnquiry.date_of_birth || '',
        gender: selectedEnquiry.gender || 'male',
        occupation: selectedEnquiry.occupation || '',
        height: selectedEnquiry.height || '',
        weight: selectedEnquiry.weight || '',
        bmi: selectedEnquiry.bmi || '',
        maritalStatus: selectedEnquiry.marital_status || 'single',
      }))
      
      router.push(`/admin/members/new?enquiry=${enquiryData}&return=/back-office/enquiries`)
      setIsDetailOpen(false)
    } catch (error: any) {
      toast.error('Failed to convert enquiry to registration')
      console.error(error)
    } finally {
      setIsProcessing(false)
    }
  }

  // Check if follow-up is overdue (more than 24 hours past next_followup_date)
  const isFollowupOverdue = (enquiry: Enquiry): boolean => {
    if (!enquiry.nextFollowupDate || !enquiry.completedAt) return false
    const nextFollowup = new Date(enquiry.nextFollowupDate)
    const now = new Date()
    const hoursDiff = (now.getTime() - nextFollowup.getTime()) / (1000 * 60 * 60)
    return hoursDiff > 24
  }

  // Check if follow-up notification should be shown (24 hours after completion)
  const shouldShowFollowupNotification = (enquiry: Enquiry): boolean => {
    if (!enquiry.completedAt || !enquiry.nextFollowupDate) return false
    const nextFollowup = new Date(enquiry.nextFollowupDate)
    const now = new Date()
    const hoursDiff = (now.getTime() - nextFollowup.getTime()) / (1000 * 60 * 60)
    return hoursDiff >= 0 && hoursDiff <= 24 && !enquiry.followupHistory?.some(f => {
      const followupDate = new Date(f.createdAt)
      return followupDate > nextFollowup
    })
  }

  // Add note to enquiry
  const addNote = async () => {
    if (!selectedEnquiry || !newNote.trim()) return
    
    try {
      setIsProcessing(true)
      const updatedNote = `[${format(new Date(), 'MMM d, yyyy h:mm a')}] ${session?.user?.name || 'System'}: ${newNote}\n${selectedEnquiry.notes || ''}`
      
      // Update via API
      await enquiriesApi.update(selectedEnquiry.id, { notes: updatedNote })
      
      // Refresh data from server
      refetchEnquiriesData()
      
      // Update selected enquiry
      const updatedEnquiry = enquiries.find(e => e.id === selectedEnquiry.id)
      if (updatedEnquiry) {
        setSelectedEnquiry(updatedEnquiry)
      }
      
      setNewNote("")
      toast.success("Note added successfully")
    } catch (error: any) {
      console.error('Error adding note:', error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || 'Failed to add note'
      toast.error(errorMessage)
    } finally {
      setIsProcessing(false)
    }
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
  const handleBulkStatusUpdate = async (status: EnquiryStatus) => {
    if (selectedEnquiries.length === 0) {
      toast.warning("Please select at least one enquiry")
      return
    }
    
    try {
      setIsProcessing(true)
      // Update all selected enquiries via API
      await Promise.all(
        selectedEnquiries.map(id => enquiriesApi.update(id, { status }))
      )
      
      // Update local state
      setEnquiries(enquiries.map(enquiry => 
        selectedEnquiries.includes(enquiry.id)
          ? { 
              ...enquiry, 
              status: status as EnquiryStatus, 
              updatedAt: new Date().toISOString() 
            }
          : enquiry
      ) as Enquiry[])
      
      // Update selected enquiry if it's in the bulk selection
      if (selectedEnquiry && selectedEnquiries.includes(selectedEnquiry.id)) {
        setSelectedEnquiry({ ...selectedEnquiry, status: status as EnquiryStatus, updatedAt: new Date().toISOString() })
      }
      
      setSelectedEnquiries([])
      setIsBulkAction(false)
      toast.success(`Updated ${selectedEnquiries.length} enquiry(s) to ${status.replace('_', ' ')}`)
    } catch (error: any) {
      toast.error(error?.response?.data?.message || 'Failed to update enquiries')
    } finally {
      setIsProcessing(false)
    }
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
  
  const allowedRolesCheck = ['admin', 'super_admin', 'superadmin', 'front_desk', 'back_office']
  if (status === "unauthenticated" || !allowedRolesCheck.includes(session?.user?.role || '')) {
    return null
  }

  // Calculate stats
  const totalEnquiries = enquiries.length
  const newEnquiries = enquiries.filter(e => e.status === 'new').length
  const inProgressEnquiries = enquiries.filter(e => e.status === 'in_progress').length
  const resolvedEnquiries = enquiries.filter(e => e.status === 'resolved').length

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
            Enquiries Management
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage and respond to member enquiries
          </p>
          </div>
          <button
            onClick={() => router.push('/admin/enquiries/new?return=/back-office/enquiries')}
          className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
          <Plus className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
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
                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue text-white border border-brand-light-blue">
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
                className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded shadow-sm text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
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

      {/* Enquiry Detail Modal - Centered */}
      {selectedEnquiry && isDetailOpen && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4 z-50 overflow-y-auto" style={{ minHeight: '100vh' }}>
          <div className="glass-card-premium rounded-2xl shadow-xl w-full max-w-4xl border-2 border-white/60 my-auto max-h-[90vh] flex flex-col" style={{ marginTop: 'auto', marginBottom: 'auto' }} onClick={(e) => e.stopPropagation()}>
            {/* Modal Header */}
            <div className="px-6 py-4 border-b border-white/20 flex items-center justify-between flex-shrink-0">
              <div>
                <h2 className="text-xl font-black text-gray-900">
                  {selectedEnquiry.name || 'Enquiry Details'}
                </h2>
                <p className="text-sm text-gray-600 mt-1">
                  {formatDate(selectedEnquiry.createdAt)} • {formatTimeAgo(selectedEnquiry.createdAt)}
                </p>
              </div>
              <button
                type="button"
                className="text-gray-400 hover:text-gray-500 transition-colors"
                onClick={() => {
                  setIsDetailOpen(false)
                  setIsReplying(false)
                  setSelectedEnquiry(null)
                }}
              >
                <span className="sr-only">Close</span>
                <X className="h-6 w-6" />
              </button>
            </div>
            
            {/* Modal Content - Scrollable */}
            <div className="flex-1 overflow-y-auto px-6 py-4">
              <div className="space-y-6">
                {/* Header with Status Badges */}
                <div className="flex justify-between items-start">
                  <div>
                    <h3 className="text-lg leading-6 font-black text-gray-900">
                      {selectedEnquiry.subject || selectedEnquiry.message || 'Enquiry'}
                    </h3>
                    <p className="mt-1 max-w-2xl text-sm text-gray-600">
                      From {selectedEnquiry.name} • {formatDate(selectedEnquiry.createdAt)}
                    </p>
                  </div>
                  <div className="flex space-x-2">
                    {getStatusBadge(selectedEnquiry.status)}
                    {getPriorityBadge(selectedEnquiry.priority)}
                  </div>
                </div>
                
                {/* Follow-up Warning */}
                {selectedEnquiry.completedAt && (isFollowupOverdue(selectedEnquiry) || shouldShowFollowupNotification(selectedEnquiry)) && (
                  <div className="flex items-center gap-2 px-3 py-2 bg-red-100 border border-red-300 rounded-md">
                    <AlertTriangle className="h-4 w-4 text-red-600" />
                    <span className="text-sm font-medium text-red-900">
                      {isFollowupOverdue(selectedEnquiry)
                        ? '⚠️ Follow-up overdue! Customer should have been called 24+ hours ago.' 
                        : '⚠️ Follow-up required: Call customer within 24 hours of completion.'}
                      </span>
                  </div>
                )}

                {/* Tabs */}
                <div className="border-b border-white/20">
                  <nav className="flex -mb-px">
                    <button
                      onClick={() => setActiveTab('details')}
                      className={`py-4 px-6 text-center border-b-2 font-medium text-sm transition-colors ${
                        activeTab === 'details'
                          ? 'border-brand-light-blue text-brand-light-blue'
                          : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                      }`}
                    >
                      <FileText className="h-4 w-4 inline-block mr-2" />
                      Details
                    </button>
                    <button
                      onClick={() => setActiveTab('followups')}
                      className={`py-4 px-6 text-center border-b-2 font-medium text-sm transition-colors ${
                        activeTab === 'followups'
                          ? 'border-brand-light-blue text-brand-light-blue'
                          : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                      }`}
                    >
                      <Clock className="h-4 w-4 inline-block mr-2" />
                      Follow-ups
                      {selectedEnquiry.nextFollowupDate && shouldShowFollowupNotification(selectedEnquiry) && (
                        <span className="ml-1 inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
                          !
                        </span>
                      )}
                    </button>
                    <button
                      onClick={() => setActiveTab('edit')}
                      className={`py-4 px-6 text-center border-b-2 font-medium text-sm transition-colors ${
                        activeTab === 'edit'
                          ? 'border-brand-light-blue text-brand-light-blue'
                          : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                      }`}
                    >
                      <Edit className="h-4 w-4 inline-block mr-2" />
                      Edit
                    </button>
                  </nav>
                </div>

                {/* Tab Content */}
                {activeTab === 'details' && (
                  <div className="space-y-6">
                    <div className="grid grid-cols-1 gap-x-4 gap-y-4 sm:grid-cols-2">
                      <div>
                        <dt className="text-sm font-medium text-gray-500">From</dt>
                        <dd className="mt-1 text-sm text-gray-900">{selectedEnquiry.name}</dd>
                      </div>
                      <div>
                        <dt className="text-sm font-medium text-gray-500">Email</dt>
                        <dd className="mt-1 text-sm text-gray-900">{selectedEnquiry.email}</dd>
                      </div>
                      {selectedEnquiry.phone && (
                        <div>
                          <dt className="text-sm font-medium text-gray-500">Phone</dt>
                          <dd className="mt-1 text-sm text-gray-900">{selectedEnquiry.phone}</dd>
                        </div>
                      )}
                      <div>
                        <dt className="text-sm font-medium text-gray-500">Type</dt>
                        <dd className="mt-1 text-sm text-gray-900">{getTypeLabel(selectedEnquiry.type)}</dd>
                      </div>
                      <div>
                        <dt className="text-sm font-medium text-gray-500">Source</dt>
                        <dd className="mt-1 text-sm text-gray-900 flex items-center">
                          {getSourceIcon(selectedEnquiry.source)}
                          <span className="ml-2 capitalize">{selectedEnquiry.source.replace('_', ' ')}</span>
                        </dd>
                      </div>
                      <div>
                        <dt className="text-sm font-medium text-gray-500">Created</dt>
                        <dd className="mt-1 text-sm text-gray-900">
                          {formatDate(selectedEnquiry.createdAt)}
                          <span className="text-gray-500 ml-2">({formatTimeAgo(selectedEnquiry.createdAt)})</span>
                        </dd>
                      </div>
                      {selectedEnquiry.lastContacted && (
                        <div>
                          <dt className="text-sm font-medium text-gray-500">Last Contacted</dt>
                          <dd className="mt-1 text-sm text-gray-900">
                            {formatDate(selectedEnquiry.lastContacted)}
                            <span className="text-gray-500 ml-2">({formatTimeAgo(selectedEnquiry.lastContacted)})</span>
                          </dd>
                        </div>
                      )}
                      {selectedEnquiry.assignedTo && (
                        <div>
                          <dt className="text-sm font-medium text-gray-500">Assigned To</dt>
                          <dd className="mt-1 text-sm text-gray-900">
                            {staffMembers.find(s => s.id === selectedEnquiry.assignedTo)?.name || selectedEnquiry.assignedTo}
                          </dd>
                        </div>
                      )}
                    </div>
                    
                    <div className="mt-6">
                      <dt className="text-sm font-medium text-gray-500">Message</dt>
                      <dd className="mt-1 text-sm text-gray-900 whitespace-pre-line">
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
                    
                    {/* Reply Section */}
                    <div className="mt-6">
                      <div className="flex justify-between items-center mb-2">
                        <h3 className="text-sm font-medium text-gray-900">Reply</h3>
                        {!isReplying && (
                          <button
                            type="button"
                            onClick={() => setIsReplying(true)}
                            className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue shadow-sm"
                          >
                            <Reply className="h-3 w-3 mr-1" />
                            Reply
                          </button>
                        )}
                      </div>
                      {isReplying && (
                        <div className="space-y-2">
                          <textarea
                            value={replyMessage}
                            onChange={(e) => setReplyMessage(e.target.value)}
                            rows={4}
                            placeholder="Type your reply message..."
                            className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                          />
                          <div className="flex justify-end gap-2">
                            <button
                              type="button"
                              onClick={() => {
                                setIsReplying(false)
                                setReplyMessage("")
                              }}
                              className="inline-flex items-center px-3 py-1.5 border border-gray-300 text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500"
                            >
                              Cancel
                            </button>
                            <button
                              type="button"
                              onClick={handleReply}
                              disabled={isProcessing || !replyMessage.trim()}
                              className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50"
                            >
                              {isProcessing ? (
                                <>
                                  <Loader2 className="h-3 w-3 mr-1 animate-spin" />
                                  Sending...
                                </>
                              ) : (
                                <>
                                  <Reply className="h-3 w-3 mr-1" />
                                  Send Reply
                                </>
                              )}
                            </button>
                          </div>
                        </div>
                      )}
                    </div>

                    <div className="mt-6">
                      <div className="flex justify-between items-center">
                        <h3 className="text-sm font-medium text-gray-900">Notes</h3>
                        <div className="flex gap-2">
                          <input
                            type="text"
                            value={newNote}
                            onChange={(e) => setNewNote(e.target.value)}
                            onKeyPress={(e) => {
                              if (e.key === 'Enter' && newNote.trim()) {
                                addNote()
                              }
                            }}
                            placeholder="Type a note and press Enter..."
                            className="flex-1 px-2 py-1 text-xs border border-gray-300 rounded focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue"
                          />
                          <button
                            type="button"
                            onClick={addNote}
                            disabled={isProcessing || !newNote.trim()}
                            className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 shadow-sm"
                          >
                            <Plus className="h-3 w-3 mr-1" />
                            Add
                          </button>
                        </div>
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
                )}
                
                {activeTab === 'followups' && (
                  <div className="space-y-6">
                    {/* Follow-up Information */}
                    {selectedEnquiry.nextFollowupDate && (
                      <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
                        <div className="flex items-center gap-2">
                          <Bell className="h-5 w-5 text-blue-600" />
                          <div>
                            <p className="text-sm font-bold text-blue-900">Next Follow-up Scheduled</p>
                            <p className="text-sm text-blue-700">
                              {formatDate(selectedEnquiry.nextFollowupDate, false)}
                              {selectedEnquiry.callbackTime && ` at ${selectedEnquiry.callbackTime}`}
                            </p>
                          </div>
                        </div>
                      </div>
                    )}

                    {/* Add New Follow-up Form - Visible to all */}
                    <div className="glass-card-premium p-6">
                      <h3 className="text-lg font-black text-gray-900 mb-4">Add Follow-up</h3>
                      <div className="space-y-4">
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                          <div>
                            <label className="block text-sm font-medium text-gray-700 mb-2">
                              Callback Date
                            </label>
                            <input
                              type="date"
                              value={callbackDate}
                              onChange={(e) => setCallbackDate(e.target.value)}
                              className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                            />
                          </div>
                          <div>
                            <label className="block text-sm font-medium text-gray-700 mb-2">
                              Callback Time
                            </label>
                            <input
                              type="time"
                              value={callbackTime}
                              onChange={(e) => setCallbackTime(e.target.value)}
                              className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                            />
                          </div>
                        </div>
                        <div>
                          <label className="block text-sm font-medium text-gray-700 mb-2">
                            Follow-up Notes
                          </label>
                          <textarea
                            value={followupNotes}
                            onChange={(e) => setFollowupNotes(e.target.value)}
                            rows={4}
                            placeholder="Enter follow-up notes..."
                            className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue text-sm"
                          />
                        </div>
                        <div className="flex justify-end">
                          <button
                            type="button"
                            onClick={addFollowup}
                            disabled={isProcessing || !followupNotes.trim()}
                            className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50 disabled:cursor-not-allowed"
                          >
                            {isProcessing ? (
                              <>
                                <Loader2 className="h-4 w-4 mr-2 animate-spin" />
                                Adding...
                              </>
                            ) : (
                              <>
                                <Plus className="h-4 w-4 mr-2" />
                                Add Follow-up
                              </>
                            )}
                          </button>
                        </div>
                      </div>
                    </div>

                    {/* Follow-up History - Only visible to admin/superadmin/back_office */}
                    {(session?.user?.role === 'admin' || session?.user?.role === 'superadmin' || session?.user?.role === 'super_admin' || session?.user?.role === 'back_office') && (
                      <div className="glass-card-premium p-6">
                        <h3 className="text-lg font-black text-gray-900 mb-4">Follow-up History</h3>
                        {followupHistory && followupHistory.length > 0 ? (
                          <div className="space-y-4">
                            {followupHistory.map((followup, index) => (
                              <div
                                key={followup.id || index}
                                className="border border-white/20 rounded-lg p-4 bg-white/5 hover:bg-white/10 transition-colors"
                              >
                                <div className="flex items-start justify-between">
                                  <div className="flex-1">
                                    <div className="flex items-center gap-2 mb-2">
                                      <Clock className="h-4 w-4 text-gray-500" />
                                      <span className="text-sm font-bold text-gray-900">
                                        {formatDate(followup.date, false)} at {followup.time}
                                      </span>
                                      {followup.createdBy && (
                                        <span className="text-xs text-gray-500 font-semibold">
                                          by {followup.createdBy}
                                        </span>
                                      )}
                                    </div>
                                    {followup.notes && (
                                      <p className="text-sm text-gray-700 mt-2 whitespace-pre-line">
                                        {followup.notes}
                                      </p>
                                    )}
                                    {(followup.callbackDate || followup.callbackTime) && (
                                      <div className="mt-2 flex items-center gap-4 text-xs text-gray-600">
                                        {followup.callbackDate && (
                                          <span className="flex items-center gap-1">
                                            <Calendar className="h-3 w-3" />
                                            Next: {formatDate(followup.callbackDate, false)}
                                          </span>
                                        )}
                                        {followup.callbackTime && (
                                          <span className="flex items-center gap-1">
                                            <Clock className="h-3 w-3" />
                                            {followup.callbackTime}
                                          </span>
                                        )}
                                      </div>
                                    )}
                                  </div>
                                </div>
                              </div>
                            ))}
                          </div>
                        ) : (
                          <div className="text-center py-8">
                            <Clock className="h-12 w-12 text-gray-300 mx-auto mb-4" />
                            <p className="text-sm font-semibold text-gray-600">No follow-ups recorded yet</p>
                            <p className="text-xs text-gray-500 mt-1">Add your first follow-up using the form above</p>
                          </div>
                        )}
                      </div>
                    )}
                  </div>
                )}
                
                {activeTab === 'edit' && (
                  <div className="space-y-6">
                    <div className="text-center py-8">
                      <p className="text-gray-600 mb-4">Click the button below to edit this enquiry form</p>
                    <button 
                        onClick={() => {
                          if (selectedEnquiry) {
                            setIsDetailOpen(false)
                            router.push(`/admin/enquiries/new?id=${selectedEnquiry.id}&edit=true&return=/back-office/enquiries`)
                          }
                        }}
                        className="btn-glass-primary inline-flex items-center gap-2 px-6 py-3 rounded-xl text-sm font-bold transition-all"
                      >
                        <Edit className="h-5 w-5" />
                        Edit Enquiry Form
                    </button>
                    </div>
                  </div>
                )}
              </div>
            </div>
            
            {/* Modal Footer */}
            <div className="px-6 py-4 border-t border-white/20 bg-white/10 backdrop-blur-sm flex-shrink-0">
              <div className="flex flex-wrap justify-between gap-2">
                <div className="flex space-x-2">
                  <select
                    value={selectedEnquiry.status}
                    onChange={(e) => {
                      const status = e.target.value as EnquiryStatus
                      updateEnquiryStatus(selectedEnquiry.id, status)
                    }}
                    disabled={isProcessing}
                    className="block pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md disabled:opacity-50"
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
                      assignToStaff(selectedEnquiry.id, staffId)
                    }}
                    disabled={isProcessing}
                    className="block pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md disabled:opacity-50"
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
                    onChange={async (e) => {
                      const priority = e.target.value as 'low' | 'medium' | 'high'
                      try {
                        setIsProcessing(true)
                        await enquiriesApi.update(selectedEnquiry.id, { priority })
                        
                        // Refresh data from server
                        refetchEnquiriesData()
                        
                        // Update selected enquiry
                        const updatedEnquiry = enquiries.find(e => e.id === selectedEnquiry.id)
                        if (updatedEnquiry) {
                          setSelectedEnquiry(updatedEnquiry)
                        }
                        
                        toast.success(`Priority updated to ${priority}`)
                      } catch (error: any) {
                        console.error('Error updating priority:', error)
                        const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || 'Failed to update priority'
                        toast.error(errorMessage)
                      } finally {
                        setIsProcessing(false)
                      }
                    }}
                    disabled={isProcessing}
                    className="block pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md disabled:opacity-50"
                  >
                    <option value="low">Low Priority</option>
                    <option value="medium">Medium Priority</option>
                    <option value="high">High Priority</option>
                  </select>
                </div>
                
                <div className="flex space-x-2">
                    <button 
                    type="button"
                    onClick={async () => {
                      if (confirm('Are you sure you want to delete this enquiry? This action cannot be undone.')) {
                        try {
                          setIsProcessing(true)
                          await enquiriesApi.delete(selectedEnquiry.id)
                          
                          // Remove from local state
                          setEnquiries(enquiries.filter(e => e.id !== selectedEnquiry.id))
                          
                          // Close modal and clear selection
                          setIsDetailOpen(false)
                          setSelectedEnquiry(null)
                          
                          // Refresh the list to ensure consistency
                          refetchEnquiriesData()
                          
                          toast.success('Enquiry deleted successfully')
                        } catch (error: any) {
                          console.error('Error deleting enquiry:', error)
                          const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || 'Failed to delete enquiry'
                          toast.error(errorMessage)
                        } finally {
                          setIsProcessing(false)
                        }
                      }
                    }}
                    disabled={isProcessing}
                    className="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-red-700 bg-red-100 hover:bg-red-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50"
                  >
                    <Trash2 className="h-4 w-4 mr-1" />
                    Delete
                  </button>
                  
                  <button
                    type="button"
                    onClick={() => handleReply()}
                    disabled={isProcessing || !replyMessage.trim()}
                    className="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-brand-light-blue hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50"
                  >
                    <Reply className="h-4 w-4 mr-1" />
                    Reply
                  </button>
                  
                  <button
                    type="button"
                    onClick={convertToRegistration}
                    disabled={isProcessing}
                    className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-green-600 hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 disabled:opacity-50"
                  >
                    <UserCheck className="h-4 w-4 mr-2" />
                    Convert to Registration
                    </button>
                  </div>
                </div>
              </div>
            
        </div>
      </div>
      )}
    </div>
  )
}
