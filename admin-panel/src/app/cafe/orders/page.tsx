"use client"

import { useEffect, useState, useRef } from "react"
import { createPortal } from "react-dom"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi, membersApi } from "@/lib/services/api.service"
import { ShoppingCart, Clock, Check, X, Plus, Search, Filter, MoreHorizontal, User, Coffee, CheckCircle, DollarSign, BarChart2 } from "lucide-react"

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
              price: menuItem.price || 0 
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
    setNewOrder({
      ...newOrder,
      member_id: member.id,
      memberName: memberName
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-6">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
              <Coffee className="h-5 w-5 text-white" />
            </div>
            <div>
              <h1 className="text-3xl font-black text-gray-900 tracking-tight">Cafe Orders</h1>
              {userLocationName && (
                <p className="text-sm text-gray-600 font-semibold mt-1">
                  Location: {userLocationName}
                </p>
              )}
            </div>
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage cafe orders and track their status
          </p>
        </div>
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
          <input 
            type="text" 
            placeholder="Search orders..." 
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium"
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
              
              <form onSubmit={handleCreateOrder} className="space-y-4" style={{ position: 'relative' }}>
                <div className="relative" style={{ position: 'relative' }}>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Member</label>
                  <div className="relative" style={{ position: 'relative' }}>
                    <input
                      type="text"
                      required
                      value={memberSearchTerm}
                      onChange={(e) => {
                        setMemberSearchTerm(e.target.value)
                        setShowMemberDropdown(true)
                        if (!e.target.value) {
                          setNewOrder({...newOrder, member_id: '', memberName: ''})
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
                      className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60"
                      placeholder="Search member by name or phone..."
                    />
                  </div>
                  {newOrder.member_id && (
                    <p className="text-xs text-gray-600 font-semibold mt-1">Selected: {newOrder.memberName}</p>
                  )}
                </div>
                
                <div className="glass-card-premium rounded-xl" style={{ position: 'relative', overflow: 'visible', overflowX: 'hidden' }}>
                  <div className="bg-white/30 px-4 py-3 border-b-2 border-white/50">
                    <h4 className="font-black text-gray-900">Order Items</h4>
                  </div>
                  <div className="p-4 space-y-4" style={{ position: 'relative', overflow: 'visible', overflowX: 'hidden', overflowY: 'visible', zIndex: 'auto' }}>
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
                  <div className="p-4 border-t-2 border-white/50">
                    <div className="flex justify-between items-center pt-2">
                      <button
                        type="button"
                        onClick={handleAddItem}
                        className="btn-glass-premium text-gray-700 font-bold text-sm"
                      >
                        <Plus size={16} className="mr-1" />
                        Add Item
                      </button>
                      
                      <div className="text-right">
                        <p className="text-sm font-bold text-gray-600">Subtotal</p>
                        <p className="text-lg font-black text-gray-900">
                          ₹{newOrder.items.reduce((sum, item) => sum + (item.quantity * item.price), 0).toFixed(2)}
                        </p>
                      </div>
                    </div>
                  </div>
                </div>
                
                <div className="flex justify-end gap-3 pt-4">
                  <button
                    type="button"
                    onClick={() => setShowNewOrder(false)}
                    className="btn-glass-premium text-gray-700 font-bold px-6"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="btn-glass-primary font-bold"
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
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden mb-6">
        <div className="border-b-2 border-white/50 bg-white/20 px-4 py-2">
          <div className="flex items-center justify-between gap-4">
            <nav className="flex-1 flex -mb-px justify-between">
            <button
              onClick={() => setActiveTab('all')}
              className={`py-4 px-4 flex-1 text-center font-bold text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl ${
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
              <div className="flex items-center justify-center gap-2">
                <ShoppingCart size={16} />
                <span>All Orders</span>
                <span className={`ml-1 px-2 py-0.5 rounded-full text-xs font-bold ${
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
              className={`py-4 px-4 flex-1 text-center font-bold text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl ${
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
              <div className="flex items-center justify-center gap-2">
                <Clock size={16} />
                <span>Pending</span>
                <span className={`ml-1 px-2 py-0.5 rounded-full text-xs font-bold ${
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
              className={`py-4 px-4 flex-1 text-center font-bold text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl ${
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
              <div className="flex items-center justify-center gap-2">
                <Coffee size={16} />
                <span>Preparing</span>
                <span className={`ml-1 px-2 py-0.5 rounded-full text-xs font-bold ${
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
              className={`py-4 px-4 flex-1 text-center font-bold text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl ${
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
              <div className="flex items-center justify-center gap-2">
                <Check size={16} />
                <span>Ready</span>
                <span className={`ml-1 px-2 py-0.5 rounded-full text-xs font-bold ${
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
              className={`py-4 px-4 flex-1 text-center font-bold text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl ${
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
              <div className="flex items-center justify-center gap-2">
                <CheckCircle className="w-4 h-4" />
                <span>Completed</span>
                <span className={`ml-1 px-2 py-0.5 rounded-full text-xs font-bold ${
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
              className={`py-4 px-4 flex-1 text-center font-bold text-sm whitespace-nowrap transition-all duration-200 rounded-t-xl ${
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
              <div className="flex items-center justify-center gap-2">
                <X size={16} />
                <span>Cancelled</span>
                <span className={`ml-1 px-2 py-0.5 rounded-full text-xs font-bold ${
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
              className="btn-glass-primary font-bold flex items-center whitespace-nowrap px-4 py-2 text-sm"
            >
              <Plus size={16} className="mr-2" />
              New Order
            </button>
          </div>
        </div>
        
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
                      <span className={`inline-flex items-center gap-1 px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                        order.status === 'pending' ? 'bg-yellow-100 text-yellow-800 border-yellow-200' :
                        order.status === 'preparing' ? 'bg-blue-100 text-blue-800 border-blue-200' :
                        order.status === 'ready' ? 'bg-green-100 text-green-800 border-green-200' :
                        order.status === 'completed' ? 'bg-gray-100 text-gray-800 border-gray-200' :
                        'bg-red-100 text-red-800 border-red-200'
                      }`}>
                        {getStatusIcon(order.status)}
                        {order.status.charAt(0).toUpperCase() + order.status.slice(1)}
                      </span>
                    </div>
                    <div className="text-sm font-semibold text-gray-600">
                      {formatTimeAgo(order.orderTime)}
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
                              className="btn-glass-primary font-bold text-sm"
                            >
                              Start Preparing
                            </button>
                            <button
                              onClick={() => handleStatusUpdate(order.id, 'cancelled')}
                              className="btn-glass-danger font-bold text-sm"
                            >
                              Cancel Order
                            </button>
                          </>
                        )}
                        
                        {order.status === 'preparing' && (
                          <button
                            onClick={() => handleStatusUpdate(order.id, 'ready')}
                            className="btn-glass-success font-bold text-sm"
                          >
                            Mark as Ready
                          </button>
                        )}
                        
                        {order.status === 'ready' && (
                          <button
                            onClick={() => handleStatusUpdate(order.id, 'completed')}
                            className="btn-glass-secondary font-bold text-sm"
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
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="glass-card-premium p-6">
          <h3 className="font-black text-gray-900 mb-4">Today's Summary</h3>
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
        
        <div className="md:col-span-2 glass-card-premium p-6 overflow-hidden">
          <div className="flex justify-between items-center mb-4">
            <h3 className="font-black text-gray-900">Recent Orders</h3>
            <button className="text-sm font-bold text-gray-600 hover:text-gray-900">View All</button>
          </div>
          
          <div className="overflow-x-auto">
            <table className="min-w-full">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th scope="col" className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                    Order
                  </th>
                  <th scope="col" className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                    Member
                  </th>
                  <th scope="col" className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                    Items
                  </th>
                  <th scope="col" className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                    Total
                  </th>
                  <th scope="col" className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                    Status
                  </th>
                  <th scope="col" className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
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
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">
                        {order.orderNumber}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {order.memberName}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {order.items.length} items
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        ₹{order.total.toFixed(2)}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-3 py-1.5 inline-flex text-xs font-bold rounded-xl border-2 ${
                          order.status === 'pending' ? 'bg-yellow-100 text-yellow-800 border-yellow-200' :
                          order.status === 'preparing' ? 'bg-blue-100 text-blue-800 border-blue-200' :
                          order.status === 'ready' ? 'bg-green-100 text-green-800 border-green-200' :
                          order.status === 'completed' ? 'bg-gray-100 text-gray-800 border-gray-200' :
                          'bg-red-100 text-red-800 border-red-200'
                        }`}>
                          {order.status.charAt(0).toUpperCase() + order.status.slice(1)}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {formatTimeAgo(order.orderTime)}
                      </td>
                    </tr>
                  ))}
                
                {allOrders.length === 0 && (
                  <tr>
                    <td colSpan={6} className="px-6 py-4 text-center text-sm text-gray-500">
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

