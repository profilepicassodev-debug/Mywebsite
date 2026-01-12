"use client"

import { useEffect, useState, useRef } from "react"
import { createPortal } from "react-dom"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi, membersApi } from "@/lib/services/api.service"
import { ShoppingCart, Clock, Check, X, Plus, Search, Filter, MoreHorizontal, User, Coffee, CheckCircle, DollarSign, BarChart2, Edit, Trash2, ChevronDown } from "lucide-react"

type OrderStatus = 'pending' | 'preparing' | 'ready' | 'completed' | 'cancelled'

type OrderItem = {
  id: number
  name: string
  quantity: number
  price: number
}

type Order = {
  id: number
  orderNumber: string
  memberName: string
  items: OrderItem[]
  total: number
  status: OrderStatus
  orderTime: string
  preparedBy?: string
}

// Menu Item Selector Component
function MenuItemSelector({ item, menuItems, onSelect, onChange, onQuantityChange, onPriceChange, onRemove, canRemove }: { 
  item: OrderItem, 
  menuItems: any[], 
  onSelect: (menuItem: any) => void,
  onChange: (value: string) => void,
  onQuantityChange: (value: number) => void,
  onPriceChange: (value: number) => void,
  onRemove: () => void,
  canRemove: boolean
}) {
  const [searchTerm, setSearchTerm] = useState('')
  const [showDropdown, setShowDropdown] = useState(false)

  const filteredMenuItems = menuItems.filter(menuItem => 
    menuItem.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    menuItem.category?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  const handleSelect = (menuItem: any) => {
    onSelect(menuItem)
    setSearchTerm(menuItem.name || '')
    setShowDropdown(false)
  }

  // Update search term when item name changes externally
  useEffect(() => {
    if (item.name && !showDropdown) {
      setSearchTerm(item.name)
    }
  }, [item.name, showDropdown])

  return (
    <div className="grid grid-cols-12 gap-3 items-end" style={{ position: 'relative', zIndex: showDropdown ? 10010 : 'auto' }}>
      <div className="col-span-5" style={{ position: 'relative', zIndex: showDropdown ? 10010 : 'auto' }}>
        <label className="block text-sm font-bold text-gray-900 mb-2">Item Name</label>
        <div className="relative" style={{ zIndex: showDropdown ? 10010 : 'auto' }}>
          <input
            type="text"
            required
            value={searchTerm}
            onChange={(e) => {
              setSearchTerm(e.target.value)
              onChange(e.target.value)
              setShowDropdown(true)
            }}
            onFocus={() => setShowDropdown(true)}
            onBlur={() => setTimeout(() => setShowDropdown(false), 200)}
            className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60"
            placeholder="Search menu item..."
          />
          {showDropdown && filteredMenuItems.length > 0 && (
            <div 
              className="absolute w-full bg-white rounded-xl shadow-2xl border-2 border-gray-200" 
              style={{ 
                top: '100%', 
                left: 0, 
                right: 0,
                zIndex: 10011,
                marginTop: '0.25rem',
                maxHeight: '240px',
                position: 'absolute',
                overflowY: 'auto',
                overflowX: 'hidden'
              }}
            >
              {filteredMenuItems.map((menuItem) => (
                <div
                  key={menuItem.id || menuItem._id}
                  onClick={() => handleSelect(menuItem)}
                  onMouseDown={(e) => e.preventDefault()}
                  className="px-4 py-3 hover:bg-blue-50 cursor-pointer border-b border-gray-200 last:border-b-0 transition-colors"
                >
                  <div className="flex justify-between items-center">
                    <div>
                      <p className="font-bold text-gray-900">{menuItem.name}</p>
                      {menuItem.category && (
                        <p className="text-xs text-gray-600 font-semibold capitalize">{menuItem.category}</p>
                      )}
                    </div>
                    <p className="text-sm font-black text-[#87CEEB]">₹{menuItem.price || 0}</p>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
      <div className="col-span-2">
        <label className="block text-sm font-bold text-gray-900 mb-2">Qty</label>
        <input
          type="number"
          min="1"
          required
          value={item.quantity}
          onChange={(e) => onQuantityChange(Number(e.target.value))}
          className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
        />
      </div>
      <div className="col-span-3">
        <label className="block text-sm font-bold text-gray-900 mb-2">Price (₹)</label>
        <input
          type="number"
          min="0"
          step="0.01"
          required
          value={item.price}
          onChange={(e) => onPriceChange(Number(e.target.value))}
          className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
          placeholder="0.00"
        />
      </div>
      <div className="col-span-1 flex items-end h-10">
        <span className="font-black text-gray-900">
          ₹{(item.quantity * item.price).toFixed(2)}
        </span>
      </div>
      <div className="col-span-1 flex justify-end">
        {canRemove && (
          <button
            type="button"
            onClick={onRemove}
            className="p-2 text-red-600 hover:bg-red-50 rounded-full"
            title="Remove item"
          >
            <X size={18} />
          </button>
        )}
      </div>
    </div>
  )
}

export default function OrdersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [allOrders, setAllOrders] = useState<Order[]>([]) // Store all orders
  const [orders, setOrders] = useState<Order[]>([]) // Filtered orders for display
  const [isLoading, setIsLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<OrderStatus | 'all'>('pending')
  const [searchTerm, setSearchTerm] = useState('') // Search term for filtering orders
  const [showNewOrder, setShowNewOrder] = useState(false)
  const [newOrder, setNewOrder] = useState({
    member_id: '',
    memberName: '',
    items: [{ id: 1, name: '', quantity: 1, price: 0 }]
  })
  const [members, setMembers] = useState<any[]>([])
  const [memberSearchTerm, setMemberSearchTerm] = useState('')
  const [showMemberDropdown, setShowMemberDropdown] = useState(false)
  const [menuItems, setMenuItems] = useState<any[]>([])
  const [dropdownPosition, setDropdownPosition] = useState({ top: 0, left: 0, width: 0 })
  const [editingOrderId, setEditingOrderId] = useState<number | null>(null)
  const [deletingOrderId, setDeletingOrderId] = useState<number | null>(null)
  const memberInputRef = useRef<HTMLInputElement>(null)
  const isSelectingMemberRef = useRef(false)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  // Prevent body scroll when modal is open
  useEffect(() => {
    if (showNewOrder) {
      document.body.style.overflow = 'hidden'
    } else {
      document.body.style.overflow = 'unset'
    }
    return () => {
      document.body.style.overflow = 'unset'
    }
  }, [showNewOrder])

  // Update dropdown position when it's shown or window resizes
  useEffect(() => {
    if (showMemberDropdown && memberInputRef.current) {
      const updatePosition = () => {
        if (memberInputRef.current) {
          const rect = memberInputRef.current.getBoundingClientRect()
          setDropdownPosition({
            top: rect.bottom + 8,
            left: rect.left,
            width: rect.width
          })
        }
      }
      updatePosition()
      window.addEventListener('scroll', updatePosition, true)
      window.addEventListener('resize', updatePosition)
      return () => {
        window.removeEventListener('scroll', updatePosition, true)
        window.removeEventListener('resize', updatePosition)
      }
    }
  }, [showMemberDropdown])

  // Close status dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      const target = event.target as HTMLElement
      if (editingOrderId !== null && !target.closest('.status-dropdown-container')) {
        setEditingOrderId(null)
      }
    }
    document.addEventListener('mousedown', handleClickOutside)
    return () => document.removeEventListener('mousedown', handleClickOutside)
  }, [editingOrderId])

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
      router.push("/login")
      }
      return
    }
    
    if (status === "authenticated") {
      hasCheckedRef.current = true
      if (!hasFetchedRef.current) {
        hasFetchedRef.current = true
        fetchOrders()
        fetchMembers()
        fetchMenuItems()
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only fetch once when authenticated

  const fetchOrders = async () => {
    try {
      setIsLoading(true)
      // Backend handles location filtering automatically based on user role
      // Superadmin sees all, others see their location
      const response = await cafeApi.getOrders({})
      
      const ordersData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      const allOrdersData: Order[] = ordersData.map((o: any, index: number) => ({
        id: o.id || o._id,
        orderNumber: o.order_number || o.orderNumber || `ORD-${(o.id || o._id || index).toString().slice(0, 8)}`,
        memberName: o.member_name || o.memberName || o.member?.name || o.member?.full_name || `${o.member?.first_name || ''} ${o.member?.last_name || ''}`.trim() || 'Unknown Member',
        items: o.items || [],
        total: o.total || o.total_amount || 0,
        status: o.status || 'pending',
        orderTime: o.order_time || o.orderTime || o.created_at,
        preparedBy: o.prepared_by || o.preparedBy,
      }))
      
      setAllOrders(allOrdersData)
      // Trigger filtering with current search term and active tab
      // This will be handled by the useEffect, but we ensure it runs
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view orders.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch orders")
      }
      setAllOrders([])
    } finally {
      setIsLoading(false)
    }
  }

  // Filter orders based on active tab and search term
  useEffect(() => {
    let filtered = [...allOrders] // Create a copy to avoid mutation
    
    // Filter by status
    if (activeTab !== 'all') {
      filtered = filtered.filter(order => order.status === activeTab)
    }
    
    // Filter by search term
    if (searchTerm.trim()) {
      const searchLower = searchTerm.toLowerCase().trim()
      filtered = filtered.filter(order => {
        // Check order number
        const orderNumberMatch = order.orderNumber?.toLowerCase().includes(searchLower) ?? false
        
        // Check member name
        const memberNameMatch = order.memberName?.toLowerCase().includes(searchLower) ?? false
        
        // Check items
        const itemsMatch = (order.items?.some(item => 
          item?.name?.toLowerCase().includes(searchLower)
        )) ?? false
        
        // Check total amount
        const totalMatch = order.total?.toString().includes(searchLower) ?? false
        
        return orderNumberMatch || memberNameMatch || itemsMatch || totalMatch
      })
    }
    
    setOrders(filtered)
  }, [activeTab, allOrders, searchTerm])

  const handleStatusUpdate = async (orderId: number, status: OrderStatus) => {
    try {
      await cafeApi.updateOrder(orderId.toString(), { status })
      setAllOrders(allOrders.map(order => 
        order.id === orderId ? { ...order, status } : order
      ))
      setEditingOrderId(null)
      toast.success("Order status updated")
    } catch (error: any) {
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to update orders.');
      } else if (error?.response?.status === 404) {
        toast.error('Order not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to update order status")
      }
    }
  }

  const handleDeleteOrder = async (orderId: number) => {
    if (!confirm('Are you sure you want to delete this order? This action cannot be undone.')) {
      return
    }
    
    try {
      setDeletingOrderId(orderId)
      await cafeApi.deleteOrder(orderId.toString())
      setAllOrders(allOrders.filter(order => order.id !== orderId))
      toast.success("Order deleted successfully")
    } catch (error: any) {
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to delete orders.');
      } else if (error?.response?.status === 404) {
        toast.error('Order not found.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to delete order")
      }
    } finally {
      setDeletingOrderId(null)
    }
  }

  const formatTimeAgo = (dateString: string) => {
    const date = new Date(dateString)
    const now = new Date()
    const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000)
    
    if (diffInSeconds < 60) return 'Just now'
    if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)}m ago`
    if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)}h ago`
    return `${Math.floor(diffInSeconds / 86400)}d ago`
  }

  const fetchMembers = async () => {
    try {
      // Get user's location_id for filtering (if not superadmin)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await membersApi.getAll({ search: memberSearchTerm || undefined, limit: 5000, page: 1, ...locationParams })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          // Paginated format: { data: [...], pagination: {...} }
          membersData = response.data.data
        }
      }
      
      // Filter by location on client side as fallback
      const filteredMembers = userLocationId 
        ? membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
        : membersData
      
      const membersList = filteredMembers.map((m: any) => ({
        id: m.id || m._id,
        name: m.name || m.full_name || `${m.first_name || ''} ${m.last_name || ''}`.trim() || 'Unknown',
        full_name: m.full_name,
        first_name: m.first_name,
        last_name: m.last_name,
        phone: m.phone,
        email: m.email,
        location_id: m.location_id
      }))
      
      setMembers(membersList)
    } catch (error: any) {
      console.error("Error fetching members:", error)
      setMembers([])
    }
  }

  useEffect(() => {
    // Load members when search term changes (with debounce) or initially
    if (memberSearchTerm.length > 0) {
      const debounceTimer = setTimeout(() => {
        fetchMembers()
      }, 300)
      return () => clearTimeout(debounceTimer)
    } else if (showMemberDropdown) {
      // Also load all members when dropdown opens even without search term
      fetchMembers()
    }
  }, [memberSearchTerm, showMemberDropdown])

  // Close member dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      const target = event.target as HTMLElement
      if (!target.closest('.relative')) {
        setShowMemberDropdown(false)
      }
    }
    document.addEventListener('mousedown', handleClickOutside)
    return () => document.removeEventListener('mousedown', handleClickOutside)
  }, [])

  const handleMemberSelect = (member: any) => {
    // Set flag to prevent onBlur from interfering
    isSelectingMemberRef.current = true
    
    // Members are already mapped with id and name fields
    const memberId = member.id
    const memberName = member.name || 'Unknown Member'
    
    if (!memberId) {
      console.error('Member ID not found:', member)
      toast.error('Invalid member selected')
      isSelectingMemberRef.current = false
      return
    }
    
    console.log('Selecting member:', { memberId, memberName, member })
    
    // Update state immediately using functional update
    setNewOrder(prev => ({
      ...prev,
      member_id: memberId,
      memberName: memberName
    }))
    setMemberSearchTerm(memberName)
    setShowMemberDropdown(false)
    
    // Reset flag after a delay
    setTimeout(() => {
      isSelectingMemberRef.current = false
      if (memberInputRef.current) {
        memberInputRef.current.blur()
      }
    }, 150)
  }

  const handleCreateOrder = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Validate member_id
    if (!newOrder.member_id) {
      toast.error("Please select a member")
      return
    }
    
    // Validate items
    const validItems = newOrder.items.filter(item => item.name && item.quantity > 0 && item.price > 0)
    if (validItems.length === 0) {
      toast.error("Please add at least one valid item")
      return
    }
    
    try {
      const totalAmount = validItems.reduce((sum, item) => sum + (item.quantity * item.price), 0)
      const formattedItems = validItems.map(item => ({
        name: item.name,
        quantity: item.quantity,
        price: item.price
      }))

      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const orderPayload: any = {
        member_id: newOrder.member_id,
        member_name: newOrder.memberName, // Include member name in payload
        items: formattedItems,
        total_amount: totalAmount,
        status: 'pending'
      }
      
      if (userLocationId) {
        orderPayload.location_id = userLocationId
      }

      await cafeApi.createOrder(orderPayload)
      setShowNewOrder(false)
      setNewOrder({
        member_id: '',
        memberName: '',
        items: [{ id: 1, name: '', quantity: 1, price: 0 }]
      })
      setMemberSearchTerm('')
      toast.success("Order created successfully")
      fetchOrders() // Refresh orders list
    } catch (error: any) {
      console.error("Error creating order:", error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || "Failed to create order"
      toast.error(errorMessage)
    }
  }

  const getStatusIcon = (status: OrderStatus) => {
    switch (status) {
      case 'pending': return <Clock size={14} />
      case 'preparing': return <Coffee size={14} />
      case 'ready': return <CheckCircle size={14} />
      case 'completed': return <Check size={14} />
      case 'cancelled': return <X size={14} />
      default: return <Clock size={14} />
    }
  }

  const fetchMenuItems = async () => {
    try {
      const response = await cafeApi.getMenu({ visible_only: false })
      const menuData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setMenuItems(menuData)
    } catch (error: any) {
      console.error("Error fetching menu items:", error)
      setMenuItems([])
    }
  }

  useEffect(() => {
    if (showNewOrder && menuItems.length === 0) {
      fetchMenuItems()
    }
  }, [showNewOrder])

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-2 sm:gap-3 mb-2">
              <div className="h-10 w-10 sm:h-12 sm:w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
                <ShoppingCart className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
              </div>
              <div className="flex-1 min-w-0">
                <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Cafe Orders</h1>
                {userLocationName && (
                  <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1 truncate">
                    Location: {userLocationName}
                  </p>
                )}
              </div>
            </div>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              Manage cafe orders and track their status
            </p>
          </div>
          <div className="relative w-full sm:w-auto sm:min-w-[250px]">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
            <input 
              type="text" 
              placeholder="Search orders..." 
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="glass-input pl-10 pr-4 py-2 sm:py-2.5 rounded-xl font-medium w-full sm:w-64 text-sm sm:text-base"
            />
          </div>
        </div>
      </div>

      {/* Tabs and Search */}
      <div className="glass-card-premium overflow-hidden mb-4 sm:mb-6 rounded-2xl border-2 border-white/60">
        <div className="bg-white/20 border-b-2 border-white/50">
          <nav className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between px-2 sm:px-4 gap-2 sm:gap-0">
            <div className="flex items-center flex-1 overflow-x-auto">
              <button
                onClick={() => setActiveTab('all')}
                className={`py-2.5 sm:py-4 px-2 sm:px-4 flex-1 text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl mx-0.5 sm:mx-1 ${
                  activeTab === 'all'
                    ? 'text-[#87CEEB] bg-white/40 shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/20'
                }`}
                style={{
                  borderBottomWidth: activeTab === 'all' ? '3px' : '2px',
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === 'all' ? '#87CEEB' : 'transparent',
                }}
              >
                <div className="flex items-center justify-center gap-1 sm:gap-2">
                  All Orders
                  <span className={`ml-1 px-1.5 sm:px-2 py-0.5 rounded-full text-xs font-bold ${
                    activeTab === 'all' 
                      ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                      : 'bg-gray-200/50 text-gray-600'
                  }`}>
                    {allOrders.length}
                  </span>
                </div>
              </button>
              
              <button
                onClick={() => setActiveTab('pending')}
                className={`py-2.5 sm:py-4 px-2 sm:px-4 flex-1 text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl mx-0.5 sm:mx-1 ${
                  activeTab === 'pending'
                    ? 'text-[#87CEEB] bg-white/40 shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/20'
                }`}
                style={{
                  borderBottomWidth: activeTab === 'pending' ? '3px' : '2px',
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === 'pending' ? '#87CEEB' : 'transparent',
                }}
              >
                <div className="flex items-center justify-center gap-1 sm:gap-2">
                  Pending
                  <span className={`ml-1 px-1.5 sm:px-2 py-0.5 rounded-full text-xs font-bold ${
                    activeTab === 'pending' 
                      ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                      : 'bg-gray-200/50 text-gray-600'
                  }`}>
                    {allOrders.filter(o => o.status === 'pending').length}
                  </span>
                </div>
              </button>
              
              <button
                onClick={() => setActiveTab('preparing')}
                className={`py-2.5 sm:py-4 px-2 sm:px-4 flex-1 text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl mx-0.5 sm:mx-1 ${
                  activeTab === 'preparing'
                    ? 'text-[#87CEEB] bg-white/40 shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/20'
                }`}
                style={{
                  borderBottomWidth: activeTab === 'preparing' ? '3px' : '2px',
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === 'preparing' ? '#87CEEB' : 'transparent',
                }}
              >
                <div className="flex items-center justify-center gap-1 sm:gap-2">
                  Preparing
                  <span className={`ml-1 px-1.5 sm:px-2 py-0.5 rounded-full text-xs font-bold ${
                    activeTab === 'preparing' 
                      ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                      : 'bg-gray-200/50 text-gray-600'
                  }`}>
                    {allOrders.filter(o => o.status === 'preparing').length}
                  </span>
                </div>
              </button>
              
              <button
                onClick={() => setActiveTab('ready')}
                className={`py-2.5 sm:py-4 px-2 sm:px-4 flex-1 text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl mx-0.5 sm:mx-1 ${
                  activeTab === 'ready'
                    ? 'text-[#87CEEB] bg-white/40 shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/20'
                }`}
                style={{
                  borderBottomWidth: activeTab === 'ready' ? '3px' : '2px',
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === 'ready' ? '#87CEEB' : 'transparent',
                }}
              >
                <div className="flex items-center justify-center gap-1 sm:gap-2">
                  Ready
                  <span className={`ml-1 px-1.5 sm:px-2 py-0.5 rounded-full text-xs font-bold ${
                    activeTab === 'ready' 
                      ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                      : 'bg-gray-200/50 text-gray-600'
                  }`}>
                    {allOrders.filter(o => o.status === 'ready').length}
                  </span>
                </div>
              </button>
              
              <button
                onClick={() => setActiveTab('completed')}
                className={`py-2.5 sm:py-4 px-2 sm:px-4 flex-1 text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl mx-0.5 sm:mx-1 ${
                  activeTab === 'completed'
                    ? 'text-[#87CEEB] bg-white/40 shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/20'
                }`}
                style={{
                  borderBottomWidth: activeTab === 'completed' ? '3px' : '2px',
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === 'completed' ? '#87CEEB' : 'transparent',
                }}
              >
                <div className="flex items-center justify-center gap-1 sm:gap-2">
                  Completed
                  <span className={`ml-1 px-1.5 sm:px-2 py-0.5 rounded-full text-xs font-bold ${
                    activeTab === 'completed' 
                      ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                      : 'bg-gray-200/50 text-gray-600'
                  }`}>
                    {allOrders.filter(o => o.status === 'completed').length}
                  </span>
                </div>
              </button>
              
              <button
                onClick={() => setActiveTab('cancelled')}
                className={`py-2.5 sm:py-4 px-2 sm:px-4 flex-1 text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl mx-0.5 sm:mx-1 ${
                  activeTab === 'cancelled'
                    ? 'text-[#87CEEB] bg-white/40 shadow-md'
                    : 'text-gray-600 hover:text-gray-900 hover:bg-white/20'
                }`}
                style={{
                  borderBottomWidth: activeTab === 'cancelled' ? '3px' : '2px',
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === 'cancelled' ? '#87CEEB' : 'transparent',
                }}
              >
                <div className="flex items-center justify-center gap-1 sm:gap-2">
                  Cancelled
                  <span className={`ml-1 px-1.5 sm:px-2 py-0.5 rounded-full text-xs font-bold ${
                    activeTab === 'cancelled' 
                      ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                      : 'bg-gray-200/50 text-gray-600'
                  }`}>
                    {allOrders.filter(o => o.status === 'cancelled').length}
                  </span>
                </div>
              </button>
            </div>
            <button 
              onClick={() => {
                setShowNewOrder(true)
                if (menuItems.length === 0) {
                  fetchMenuItems()
                }
              }}
              className="btn-glass-primary font-bold flex items-center justify-center whitespace-nowrap px-3 sm:px-4 py-2 sm:py-2.5 text-xs sm:text-sm w-full sm:w-auto mt-2 sm:mt-0"
            >
              <Plus size={14} className="sm:w-4 sm:h-4 mr-1.5 sm:mr-2" />
              New Order
            </button>
          </nav>
        </div>
      </div>
      {/* New Order Modal */}
      {showNewOrder && (
        <div 
          className="fixed inset-0 bg-black bg-opacity-50 z-[9999]" 
          style={{ 
            position: 'fixed', 
            inset: '0px', 
            width: '100vw', 
            height: '100vh', 
            pointerEvents: 'auto',
            overflow: 'hidden',
            overflowX: 'hidden',
            alignItems: 'flex-start',
            paddingTop: '2rem'
          }}
          onClick={() => setShowNewOrder(false)}
        >
          <div 
            className="glass-card-premium p-8 rounded-2xl shadow-2xl max-w-4xl w-full mx-auto"
            style={{ 
              marginTop: '0',
              maxHeight: 'calc(100vh - 4rem)',
              overflowY: showMemberDropdown ? 'visible' : 'auto',
              overflowX: 'hidden',
              position: 'relative',
              zIndex: 10000
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex justify-between items-center mb-6">
              <div>
                <h2 className="text-2xl font-black text-white">New Order</h2>
                <p className="text-sm text-gray-300 font-semibold mt-1">Create a new cafe order</p>
              </div>
              <button
                onClick={() => setShowNewOrder(false)}
                className="p-2 hover:bg-white/20 rounded-full transition-colors"
              >
                <X size={24} className="text-gray-300" />
              </button>
            </div>

            <form onSubmit={handleCreateOrder} className="space-y-6" style={{ position: 'relative', overflow: showMemberDropdown ? 'visible' : 'auto' }}>
              {/* Member Selection */}
              <div className="glass-card-premium p-6 rounded-xl" style={{ position: 'relative', overflow: 'visible' }}>
                <label className="block text-sm font-bold text-white mb-2">Member</label>
                <div className="relative" style={{ position: 'relative' }}>
                  <input
                    type="text"
                    required
                    value={memberSearchTerm}
                    onChange={(e) => {
                      const value = e.target.value
                      setMemberSearchTerm(value)
                      setShowMemberDropdown(true)
                      
                      // Only clear selection if user manually clears the input
                      // Don't clear if they're just searching for a different member
                      if (!value && newOrder.member_id) {
                        // User cleared the input - ask if they want to clear selection
                        // For now, just clear it
                        setNewOrder(prev => ({
                          ...prev,
                          member_id: '',
                          memberName: ''
                        }))
                      }
                      
                      // Recalculate position when typing
                      if (memberInputRef.current) {
                        const rect = memberInputRef.current.getBoundingClientRect()
                        setDropdownPosition({
                          top: rect.bottom + 8,
                          left: rect.left,
                          width: rect.width
                        })
                      }
                    }}
                    onFocus={() => {
                      setShowMemberDropdown(true)
                      // Load all members when input is focused
                      if (members.length === 0) {
                        fetchMembers()
                      }
                      // Calculate dropdown position
                      if (memberInputRef.current) {
                        const rect = memberInputRef.current.getBoundingClientRect()
                        setDropdownPosition({
                          top: rect.bottom + 8,
                          left: rect.left,
                          width: rect.width
                        })
                      }
                    }}
                    onBlur={(e) => {
                      // Don't close if we're in the process of selecting a member
                      if (isSelectingMemberRef.current) {
                        return
                      }
                      
                      // Don't close if clicking on dropdown (which is in a portal)
                      const relatedTarget = e.relatedTarget as HTMLElement
                      if (relatedTarget && relatedTarget.closest('.member-dropdown-portal')) {
                        return
                      }
                      
                      // Delay hiding dropdown to allow click events
                      setTimeout(() => {
                        if (!isSelectingMemberRef.current) {
                          setShowMemberDropdown(false)
                        }
                      }, 300)
                    }}
                    ref={memberInputRef}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Search member..."
                  />
                  {newOrder.member_id && newOrder.memberName && (
                    <div className="mt-2 px-3 py-2 bg-green-100/20 border-2 border-green-500/30 rounded-xl">
                      <p className="text-sm font-bold text-green-700">
                        Selected: <span className="text-green-900">{newOrder.memberName}</span>
                      </p>
                    </div>
                  )}
                </div>
              </div>

              {/* Order Items */}
              <div className="glass-card-premium p-6 rounded-xl" style={{ position: 'relative', overflow: 'visible', zIndex: 1 }}>
                <label className="block text-sm font-bold text-white mb-4">Order Items</label>
                <div className="space-y-4">
                  {newOrder.items.map((item, index) => (
                    <MenuItemSelector
                      key={item.id}
                      item={item}
                      menuItems={menuItems}
                      onSelect={(menuItem) => {
                        const updatedItems = [...newOrder.items]
                        updatedItems[index] = {
                          ...updatedItems[index],
                          name: menuItem.name,
                          price: menuItem.price || 0
                        }
                        setNewOrder({ ...newOrder, items: updatedItems })
                      }}
                      onChange={(value) => {
                        const updatedItems = [...newOrder.items]
                        updatedItems[index] = { ...updatedItems[index], name: value }
                        setNewOrder({ ...newOrder, items: updatedItems })
                      }}
                      onQuantityChange={(value) => {
                        const updatedItems = [...newOrder.items]
                        updatedItems[index] = { ...updatedItems[index], quantity: value }
                        setNewOrder({ ...newOrder, items: updatedItems })
                      }}
                      onPriceChange={(value) => {
                        const updatedItems = [...newOrder.items]
                        updatedItems[index] = { ...updatedItems[index], price: value }
                        setNewOrder({ ...newOrder, items: updatedItems })
                      }}
                      onRemove={() => {
                        if (newOrder.items.length > 1) {
                          setNewOrder({
                            ...newOrder,
                            items: newOrder.items.filter((_, i) => i !== index)
                          })
                        }
                      }}
                      canRemove={newOrder.items.length > 1}
                    />
                  ))}
                  <button
                    type="button"
                    onClick={() => {
                      setNewOrder({
                        ...newOrder,
                        items: [...newOrder.items, { id: Date.now(), name: '', quantity: 1, price: 0 }]
                      })
                    }}
                    className="btn-glass-secondary font-bold flex items-center gap-2"
                  >
                    <Plus size={16} />
                    Add Item
                  </button>
                </div>
              </div>

              {/* Total */}
              <div className="glass-card-premium p-6 rounded-xl">
                <div className="flex justify-between items-center">
                  <span className="text-lg font-bold text-white">Total:</span>
                  <span className="text-2xl font-black text-white">
                    ₹{newOrder.items.reduce((sum, item) => sum + (item.quantity * item.price), 0).toFixed(2)}
                  </span>
                </div>
              </div>

              {/* Actions */}
              <div className="flex justify-end gap-3">
                <button
                  type="button"
                  onClick={() => setShowNewOrder(false)}
                  className="btn-glass-secondary font-bold"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="btn-glass-primary font-bold"
                >
                  Create Order
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Member Dropdown Portal - Renders outside modal for proper z-index */}
      {showNewOrder && showMemberDropdown && members.length > 0 && typeof window !== 'undefined' && createPortal(
        <div 
          className="fixed bg-white rounded-xl shadow-2xl border-2 border-gray-200 max-h-60 overflow-y-auto member-dropdown-portal"
          style={{ 
            position: 'fixed',
            top: `${dropdownPosition.top}px`,
            left: `${dropdownPosition.left}px`,
            width: `${dropdownPosition.width || 300}px`,
            zIndex: 10001,
            maxWidth: 'calc(100vw - 2rem)'
          }}
          onMouseDown={(e) => {
            e.preventDefault()
            e.stopPropagation()
          }}
        >
          {members.map((member) => (
            <div
              key={member.id}
              onClick={(e) => {
                e.preventDefault()
                e.stopPropagation()
                handleMemberSelect(member)
              }}
              onMouseDown={(e) => {
                e.preventDefault()
                e.stopPropagation()
              }}
              className="px-4 py-3 hover:bg-blue-50 cursor-pointer border-b border-gray-200 last:border-b-0 transition-colors"
            >
              <p className="font-bold text-gray-900">{member.name}</p>
              {member.phone && (
                <p className="text-xs text-gray-600 font-semibold">{member.phone}</p>
              )}
            </div>
          ))}
        </div>,
        document.body
      )}
      
      {/* Orders List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
        <div className="p-6 min-h-[400px]">
          {isLoading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : orders.length === 0 ? (
            <div className="text-center py-12">
              <ShoppingCart className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No orders</h3>
              <p className="mt-1 text-sm text-gray-600 font-semibold">
                {activeTab === 'all' 
                  ? 'No orders found.' 
                  : `No ${activeTab} orders found.`}
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {orders.map((order) => (
                <div 
                  key={order.id} 
                  className="glass-card-premium overflow-hidden hover:shadow-lg transition-shadow"
                >
                  <div className="bg-white/30 px-4 py-3 border-b-2 border-white/50 flex justify-between items-center">
                    <div className="flex items-center gap-3">
                      <span className="font-black text-gray-900">{order.orderNumber}</span>
                      <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-xl text-xs font-bold glass-badge">
                        <User size={12} />
                        {order.memberName}
                      </span>
                      <div className="relative status-dropdown-container">
                        <button
                          onClick={() => setEditingOrderId(editingOrderId === order.id ? null : order.id)}
                          className={`inline-flex items-center gap-1 px-3 py-1.5 rounded-xl text-xs font-bold border-2 transition-all ${
                            order.status === 'pending' ? 'bg-yellow-100 text-yellow-800 border-yellow-200 hover:bg-yellow-200' :
                            order.status === 'preparing' ? 'bg-blue-100 text-blue-800 border-blue-200 hover:bg-blue-200' :
                            order.status === 'ready' ? 'bg-green-100 text-green-800 border-green-200 hover:bg-green-200' :
                            order.status === 'completed' ? 'bg-gray-100 text-gray-800 border-gray-200 hover:bg-gray-200' :
                            'bg-red-100 text-red-800 border-red-200 hover:bg-red-200'
                          }`}
                        >
                          {getStatusIcon(order.status)}
                          {order.status.charAt(0).toUpperCase() + order.status.slice(1)}
                          <ChevronDown size={12} />
                        </button>
                        {editingOrderId === order.id && (
                          <div className="absolute top-full left-0 mt-1 bg-white rounded-xl shadow-2xl border-2 border-gray-200 z-50 min-w-[180px]">
                            {(['pending', 'preparing', 'ready', 'completed', 'cancelled'] as OrderStatus[]).map((status) => (
                              <button
                                key={status}
                                onClick={() => handleStatusUpdate(order.id, status)}
                                disabled={order.status === status}
                                className={`w-full text-left px-4 py-2 text-sm font-semibold first:rounded-t-xl last:rounded-b-xl transition-colors ${
                                  order.status === status
                                    ? 'bg-gray-100 text-gray-500 cursor-not-allowed'
                                    : 'hover:bg-blue-50 text-gray-900 cursor-pointer'
                                }`}
                              >
                                <div className="flex items-center gap-2">
                                  {getStatusIcon(status)}
                                  <span>{status.charAt(0).toUpperCase() + status.slice(1)}</span>
                                  {order.status === status && <Check size={14} className="ml-auto" />}
                                </div>
                              </button>
                            ))}
                          </div>
                        )}
                      </div>
                    </div>
                    <div className="flex items-center gap-3">
                      <div className="text-sm font-semibold text-gray-600">
                        {formatTimeAgo(order.orderTime)}
                      </div>
                      <button
                        onClick={() => handleDeleteOrder(order.id)}
                        disabled={deletingOrderId === order.id}
                        className="p-2 hover:bg-red-100 rounded-xl transition-colors disabled:opacity-50"
                        title="Delete order"
                      >
                        {deletingOrderId === order.id ? (
                          <div className="animate-spin rounded-full h-4 w-4 border-t-2 border-b-2 border-red-600"></div>
                        ) : (
                          <Trash2 size={16} className="text-red-600" />
                        )}
                      </button>
                    </div>
                  </div>
                  
                  <div className="p-4">
                    <div className="space-y-2 mb-4">
                      {order.items.map((item, index) => (
                        <div key={index} className="flex justify-between text-sm glass-list-item p-2 rounded-xl">
                          <div className="flex items-center gap-2">
                            <span className="font-black text-gray-900">{item.quantity}x</span>
                            <span className="font-semibold text-gray-900">{item.name}</span>
                          </div>
                          <span className="font-black text-gray-900">₹{(item.quantity * item.price).toFixed(2)}</span>
                        </div>
                      ))}
                    </div>
                    
                    <div className="flex justify-between items-center pt-3 border-t-2 border-white/50">
                      <div className="text-sm font-semibold text-gray-600">
                        {order.preparedBy && (
                          <span>Prepared by: {order.preparedBy}</span>
                        )}
                      </div>
                      <div className="flex items-center gap-2">
                        <span className="font-bold text-gray-900">Total:</span>
                        <span className="text-lg font-black text-gray-900">₹{order.total.toFixed(2)}</span>
                      </div>
                    </div>
                    
                    {order.status !== 'completed' && order.status !== 'cancelled' && (
                      <div className="mt-4 pt-3 border-t-2 border-white/50 flex justify-end gap-2">
                        {order.status === 'pending' && (
                          <>
                            <button
                              onClick={() => handleStatusUpdate(order.id, 'preparing')}
                              className="btn-glass-primary font-bold text-sm px-6 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
                            >
                              Start Preparing
                            </button>
                            <button
                              onClick={() => handleStatusUpdate(order.id, 'cancelled')}
                              className="btn-glass-danger font-bold text-sm px-6 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
                            >
                              Cancel Order
                            </button>
                          </>
                        )}
                        
                        {order.status === 'preparing' && (
                          <button
                            onClick={() => handleStatusUpdate(order.id, 'ready')}
                            className="btn-glass-success font-bold text-sm px-6 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
                          >
                            Mark as Ready
                          </button>
                        )}
                        
                        {order.status === 'ready' && (
                          <button
                            onClick={() => handleStatusUpdate(order.id, 'completed')}
                            className="btn-glass-secondary font-bold text-sm px-6 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
                          >
                            Complete Order
                          </button>
                        )}
                      </div>
                    )}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
      {/* Summary Section */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4 sm:gap-6">
        <div className="glass-card-premium p-4 sm:p-6">
          <h3 className="text-base sm:text-lg font-black text-gray-900 mb-3 sm:mb-4">Today's Summary</h3>
          <div className="space-y-4">
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Orders</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                    <ShoppingCart className="h-6 w-6 text-[#3B82F6]" />
                  </div>
                </div>
                <div className="stat-number mb-3">
                  {orders.filter(o => new Date(o.orderTime).toDateString() === new Date().toDateString()).length}
                </div>
              </div>
            </div>
            
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Revenue</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                    <DollarSign className="h-6 w-6 text-[#10B981]" />
                  </div>
                </div>
                <div className="stat-number mb-3">
                  ₹{allOrders
                    .filter(o => new Date(o.orderTime).toDateString() === new Date().toDateString())
                    .reduce((sum, order) => sum + order.total, 0)
                    .toFixed(2)}
                </div>
              </div>
            </div>
            
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Avg. Order Value</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                    <BarChart2 className="h-6 w-6 text-[#F59E0B]" />
                  </div>
                </div>
                <div className="stat-number mb-3">
                  {(() => {
                    const todayOrders = allOrders.filter(o => 
                      new Date(o.orderTime).toDateString() === new Date().toDateString()
                    )
                    const total = todayOrders.reduce((sum, order) => sum + order.total, 0)
                    const count = todayOrders.length
                    return count > 0 ? `₹${(total / count).toFixed(2)}` : '₹0.00'
                  })()}
                </div>
              </div>
            </div>
          </div>
        </div>
        
        <div className="md:col-span-2">
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden bg-white/20">
            <div className="bg-white/40 px-4 sm:px-6 py-3 sm:py-4 border-b-2 border-white/50">
              <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-2 sm:gap-4">
                <h3 className="text-base sm:text-lg lg:text-xl font-black text-gray-900">Recent Orders</h3>
                <button 
                  onClick={() => setActiveTab('all')}
                  className="text-xs sm:text-sm font-bold text-gray-600 hover:text-gray-900 transition-colors"
                >
                  View All
                </button>
              </div>
            </div>
            
            <div className="p-4 sm:p-6 space-y-3 max-h-[600px] overflow-y-auto">
              {allOrders
                .sort((a, b) => new Date(b.orderTime).getTime() - new Date(a.orderTime).getTime())
                .slice(0, 5)
                .map((order) => {
                  const statusColors = {
                    pending: { bg: 'bg-yellow-100/90', text: 'text-yellow-800', border: 'border-yellow-300', icon: Clock },
                    preparing: { bg: 'bg-blue-100/90', text: 'text-blue-800', border: 'border-blue-300', icon: Coffee },
                    ready: { bg: 'bg-green-100/90', text: 'text-green-800', border: 'border-green-300', icon: CheckCircle },
                    completed: { bg: 'bg-gray-100/90', text: 'text-gray-800', border: 'border-gray-300', icon: Check },
                    cancelled: { bg: 'bg-red-100/90', text: 'text-red-800', border: 'border-red-300', icon: X }
                  }
                  const statusStyle = statusColors[order.status] || statusColors.pending
                  const StatusIcon = statusStyle.icon
                  
                  return (
                    <div 
                      key={order.id} 
                      className="glass-card-premium p-4 hover:shadow-lg transition-all duration-200 border-2 border-white/40 rounded-xl"
                    >
                      <div className="flex items-start justify-between">
                        <div className="flex-1">
                          <div className="flex items-center gap-3 mb-2">
                            <span className="text-sm font-black text-gray-900">{order.orderNumber}</span>
                            <span className={`px-2.5 py-1 inline-flex items-center gap-1.5 rounded-xl text-xs font-bold border-2 ${statusStyle.bg} ${statusStyle.text} ${statusStyle.border}`}>
                              <StatusIcon size={12} />
                              {order.status.charAt(0).toUpperCase() + order.status.slice(1)}
                            </span>
                          </div>
                          <div className="flex items-center gap-2 text-xs font-semibold text-gray-600 mb-2">
                            <User size={14} />
                            <span>{order.memberName}</span>
                          </div>
                          <div className="flex items-center gap-4 text-xs font-semibold text-gray-700">
                            <span>{order.items.length} {order.items.length === 1 ? 'item' : 'items'}</span>
                            <span className="font-black text-gray-900">₹{order.total.toFixed(2)}</span>
                            <span className="text-gray-500">{formatTimeAgo(order.orderTime)}</span>
                          </div>
                          {order.items.length > 0 && (
                            <div className="mt-2 pt-2 border-t border-white/30">
                              <div className="flex flex-wrap gap-1.5">
                                {order.items.slice(0, 3).map((item, idx) => (
                                  <span key={idx} className="px-2 py-0.5 bg-white/50 rounded-md text-xs font-semibold text-gray-700">
                                    {item.quantity}x {item.name}
                                  </span>
                                ))}
                                {order.items.length > 3 && (
                                  <span className="px-2 py-0.5 bg-white/50 rounded-md text-xs font-semibold text-gray-700">
                                    +{order.items.length - 3} more
                                  </span>
                                )}
                              </div>
                            </div>
                          )}
                        </div>
                      </div>
                    </div>
                  )
                })}
              
              {allOrders.length === 0 && (
                <div className="text-center py-12">
                  <ShoppingCart className="mx-auto h-12 w-12 text-gray-400 mb-3" />
                  <p className="text-sm font-semibold text-gray-600">No recent orders</p>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

