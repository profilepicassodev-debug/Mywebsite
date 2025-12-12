"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { UserPlus, Camera, Upload } from "lucide-react"
import { generateMemberIdentifiers } from "@/lib/utils/memberIdGenerator"

export default function RegistrationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [formData, setFormData] = useState({
    srNo: "",
    membershipId: "",
    name: "",
    email: "",
    phone: "",
    dob: "",
    gender: "male",
    address: "",
    emergencyContact: "",
    membershipType: "monthly",
    startDate: new Date().toISOString().split('T')[0],
    amount: "",
    paymentMethod: "cash",
    medicalConditions: "",
    fitnessGoal: ""
  })
  const [isGeneratingIds, setIsGeneratingIds] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    
    // Auto-generate Sr. No. and Membership ID
    const generateIds = async () => {
      try {
        setIsGeneratingIds(true)
        const locationId = (session?.user as any)?.location_id
        const identifiers = await generateMemberIdentifiers(locationId)
        setFormData(prev => ({
          ...prev,
          srNo: identifiers.srNo,
          membershipId: identifiers.membershipId,
        }))
      } catch (error) {
        console.error('Error generating member identifiers:', error)
      } finally {
        setIsGeneratingIds(false)
      }
    }
    
    if (session) {
      generateIds()
    }
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const payload = {
        ...formData,
        sr_no: formData.srNo,
        membership_id: formData.membershipId,
        first_name: formData.name.split(' ')[0],
        last_name: formData.name.split(' ').slice(1).join(' ') || '',
        full_name: formData.name,
        date_of_birth: formData.dob,
        emergency_contact: formData.emergencyContact,
        membership_plan: formData.membershipType,
        start_date: formData.startDate,
        amount: parseFloat(formData.amount) || 0,
        payment_plan: formData.paymentMethod,
      }
      await membersApi.create(payload)
      toast.success("Member registered successfully!")
      
      // Regenerate IDs for next registration
      const locationId = (session?.user as any)?.location_id
      const identifiers = await generateMemberIdentifiers(locationId)
      setFormData({
        srNo: identifiers.srNo,
        membershipId: identifiers.membershipId,
        name: "", email: "", phone: "", dob: "", gender: "male",
        address: "", emergencyContact: "", membershipType: "monthly",
        startDate: new Date().toISOString().split('T')[0],
        amount: "", paymentMethod: "cash", medicalConditions: "", fitnessGoal: ""
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to register member")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center gap-3 mb-8">
        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)', border: '1px solid #87CEEB30' }}>
          <UserPlus size={32} className="text-[#87CEEB]" />
        </div>
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">New Member Registration</h1>
          <p className="text-base text-gray-600 font-semibold">Register a new member to the gym</p>
        </div>
      </div>

      {/* Registration Form */}
      <form onSubmit={handleSubmit} className="glass-card-premium p-8 space-y-6">
        {/* Member Identifiers */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 pb-4 border-b border-white/20">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Serial Number</label>
            <input 
              type="text" 
              value={formData.srNo} 
              readOnly
              disabled={isGeneratingIds}
              placeholder={isGeneratingIds ? "Generating..." : "Auto"}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium bg-gray-50"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Membership ID</label>
            <input 
              type="text" 
              value={formData.membershipId} 
              readOnly
              disabled={isGeneratingIds}
              placeholder={isGeneratingIds ? "Generating..." : "Auto"}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium bg-gray-50"
            />
          </div>
        </div>
        
        {/* Personal Information */}
        <div>
          <h2 className="text-xl font-black text-gray-900 mb-4">Personal Information</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Full Name *</label>
              <input required type="text" value={formData.name} onChange={(e) => setFormData({...formData, name: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Email *</label>
              <input required type="email" value={formData.email} onChange={(e) => setFormData({...formData, email: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Phone *</label>
              <input required type="tel" value={formData.phone} onChange={(e) => setFormData({...formData, phone: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Date of Birth *</label>
              <input required type="date" value={formData.dob} onChange={(e) => setFormData({...formData, dob: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Gender *</label>
              <select value={formData.gender} onChange={(e) => setFormData({...formData, gender: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium">
                <option value="male">Male</option>
                <option value="female">Female</option>
                <option value="other">Other</option>
              </select>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Emergency Contact</label>
              <input type="tel" value={formData.emergencyContact} onChange={(e) => setFormData({...formData, emergencyContact: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
          </div>
          <div className="mt-4">
            <label className="block text-sm font-bold text-gray-900 mb-2">Address</label>
            <textarea value={formData.address} onChange={(e) => setFormData({...formData, address: e.target.value})} rows={2} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
          </div>
        </div>

        {/* Membership Details */}
        <div>
          <h2 className="text-xl font-black text-gray-900 mb-4">Membership Details</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Membership Type *</label>
              <select value={formData.membershipType} onChange={(e) => setFormData({...formData, membershipType: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium">
                <option value="monthly">Monthly</option>
                <option value="quarterly">Quarterly</option>
                <option value="half-yearly">Half Yearly</option>
                <option value="yearly">Yearly</option>
              </select>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Start Date *</label>
              <input required type="date" value={formData.startDate} onChange={(e) => setFormData({...formData, startDate: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Amount (₹) *</label>
              <input required type="number" value={formData.amount} onChange={(e) => setFormData({...formData, amount: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Payment Method *</label>
              <select value={formData.paymentMethod} onChange={(e) => setFormData({...formData, paymentMethod: e.target.value})} className="glass-input w-full px-4 py-2.5 rounded-xl font-medium">
                <option value="cash">Cash</option>
                <option value="card">Card</option>
                <option value="upi">UPI</option>
                <option value="bank_transfer">Bank Transfer</option>
              </select>
            </div>
          </div>
        </div>

        {/* Health & Fitness */}
        <div>
          <h2 className="text-xl font-black text-gray-900 mb-4">Health & Fitness</h2>
          <div className="space-y-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Fitness Goal</label>
              <input type="text" value={formData.fitnessGoal} onChange={(e) => setFormData({...formData, fitnessGoal: e.target.value})} placeholder="e.g., Weight Loss, Muscle Gain" className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Medical Conditions</label>
              <textarea value={formData.medicalConditions} onChange={(e) => setFormData({...formData, medicalConditions: e.target.value})} rows={2} placeholder="Any medical conditions or injuries" className="glass-input w-full px-4 py-2.5 rounded-xl font-medium" />
            </div>
          </div>
        </div>

        {/* Form Actions */}
        <div className="flex gap-4 pt-4">
          <button type="submit" className="btn-glass-primary flex-1 font-bold">
            Register Member
          </button>
          <button type="button" className="btn-glass-premium text-gray-700 font-bold px-6">
            Cancel
          </button>
        </div>
      </form>
    </div>
  )
}
