'use client';

import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import * as z from 'zod';
import { signIn } from 'next-auth/react';
import { toast } from 'sonner';
import { Loader2, Mail, User, Lock, Eye, EyeOff, Briefcase } from 'lucide-react';
import { Logo } from '@/components/logo';
import { apiClient } from '@/lib/api-client';

const registerSchema = z.object({
  name: z.string().min(2, 'Name must be at least 2 characters'),
  email: z.string().email('Invalid email address'),
  password: z.string().min(8, 'Password must be at least 8 characters'),
  role: z.string().min(1, 'Role is required')
});

type RegisterFormData = z.infer<typeof registerSchema>;

export default function RegisterPage() {
  const router = useRouter();
  const [isLoading, setIsLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [roles, setRoles] = useState<Array<{role_code: string, role_name: string, description?: string}>>([]);
  const [rolesLoading, setRolesLoading] = useState(true);

  // Fetch roles from API
  useEffect(() => {
    const fetchRoles = async () => {
      try {
        const response = await apiClient.get('/roles/dropdown');
        if (response.data) {
          setRoles(response.data);
        } else {
          // Fallback roles if API fails
          setRoles([
            { role_code: 'front_desk', role_name: 'Front Desk' },
            { role_code: 'back_office', role_name: 'Back Office' },
            { role_code: 'accountant', role_name: 'Accountant' },
            { role_code: 'pt_manager', role_name: 'PT Manager' },
            { role_code: 'trainer', role_name: 'Trainer' },
            { role_code: 'nutritionist', role_name: 'Nutritionist' },
            { role_code: 'cafe_staff', role_name: 'Cafe Staff' },
            { role_code: 'floor_supervisor', role_name: 'Floor Supervisor' },
            { role_code: 'manager', role_name: 'Manager' },
            { role_code: 'studio_manager', role_name: 'Studio Manager' },
            { role_code: 'admin', role_name: 'Administrator' },
            { role_code: 'superadmin', role_name: 'Super Admin' },
          ]);
        }
      } catch (error) {
        console.error('Error fetching roles:', error);
        // Fallback roles
        setRoles([
          { role_code: 'front_desk', role_name: 'Front Desk' },
          { role_code: 'back_office', role_name: 'Back Office' },
          { role_code: 'accountant', role_name: 'Accountant' },
          { role_code: 'pt_manager', role_name: 'PT Manager' },
          { role_code: 'trainer', role_name: 'Trainer' },
          { role_code: 'nutritionist', role_name: 'Nutritionist' },
          { role_code: 'cafe_staff', role_name: 'Cafe Staff' },
          { role_code: 'floor_supervisor', role_name: 'Floor Supervisor' },
          { role_code: 'manager', role_name: 'Manager' },
          { role_code: 'studio_manager', role_name: 'Studio Manager' },
          { role_code: 'admin', role_name: 'Administrator' },
          { role_code: 'superadmin', role_name: 'Super Admin' },
        ]);
      } finally {
        setRolesLoading(false);
      }
    };
    
    fetchRoles();
  }, []);

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<RegisterFormData>({
    resolver: zodResolver(registerSchema),
    defaultValues: {
      role: 'front_desk',
    },
  });

  const onSubmit = async (data: RegisterFormData) => {
    setIsLoading(true);
    try {
      const response = await fetch('/api/auth/register', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(data),
      });

      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.message || 'Registration failed');
      }

      // Auto login after registration
      const signInResult = await signIn('credentials', {
        email: data.email,
        password: data.password,
        redirect: false,
      });

      if (signInResult?.error) {
        router.push('/login');
        toast.success('Account created! Please sign in.');
        return;
      }

      router.push('/admin');
    } catch (error: any) {
      toast.error(error.message || 'Registration failed');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-gray-50 via-white to-gray-50 py-12 px-4 sm:px-6 lg:px-8 relative overflow-hidden">
      {/* Background pattern */}
      <div className="fixed inset-0 opacity-[0.02]" style={{
        backgroundImage: `linear-gradient(rgba(135, 206, 235, 0.1) 1px, transparent 1px), linear-gradient(90deg, rgba(135, 206, 235, 0.1) 1px, transparent 1px)`,
        backgroundSize: '50px 50px'
      }}></div>
      
      <div className="max-w-md w-full space-y-8 relative z-10">
        <div className="text-center">
          <div className="flex justify-center mb-6">
            <Logo size="lg" variant="default" />
          </div>
          <h2 className="mt-6 text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Create a new staff account
          </h2>
          <p className="mt-2 text-sm sm:text-base text-gray-600 font-semibold">
            Fill in the details to create a new staff account
          </p>
        </div>

        <div className="glass-card-premium p-4 sm:p-6 lg:p-8">
          <form className="space-y-6" onSubmit={handleSubmit(onSubmit)}>
            <div className="space-y-4">
              {/* Name Field */}
              <div>
                <label htmlFor="name" className="block text-sm font-bold text-gray-900 mb-2">
                  Full Name
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                    <User className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    id="name"
                    type="text"
                    autoComplete="name"
                    className={`glass-input block w-full pl-12 pr-4 py-2.5 rounded-xl placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/30 sm:text-sm font-medium ${
                      errors.name ? 'border-red-500 ring-2 ring-red-500/30' : ''
                    }`}
                    placeholder="Full Name"
                    {...register('name')}
                  />
                </div>
                {errors.name && (
                  <p className="mt-1 text-sm text-red-600 font-semibold">{errors.name.message}</p>
                )}
              </div>

              {/* Email Field */}
              <div>
                <label htmlFor="email" className="block text-sm font-bold text-gray-900 mb-2">
                  Email address
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                    <Mail className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    id="email"
                    type="email"
                    autoComplete="email"
                    className={`glass-input block w-full pl-12 pr-4 py-2.5 rounded-xl placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/30 sm:text-sm font-medium ${
                      errors.email ? 'border-red-500 ring-2 ring-red-500/30' : ''
                    }`}
                    placeholder="Email address"
                    {...register('email')}
                  />
                </div>
                {errors.email && (
                  <p className="mt-1 text-sm text-red-600 font-semibold">{errors.email.message}</p>
                )}
              </div>

              {/* Password Field */}
              <div>
                <label htmlFor="password" className="block text-sm font-bold text-gray-900 mb-2">
                  Password
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                    <Lock className="h-5 w-5 text-gray-400" />
                  </div>
                  <input
                    id="password"
                    type={showPassword ? 'text' : 'password'}
                    autoComplete="new-password"
                    className={`glass-input block w-full pl-12 pr-12 py-2.5 rounded-xl placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/30 sm:text-sm font-medium ${
                      errors.password ? 'border-red-500 ring-2 ring-red-500/30' : ''
                    }`}
                    placeholder="Password"
                    {...register('password')}
                  />
                  <button
                    type="button"
                    className="absolute inset-y-0 right-0 pr-4 flex items-center"
                    onClick={() => setShowPassword(!showPassword)}
                  >
                    {showPassword ? (
                      <EyeOff className="h-5 w-5 text-gray-400" />
                    ) : (
                      <Eye className="h-5 w-5 text-gray-400" />
                    )}
                  </button>
                </div>
                {errors.password && (
                  <p className="mt-1 text-sm text-red-600 font-semibold">{errors.password.message}</p>
                )}
              </div>

              {/* Role Selection */}
              <div>
                <label htmlFor="role" className="block text-sm font-bold text-gray-900 mb-2">
                  Role
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                    <Briefcase className="h-5 w-5 text-gray-400" />
                  </div>
                  <select
                    id="role"
                    className="glass-input block w-full pl-12 pr-10 py-2.5 rounded-xl focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/30 sm:text-sm font-medium"
                    {...register('role')}
                    disabled={rolesLoading}
                  >
                    {rolesLoading ? (
                      <option value="">Loading roles...</option>
                    ) : (
                      roles.map((role) => (
                        <option key={role.role_code} value={role.role_code}>
                          {role.role_name}
                        </option>
                      ))
                    )}
                  </select>
                </div>
              </div>
            </div>

            <div>
              <button
                type="submit"
                disabled={isLoading}
                className="btn-glass-primary w-full font-bold py-3 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isLoading ? (
                  <>
                    <Loader2 className="animate-spin h-5 w-5 mr-2 inline" />
                    Creating Account...
                  </>
                ) : (
                  'Create Account'
                )}
              </button>
            </div>
          </form>
        </div>

        <div className="text-center text-sm">
          <p className="text-gray-600 font-semibold">
            Already have an account?{' '}
            <button
              onClick={() => router.push('/login')}
              className="font-bold text-[#87CEEB] hover:text-[#5FB8E8] transition-colors"
            >
              Sign in
            </button>
          </p>
        </div>
      </div>
    </div>
  );
}
