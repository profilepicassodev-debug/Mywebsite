"use client"

import { useState, useEffect, useRef } from "react"
import { useRouter } from "next/navigation"
import { useForm, Controller } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { signIn, useSession } from "next-auth/react"
import { toast } from "sonner"
import Image from "next/image"
import { motion } from "framer-motion"
import { Lock, Mail, Eye, EyeOff, LogIn, User, ChevronDown, Dumbbell, Heart, Trophy, Sparkles } from "lucide-react"
import { GlassCard } from "@/components/ui/GlassCard"
import { GlassInput } from "@/components/ui/GlassInput"
import { GlassButton } from "@/components/ui/GlassButton"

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
  { email: "frontdesk2.kolhapur@thexlgym.com", name: "Anjali Kulkarni (FD)", role: "front_desk", location: "Kolhapur" },
  { email: "accountant@thexlgym.com", name: "Accountant", role: "accountant", location: "All Locations" },
  { email: "backoffice.sangli@thexlgym.com", name: "Sangli Back Office", role: "back_office", location: "Sangli" },
  { email: "backoffice.kolhapur@thexlgym.com", name: "Kolhapur Back Office", role: "back_office", location: "Kolhapur" },
  // { email: "operations.sangli@thexlgym.com", name: "Sangli Operations Manager", role: "operations", location: "Sangli" }, // Operations manager removed - use admin instead
  // { email: "operations.kolhapur@thexlgym.com", name: "Kolhapur Operations Manager", role: "operations", location: "Kolhapur" }, // Operations manager removed - use admin instead
  { email: "trainer.sangli@thexlgym.com", name: "Sangli Trainer", role: "trainer", location: "Sangli" },
  { email: "trainer.kolhapur@thexlgym.com", name: "Kolhapur Trainer", role: "trainer", location: "Kolhapur" },
  { email: "nutritionist.sangli@thexlgym.com", name: "Sangli Nutritionist", role: "nutritionist", location: "Sangli" },
  { email: "nutritionist.kolhapur@thexlgym.com", name: "Kolhapur Nutritionist", role: "nutritionist", location: "Kolhapur" },
  { email: "ptmanager.sangli@thexlgym.com", name: "Sangli PT Manager", role: "pt_manager", location: "Sangli" },
  { email: "ptmanager.kolhapur@thexlgym.com", name: "Kolhapur PT Manager", role: "pt_manager", location: "Kolhapur" },
  { email: "cafe.sangli@thexlgym.com", name: "Sangli Cafe Manager", role: "cafe", location: "Sangli" },
  { email: "cafe.kolhapur@thexlgym.com", name: "Kolhapur Cafe Manager", role: "cafe", location: "Kolhapur" },
  // { email: "hrm@thexlgym.com", name: "HR Manager", role: "hrm", location: "All Locations" }, // HRM disabled
  // Studio Manager removed - functionality moved to admin and super admin
]

const DEFAULT_PASSWORD = "TheXL@Gym2024!Secure"

// Helper function to get dashboard path based on role
function getDashboardPath(role: string | undefined): string {
  if (!role) return '/profile'
  
  const roleLower = role.toLowerCase()
  
  switch (roleLower) {
    case 'superadmin':
    case 'super_admin':
    case 'super-admin':
      return '/admin/superadmin-dashboard'
    case 'admin':
      return '/admin/dashboard'
    case 'accountant':
      return '/accountant/dashboard'
    case 'front_desk':
    case 'front-desk':
      return '/front-desk/dashboard'
    case 'back_office':
    case 'back-office':
      return '/back-office/thumb-attendance'
    case 'nutritionist':
      return '/nutritionist/dashboard'
    case 'cafe':
      return '/cafe'
    case 'trainer':
    case 'pt_manager':
    case 'pt-manager':
      return '/unauthorized' // Trainers use mobile app only
    case 'member':
      return '/profile' // Members go to profile
    default:
      return '/profile' // Unknown role - go to profile
  }
}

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
    redirectPath = "/admin/dashboard" // Operations removed - admins handle locations
  } else if (emailLower.includes('trainer')) {
    redirectPath = "/unauthorized" // Trainers use mobile app only
  } else if (emailLower.includes('nutritionist')) {
    redirectPath = "/nutritionist/dashboard"
  } else if (emailLower.includes('ptmanager') || emailLower.includes('pt_manager')) {
    redirectPath = "/unauthorized" // PT Managers use mobile app only
  } else if (emailLower.includes('cafe')) {
    redirectPath = "/cafe"
  } else if (emailLower.includes('studio')) {
        redirectPath = "/admin/classes"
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
  const [isVideoLoaded, setIsVideoLoaded] = useState(false)
  
  // Generate falling stars
  const stars = Array.from({ length: 50 }).map((_, i) => ({
    id: i,
    x: Math.random() * 100,
    delay: Math.random() * 5,
    duration: 3 + Math.random() * 4,
    size: 2 + Math.random() * 3,
  }))
  
  // Generate falling gym icons
  const gymIcons = [
    { icon: Dumbbell, size: 20 },
    { icon: Heart, size: 18 },
    { icon: Trophy, size: 22 },
    { icon: Sparkles, size: 16 },
  ]
  
  const fallingIcons = Array.from({ length: 20 }).map((_, i) => ({
    id: i,
    icon: gymIcons[Math.floor(Math.random() * gymIcons.length)],
    x: Math.random() * 100,
    delay: Math.random() * 8,
    duration: 8 + Math.random() * 6,
    rotation: Math.random() * 360,
  }))

  // Only redirect if already logged in when component mounts
  useEffect(() => {
    if (status === "authenticated" && typeof window !== 'undefined') {
      const role = session?.user?.role
      const redirectPath = getDashboardPath(role)
      
      if (window.location.pathname !== redirectPath && window.location.pathname !== '/login') {
        window.location.replace(redirectPath)
      }
    }
  }, [status, session])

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
  const handleUserSelect = (userEmail: string, event?: React.MouseEvent) => {
    event?.preventDefault()
    event?.stopPropagation()
    const user = TEST_USERS.find(u => u.email === userEmail)
    if (user) {
      setSelectedUser(userEmail)
      setValue("email", user.email, { shouldValidate: true })
      setValue("password", DEFAULT_PASSWORD, { shouldValidate: true })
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
        // Wait a moment for session to be established, then redirect based on role
        setTimeout(async () => {
          // Get the updated session to check role
          const response = await fetch('/api/auth/session')
          const sessionData = await response.json()
          const userRole = sessionData?.user?.role
          
          // Redirect to appropriate dashboard based on role
          const dashboardPath = getDashboardPath(userRole)
          window.location.href = dashboardPath
        }, 500) // Increased delay to ensure session is fully established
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
      const dropdownContainer = target.closest('.user-dropdown-container')
      const dropdownMenu = target.closest('[data-dropdown-menu]')
      
      if (!dropdownContainer && !dropdownMenu) {
        setShowUserDropdown(false)
      }
    }
    if (showUserDropdown) {
      document.addEventListener('mousedown', handleClickOutside)
      return () => document.removeEventListener('mousedown', handleClickOutside)
    }
  }, [showUserDropdown])

  return (
    <div className="min-h-screen flex items-center justify-center relative overflow-hidden p-4">
      {/* Full-Screen Video Background */}
      <div className="absolute inset-0 z-0">
        <video
          autoPlay
          loop
          muted
          playsInline
          className="w-full h-full object-cover"
          onLoadedData={() => setIsVideoLoaded(true)}
        >
          <source src="/mixboxing.mp4" type="video/mp4" />
        </video>
        {/* Dark overlay for better contrast */}
        <div className="absolute inset-0 bg-black/60"></div>
      </div>

      {/* Falling Stars Animation */}
      <div className="absolute inset-0 z-5 overflow-hidden pointer-events-none">
        {stars.map((star) => (
          <motion.div
            key={star.id}
            className="absolute rounded-full bg-white"
            style={{
              left: `${star.x}%`,
              width: `${star.size}px`,
              height: `${star.size}px`,
              boxShadow: `0 0 ${star.size * 2}px rgba(255, 255, 255, 0.8)`,
            }}
            initial={{ y: -20, opacity: 0 }}
            animate={{
              y: typeof window !== 'undefined' ? window.innerHeight + 20 : 1000,
              opacity: [0, 1, 1, 0],
            }}
            transition={{
              duration: star.duration,
              delay: star.delay,
              repeat: Infinity,
              ease: "linear",
            }}
          />
        ))}
      </div>

      {/* Falling Gym Icons Animation */}
      <div className="absolute inset-0 z-5 overflow-hidden pointer-events-none">
        {fallingIcons.map((item) => {
          const IconComponent = item.icon.icon
          return (
            <motion.div
              key={item.id}
              className="absolute text-[#87CEEB]/40"
              style={{
                left: `${item.x}%`,
              }}
              initial={{ y: -50, opacity: 0, rotate: item.rotation }}
              animate={{
                y: typeof window !== 'undefined' ? window.innerHeight + 50 : 1000,
                opacity: [0, 0.6, 0.6, 0],
                rotate: item.rotation + 360,
              }}
              transition={{
                duration: item.duration,
                delay: item.delay,
                repeat: Infinity,
                ease: "linear",
              }}
            >
              <IconComponent size={item.icon.size} />
            </motion.div>
          )
        })}
      </div>
      
      <motion.div 
        className={`relative max-w-lg w-full z-10`}
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8 }}
      >
        {/* Main Login Card */}
        <GlassCard variant="strong" className="rounded-3xl overflow-hidden shadow-2xl border-2 border-white/60 backdrop-blur-xl bg-black/40">
          {/* Form Section */}
          <div className="px-10 py-10 bg-black/50 backdrop-blur-xl">
            {/* Logo - image only, bigger */}
            <motion.div 
              className="flex justify-center mb-10"
              initial={{ scale: 0.8, opacity: 0 }}
              animate={{ scale: 1, opacity: 1 }}
              transition={{ delay: 0.2, duration: 0.6 }}
            >
              <div className="relative flex items-center justify-center">
                {/* Blue glow background - very visible */}
                <motion.div 
                  className="absolute inset-0 flex items-center justify-center"
                  animate={{ scale: [1, 1.1, 1] }}
                  transition={{ duration: 3, repeat: Infinity }}
                >
                  <div className="h-48 w-48 rounded-full bg-[#87CEEB]/70 blur-3xl"></div>
                  <div className="absolute h-40 w-40 rounded-full bg-[#87CEEB]/50 blur-2xl"></div>
                </motion.div>
                {/* Logo container with blue glow border */}
                <motion.div 
                  className="relative flex items-center justify-center rounded-full overflow-hidden h-32 w-32 shadow-xl z-10 ring-4 ring-[#87CEEB]/30"
                  whileHover={{ scale: 1.1, rotate: 360 }}
                  transition={{ duration: 0.6 }}
                >
                  <Image
                    src="/TheXlGymlogo.png"
                    alt="theXL gym logo"
                    width={128}
                    height={128}
                    className="object-contain"
                    priority
                    unoptimized
                  />
                </motion.div>
              </div>
            </motion.div>
            <motion.form 
              onSubmit={handleSubmit(onSubmit)} 
              className="space-y-6"
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ delay: 0.4, duration: 0.6 }}
            >
              {/* Quick User Select Dropdown */}
              <div className="user-dropdown-container relative">
                <label 
                  htmlFor="quick-select-user-button"
                  className="block text-sm font-bold text-white mb-3"
                >
                  Quick Select User
                </label>
                <div className="relative">
                  <button
                    id="quick-select-user-button"
                    type="button"
                    onClick={(e) => {
                      e.preventDefault()
                      e.stopPropagation()
                      setShowUserDropdown(!showUserDropdown)
                    }}
                    className="w-full glass-input rounded-xl border-2 border-white/70 focus:border-[#87CEEB]/80 px-5 py-3.5 text-left flex items-center justify-between hover:border-[#87CEEB]/60 hover:bg-white/20 transition-all duration-300 bg-white/20 backdrop-blur-md shadow-sm hover:shadow-md"
                  >
                    <div className="flex items-center gap-3">
                      <User className="h-5 w-5 text-[#87CEEB]" />
                      <span className="text-white font-medium">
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
                    <div 
                      data-dropdown-menu
                      className="absolute z-50 w-full mt-2 glass-card-premium rounded-xl border-2 border-white/60 shadow-2xl max-h-80 overflow-y-auto animate-fade-in-up"
                      onClick={(e) => e.stopPropagation()}
                    >
                      <div className="p-2">
                        {TEST_USERS.map((user) => (
                          <button
                            key={user.email}
                            type="button"
                            onClick={(e) => handleUserSelect(user.email, e)}
                            className="w-full text-left px-4 py-3 rounded-lg hover:bg-[#87CEEB]/20 transition-all duration-200 group"
                          >
                            <div className="flex items-center justify-between">
                              <div>
                                <p className="font-bold text-white group-hover:text-[#87CEEB] transition-colors">
                                  {user.name}
                                </p>
                                <p className="text-xs text-white/70 mt-1">{user.email}</p>
                                <div className="flex items-center gap-2 mt-1">
                                  <span className="text-xs px-2 py-0.5 rounded-full bg-[#87CEEB]/20 text-[#87CEEB] font-semibold">
                                    {user.role}
                                  </span>
                                  <span className="text-xs text-white/60">{user.location}</span>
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
                className="mt-8 hover:scale-105 transition-transform duration-300 shadow-lg hover:shadow-xl"
              >
                {isLoading ? "Signing in..." : "Sign In"}
              </GlassButton>
            </motion.form>
          </div>
        </GlassCard>
      </motion.div>

    </div>
  )
}
