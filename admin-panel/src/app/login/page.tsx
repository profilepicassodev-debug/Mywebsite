"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { signIn, useSession } from "next-auth/react"
import { toast } from "sonner"
import { Lock, Mail, Eye, EyeOff, LogIn } from "lucide-react"
import { GlassCard } from "@/components/ui/GlassCard"
import { GlassInput } from "@/components/ui/GlassInput"
import { GlassButton } from "@/components/ui/GlassButton"
import { Logo } from "@/components/logo"

const loginSchema = z.object({
  email: z.string().email("Invalid email address"),
  password: z.string().min(6, "Password must be at least 6 characters"),
})

type LoginFormData = z.infer<typeof loginSchema>

// Helper function to redirect user based on email
function redirectUser(email: string, router: any) {
  const emailLower = email.toLowerCase()
  let redirectPath = "/admin/dashboard"
  
  if (emailLower.includes('superadmin')) {
    redirectPath = "/admin/superadmin-dashboard"
  } else if (emailLower.includes('accountant')) {
    redirectPath = "/accountant/dashboard"
  } else if (emailLower.includes('frontdesk') || emailLower.includes('front_desk')) {
    redirectPath = "/front-desk/dashboard"
  } else if (emailLower.includes('backoffice') || emailLower.includes('back_office')) {
    redirectPath = "/back-office/thumb-attendance"
  } else if (emailLower.includes('operations')) {
    redirectPath = "/operations"
  } else if (emailLower.includes('trainer')) {
    redirectPath = "/trainer/dashboard"
  } else if (emailLower.includes('nutritionist')) {
    redirectPath = "/nutritionist/dashboard"
  } else if (emailLower.includes('ptmanager') || emailLower.includes('pt_manager')) {
    redirectPath = "/pt-manager/dashboard"
  } else if (emailLower.includes('floorsupervisor') || emailLower.includes('floor_supervisor')) {
    redirectPath = "/operations" // Merged into operations
  } else if (emailLower.includes('cafe')) {
    redirectPath = "/cafe/dashboard"
  } else if (emailLower.includes('maintenance')) {
    redirectPath = "/maintenance/dashboard"
  } else if (emailLower.includes('hrm')) {
    redirectPath = "/hrm/dashboard"
  }
  
  // Use router.push to preserve session (Next.js handles session persistence)
  // This matches the working production behavior
  router.push(redirectPath)
}

export default function LoginPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [isLoading, setIsLoading] = useState(false)
  const [showPassword, setShowPassword] = useState(false)
  
  // Only redirect if already logged in when component mounts (not on every session update)
  useEffect(() => {
    // Only check once when component mounts and session is already authenticated
    if (status === "authenticated" && session?.user?.role && typeof window !== 'undefined') {
      const role = session.user.role
      let redirectPath = "/admin/dashboard"
      
      switch (role) {
        case 'superadmin':
        case 'super_admin':
          redirectPath = "/admin/superadmin-dashboard"
          break
        case 'admin':
          redirectPath = "/admin/dashboard"
          break
        case 'accountant':
          redirectPath = "/accountant/dashboard"
          break
        case 'front_desk':
          redirectPath = "/front-desk/dashboard"
          break
        case 'back_office':
          redirectPath = "/back-office/thumb-attendance"
          break
        case 'operations':
          redirectPath = "/operations"
          break
        case 'trainer':
          redirectPath = "/trainer/dashboard"
          break
        case 'nutritionist':
          redirectPath = "/nutritionist/dashboard"
          break
        case 'pt_manager':
          redirectPath = "/pt-manager/dashboard"
          break
        case 'floor_supervisor':
          redirectPath = "/operations" // Merged into operations
          break
        case 'cafe':
          redirectPath = "/cafe/dashboard"
          break
        case 'maintenance':
          redirectPath = "/maintenance/dashboard"
          break
        case 'hrm':
          redirectPath = "/hrm/dashboard"
          break
      }
      
      // Only redirect if not already on the target path
      if (window.location.pathname !== redirectPath) {
        window.location.replace(redirectPath)
    }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []) // Only run once on mount - don't depend on session/status

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<LoginFormData>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      email: "",
      password: ""
    }
  })

  const onSubmit = async (data: LoginFormData) => {
    setIsLoading(true)
    console.log('🔐 Login attempt:', { email: data.email, passwordLength: data.password.length })
    
    try {
      const result = await signIn('credentials', {
        email: data.email,
        password: data.password,
        redirect: false,
      })

      console.log('🔐 Login result:', result)

      if (result?.error) {
        console.error('❌ Login error:', result.error)
        toast.error(result.error)
        return
      }

      if (result?.ok) {
        console.log('✅ Login successful!')
        toast.success("Login successful!")
        
        // Wait for session to be fully created and saved
        // NextAuth needs time to persist the JWT token in cookies
        setTimeout(() => {
          // Redirect based on email - using router.push (matches production)
          redirectUser(data.email, router)
        }, 1000) // Small delay to ensure session cookie is set
      }
    } catch (error: any) {
      console.error("❌ Login exception:", error)
      toast.error(error.message || "Login failed")
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center relative overflow-hidden p-4 gradient-mesh">
      {/* Animated Background Elements */}
      <div className="absolute inset-0 grid-pattern opacity-30"></div>
      
      {/* Floating gradient orbs */}
      <div className="absolute top-20 left-10 w-72 h-72 bg-[#87CEEB]/10 rounded-full blur-3xl animate-pulse"></div>
      <div className="absolute bottom-20 right-10 w-96 h-96 bg-[#FFD700]/10 rounded-full blur-3xl animate-pulse delay-1000"></div>
      
      <div className="relative max-w-md w-full z-10 animate-fade-in-up">
        {/* Main Login Card */}
        <GlassCard variant="strong" className="rounded-3xl overflow-hidden shadow-2xl">
          {/* Header Section with Gradient */}
          <div className="px-8 py-10 text-center relative overflow-hidden">
            {/* Gradient Background */}
            <div className="absolute inset-0 bg-gradient-to-br from-[#87CEEB] via-[#5FB8E8] to-[#87CEEB] opacity-90"></div>
            <div className="relative z-10">
              {/* Logo */}
              <div className="flex justify-center mb-6 animate-scale-in">
                <Logo 
                  size="lg" 
                  showTagline={true} 
                  variant="dark"
                  className="justify-center"
                />
              </div>
              
              {/* Title */}
              <h2 className="text-2xl font-bold text-white mb-2 animate-slide-in-right">
                Welcome Back
              </h2>
              <p className="text-sm text-white/90 animate-fade-in-up">
                Sign in to access your dashboard
              </p>
            </div>
          </div>

          {/* Form Section */}
          <div className="px-8 py-8 bg-white/50 backdrop-blur-sm">
            <form onSubmit={handleSubmit(onSubmit)} className="space-y-5">
              {/* Email Field */}
              <GlassInput
                label="Email Address"
                type="email"
                id="email"
                {...register("email")}
                icon={<Mail className="h-5 w-5" />}
                error={errors.email?.message}
                placeholder="admin@thexlgym.com"
                autoComplete="email"
              />

              {/* Password Field */}
              <GlassInput
                label="Password"
                type={showPassword ? "text" : "password"}
                id="password"
                {...register("password")}
                icon={<Lock className="h-5 w-5" />}
                error={errors.password?.message}
                placeholder="••••••••"
                autoComplete="current-password"
                suffix={
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="flex items-center justify-center w-8 h-8 hover:bg-white/20 rounded-lg transition-colors"
                  >
                    {showPassword ? (
                      <EyeOff className="h-5 w-5 text-[#87CEEB] hover:text-[#5FB8E8] transition-colors" />
                    ) : (
                      <Eye className="h-5 w-5 text-[#87CEEB] hover:text-[#5FB8E8] transition-colors" />
                    )}
                  </button>
                }
              />

              {/* Submit Button */}
              <GlassButton
                type="submit"
                variant="primary"
                size="lg"
                fullWidth
                loading={isLoading}
                icon={!isLoading ? <LogIn className="h-5 w-5" /> : undefined}
                iconPosition="left"
                className="mt-6"
              >
                {isLoading ? "Signing in..." : "Sign In"}
              </GlassButton>
            </form>

            {/* Footer */}
            <div className="mt-6">
              <GlassCard variant="subtle" className="p-4 mb-4 border border-[#87CEEB]/20">
                <p className="text-xs font-bold text-gray-900 dark:text-white mb-3">Test Credentials</p>
                <p className="text-xs text-gray-700 dark:text-gray-300 mb-2 font-medium">
                  Password: <span className="font-mono font-bold text-[#87CEEB]">TheXL@Gym2024!Secure</span>
                </p>
                <div className="mt-3 grid grid-cols-2 gap-x-4 gap-y-1.5 text-xs text-gray-700 dark:text-gray-300">
                  <p><span className="font-semibold">Admin:</span> admin@thexlgym.com</p>
                  <p><span className="font-semibold">Accountant:</span> accountant@thexlgym.com</p>
                  <p><span className="font-semibold">Front Desk:</span> frontdesk@thexlgym.com</p>
                  <p><span className="font-semibold">Back Office:</span> backoffice@thexlgym.com</p>
                  <p><span className="font-semibold">Operations:</span> operations@thexlgym.com</p>
                  <p><span className="font-semibold">Trainer:</span> trainer@thexlgym.com</p>
                  <p><span className="font-semibold">Nutritionist:</span> nutritionist@thexlgym.com</p>
                  <p><span className="font-semibold">PT Manager:</span> ptmanager@thexlgym.com</p>
                  {/* Floor Supervisor merged into Operations Manager */}
                  <p><span className="font-semibold">Cafe:</span> cafe@thexlgym.com</p>
                  <p><span className="font-semibold">Maintenance:</span> maintenance@thexlgym.com</p>
                  <p><span className="font-semibold">HRM:</span> hrm@thexlgym.com</p>
                </div>
              </GlassCard>
              <p className="text-xs text-gray-500 dark:text-gray-400 text-center font-medium">
                Contact administrator if you need access
              </p>
            </div>
          </div>
        </GlassCard>

        {/* Info Card */}
        <GlassCard variant="subtle" className="mt-6 p-4 text-center border border-[#87CEEB]/20 shadow-sm animate-fade-in-up">
          <p className="text-gray-700 dark:text-gray-300 font-semibold text-sm flex items-center justify-center">
            <Lock className="h-4 w-4 mr-2 text-[#87CEEB]" />
            Secure JWT-based authentication
          </p>
        </GlassCard>

        {/* Version Info */}
        <div className="mt-4 text-center">
          <p className="text-xs text-gray-500 font-medium">
            v1.0.0
          </p>
        </div>
      </div>
    </div>
  )
}
