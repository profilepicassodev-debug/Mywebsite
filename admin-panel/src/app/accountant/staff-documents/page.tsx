"use client"

import { useEffect, useMemo, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { employeesApi, staffApi } from "@/lib/services/api.service"
import { FileText, Search, Upload, CheckCircle2, XCircle, Trash2, ExternalLink } from "lucide-react"

type Employee = {
  id: string
  name?: string
  full_name?: string
  email?: string
  role?: string
  location_id?: string
}

type EmployeeDocument = {
  id: string
  employee_id: string
  document_type?: string
  document_name?: string
  document_url?: string
  mime_type?: string
  file_size?: number
  verified?: boolean
  created_at?: string
  notes?: string
}

export default function StaffDocumentsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  const [employees, setEmployees] = useState<Employee[]>([])
  const [loadingEmployees, setLoadingEmployees] = useState(true)

  const [selectedEmployeeId, setSelectedEmployeeId] = useState<string>("")
  const [documents, setDocuments] = useState<EmployeeDocument[]>([])
  const [loadingDocs, setLoadingDocs] = useState(false)

  const [search, setSearch] = useState("")

  // Upload form
  const [uploadType, setUploadType] = useState("aadhar")
  const [uploadName, setUploadName] = useState("")
  const [uploadNotes, setUploadNotes] = useState("")
  const [uploadFile, setUploadFile] = useState<File | null>(null)
  const [uploading, setUploading] = useState(false)

  const allowedRoles = ["accountant", "manager", "admin", "super_admin", "superadmin", "super-admin"]

  const userLocationId = (session?.user as any)?.location_id || undefined

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || "")) {
      router.push("/login")
      return
    }
    fetchEmployees()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchEmployees = async () => {
    try {
      setLoadingEmployees(true)
      const res = await staffApi.getAll({ ...(userLocationId ? { location_id: userLocationId } : {}) })
      const list = Array.isArray(res?.data) ? res.data : Array.isArray((res as any)?.data?.data) ? (res as any).data.data : []
      setEmployees(list)
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load staff list")
      setEmployees([])
    } finally {
      setLoadingEmployees(false)
    }
  }

  const filteredEmployees = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return employees
    return employees.filter((e) => {
      const name = (e.name || e.full_name || "").toLowerCase()
      const email = (e.email || "").toLowerCase()
      const role = (e.role || "").toLowerCase()
      return name.includes(q) || email.includes(q) || role.includes(q)
    })
  }, [employees, search])

  const fetchDocuments = async (employeeId: string) => {
    try {
      setLoadingDocs(true)
      const res = await employeesApi.getDocuments(employeeId)
      const docs = Array.isArray(res?.data?.documents) ? res.data.documents : Array.isArray(res?.data) ? res.data : []
      setDocuments(docs)
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load documents")
      setDocuments([])
    } finally {
      setLoadingDocs(false)
    }
  }

  const onSelectEmployee = (id: string) => {
    setSelectedEmployeeId(id)
    setDocuments([])
    setUploadFile(null)
    setUploadName("")
    setUploadNotes("")
    if (id) fetchDocuments(id)
  }

  const onUpload = async () => {
    if (!selectedEmployeeId) {
      toast.warning("Select an employee first")
      return
    }
    if (!uploadFile) {
      toast.warning("Choose a file to upload")
      return
    }
    if (!uploadName.trim()) {
      toast.warning("Enter document name")
      return
    }

    try {
      setUploading(true)
      await employeesApi.uploadDocument(selectedEmployeeId, {
        document_type: uploadType,
        document_name: uploadName.trim(),
        file: uploadFile,
        notes: uploadNotes.trim() || undefined,
      })
      toast.success("Document uploaded")
      setUploadFile(null)
      setUploadName("")
      setUploadNotes("")
      await fetchDocuments(selectedEmployeeId)
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Upload failed")
    } finally {
      setUploading(false)
    }
  }

  const toggleVerify = async (doc: EmployeeDocument) => {
    try {
      const next = !doc.verified
      await employeesApi.verifyDocument(doc.id, next)
      setDocuments((prev) => prev.map((d) => (d.id === doc.id ? { ...d, verified: next } : d)))
      toast.success(next ? "Marked as verified" : "Marked as unverified")
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to update verification")
    }
  }

  const deleteDoc = async (doc: EmployeeDocument) => {
    if (!confirm("Delete this document?")) return
    try {
      await employeesApi.deleteDocument(doc.id)
      setDocuments((prev) => prev.filter((d) => d.id !== doc.id))
      toast.success("Document deleted")
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to delete document")
    }
  }

  const selectedEmployee = employees.find((e) => e.id === selectedEmployeeId)
  const selectedName = selectedEmployee ? (selectedEmployee.name || selectedEmployee.full_name || selectedEmployee.email || "Employee") : ""

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Staff Documents
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            View and upload staff documents (Aadhar/PAN/Certificates/etc.)
          </p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-3 sm:gap-4 lg:gap-6">
        {/* Left: employee picker */}
        <div className="glass-card-premium p-4 sm:p-6">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg sm:text-xl font-black text-gray-900">Employees</h2>
            <button
              onClick={fetchEmployees}
              className="text-xs font-bold px-3 py-2 rounded-xl bg-white/70 border border-white/30 hover:bg-white transition-colors"
              type="button"
            >
              Refresh
            </button>
          </div>

          <div className="relative mb-4">
            <Search className="h-4 w-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search name / email / role..."
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>

          {loadingEmployees ? (
            <div className="flex justify-center py-8">
              <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue" />
            </div>
          ) : filteredEmployees.length === 0 ? (
            <div className="text-center py-8 text-sm text-gray-600 font-semibold">No employees found</div>
          ) : (
            <div className="space-y-2 max-h-[520px] overflow-y-auto pr-1">
              {filteredEmployees.map((e) => {
                const isActive = e.id === selectedEmployeeId
                const label = e.name || e.full_name || e.email || "Employee"
                return (
                  <button
                    key={e.id}
                    type="button"
                    onClick={() => onSelectEmployee(e.id)}
                    className={`w-full text-left p-3 rounded-2xl border transition-all ${
                      isActive
                        ? "bg-brand-light-blue/15 border-brand-light-blue/40"
                        : "bg-white/60 border-white/30 hover:bg-white"
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2">
                      <div className="min-w-0">
                        <p className="font-black text-sm text-gray-900 truncate">{label}</p>
                        <p className="text-xs text-gray-600 font-semibold truncate capitalize">{(e.role || "").replace("_", " ")}</p>
                      </div>
                    </div>
                  </button>
                )
              })}
            </div>
          )}
        </div>

        {/* Right: documents + upload */}
        <div className="lg:col-span-2 space-y-4 sm:space-y-6">
          <div className="glass-card-premium p-4 sm:p-6">
            <div className="flex items-center justify-between gap-3 mb-4">
              <div className="flex items-center gap-3 min-w-0">
                <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)", border: "1px solid #87CEEB30" }}>
                  <FileText className="h-5 w-5 text-brand-light-blue" />
                </div>
                <div className="min-w-0">
                  <h2 className="text-lg sm:text-xl font-black text-gray-900 truncate">
                    {selectedEmployeeId ? `Documents: ${selectedName}` : "Documents"}
                  </h2>
                  <p className="text-xs sm:text-sm text-gray-600 font-semibold">
                    {selectedEmployeeId ? `${documents.length} document(s)` : "Select an employee to view documents"}
                  </p>
                </div>
              </div>
              {selectedEmployeeId && (
                <button
                  onClick={() => fetchDocuments(selectedEmployeeId)}
                  className="text-xs font-bold px-3 py-2 rounded-xl bg-white/70 border border-white/30 hover:bg-white transition-colors"
                  type="button"
                >
                  Refresh
                </button>
              )}
            </div>

            {!selectedEmployeeId ? (
              <div className="text-center py-10 text-sm text-gray-600 font-semibold">
                Select an employee to view/upload documents.
              </div>
            ) : loadingDocs ? (
              <div className="flex justify-center py-10">
                <div className="animate-spin rounded-full h-10 w-10 border-t-2 border-b-2 border-brand-light-blue" />
              </div>
            ) : documents.length === 0 ? (
              <div className="text-center py-10 text-sm text-gray-600 font-semibold">
                No documents uploaded yet.
              </div>
            ) : (
              <div className="overflow-x-auto">
                <table className="min-w-full text-sm">
                  <thead>
                    <tr className="text-left text-xs uppercase tracking-wider text-gray-600">
                      <th className="py-3 pr-3">Type</th>
                      <th className="py-3 pr-3">Name</th>
                      <th className="py-3 pr-3">Status</th>
                      <th className="py-3 pr-3">Uploaded</th>
                      <th className="py-3 text-right">Actions</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-gray-200/50">
                    {documents.map((d) => (
                      <tr key={d.id} className="hover:bg-white/40">
                        <td className="py-3 pr-3 font-bold text-gray-900 capitalize">{d.document_type || "-"}</td>
                        <td className="py-3 pr-3">
                          <div className="min-w-0">
                            <p className="font-black text-gray-900 truncate">{d.document_name || "Document"}</p>
                            {d.notes ? <p className="text-xs text-gray-600 font-semibold truncate">{d.notes}</p> : null}
                          </div>
                        </td>
                        <td className="py-3 pr-3">
                          <button
                            type="button"
                            onClick={() => toggleVerify(d)}
                            className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-black border ${
                              d.verified
                                ? "bg-green-500/15 text-green-700 border-green-500/30"
                                : "bg-gray-500/10 text-gray-700 border-gray-500/20"
                            }`}
                          >
                            {d.verified ? <CheckCircle2 className="h-4 w-4" /> : <XCircle className="h-4 w-4" />}
                            {d.verified ? "Verified" : "Unverified"}
                          </button>
                        </td>
                        <td className="py-3 pr-3 text-xs text-gray-600 font-semibold">
                          {d.created_at ? new Date(d.created_at).toLocaleString() : "-"}
                        </td>
                        <td className="py-3 text-right">
                          <div className="inline-flex items-center gap-2">
                            {d.document_url ? (
                              <a
                                href={d.document_url}
                                target="_blank"
                                rel="noreferrer"
                                className="p-2 rounded-xl bg-white/70 border border-white/30 hover:bg-white transition-colors"
                                title="Open"
                              >
                                <ExternalLink className="h-4 w-4 text-gray-700" />
                              </a>
                            ) : null}
                            <button
                              type="button"
                              onClick={() => deleteDoc(d)}
                              className="p-2 rounded-xl bg-red-500/10 border border-red-500/20 hover:bg-red-500/15 transition-colors"
                              title="Delete"
                            >
                              <Trash2 className="h-4 w-4 text-red-600" />
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>

          <div className="glass-card-premium p-4 sm:p-6">
            <div className="flex items-center gap-3 mb-4">
              <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #10B98130 0%, #10B98120 100%)", border: "1px solid #10B98130" }}>
                <Upload className="h-5 w-5 text-green-600" />
              </div>
              <div>
                <h2 className="text-lg sm:text-xl font-black text-gray-900">Upload Document</h2>
                <p className="text-xs sm:text-sm text-gray-600 font-semibold">Upload staff documents to the “documents” bucket</p>
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-xs font-black text-gray-700 mb-2">Document Type</label>
                <select
                  value={uploadType}
                  onChange={(e) => setUploadType(e.target.value)}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="aadhar">Aadhar</option>
                  <option value="pan">PAN</option>
                  <option value="certificate">Certificate</option>
                  <option value="agreement">Agreement</option>
                  <option value="photo">Photo</option>
                  <option value="other">Other</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-black text-gray-700 mb-2">Document Name</label>
                <input
                  value={uploadName}
                  onChange={(e) => setUploadName(e.target.value)}
                  placeholder="e.g., PAN Card"
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div className="md:col-span-2">
                <label className="block text-xs font-black text-gray-700 mb-2">Notes (optional)</label>
                <input
                  value={uploadNotes}
                  onChange={(e) => setUploadNotes(e.target.value)}
                  placeholder="Any notes..."
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div className="md:col-span-2">
                <label className="block text-xs font-black text-gray-700 mb-2">File</label>
                <input
                  type="file"
                  onChange={(e) => setUploadFile(e.target.files?.[0] || null)}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>

            <div className="mt-4 flex items-center justify-end gap-3">
              <button
                type="button"
                onClick={onUpload}
                disabled={!selectedEmployeeId || uploading}
                className="inline-flex items-center gap-2 px-4 py-2.5 rounded-2xl bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white font-black text-sm shadow-lg disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <Upload className="h-4 w-4" />
                {uploading ? "Uploading..." : "Upload"}
              </button>
            </div>

            {!selectedEmployeeId ? (
              <p className="mt-3 text-xs text-gray-600 font-semibold">
                Tip: Select an employee first, then upload documents.
              </p>
            ) : null}
          </div>
        </div>
      </div>
    </div>
  )
}

