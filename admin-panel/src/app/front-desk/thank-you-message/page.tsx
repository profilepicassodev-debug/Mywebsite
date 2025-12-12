"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, membersApi } from "@/lib/services/api.service"
import { MessageSquare, Send, Plus, Edit, Trash2 } from "lucide-react"
import { format } from "date-fns"

export default function ThankYouMessagePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [messages, setMessages] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    message_type: "visit", // visit, enrollment, renewal
    message: "",
    send_via: "whatsapp", // whatsapp, sms, email
    auto_send: true
  })

  const defaultMessages = {
    visit: "Thank you for visiting The XL Gym! We hope you had a great experience. Looking forward to seeing you again! 💪",
    enrollment: "Welcome to The XL Gym! 🎉 Thank you for joining our fitness family. We're excited to be part of your fitness journey!",
    renewal: "Thank you for renewing your membership with The XL Gym! 🙏 We appreciate your continued trust in us. Let's achieve your fitness goals together!"
  }

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [messagesResponse, membersResponse] = await Promise.all([
        frontDeskApi.getThankYouMessages(),
        membersApi.getAll(locationParams)
      ])
      const messagesData = Array.isArray(messagesResponse?.data) ? messagesResponse.data : (Array.isArray(messagesResponse) ? messagesResponse : [])
      let membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setMessages(messagesData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setMessages([])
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
    fetchData()
  }, [session, status, router])

  useEffect(() => {
    if (formData.message_type && !formData.message) {
      setFormData({...formData, message: defaultMessages[formData.message_type as keyof typeof defaultMessages] || ""})
    }
  }, [formData.message_type])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const messageData = {
        ...formData,
        sent_by: session?.user?.email,
        sent_at: new Date().toISOString()
      }

      if (formData.send_via === 'whatsapp') {
        const member = members.find(m => (m.id || m._id) === formData.member_id)
        if (member?.phone) {
          const whatsappUrl = `https://wa.me/${member.phone}?text=${encodeURIComponent(formData.message)}`
          window.open(whatsappUrl, '_blank')
        }
      }

      await frontDeskApi.sendThankYouMessage(messageData)
      toast.success("Thank you message sent successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        message_type: "visit",
        message: "",
        send_via: "whatsapp",
        auto_send: true
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to send message")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Thank You Messages</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Send thank you messages after gym visit, enrollment, or renewal
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Send Message
        </button>
      </div>

      {/* Send Message Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Send Thank You Message</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Message Type *</label>
                <select
                  required
                  value={formData.message_type}
                  onChange={(e) => setFormData({...formData, message_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="visit">After Gym Visit</option>
                  <option value="enrollment">After Enrollment</option>
                  <option value="renewal">After Renewal</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Send Via *</label>
                <select
                  required
                  value={formData.send_via}
                  onChange={(e) => setFormData({...formData, send_via: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="whatsapp">WhatsApp</option>
                  <option value="sms">SMS</option>
                  <option value="email">Email</option>
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Message *</label>
              <textarea
                required
                value={formData.message}
                onChange={(e) => setFormData({...formData, message: e.target.value})}
                rows={4}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Thank you message..."
              />
            </div>
            <div className="flex items-start gap-3">
              <input
                type="checkbox"
                checked={formData.auto_send}
                onChange={(e) => setFormData({...formData, auto_send: e.target.checked})}
                className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
              />
              <label className="text-sm font-semibold text-white">
                Auto-send for future {formData.message_type === 'visit' ? 'visits' : formData.message_type === 'enrollment' ? 'enrollments' : 'renewals'}
              </label>
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                <Send size={18} className="mr-2" />
                Send Message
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

      {/* Messages History */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : messages.length === 0 ? (
            <div className="text-center py-12">
              <MessageSquare className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No messages</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No thank you messages sent yet
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {messages.map((message: any) => (
                <div key={message.id || message._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <MessageSquare size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">
                            {getMemberName(message.member_id)}
                          </h3>
                          <p className="text-sm text-white/70 font-semibold">
                            {format(new Date(message.sent_at || message.created_at), 'MMM dd, yyyy HH:mm')} • Via {message.send_via}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3">
                        <span className={`glass-badge ${
                          message.message_type === 'visit' ? 'bg-blue-500/20 text-blue-400 border-blue-500/30' :
                          message.message_type === 'enrollment' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                          'bg-purple-500/20 text-purple-400 border-purple-500/30'
                        }`}>
                          {message.message_type}
                        </span>
                      </div>
                      <div className="mt-3 p-3 glass-list-item rounded-xl">
                        <p className="text-sm text-white/90 font-semibold">{message.message}</p>
                      </div>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

