"use client"

import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useEffect } from "react"
import { Shield, Home, ArrowLeft } from "lucide-react"
import Link from "next/link"

export default function UnauthorizedPage() {
  const router = useRouter()
  const { data: session } = useSession()

  useEffect(() => {
    // Redirect to appropriate dashboard after 5 seconds
    const timer = setTimeout(() => {
      if (session?.user?.role) {
        const roleDashboards: Record<string, string> = {
          admin: '/admin/dashboard',
          super_admin: '/admin/dashboard',
          operations: '/operations',
          accountant: '/accountant/dashboard',
          front_desk: '/front-desk/dashboard',
          back_office: '/back-office',
          floor_supervisor: '/floor-supervisor/dashboard',
          pt_manager: '/pt-manager/dashboard',
          trainer: '/trainer/dashboard',
          nutritionist: '/nutritionist/dashboard',
          cafe: '/cafe/dashboard',
          maintenance: '/maintenance/dashboard',
          housekeeping: '/housekeeping/dashboard',
          assistant_manager: '/assistant-manager/dashboard'
        }
        router.push(roleDashboards[session.user.role] || '/login')
      } else {
        router.push('/login')
      }
    }, 5000)

    return () => clearTimeout(timer)
  }, [session, router])

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-900 via-blue-900 to-purple-900 flex items-center justify-center p-4">
      <div className="bg-white/10 backdrop-blur-lg rounded-2xl shadow-2xl p-8 md:p-12 max-w-md w-full border border-white/20">
        <div className="text-center">
          <div className="flex justify-center mb-6">
            <div className="h-20 w-20 rounded-full bg-red-500/20 flex items-center justify-center">
              <Shield className="h-10 w-10 text-red-400" />
            </div>
          </div>
          
          <h1 className="text-4xl font-bold text-white mb-4">403</h1>
          <h2 className="text-2xl font-semibold text-white mb-4">Access Denied</h2>
          <p className="text-gray-300 mb-8">
            You don't have permission to access this page. You'll be redirected to your dashboard shortly.
          </p>

          <div className="space-y-4">
            <Link
              href={session?.user?.role ? 
                (session.user.role === 'admin' || session.user.role === 'super_admin' ? '/admin/dashboard' : 
                 `/${session.user.role.replace('_', '-')}/dashboard`) : '/login'}
              className="inline-flex items-center justify-center w-full px-6 py-3 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors space-x-2"
            >
              <Home className="h-5 w-5" />
              <span>Go to Dashboard</span>
            </Link>
            
            <button
              onClick={() => router.back()}
              className="inline-flex items-center justify-center w-full px-6 py-3 bg-white/10 hover:bg-white/20 text-white rounded-lg transition-colors space-x-2 border border-white/20"
            >
              <ArrowLeft className="h-5 w-5" />
              <span>Go Back</span>
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

