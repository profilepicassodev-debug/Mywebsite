"use client"

import { useState, useEffect, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { paymentsApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { useDebounce } from "@/hooks/useDebounce"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { Search, Filter, User, DollarSign, Calendar as CalendarIcon, Clock, Check, X, CreditCard, Receipt, Wallet, TrendingUp, Download, MoreVertical, Loader2, Plus, Trash2, Edit, ChevronDown } from "lucide-react"
import { StatusBadge } from "@/components/ui/status-badge"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"

type PaymentStatus = "completed" | "pending" | "failed" | "refunded"
type PaymentMethod = "credit_card" | "debit_card" | "bank_transfer" | "cash" | "other"

const paymentSchema = z.object({
  id: z.string().optional(),
  memberId: z.string().min(1, "Member is required"),
  amount: z.number().min(0.01, "Amount must be greater than 0"),
  paymentDate: z.string().or(z.date()),
  dueDate: z.string().or(z.date()).optional(),
  status: z.enum(["completed", "pending", "failed", "refunded"]).default("pending"),
  paymentMethod: z.enum(["credit_card", "debit_card", "bank_transfer", "cash", "other"]).default("cash"),
  paymentTypeId: z.string().min(1, "Payment type is required"),
  notes: z.string().optional(),
  receiptNumber: z.string().optional(),
  transactionId: z.string().optional(),
  invoiceNumber: z.string().optional(),
  description: z.string().optional(),
})

type Payment = z.infer<typeof paymentSchema>

type Member = {
  id: string
  name: string
  email: string
  phone: string
  membershipType: string
  membershipStatus: string
  joinDate: string
  memberCode?: string
  photoUrl?: string
}

// Mock data removed - using API calls

export default function PaymentsPage() {
  const router = useRouter()
  // User info from session (already defined above)
  const [payments, setPayments] = useState<Payment[]>([])
  const [members, setMembers] = useState<Member[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingPayment, setEditingPayment] = useState<Payment | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [statusFilter, setStatusFilter] = useState<string>("all")
  const [paymentTypeFilter, setPaymentTypeFilter] = useState<string>("all")
  const [dateRange, setDateRange] = useState({
    start: '', // Empty = no start date filter (all time)
    end: '' // Empty = no end date filter (all time)
  })
  const [selectedPayments, setSelectedPayments] = useState<string[]>([])
  const [isBulkAction, setIsBulkAction] = useState(false)
  const [isProcessing, setIsProcessing] = useState(false)
  const [showMemberDropdown, setShowMemberDropdown] = useState(false)
  const [memberSearchTerm, setMemberSearchTerm] = useState("")
  const [stats, setStats] = useState({
    totalRevenue: 0,
    pendingPayments: 0,
    completedPayments: 0,
    averagePayment: 0,
  })
  const [paymentTypes, setPaymentTypes] = useState<Array<{ id: string; code: string; name: string; description?: string; category?: string }>>([])
  const [isLoadingPaymentTypes, setIsLoadingPaymentTypes] = useState(false)

  const {
    register,
    handleSubmit,
    reset,
    setValue,
    watch,
    formState: { errors },
  } = useForm<Payment>({
    resolver: zodResolver(paymentSchema),
    defaultValues: {
      paymentDate: new Date().toISOString().split('T')[0],
      dueDate: undefined, // No default - let it be optional
      status: "pending",
      paymentMethod: "cash",
      amount: 0,
      paymentTypeId: "",
    },
  })

  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()
  const queryClient = useQueryClient()

  // Fetch payment types on mount
  useEffect(() => {
    const fetchPaymentTypes = async () => {
      setIsLoadingPaymentTypes(true)
      try {
        const types = await paymentsApi.getTypes()
        setPaymentTypes(types)
      } catch (error) {
        console.error('Error fetching payment types:', error)
        toast.error('Failed to load payment types')
      } finally {
        setIsLoadingPaymentTypes(false)
      }
    }
    fetchPaymentTypes()
  }, [])

  // Get location_id for queries
  const userLocationId = session?.user?.location_id || null
  const locationId = isSuperAdmin ? selectedLocation : userLocationId

  // Real-time data fetching with React Query
  const { data: paymentsData, isLoading: paymentsLoading, error: paymentsError, refetch: refetchPayments } = useRealtimeQuery<{
    payments: any[];
    members: any[];
    stats: {
      totalRevenue: number;
      pendingPayments: number;
      completedPayments: number;
      averagePayment: number;
    };
  }>(
    ['payments', statusFilter, paymentTypeFilter, dateRange.start, dateRange.end, locationId],
    async () => {
      // Get location_id: For location admins, use session location_id; for superadmins, use selectedLocation
      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      
      console.log('🔍 [PAYMENTS] Fetching payments with filters:', { 
        statusFilter, 
        dateRange, 
        locationId,
        isSuperAdmin
      })
      
      // Build params
      const paymentsParams: any = {
          status: statusFilter !== "all" ? statusFilter : undefined,
          // Only add date filters if they're set
          ...(dateRange.start && { dateFrom: dateRange.start }),
          ...(dateRange.end && { dateTo: dateRange.end }),
      };
      
      // NO location_id for members - show ALL members always
      const membersParams: any = { limit: 10000, page: 1 };
      const statsParams: any = {
          // Only add date filters if they're set
          ...(dateRange.start && { dateFrom: dateRange.start }),
          ...(dateRange.end && { dateTo: dateRange.end }),
      };
      
      // Payments and stats can still use location_id if needed, but NOT members
      if (locationId) {
        paymentsParams.location_id = locationId;
        statsParams.location_id = locationId;
        // NO membersParams.location_id - show ALL members
      }
      
      // Fetch payments and members in parallel
      const [paymentsResponse, membersResponse, statsResponse] = await Promise.allSettled([
        paymentsApi.getAll(paymentsParams),
        membersApi.getAll(membersParams),
        paymentsApi.getStats(statsParams),
      ])

      // Handle responses with error checking
      let paymentsData: any[] = [];
      let membersData: any[] = [];
      let statsData: any = null;
      
      if (paymentsResponse.status === 'fulfilled') {
        paymentsData = Array.isArray(paymentsResponse.value.data) 
          ? paymentsResponse.value.data 
          : (Array.isArray(paymentsResponse.value) ? paymentsResponse.value : []);
      } else {
        console.error('❌ [PAYMENTS] Error fetching payments:', paymentsResponse.reason);
        if (paymentsResponse.reason?.response?.status === 403 && locationId) {
          try {
            const retryResponse = await paymentsApi.getAll({
              status: statusFilter !== "all" ? statusFilter : undefined,
              dateFrom: dateRange.start,
              dateTo: dateRange.end,
            });
            paymentsData = Array.isArray(retryResponse.data) ? retryResponse.data : (Array.isArray(retryResponse) ? retryResponse : []);
          } catch (e) {
            console.error('Retry failed:', e);
          }
        }
        throw paymentsResponse.reason;
      }
      
      if (membersResponse.status === 'fulfilled') {
        const responseValue = membersResponse.value
        if (responseValue?.data) {
          if (Array.isArray(responseValue.data)) {
            membersData = responseValue.data
          } else if (responseValue.data?.data && Array.isArray(responseValue.data.data)) {
            membersData = responseValue.data.data
          }
        } else if (Array.isArray(responseValue)) {
          membersData = responseValue
        }
      } else {
        console.error('Error fetching members:', membersResponse.reason);
        // Always retry without location filter if fetch fails
        try {
          console.log('🔄 [ADMIN PAYMENTS] Retrying members fetch without location filter...');
          const retryResponse = await membersApi.getAll({ limit: 10000, page: 1 });
          if (retryResponse?.data) {
            if (Array.isArray(retryResponse.data)) {
              membersData = retryResponse.data;
            } else if (retryResponse.data?.data && Array.isArray(retryResponse.data.data)) {
              membersData = retryResponse.data.data;
            }
          } else if (Array.isArray(retryResponse)) {
            membersData = retryResponse;
          }
        } catch (e) {
          console.error('Retry failed:', e);
        }
      }
      
      if (statsResponse.status === 'fulfilled') {
        statsData = statsResponse.value.data || statsResponse.value;
      } else {
        console.error('Error fetching stats:', statsResponse.reason);
        if (statsResponse.reason?.response?.status === 403 && locationId) {
          try {
            const retryResponse = await paymentsApi.getStats({
              dateFrom: dateRange.start,
              dateTo: dateRange.end,
            });
            statsData = retryResponse.data || retryResponse;
          } catch (e) {
            console.error('Retry failed:', e);
          }
        }
      }
      
      // NO location filtering for members - show ALL members always
      // Payments can still be filtered by location if needed
      if (!isSuperAdmin && userLocationId) {
        paymentsData = paymentsData.filter((p: any) => p.location_id === userLocationId);
        // NO member filtering - show ALL members
      } else if (isSuperAdmin && locationId) {
        paymentsData = paymentsData.filter((p: any) => p.location_id === locationId);
        // NO member filtering - show ALL members
      }
      
      const mappedPayments = paymentsData.map((p: any) => ({
        id: p.id || p._id,
        memberId: p.member_id || p.memberId,
        amount: p.amount || 0,
        description: p.description || p.notes || 'Payment',
        paymentDate: p.payment_date || p.paymentDate,
        dueDate: p.due_date || p.dueDate,
        status: p.status || 'pending',
        paymentMethod: p.payment_method || p.paymentMethod || 'cash',
        paymentTypeId: p.payment_type_id || p.paymentTypeId || '',
        transactionId: p.transaction_id || p.transactionId,
        invoiceNumber: p.invoice_number || p.invoiceNumber,
        receiptNumber: p.receipt_number || p.receiptNumber,
        notes: p.notes,
        createdAt: p.created_at || p.createdAt,
        updatedAt: p.updated_at || p.updatedAt,
      }))

      const mappedMembers = membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName || ''} ${m.last_name || m.lastName || ''}`.trim() || 'Unknown Member',
        email: m.email || '',
        phone: m.phone || m.mobile || '',
        membershipType: m.membership_type || m.membershipType || 'regular',
        membershipStatus: m.membership_status || m.membershipStatus || 'active',
        joinDate: m.join_date || m.joinDate || new Date().toISOString(),
        memberCode: m.member_id || m.memberId || m.member_code || '',
      }))

      // Calculate stats
      let calculatedStats = {
        totalRevenue: 0,
        pendingPayments: 0,
        completedPayments: 0,
        averagePayment: 0,
      };

      if (statsData) {
        calculatedStats = {
          totalRevenue: statsData.totalRevenue || statsData.total_revenue || 0,
          pendingPayments: statsData.pendingPayments || statsData.pending_payments || 0,
          completedPayments: statsData.completedPayments || statsData.completed_payments || 0,
          averagePayment: statsData.averagePayment || statsData.average_payment || 0,
        };
      } else {
        const completedPayments = paymentsData.filter((p: any) => p.status === "completed");
        const totalRevenue = completedPayments.reduce((sum: number, p: any) => sum + (p.amount || 0), 0);
        calculatedStats = {
          totalRevenue,
          pendingPayments: paymentsData.filter((p: any) => p.status === "pending").length,
          completedPayments: completedPayments.length,
          averagePayment: completedPayments.length > 0 ? totalRevenue / completedPayments.length : 0,
        };
      }

      return {
        payments: mappedPayments,
        members: mappedMembers,
        stats: calculatedStats,
      };
    },
    {}
  )

  // Update local state when query data changes
  useEffect(() => {
    if (paymentsData) {
      console.log('📊 [PAYMENTS] Updating payments state:', {
        paymentsCount: paymentsData.payments?.length || 0,
        membersCount: paymentsData.members?.length || 0,
        stats: paymentsData.stats,
        samplePayment: paymentsData.payments?.[0],
        allPayments: paymentsData.payments
      })
      setPayments(paymentsData.payments || [])
      setMembers(paymentsData.members || [])
      setStats(paymentsData.stats || {
        totalRevenue: 0,
        pendingPayments: 0,
        completedPayments: 0,
        averagePayment: 0,
      })
    } else {
      console.log('⚠️ [PAYMENTS] paymentsData is null/undefined')
    }
  }, [paymentsData])

  // Set loading state
  useEffect(() => {
    setIsLoading(paymentsLoading)
  }, [paymentsLoading])

  // Handle errors
  useEffect(() => {
    if (paymentsError) {
      const error: any = paymentsError
      console.error('❌ [PAYMENTS] Error fetching data:', error);
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view payments.');
      } else {
        toast.error(error?.response?.data?.message || 'Failed to fetch payments');
      }
    }
  }, [paymentsError])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const userRole = session?.user?.role?.toLowerCase() || ''
    const allowedRoles = ['admin', 'superadmin', 'super_admin', 'accountant']
    if (status === "unauthenticated" || !allowedRoles.includes(userRole)) {
      router.push("/login")
      return
    }
  }, [status, session, router])

  // Close member dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      const target = event.target as HTMLElement
      if (!target.closest('[data-member-dropdown]')) {
        setShowMemberDropdown(false)
      }
    }
    if (showMemberDropdown) {
      document.addEventListener('mousedown', handleClickOutside)
      return () => document.removeEventListener('mousedown', handleClickOutside)
    }
  }, [showMemberDropdown])

  // Populate form when editing payment
  useEffect(() => {
    if (editingPayment && isDialogOpen) {
      // Reset form first
      reset()
      
      // Set all form values
      setValue('id', editingPayment.id)
      setValue('memberId', editingPayment.memberId, { shouldValidate: true })
      setValue('amount', editingPayment.amount, { shouldValidate: true })
      setValue('status', editingPayment.status || 'pending', { shouldValidate: true })
      setValue('paymentMethod', editingPayment.paymentMethod || 'cash', { shouldValidate: true })
      
      // Handle dates - convert to YYYY-MM-DD format if they exist
      if (editingPayment.paymentDate) {
        let paymentDate: string
        if (editingPayment.paymentDate instanceof Date) {
          paymentDate = editingPayment.paymentDate.toISOString().split('T')[0]
        } else if (typeof editingPayment.paymentDate === 'string') {
          // Handle ISO timestamp strings like "2026-01-03T12:00:00+00:00" or "2026-01-03T12:00:00Z"
          paymentDate = editingPayment.paymentDate.split('T')[0]
        } else {
          paymentDate = String(editingPayment.paymentDate)
        }
        setValue('paymentDate', paymentDate, { shouldValidate: true })
      }
      
      if (editingPayment.dueDate) {
        let dueDate: string
        if (editingPayment.dueDate instanceof Date) {
          dueDate = editingPayment.dueDate.toISOString().split('T')[0]
        } else if (typeof editingPayment.dueDate === 'string') {
          // Handle ISO timestamp strings like "2026-01-03T12:00:00+00:00" or "2026-01-03T12:00:00Z"
          dueDate = editingPayment.dueDate.split('T')[0]
        } else {
          dueDate = String(editingPayment.dueDate)
        }
        setValue('dueDate', dueDate)
      }
      
      // Set optional fields
      if (editingPayment.paymentTypeId) {
        setValue('paymentTypeId', editingPayment.paymentTypeId)
      }
      if (editingPayment.receiptNumber) {
        setValue('receiptNumber', editingPayment.receiptNumber)
      }
      if (editingPayment.notes) {
        setValue('notes', editingPayment.notes)
      }
    } else if (!editingPayment && isDialogOpen) {
      // Reset form for new payment
      reset({
        paymentDate: new Date().toISOString().split('T')[0],
        dueDate: undefined,
        status: 'pending',
        paymentMethod: 'cash',
        amount: 0,
        paymentTypeId: '',
      })
    }
  }, [editingPayment, isDialogOpen, setValue, reset])


  // Handle form submission
  const onSubmit = async (data: Payment) => {
    try {
      setIsProcessing(true)
      
      if (editingPayment) {
        // Update existing payment
        // Build update data - only include fields that have values
        const updateData: any = {
          member_id: data.memberId,
          amount: data.amount,
          payment_date: typeof data.paymentDate === 'string' ? data.paymentDate : (data.paymentDate as Date).toISOString().split('T')[0],
          status: data.status,
        }
        
        // Add optional fields only if they have values
        if (data.dueDate && data.dueDate !== '' && data.dueDate !== null && data.dueDate !== undefined) {
          const dueDateValue = typeof data.dueDate === 'string' ? data.dueDate : (data.dueDate as Date).toISOString().split('T')[0]
          if (dueDateValue && dueDateValue.trim() !== '') {
            updateData.due_date = dueDateValue
          }
        }
        if (data.paymentMethod) {
          updateData.payment_method = data.paymentMethod
        }
        if (data.paymentTypeId) {
          updateData.payment_type_id = data.paymentTypeId
        }
        if (data.receiptNumber) {
          updateData.receipt_number = data.receiptNumber
        }
        if (data.notes) {
          updateData.notes = data.notes
        }
        
        if (!editingPayment.id) return
        await paymentsApi.update(editingPayment.id, updateData)
        
        // Refresh data after update
        queryClient.invalidateQueries({ queryKey: ['payments'] })
        // Also manually refetch to ensure immediate update
        await refetchPayments()
        toast.success("Payment updated successfully")
      } else {
        // Create new payment
        // Filter out empty/undefined values to avoid backend errors
        const paymentData: any = {
          member_id: data.memberId,
          amount: data.amount,
          payment_date: typeof data.paymentDate === 'string' ? data.paymentDate : (data.paymentDate as Date).toISOString().split('T')[0],
          status: data.status || 'completed',
          location_id: session?.user?.location_id || undefined,
        }
        
        // Add optional fields only if they have values
        if (data.dueDate && data.dueDate !== '' && data.dueDate !== null && data.dueDate !== undefined) {
          const dueDateValue = typeof data.dueDate === 'string' ? data.dueDate : (data.dueDate as Date).toISOString().split('T')[0]
          if (dueDateValue && dueDateValue.trim() !== '') {
            paymentData.due_date = dueDateValue
          }
        }
        if (data.paymentMethod) {
          paymentData.payment_method = data.paymentMethod
        }
        if (data.paymentTypeId) {
          paymentData.payment_type_id = data.paymentTypeId
        }
        if (data.receiptNumber) {
          paymentData.receipt_number = data.receiptNumber
        }
        if (data.notes) {
          paymentData.notes = data.notes
        }
        
        const response = await paymentsApi.create(paymentData)
        const newPaymentId = response.data?.id || (response.data as any)?.id
        
        // Refresh data after creation
        queryClient.invalidateQueries({ queryKey: ['payments'] })
        // Also manually refetch to ensure immediate update
        await refetchPayments()
        toast.success("Payment recorded successfully")
      }
      
      // Reset form and close dialog
      reset()
      setEditingPayment(null)
      setMemberSearchTerm("")
      setShowMemberDropdown(false)
      setIsDialogOpen(false)
    } catch (error: any) {
      console.error("Error saving payment:", error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || error?.message || "Failed to save payment"
      toast.error(errorMessage)
      
      // Log detailed error for debugging
      if (error?.response?.data) {
        console.error("Payment creation error details:", {
          status: error.response.status,
          data: error.response.data,
          detail: error.response.data.detail,
          message: error.response.data.message
        })
      }
    } finally {
      setIsProcessing(false)
    }
  }

  // Update statistics
  const updateStats = (paymentList: Payment[]) => {
    const completedPayments = paymentList.filter(p => p.status === "completed")
    const totalRevenue = completedPayments.reduce((sum, p) => sum + (p.amount || 0), 0)
    
    setStats({
      totalRevenue,
      pendingPayments: paymentList.filter(p => p.status === "pending").length,
      completedPayments: completedPayments.length,
      averagePayment: completedPayments.length > 0 ? totalRevenue / completedPayments.length : 0,
    })
  }

  // Handle delete payment
  const handleDelete = async (id: string) => {
    if (window.confirm("Are you sure you want to delete this payment?")) {
      try {
        setIsProcessing(true)
        
        await paymentsApi.delete(id)
        
        // Refresh data after deletion
        queryClient.invalidateQueries({ queryKey: ['payments'] })
        // Also manually refetch to ensure immediate update
        await refetchPayments()
        toast.success("Payment deleted successfully")
      } catch (error: any) {
        console.error("Error deleting payment:", error)
        toast.error(error?.response?.data?.detail || "Failed to delete payment")
      } finally {
        setIsProcessing(false)
      }
    }
  }

  // Toggle payment selection for bulk actions
  const togglePaymentSelection = (id: string) => {
    setSelectedPayments(prev => 
      prev.includes(id)
        ? prev.filter(paymentId => paymentId !== id)
        : [...prev, id]
    )
  }

  // Toggle select all payments
  const toggleSelectAllPayments = () => {
    if (selectedPayments.length === filteredPayments.length) {
      setSelectedPayments([])
    } else {
      setSelectedPayments(filteredPayments.map(payment => payment.id!))
    }
  }

  // Handle bulk status update
  const handleBulkStatusUpdate = async (status: PaymentStatus) => {
    if (selectedPayments.length === 0) {
      toast.warning("Please select at least one payment")
      return
    }

    try {
      setIsProcessing(true)
      
      // In a real app, you would make an API call here
      // await api.put('/api/payments/bulk', { ids: selectedPayments, status })
      
      // For demo purposes, update local state
      const updatedPayments = payments.map(payment => 
        selectedPayments.includes(payment.id!)
          ? { 
              ...payment, 
              status,
              paymentDate: status === "completed" ? new Date().toISOString().split('T')[0] : payment.paymentDate,
              transactionId: status === "completed" && !payment.transactionId 
                ? "TXN" + Math.floor(100000 + Math.random() * 900000) 
                : payment.transactionId,
              receiptNumber: status === "completed" && !payment.receiptNumber
                ? "RCPT" + Math.floor(1000 + Math.random() * 9000)
                : payment.receiptNumber,
              updatedAt: new Date()
            }
          : payment
      )
      
      setPayments(updatedPayments)
      setSelectedPayments([])
      setIsBulkAction(false)
      toast.success(`Updated status for ${selectedPayments.length} payment(s) to ${status}`)
      
      // Update stats
      updateStats(updatedPayments)
    } catch (error) {
      console.error("Error updating payments in bulk:", error)
      toast.error("Failed to update payments")
    } finally {
      setIsProcessing(false)
    }
  }

  // Format currency in Indian Rupees
  const formatCurrency = (amount: number) => {
    return `₹${amount.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`
  }

  // Format date
  const formatDate = (dateString?: string | Date) => {
    if (!dateString) return '--/--/----'
    const date = new Date(dateString)
    return date.toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    })
  }

  // Get status badge
  const getStatusBadge = (status: string) => {
    return (
      <div className="inline-flex items-center gap-2">
        {status === 'completed' && <Check className="h-3.5 w-3.5 text-green-700" />}
        {status === 'pending' && <Clock className="h-3.5 w-3.5 text-yellow-700" />}
        {status === 'failed' && <X className="h-3.5 w-3.5 text-red-700" />}
        {status === 'refunded' && <Receipt className="h-3.5 w-3.5 text-brand-light-blue" />}
        <StatusBadge
          value={status}
          map={{
            completed: "green",
            pending: "yellow",
            failed: "red",
            refunded: "blue",
          }}
        />
      </div>
    )
  }

  // Get payment method icon
  const getPaymentMethodIcon = (method: string) => {
    switch (method) {
      case 'credit_card':
        return <CreditCard className="h-4 w-4 text-gray-500 mr-1" />
      case 'debit_card':
        return <CreditCard className="h-4 w-4 text-brand-light-blue mr-1" />
      case 'bank_transfer':
        return <Wallet className="h-4 w-4 text-green-500 mr-1" />
      case 'cash':
        return <DollarSign className="h-4 w-4 text-yellow-500 mr-1" />
      default:
        return <DollarSign className="h-4 w-4 text-gray-400 mr-1" />
    }
  }

  // Filter payments based on search and filters
  const filteredPayments = payments.filter(payment => {
    const member = members.find(m => m.id === payment.memberId)
    const matchesSearch = 
      !searchTerm ||
      payment.id?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      payment.transactionId?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      payment.invoiceNumber?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member?.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member?.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
      (payment.description || '').toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesStatus = statusFilter === "all" || payment.status === statusFilter
    
    const matchesPaymentType = paymentTypeFilter === "all" || payment.paymentTypeId === paymentTypeFilter
    
    const matchesDateRange = (() => {
      if (!dateRange.start && !dateRange.end) return true // No date filter
      
      if (!payment.paymentDate) return false // No payment date
      
      // Extract date part from payment date (handle ISO timestamps)
      const paymentDateStr = typeof payment.paymentDate === 'string' 
        ? payment.paymentDate.split('T')[0] 
        : payment.paymentDate
      
      const paymentDate = new Date(paymentDateStr)
      const startDate = dateRange.start ? new Date(dateRange.start) : null
      const endDate = dateRange.end ? new Date(dateRange.end) : null
      
      if (startDate && paymentDate < startDate) return false
      if (endDate && paymentDate > endDate) return false
      
      return true
    })()
    
    return matchesSearch && matchesStatus && matchesPaymentType && matchesDateRange
  })

  // Debug: Log filtered results
  console.log('✅ [PAYMENTS] Filtered results:', {
    filteredCount: filteredPayments.length,
    totalCount: payments.length,
    sampleFiltered: filteredPayments[0]
  })

  // Calculate total for filtered payments
  const filteredTotal = filteredPayments
    .filter(p => p.status === "completed")
    .reduce((sum, p) => sum + (p.amount || 0), 0)

  // Get member name by ID
  const getMemberName = (memberId: string) => {
    const member = members.find(m => m.id === memberId)
    return member ? member.name : "Unknown Member"
  }

  // Unified receipt download/print (same template as front desk)
  const handleDownloadReceipt = (payment: Payment, action: 'download' | 'print' = 'download') => {
    const member = members.find(m => m.id === payment.memberId)
    const receiptData = {
      id: payment.id,
      receipt_no: payment.receiptNumber || payment.id?.substring(0, 8).toUpperCase(),
      date: payment.paymentDate || new Date().toISOString(),
      member_id: member?.memberCode || '',
      member_name: member ? member.name : 'Unknown',
      amount: payment.amount || 0,
      payment_mode: payment.paymentMethod || 'cash',
      facility: payment.description || 'Membership',
      gstin: '27AAMFT8335K1ZI',
      sgst: payment.amount ? (payment.amount * 0.09).toFixed(2) : '0.00',
      cgst: payment.amount ? (payment.amount * 0.09).toFixed(2) : '0.00',
      total: payment.amount || 0,
      subtotal: payment.amount ? (payment.amount - (payment.amount * 0.18)).toFixed(2) : '0.00'
    }
    
    // Get logo path - use absolute URL for print window
    const logoUrl = typeof window !== 'undefined' ? `${window.location.origin}/TheXlGymlogo.png` : '/TheXlGymlogo.png'
    
    const receiptWindow = window.open('', '_blank')
    if (receiptWindow) {
      receiptWindow.document.write(`
        <!DOCTYPE html>
        <html>
        <head>
          <title>Receipt ${receiptData.receipt_no}</title>
          <meta charset="utf-8">
          <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            @page { 
              size: A4 landscape;
              margin: 0.5cm;
            }
            body { 
              font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen', 'Ubuntu', 'Cantarell', 'Fira Sans', 'Droid Sans', 'Helvetica Neue', sans-serif; 
              margin: 0; 
              padding: 0; 
              background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 50%, #f0f9ff 100%);
              font-size: 11px;
              -webkit-font-smoothing: antialiased;
              -moz-osx-font-smoothing: grayscale;
            }
            .receipt-container {
              width: 100%;
              max-width: 800px;
              margin: 0 auto;
              background: #ffffff;
              box-shadow: 0 15px 40px rgba(0,0,0,0.1), 0 5px 15px rgba(0,0,0,0.06);
              border: 1px solid rgba(135, 206, 235, 0.2);
            }
            .receipt { 
              background: #ffffff;
              padding: 0;
              width: 100%;
              position: relative;
            }
            .header { 
              background: linear-gradient(135deg, #5AB9EA 0%, #87CEEB 50%, #5AB9EA 100%);
              color: #ffffff; 
              padding: 16px 25px; 
              display: flex;
              align-items: center;
              gap: 20px;
              width: 100%;
              position: relative;
              overflow: hidden;
              box-shadow: 0 3px 15px rgba(90, 185, 234, 0.25);
            }
            .header::before {
              content: '';
              position: absolute;
              top: 0;
              left: 0;
              right: 0;
              bottom: 0;
              background: linear-gradient(135deg, rgba(255,255,255,0.1) 0%, transparent 50%, rgba(255,255,255,0.05) 100%);
              pointer-events: none;
            }
            .logo-container {
              background: #ffffff;
              padding: 8px;
              border-radius: 8px;
              flex-shrink: 0;
              box-shadow: 0 5px 15px rgba(0,0,0,0.12), 0 2px 6px rgba(0,0,0,0.08);
              border: 2px solid rgba(255,255,255,0.8);
              position: relative;
              z-index: 1;
            }
            .logo-container img {
              height: 50px;
              width: auto;
              display: block;
            }
            .header-right {
              flex: 1;
              position: relative;
              z-index: 1;
              display: flex;
              flex-direction: column;
              justify-content: center;
              gap: 10px;
            }
            .logo-text {
              margin-bottom: 0;
            }
            .logo-text h1 { 
              margin: 0 0 4px 0; 
              font-size: 26px; 
              font-weight: 900;
              letter-spacing: 1.2px;
              text-transform: uppercase;
              text-shadow: 0 2px 6px rgba(0,0,0,0.15);
              line-height: 1.2;
            }
            .logo-text .tagline { 
              margin: 0; 
              font-size: 12px; 
              font-weight: 600;
              opacity: 0.98;
              letter-spacing: 0.5px;
              font-style: italic;
            }
            .header-info {
              display: grid;
              grid-template-columns: repeat(2, 1fr);
              gap: 10px 20px;
              font-size: 11px;
              line-height: 1.6;
              align-items: start;
            }
            .header-info p {
              margin: 0;
              font-weight: 500;
              text-shadow: 0 1px 2px rgba(0,0,0,0.1);
              display: flex;
              align-items: flex-start;
              gap: 6px;
            }
            .header-info strong {
              font-weight: 700;
              opacity: 1;
              min-width: 60px;
              flex-shrink: 0;
            }
            .body { 
              background: #ffffff; 
              padding: 20px 25px; 
              width: 100%;
            }
            .receipt-title {
              text-align: center;
              margin-bottom: 18px;
              padding-bottom: 10px;
              border-bottom: 3px solid transparent;
              border-image: linear-gradient(90deg, transparent, #87CEEB 20%, #5AB9EA 50%, #87CEEB 80%, transparent) 1;
              position: relative;
            }
            .receipt-title::after {
              content: '';
              position: absolute;
              bottom: -3px;
              left: 50%;
              transform: translateX(-50%);
              width: 100px;
              height: 2px;
              background: linear-gradient(90deg, transparent, #5AB9EA, transparent);
            }
            .receipt-title h2 { 
              color: #1e40af; 
              font-size: 26px; 
              font-weight: 900;
              letter-spacing: 3px;
              margin: 0;
              text-shadow: 0 2px 3px rgba(30, 64, 175, 0.1);
            }
            .receipt-title .receipt-number {
              color: #5AB9EA;
              font-size: 11px;
              font-weight: 700;
              margin-top: 6px;
              letter-spacing: 0.8px;
            }
            .main-content {
              display: grid;
              grid-template-columns: 2.2fr 1fr;
              gap: 25px;
              margin-bottom: 18px;
            }
            .left-section {
              display: flex;
              flex-direction: column;
              gap: 12px;
            }
            .grid { 
              display: grid; 
              grid-template-columns: 1fr 1fr; 
              gap: 18px; 
              margin-bottom: 0;
            }
            .field { 
              margin-bottom: 12px; 
              position: relative;
            }
            .field label { 
              display: block; 
              font-weight: 800; 
              font-size: 9px; 
              color: #64748b; 
              margin-bottom: 5px;
              text-transform: uppercase;
              letter-spacing: 1px;
            }
            .field-value { 
              font-size: 13px; 
              font-weight: 700; 
              border-bottom: 2px solid transparent;
              border-image: linear-gradient(90deg, #87CEEB, #5AB9EA) 1;
              padding-bottom: 5px;
              color: #0f172a;
              min-height: 24px;
              letter-spacing: 0.2px;
            }
            .field-full {
              grid-column: 1 / -1;
            }
            .right-section {
              display: flex;
              flex-direction: column;
              gap: 0;
            }
            .breakdown { 
              margin: 0;
              background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
              border-radius: 10px;
              padding: 14px;
              border: 2px solid #e2e8f0;
              box-shadow: inset 0 2px 6px rgba(0,0,0,0.03), 0 3px 8px rgba(0,0,0,0.05);
            }
            .breakdown-title {
              font-weight: 900;
              font-size: 12px;
              color: #1e40af;
              margin-bottom: 10px;
              text-transform: uppercase;
              letter-spacing: 1.2px;
              text-align: center;
              padding-bottom: 8px;
              border-bottom: 2px solid #cbd5e1;
            }
            .breakdown-item { 
              display: flex; 
              justify-content: space-between; 
              align-items: center;
              padding: 10px 12px; 
              background: #ffffff;
              border-radius: 6px; 
              margin-bottom: 7px;
              border: 1.5px solid #e2e8f0;
              font-weight: 700;
              font-size: 12px;
              box-shadow: 0 1px 4px rgba(0,0,0,0.04);
              transition: all 0.2s ease;
            }
            .breakdown-item:last-child {
              margin-bottom: 0;
            }
            .breakdown-item.total {
              background: linear-gradient(135deg, #1e40af 0%, #3b82f6 50%, #2563eb 100%);
              color: #ffffff;
              font-size: 14px;
              font-weight: 900;
              border: none;
              box-shadow: 0 4px 15px rgba(30, 64, 175, 0.35), 0 2px 6px rgba(30, 64, 175, 0.25);
              letter-spacing: 0.4px;
            }
            .breakdown-item span { 
              font-weight: inherit; 
            }
            .footer-note {
              text-align: center;
              font-size: 9px;
              color: #64748b;
              font-style: italic;
              margin: 12px 0;
              padding: 8px;
              background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%);
              border-radius: 6px;
              border: 1px solid #fbbf24;
              box-shadow: 0 2px 6px rgba(251, 191, 36, 0.15);
              font-weight: 500;
            }
            .bottom-section {
              display: grid;
              grid-template-columns: 2fr 1fr;
              gap: 25px;
              margin-top: 18px;
              padding-top: 18px;
              border-top: 2px solid #f1f5f9;
            }
            .terms { 
              margin: 0;
              padding: 0;
            }
            .terms h3 { 
              font-size: 11px; 
              margin-bottom: 8px;
              font-weight: 900;
              color: #1e40af;
              text-transform: uppercase;
              letter-spacing: 1.2px;
            }
            .terms ol { 
              margin: 0; 
              padding-left: 18px; 
              font-size: 10px;
              line-height: 1.6;
              color: #475569;
            }
            .terms li {
              margin-bottom: 5px;
              font-weight: 500;
            }
            .signature { 
              text-align: right; 
              padding: 0;
            }
            .signature-line {
              border-top: 2px solid #1e40af;
              width: 200px;
              margin-left: auto;
              margin-bottom: 6px;
              padding-top: 6px;
              box-shadow: 0 -2px 3px rgba(30, 64, 175, 0.1);
            }
            .signature p {
              font-weight: 800;
              color: #1e40af;
              margin: 0;
              font-size: 11px;
              letter-spacing: 0.4px;
            }
            .signature p:last-child {
              font-size: 9px;
              color: #64748b;
              font-weight: 600;
              margin-top: 4px;
            }
            @media print { 
              body {
                background: white;
                padding: 0;
              }
              .receipt-container {
                box-shadow: none;
                max-width: 100%;
                width: 100%;
                border: none;
              }
              .no-print { display: none; } 
            }
          </style>
        </head>
        <body>
          <div class="receipt-container">
            <div class="receipt">
              <div class="header">
                <div class="logo-container">
                  <img src="${logoUrl}" alt="The XL Gym Logo" onerror="this.style.display='none'">
                </div>
                <div class="header-right">
                  <div class="logo-text">
                    <h1>the XL gym</h1>
                    <p class="tagline">Fitness is life by the gym</p>
                  </div>
                  <div class="header-info">
                    <p><strong>Address:</strong> Kisan Chowk, Market Yard, South Shivaji Nagar 2, Sangli 416 416</p>
                    <p><strong>Phone:</strong> 8686152777, 8686162777</p>
                    <p><strong>Email:</strong> thexlgym@gmail.com</p>
                    <p><strong>GSTIN:</strong> ${receiptData.gstin}</p>
                  </div>
                </div>
              </div>
              <div class="body">
                <div class="receipt-title">
                  <h2>RECEIPT</h2>
                  <div class="receipt-number">Receipt No: ${receiptData.receipt_no}${receiptData.member_id ? ' | Member ID: ' + receiptData.member_id : ''}</div>
                </div>
                <div class="main-content">
                  <div class="left-section">
                    <div class="grid">
                      <div class="field">
                        <label>Receipt No.:</label>
                        <div class="field-value">${receiptData.receipt_no}</div>
                      </div>
                      <div class="field">
                        <label>Date:</label>
                        <div class="field-value">${receiptData.date ? new Date(receiptData.date).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : 'N/A'}</div>
                      </div>
                    </div>
                    <div class="field">
                      <label>Received with Thanks from:</label>
                      <div class="field-value">${receiptData.member_name}</div>
                    </div>
                    <div class="field">
                      <label>A sum of Rupees:</label>
                      <div class="field-value">₹${receiptData.amount.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })} /-</div>
                    </div>
                    <div class="grid">
                      <div class="field">
                        <label>Payment Mode:</label>
                        <div class="field-value">${receiptData.payment_mode.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())}</div>
                      </div>
                      <div class="field">
                        <label>Program / Facility:</label>
                        <div class="field-value">${receiptData.facility}</div>
                      </div>
                    </div>
                  </div>
                  <div class="right-section">
                    <div class="breakdown">
                      <div class="breakdown-title">Payment Breakdown</div>
                      <div class="breakdown-item">
                        <span>TOTAL:</span>
                        <span>₹${receiptData.total.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                      </div>
                      <div class="breakdown-item">
                        <span>SGST 9%:</span>
                        <span>₹${parseFloat(receiptData.sgst).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                      </div>
                      <div class="breakdown-item">
                        <span>CGST 9%:</span>
                        <span>₹${parseFloat(receiptData.cgst).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                      </div>
                    </div>
                  </div>
                </div>
                <div class="footer-note">
                  (Subject to Realisation of Cheque)
                </div>
                <div class="bottom-section">
                  <div class="terms">
                    <h3>Terms and Conditions:</h3>
                    <ol>
                      <li>Membership fees are not refundable</li>
                      <li>Gym's starting grace period is 60 days</li>
                      <li>Membership can only be transferred to non-members only</li>
                      <li>Membership transfer charges are applicable</li>
                    </ol>
                  </div>
                  <div class="signature">
                    <div class="signature-line"></div>
                    <p>Authorized Signature</p>
                    <p>the XL gym</p>
                  </div>
                </div>
              </div>
            </div>
            <div class="no-print" style="margin-top: 15px; text-align: center; display: flex; gap: 10px; justify-content: center;">
              <button onclick="downloadReceiptAsPDF()" style="padding: 10px 25px; background: linear-gradient(135deg, #10B981 0%, #059669 100%); color: white; border: none; border-radius: 6px; font-weight: 700; cursor: pointer; font-size: 14px; box-shadow: 0 2px 8px rgba(16, 185, 129, 0.3);">Download Receipt</button>
              <button onclick="window.print()" style="padding: 10px 25px; background: linear-gradient(135deg, #87CEEB 0%, #5AB9EA 100%); color: white; border: none; border-radius: 6px; font-weight: 700; cursor: pointer; font-size: 14px; box-shadow: 0 2px 8px rgba(135, 206, 235, 0.3);">Print Receipt</button>
            </div>
          </div>
          <script>
            function downloadReceiptAsPDF() {
                window.print();
            }
          </script>
        </body>
        </html>
      `)
      receiptWindow.document.close()
        if (action === 'print') {
          setTimeout(() => {
            receiptWindow.print()
          }, 500)
        }
      receiptWindow.focus()
    }
  }

  // Get member email by ID
  const getMemberEmail = (memberId: string) => {
    const member = members.find(m => m.id === memberId)
    return member?.email || ""
  }

  // Handle export to CSV
  const handleExportCSV = () => {
    // In a real app, you would generate a CSV file with the payment data
    const headers = [
      "Payment ID",
      "Date",
      "Member",
      "Description",
      "Amount",
      "Status",
      "Payment Method",
      "Transaction ID",
      "Invoice Number",
      "Processed By"
    ]
    
    const csvContent = [
      headers.join(","),
      ...filteredPayments.map(payment => {
        const member = members.find(m => m.id === payment.memberId)
        return [
          `"${payment.id || ''}"`,
          `"${payment.paymentDate ? formatDate(payment.paymentDate) : ''}"`,
          `"${member?.name || 'Unknown Member'}"`,
          `"${payment.description || ''}"`,
          `"${payment.amount?.toFixed(2) || '0.00'}"`,
          `"${payment.status?.charAt(0).toUpperCase() + payment.status?.slice(1) || ''}"`,
          `"${payment.paymentMethod?.split('_').map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(' ') || ''}"`,
          `"${payment.transactionId || ''}"`,
          `"${payment.invoiceNumber || ''}"`,
          `"${(payment as any).processedBy || ''}"`
        ].join(",")
      })
    ].join("\n")
    
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' })
    const url = URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.setAttribute('download', `payments_${new Date().toISOString().split('T')[0]}.csv`)
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
    
    toast.success("Export completed successfully")
  }

  // Auth and loading checks
  if (status === "loading") {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }
  
  const userRole = session?.user?.role?.toLowerCase() || ''
  const allowedRoles = ['admin', 'superadmin', 'super_admin', 'accountant']
  
  if (status === "unauthenticated" || !allowedRoles.includes(userRole)) {
    router.push("/login")
    return null
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
            Payments
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-medium">
            Manage and track all payments
          </p>
        </div>
        <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={() => {
              reset()
              setEditingPayment(null)
              setMemberSearchTerm("")
              setShowMemberDropdown(false)
              setIsDialogOpen(true)
            }}
            className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
            Record Payment
          </button>
          <button
            onClick={handleExportCSV}
            className="btn-glass-premium flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Download className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
            Export
          </button>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <DollarSign className="h-6 w-6 text-[#3B82F6]" />
              </div>
                    </div>
            <div className="stat-number">{formatCurrency(stats.totalRevenue)}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Pending Payments</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Clock className="h-6 w-6 text-[#F59E0B]" />
              </div>
                    </div>
            <div className="stat-number">{stats.pendingPayments}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Completed Payments</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <Check className="h-6 w-6 text-[#10B981]" />
              </div>
                    </div>
            <div className="stat-number">{stats.completedPayments}</div>
          </div>
        </div>

        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Avg. Payment</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <TrendingUp className="h-6 w-6 text-[#8B5CF6]" />
              </div>
                    </div>
            <div className="stat-number">{formatCurrency(stats.averagePayment)}</div>
          </div>
        </div>
      </div>

      {/* Search and filter */}
      <div className="glass-card-premium p-4 md:p-5 rounded-2xl overflow-hidden">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-3 sm:mb-4">
          {/* Search */}
          <div className="relative min-w-0">
            <label htmlFor="search-payments" className="block text-xs md:text-sm font-bold text-gray-900 mb-1.5">
              Search
            </label>
            <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none" style={{ top: '1.5rem' }}>
              <Search className="h-4 w-4 text-gray-400" />
            </div>
            <input
              id="search-payments"
              type="text"
              placeholder="Search..."
              className="block w-full pl-10 pr-3 py-2.5 h-11 text-sm border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          {/* Status Filter */}
          <div className="relative min-w-0">
            <label htmlFor="status-filter" className="block text-xs md:text-sm font-bold text-gray-900 mb-1.5">
              Status
            </label>
            <select
              id="status-filter"
              className="block w-full pl-3 pr-10 py-2.5 h-11 text-sm border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-semibold transition-all appearance-none"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="all">All Statuses</option>
              <option value="completed">Completed</option>
              <option value="pending">Pending</option>
              <option value="failed">Failed</option>
              <option value="refunded">Refunded</option>
            </select>
            <div className="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none" style={{ top: '1.5rem' }}>
              <svg className="h-4 w-4 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
              </svg>
            </div>
          </div>
          
          {/* Payment Type Filter */}
          <div className="relative min-w-0">
            <label htmlFor="payment-type-filter" className="block text-xs md:text-sm font-bold text-gray-900 mb-1.5">
              Payment Type
            </label>
            <select
              id="payment-type-filter"
              className="block w-full pl-3 pr-10 py-2.5 h-11 text-sm border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-semibold transition-all appearance-none"
              value={paymentTypeFilter}
              onChange={(e) => setPaymentTypeFilter(e.target.value)}
            >
              <option value="all">All Types</option>
              {paymentTypes.map((type) => (
                <option key={type.id} value={type.id}>
                  {type.name} {type.description ? `(${type.description})` : ''}
                </option>
              ))}
            </select>
            <div className="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none" style={{ top: '1.5rem' }}>
              <svg className="h-4 w-4 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
              </svg>
            </div>
          </div>
          
          {/* Date Range */}
          <fieldset className="min-w-0">
            <legend className="block text-xs md:text-sm font-bold text-gray-900 mb-1.5">
              Date Range
            </legend>
            <div className="flex gap-1.5 min-w-0">
              <input
                type="date"
                id="date-start"
                name="date-start"
                aria-label="Start date"
                className="flex-1 min-w-0 h-11 px-1.5 text-xs md:text-sm border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                value={dateRange.start}
                onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
              />
              <input
                type="date"
                id="date-end"
                name="date-end"
                aria-label="End date"
                className="flex-1 min-w-0 h-11 px-1.5 text-xs md:text-sm border-2 border-gray-800 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 font-medium transition-all"
                value={dateRange.end}
                onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
              />
            </div>
          </fieldset>
        </div>
        
        <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 pt-4 border-t border-white/20">
          <div className="text-sm font-semibold text-gray-700">
            <span className="font-bold text-gray-900">{filteredPayments.length}</span> payments found • Total: <span className="font-bold text-gray-900">{formatCurrency(filteredTotal)}</span>
          </div>
          <div className="flex space-x-2">
            {isBulkAction ? (
              <div className="flex space-x-2">
                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue/20 text-brand-light-blue">
                  {selectedPayments.length} selected
                </span>
                <button
                  onClick={() => handleBulkStatusUpdate("completed")}
                  disabled={isProcessing}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-brand-light-blue bg-brand-light-blue/20 hover:bg-brand-light-blue/30 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue disabled:opacity-50"
                >
                  <Check className="h-3 w-3 mr-1" />
                  Mark as Paid
                </button>
                <button
                  onClick={() => handleBulkStatusUpdate("pending")}
                  disabled={isProcessing}
                  className="inline-flex items-center px-2.5 py-1.5 border border-transparent text-xs font-medium rounded text-yellow-700 bg-yellow-100 hover:bg-yellow-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-yellow-500 disabled:opacity-50"
                >
                  <Clock className="h-3 w-3 mr-1" />
                  Mark as Pending
                </button>
                <button
                  onClick={() => {
                    setSelectedPayments([])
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

      {/* Payments list */}
      <div className="glass-card-premium rounded-2xl overflow-hidden">
        {isLoading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue"></div>
          </div>
        ) : filteredPayments.length === 0 ? (
          <div className="text-center py-12">
            <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-sm font-bold text-gray-900">No payments found</h3>
            <p className="mt-1 text-sm text-gray-600">
              {searchTerm || statusFilter !== 'all' || paymentTypeFilter !== 'all' || dateRange.start || dateRange.end
                ? 'Try adjusting your search or filter criteria.'
                : 'Get started by recording a new payment.'}
            </p>
            <div className="mt-6">
              <button
                type="button"
                onClick={() => {
                  reset()
                  setEditingPayment(null)
                  setMemberSearchTerm("")
                  setShowMemberDropdown(false)
                  setIsDialogOpen(true)
                }}
                className="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-brand-light-blue text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
              >
                <Plus className="-ml-1 mr-2 h-5 w-5" />
                Record Payment
              </button>
            </div>
          </div>
        ) : (
          <ul className="divide-y divide-white/20">
            {filteredPayments.map((payment) => (
              <li key={payment.id} className={`${selectedPayments.includes(payment.id!) ? 'bg-[#87CEEB]/20' : 'bg-white/5'} hover:bg-white/10 transition-colors duration-200`}>
                <div className="px-3 py-3 sm:px-4 sm:py-4">
                  <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 sm:gap-0">
                    <div className="flex items-center flex-1 min-w-0">
                      {isBulkAction && (
                        <input
                          type="checkbox"
                          checked={selectedPayments.includes(payment.id!)}
                          onChange={() => togglePaymentSelection(payment.id!)}
                          className="h-4 w-4 text-brand-light-blue focus:ring-brand-light-blue border-gray-300 rounded mr-3"
                        />
                      )}
                      <div className="flex-shrink-0 h-10 w-10 rounded-full bg-brand-light-blue/20 flex items-center justify-center text-brand-light-blue font-medium">
                        {getPaymentMethodIcon(payment.paymentMethod as PaymentMethod)}
                      </div>
                      <div className="ml-4">
                        <div className="flex items-center">
                          <p className="text-sm font-medium text-brand-light-blue truncate">
                            {payment.description || 'Payment'}
                          </p>
                          <span className="ml-2">
                            {getStatusBadge(payment.status)}
                          </span>
                        </div>
                        <div className="mt-1 text-sm text-gray-600">
                          <span className="font-semibold text-gray-900">{getMemberName(payment.memberId)}</span> • {payment.invoiceNumber && `Invoice #${payment.invoiceNumber}`}
                          {payment.transactionId && ` • ${payment.transactionId}`}
                        </div>
                      </div>
                    </div>
                    <div className="ml-0 sm:ml-2 mt-2 sm:mt-0 flex-shrink-0 flex flex-col sm:items-end">
                      <p className="text-sm font-bold text-gray-900">
                        {formatCurrency(payment.amount || 0)}
                      </p>
                      <p className="text-xs text-gray-600">
                        {payment.paymentDate ? formatDate(payment.paymentDate) : '--/--/----'}
                      </p>
                      {!isBulkAction && (
                        <div className="mt-1 flex space-x-2">
                          {payment.status === 'completed' && (
                            <>
                            <button
                              type="button"
                                onClick={() => handleDownloadReceipt(payment, 'download')}
                                className="inline-flex items-center gap-1 px-2 py-1 rounded-md text-[11px] font-bold text-green-700 bg-green-50 hover:bg-green-100 border border-green-200"
                              title="Download Receipt"
                            >
                              <Download className="h-3 w-3" />
                                <span>Download</span>
                            </button>
                              <button
                                type="button"
                                onClick={() => handleDownloadReceipt(payment, 'print')}
                                className="inline-flex items-center gap-1 px-2 py-1 rounded-md text-[11px] font-bold text-[#1E3A8A] bg-[#DBEAFE] hover:bg-[#BFDBFE] border border-[#93C5FD]"
                                title="Print Receipt"
                              >
                                <Receipt className="h-3 w-3" />
                                <span>Print</span>
                              </button>
                            </>
                          )}
                          <button
                            type="button"
                            onClick={() => {
                              setEditingPayment(payment)
                              setIsDialogOpen(true)
                            }}
                            className="text-brand-light-blue hover:text-brand-light-blue"
                          >
                            <Edit className="h-4 w-4" />
                          </button>
                          <button
                            type="button"
                            onClick={() => handleDelete(payment.id!)}
                            className="text-red-600 hover:text-red-900"
                          >
                            <Trash2 className="h-4 w-4" />
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              </li>
            ))}
          </ul>
        )}
      </div>

      {/* Add/Edit Payment Dialog */}
      {isDialogOpen && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4 z-50 overflow-y-auto" style={{ minHeight: '100vh' }}>
          <div className="glass-card-premium rounded-2xl shadow-xl w-full max-w-2xl border-2 border-white/60 my-auto max-h-[90vh] flex flex-col" style={{ marginTop: 'auto', marginBottom: 'auto' }}>
            <div className="px-6 py-4 border-b border-white/20">
              <div className="flex items-center justify-between">
                <h2 className="text-xl font-black text-gray-900">
                  {editingPayment ? 'Edit Payment' : 'Record New Payment'}
                </h2>
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingPayment(null)
                    setMemberSearchTerm("")
                    setShowMemberDropdown(false)
                    reset()
                  }}
                  className="text-gray-400 hover:text-gray-500"
                >
                  <span className="sr-only">Close</span>
                  <X className="h-6 w-6" />
                </button>
              </div>
            </div>
            
            <form onSubmit={handleSubmit(onSubmit)} className="flex flex-col flex-1 overflow-hidden">
              <div className="px-6 py-4 space-y-6 overflow-y-auto flex-1">
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6">
                  <div className="relative" data-member-dropdown>
                    <label htmlFor="memberId" className="block text-sm font-bold text-gray-900 mb-2">
                      Member *
                    </label>
                    <div className="relative">
                      <button
                        type="button"
                        onClick={() => setShowMemberDropdown(!showMemberDropdown)}
                      className={`mt-1 block w-full pl-3 pr-10 py-3 text-base border-2 ${
                        errors.memberId ? 'border-red-500' : 'border-white/60'
                        } focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm rounded-xl bg-white/50 backdrop-blur-sm font-medium text-left flex items-center justify-between`}
                      disabled={!!editingPayment}
                    >
                        <span className="truncate">
                          {watch('memberId') 
                            ? members.find(m => m.id === watch('memberId'))?.name || 'Select a member'
                            : 'Select a member'}
                        </span>
                        <ChevronDown className={`h-5 w-5 text-gray-400 transition-transform ${showMemberDropdown ? 'rotate-180' : ''}`} />
                      </button>
                      
                      {/* Searchable Dropdown */}
                      {showMemberDropdown && (
                        <div 
                          className="absolute z-50 w-full mt-2 glass-card-premium rounded-xl border-2 border-white/60 shadow-2xl max-h-80 overflow-hidden animate-fade-in-up"
                          onClick={(e) => e.stopPropagation()}
                        >
                          {/* Search Input */}
                          <div className="p-3 border-b border-white/20">
                            <div className="relative">
                              <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-gray-400" />
                              <input
                                type="text"
                                placeholder="Search members by name, email, or phone..."
                                value={memberSearchTerm}
                                onChange={(e) => setMemberSearchTerm(e.target.value)}
                                className="w-full pl-10 pr-3 py-2 text-sm border-2 border-white/60 rounded-lg bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 font-medium"
                                autoFocus
                              />
                            </div>
                          </div>
                          
                          {/* Member List */}
                          <div className="max-h-64 overflow-y-auto p-2">
                            {members
                              .filter((member) => {
                                if (!memberSearchTerm) return true
                                const search = memberSearchTerm.toLowerCase()
                                return (
                                  member.name.toLowerCase().includes(search) ||
                                  member.email.toLowerCase().includes(search) ||
                                  member.phone.includes(search) ||
                                  member.membershipType.toLowerCase().includes(search)
                                )
                              })
                              .map((member) => (
                                <button
                                  key={member.id}
                                  type="button"
                                  onClick={() => {
                                    setValue('memberId', member.id, { shouldValidate: true })
                                    setShowMemberDropdown(false)
                                    setMemberSearchTerm("")
                                  }}
                                  className={`w-full text-left px-4 py-3 rounded-lg hover:bg-[#87CEEB]/20 transition-all duration-200 group ${
                                    watch('memberId') === member.id ? 'bg-[#87CEEB]/10 border border-[#87CEEB]/30' : ''
                                  }`}
                                >
                                  <div className="flex items-center justify-between">
                                    <div className="flex-1 min-w-0">
                                      <p className="font-bold text-gray-900 group-hover:text-[#87CEEB] transition-colors truncate">
                                        {member.name}
                                      </p>
                                      <p className="text-xs text-gray-600 mt-1 truncate">{member.email}</p>
                                      <div className="flex items-center gap-2 mt-1">
                                        <span className={`text-xs px-2 py-0.5 rounded-full font-semibold ${
                                          member.membershipType === 'gold' ? 'bg-yellow-100 text-yellow-800' :
                                          member.membershipType === 'platinum' ? 'bg-purple-100 text-purple-800' :
                                          member.membershipType === 'diamond' ? 'bg-blue-100 text-blue-800' :
                                          'bg-[#87CEEB]/20 text-[#87CEEB]'
                                        }`}>
                                          {member.membershipType === 'gold' ? 'Gold' :
                                           member.membershipType === 'platinum' ? 'Platinum' :
                                           member.membershipType === 'diamond' ? 'Diamond' :
                                           member.membershipType}
                                        </span>
                                        {member.phone && (
                                          <span className="text-xs text-gray-500">{member.phone}</span>
                                        )}
                                      </div>
                                    </div>
                                    {watch('memberId') === member.id && (
                                      <Check className="h-5 w-5 text-[#87CEEB] flex-shrink-0 ml-2" />
                                    )}
                                  </div>
                                </button>
                              ))}
                            {members.filter((member) => {
                              if (!memberSearchTerm) return true
                              const search = memberSearchTerm.toLowerCase()
                              return (
                                member.name.toLowerCase().includes(search) ||
                                member.email.toLowerCase().includes(search) ||
                                member.phone.includes(search) ||
                                member.membershipType.toLowerCase().includes(search)
                              )
                            }).length === 0 && (
                              <div className="text-center py-8">
                                <User className="mx-auto h-8 w-8 text-gray-400" />
                                <p className="mt-2 text-sm text-gray-600">No members found</p>
                                <p className="text-xs text-gray-500 mt-1">Try a different search term</p>
                              </div>
                            )}
                          </div>
                        </div>
                      )}
                    </div>
                    {errors.memberId && (
                      <p className="mt-1 text-sm text-red-600">{errors.memberId.message}</p>
                    )}
                    {/* Hidden input for form validation */}
                    <input
                      type="hidden"
                      id="memberId"
                      {...register('memberId')}
                    />
                  </div>
                  
                  <div>
                    <label htmlFor="amount" className="block text-sm font-bold text-gray-900 mb-2">
                      Amount *
                    </label>
                    <div className="mt-1 relative rounded-xl">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <span className="text-gray-600 sm:text-sm font-semibold">₹</span>
                      </div>
                      <input
                        type="number"
                        id="amount"
                        step="0.01"
                        min="0"
                        {...register('amount', { valueAsNumber: true })}
                        className={`block w-full pl-7 pr-12 py-3 border-2 ${
                          errors.amount ? 'border-red-500' : 'border-white/60'
                        } rounded-xl bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm font-medium`}
                        placeholder="0.00"
                      />
                    </div>
                    {errors.amount && (
                      <p className="mt-1 text-sm text-red-600">{errors.amount.message}</p>
                    )}
                  </div>
                </div>
                
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6">
                  <div>
                    <label htmlFor="paymentDate" className="block text-sm font-bold text-gray-900 mb-2">
                      Payment Date
                    </label>
                    <div className="mt-1 relative rounded-xl">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <CalendarIcon className="h-5 w-5 text-gray-600" />
                      </div>
                      <input
                        type="date"
                        id="paymentDate"
                        {...register('paymentDate')}
                        className={`block w-full pl-10 pr-3 py-3 border-2 ${
                          errors.paymentDate ? 'border-red-500' : 'border-white/60'
                        } rounded-xl bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm font-medium`}
                      />
                    </div>
                    {errors.paymentDate && (
                      <p className="mt-1 text-sm text-red-600">{errors.paymentDate.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="dueDate" className="block text-sm font-bold text-gray-900 mb-2">
                      Due Date
                    </label>
                    <div className="mt-1 relative rounded-xl">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <CalendarIcon className="h-5 w-5 text-gray-600" />
                      </div>
                      <input
                        type="date"
                        id="dueDate"
                        {...register('dueDate')}
                        className={`block w-full pl-10 pr-3 py-3 border-2 ${
                          errors.dueDate ? 'border-red-500' : 'border-white/60'
                        } rounded-xl bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm font-medium`}
                      />
                    </div>
                    {errors.dueDate && (
                      <p className="mt-1 text-sm text-red-600">{errors.dueDate.message}</p>
                    )}
                  </div>
                </div>
                
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6">
                  <div>
                    <label htmlFor="status" className="block text-sm font-bold text-gray-900 mb-2">
                      Status *
                    </label>
                    <select
                      id="status"
                      {...register('status')}
                      className={`mt-1 block w-full pl-3 pr-10 py-3 text-base border-2 ${
                        errors.status ? 'border-red-500' : 'border-white/60'
                      } focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm rounded-xl bg-white/50 backdrop-blur-sm font-medium`}
                    >
                      <option value="pending">Pending</option>
                      <option value="completed">Completed</option>
                      <option value="failed">Failed</option>
                      <option value="refunded">Refunded</option>
                    </select>
                    {errors.status && (
                      <p className="mt-1 text-sm text-red-600">{errors.status.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="paymentMethod" className="block text-sm font-bold text-gray-900 mb-2">
                      Payment Method *
                    </label>
                    <select
                      id="paymentMethod"
                      {...register('paymentMethod')}
                      className={`mt-1 block w-full pl-3 pr-10 py-3 text-base border-2 ${
                        errors.paymentMethod ? 'border-red-500' : 'border-white/60'
                      } focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm rounded-xl bg-white/50 backdrop-blur-sm font-medium`}
                    >
                      <option value="cash">Cash</option>
                      <option value="credit_card">Credit Card</option>
                      <option value="debit_card">Debit Card</option>
                      <option value="bank_transfer">Bank Transfer</option>
                      <option value="other">Other</option>
                    </select>
                    {errors.paymentMethod && (
                      <p className="mt-1 text-sm text-red-600">{errors.paymentMethod.message}</p>
                    )}
                  </div>
                </div>
                
                <div>
                  <label htmlFor="paymentTypeId" className="block text-sm font-bold text-gray-900 mb-2">
                    Payment Type <span className="text-red-500">*</span>
                  </label>
                  <div className="mt-1">
                    <select
                      id="paymentTypeId"
                      {...register('paymentTypeId')}
                      className={`block w-full border-2 ${
                        errors.paymentTypeId ? 'border-red-500' : 'border-white/60'
                      } rounded-xl bg-white/50 backdrop-blur-sm py-3 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 sm:text-sm font-medium`}
                      disabled={isLoadingPaymentTypes}
                    >
                      <option value="">Select payment type</option>
                      {paymentTypes.map((type) => (
                        <option key={type.id} value={type.id}>
                          {type.name} {type.description ? `- ${type.description}` : ''}
                        </option>
                      ))}
                    </select>
                  </div>
                  {errors.paymentTypeId && (
                    <p className="mt-1 text-sm text-red-600">{errors.paymentTypeId.message}</p>
                  )}
                  {isLoadingPaymentTypes && (
                    <p className="mt-1 text-sm text-gray-500">Loading payment types...</p>
                  )}
                </div>
                
                <div>
                  <label htmlFor="notes" className="block text-sm font-bold text-gray-900 mb-2">
                    Notes
                  </label>
                  <div className="mt-1">
                    <textarea
                      id="notes"
                      rows={3}
                      {...register('notes')}
                      className="focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]/60 block w-full sm:text-sm border-2 border-white/60 rounded-xl bg-white/50 backdrop-blur-sm py-3 px-4 font-medium"
                      placeholder="Add any additional notes about this payment..."
                    />
                  </div>
                </div>
              </div>
              
              <div className="px-6 py-4 bg-white/10 backdrop-blur-sm text-right border-t border-white/20">
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingPayment(null)
                    setMemberSearchTerm("")
                    setShowMemberDropdown(false)
                    reset()
                  }}
                  className="btn-glass-secondary py-2 px-4 text-sm font-bold"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isProcessing}
                  className="ml-3 btn-glass-primary py-2 px-4 text-sm font-bold disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isProcessing ? (
                    <>
                      <Loader2 className="animate-spin -ml-1 mr-2 h-4 w-4 text-white" />
                      {editingPayment ? 'Updating...' : 'Processing...'}
                    </>
                  ) : editingPayment ? (
                    'Update Payment'
                  ) : (
                    'Record Payment'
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
