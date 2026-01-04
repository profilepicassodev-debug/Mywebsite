"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Gift, CheckCircle, Circle, Calendar, Plus, MapPin } from "lucide-react"
import { format, addYears } from "date-fns"

export default function MembershipAccessoriesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'eligible' | 'received' | 'all'>('eligible')
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    accessory_type: "t-shirt", // t-shirt, bag, water_bottle
    issue_date: format(new Date(), 'yyyy-MM-dd'),
    notes: ""
  })

  const fetchMembers = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          membersData = response.data.data
        }
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      // Client-side filtering as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchMembers()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const getEligibleMembers = () => {
    const today = new Date()
    return members.filter((member: any) => {
      const joinDate = new Date(member.join_date || member.created_at)
      const oneYearAgo = addYears(joinDate, 1)
      const hasYearlyMembership = member.membership_type?.toLowerCase().includes('year') || 
                                  member.membership_duration === 'yearly' ||
                                  member.membership_duration === '1_year'
      
      // Eligible if yearly membership and 1 year has passed
      if (hasYearlyMembership && today >= oneYearAgo) {
        const accessories = member.yearly_accessories || []
        const tshirtReceived = accessories.some((a: any) => a.type === 't-shirt' && a.received)
        return !tshirtReceived
      }
      return false
    })
  }

  const handleIssueAccessory = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (!formData.member_id) {
        toast.error("Please select a member")
        return
      }

      const member = members.find(m => (m.id || m._id) === formData.member_id)
      if (!member) {
        toast.error("Member not found")
        return
      }

      // Create new array instead of mutating
      const existingAccessories = Array.isArray(member.yearly_accessories) ? member.yearly_accessories : []
      const newAccessory = {
        id: `acc_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
        type: formData.accessory_type,
        issue_date: formData.issue_date,
        received: true,
        received_by: session?.user?.email || session?.user?.name,
        received_at: new Date().toISOString(),
        notes: formData.notes || ''
      }
      const updatedAccessories = [...existingAccessories, newAccessory]

      const userLocationId = session?.user?.location_id
      const updateData: any = {
        yearly_accessories: updatedAccessories
      }
      if (userLocationId) {
        updateData.location_id = userLocationId
      }
      
      await membersApi.update(formData.member_id, updateData)

      toast.success("Accessory issued successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        accessory_type: "t-shirt",
        issue_date: format(new Date(), 'yyyy-MM-dd'),
        notes: ""
      })
      await fetchMembers()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to issue accessory")
    }
  }

  const eligibleMembers = getEligibleMembers()
  const receivedMembers = members.filter((m: any) => {
    const accessories = m.yearly_accessories || []
    return accessories.some((a: any) => a.received)
  })

  const getFilteredMembers = () => {
    if (filter === 'eligible') return eligibleMembers
    if (filter === 'received') return receivedMembers
    return members
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center justify-between mb-2">
          <div className="flex items-center gap-3">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Yearly Membership Accessories</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={20} className="mr-2" />
            Issue Accessory
          </button>
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Track free accessories (T-Shirt) for yearly memberships
        </p>
      </div>

      {/* Issue Form */}
      {showForm && (
        <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-6">Issue Accessory</h2>
          <form onSubmit={handleIssueAccessory} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                >
                  <option value="">Select member</option>
                  {eligibleMembers.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Accessory Type *</label>
                <select
                  required
                  value={formData.accessory_type}
                  onChange={(e) => setFormData({...formData, accessory_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                >
                  <option value="t-shirt">T-Shirt</option>
                  <option value="bag">Bag</option>
                  <option value="water_bottle">Water Bottle</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Issue Date *</label>
                <input
                  type="date"
                  required
                  value={formData.issue_date}
                  onChange={(e) => setFormData({...formData, issue_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                placeholder="Additional notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Issue Accessory
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Filter Tabs */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'eligible', label: 'Eligible', count: eligibleMembers.length },
              { id: 'received', label: 'Received', count: receivedMembers.length },
              { id: 'all', label: 'All', count: members.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setFilter(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  filter === tab.id
                    ? 'border-[#87CEEB] text-[#87CEEB]'
                    : 'border-transparent text-gray-600 hover:text-gray-900'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 px-2 py-0.5 rounded-full bg-[#87CEEB]/20 text-[#87CEEB] text-xs font-bold">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              <p className="ml-4 text-gray-600 font-semibold">Loading members...</p>
            </div>
          ) : getFilteredMembers().length === 0 ? (
            <div className="text-center py-12">
              <Gift className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-lg font-black text-gray-900">No members</h3>
              <p className="mt-1 text-sm text-gray-600 font-semibold">
                No {filter} members found
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {getFilteredMembers().map((member: any) => {
                const accessories = member.yearly_accessories || []
                const tshirtReceived = accessories.some((a: any) => a.type === 't-shirt' && a.received)
                const joinDate = new Date(member.join_date || member.created_at)
                const oneYearAgo = addYears(joinDate, 1)

                return (
                  <div key={member.id || member._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                            <Gift size={20} className="text-[#F59E0B]" />
                          </div>
                          <div>
                            <h3 className="font-black text-lg text-gray-900">
                              {member.first_name || member.firstName} {member.last_name || member.lastName}
                            </h3>
                            <p className="text-sm text-gray-600 font-semibold">
                              Joined: {format(joinDate, 'MMM dd, yyyy')} • 1 Year: {format(oneYearAgo, 'MMM dd, yyyy')}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3 flex items-center gap-4">
                          <div className="flex items-center gap-2">
                            {tshirtReceived ? (
                              <CheckCircle size={20} className="text-green-600" />
                            ) : (
                              <Circle size={20} className="text-gray-400" />
                            )}
                            <span className={`text-sm font-bold ${tshirtReceived ? 'text-gray-900' : 'text-gray-600'}`}>
                              T-Shirt
                            </span>
                            {tshirtReceived && (
                              <span className="text-xs text-gray-600 font-semibold">
                                {format(new Date(accessories.find((a: any) => a.type === 't-shirt')?.issue_date), 'MMM dd, yyyy')}
                              </span>
                            )}
                          </div>
                        </div>
                      </div>
                      {!tshirtReceived && filter === 'eligible' && (
                        <div className="ml-4 flex-shrink-0">
                          <button
                            onClick={() => {
                              setFormData({...formData, member_id: member.id || member._id})
                              setShowForm(true)
                            }}
                            className="btn-glass-primary text-xs font-bold px-4 py-2"
                          >
                            Issue T-Shirt
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

