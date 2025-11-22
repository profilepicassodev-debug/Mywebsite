"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import * as z from "zod"
import { signIn, useSession } from "next-auth/react"
import { toast } from "sonner"
import { Loader2, Lock, Mail, Shield, Eye, EyeOff } from "lucide-react"

const loginSchema = z.object({
  email: z.string().email("Invalid email address"),
  password: z.string().min(6, "Password must be at least 6 characters"),
})

type LoginFormData = z.infer<typeof loginSchema>

export default function LoginPage() {
  const router = useRouter()
  const { data: session } = useSession()
  const [isLoading, setIsLoading] = useState(false)
  const [showPassword, setShowPassword] = useState(false)
  
  // Redirect if already logged in
  useEffect(() => {
    if (session?.user) {
      const role = session.user.role
      let redirectPath = "/admin/dashboard"
      
      switch (role) {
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
          redirectPath = "/floor-supervisor/dashboard"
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
      
      router.push(redirectPath)
    }
  }, [session, router])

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
        
        // Refresh session and redirect based on role
        router.refresh()
        
        // Get role from the email (since we know which email maps to which role)
        const email = data.email.toLowerCase()
        let redirectPath = "/admin/dashboard"
        
        if (email.includes('accountant')) {
          redirectPath = "/accountant/dashboard"
        } else if (email.includes('frontdesk') || email.includes('front_desk')) {
          redirectPath = "/front-desk/dashboard"
        } else if (email.includes('backoffice') || email.includes('back_office')) {
          redirectPath = "/back-office/thumb-attendance"
        } else if (email.includes('operations')) {
          redirectPath = "/operations"
        } else if (email.includes('trainer')) {
          redirectPath = "/trainer/dashboard"
        } else if (email.includes('nutritionist')) {
          redirectPath = "/nutritionist/dashboard"
        } else if (email.includes('ptmanager') || email.includes('pt_manager')) {
          redirectPath = "/pt-manager/dashboard"
        } else if (email.includes('floorsupervisor') || email.includes('floor_supervisor')) {
          redirectPath = "/floor-supervisor/dashboard"
        } else if (email.includes('cafe')) {
          redirectPath = "/cafe/dashboard"
        } else if (email.includes('maintenance')) {
          redirectPath = "/maintenance/dashboard"
        } else if (email.includes('hrm')) {
          redirectPath = "/hrm/dashboard"
        } else {
          redirectPath = "/admin/dashboard"
        }
        
        // Small delay to ensure session is updated
        setTimeout(() => {
          router.push(redirectPath)
        }, 300)
      }
    } catch (error: any) {
      console.error("❌ Login exception:", error)
      toast.error(error.message || "Login failed")
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-600 via-indigo-700 to-purple-800 p-4">
      {/* Background Pattern */}
      <div className="absolute inset-0 bg-black opacity-20"></div>
      <div className="absolute inset-0 bg-[url('data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjAiIGhlaWdodD0iNjAiIHZpZXdCb3g9IjAgMCA2MCA2MCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48ZyBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPjxnIGZpbGw9IiNmZmYiIGZpbGwtb3BhY2l0eT0iMC4xIj48cGF0aCBkPSJNMzYgMzRjMC0yLjIxLTEuNzktNC00LTRzLTQgMS43OS00IDQgMS43OSA0IDQgNCA0LTEuNzkgNC00em0wLTEwYzAtMi4yMS0xLjc5LTQtNC00cy00IDEuNzktNCA0IDEuNzkgNCA0IDQgNC0xLjc5IDQtNHptMC0xMGMwLTIuMjEtMS43OS00LTQtNHMtNCAxLjc5LTQgNCAxLjc5IDQgNCA0IDQtMS43OSA0LTR6Ii8+PC9nPjwvZz48L3N2Zz4=')] opacity-10"></div>
      
      <div className="relative max-w-md w-full">
        {/* Login Card */}
        <div className="bg-white rounded-2xl shadow-2xl overflow-hidden">
          {/* Header */}
          <div className="bg-gradient-to-r from-blue-600 to-indigo-700 px-8 py-10 text-center">
            <div className="inline-flex items-center justify-center w-16 h-16 bg-white rounded-full mb-4">
              <Shield className="h-8 w-8 text-indigo-600" />
            </div>
            <h1 className="text-3xl font-bold text-white mb-2">
              TheXL Gym
            </h1>
            <p className="text-blue-100">
              Admin Panel Login
            </p>
          </div>

          {/* Form */}
          <div className="px-8 py-8">
            <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
              {/* Email Field */}
              <div>
                <label
                  htmlFor="email"
                  className="block text-sm font-semibold text-gray-700 mb-2"
                >
                  Email Address
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                    <Mail className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    {...register("email")}
                    type="email"
                    id="email"
                    autoComplete="email"
                    className="block w-full pl-10 pr-3 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 transition-colors"
                    placeholder="admin@thexlgym.com"
                  />
                </div>
                {errors.email && (
                  <p className="mt-2 text-sm text-red-600 flex items-center">
                    <span className="mr-1">⚠</span>
                    {errors.email.message}
                  </p>
                )}
              </div>

              {/* Password Field */}
              <div>
                <label
                  htmlFor="password"
                  className="block text-sm font-semibold text-gray-700 mb-2"
                >
                  Password
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                    <Lock className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    {...register("password")}
                    type={showPassword ? "text" : "password"}
                    id="password"
                    autoComplete="current-password"
                    className="block w-full pl-10 pr-10 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 transition-colors"
                    placeholder="••••••••"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="absolute inset-y-0 right-0 pr-3 flex items-center"
                  >
                    {showPassword ? (
                      <EyeOff className="h-5 w-5 text-gray-400 hover:text-gray-600" />
                    ) : (
                      <Eye className="h-5 w-5 text-gray-400 hover:text-gray-600" />
                    )}
                  </button>
                </div>
                {errors.password && (
                  <p className="mt-2 text-sm text-red-600 flex items-center">
                    <span className="mr-1">⚠</span>
                    {errors.password.message}
                  </p>
                )}
              </div>

              {/* Submit Button */}
              <button
                type="submit"
                disabled={isLoading}
                className="w-full flex justify-center items-center py-3 px-4 border border-transparent rounded-lg shadow-sm text-base font-semibold text-white bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-700 hover:to-indigo-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 disabled:opacity-50 disabled:cursor-not-allowed transition-all duration-200"
              >
                {isLoading ? (
                  <>
                    <Loader2 className="animate-spin -ml-1 mr-3 h-5 w-5" />
                    Signing in...
                  </>
                ) : (
                  "Sign In"
                )}
              </button>
            </form>

            {/* Footer */}
            <div className="mt-6">
              <div className="bg-blue-50 rounded-lg p-4 mb-4">
                <p className="text-xs font-semibold text-blue-900 mb-2">Test Credentials (All roles use same password):</p>
                <p className="text-xs text-blue-700 mb-1">
                  Password: <span className="font-mono font-semibold">TheXL@Gym2024!Secure</span>
                </p>
                <div className="mt-3 space-y-1 text-xs text-blue-600">
                  <p><span className="font-semibold">Admin:</span> admin@thexlgym.com</p>
                  <p><span className="font-semibold">Accountant:</span> accountant@thexlgym.com</p>
                  <p><span className="font-semibold">Front Desk:</span> frontdesk@thexlgym.com</p>
                  <p><span className="font-semibold">Back Office:</span> backoffice@thexlgym.com</p>
                  <p><span className="font-semibold">Operations:</span> operations@thexlgym.com</p>
                  <p><span className="font-semibold">Trainer:</span> trainer@thexlgym.com</p>
                  <p><span className="font-semibold">Nutritionist:</span> nutritionist@thexlgym.com</p>
                  <p><span className="font-semibold">PT Manager:</span> ptmanager@thexlgym.com</p>
                  <p><span className="font-semibold">Floor Supervisor:</span> floorsupervisor@thexlgym.com</p>
                  <p><span className="font-semibold">Cafe:</span> cafe@thexlgym.com</p>
                  <p><span className="font-semibold">Maintenance:</span> maintenance@thexlgym.com</p>
                  <p><span className="font-semibold">HRM:</span> hrm@thexlgym.com</p>
                </div>
              </div>
              <p className="text-xs text-gray-500 text-center">
                Contact administrator if you need access
              </p>
            </div>
          </div>
        </div>

        {/* Info Card */}
        <div className="mt-6 bg-white/10 backdrop-blur-sm rounded-lg p-4 text-center">
          <p className="text-white text-sm">
            🔒 Secure JWT-based authentication
          </p>
        </div>
      </div>
    </div>
  )
}
