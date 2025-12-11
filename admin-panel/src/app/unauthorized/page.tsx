"use client"

import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useEffect } from "react"
import { Shield, Home, ArrowLeft } from "lucide-react"
import Link from "next/link"
import { Logo } from "@/components/logo"

export default function UnauthorizedPage() {
  const router = useRouter()
  const { data: session } = useSession()

  useEffect(() => {
    // Redirect to appropriate dashboard after 5 seconds
    const timer = setTimeout(() => {
      if (session?.user?.role) {
        const roleDashboards: Record<string, string> = {
          admin: '/admin/dashboard',
          super_admin: '/admin/superadmin-dashboard',
          superadmin: '/admin/superadmin-dashboard',
          operations: '/operations',
          accountant: '/accountant/dashboard',
          front_desk: '/front-desk/dashboard',
          back_office: '/back-office',
          floor_supervisor: '/operations', // Merged into operations
          pt_manager: '/pt-manager/dashboard',
          trainer: '/trainer/dashboard',
          nutritionist: '/nutritionist/dashboard',
          cafe: '/cafe/dashboard',
          maintenance: '/maintenance/dashboard',
          housekeeping: '/housekeeping/dashboard',
          assistant_manager: '/assistant-manager/dashboard',
          hrm: '/hrm/dashboard'
        }
        router.push(roleDashboards[session.user.role] || '/login')
      } else {
        router.push('/login')
      }
    }, 5000)

    return () => clearTimeout(timer)
  }, [session, router])

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 via-white to-gray-50 flex items-center justify-center p-4 relative overflow-hidden">
      {/* Background pattern */}
      <div className="fixed inset-0 opacity-[0.02]" style={{
        backgroundImage: `linear-gradient(rgba(135, 206, 235, 0.1) 1px, transparent 1px), linear-gradient(90deg, rgba(135, 206, 235, 0.1) 1px, transparent 1px)`,
        backgroundSize: '50px 50px'
      }}></div>
      
      <div className="glass-card-premium p-8 md:p-12 max-w-md w-full relative z-10">
        <div className="text-center">
          <div className="flex justify-center mb-6">
            <Logo size="lg" variant="default" />
          </div>
          
          <div className="flex justify-center mb-6">
            <div className="h-20 w-20 rounded-xl bg-gradient-to-br from-red-500/20 to-red-600/20 flex items-center justify-center border-2 border-red-500/30">
              <Shield className="h-10 w-10 text-red-500" />
            </div>
          </div>
          
          <h1 className="text-4xl font-black text-gray-900 mb-4">403</h1>
          <h2 className="text-2xl font-black text-gray-900 mb-4">Access Denied</h2>
          <p className="text-base text-gray-600 font-semibold mb-8">
            You don't have permission to access this page. You'll be redirected to your dashboard shortly.
          </p>

          <div className="space-y-4">
            <Link
              href={session?.user?.role ? 
                (session.user.role === 'admin' ? '/admin/dashboard' : 
                 session.user.role === 'super_admin' || session.user.role === 'superadmin' ? '/admin/superadmin-dashboard' :
                 `/${session.user.role.replace('_', '-')}/dashboard`) : '/login'}
              className="btn-glass-primary w-full font-bold inline-flex items-center justify-center"
            >
              <Home className="h-5 w-5 mr-2" />
              <span>Go to Dashboard</span>
            </Link>
            
            <button
              onClick={() => router.back()}
              className="btn-glass-premium w-full text-gray-700 font-bold inline-flex items-center justify-center"
            >
              <ArrowLeft className="h-5 w-5 mr-2" />
              <span>Go Back</span>
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

