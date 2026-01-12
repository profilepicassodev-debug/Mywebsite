"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Upload, FileText, Image, CheckCircle, X } from "lucide-react"
import { format } from "date-fns"

export default function ResultSheetPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [resultSheets, setResultSheets] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    result_type: "bc", // bc, nutrition, progress
    title: "",
    description: "",
    file: null as File | null,
    upload_to_website: false
  })
  const [previewUrl, setPreviewUrl] = useState<string | null>(null)

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [resultsResponse, membersResponse] = await Promise.all([
        nutritionistApi.getResultSheets(),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }) // Fetch all members (current: ~1834)
      ])
      let resultsData = Array.isArray(resultsResponse?.data) ? resultsResponse.data : (Array.isArray(resultsResponse) ? resultsResponse : [])
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        resultsData = resultsData.filter((r: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === r.member_id)
          return member && (!member.location_id || member.location_id === userLocationId)
        })
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setResultSheets(resultsData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setResultSheets([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status to avoid re-running on session object changes

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (file) {
      setFormData({...formData, file})
      setPreviewUrl(URL.createObjectURL(file))
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (!formData.file) {
        toast.error("Please select a file")
        return
      }

      // TODO: Upload file to storage first to get file_url
      // For now, using a placeholder URL - this needs proper file upload implementation
      const fileUrl = formData.upload_to_website 
        ? `https://example.com/result-sheets/${formData.member_id}/${Date.now()}.pdf`
        : URL.createObjectURL(formData.file)

      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = {
        member_id: formData.member_id,
        file_url: fileUrl,
        website_url: formData.upload_to_website ? fileUrl : undefined,
        notes: formData.description || formData.title
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }

      await nutritionistApi.uploadResultSheet(payload)
      toast.success("Result sheet uploaded successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        result_type: "bc",
        title: "",
        description: "",
        file: null,
        upload_to_website: false
      })
      setPreviewUrl(null)
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to upload result sheet")
    }
  }

  const handleDelete = async (resultId: string) => {
    if (!confirm("Are you sure you want to delete this result sheet?")) return
    try {
      await nutritionistApi.deleteResultSheet(resultId)
      toast.success("Result sheet deleted successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete result sheet")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  const resultTypeLabels: any = {
    'bc': 'Body Composition',
    'nutrition': 'Nutrition Results',
    'progress': 'Progress Report'
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Result Sheet Upload</h1>
            {userLocationName && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Upload and manage result sheets to website
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Upload size={16} className="sm:w-4 sm:h-4 mr-2" />
          Upload Result Sheet
        </button>
      </div>

      {/* Upload Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Upload Result Sheet</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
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
                <label className="block text-sm font-bold text-gray-900 mb-2">Result Type *</label>
                <select
                  required
                  value={formData.result_type}
                  onChange={(e) => setFormData({...formData, result_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="bc">Body Composition</option>
                  <option value="nutrition">Nutrition Results</option>
                  <option value="progress">Progress Report</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Title *</label>
                <input
                  type="text"
                  required
                  value={formData.title}
                  onChange={(e) => setFormData({...formData, title: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Result sheet title"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">File *</label>
                <input
                  type="file"
                  required
                  accept="image/*,.pdf"
                  onChange={handleFileChange}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            {previewUrl && (
              <div className="mt-4">
                <p className="text-sm font-bold text-gray-900 mb-2">Preview:</p>
                <div className="relative w-32 h-32 rounded-lg overflow-hidden border-2 border-gray-300">
                  {formData.file?.type.startsWith('image/') ? (
                    <img src={previewUrl} alt="Preview" className="w-full h-full object-cover" />
                  ) : (
                    <div className="w-full h-full flex items-center justify-center bg-gray-100">
                      <FileText size={32} className="text-gray-600" />
                    </div>
                  )}
                </div>
              </div>
            )}
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Description</label>
              <textarea
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Result sheet description..."
              />
            </div>
            <div className="flex items-start gap-3">
              <input
                type="checkbox"
                checked={formData.upload_to_website}
                onChange={(e) => setFormData({...formData, upload_to_website: e.target.checked})}
                className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
              />
              <label className="text-sm font-semibold text-white">
                Upload to website
              </label>
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Upload Result Sheet
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setPreviewUrl(null)
                }}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Result Sheets List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : resultSheets.length === 0 ? (
            <div className="text-center py-12">
              <FileText className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No result sheets</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No result sheets uploaded yet
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {resultSheets.map((result: any) => (
                <div key={result.id || result._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <FileText size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">{result.title}</h3>
                          <p className="text-sm text-white/70 font-semibold">
                            {getMemberName(result.member_id)} • {resultTypeLabels[result.result_type] || result.result_type}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm">
                        <span className="text-white/70 font-semibold">
                          {format(new Date(result.created_at), 'MMM dd, yyyy')}
                        </span>
                        {result.upload_to_website && (
                          <span className="glass-badge bg-green-500/20 text-green-400 border-green-500/30">
                            <CheckCircle size={14} className="mr-1" />
                            On Website
                          </span>
                        )}
                      </div>
                      {result.description && (
                        <p className="mt-2 text-sm text-white/70 font-semibold">{result.description}</p>
                      )}
                      {result.file_url && (
                        <a
                          href={result.file_url}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="mt-2 inline-flex items-center gap-1 text-sm text-[#87CEEB] font-semibold hover:underline"
                        >
                          <Image size={14} />
                          View File
                        </a>
                      )}
                    </div>
                    <div className="ml-4 flex-shrink-0">
                      <button
                        onClick={() => handleDelete(result.id || result._id)}
                        className="btn-glass-danger text-xs font-bold px-4 py-2"
                      >
                        <X size={14} className="mr-1" />
                        Delete
                      </button>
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

