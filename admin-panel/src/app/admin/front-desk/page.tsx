"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, classesApi, paymentsApi, notificationsApi } from "@/lib/services/api.service"
import { 
  Search, 
  Clock, 
  User, 
  Calendar, 
  Check, 
  X, 
  Plus, 
  Users, 
  CreditCard, 
  AlertCircle, 
  BarChart2, 
  CalendarDays,
  Clock3,
  Dumbbell,
  ClipboardList,
  Bell,
  MessageSquare,
  CheckCircle2,
  AlertTriangle
} from "lucide-react"
import { format, isToday, isThisWeek, isThisMonth, parseISO, isAfter, isBefore, subDays } from 'date-fns'


type TimeRange = 'today' | 'week' | 'month' | 'all'

export default function FrontDeskDashboard() {
  const router = useRouter()
  // User info from session (already defined above)
  const [isLoading, setIsLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [activeTab, setActiveTab] = useState('check-in')
  const [timeRange, setTimeRange] = useState<TimeRange>('today')
  const [members, setMembers] = useState<any[]>([])
  const [classes, setClasses] = useState<any[]>([])
  const [payments, setPayments] = useState<any[]>([])
  const [notifications, setNotifications] = useState<any[]>([])
  const [showCheckInModal, setShowCheckInModal] = useState(false)
  const [showCheckOutModal, setShowCheckOutModal] = useState(false)
  const [selectedMember, setSelectedMember] = useState<any>(null)
  const [quickActions, setQuickActions] = useState([
    { id: 1, name: 'New Member', icon: <Users className="h-6 w-6" />, action: 'new-member' },
    { id: 2, name: 'New Enquiry', icon: <ClipboardList className="h-6 w-6" />, action: 'new-enquiry' },
    { id: 3, name: 'Check In Member', icon: <CheckCircle2 className="h-6 w-6" />, action: 'check-in' },
    { id: 4, name: 'Process Payment', icon: <CreditCard className="h-6 w-6" />, action: 'payment' },
  ])

  const { data: session, status } = useSession()

  // Load data from API
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    
    fetchData()
  }, [session, status, router, timeRange])

  const fetchData = async () => {
    setIsLoading(true)
    try {
      const dateFrom = timeRange === 'today' ? new Date().toISOString().split('T')[0] : 
                      timeRange === 'week' ? new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0] :
                      timeRange === 'month' ? new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0] : undefined

      const [membersResponse, classesResponse, paymentsResponse, notificationsResponse] = await Promise.all([
        membersApi.getAll(),
        classesApi.getAll({ date: new Date().toISOString().split('T')[0] }),
        paymentsApi.getAll({ dateFrom }),
        notificationsApi.getAll({ read: false }),
      ])

      // Transform members
      const membersData = Array.isArray(membersResponse.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName} ${m.last_name || m.lastName}`,
        email: m.email,
        membership: m.membership_type || m.membershipType || m.membership_plan?.name,
        checkInTime: m.check_in_time || m.checkInTime,
        checkOutTime: m.check_out_time || m.checkOutTime,
        membershipExpiry: m.membership_expiry || m.membershipExpiry,
        status: m.check_in_time ? (m.check_out_time ? "checked-out" : "checked-in") : "not-checked-in",
        photo: m.photo || m.profile_image,
      })))

      // Transform classes
      const classesData = Array.isArray(classesResponse.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      setClasses(classesData.map((c: any) => ({
        id: c.id || c._id,
        name: c.title || c.name,
        instructor: c.trainer_name || c.instructor,
        time: c.start_time || c.time,
        duration: c.duration || 60,
        capacity: c.capacity,
        booked: c.attendees?.length || c.booked || 0,
        status: c.status,
      })))

      // Transform payments
      const paymentsData = Array.isArray(paymentsResponse.data) ? paymentsResponse.data : (Array.isArray(paymentsResponse) ? paymentsResponse : [])
      setPayments(paymentsData.map((p: any) => ({
        id: p.id || p._id,
        member: p.member_name || `${p.member?.first_name || ''} ${p.member?.last_name || ''}`.trim(),
        amount: p.amount,
        date: p.payment_date || p.date,
        status: p.status,
        type: p.payment_type || p.type,
      })))

      // Transform notifications
      const notificationsData = Array.isArray(notificationsResponse.data) ? notificationsResponse.data : notificationsResponse
      setNotifications(notificationsData.map((n: any) => ({
        id: n.id || n._id,
        message: n.message || n.title,
        type: n.type || 'info',
        time: n.created_at || n.time,
        read: n.read || false,
      })))
    } catch (error: any) {
      console.error('Error fetching data:', error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view this data.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || 'Failed to fetch data')
      }
      // Set empty arrays on error to prevent UI crashes
      setMembers([])
      setClasses([])
      setPayments([])
      setNotifications([])
    } finally {
      setIsLoading(false)
    }
  }

  // Filter members based on search term
  const filteredMembers = members.filter(member => 
    member.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.id.toLowerCase().includes(searchTerm.toLowerCase())
  )

  // Filter classes based on time range
  const filteredClasses = classes.filter(gymClass => {
    const classDate = parseISO(gymClass.time)
    const now = new Date()
    
    switch (timeRange) {
      case 'today':
        return isToday(classDate)
      case 'week':
        return isThisWeek(classDate, { weekStartsOn: 1 })
      case 'month':
        return isThisMonth(classDate)
      default:
        return true
    }
  })

  // Handle member check-in
  const handleCheckIn = (memberId: string) => {
    setMembers(members.map(member => 
      member.id === memberId 
        ? { 
            ...member, 
            checkInTime: new Date().toISOString(),
            status: 'checked-in'
          } 
        : member
    ))
    toast.success("Member checked in successfully")
    setShowCheckInModal(false)
  }

  // Handle member check-out
  const handleCheckOut = (memberId: string) => {
    setMembers(members.map(member => 
      member.id === memberId 
        ? { 
            ...member, 
            checkOutTime: new Date().toISOString(),
            status: 'checked-out'
          } 
        : member
    ))
    toast.success("Member checked out successfully")
    setShowCheckOutModal(false)
  }

  // Handle quick action
  const handleQuickAction = (action: string) => {
    switch (action) {
      case 'check-in':
        setShowCheckInModal(true)
        break
      case 'payment':
        router.push('/admin/payments')
        break
      case 'new-member':
        router.push('/admin/members/new')
        break
      case 'new-enquiry':
        router.push('/admin/enquiries/new')
        break
      case 'book-class':
        router.push('/admin/classes')
        break
      default:
        break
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

  // Calculate statistics
  const stats = [
    { 
      name: 'Total Check-ins Today', 
      value: members.filter(m => m.checkInTime && isToday(parseISO(m.checkInTime))).length,
      icon: <Users className="h-6 w-6 text-white" />,
      change: '+12%',
      changeType: 'increase',
      bgColor: 'bg-brand-light-blue'
    },
    { 
      name: 'Active Members', 
      value: members.length,
      icon: <User className="h-6 w-6 text-white" />,
      change: '+5%',
      changeType: 'increase',
      bgColor: 'bg-green-500'
    },
    { 
      name: 'Upcoming Classes', 
      value: classes.filter(c => isAfter(parseISO(c.time), new Date())).length,
      icon: <Dumbbell className="h-6 w-6 text-white" />,
      change: '0%',
      changeType: 'neutral',
      bgColor: 'bg-purple-500'
    },
    { 
      name: 'Pending Payments', 
      value: payments.filter(p => p.status === 'pending').length,
      icon: <CreditCard className="h-6 w-6 text-white" />,
      change: '-2%',
      changeType: 'decrease',
      bgColor: 'bg-yellow-500'
    },
  ]

  // Get recent activities
  const recentActivities = [
    { id: 1, type: 'check-in', member: 'John Doe', time: '2 minutes ago', status: 'success' },
    { id: 2, type: 'payment', member: 'Jane Smith', time: '15 minutes ago', status: 'pending' },
    { id: 3, type: 'class', member: 'Yoga Class', time: '1 hour ago', status: 'completed' },
    { id: 4, type: 'check-out', member: 'Mike Johnson', time: '2 hours ago', status: 'success' },
    { id: 5, type: 'membership', member: 'New membership activated', time: '3 hours ago', status: 'success' },
  ]

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
  if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
    return null
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
            Front Desk Dashboard
          </h1>
          <p className="text-base text-gray-600 font-medium">
            Welcome back, {session?.user?.name || 'User'}
          </p>
        </div>
        <div className="relative w-80">
          <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
              <Search className="h-5 w-5 text-gray-400" />
            </div>
            <input
              type="text"
              placeholder="Search members..."
            className="block w-full pl-12 pr-4 py-3 border-2 border-gray-200 rounded-xl leading-5 bg-white/50 backdrop-blur-sm placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
        </div>
      </div>

      {/* Quick Stats */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        {stats.map((stat) => (
          <div key={stat.name} className="bg-white overflow-hidden shadow rounded-lg">
            <div className="p-5">
              <div className="flex items-center">
                <div className={`flex-shrink-0 rounded-md p-3 ${stat.bgColor}`}>
                  {stat.icon}
                </div>
                <div className="ml-5 w-0 flex-1">
                  <dl>
                    <dt className="text-sm font-medium text-gray-500 truncate">{stat.name}</dt>
                    <dd className="flex items-baseline">
                      <div className="text-2xl font-semibold text-white">{stat.value}</div>
                      <div className={`ml-2 flex items-baseline text-sm font-semibold ${
                        stat.changeType === 'increase' ? 'text-green-600' : 
                        stat.changeType === 'decrease' ? 'text-red-600' : 'text-gray-500'
                      }`}>
                        {stat.changeType === 'increase' ? (
                          <span className="sr-only">Increased by</span>
                        ) : stat.changeType === 'decrease' ? (
                          <span className="sr-only">Decreased by</span>
                        ) : null}
                        {stat.change}
                      </div>
                    </dd>
                  </dl>
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Quick Actions */}
      <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 rounded-lg p-4 mb-6">
        <h2 className="text-lg font-medium text-white mb-4">Quick Actions</h2>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          {quickActions.map((action) => (
            <button
              key={action.id}
              onClick={() => handleQuickAction(action.action)}
              className="flex flex-col items-center justify-center p-4 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors"
            >
              <div className="h-12 w-12 rounded-full bg-brand-light-blue/20 flex items-center justify-center text-brand-light-blue mb-2">
                {action.icon}
              </div>
              <span className="text-sm font-medium text-gray-700 text-center">{action.name}</span>
            </button>
          ))}
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column */}
        <div className="lg:col-span-2 space-y-6">
          {/* Member Check-in/out */}
          <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 rounded-lg overflow-hidden">
            <div className="px-4 py-5 sm:px-6 border-b border-gray-200">
              <h3 className="text-lg font-semibold text-white leading-6 text-white">Member Check-in/out</h3>
            </div>
            <div className="px-4 py-5 sm:p-6">
              <div className="flex space-x-4 mb-4">
                <button
                  onClick={() => setActiveTab('check-in')}
                  className={`px-3 py-2 text-sm font-medium rounded-md ${
                    activeTab === 'check-in'
                      ? 'bg-brand-light-blue/20 text-brand-light-blue'
                      : 'text-gray-500 hover:text-gray-700'
                  }`}
                >
                  Check-in
                </button>
                <button
                  onClick={() => setActiveTab('check-out')}
                  className={`px-3 py-2 text-sm font-medium rounded-md ${
                    activeTab === 'check-out'
                      ? 'bg-brand-light-blue/20 text-brand-light-blue'
                      : 'text-gray-500 hover:text-gray-700'
                  }`}
                >
                  Check-out
                </button>
              </div>
              
              {activeTab === 'check-in' ? (
                <div>
                  <div className="mb-4">
                    <input
                      type="text"
                      placeholder="Search members to check in..."
                      className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                      value={searchTerm}
                      onChange={(e) => setSearchTerm(e.target.value)}
                    />
                  </div>
                  
                  <div className="overflow-hidden border border-gray-200 rounded-lg">
                    <table className="min-w-full divide-y divide-gray-200">
                      <thead className="bg-gray-50">
                        <tr>
                          <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Member
                          </th>
                          <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Membership
                          </th>
                          <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Status
                          </th>
                          <th scope="col" className="relative px-6 py-3">
                            <span className="sr-only">Actions</span>
                          </th>
                        </tr>
                      </thead>
                      <tbody className="bg-white divide-y divide-gray-200">
                        {filteredMembers.map((member) => (
                          <tr key={member.id}>
                            <td className="px-6 py-4 whitespace-nowrap">
                              <div className="flex items-center">
                                <div className="flex-shrink-0 h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                                  <User className="h-6 w-6 text-gray-500" />
                                </div>
                                <div className="ml-4">
                                  <div className="text-sm font-medium text-white">{member.name}</div>
                                  <div className="text-sm text-gray-500">{member.email}</div>
                                </div>
                              </div>
                            </td>
                            <td className="px-6 py-4 whitespace-nowrap">
                              <div className="text-sm text-white">{member.membership}</div>
                              <div className="text-sm text-gray-500">Expires: {formatDate(member.membershipExpiry, false)}</div>
                            </td>
                            <td className="px-6 py-4 whitespace-nowrap">
                              {member.status === 'checked-in' ? (
                                <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-800">
                                  Checked In
                                </span>
                              ) : (
                                <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-gray-100 text-gray-800">
                                  Not Checked In
                                </span>
                              )}
                            </td>
                            <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                              {member.status !== 'checked-in' ? (
                                <button
                                  onClick={() => {
                                    setSelectedMember(member)
                                    setShowCheckInModal(true)
                                  }}
                                  className="text-brand-light-blue hover:text-brand-light-blue"
                                >
                                  Check In
                                </button>
                              ) : (
                                <span className="text-gray-400">Already checked in</span>
                              )}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              ) : (
                <div>
                  <div className="mb-4">
                    <input
                      type="text"
                      placeholder="Search members to check out..."
                      className="block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm"
                      value={searchTerm}
                      onChange={(e) => setSearchTerm(e.target.value)}
                    />
                  </div>
                  
                  <div className="overflow-hidden border border-gray-200 rounded-lg">
                    <table className="min-w-full divide-y divide-gray-200">
                      <thead className="bg-gray-50">
                        <tr>
                          <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Member
                          </th>
                          <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Check-in Time
                          </th>
                          <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                            Duration
                          </th>
                          <th scope="col" className="relative px-6 py-3">
                            <span className="sr-only">Actions</span>
                          </th>
                        </tr>
                      </thead>
                      <tbody className="bg-white divide-y divide-gray-200">
                        {members
                          .filter(member => member.status === 'checked-in')
                          .map((member) => (
                            <tr key={member.id}>
                              <td className="px-6 py-4 whitespace-nowrap">
                                <div className="flex items-center">
                                  <div className="flex-shrink-0 h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                                    <User className="h-6 w-6 text-gray-500" />
                                  </div>
                                  <div className="ml-4">
                                    <div className="text-sm font-medium text-white">{member.name}</div>
                                    <div className="text-sm text-gray-500">{member.email}</div>
                                  </div>
                                </div>
                              </td>
                              <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                {formatDate(member.checkInTime || '')}
                              </td>
                              <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                {member.checkInTime 
                                  ? `${Math.floor((new Date().getTime() - new Date(member.checkInTime).getTime()) / (1000 * 60))} min` 
                                  : '--'}
                              </td>
                              <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                                <button
                                  onClick={() => {
                                    setSelectedMember(member)
                                    setShowCheckOutModal(true)
                                  }}
                                  className="text-brand-light-blue hover:text-brand-light-blue"
                                >
                                  Check Out
                                </button>
                              </td>
                            </tr>
                          ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}
            </div>
          </div>

          {/* Upcoming Classes */}
          <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 rounded-lg overflow-hidden">
            <div className="px-4 py-5 sm:px-6 border-b border-gray-200 flex justify-between items-center">
              <h3 className="text-lg font-semibold text-white leading-6 text-white">Upcoming Classes</h3>
              <div className="flex space-x-2">
                <select
                  value={timeRange}
                  onChange={(e) => setTimeRange(e.target.value as TimeRange)}
                  className="block w-full pl-3 pr-10 py-2 text-base border border-gray-300 focus:outline-none focus:ring-brand-light-blue focus:border-brand-light-blue sm:text-sm rounded-md"
                >
                  <option value="today">Today</option>
                  <option value="week">This Week</option>
                  <option value="month">This Month</option>
                  <option value="all">All Upcoming</option>
                </select>
                <button
                  onClick={() => router.push('/admin/classes')}
                  className="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-brand-light-blue bg-brand-light-blue/20 hover:bg-brand-light-blue/30 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue"
                >
                  View All
                </button>
              </div>
            </div>
            <div className="px-4 py-5 sm:p-6">
              <div className="overflow-hidden">
                <table className="min-w-full divide-y divide-gray-200">
                  <thead className="bg-gray-50">
                    <tr>
                      <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        Class
                      </th>
                      <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        Instructor
                      </th>
                      <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        Time
                      </th>
                      <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                        Availability
                      </th>
                    </tr>
                  </thead>
                  <tbody className="bg-white divide-y divide-gray-200">
                    {filteredClasses.length > 0 ? (
                      filteredClasses.map((gymClass) => (
                        <tr key={gymClass.id} className="hover:bg-gray-50 cursor-pointer" onClick={() => router.push(`/admin/classes/${gymClass.id}`)}>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <div className="text-sm font-medium text-white">{gymClass.name}</div>
                            <div className="text-sm text-gray-500">{gymClass.duration} min</div>
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            {gymClass.instructor}
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <div className="text-sm text-white">{formatDate(gymClass.time)}</div>
                            <div className="text-sm text-gray-500">
                              {gymClass.status === 'completed' ? 'Completed' : 'Upcoming'}
                            </div>
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <div className="w-full bg-gray-200 rounded-full h-2.5">
                              <div 
                                className={`h-2.5 rounded-full ${
                                  (gymClass.booked / gymClass.capacity) > 0.9 ? 'bg-red-500' : 
                                  (gymClass.booked / gymClass.capacity) > 0.7 ? 'bg-yellow-500' : 'bg-green-500'
                                }`}
                                style={{ width: `${(gymClass.booked / gymClass.capacity) * 100}%` }}
                              ></div>
                            </div>
                            <div className="text-sm text-gray-500 mt-1">
                              {gymClass.booked} / {gymClass.capacity} spots filled
                            </div>
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan={4} className="px-6 py-4 text-center text-sm text-gray-500">
                          No classes found for the selected time period.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </div>

        {/* Right Column */}
        <div className="space-y-6 relative">
          {/* Recent Activities */}
          <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 rounded-lg overflow-hidden">
            <div className="px-4 py-5 sm:px-6 border-b border-gray-200">
              <h3 className="text-lg font-semibold text-white leading-6 text-white">Recent Activities</h3>
            </div>
            <div className="px-4 py-5 sm:p-6">
              <div className="flow-root">
                <ul className="-mb-8">
                  {recentActivities.map((activity, activityIdx) => (
                    <li key={activity.id}>
                      <div className="relative pb-8">
                        {activityIdx !== recentActivities.length - 1 ? (
                          <span className="absolute top-4 left-4 -ml-px h-full w-0.5 bg-gray-200" aria-hidden="true" />
                        ) : null}
                        <div className="relative flex space-x-3">
                          <div>
                            <span className={`h-8 w-8 rounded-full flex items-center justify-center ring-8 ring-white ${
                              activity.status === 'success' ? 'bg-green-500' :
                              activity.status === 'pending' ? 'bg-yellow-500' : 'bg-brand-light-blue'
                            }`}>
                              {activity.type === 'check-in' || activity.type === 'check-out' ? (
                                <User className="h-5 w-5 text-white" />
                              ) : activity.type === 'payment' ? (
                                <CreditCard className="h-5 w-5 text-white" />
                              ) : activity.type === 'class' ? (
                                <Dumbbell className="h-5 w-5 text-white" />
                              ) : (
                                <Bell className="h-5 w-5 text-white" />
                              )}
                            </span>
                          </div>
                          <div className="flex min-w-0 flex-1 justify-between space-x-4 pt-1.5">
                            <div>
                              <p className="text-sm text-gray-800">
                                {activity.type === 'check-in' ? `${activity.member} checked in` :
                                 activity.type === 'check-out' ? `${activity.member} checked out` :
                                 activity.type === 'payment' ? `Payment received from ${activity.member}` :
                                 activity.type === 'class' ? `${activity.member} completed` :
                                 activity.member}
                              </p>
                              <p className="text-sm text-gray-500">{activity.time}</p>
                            </div>
                            <div className="whitespace-nowrap text-right text-sm text-gray-500">
                              {activity.status === 'success' ? (
                                <CheckCircle2 className="h-5 w-5 text-green-500" />
                              ) : activity.status === 'pending' ? (
                                <Clock3 className="h-5 w-5 text-yellow-500" />
                              ) : (
                                <AlertTriangle className="h-5 w-5 text-brand-light-blue" />
                              )}
                            </div>
                          </div>
                        </div>
                      </div>
                    </li>
                  ))}
                </ul>
              </div>
              <div className="mt-6">
                <a
                  href="#"
                  className="w-full flex justify-center items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
                >
                  View all
                </a>
              </div>
            </div>
          </div>

          {/* Notifications */}
          <div className="bg-white dark:bg-gray-800 shadow border border-gray-200 dark:border-gray-700 rounded-lg overflow-hidden">
            <div className="px-4 py-5 sm:px-6 border-b border-gray-200 flex justify-between items-center">
              <h3 className="text-lg font-semibold text-white leading-6 text-white">Notifications</h3>
              <button
                type="button"
                className="text-sm font-medium text-brand-light-blue hover:text-brand-light-blue"
              >
                Mark all as read
              </button>
            </div>
            <div className="px-4 py-5 sm:p-6">
              <div className="space-y-4 relative">
                {notifications.map((notification) => (
                  <div 
                    key={notification.id} 
                    className={`p-3 rounded-lg ${
                      notification.read ? 'bg-white' : 'bg-brand-light-blue/20'
                    } border border-gray-200`}
                  >
                    <div className="flex">
                      <div className="flex-shrink-0">
                        {notification.type === 'info' ? (
                          <MessageSquare className="h-5 w-5 text-brand-light-blue" />
                        ) : notification.type === 'warning' ? (
                          <AlertTriangle className="h-5 w-5 text-yellow-500" />
                        ) : (
                          <Bell className="h-5 w-5 text-green-500" />
                        )}
                      </div>
                      <div className="ml-3 flex-1">
                        <p className="text-sm font-medium text-white">
                          {notification.message}
                        </p>
                        <p className="mt-1 text-xs text-gray-500">
                          {formatDate(notification.time)}
                        </p>
                      </div>
                      {!notification.read && (
                        <div className="ml-4 flex-shrink-0">
                          <span className="inline-block h-2 w-2 rounded-full bg-brand-light-blue"></span>
                        </div>
                      )}
                    </div>
                  </div>
                ))}
              </div>
              <div className="mt-4">
                <a
                  href="#"
                  className="w-full text-center block text-sm font-medium text-brand-light-blue hover:text-brand-light-blue"
                >
                  View all notifications
                </a>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Check-in Modal */}
      {showCheckInModal && selectedMember && (
        <div className="fixed z-10 inset-0 overflow-y-auto">
          <div className="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
            <div className="fixed inset-0 transition-opacity" aria-hidden="true">
              <div className="absolute inset-0 bg-gray-500 opacity-75"></div>
            </div>
            <span className="hidden sm:inline-block sm:align-middle sm:h-screen" aria-hidden="true">&#8203;</span>
            <div className="inline-block align-bottom bg-white rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full">
              <div className="bg-white px-4 pt-5 pb-4 sm:p-6 sm:pb-4">
                <div className="sm:flex sm:items-start">
                  <div className="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-brand-light-blue/20 sm:mx-0 sm:h-10 sm:w-10">
                    <User className="h-6 w-6 text-brand-light-blue" />
                  </div>
                  <div className="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left">
                    <h3 className="text-lg leading-6 font-medium text-white">
                      Check In Member
                    </h3>
                    <div className="mt-2">
                      <p className="text-sm text-gray-500">
                        Are you sure you want to check in <span className="font-medium">{selectedMember.name}</span>?
                      </p>
                      <div className="mt-4 bg-brand-light-blue/20 p-4 rounded-md">
                        <div className="flex">
                          <div className="flex-shrink-0">
                            <div className="h-10 w-10 rounded-full bg-brand-light-blue/20 flex items-center justify-center">
                              <User className="h-6 w-6 text-brand-light-blue" />
                            </div>
                          </div>
                          <div className="ml-3">
                            <h4 className="text-sm font-medium text-brand-light-blue">{selectedMember.name}</h4>
                            <div className="mt-1 text-sm text-brand-light-blue">
                              <p>Membership: {selectedMember.membership}</p>
                              <p>Expires: {formatDate(selectedMember.membershipExpiry, false)}</p>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div className="bg-gray-50 px-4 py-3 sm:px-6 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-brand-light-blue text-base font-medium text-white hover:bg-brand-light-blue/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => handleCheckIn(selectedMember.id)}
                >
                  Check In
                </button>
                <button
                  type="button"
                  className="mt-3 w-full inline-flex justify-center rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-base font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue sm:mt-0 sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => setShowCheckInModal(false)}
                >
                  Cancel
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Check-out Modal */}
      {showCheckOutModal && selectedMember && (
        <div className="fixed z-10 inset-0 overflow-y-auto">
          <div className="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
            <div className="fixed inset-0 transition-opacity" aria-hidden="true">
              <div className="absolute inset-0 bg-gray-500 opacity-75"></div>
            </div>
            <span className="hidden sm:inline-block sm:align-middle sm:h-screen" aria-hidden="true">&#8203;</span>
            <div className="inline-block align-bottom bg-white rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full">
              <div className="bg-white px-4 pt-5 pb-4 sm:p-6 sm:pb-4">
                <div className="sm:flex sm:items-start">
                  <div className="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-green-100 sm:mx-0 sm:h-10 sm:w-10">
                    <Check className="h-6 w-6 text-green-600" />
                  </div>
                  <div className="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left">
                    <h3 className="text-lg leading-6 font-medium text-white">
                      Check Out Member
                    </h3>
                    <div className="mt-2">
                      <p className="text-sm text-gray-500">
                        Are you sure you want to check out <span className="font-medium">{selectedMember.name}</span>?
                      </p>
                      <div className="mt-4 bg-green-50 p-4 rounded-md">
                        <div className="flex">
                          <div className="flex-shrink-0">
                            <div className="h-10 w-10 rounded-full bg-green-100 flex items-center justify-center">
                              <User className="h-6 w-6 text-green-600" />
                            </div>
                          </div>
                          <div className="ml-3">
                            <h4 className="text-sm font-medium text-green-800">{selectedMember.name}</h4>
                            <div className="mt-1 text-sm text-green-700">
                              <p>Checked in: {selectedMember.checkInTime ? formatDate(selectedMember.checkInTime) : '--'}</p>
                              <p>Duration: {selectedMember.checkInTime 
                                ? `${Math.floor((new Date().getTime() - new Date(selectedMember.checkInTime).getTime()) / (1000 * 60))} minutes` 
                                : '--'}</p>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div className="bg-gray-50 px-4 py-3 sm:px-6 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-green-600 text-base font-medium text-white hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => handleCheckOut(selectedMember.id)}
                >
                  Check Out
                </button>
                <button
                  type="button"
                  className="mt-3 w-full inline-flex justify-center rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-base font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-brand-light-blue sm:mt-0 sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => setShowCheckOutModal(false)}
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
