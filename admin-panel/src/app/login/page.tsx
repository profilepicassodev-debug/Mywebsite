"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useForm, Controller } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { signIn, useSession } from "next-auth/react"
import { toast } from "sonner"
import { Lock, Mail, Eye, EyeOff, LogIn, User, ChevronDown, Sparkles as SparklesIcon } from "lucide-react"
import { GlassCard } from "@/components/ui/GlassCard"
import { GlassInput } from "@/components/ui/GlassInput"
import { GlassButton } from "@/components/ui/GlassButton"
import { Logo } from "@/components/logo"

const loginSchema = z.object({
  email: z.string().email("Invalid email address"),
  password: z.string().min(6, "Password must be at least 6 characters"),
})

type LoginFormData = z.infer<typeof loginSchema>

// All available test users with their credentials
const TEST_USERS = [
  { email: "superadmin@thexlgym.com", name: "Super Admin", role: "superadmin", location: "All Locations" },
  { email: "admin.sangli@thexlgym.com", name: "Sangli Admin", role: "admin", location: "Sangli" },
  { email: "admin.kolhapur@thexlgym.com", name: "Kolhapur Admin", role: "admin", location: "Kolhapur" },
  { email: "frontdesk@thexlgym.com", name: "Front Desk", role: "front_desk", location: "Sangli" },
  { email: "frontdesk.sangli@thexlgym.com", name: "Sangli Front Desk", role: "front_desk", location: "Sangli" },
  { email: "frontdesk.kolhapur@thexlgym.com", name: "Kolhapur Front Desk", role: "front_desk", location: "Kolhapur" },
  { email: "frontdesk1.sangli@thexlgym.com", name: "Rahul Desai (FD)", role: "front_desk", location: "Sangli" },
  { email: "frontdesk2.sangli@thexlgym.com", name: "Sneha Patil (FD)", role: "front_desk", location: "Sangli" },
  { email: "frontdesk1.kolhapur@thexlgym.com", name: "Vikram Jadhav (FD)", role: "front_desk", location: "Kolhapur" },
  { email: "frontdesk2.kolhapur@thexlgym.com", name: "Anjali Kulkarni (FD)", role: "front_desk", location: "Kolhapur" },
  { email: "accountant@thexlgym.com", name: "Accountant", role: "accountant", location: "All Locations" },
  { email: "backoffice.sangli@thexlgym.com", name: "Sangli Back Office", role: "back_office", location: "Sangli" },
  { email: "backoffice.kolhapur@thexlgym.com", name: "Kolhapur Back Office", role: "back_office", location: "Kolhapur" },
  { email: "operations.sangli@thexlgym.com", name: "Sangli Operations Manager", role: "operations", location: "Sangli" },
  { email: "operations.kolhapur@thexlgym.com", name: "Kolhapur Operations Manager", role: "operations", location: "Kolhapur" },
  { email: "trainer.sangli@thexlgym.com", name: "Sangli Trainer", role: "trainer", location: "Sangli" },
  { email: "trainer.kolhapur@thexlgym.com", name: "Kolhapur Trainer", role: "trainer", location: "Kolhapur" },
  { email: "nutritionist.sangli@thexlgym.com", name: "Sangli Nutritionist", role: "nutritionist", location: "Sangli" },
  { email: "nutritionist.kolhapur@thexlgym.com", name: "Kolhapur Nutritionist", role: "nutritionist", location: "Kolhapur" },
  { email: "ptmanager.sangli@thexlgym.com", name: "Sangli PT Manager", role: "pt_manager", location: "Sangli" },
  { email: "ptmanager.kolhapur@thexlgym.com", name: "Kolhapur PT Manager", role: "pt_manager", location: "Kolhapur" },
  { email: "cafe.sangli@thexlgym.com", name: "Sangli Cafe Manager", role: "cafe", location: "Sangli" },
  { email: "cafe.kolhapur@thexlgym.com", name: "Kolhapur Cafe Manager", role: "cafe", location: "Kolhapur" },
  { email: "maintenance.sangli@thexlgym.com", name: "Sangli Maintenance", role: "maintenance", location: "Sangli" },
  { email: "maintenance.kolhapur@thexlgym.com", name: "Kolhapur Maintenance", role: "maintenance", location: "Kolhapur" },
  { email: "hrm@thexlgym.com", name: "HR Manager", role: "hrm", location: "All Locations" },
  { email: "studio@thexlgym.com", name: "Studio Manager", role: "studio_manager", location: "Sangli" },
]

const DEFAULT_PASSWORD = "TheXL@Gym2024!Secure"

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
    redirectPath = "/operations"
  } else if (emailLower.includes('cafe')) {
    redirectPath = "/cafe/dashboard"
  } else if (emailLower.includes('maintenance')) {
    redirectPath = "/maintenance/dashboard"
  } else if (emailLower.includes('hrm')) {
    redirectPath = "/hrm/dashboard"
  }
  
  router.push(redirectPath)
}

export default function LoginPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [isLoading, setIsLoading] = useState(false)
  const [showPassword, setShowPassword] = useState(false)
  const [selectedUser, setSelectedUser] = useState<string>("")
  const [showUserDropdown, setShowUserDropdown] = useState(false)
  const [isAnimating, setIsAnimating] = useState(true)
  const [particles, setParticles] = useState<Array<{ left: string; top: string; delay: string; duration: string }>>([])
  
  // Generate particles only on client to avoid hydration mismatch
  useEffect(() => {
    if (typeof window !== 'undefined') {
      const generatedParticles = [...Array(20)].map(() => ({
        left: `${Math.random() * 100}%`,
        top: `${Math.random() * 100}%`,
        delay: `${Math.random() * 3}s`,
        duration: `${3 + Math.random() * 2}s`,
      }))
      setParticles(generatedParticles)
      setIsAnimating(false)
    }
  }, [])

  // Only redirect if already logged in when component mounts
  useEffect(() => {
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
          redirectPath = "/operations"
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
      
      if (window.location.pathname !== redirectPath) {
        window.location.replace(redirectPath)
      }
    }
  }, [])

  const {
    register,
    handleSubmit,
    formState: { errors },
    setValue,
    watch,
  } = useForm<LoginFormData>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      email: "",
      password: ""
    }
  })

  const emailValue = watch("email")

  // Handle user selection from dropdown
  const handleUserSelect = (userEmail: string) => {
    const user = TEST_USERS.find(u => u.email === userEmail)
    if (user) {
      setSelectedUser(userEmail)
      setValue("email", user.email)
      setValue("password", DEFAULT_PASSWORD)
      setShowUserDropdown(false)
      toast.success(`Selected: ${user.name}`)
    }
  }

  const onSubmit = async (data: LoginFormData) => {
    setIsLoading(true)
    
    try {
      const result = await signIn('credentials', {
        email: data.email,
        password: data.password,
        redirect: false,
      })

      if (result?.error) {
        toast.error(result.error)
        return
      }

      if (result?.ok) {
        toast.success("Login successful!")
        setTimeout(() => {
          redirectUser(data.email, router)
        }, 1000)
      }
    } catch (error: any) {
      toast.error(error.message || "Login failed")
    } finally {
      setIsLoading(false)
    }
  }

  // Close dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      const target = event.target as HTMLElement
      if (!target.closest('.user-dropdown-container')) {
        setShowUserDropdown(false)
      }
    }
    document.addEventListener('mousedown', handleClickOutside)
    return () => document.removeEventListener('mousedown', handleClickOutside)
  }, [])

  return (
    <div className="min-h-screen flex items-center justify-center relative overflow-hidden p-4 gradient-mesh">
      {/* Animated Background Elements */}
      <div className="absolute inset-0 grid-pattern opacity-30"></div>
      
      {/* Enhanced Floating gradient orbs with animations */}
      <div className="absolute top-20 left-10 w-72 h-72 bg-[#87CEEB]/20 rounded-full blur-3xl animate-pulse"></div>
      <div className="absolute bottom-20 right-10 w-96 h-96 bg-[#FFD700]/20 rounded-full blur-3xl animate-pulse" style={{ animationDelay: '1s' }}></div>
      <div className="absolute top-1/2 left-1/2 w-64 h-64 bg-[#87CEEB]/10 rounded-full blur-3xl animate-pulse" style={{ animationDelay: '2s', transform: 'translate(-50%, -50%)' }}></div>
      
      {/* Floating particles animation - only render on client */}
      {particles.length > 0 && (
        <div className="absolute inset-0 overflow-hidden pointer-events-none">
          {particles.map((particle, i) => (
            <div
              key={i}
              className="absolute w-2 h-2 bg-[#87CEEB]/30 rounded-full animate-float"
              style={{
                left: particle.left,
                top: particle.top,
                animationDelay: particle.delay,
                animationDuration: particle.duration,
              }}
            />
          ))}
        </div>
      )}
      
      <div className={`relative max-w-md w-full z-10 transition-all duration-1000 ${isAnimating ? 'opacity-0 translate-y-10' : 'opacity-100 translate-y-0'}`}>
        {/* Main Login Card */}
        <GlassCard variant="strong" className="rounded-3xl overflow-hidden shadow-2xl border-2 border-white/60">
          {/* Header Section with Gradient */}
          <div className="px-8 py-10 text-center relative overflow-hidden">
            {/* Animated Gradient Background */}
            <div className="absolute inset-0 bg-gradient-to-br from-[#87CEEB] via-[#5FB8E8] to-[#87CEEB] opacity-90 animate-gradient-shift"></div>
            
            {/* Sparkle effects */}
            <div className="absolute inset-0 overflow-hidden">
              {[...Array(5)].map((_, i) => (
                <SparklesIcon
                  key={i}
                  className="absolute text-white/30 animate-sparkle"
                  style={{
                    left: `${20 + i * 20}%`,
                    top: `${10 + i * 15}%`,
                    animationDelay: `${i * 0.5}s`,
                  }}
                  size={16}
                />
              ))}
            </div>
            
            <div className="relative z-10">
              {/* Logo with animation */}
              <div className="flex justify-center mb-6 animate-scale-in">
                <Logo 
                  size="lg" 
                  showTagline={true} 
                  variant="dark"
                  className="justify-center"
                />
              </div>
              
              {/* Title with slide animation */}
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
              {/* Quick User Select Dropdown */}
              <div className="user-dropdown-container relative">
                <label className="block text-sm font-bold text-gray-900 mb-2">
                  Quick Select User
                </label>
                <div className="relative">
                  <button
                    type="button"
                    onClick={() => setShowUserDropdown(!showUserDropdown)}
                    className="w-full glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 px-4 py-3 text-left flex items-center justify-between hover:border-[#87CEEB]/40 transition-all duration-300 bg-white/30 backdrop-blur-sm"
                  >
                    <div className="flex items-center gap-3">
                      <User className="h-5 w-5 text-[#87CEEB]" />
                      <span className="text-gray-900 font-medium">
                        {selectedUser 
                          ? TEST_USERS.find(u => u.email === selectedUser)?.name || "Select a user"
                          : "Select a user to auto-fill credentials"
                        }
                      </span>
                    </div>
                    <ChevronDown className={`h-5 w-5 text-[#87CEEB] transition-transform duration-300 ${showUserDropdown ? 'rotate-180' : ''}`} />
                  </button>
                  
                  {/* Dropdown Menu */}
                  {showUserDropdown && (
                    <div className="absolute z-50 w-full mt-2 glass-card-premium rounded-xl border-2 border-white/60 shadow-2xl max-h-80 overflow-y-auto animate-fade-in-up">
                      <div className="p-2">
                        {TEST_USERS.map((user) => (
                          <button
                            key={user.email}
                            type="button"
                            onClick={() => handleUserSelect(user.email)}
                            className="w-full text-left px-4 py-3 rounded-lg hover:bg-[#87CEEB]/20 transition-all duration-200 group"
                          >
                            <div className="flex items-center justify-between">
                              <div>
                                <p className="font-bold text-gray-900 group-hover:text-[#87CEEB] transition-colors">
                                  {user.name}
                                </p>
                                <p className="text-xs text-gray-600 mt-1">{user.email}</p>
                                <div className="flex items-center gap-2 mt-1">
                                  <span className="text-xs px-2 py-0.5 rounded-full bg-[#87CEEB]/20 text-[#87CEEB] font-semibold">
                                    {user.role}
                                  </span>
                                  <span className="text-xs text-gray-500">{user.location}</span>
                                </div>
                              </div>
                            </div>
                          </button>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              </div>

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
                className="transition-all duration-300"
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
                className="transition-all duration-300"
                suffix={
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="flex items-center justify-center w-8 h-8 hover:bg-white/20 rounded-lg transition-all duration-200 hover:scale-110"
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
                className="mt-6 hover:scale-105 transition-transform duration-300"
              >
                {isLoading ? "Signing in..." : "Sign In"}
              </GlassButton>
            </form>

            {/* Footer */}
            <div className="mt-6">
              <GlassCard variant="subtle" className="p-4 mb-4 border border-[#87CEEB]/20 animate-fade-in-up">
                <p className="text-xs font-bold text-gray-900 dark:text-white mb-2 flex items-center gap-2">
                  <Lock className="h-4 w-4 text-[#87CEEB]" />
                  Default Password
                </p>
                <p className="text-xs text-gray-700 dark:text-gray-300 font-mono font-bold text-[#87CEEB] bg-white/30 px-3 py-2 rounded-lg">
                  {DEFAULT_PASSWORD}
                </p>
                <p className="text-xs text-gray-500 dark:text-gray-400 mt-3 text-center font-medium">
                  Select a user from the dropdown above to auto-fill credentials
                </p>
              </GlassCard>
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
        <div className="mt-4 text-center animate-fade-in-up">
          <p className="text-xs text-gray-500 font-medium">
            v1.0.0
          </p>
        </div>
      </div>

    </div>
  )
}
