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
    // Don't auto-redirect trainers/PT managers (they use mobile app)
    if (session?.user?.role === 'trainer' || session?.user?.role === 'pt_manager') {
      return
    }
    
    // If user has no role or 'member' role (new users), redirect to profile page immediately
    const userRole = session?.user?.role?.toLowerCase() || ''
    if (!session?.user?.role || userRole === 'member') {
      router.push('/profile')
      return
    }
    
    // Redirect to appropriate dashboard immediately for other roles
    if (session?.user?.role) {
      const roleDashboards: Record<string, string> = {
        admin: '/admin/dashboard',
        super_admin: '/admin/superadmin-dashboard',
        superadmin: '/admin/superadmin-dashboard',
        accountant: '/accountant/dashboard',
        front_desk: '/front-desk/dashboard',
        back_office: '/back-office',
        nutritionist: '/nutritionist/dashboard',
        cafe: '/cafe',
        member: '/profile', // Members should go to profile
      }
      router.push(roleDashboards[session.user.role] || '/profile')
    } else {
      router.push('/profile')
    }
  }, [session, router])
  
  const isMobileOnlyRole = session?.user?.role === 'trainer' || session?.user?.role === 'pt_manager'

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 via-white to-gray-50 flex items-center justify-center p-4 relative overflow-hidden">
      {/* Background pattern */}
      <div className="fixed inset-0 opacity-[0.02]" style={{
        backgroundImage: `linear-gradient(rgba(135, 206, 235, 0.1) 1px, transparent 1px), linear-gradient(90deg, rgba(135, 206, 235, 0.1) 1px, transparent 1px)`,
        backgroundSize: '50px 50px'
      }}></div>
      
      <div className="glass-card-premium p-4 sm:p-6 md:p-8 lg:p-12 max-w-md w-full relative z-10">
        <div className="text-center">
          <div className="flex justify-center mb-6">
            <Logo size="lg" variant="default" />
          </div>
          
          <div className="flex justify-center mb-4 sm:mb-6">
            <div className="h-16 w-16 sm:h-20 sm:w-20 rounded-xl bg-gradient-to-br from-red-500/20 to-red-600/20 flex items-center justify-center border-2 border-red-500/30">
              <Shield className="h-8 w-8 sm:h-10 sm:w-10 text-red-500" />
            </div>
          </div>
          
          <h1 className="text-3xl sm:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4">403</h1>
          <h2 className="text-xl sm:text-2xl lg:text-3xl font-black text-gray-900 mb-3 sm:mb-4">
            {isMobileOnlyRole ? 'Mobile App Access Only' : 'Access Denied'}
          </h2>
          <p className="text-sm sm:text-base text-gray-600 font-semibold mb-6 sm:mb-8">
            {isMobileOnlyRole 
              ? `As a ${session?.user?.role === 'trainer' ? 'Trainer' : 'PT Manager'}, please use the mobile app to access your dashboard and features. The web dashboard is not available for your role.`
              : !session?.user?.role
              ? "Your account doesn't have a role assigned yet. Please contact an administrator to assign you a role. You'll be redirected to your profile page."
              : "You don't have permission to access this page. You'll be redirected to your dashboard shortly."}
          </p>

          <div className="space-y-4">
            {!isMobileOnlyRole && (
              <Link
                href={session?.user?.role ? 
                  (session.user.role === 'admin' ? '/admin/dashboard' : 
                   session.user.role === 'super_admin' || session.user.role === 'superadmin' ? '/admin/superadmin-dashboard' :
                   `/${session.user.role.replace('_', '-')}/dashboard`) : '/login'}
                className="btn-glass-primary w-full font-bold inline-flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3"
              >
                <Home className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
                <span>Go to Dashboard</span>
              </Link>
            )}
            
            <button
              onClick={() => router.back()}
              className="btn-glass-premium w-full text-gray-700 font-bold inline-flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3"
            >
              <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 mr-2" />
              <span>Go Back</span>
            </button>
            
            <Link
              href="/login"
              className="btn-glass-secondary w-full text-gray-700 font-bold inline-flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3"
            >
              <span>Back to Login</span>
            </Link>
          </div>
        </div>
      </div>
    </div>
  )
}

