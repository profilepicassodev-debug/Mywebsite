"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { Shield, Users, CheckCircle, XCircle } from "lucide-react"
import { UserRole, ROLE_PERMISSIONS } from "@/types/user"

export default function RolesPermissionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [selectedRole, setSelectedRole] = useState<UserRole>("admin")

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
  }, [session, status, router])

  const roles: UserRole[] = [
    'super_admin', 'admin', 'operations', 'accountant', 'front_desk',
    'back_office', 'pt_manager', 'trainer', 'nutritionist', // floor_supervisor merged into operations
    'cafe', 'maintenance', 'housekeeping', 'assistant_manager'
  ]

  const permissions = [
    'user:create', 'user:read', 'user:update', 'user:delete',
    'member:create', 'member:read', 'member:update', 'member:delete',
    'staff:create', 'staff:read', 'staff:update', 'staff:delete',
    'payment:create', 'payment:read', 'payment:update',
    'report:view', 'settings:manage'
  ]

  const hasPermission = (role: UserRole, permission: string) => {
    return ROLE_PERMISSIONS[role]?.includes(permission as any) || false
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Roles & Permissions</h1>
        <p className="text-base text-gray-600 font-semibold">
          Manage roles and their associated permissions
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
        {/* Roles List */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium p-6">
            <h2 className="text-lg font-black text-gray-900 mb-4">Roles</h2>
            <div className="space-y-2">
              {roles.map((role) => (
                <button
                  key={role}
                  onClick={() => setSelectedRole(role)}
                  className={`w-full text-left px-4 py-3 rounded-xl transition-all font-bold text-sm ${
                    selectedRole === role
                      ? "bg-[#87CEEB]/20 text-[#87CEEB] border-2 border-[#87CEEB]/30"
                      : "btn-glass-premium text-gray-700 hover:bg-white/50"
                  }`}
                >
                  {role.replace('_', ' ').replace(/\b\w/g, l => l.toUpperCase())}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Permissions */}
        <div className="lg:col-span-3">
          <div className="glass-card-premium p-6">
            <div className="flex items-center space-x-3 mb-6">
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Shield className="h-6 w-6 text-[#8B5CF6]" />
              </div>
              <h2 className="text-xl font-black text-gray-900">
                {selectedRole.replace('_', ' ').replace(/\b\w/g, l => l.toUpperCase())} Permissions
              </h2>
            </div>

            <div className="space-y-6">
              <div>
                <h3 className="font-black text-gray-900 mb-4">User Management</h3>
                <div className="grid grid-cols-2 gap-3">
                  {permissions.filter(p => p.startsWith('user:')).map((permission) => (
                    <div key={permission} className="glass-card-premium p-3 flex items-center space-x-3">
                      {hasPermission(selectedRole, permission) ? (
                        <CheckCircle className="h-5 w-5 text-green-600" />
                      ) : (
                        <XCircle className="h-5 w-5 text-gray-400" />
                      )}
                      <span className="text-sm font-bold text-gray-900">{permission}</span>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <h3 className="font-black text-gray-900 mb-4">Member Management</h3>
                <div className="grid grid-cols-2 gap-3">
                  {permissions.filter(p => p.startsWith('member:')).map((permission) => (
                    <div key={permission} className="glass-card-premium p-3 flex items-center space-x-3">
                      {hasPermission(selectedRole, permission) ? (
                        <CheckCircle className="h-5 w-5 text-green-600" />
                      ) : (
                        <XCircle className="h-5 w-5 text-gray-400" />
                      )}
                      <span className="text-sm font-bold text-gray-900">{permission}</span>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <h3 className="font-black text-gray-900 mb-4">Staff Management</h3>
                <div className="grid grid-cols-2 gap-3">
                  {permissions.filter(p => p.startsWith('staff:')).map((permission) => (
                    <div key={permission} className="glass-card-premium p-3 flex items-center space-x-3">
                      {hasPermission(selectedRole, permission) ? (
                        <CheckCircle className="h-5 w-5 text-green-600" />
                      ) : (
                        <XCircle className="h-5 w-5 text-gray-400" />
                      )}
                      <span className="text-sm font-bold text-gray-900">{permission}</span>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <h3 className="font-black text-gray-900 mb-4">Financial</h3>
                <div className="grid grid-cols-2 gap-3">
                  {permissions.filter(p => p.startsWith('payment:')).map((permission) => (
                    <div key={permission} className="glass-card-premium p-3 flex items-center space-x-3">
                      {hasPermission(selectedRole, permission) ? (
                        <CheckCircle className="h-5 w-5 text-green-600" />
                      ) : (
                        <XCircle className="h-5 w-5 text-gray-400" />
                      )}
                      <span className="text-sm font-bold text-gray-900">{permission}</span>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <h3 className="font-black text-gray-900 mb-4">Other</h3>
                <div className="grid grid-cols-2 gap-3">
                  {permissions.filter(p => !p.includes(':') || p === 'report:view' || p === 'settings:manage').map((permission) => (
                    <div key={permission} className="glass-card-premium p-3 flex items-center space-x-3">
                      {hasPermission(selectedRole, permission) ? (
                        <CheckCircle className="h-5 w-5 text-green-600" />
                      ) : (
                        <XCircle className="h-5 w-5 text-gray-400" />
                      )}
                      <span className="text-sm font-bold text-gray-900">{permission}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

