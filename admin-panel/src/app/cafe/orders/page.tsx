"use client"

import { useEffect, useState, useRef } from "react"
import { createPortal } from "react-dom"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi, membersApi } from "@/lib/services/api.service"
import { ShoppingCart, Clock, Check, X, Plus, Search, Filter, MoreHorizontal, User, Coffee, CheckCircle, DollarSign, BarChart2, Package } from "lucide-react"

type OrderStatus = 'pending' | 'preparing' | 'ready' | 'completed' | 'cancelled'

type OrderItem = {
  id: number
  name: string
  quantity: number
  price: number
  image_url?: string | null
  description?: string | null
}

type Order = {
  id: number
  orderNumber: string
  memberName: string
  memberMobile?: string
  orderType?: string  // "dine_in" or "take_away"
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
    <div className="grid grid-cols-12 gap-3 items-end" style={{ position: 'relative' }}>
      <div className="col-span-5" style={{ position: 'relative', zIndex: showDropdown ? 10001 : 'auto' }}>
        <label className="block text-sm font-bold text-gray-900 mb-2">Item Name</label>
        <div className="relative" style={{ zIndex: showDropdown ? 10001 : 'auto' }}>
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
              className="absolute w-full bg-white/95 backdrop-blur-md rounded-xl shadow-xl border-2 border-white/60" 
              style={{ 
                top: '100%', 
                left: 0, 
                right: 0,
                zIndex: 10002,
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
                  className="px-4 py-3 hover:bg-[#87CEEB]/20 cursor-pointer border-b border-white/30 last:border-b-0"
                >
                  <div className="flex gap-3 items-center">
                    {menuItem.image_url && (
                      <img 
                        src={menuItem.image_url} 
                        alt={menuItem.name}
                        className="w-12 h-12 rounded-lg object-cover border border-white/30 flex-shrink-0"
                        onError={(e) => {
                          (e.target as HTMLImageElement).style.display = 'none';
                        }}
                      />
                    )}
                    <div className="flex-1 min-w-0">
                      <p className="font-bold text-gray-900">{menuItem.name}</p>
                      {menuItem.category && (
                        <p className="text-xs text-gray-600 font-semibold capitalize">{menuItem.category}</p>
                      )}
                      {menuItem.description && (
                        <p className="text-xs text-gray-500 mt-1 line-clamp-1">{menuItem.description}</p>
                      )}
                    </div>
                    <p className="text-sm font-black text-[#87CEEB] whitespace-nowrap">₹{menuItem.price || 0}</p>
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
    memberMobile: '',
    orderType: 'dine_in',
    items: [{ id: 1, name: '', quantity: 1, price: 0 }]
  })
  const [members, setMembers] = useState<any[]>([])
  const [memberSearchTerm, setMemberSearchTerm] = useState('')
  const [showMemberDropdown, setShowMemberDropdown] = useState(false)
  const [menuItems, setMenuItems] = useState<any[]>([])
  const [dropdownPosition, setDropdownPosition] = useState({ top: 0, left: 0, width: 0 })
  const memberInputRef = useRef<HTMLInputElement>(null)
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
      // Always fetch all orders, don't filter on backend
      const response = await cafeApi.getOrders({})
      
      const ordersData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      const allOrdersData: Order[] = ordersData.map((o: any, index: number) => ({
        id: o.id || o._id,
        orderNumber: o.order_number || o.orderNumber || `ORD-${(o.id || o._id || index).toString().slice(0, 8)}`,
        memberName: o.member_name || o.memberName || o.member?.name || o.member?.full_name || `${o.member?.first_name || ''} ${o.member?.last_name || ''}`.trim() || 'Unknown Member',
        memberMobile: o.member_mobile || o.memberMobile || o.member?.phone || o.member?.mobile || o.member?.phone_number || '',
        orderType: o.order_type || o.orderType || 'dine_in',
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
        const orderNumberMatch = order.orderNumber?.toLowerCase().includes(searchLower) || false
        
        // Check member name
        const memberNameMatch = order.memberName?.toLowerCase().includes(searchLower) || false
        
        // Check items
        const itemsMatch = order.items?.some(item => 
          item?.name?.toLowerCase().includes(searchLower)
        ) || false
        
        // Check total amount
        const totalMatch = order.total?.toString().includes(searchLower) || false
        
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

  const handleAddItem = () => {
    setNewOrder({
      ...newOrder,
      items: [...newOrder.items, { id: newOrder.items.length + 1, name: '', quantity: 1, price: 0 }]
    })
  }

  const handleRemoveItem = (id: number) => {
    if (newOrder.items.length > 1) {
      setNewOrder({
        ...newOrder,
        items: newOrder.items.filter(item => item.id !== id)
      })
    }
  }

  const fetchMenuItems = async () => {
    try {
      const response = await cafeApi.getMenu({ visible_only: false })
      const menuData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setMenuItems(menuData)
    } catch (error: any) {
      console.error("Error fetching menu items:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch menu items")
      setMenuItems([])
    }
  }

  const handleItemChange = (id: number, field: string, value: any) => {
    setNewOrder({
      ...newOrder,
      items: newOrder.items.map(item => 
        item.id === id ? { ...item, [field]: field === 'quantity' || field === 'price' ? Number(value) : value } : item
      )
    })
  }

  const handleMenuItemSelect = (itemId: number, menuItem: any) => {
    setNewOrder({
      ...newOrder,
      items: newOrder.items.map(item => 
        item.id === itemId 
          ? { 
              ...item, 
              name: menuItem.name, 
              price: menuItem.price || 0,
              image_url: menuItem.image_url || menuItem.image || null,
              description: menuItem.description || null
            } 
          : item
      )
    })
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
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: m.full_name || `${m.first_name || m.firstName || ''} ${m.last_name || m.lastName || ''}`.trim() || m.name || 'Unknown',
        full_name: m.full_name,
        first_name: m.first_name || m.firstName,
        last_name: m.last_name || m.lastName,
        phone: m.phone || m.phone_number || '',
      })))
    } catch (error: any) {
      console.error("Error fetching members:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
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
    // Get member name from various possible fields
    const memberName = member.name || member.full_name || `${member.first_name || ''} ${member.last_name || ''}`.trim() || 'Unknown Member'
    // Get member mobile from various possible fields
    const memberMobile = member.phone || member.mobile || member.phone_number || ''
    setNewOrder({
      ...newOrder,
      member_id: member.id,
      memberName: memberName,
      memberMobile: memberMobile
    })
    setMemberSearchTerm(memberName)
    setShowMemberDropdown(false)
  }

  const handleCreateOrder = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Validate member_id
    if (!newOrder.member_id) {
      toast.error("Please select a member")
      return
    }

    // Validate items
    const validItems = newOrder.items.filter(item => item.name && item.price > 0 && item.quantity > 0)
    if (validItems.length === 0) {
      toast.error("Please add at least one valid item")
      return
    }

    try {
      const totalAmount = validItems.reduce((sum, item) => sum + (item.quantity * item.price), 0)
      
      // Format items for backend
      const formattedItems = validItems.map((item: OrderItem) => ({
        name: item.name,
        quantity: item.quantity,
        price: item.price,
        image_url: item.image_url || null,
        description: item.description || null
      }))

      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const orderPayload: any = {
        member_id: newOrder.member_id,
        member_name: newOrder.memberName, // Include member name in payload
        member_mobile: newOrder.memberMobile, // Include member mobile in payload
        order_type: newOrder.orderType, // Include order type (dine_in/take_away)
        items: formattedItems,
        total_amount: totalAmount,
        status: 'pending',
      }
      if (userLocationId) {
        orderPayload.location_id = userLocationId
      }
      
      const response = await cafeApi.createOrder(orderPayload)
      
      const responseData = response.data || response;
      const newOrderData: Order = {
        id: responseData.id || Math.floor(Math.random() * 1000),
        orderNumber: responseData.order_number || responseData.orderNumber || `ORD-${Math.floor(1000 + Math.random() * 9000)}`,
        memberName: newOrder.memberName,
        items: validItems,
        total: totalAmount,
        status: 'pending',
        orderTime: new Date().toISOString(),
      }
      
      setOrders([newOrderData, ...orders])
      setShowNewOrder(false)
      setNewOrder({
        member_id: '',
        memberName: '',
        memberMobile: '',
        orderType: 'dine_in',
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

  const getStatusColor = (status: OrderStatus) => {
    switch(status) {
      case 'pending':
        return 'bg-yellow-100 text-yellow-800'
      case 'preparing':
        return 'bg-brand-light-blue/20 text-brand-light-blue'
      case 'ready':
        return 'bg-green-100 text-green-800'
      case 'completed':
        return 'bg-gray-100 text-gray-800'
      case 'cancelled':
        return 'bg-red-100 text-red-800'
      default:
        return 'bg-gray-100 text-gray-800'
    }
  }

  const getStatusIcon = (status: OrderStatus) => {
    switch(status) {
      case 'pending':
        return <Clock className="h-4 w-4" />
      case 'preparing':
        return <Coffee className="h-4 w-4" />
      case 'ready':
        return <Check className="h-4 w-4" />
      case 'completed':
        return <CheckCircle className="h-4 w-4" />
      case 'cancelled':
        return <X className="h-4 w-4" />
      default:
        return <Clock className="h-4 w-4" />
    }
  }

  const formatTimeAgo = (dateString: string) => {
    const date = new Date(dateString)
    const now = new Date()
    const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000)
    
    if (diffInSeconds < 60) return 'Just now'
    if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)}m ago`
    if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)}h ago`
    return date.toLocaleDateString()
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-6">
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-2 sm:gap-3 mb-2">
            <div className="h-10 w-10 sm:h-12 sm:w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
              <Coffee className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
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
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
          <input 
            type="text" 
            placeholder="Search orders..." 
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input w-full sm:w-auto pl-10 pr-4 py-2.5 rounded-xl font-medium text-sm sm:text-base"
          />
        </div>
      </div>
      {/* New Order Modal */}
      {showNewOrder && (
        <div 
          className="fixed inset-0 bg-black bg-opacity-50 z-[9999]" 
          style={{ 
            position: 'fixed', 
            top: 0, 
            left: 0, 
            right: 0, 
            bottom: 0,
            overflow: 'hidden',
            display: 'flex',
            alignItems: 'flex-start',
            justifyContent: 'center',
            paddingTop: '2rem',
            paddingBottom: '2rem',
            paddingLeft: '1rem',
            paddingRight: '1rem'
          }}
          onClick={(e) => {
            if (e.target === e.currentTarget) {
              setShowNewOrder(false)
            }
          }}
        >
          <div 
            className="glass-dialog w-full max-w-2xl overflow-y-auto" 
            style={{ 
              margin: '0 auto',
              maxHeight: 'calc(100vh - 4rem)',
              marginTop: '0',
              position: 'relative',
              zIndex: 10000,
              overflowY: showMemberDropdown ? 'visible' : 'auto'
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div className="p-6" style={{ position: 'relative' }}>
              <div className="flex justify-between items-center mb-4">
                <h3 className="text-lg font-bold text-white">New Order</h3>
                <button 
                  onClick={() => setShowNewOrder(false)}
                  className="text-gray-500 hover:text-gray-700"
                >
                  <X size={20} />
                </button>
              </div>
              
              <form onSubmit={handleCreateOrder} className="space-y-3 sm:space-y-4" style={{ position: 'relative' }}>
                <div className="relative" style={{ position: 'relative' }}>
                  <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Member *</label>
                  <div className="relative" style={{ position: 'relative' }}>
                    <input
                      type="text"
                      required
                      value={memberSearchTerm}
                      onChange={(e) => {
                        setMemberSearchTerm(e.target.value)
                        setShowMemberDropdown(true)
                        if (!e.target.value) {
                          setNewOrder({...newOrder, member_id: '', memberName: '', memberMobile: ''})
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
                      onBlur={() => {
                        // Delay hiding dropdown to allow click events
                        setTimeout(() => setShowMemberDropdown(false), 200)
                      }}
                      ref={memberInputRef}
                      className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                      placeholder="Search member by name or phone..."
                    />
                  </div>
                  {newOrder.member_id && (
                    <div className="mt-2 space-y-1">
                      <p className="text-xs sm:text-sm text-gray-600 font-semibold truncate">Selected: {newOrder.memberName}</p>
                      {newOrder.memberMobile && (
                        <p className="text-xs text-gray-500 font-medium truncate">Mobile: {newOrder.memberMobile}</p>
                      )}
                    </div>
                  )}
                </div>
                
                <div>
                  <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Order Type *</label>
                  <div className="grid grid-cols-2 gap-2 sm:gap-3">
                    <button
                      type="button"
                      onClick={() => setNewOrder({...newOrder, orderType: 'dine_in'})}
                      className={`px-3 sm:px-4 py-2.5 sm:py-3 rounded-lg sm:rounded-xl font-bold border-2 transition-all text-xs sm:text-sm ${
                        newOrder.orderType === 'dine_in'
                          ? 'bg-blue-100 text-blue-800 border-blue-300 shadow-md'
                          : 'bg-white/50 text-gray-700 border-white/60 hover:bg-white/70'
                      }`}
                    >
                      <Coffee className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1 sm:mr-2" />
                      <span className="hidden sm:inline">Dine In</span>
                      <span className="sm:hidden">Dine</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setNewOrder({...newOrder, orderType: 'take_away'})}
                      className={`px-3 sm:px-4 py-2.5 sm:py-3 rounded-lg sm:rounded-xl font-bold border-2 transition-all text-xs sm:text-sm ${
                        newOrder.orderType === 'take_away'
                          ? 'bg-green-100 text-green-800 border-green-300 shadow-md'
                          : 'bg-white/50 text-gray-700 border-white/60 hover:bg-white/70'
                      }`}
                    >
                      <Package className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1 sm:mr-2" />
                      <span className="hidden sm:inline">Take Away</span>
                      <span className="sm:hidden">Take</span>
                    </button>
                  </div>
                </div>
                
                <div className="glass-card-premium rounded-lg sm:rounded-xl" style={{ position: 'relative', overflow: 'visible', overflowX: 'hidden' }}>
                  <div className="bg-white/30 px-3 sm:px-4 py-2 sm:py-3 border-b-2 border-white/50">
                    <h4 className="text-sm sm:text-base font-black text-gray-900">Order Items</h4>
                  </div>
                  <div className="p-3 sm:p-4 space-y-3 sm:space-y-4" style={{ position: 'relative', overflow: 'visible', overflowX: 'hidden', overflowY: 'visible', zIndex: 'auto' }}>
                    {newOrder.items.map((item, index) => (
                      <MenuItemSelector
                        key={item.id}
                        item={item}
                        menuItems={menuItems}
                        onSelect={(menuItem) => handleMenuItemSelect(item.id, menuItem)}
                        onChange={(value) => handleItemChange(item.id, 'name', value)}
                        onQuantityChange={(value) => handleItemChange(item.id, 'quantity', value)}
                        onPriceChange={(value) => handleItemChange(item.id, 'price', value)}
                        onRemove={() => handleRemoveItem(item.id)}
                        canRemove={newOrder.items.length > 1}
                      />
                    ))}
                  </div>
                  <div className="p-3 sm:p-4 border-t-2 border-white/50">
                    <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3 pt-2">
                      <button
                        type="button"
                        onClick={handleAddItem}
                        className="btn-glass-premium text-gray-700 font-bold text-xs sm:text-sm w-full sm:w-auto px-3 sm:px-4 py-2"
                      >
                        <Plus size={14} className="sm:hidden mr-1" />
                        <Plus size={16} className="hidden sm:block mr-1 sm:mr-2" />
                        Add Item
                      </button>
                      
                      <div className="text-left sm:text-right w-full sm:w-auto">
                        <p className="text-xs sm:text-sm font-bold text-gray-600">Subtotal</p>
                        <p className="text-base sm:text-lg font-black text-gray-900">
                          ₹{newOrder.items.reduce((sum, item) => sum + (item.quantity * item.price), 0).toFixed(2)}
                        </p>
                      </div>
                    </div>
                  </div>
                </div>
                
                <div className="flex flex-col sm:flex-row justify-end gap-2 sm:gap-3 pt-3 sm:pt-4">
                  <button
                    type="button"
                    onClick={() => setShowNewOrder(false)}
                    className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2 text-xs sm:text-sm w-full sm:w-auto order-2 sm:order-1"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="btn-glass-primary font-bold text-xs sm:text-sm w-full sm:w-auto order-1 sm:order-2"
                  >
                    Place Order
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Member Dropdown Portal - Renders outside modal for proper z-index */}
      {showNewOrder && showMemberDropdown && members.length > 0 && typeof window !== 'undefined' && createPortal(
        <div 
          className="fixed bg-white/95 backdrop-blur-md rounded-xl shadow-lg border-2 border-white/60 max-h-60 overflow-y-auto"
          style={{ 
            position: 'fixed',
            top: `${dropdownPosition.top}px`,
            left: `${dropdownPosition.left}px`,
            width: `${dropdownPosition.width || 300}px`,
            zIndex: 10001,
            maxWidth: 'calc(100vw - 2rem)'
          }}
          onMouseDown={(e) => e.preventDefault()}
        >
          {members.map((member) => (
            <div
              key={member.id}
              onClick={() => handleMemberSelect(member)}
              onMouseDown={(e) => e.preventDefault()}
              className="px-4 py-3 hover:bg-[#87CEEB]/20 cursor-pointer border-b border-white/30 last:border-b-0"
            >
              <p className="font-bold text-gray-900">{member.name || member.full_name || `${member.first_name || ''} ${member.last_name || ''}`.trim()}</p>
              {member.phone && (
                <p className="text-xs text-gray-600 font-semibold">{member.phone}</p>
              )}
            </div>
          ))}
        </div>,
        document.body
      )}
      {/* Tabs Navigation */}
      <div className="glass-card-premium rounded-xl sm:rounded-2xl border-2 border-white/60 overflow-hidden mb-4 sm:mb-6">
        <div className="border-b-2 border-white/50 bg-white/20 px-3 sm:px-4 py-2 sm:py-3">
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-3 sm:gap-4">
            <nav className="flex-1 flex flex-wrap -mb-px justify-between gap-1 sm:gap-2 overflow-x-auto scrollbar-hide">
            <button
              onClick={() => setActiveTab('all')}
              className={`py-2 sm:py-3 px-2 sm:px-4 flex-1 min-w-[80px] text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-lg sm:rounded-t-xl ${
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
              <div className="flex flex-col sm:flex-row items-center justify-center gap-1 sm:gap-2">
                <ShoppingCart size={14} className="sm:hidden" />
                <div className="flex items-center gap-1 sm:gap-2">
                  <ShoppingCart size={14} className="hidden sm:block" />
                  <span className="truncate">All</span>
                </div>
                <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-bold ${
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
              className={`py-2 sm:py-3 px-2 sm:px-4 flex-1 min-w-[80px] text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-lg sm:rounded-t-xl ${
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
              <div className="flex flex-col sm:flex-row items-center justify-center gap-1 sm:gap-2">
                <Clock size={14} className="sm:hidden" />
                <div className="flex items-center gap-1 sm:gap-2">
                  <Clock size={14} className="hidden sm:block" />
                  <span className="truncate">Pending</span>
                </div>
                <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-bold ${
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
              className={`py-2 sm:py-3 px-2 sm:px-4 flex-1 min-w-[80px] text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-lg sm:rounded-t-xl ${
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
              <div className="flex flex-col sm:flex-row items-center justify-center gap-1 sm:gap-2">
                <Coffee size={14} className="sm:hidden" />
                <div className="flex items-center gap-1 sm:gap-2">
                  <Coffee size={14} className="hidden sm:block" />
                  <span className="truncate">Prep</span>
                </div>
                <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-bold ${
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
              className={`py-2 sm:py-3 px-2 sm:px-4 flex-1 min-w-[80px] text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-lg sm:rounded-t-xl ${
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
              <div className="flex flex-col sm:flex-row items-center justify-center gap-1 sm:gap-2">
                <Check size={14} className="sm:hidden" />
                <div className="flex items-center gap-1 sm:gap-2">
                  <Check size={14} className="hidden sm:block" />
                  <span className="truncate">Ready</span>
                </div>
                <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-bold ${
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
              className={`py-2 sm:py-3 px-2 sm:px-4 flex-1 min-w-[80px] text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-lg sm:rounded-t-xl ${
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
              <div className="flex flex-col sm:flex-row items-center justify-center gap-1 sm:gap-2">
                <CheckCircle className="w-3.5 h-3.5 sm:w-4 sm:h-4 sm:hidden" />
                <div className="flex items-center gap-1 sm:gap-2">
                  <CheckCircle className="w-4 h-4 hidden sm:block" />
                  <span className="truncate">Done</span>
                </div>
                <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-bold ${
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
              className={`py-2 sm:py-3 px-2 sm:px-4 flex-1 min-w-[80px] text-center font-bold text-xs sm:text-sm whitespace-nowrap transition-all duration-200 rounded-t-lg sm:rounded-t-xl ${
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
              <div className="flex flex-col sm:flex-row items-center justify-center gap-1 sm:gap-2">
                <X size={14} className="sm:hidden" />
                <div className="flex items-center gap-1 sm:gap-2">
                  <X size={14} className="hidden sm:block" />
                  <span className="truncate">Cancel</span>
                </div>
                <span className={`px-1.5 sm:px-2 py-0.5 rounded-full text-[10px] sm:text-xs font-bold ${
                  activeTab === 'cancelled' 
                    ? 'bg-[#87CEEB]/20 text-[#87CEEB]' 
                    : 'bg-gray-200/50 text-gray-600'
                }`}>
                  {allOrders.filter(o => o.status === 'cancelled').length}
                </span>
              </div>
            </button>
          </nav>
            <button 
              onClick={() => {
                setShowNewOrder(true)
                if (menuItems.length === 0) {
                  fetchMenuItems()
                }
              }}
              className="btn-glass-primary font-bold flex items-center justify-center whitespace-nowrap px-3 sm:px-4 py-2 text-xs sm:text-sm w-full sm:w-auto mt-2 sm:mt-0"
            >
              <Plus size={14} className="sm:hidden mr-1" />
              <Plus size={16} className="hidden sm:block mr-2" />
              <span>New Order</span>
            </button>
          </div>
        </div>
        
        <div className="p-4 sm:p-6 min-h-[300px] sm:min-h-[400px]">
          {isLoading ? (
            <div className="flex justify-center items-center h-48 sm:h-64">
              <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : orders.length === 0 ? (
            <div className="text-center py-8 sm:py-12">
              <ShoppingCart className="mx-auto h-10 w-10 sm:h-12 sm:w-12 text-gray-400" />
              <h3 className="mt-3 text-base sm:text-lg font-black text-gray-900">No orders</h3>
              <p className="mt-1 text-sm text-gray-600 font-semibold">
                {activeTab === 'all' 
                  ? 'No orders found.' 
                  : `No ${activeTab} orders found.`}
              </p>
              <button
                onClick={() => {
                  setShowNewOrder(true)
                  if (menuItems.length === 0) {
                    fetchMenuItems()
                  }
                }}
                className="mt-4 btn-glass-primary font-bold text-sm px-4 py-2"
              >
                Create First Order
              </button>
            </div>
          ) : (
            <div className="space-y-3 sm:space-y-4">
              {orders.map((order) => (
                <div 
                  key={order.id} 
                  className="glass-card-premium overflow-hidden hover:shadow-lg transition-shadow"
                >
                  <div className="bg-white/30 px-3 sm:px-4 py-2 sm:py-3 border-b-2 border-white/50 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-2 sm:gap-3">
                    <div className="flex items-center gap-2 sm:gap-3 flex-wrap flex-1 min-w-0">
                      <span className="font-black text-gray-900 text-sm sm:text-base truncate">{order.orderNumber}</span>
                      <span className="inline-flex items-center gap-1 px-2 sm:px-2.5 py-0.5 sm:py-1 rounded-lg sm:rounded-xl text-xs font-bold glass-badge truncate max-w-full">
                        <User size={12} className="flex-shrink-0" />
                        <span className="truncate">{order.memberName}</span>
                      </span>
                      {order.memberMobile && (
                        <span className="inline-flex items-center gap-1 px-2 sm:px-2.5 py-0.5 sm:py-1 rounded-lg sm:rounded-xl text-xs font-bold bg-white/40 text-gray-700 border border-white/50 whitespace-nowrap">
                          📱 <span className="truncate">{order.memberMobile}</span>
                        </span>
                      )}
                      <span className={`inline-flex items-center gap-1 px-2 sm:px-2.5 py-0.5 sm:py-1 rounded-lg sm:rounded-xl text-xs font-bold border whitespace-nowrap flex-shrink-0 ${
                        order.orderType === 'take_away' 
                          ? 'bg-green-100 text-green-800 border-green-300' 
                          : 'bg-blue-100 text-blue-800 border-blue-300'
                      }`}>
                        {order.orderType === 'take_away' ? <Package size={12} /> : <Coffee size={12} />}
                        <span className="hidden sm:inline">{order.orderType === 'take_away' ? 'Take Away' : 'Dine In'}</span>
                        <span className="sm:hidden">{order.orderType === 'take_away' ? 'Take' : 'Dine'}</span>
                      </span>
                      <span className={`inline-flex items-center gap-1 px-2 sm:px-3 py-1 sm:py-1.5 rounded-lg sm:rounded-xl text-xs font-bold border-2 whitespace-nowrap flex-shrink-0 ${
                        order.status === 'pending' ? 'bg-yellow-100 text-yellow-800 border-yellow-200' :
                        order.status === 'preparing' ? 'bg-blue-100 text-blue-800 border-blue-200' :
                        order.status === 'ready' ? 'bg-green-100 text-green-800 border-green-200' :
                        order.status === 'completed' ? 'bg-gray-100 text-gray-800 border-gray-200' :
                        'bg-red-100 text-red-800 border-red-200'
                      }`}>
                        {getStatusIcon(order.status)}
                        <span className="hidden sm:inline">{order.status.charAt(0).toUpperCase() + order.status.slice(1)}</span>
                        <span className="sm:hidden">{order.status.charAt(0).toUpperCase() + order.status.slice(1).substring(0, 3)}</span>
                      </span>
                    </div>
                    <div className="text-xs sm:text-sm font-semibold text-gray-600 whitespace-nowrap">
                      {formatTimeAgo(order.orderTime)}
                    </div>
                  </div>
                  
                  <div className="p-3 sm:p-4">
                    <div className="space-y-2 sm:space-y-3 mb-3 sm:mb-4">
                      {order.items.map((item: any, index: number) => (
                        <div key={index} className="flex gap-2 sm:gap-3 p-2 sm:p-3 rounded-lg sm:rounded-xl bg-white/30 border border-white/40">
                          {item.image_url && (
                            <img 
                              src={item.image_url} 
                              alt={item.name}
                              className="w-12 h-12 sm:w-16 sm:h-16 rounded-lg object-cover border border-white/50 flex-shrink-0"
                              onError={(e) => {
                                (e.target as HTMLImageElement).style.display = 'none';
                              }}
                            />
                          )}
                          <div className="flex-1 min-w-0">
                            <div className="flex items-start justify-between gap-2">
                              <div className="flex-1 min-w-0">
                                <div className="flex items-center gap-1 sm:gap-2 mb-1 flex-wrap">
                                  <span className="font-black text-gray-900 text-xs sm:text-sm whitespace-nowrap">{item.quantity}x</span>
                                  <span className="font-bold text-gray-900 text-xs sm:text-sm truncate flex-1">{item.name || 'Item'}</span>
                                </div>
                                {item.description && (
                                  <p className="text-xs text-gray-600 font-medium mt-1 line-clamp-2 break-words">{item.description}</p>
                                )}
                              </div>
                              <span className="font-black text-gray-900 text-xs sm:text-sm whitespace-nowrap flex-shrink-0">₹{(item.quantity * item.price).toFixed(2)}</span>
                            </div>
                          </div>
                        </div>
                      ))}
                    </div>
                    
                    <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-2 sm:gap-3 pt-2 sm:pt-3 border-t-2 border-white/50">
                      <div className="text-xs sm:text-sm font-semibold text-gray-600 truncate w-full sm:w-auto">
                        {order.preparedBy && (
                          <span className="truncate block">Prepared by: {order.preparedBy}</span>
                        )}
                      </div>
                      <div className="flex items-center gap-2 w-full sm:w-auto justify-end sm:justify-start">
                        <span className="font-bold text-gray-900 text-sm sm:text-base">Total:</span>
                        <span className="text-base sm:text-lg font-black text-gray-900">₹{order.total.toFixed(2)}</span>
                      </div>
                    </div>
                    
                    {order.status !== 'completed' && order.status !== 'cancelled' && (
                      <div className="mt-3 sm:mt-4 pt-2 sm:pt-3 border-t-2 border-white/50 flex flex-col sm:flex-row justify-end gap-2">
                        {order.status === 'pending' && (
                          <>
                            <button
                              onClick={() => handleStatusUpdate(order.id, 'preparing')}
                              className="btn-glass-primary font-bold text-xs sm:text-sm w-full sm:w-auto"
                            >
                              Start Preparing
                            </button>
                            <button
                              onClick={() => handleStatusUpdate(order.id, 'cancelled')}
                              className="btn-glass-danger font-bold text-xs sm:text-sm w-full sm:w-auto"
                            >
                              Cancel Order
                            </button>
                          </>
                        )}
                        
                        {order.status === 'preparing' && (
                          <button
                            onClick={() => handleStatusUpdate(order.id, 'ready')}
                            className="btn-glass-success font-bold text-xs sm:text-sm w-full sm:w-auto"
                          >
                            Mark as Ready
                          </button>
                        )}
                        
                        {order.status === 'ready' && (
                          <button
                            onClick={() => handleStatusUpdate(order.id, 'completed')}
                            className="btn-glass-secondary font-bold text-xs sm:text-sm w-full sm:w-auto"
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
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6">
        <div className="glass-card-premium p-4 sm:p-6">
          <h3 className="text-base sm:text-lg font-black text-gray-900 mb-3 sm:mb-4">Today's Summary</h3>
          <div className="space-y-3 sm:space-y-4">
            <div className="stat-card-premium group min-h-[120px] sm:min-h-[140px]">
              <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-blue opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-3 sm:mb-4">
                  <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight break-words pr-2">Total Orders</p>
                  <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                    <ShoppingCart className="h-5 w-5 sm:h-6 sm:w-6 text-[#3B82F6]" />
                  </div>
                </div>
                <div className="stat-number text-2xl sm:text-3xl mb-2 sm:mb-3 break-words">
                  {orders.filter(o => new Date(o.orderTime).toDateString() === new Date().toDateString()).length}
                </div>
              </div>
            </div>
            
            <div className="stat-card-premium group min-h-[120px] sm:min-h-[140px]">
              <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-green opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-3 sm:mb-4">
                  <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight break-words pr-2">Revenue</p>
                  <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                    <DollarSign className="h-5 w-5 sm:h-6 sm:w-6 text-[#10B981]" />
                  </div>
                </div>
                <div className="stat-number text-xl sm:text-2xl lg:text-3xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">
                  ₹{allOrders
                    .filter(o => new Date(o.orderTime).toDateString() === new Date().toDateString())
                    .reduce((sum, order) => sum + order.total, 0)
                    .toLocaleString('en-IN', { maximumFractionDigits: 2 })}
                </div>
              </div>
            </div>
            
            <div className="stat-card-premium group min-h-[120px] sm:min-h-[140px]">
              <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-yellow opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-3 sm:mb-4">
                  <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight break-words pr-2">Avg. Order Value</p>
                  <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                    <BarChart2 className="h-5 w-5 sm:h-6 sm:w-6 text-[#F59E0B]" />
                  </div>
                </div>
                <div className="stat-number text-xl sm:text-2xl lg:text-3xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">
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
        
        <div className="lg:col-span-2 glass-card-premium p-4 sm:p-6 overflow-hidden">
          <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-2 sm:gap-4 mb-3 sm:mb-4">
            <h3 className="text-base sm:text-lg font-black text-gray-900">Recent Orders</h3>
            <button className="text-xs sm:text-sm font-bold text-gray-600 hover:text-gray-900 whitespace-nowrap">View All</button>
          </div>
          
          <div className="overflow-x-auto -mx-4 sm:-mx-6 px-4 sm:px-6">
            <table className="min-w-full">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Order
                  </th>
                  <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Member
                  </th>
                  <th scope="col" className="hidden sm:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Mobile
                  </th>
                  <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Type
                  </th>
                  <th scope="col" className="hidden md:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Items
                  </th>
                  <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Total
                  </th>
                  <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Status
                  </th>
                  <th scope="col" className="hidden lg:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">
                    Time
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {allOrders
                  .sort((a, b) => new Date(b.orderTime).getTime() - new Date(a.orderTime).getTime())
                  .slice(0, 5)
                  .map((order) => (
                    <tr key={order.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900 truncate max-w-[100px] sm:max-w-none">
                        {order.orderNumber}
                      </td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900 truncate max-w-[120px] sm:max-w-none">
                        {order.memberName}
                      </td>
                      <td className="hidden sm:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-700 truncate">
                        {order.memberMobile || 'N/A'}
                      </td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                        <span className={`inline-flex items-center gap-1 px-1.5 sm:px-2.5 py-0.5 rounded-lg text-[10px] sm:text-xs font-bold border ${
                          order.orderType === 'take_away' 
                            ? 'bg-green-100 text-green-800 border-green-300' 
                            : 'bg-blue-100 text-blue-800 border-blue-300'
                        }`}>
                          {order.orderType === 'take_away' ? <Package size={10} className="sm:hidden" /> : <Coffee size={10} className="sm:hidden" />}
                          {order.orderType === 'take_away' ? <Package size={12} className="hidden sm:block" /> : <Coffee size={12} className="hidden sm:block" />}
                          <span className="hidden sm:inline">{order.orderType === 'take_away' ? 'Take Away' : 'Dine In'}</span>
                          <span className="sm:hidden">{order.orderType === 'take_away' ? 'Take' : 'Dine'}</span>
                        </span>
                      </td>
                      <td className="hidden md:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {order.items.length} items
                      </td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        ₹{order.total.toFixed(2)}
                      </td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                        <span className={`px-2 sm:px-3 py-1 sm:py-1.5 inline-flex text-[10px] sm:text-xs font-bold rounded-lg sm:rounded-xl border-2 ${
                          order.status === 'pending' ? 'bg-yellow-100 text-yellow-800 border-yellow-200' :
                          order.status === 'preparing' ? 'bg-blue-100 text-blue-800 border-blue-200' :
                          order.status === 'ready' ? 'bg-green-100 text-green-800 border-green-200' :
                          order.status === 'completed' ? 'bg-gray-100 text-gray-800 border-gray-200' :
                          'bg-red-100 text-red-800 border-red-200'
                        }`}>
                          <span className="hidden sm:inline">{order.status.charAt(0).toUpperCase() + order.status.slice(1)}</span>
                          <span className="sm:hidden">{order.status.charAt(0).toUpperCase() + order.status.slice(1).substring(0, 3)}</span>
                        </span>
                      </td>
                      <td className="hidden lg:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {formatTimeAgo(order.orderTime)}
                      </td>
                    </tr>
                  ))}
                
                {allOrders.length === 0 && (
                  <tr>
                    <td colSpan={8} className="px-6 py-8 text-center text-sm text-gray-500">
                      No orders found
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}

