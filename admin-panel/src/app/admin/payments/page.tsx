"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { toast } from "sonner"
import { paymentsApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Search, Filter, User, DollarSign, Calendar as CalendarIcon, Clock, Check, X, CreditCard, Receipt, Wallet, TrendingUp, Download, MoreVertical, Loader2, Plus, Trash2, Edit } from "lucide-react"

type PaymentStatus = "completed" | "pending" | "failed" | "refunded"
type PaymentMethod = "credit_card" | "debit_card" | "bank_transfer" | "cash" | "other"

const paymentSchema = z.object({
  id: z.string().optional(),
  memberId: z.string().min(1, "Member is required"),
  amount: z.number().min(0.01, "Amount must be greater than 0"),
  paymentDate: z.string().or(z.date()),
  dueDate: z.string().or(z.date()),
  status: z.enum(["completed", "pending", "failed", "refunded"]).default("pending"),
  paymentMethod: z.enum(["credit_card", "debit_card", "bank_transfer", "cash", "other"]).default("cash"),
  transactionId: z.string().optional(),
  description: z.string().min(1, "Description is required"),
  invoiceNumber: z.string().optional(),
  receiptNumber: z.string().optional(),
  notes: z.string().optional(),
  processedBy: z.string().optional(),
  createdAt: z.date().optional(),
  updatedAt: z.date().optional(),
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
  const [dateRange, setDateRange] = useState({
    start: new Date(new Date().setDate(1)).toISOString().split('T')[0],
    end: new Date(new Date().getFullYear(), new Date().getMonth() + 1, 0).toISOString().split('T')[0]
  })
  const [amountRange, setAmountRange] = useState({ min: "", max: "" })
  const [selectedPayments, setSelectedPayments] = useState<string[]>([])
  const [isBulkAction, setIsBulkAction] = useState(false)
  const [isProcessing, setIsProcessing] = useState(false)
  const [stats, setStats] = useState({
    totalRevenue: 0,
    pendingPayments: 0,
    completedPayments: 0,
    averagePayment: 0,
  })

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
      dueDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0],
      status: "pending",
      paymentMethod: "cash",
      amount: 0,
    },
  })

  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()

  // Load data from API
  useEffect(() => {
    if (status === "loading") return
    const userRole = session?.user?.role?.toLowerCase() || ''
    const allowedRoles = ['admin', 'superadmin', 'super_admin', 'accountant']
    if (status === "unauthenticated" || !allowedRoles.includes(userRole)) {
      router.push("/login")
      return
    }

    fetchData()
  }, [session, status, router, statusFilter, dateRange, selectedLocation])

  const fetchData = async () => {
    setIsLoading(true)
    try {
      // Build params without location_id first to avoid 403 if API doesn't support it
      const paymentsParams: any = {
          status: statusFilter !== "all" ? statusFilter : undefined,
          dateFrom: dateRange.start,
          dateTo: dateRange.end,
      };
      
      const membersParams: any = {};
      const statsParams: any = {
          dateFrom: dateRange.start,
          dateTo: dateRange.end,
      };
      
      // Only add location_id if we have a selected location
      if (selectedLocation) {
        paymentsParams.location_id = selectedLocation;
        membersParams.location_id = selectedLocation;
        statsParams.location_id = selectedLocation;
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
        console.error('Error fetching payments:', paymentsResponse.reason);
        // If 403, try without location_id
        if (paymentsResponse.reason?.response?.status === 403 && selectedLocation) {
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
      }
      
      if (membersResponse.status === 'fulfilled') {
        membersData = Array.isArray(membersResponse.value.data) 
          ? membersResponse.value.data 
          : (Array.isArray(membersResponse.value) ? membersResponse.value : []);
      } else {
        console.error('Error fetching members:', membersResponse.reason);
        if (membersResponse.reason?.response?.status === 403 && selectedLocation) {
          try {
            const retryResponse = await membersApi.getAll({});
            membersData = Array.isArray(retryResponse.data) ? retryResponse.data : (Array.isArray(retryResponse) ? retryResponse : []);
          } catch (e) {
            console.error('Retry failed:', e);
          }
        }
      }
      
      if (statsResponse.status === 'fulfilled') {
        statsData = statsResponse.value.data || statsResponse.value;
      } else {
        console.error('Error fetching stats:', statsResponse.reason);
        if (statsResponse.reason?.response?.status === 403 && selectedLocation) {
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
      
      // Filter by location on client side as fallback
      if (selectedLocation && isSuperAdmin) {
        paymentsData = paymentsData.filter((p: any) => p.location_id === selectedLocation);
        membersData = membersData.filter((m: any) => m.location_id === selectedLocation);
      }
      
      setPayments(paymentsData.map((p: any) => ({
        id: p.id || p._id,
        memberId: p.member_id || p.memberId,
        amount: p.amount || 0,
        description: p.description || p.notes || 'Payment',
        paymentDate: p.payment_date || p.paymentDate,
        dueDate: p.due_date || p.dueDate,
        status: p.status || 'pending',
        paymentMethod: p.payment_method || p.paymentMethod || 'cash',
        notes: p.notes,
        createdAt: p.created_at || p.createdAt,
        updatedAt: p.updated_at || p.updatedAt,
      })))

      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName || ''} ${m.last_name || m.lastName || ''}`.trim(),
        email: m.email || '',
        phone: m.phone || '',
        membershipType: m.membership_type || m.membershipType || 'regular',
        membershipStatus: m.membership_status || m.membershipStatus || 'active',
        joinDate: m.join_date || m.joinDate || new Date().toISOString(),
      } as any)))

      // Set stats from API or calculate from payments
      if (statsData) {
        setStats({
          totalRevenue: statsData.totalRevenue || statsData.total_revenue || 0,
          pendingPayments: statsData.pendingPayments || statsData.pending_payments || 0,
          completedPayments: statsData.completedPayments || statsData.completed_payments || 0,
          averagePayment: statsData.averagePayment || statsData.average_payment || 0,
        });
      } else {
        // Calculate stats from payments data if API doesn't return stats
        const completedPayments = paymentsData.filter((p: any) => p.status === "completed");
        const totalRevenue = completedPayments.reduce((sum: number, p: any) => sum + (p.amount || 0), 0);
        setStats({
          totalRevenue,
          pendingPayments: paymentsData.filter((p: any) => p.status === "pending").length,
          completedPayments: completedPayments.length,
          averagePayment: completedPayments.length > 0 ? totalRevenue / completedPayments.length : 0,
        });
      }
      
    } catch (error: any) {
      console.error('Error fetching data:', error);
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view payments.');
      } else {
        toast.error(error?.response?.data?.message || 'Failed to fetch payments');
      }
      setPayments([]);
      setMembers([]);
    } finally {
      setIsLoading(false);
    }
  }

  // Handle form submission
  const onSubmit = async (data: Payment) => {
    try {
      setIsProcessing(true)
      
      if (editingPayment) {
        // Update existing payment
        const updatedPayment = { 
          ...data, 
          id: editingPayment.id,
          updatedAt: new Date(),
          processedBy: session?.user?.email || "admin",
        }
        
        if (!editingPayment.id) return
        await paymentsApi.update(editingPayment.id, updatedPayment)
        
        setPayments(payments.map(p => p.id === editingPayment.id ? updatedPayment : p))
        toast.success("Payment updated successfully")
      } else {
        // Create new payment
        const newPayment = {
          ...data,
          id: "P" + Math.floor(1000 + Math.random() * 9000),
          transactionId: data.status === "completed" ? "TXN" + Math.floor(100000 + Math.random() * 900000) : undefined,
          receiptNumber: data.status === "completed" ? "RCPT" + Math.floor(1000 + Math.random() * 9000) : undefined,
          invoiceNumber: "INV" + Math.floor(1000 + Math.random() * 9000),
          processedBy: session?.user?.email || "admin",
          createdAt: new Date(),
          updatedAt: new Date(),
        }
        
        // In a real app, you would make an API call here
        // await api.post('/api/payments', newPayment)
        
        setPayments([newPayment, ...payments])
        toast.success("Payment recorded successfully")
      }
      
      // Reset form and close dialog
      reset()
      setEditingPayment(null)
      setIsDialogOpen(false)
      
      // Update stats
      updateStats([...payments, ...(editingPayment ? [] : [data as Payment])])
    } catch (error) {
      console.error("Error saving payment:", error)
      toast.error("Failed to save payment")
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
        
        // In a real app, you would make an API call here
        // await api.delete(`/api/payments/${id}`)
        
        setPayments(payments.filter(p => p.id !== id))
        toast.success("Payment deleted successfully")
        
        // Update stats
        updateStats(payments.filter(p => p.id !== id))
      } catch (error) {
        console.error("Error deleting payment:", error)
        toast.error("Failed to delete payment")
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

  // Format currency
  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
    }).format(amount)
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
    switch (status) {
      case 'completed':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
            <Check className="h-3.5 w-3.5 mr-1" />
            Completed
          </span>
        )
      case 'pending':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
            <Clock className="h-3.5 w-3.5 mr-1" />
            Pending
          </span>
        )
      case 'failed':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
            <X className="h-3.5 w-3.5 mr-1" />
            Failed
          </span>
        )
      case 'refunded':
        return (
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-brand-light-blue/20 text-brand-light-blue">
            <Receipt className="h-3.5 w-3.5 mr-1" />
            Refunded
          </span>
        )
      default:
        return null
    }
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
      payment.description.toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesStatus = statusFilter === "all" || payment.status === statusFilter
    
    const matchesDateRange = 
      (!dateRange.start || (payment.paymentDate && payment.paymentDate >= dateRange.start)) &&
      (!dateRange.end || (payment.paymentDate && payment.paymentDate <= dateRange.end))
    
    const matchesAmountRange = 
      (!amountRange.min || (payment.amount && payment.amount >= parseFloat(amountRange.min))) &&
      (!amountRange.max || (payment.amount && payment.amount <= parseFloat(amountRange.max)))
    
    return matchesSearch && matchesStatus && matchesDateRange && matchesAmountRange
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
          `"${payment.processedBy || ''}"`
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
            Payments
          </h1>
          <p className="text-base text-gray-600 font-medium">
            Manage and track all payments
          </p>
        </div>
        <div className="flex gap-3">
          <button
            onClick={() => {
              reset()
              setEditingPayment(null)
              setIsDialogOpen(true)
            }}
            className="btn-glass-primary flex items-center"
          >
            <Plus className="h-5 w-5 mr-2" />
            Record Payment
          </button>
          <button
            onClick={handleExportCSV}
            className="btn-glass-premium flex items-center"
          >
            <Download className="h-5 w-5 mr-2" />
            Export
          </button>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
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
      <div className="glass-card-premium p-6">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-4">
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
              <Search className="h-5 w-5 text-gray-400" />
            </div>
            <input
              type="text"
              placeholder="Search payments..."
              className="block w-full pl-12 pr-4 py-3 border-2 border-gray-200 rounded-xl leading-5 bg-white/50 backdrop-blur-sm placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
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
              className="block w-full pl-4 pr-10 py-3 text-base border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-semibold"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="all">All Statuses</option>
              <option value="completed">Completed</option>
              <option value="pending">Pending</option>
              <option value="failed">Failed</option>
              <option value="refunded">Refunded</option>
            </select>
          </div>
          
          <div>
            <label htmlFor="date-range" className="block text-sm font-bold text-gray-900 mb-2">
              Date Range
            </label>
            <div className="flex gap-3">
              <input
                type="date"
                className="flex-1 h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
                value={dateRange.start}
                onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
              />
              <input
                type="date"
                className="flex-1 h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
                value={dateRange.end}
                onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
              />
            </div>
          </div>
          
          <div>
            <label htmlFor="amount-range" className="block text-sm font-bold text-gray-900 mb-2">
              Amount Range
            </label>
            <div className="flex gap-3">
              <input
                type="number"
                placeholder="Min"
                className="flex-1 h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
                value={amountRange.min}
                onChange={(e) => setAmountRange({...amountRange, min: e.target.value})}
                min="0"
                step="0.01"
              />
              <input
                type="number"
                placeholder="Max"
                className="flex-1 h-12 px-4 border-2 border-gray-200 rounded-xl bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
                value={amountRange.max}
                onChange={(e) => setAmountRange({...amountRange, max: e.target.value})}
                min={amountRange.min || "0"}
                step="0.01"
              />
            </div>
          </div>
        </div>
        
        <div className="flex justify-between items-center">
          <div className="text-sm text-gray-500">
            {filteredPayments.length} payments found • Total: {formatCurrency(filteredTotal)}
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
      <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 overflow-hidden sm:rounded-md">
        {isLoading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue"></div>
          </div>
        ) : filteredPayments.length === 0 ? (
          <div className="text-center py-12">
            <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-sm font-medium text-white">No payments found</h3>
            <p className="mt-1 text-sm text-gray-500">
              {searchTerm || statusFilter !== 'all' || dateRange.start || dateRange.end || amountRange.min || amountRange.max
                ? 'Try adjusting your search or filter criteria.'
                : 'Get started by recording a new payment.'}
            </p>
            <div className="mt-6">
              <button
                type="button"
                onClick={() => {
                  reset()
                  setEditingPayment(null)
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
          <ul className="divide-y divide-gray-200">
            {filteredPayments.map((payment) => (
              <li key={payment.id} className={`${selectedPayments.includes(payment.id!) ? 'bg-brand-light-blue/20' : 'bg-white'} hover:bg-gray-50`}>
                <div className="px-4 py-4 sm:px-6">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center">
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
                        <div className="mt-1 text-sm text-gray-500">
                          <span className="font-medium">{getMemberName(payment.memberId)}</span> • {payment.invoiceNumber && `Invoice #${payment.invoiceNumber}`}
                          {payment.transactionId && ` • ${payment.transactionId}`}
                        </div>
                      </div>
                    </div>
                    <div className="ml-2 flex-shrink-0 flex flex-col items-end">
                      <p className="text-sm font-medium text-white">
                        {formatCurrency(payment.amount || 0)}
                      </p>
                      <p className="text-xs text-gray-500">
                        {payment.paymentDate ? formatDate(payment.paymentDate) : '--/--/----'}
                      </p>
                      {!isBulkAction && (
                        <div className="mt-1 flex space-x-2">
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
        <div className="fixed inset-0 bg-gray-500 bg-opacity-75 flex items-center justify-center p-4 z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow border border-gray-200 dark:border-gray-700-xl w-full max-w-2xl">
            <div className="px-6 py-4 border-b border-gray-200">
              <div className="flex items-center justify-between">
                <h2 className="text-lg font-medium text-white">
                  {editingPayment ? 'Edit Payment' : 'Record New Payment'}
                </h2>
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingPayment(null)
                    reset()
                  }}
                  className="text-gray-400 hover:text-gray-500"
                >
                  <span className="sr-only">Close</span>
                  <X className="h-6 w-6" />
                </button>
              </div>
            </div>
            
            <form onSubmit={handleSubmit(onSubmit)}>
              <div className="px-6 py-4 space-y-6">
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label htmlFor="memberId" className="block text-sm font-medium text-gray-700">
                      Member *
                    </label>
                    <select
                      id="memberId"
                      {...register('memberId')}
                      className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                        errors.memberId ? 'border-red-500' : 'border-gray-300'
                      } focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md`}
                      disabled={!!editingPayment}
                    >
                      <option value="">Select a member</option>
                      {members.map((member) => (
                        <option key={member.id} value={member.id}>
                          {member.name} ({member.membershipType})
                        </option>
                      ))}
                    </select>
                    {errors.memberId && (
                      <p className="mt-1 text-sm text-red-600">{errors.memberId.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="amount" className="block text-sm font-medium text-gray-700">
                      Amount *
                    </label>
                    <div className="mt-1 relative rounded-md shadow-sm">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <span className="text-gray-500 sm:text-sm">$</span>
                      </div>
                      <input
                        type="number"
                        id="amount"
                        step="0.01"
                        min="0"
                        {...register('amount', { valueAsNumber: true })}
                        className={`block w-full pl-7 pr-12 py-2 border ${
                          errors.amount ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                        placeholder="0.00"
                      />
                    </div>
                    {errors.amount && (
                      <p className="mt-1 text-sm text-red-600">{errors.amount.message}</p>
                    )}
                  </div>
                </div>
                
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label htmlFor="paymentDate" className="block text-sm font-medium text-gray-700">
                      Payment Date
                    </label>
                    <div className="mt-1 relative rounded-md shadow-sm">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <CalendarIcon className="h-5 w-5 text-gray-400" />
                      </div>
                      <input
                        type="date"
                        id="paymentDate"
                        {...register('paymentDate')}
                        className={`block w-full pl-10 pr-3 py-2 border ${
                          errors.paymentDate ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                      />
                    </div>
                    {errors.paymentDate && (
                      <p className="mt-1 text-sm text-red-600">{errors.paymentDate.message}</p>
                    )}
                  </div>
                  
                  <div>
                    <label htmlFor="dueDate" className="block text-sm font-medium text-gray-700">
                      Due Date
                    </label>
                    <div className="mt-1 relative rounded-md shadow-sm">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <CalendarIcon className="h-5 w-5 text-gray-400" />
                      </div>
                      <input
                        type="date"
                        id="dueDate"
                        {...register('dueDate')}
                        className={`block w-full pl-10 pr-3 py-2 border ${
                          errors.dueDate ? 'border-red-500' : 'border-gray-300'
                        } rounded-md shadow-sm focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                      />
                    </div>
                    {errors.dueDate && (
                      <p className="mt-1 text-sm text-red-600">{errors.dueDate.message}</p>
                    )}
                  </div>
                </div>
                
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label htmlFor="status" className="block text-sm font-medium text-gray-700">
                      Status *
                    </label>
                    <select
                      id="status"
                      {...register('status')}
                      className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                        errors.status ? 'border-red-500' : 'border-gray-300'
                      } focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md`}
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
                    <label htmlFor="paymentMethod" className="block text-sm font-medium text-gray-700">
                      Payment Method *
                    </label>
                    <select
                      id="paymentMethod"
                      {...register('paymentMethod')}
                      className={`mt-1 block w-full pl-3 pr-10 py-2 text-base border ${
                        errors.paymentMethod ? 'border-red-500' : 'border-gray-300'
                      } focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md`}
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
                  <label htmlFor="description" className="block text-sm font-medium text-gray-700">
                    Description *
                  </label>
                  <div className="mt-1">
                    <input
                      type="text"
                      id="description"
                      {...register('description')}
                      className={`block w-full border ${
                        errors.description ? 'border-red-500' : 'border-gray-300'
                      } rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm`}
                      placeholder="e.g., Monthly Membership Fee - March 2023"
                    />
                  </div>
                  {errors.description && (
                    <p className="mt-1 text-sm text-red-600">{errors.description.message}</p>
                  )}
                </div>
                
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label htmlFor="transactionId" className="block text-sm font-medium text-gray-700">
                      Transaction ID
                    </label>
                    <div className="mt-1">
                      <input
                        type="text"
                        id="transactionId"
                        {...register('transactionId')}
                        className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        placeholder="e.g., TXN123456"
                      />
                    </div>
                  </div>
                  
                  <div>
                    <label htmlFor="invoiceNumber" className="block text-sm font-medium text-gray-700">
                      Invoice Number
                    </label>
                    <div className="mt-1">
                      <input
                        type="text"
                        id="invoiceNumber"
                        {...register('invoiceNumber')}
                        className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                        placeholder="e.g., INV2023-001"
                      />
                    </div>
                  </div>
                </div>
                
                <div>
                  <label htmlFor="notes" className="block text-sm font-medium text-gray-700">
                    Notes
                  </label>
                  <div className="mt-1">
                    <textarea
                      id="notes"
                      rows={3}
                      {...register('notes')}
                      className="shadow-sm focus:ring-brand-light-blue focus:border-brand-light-blue block w-full sm:text-sm border border-gray-300 rounded-md"
                      placeholder="Add any additional notes about this payment..."
                    />
                  </div>
                </div>
              </div>
              
              <div className="px-6 py-3 bg-gray-50 text-right border-t border-gray-200">
                <button
                  type="button"
                  onClick={() => {
                    setIsDialogOpen(false)
                    setEditingPayment(null)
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
