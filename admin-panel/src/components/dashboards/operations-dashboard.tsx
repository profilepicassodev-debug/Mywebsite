"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { classesApi } from "@/lib/services/api.service"
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Users, Calendar, Clock, AlertCircle, BarChart2, Settings, CheckCircle, ArrowRight } from 'lucide-react'
import Link from 'next/link'
import { format } from 'date-fns'

export function OperationsDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [classes, setClasses] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading" || hasCheckedRef.current) return
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'operations']
    if (status === "unauthenticated" || !session || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    hasCheckedRef.current = true
    
    setTimeout(() => {
      if (!hasFetchedRef.current) {
        hasFetchedRef.current = true
        fetchClasses()
      }
    }, 100)
  }, [session, status, router])

  const fetchClasses = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const today = new Date().toISOString().split('T')[0]
      const classesResponse = await classesApi.getAll({ date: today, ...locationParams }).catch(() => ({ data: [] }))
      
      let classesData = Array.isArray(classesResponse?.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        classesData = classesData.filter((c: any) => c.location_id === userLocationId)
      }
      
      setClasses(classesData.slice(0, 5).map((c: any) => ({
        id: c.id,
        name: c.class_name || c.title || c.name || 'Untitled Class',
        time: c.start_time || c.time || '09:00',
        instructor: c.instructor_name || c.trainer_name || 'TBA',
        capacity: `${c.current_enrollment || 0}/${c.max_capacity || c.capacity || 20}`,
        type: c.class_type || c.type || 'other',
        status: c.status || 'scheduled',
      })))
    } catch (error: any) {
      if (error?.response?.status !== 401) {
        console.error('Error fetching classes:', error)
      }
      setClasses([])
    } finally {
      setLoading(false)
    }
  }

  const maintenanceIssues = [
    { id: 1, title: 'Treadmill #3 not working', reported: '2h ago', priority: 'high' },
    { id: 2, title: 'AC in studio B needs service', reported: '1d ago', priority: 'medium' },
    { id: 3, title: 'Water cooler refill needed', reported: '3h ago', priority: 'low' },
  ]

  const quickActions = [
    { title: 'Class Schedule', icon: Calendar, href: '/admin/classes' },
    { title: 'Equipment', icon: Settings, href: '/operations/equipment' },
    { title: 'Staff Roster', icon: Users, href: '/operations/staff' },
    { title: 'Reports', icon: BarChart2, href: '/operations/reports' },
  ]

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="space-y-6 animate-fade-in-up">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Operations Dashboard</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Manage gym operations and staff
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        {quickActions.map((action, i) => (
          <Link key={i} href={action.href}>
            <Card className="h-full hover:bg-accent/50 transition-colors cursor-pointer glass-card-premium">
              <CardHeader className="flex flex-col items-center justify-center space-y-2 h-full">
                <action.icon className="h-8 w-8 text-brand-light-blue" />
                <CardTitle className="text-lg text-center text-gray-900 font-bold">{action.title}</CardTitle>
              </CardHeader>
            </Card>
          </Link>
        ))}
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card className="glass-card-premium">
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle className="text-xl font-black text-gray-900">Upcoming Classes</CardTitle>
              <Link href="/admin/classes">
                <Button variant="ghost" size="sm" className="text-brand-light-blue hover:text-brand-light-blue">
                  View All <ArrowRight className="ml-1 h-4 w-4" />
                </Button>
              </Link>
            </div>
          </CardHeader>
          <CardContent>
            {loading ? (
              <div className="flex justify-center items-center py-8">
                <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue"></div>
              </div>
            ) : classes.length === 0 ? (
              <div className="text-center py-8">
                <p className="text-gray-600 font-semibold">No classes scheduled for today</p>
                <Link href="/admin/classes">
                  <Button variant="outline" className="mt-4" size="sm">
                    Schedule a Class
                  </Button>
                </Link>
              </div>
            ) : (
              <div className="space-y-4">
                {classes.map((cls) => (
                  <div key={cls.id} className="flex items-start space-x-4 p-3 rounded-lg hover:bg-white/20 transition-colors cursor-pointer" onClick={() => router.push(`/admin/classes`)}>
                    <div className="flex-1">
                      <p className="font-bold text-gray-900">{cls.name}</p>
                      <div className="flex items-center text-sm text-gray-600 mt-1">
                        <Clock className="mr-1 h-3 w-3" />
                        {cls.time} • {cls.instructor}
                      </div>
                    </div>
                    <div className="text-sm font-semibold text-gray-700">
                      {cls.capacity}
                    </div>
                  </div>
                ))}
                <div className="pt-2">
                  <Button variant="outline" className="w-full" asChild>
                    <Link href="/admin/classes">
                      View Full Schedule
                    </Link>
                  </Button>
                </div>
              </div>
            )}
          </CardContent>
        </Card>

        <Card className="glass-card-premium">
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle className="text-xl font-black text-gray-900">Maintenance Issues</CardTitle>
              <AlertCircle className="h-5 w-5 text-yellow-500" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {maintenanceIssues.map((issue) => (
                <div key={issue.id} className="flex items-start space-x-3">
                  <div className={`h-3 w-3 mt-1.5 rounded-full flex-shrink-0 ${
                    issue.priority === 'high' ? 'bg-red-500' : 
                    issue.priority === 'medium' ? 'bg-yellow-500' : 'bg-blue-500'
                  }`} />
                  <div className="flex-1">
                    <p className="font-bold text-gray-900">{issue.title}</p>
                    <p className="text-sm text-gray-600">Reported {issue.reported}</p>
                  </div>
                  <button className="text-green-600 hover:text-green-700">
                    <CheckCircle className="h-5 w-5" />
                  </button>
                </div>
              ))}
              <div className="pt-2">
                <Button variant="outline" className="w-full" asChild>
                  <Link href="/operations/maintenance">
                    View All Issues
                  </Link>
                </Button>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      <Card className="glass-card-premium">
        <CardHeader>
          <CardTitle className="text-xl font-black text-gray-900">Quick Stats</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-4">
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-brand-light-blue/20 flex items-center justify-center">
                <Users className="h-6 w-6 text-brand-light-blue" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Active Members</p>
                <p className="text-xl font-black text-gray-900">1,245</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-green-100 flex items-center justify-center">
                <CheckCircle className="h-6 w-6 text-green-600" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Classes Today</p>
                <p className="text-xl font-black text-gray-900">{classes.length}</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-yellow-100 flex items-center justify-center">
                <AlertCircle className="h-6 w-6 text-yellow-600" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Open Issues</p>
                <p className="text-xl font-black text-gray-900">8</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-blue-100 flex items-center justify-center">
                <Clock className="h-6 w-6 text-blue-600" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Avg. Check-ins</p>
                <p className="text-xl font-black text-gray-900">342/day</p>
              </div>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
