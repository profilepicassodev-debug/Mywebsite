"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { staffApi } from "@/lib/services/api.service"
import { UserPlus, Mail, Phone, Briefcase } from "lucide-react"

export default function NewStaffPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [formData, setFormData] = useState({
    name: "",
    email: "",
    phone: "",
    role: "trainer",
    department: "",
    position: "",
    hire_date: new Date().toISOString().split('T')[0],
    salary: "",
    status: "active"
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await staffApi.create(formData)
      toast.success("Staff member added successfully")
      router.push("/admin/staff")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to add staff member")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Add New Staff Member</h1>
        <p className="text-base text-gray-600 font-semibold">
          Add a new staff member to the system
        </p>
      </div>

      <div className="glass-card-premium p-8">
        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Full Name</label>
            <input
              type="text"
              required
              value={formData.name}
              onChange={(e) => setFormData({...formData, name: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              placeholder="John Doe"
            />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Email</label>
              <div className="relative">
                <Mail className="absolute left-4 top-3.5 h-5 w-5 text-gray-400" />
                <input
                  type="email"
                  required
                  value={formData.email}
                  onChange={(e) => setFormData({...formData, email: e.target.value})}
                  className="glass-input w-full pl-12 pr-4 py-2.5 rounded-xl font-medium"
                  placeholder="john@example.com"
                />
              </div>
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Phone</label>
              <div className="relative">
                <Phone className="absolute left-4 top-3.5 h-5 w-5 text-gray-400" />
                <input
                  type="tel"
                  required
                  value={formData.phone}
                  onChange={(e) => setFormData({...formData, phone: e.target.value})}
                  className="glass-input w-full pl-12 pr-4 py-2.5 rounded-xl font-medium"
                  placeholder="+1234567890"
                />
              </div>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Role</label>
              <select
                required
                value={formData.role}
                onChange={(e) => setFormData({...formData, role: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              >
                <option value="trainer">Trainer</option>
                <option value="nutritionist">Nutritionist</option>
                <option value="front_desk">Front Desk</option>
                <option value="accountant">Accountant</option>
                <option value="pt_manager">PT Manager</option>
                <option value="floor_supervisor">Floor Supervisor</option>
                <option value="maintenance">Maintenance</option>
                <option value="cafe">Cafe</option>
                <option value="housekeeping">Housekeeping</option>
              </select>
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Department</label>
              <input
                type="text"
                value={formData.department}
                onChange={(e) => setFormData({...formData, department: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Fitness"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Position</label>
              <input
                type="text"
                value={formData.position}
                onChange={(e) => setFormData({...formData, position: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Senior Trainer"
              />
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Hire Date</label>
              <input
                type="date"
                required
                value={formData.hire_date}
                onChange={(e) => setFormData({...formData, hire_date: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Salary</label>
            <input
              type="number"
              step="0.01"
              value={formData.salary}
              onChange={(e) => setFormData({...formData, salary: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              placeholder="0.00"
            />
          </div>

          <div className="flex space-x-4 pt-4">
            <button
              type="submit"
              className="btn-glass-primary flex-1 font-bold flex items-center justify-center"
            >
              <UserPlus className="h-4 w-4 mr-2" />
              <span>Add Staff Member</span>
            </button>
            <button
              type="button"
              onClick={() => router.push("/admin/staff")}
              className="btn-glass-premium text-gray-700 font-bold px-6"
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

