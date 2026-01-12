'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { freezeApi, membersApi } from '@/lib/services/api.service';
import { useLocation } from '@/contexts/LocationContext';
import { Button } from '@/components/ui/button';
import { Search, Plus, Edit, Trash2, Download, X, Calendar } from 'lucide-react';
import { format } from 'date-fns';
import { Badge } from '@/components/ui/badge';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';

interface Freeze {
  id: string;
  member_id: string;
  member?: {
    id: string;
    first_name: string;
    last_name?: string;
    email?: string;
    phone?: string;
  };
  start_date: string;
  end_date: string;
  reason_type?: string;
  reason?: string;
  comments?: string;
  document_url?: string;
  status: string;
  approved_by?: string;
  created_at?: string;
}

export default function MembershipFreezePage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const { selectedLocation, isSuperAdmin } = useLocation();
  const [freezes, setFreezes] = useState<Freeze[]>([]);
  const [members, setMembers] = useState<any[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [fromDate, setFromDate] = useState('');
  const [toDate, setToDate] = useState('');
  const [filterStatus, setFilterStatus] = useState('all');
  const [showModal, setShowModal] = useState(false);
  const [editingFreeze, setEditingFreeze] = useState<Freeze | null>(null);
  const [deletingFreezeId, setDeletingFreezeId] = useState<string | null>(null);

  useEffect(() => {
    if (status === "loading") return;
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk'];
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push('/login');
      return;
    }
    fetchFreezes();
    fetchMembers();
  }, [session, status, router, selectedLocation, fromDate, toDate, filterStatus]);

  const fetchFreezes = async () => {
    setIsLoading(true);
    try {
      const params: any = {};
      if (fromDate) params.from_date = fromDate;
      if (toDate) params.to_date = toDate;
      if (filterStatus !== 'all') params.status = filterStatus;
      
      const data = await freezeApi.getAll(params);
      setFreezes(Array.isArray(data) ? data : []);
    } catch (error: any) {
      console.error('Error fetching freezes:', error);
      toast.error('Failed to fetch membership freezes');
      setFreezes([]);
    } finally {
      setIsLoading(false);
    }
  };

  const fetchMembers = async () => {
    try {
      const response = await membersApi.getAll({ limit: 5000, page: 1 });
      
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
      
      setMembers(membersData);
    } catch (error: any) {
      console.error('Error fetching members:', error);
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Are you sure you want to delete this freeze request?')) return;
    
    try {
      await freezeApi.delete(id);
      toast.success('Freeze request deleted successfully');
      fetchFreezes();
    } catch (error: any) {
      console.error('Error deleting freeze:', error);
      toast.error('Failed to delete freeze request');
    } finally {
      setDeletingFreezeId(null);
    }
  };

  const handleApprove = async (id: string) => {
    try {
      await freezeApi.approve(id);
      toast.success('Freeze request approved');
      fetchFreezes();
    } catch (error: any) {
      console.error('Error approving freeze:', error);
      toast.error('Failed to approve freeze request');
    }
  };

  const filteredFreezes = freezes.filter((freeze) => {
    const member = freeze.member;
    if (!member) return false;
    
    const memberName = `${member.first_name || ''} ${member.last_name || ''}`.toLowerCase();
    const matchesSearch = !searchTerm || 
      memberName.includes(searchTerm.toLowerCase()) ||
      member.email?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member.phone?.includes(searchTerm);
    
    return matchesSearch;
  });

  const getStatusBadge = (status: string) => {
    switch (status?.toLowerCase()) {
      case 'approved':
        return (
          <span className="badge-success">
            Approved
          </span>
        );
      case 'pending':
        return (
          <span className="badge-warning">
            Pending
          </span>
        );
      case 'rejected':
        return (
          <span className="badge-error">
            Rejected
          </span>
        );
      case 'active':
        return (
          <span className="badge-info">
            Active
          </span>
        );
      default:
        return (
          <span className="badge-glass text-gray-700">
            {status || 'Unknown'}
          </span>
        );
    }
  };

  const formatDate = (dateStr: string) => {
    if (!dateStr) return '--';
    try {
      return format(new Date(dateStr), 'dd-MM-yyyy');
    } catch {
      return dateStr;
    }
  };

  const formatPeriod = (start: string, end: string) => {
    return `${formatDate(start)} To ${formatDate(end)}`;
  };

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 gradient-mesh min-h-screen">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 glass-card-strong p-4 sm:p-6 rounded-lg sm:rounded-2xl">
        <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <div className="h-10 w-10 sm:h-12 sm:w-12 rounded-lg sm:rounded-xl bg-gradient-to-br from-blue-500 to-purple-600 flex items-center justify-center shadow-lg flex-shrink-0">
            <span className="text-white text-xl sm:text-2xl">🧊</span>
          </div>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Membership Freezing</h1>
            <p className="text-xs sm:text-sm text-gray-600 font-medium mt-1">Manage membership freeze requests</p>
          </div>
        </div>
        <button
          onClick={() => {
            setEditingFreeze(null);
            setShowModal(true);
          }}
          className="btn-glass-primary flex items-center justify-center gap-2 text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 sm:h-5 sm:w-5" />
          Add New
        </button>
      </div>

      {/* Filters */}
      <div className="glass-card-premium flex flex-wrap items-center gap-4 p-6 rounded-2xl">
        <div className="flex-1 min-w-[200px]">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 h-4 w-4" />
            <input
              id="freeze-search"
              name="freeze-search"
              type="text"
              placeholder="Search by name"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl"
            />
          </div>
        </div>
        <div className="flex items-center gap-2">
          <Calendar className="h-4 w-4 text-gray-400" />
          <input
            id="freeze-from-date"
            name="freeze-from-date"
            type="date"
            value={fromDate}
            onChange={(e) => setFromDate(e.target.value)}
            className="glass-input px-4 py-2.5 rounded-xl"
            placeholder="From Date"
          />
        </div>
        <div className="flex items-center gap-2">
          <Calendar className="h-4 w-4 text-gray-400" />
          <input
            id="freeze-to-date"
            name="freeze-to-date"
            type="date"
            value={toDate}
            onChange={(e) => setToDate(e.target.value)}
            className="glass-input px-4 py-2.5 rounded-xl"
            placeholder="To Date"
          />
        </div>
        <select
          id="freeze-filter-status"
          name="freeze-filter-status"
          value={filterStatus}
          onChange={(e) => setFilterStatus(e.target.value)}
          className="glass-input px-4 py-2.5 rounded-xl font-medium"
        >
          <option value="all">All</option>
          <option value="pending">Pending</option>
          <option value="approved">Approved</option>
          <option value="rejected">Rejected</option>
          <option value="active">Active</option>
        </select>
      </div>

      {/* Table */}
      <div className="glass-card-strong rounded-2xl overflow-hidden shadow-xl">
        <Table>
          <TableHeader>
            <TableRow className="bg-gradient-to-r from-blue-50 to-purple-50">
              <TableHead className="font-bold">#</TableHead>
              <TableHead className="font-bold">Member Name</TableHead>
              <TableHead className="font-bold">Reason</TableHead>
              <TableHead className="font-bold">Period</TableHead>
              <TableHead className="font-bold">Status</TableHead>
              <TableHead className="font-bold text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {isLoading ? (
              <TableRow>
                <TableCell colSpan={6} className="text-center py-8">
                  Loading...
                </TableCell>
              </TableRow>
            ) : filteredFreezes.length === 0 ? (
              <TableRow>
                <TableCell colSpan={6} className="text-center py-8 text-gray-500">
                  No freeze requests found
                </TableCell>
              </TableRow>
            ) : (
              filteredFreezes.map((freeze, index) => {
                const member = freeze.member;
                return (
                  <TableRow key={freeze.id}>
                    <TableCell>{index + 1}</TableCell>
                    <TableCell>
                      <div>
                        <div className="font-medium">
                          {member ? `${member.first_name || ''} ${member.last_name || ''}`.trim() : 'Unknown Member'}
                        </div>
                        {member?.phone && (
                          <div className="text-sm text-gray-500">{member.phone}</div>
                        )}
                        {member?.email && (
                          <div className="text-sm text-gray-500">{member.email}</div>
                        )}
                      </div>
                    </TableCell>
                    <TableCell>
                      <div>
                        {freeze.reason_type && (
                          <div className="font-medium">{freeze.reason_type}</div>
                        )}
                        {freeze.reason && (
                          <div className="text-sm text-gray-600">{freeze.reason}</div>
                        )}
                      </div>
                    </TableCell>
                    <TableCell>{formatPeriod(freeze.start_date, freeze.end_date)}</TableCell>
                    <TableCell>{getStatusBadge(freeze.status)}</TableCell>
                    <TableCell className="text-right">
                      <div className="flex items-center justify-end gap-2">
                        {freeze.status === 'pending' && (
                          <button
                            onClick={() => handleApprove(freeze.id)}
                            className="btn-glass-secondary text-green-700 border-green-300 hover:bg-green-50 hover:text-green-900 hover:border-green-400 px-4 py-2 text-sm font-semibold"
                          >
                            Approve
                          </button>
                        )}
                        <button
                          onClick={() => {
                            setEditingFreeze(freeze);
                            setShowModal(true);
                          }}
                          className="btn-glass text-blue-600 border-blue-300 hover:bg-blue-50 hover:border-blue-400 p-2"
                        >
                          <Edit className="h-4 w-4" />
                        </button>
                        <button
                          onClick={() => handleDelete(freeze.id)}
                          className="btn-glass text-red-600 border-red-300 hover:bg-red-50 hover:border-red-400 p-2"
                          disabled={deletingFreezeId === freeze.id}
                        >
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </div>
                    </TableCell>
                  </TableRow>
                );
              })
            )}
          </TableBody>
        </Table>
      </div>

      {/* Add/Edit Modal */}
      {showModal && (
        <FreezeModal
          freeze={editingFreeze}
          members={members}
          onClose={() => {
            setShowModal(false);
            setEditingFreeze(null);
          }}
          onSave={() => {
            fetchFreezes();
            setShowModal(false);
            setEditingFreeze(null);
          }}
        />
      )}
    </div>
  );
}

// Freeze Modal Component
function FreezeModal({
  freeze,
  members,
  onClose,
  onSave,
}: {
  freeze: Freeze | null;
  members: any[];
  onClose: () => void;
  onSave: () => void;
}) {
  const [formData, setFormData] = useState({
    member_id: freeze?.member_id || '',
    start_date: freeze?.start_date ? format(new Date(freeze.start_date), 'yyyy-MM-dd') : '',
    end_date: freeze?.end_date ? format(new Date(freeze.end_date), 'yyyy-MM-dd') : '',
    reason_type: freeze?.reason_type || '',
    reason: freeze?.reason || '',
    comments: freeze?.comments || '',
    document_url: freeze?.document_url || '',
  });
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!formData.member_id || !formData.start_date || !formData.end_date) {
      toast.error('Please fill in all required fields');
      return;
    }

    setIsSubmitting(true);
    try {
      if (freeze) {
        await freezeApi.update(freeze.id, formData);
        toast.success('Freeze request updated successfully');
      } else {
        await freezeApi.create(formData);
        toast.success('Freeze request created successfully');
      }
      onSave();
    } catch (error: any) {
      console.error('Error saving freeze:', error);
      toast.error(error?.response?.data?.detail || 'Failed to save freeze request');
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleFileSelect = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setSelectedFile(file);
      // In a real implementation, you would upload the file to storage and get the URL
      // For now, we'll just store the file name
      toast.info('File upload functionality needs to be implemented with storage service');
    }
  };

  return (
    <div className="fixed inset-0 bg-black/50 backdrop-blur-sm flex items-center justify-center z-50 p-4">
      <div className="glass-card-strong rounded-2xl max-w-2xl w-full max-h-[90vh] overflow-y-auto shadow-2xl">
        <div className="sticky top-0 glass-card-strong border-b border-gray-200/50 p-6 flex items-center justify-between rounded-t-2xl">
          <h2 className="text-xl font-bold text-blue-600">
            {freeze ? 'Edit Freezing Member' : 'Add Freezing Member'}
          </h2>
          <Button variant="ghost" size="sm" onClick={onClose}>
            <X className="h-4 w-4" />
          </Button>
        </div>

        <form onSubmit={handleSubmit} className="p-6 space-y-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Member <span className="text-red-500">*</span>
            </label>
            <select
              id="freeze-member"
              name="freeze-member"
              value={formData.member_id}
              onChange={(e) => setFormData({ ...formData, member_id: e.target.value })}
              className="glass-input w-full px-4 py-2.5 rounded-xl"
              required
              disabled={!!freeze}
            >
              <option value="">Select Member</option>
              {members.map((member) => (
                <option key={member.id} value={member.id}>
                  {member.first_name} {member.last_name} - {member.phone}
                </option>
              ))}
            </select>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Start Date <span className="text-red-500">*</span>
              </label>
              <input
                id="freeze-start-date"
                name="freeze-start-date"
                type="date"
                value={formData.start_date}
                onChange={(e) => setFormData({ ...formData, start_date: e.target.value })}
                className="glass-input w-full px-4 py-2.5 rounded-xl"
                required
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                End Date <span className="text-red-500">*</span>
              </label>
              <input
                id="freeze-end-date"
                name="freeze-end-date"
                type="date"
                value={formData.end_date}
                onChange={(e) => setFormData({ ...formData, end_date: e.target.value })}
                className="glass-input w-full px-4 py-2.5 rounded-xl"
                required
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Reason
            </label>
            <select
              id="freeze-reason-type"
              name="freeze-reason-type"
              value={formData.reason_type}
              onChange={(e) => setFormData({ ...formData, reason_type: e.target.value })}
              className="glass-input w-full px-4 py-2.5 rounded-xl"
            >
              <option value="">Select Reason</option>
              <option value="Medical Reason">Medical Reason</option>
              <option value="Religious Rituals">Religious Rituals</option>
              <option value="Owner's Request">Owner's Request</option>
              <option value="Other">Other</option>
            </select>
          </div>

          {formData.reason_type && (
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                {formData.reason_type === 'Other' ? 'Details' : 'Sub-reason'}
              </label>
              <input
                id="freeze-reason"
                name="freeze-reason"
                type="text"
                value={formData.reason}
                onChange={(e) => setFormData({ ...formData, reason: e.target.value })}
                placeholder={formData.reason_type === 'Medical Reason' ? 'e.g., Having Fracture' : 'Enter details'}
                className="glass-input w-full px-4 py-2.5 rounded-xl"
              />
            </div>
          )}

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Upload Document
            </label>
            <div className="flex items-center gap-2">
              <input
                id="document-upload"
                name="document-upload"
                type="file"
                onChange={handleFileSelect}
                accept=".pdf,.jpg,.jpeg,.png"
                className="hidden"
              />
              <label
                htmlFor="document-upload"
                className="px-4 py-2 border border-blue-500 text-blue-600 rounded-lg cursor-pointer hover:bg-blue-50"
              >
                Browse
              </label>
              {selectedFile && (
                <span className="text-sm text-gray-600">{selectedFile.name}</span>
              )}
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Comments
            </label>
            <textarea
              id="freeze-comments"
              name="freeze-comments"
              value={formData.comments}
              onChange={(e) => setFormData({ ...formData, comments: e.target.value })}
              rows={4}
              className="glass-input w-full px-4 py-2.5 rounded-xl"
              placeholder="Enter any additional comments..."
            />
          </div>

          <div className="flex justify-end gap-3 pt-4 border-t">
            <button type="button" onClick={onClose} className="btn-glass-secondary">
              Cancel
            </button>
            <button type="submit" disabled={isSubmitting} className="btn-glass-primary">
              {isSubmitting ? 'Saving...' : 'Save'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}

