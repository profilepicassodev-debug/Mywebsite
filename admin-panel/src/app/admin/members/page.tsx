'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { membersApi } from '@/lib/services/api.service';
import { useLocation } from '@/contexts/LocationContext';
import { Button } from '@/components/ui/button';
import { Search, UserPlus, Filter, MoreHorizontal, User, Mail, Phone, Eye, Download, FileDown, Edit, Trash2, X } from 'lucide-react';
import { Badge } from '@/components/ui/badge';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { format } from 'date-fns';

export interface Member {
  id: string;
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  membershipType: string;
  joinDate: string;
  status: 'active' | 'inactive' | 'frozen';
  lastVisit?: string;
  totalVisits?: number;
}

export default function MembersPage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const { selectedLocation, isSuperAdmin } = useLocation();
  const [members, setMembers] = useState<Member[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterStatus, setFilterStatus] = useState('all');
  const [editingMember, setEditingMember] = useState<Member | null>(null);
  const [showEditModal, setShowEditModal] = useState(false);
  const [deletingMemberId, setDeletingMemberId] = useState<string | null>(null);

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push('/login');
      return;
    }
    fetchMembers();
  }, [session, status, router, searchTerm, filterStatus, selectedLocation]);

  const fetchMembers = async () => {
    setIsLoading(true);
    try {
      // Get location_id: For location admins, use session location_id; for superadmins, use selectedLocation
      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      
      // Build params object
      const params: any = {
        search: searchTerm || undefined,
        status: filterStatus !== 'all' ? filterStatus : undefined,
      };
      
      // Add location_id if we have one (for both superadmin and location admin)
      if (locationId) {
        params.location_id = locationId;
      }
      
      const response = await membersApi.getAll(params);
      
      // Transform API response to match Member interface
      let membersData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : []);
      
      // Filter by location on client side as fallback if API doesn't filter
      // For location admins, always filter by their location_id from session
      if (!isSuperAdmin && userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId);
      } else if (isSuperAdmin && locationId) {
        membersData = membersData.filter((m: any) => m.location_id === locationId);
      }
      
      setMembers(membersData.map((member: any) => ({
        id: member.id || member._id,
        firstName: member.first_name || member.firstName,
        lastName: member.last_name || member.lastName,
        email: member.email,
        phone: member.phone || member.phone_number,
        membershipType: member.membership_type || member.membershipType || member.membership_plan?.name,
        joinDate: member.join_date || member.joinDate || member.created_at,
        status: member.status || 'active',
        lastVisit: member.last_visit || member.lastVisit,
        totalVisits: member.total_visits || member.totalVisits || 0,
      })));
    } catch (error: any) {
      console.error('Error fetching members:', error);
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view members.');
      } else {
      toast.error(error?.response?.data?.message || 'Failed to fetch members');
      }
      setMembers([]);
    } finally {
      setIsLoading(false);
    }
  }

  const filteredMembers = members.filter((member) => {
    const matchesSearch = 
      member.firstName?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member.lastName?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member.email?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member.phone?.includes(searchTerm);

    const matchesStatus = filterStatus === 'all' || member.status === filterStatus;
    
    return matchesSearch && matchesStatus;
  });

  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'active':
        return (
          <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-green-100/80 border-2 border-green-300/50 text-green-700 font-black text-xs">
            <div className="h-2 w-2 rounded-full bg-green-600"></div>
            Active
          </span>
        );
      case 'inactive':
        return (
          <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-gray-100/80 border-2 border-gray-300/50 text-gray-700 font-black text-xs">
            <div className="h-2 w-2 rounded-full bg-gray-500"></div>
            Inactive
          </span>
        );
      case 'frozen':
        return (
          <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-blue-100/80 border-2 border-blue-300/50 text-blue-700 font-black text-xs">
            <div className="h-2 w-2 rounded-full bg-blue-600"></div>
            Frozen
          </span>
        );
      default:
        return (
          <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-gray-100/80 border-2 border-gray-300/50 text-gray-700 font-black text-xs">
            {status}
          </span>
        );
    }
  };

  const getMembershipBadge = (type: string) => {
    const typeLower = (type || '').toLowerCase();
    switch (typeLower) {
      case 'premium':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-purple-100/80 border-2 border-purple-300/50 text-purple-700 font-black text-xs">
            Premium
          </span>
        );
      case 'vip':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-yellow-100/80 border-2 border-yellow-300/50 text-yellow-700 font-black text-xs">
            VIP
          </span>
        );
      default:
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-gray-100/80 border-2 border-gray-300/50 text-gray-700 font-black text-xs capitalize">
            {type || 'Standard'}
          </span>
        );
    }
  };

  const handleEdit = (member: Member) => {
    setEditingMember(member);
    setShowEditModal(true);
  };

  const handleDelete = async (memberId: string) => {
    if (!window.confirm('Are you sure you want to delete this member? This action cannot be undone.')) {
      return;
    }

    try {
      setDeletingMemberId(memberId);
      await membersApi.delete(memberId);
      toast.success('Member deleted successfully');
      setMembers(members.filter(m => m.id !== memberId));
    } catch (error: any) {
      console.error('Error deleting member:', error);
      toast.error(error?.response?.data?.message || 'Failed to delete member');
    } finally {
      setDeletingMemberId(null);
    }
  };

  const handleEditSave = async (updatedMember: Member) => {
    try {
      setIsLoading(true);
      // Map frontend format to backend format
      const payload: any = {
        first_name: updatedMember.firstName,
        last_name: updatedMember.lastName,
        email: updatedMember.email,
        phone: updatedMember.phone,
        membership_type: updatedMember.membershipType,
        status: updatedMember.status,
      };

      await membersApi.update(updatedMember.id, payload);
      toast.success('Member updated successfully');
      setMembers(members.map(m => m.id === updatedMember.id ? updatedMember : m));
      setShowEditModal(false);
      setEditingMember(null);
    } catch (error: any) {
      console.error('Error updating member:', error);
      toast.error(error?.response?.data?.message || 'Failed to update member');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="space-y-6 p-6 animate-fade-in-up min-h-screen">
      {/* Header Section */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="relative">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-30"></div>
          <div className="relative z-10">
            <div className="flex items-center gap-3 mb-2">
              <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
                <User className="h-5 w-5 text-white" />
              </div>
              <div>
                <h1 className="text-3xl font-black text-gray-900 tracking-tight">Members</h1>
                {(session?.user as any)?.location_name && (
                  <p className="text-sm text-gray-600 font-semibold mt-1">
                    Location: {(session?.user as any)?.location_name}
                  </p>
                )}
              </div>
            </div>
            <p className="text-base text-gray-600 font-semibold">
              Manage your gym members and their memberships
            </p>
          </div>
        </div>
        <button 
          onClick={() => router.push('/admin/members/new')}
          className="btn-glass-primary flex items-center"
        >
          <UserPlus className="h-5 w-5 mr-2" />
          Add Member
        </button>
      </div>

      {/* Main Content Card */}
      <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 relative overflow-hidden">
        {/* Gradient orb background */}
        <div className="absolute top-0 right-0 w-40 h-40 gradient-orb-purple opacity-20"></div>

        {/* Search and Filters Section */}
        <div className="relative z-10 flex flex-col lg:flex-row justify-between items-start lg:items-center mb-6 gap-4">
          {/* Search Input */}
          <div className="relative w-full lg:w-80 group">
            <div className="absolute left-4 top-1/2 -translate-y-1/2 z-10">
              <Search className="h-5 w-5 text-gray-400 group-focus-within:text-[#87CEEB] transition-colors" />
            </div>
            <input
              type="search"
              id="member-search"
              name="member-search"
              placeholder="Search members..."
              className="w-full pl-12 pr-4 h-12 rounded-xl glass-input border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium transition-all"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          {/* Filters and Actions */}
          <div className="flex items-center gap-3 w-full lg:w-auto flex-wrap">
            <select
              className="h-12 px-4 rounded-xl glass-input border-2 border-white/60 focus:border-[#87CEEB]/60 font-bold text-gray-900 transition-all"
              value={filterStatus}
              onChange={(e) => setFilterStatus(e.target.value)}
            >
              <option value="all">All Status</option>
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
              <option value="frozen">Frozen</option>
            </select>
            <button className="glass-card-subtle flex items-center px-4 py-3 rounded-xl border-2 border-gray-100/50 hover:border-[#87CEEB]/50 transition-all font-bold text-sm hover:scale-105">
              <Filter className="h-4 w-4 mr-2" />
              More Filters
            </button>
            <button className="glass-card-subtle flex items-center px-4 py-3 rounded-xl border-2 border-gray-100/50 hover:border-[#87CEEB]/50 transition-all font-bold text-sm hover:scale-105">
              <Download className="h-4 w-4 mr-2" />
              Export
            </button>
          </div>
        </div>

        {/* Table Section */}
        <div className="relative z-10 rounded-2xl border-2 border-white/40 overflow-hidden glass-card-subtle">
          <Table>
            <TableHeader>
              <TableRow className="bg-gradient-to-r from-gray-50/80 to-gray-100/80 border-b-2 border-gray-200/50">
                <TableHead className="font-black text-gray-900 py-4">Name</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Email</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Phone</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Membership</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Status</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Join Date</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {isLoading ? (
                <TableRow>
                  <TableCell colSpan={7} className="text-center py-16">
                    <div className="flex flex-col items-center justify-center">
                      <div className="h-16 w-16 rounded-2xl glass-card-subtle flex items-center justify-center mb-4 border-2 border-gray-200/50">
                        <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-[#87CEEB]"></div>
                      </div>
                      <p className="text-gray-600 font-bold">Loading members...</p>
                    </div>
                  </TableCell>
                </TableRow>
              ) : filteredMembers.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={7} className="text-center py-16">
                    <div className="flex flex-col items-center justify-center">
                      <div className="h-20 w-20 rounded-2xl glass-card-subtle flex items-center justify-center mb-6 border-2 border-gray-200/50">
                        <User className="h-10 w-10 text-gray-400" />
                      </div>
                      <p className="text-gray-600 font-black text-lg mb-2">No members found</p>
                      <p className="text-sm text-gray-500 font-medium mb-4">Try adjusting your search or filters</p>
                      <button
                        onClick={() => router.push('/admin/members/new')}
                        className="btn-glass-primary flex items-center"
                      >
                        <UserPlus className="h-4 w-4 mr-2" />
                        Add First Member
                      </button>
                    </div>
                  </TableCell>
                </TableRow>
              ) : (
                filteredMembers.map((member) => (
                  <TableRow 
                    key={member.id} 
                    className="hover:bg-white/40 transition-all duration-200 border-b border-gray-100/50 group"
                  >
                    <TableCell className="py-4">
                      <div className="flex items-center gap-3">
                        <div className="h-12 w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center text-white font-black text-sm shadow-lg group-hover:scale-110 transition-transform">
                          {member.firstName?.[0]}{member.lastName?.[0]}
                        </div>
                        <div>
                          <p className="font-black text-gray-900">{member.firstName} {member.lastName}</p>
                          {member.email && (
                            <p className="text-xs text-gray-500 font-medium mt-0.5">{member.email}</p>
                          )}
                        </div>
                      </div>
                    </TableCell>
                    <TableCell className="py-4">
                      <div className="flex items-center gap-2">
                        <Mail className="h-4 w-4 text-gray-400" />
                        <span className="text-gray-700 font-semibold">{member.email || 'N/A'}</span>
                      </div>
                    </TableCell>
                    <TableCell className="py-4">
                      <div className="flex items-center gap-2">
                        <Phone className="h-4 w-4 text-gray-400" />
                        <span className="text-gray-700 font-semibold">{member.phone}</span>
                      </div>
                    </TableCell>
                    <TableCell className="py-4">{getMembershipBadge(member.membershipType)}</TableCell>
                    <TableCell className="py-4">{getStatusBadge(member.status)}</TableCell>
                    <TableCell className="py-4">
                      <span className="text-gray-700 font-semibold">
                        {member.joinDate ? format(new Date(member.joinDate), 'MMM dd, yyyy') : 'N/A'}
                      </span>
                    </TableCell>
                    <TableCell className="py-4">
                      <div className="flex items-center gap-2">
                        <Link
                          href={`/admin/members/${member.id}`}
                          className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-[#87CEEB]/50 hover:bg-[#87CEEB]/10 transition-all inline-flex items-center group/btn"
                          title="View Details"
                        >
                          <Eye className="h-4 w-4 text-gray-600 group-hover/btn:text-[#87CEEB] transition-colors" />
                        </Link>
                        <button
                          onClick={() => handleEdit(member)}
                          className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-blue-500/50 hover:bg-blue-50/50 transition-all inline-flex items-center group/btn"
                          title="Edit Member"
                        >
                          <Edit className="h-4 w-4 text-gray-600 group-hover/btn:text-blue-600 transition-colors" />
                        </button>
                        <button
                          onClick={() => handleDelete(member.id)}
                          disabled={deletingMemberId === member.id}
                          className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-red-500/50 hover:bg-red-50/50 transition-all inline-flex items-center group/btn disabled:opacity-50 disabled:cursor-not-allowed"
                          title="Delete Member"
                        >
                          <Trash2 className="h-4 w-4 text-gray-600 group-hover/btn:text-red-600 transition-colors" />
                        </button>
                      </div>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </div>
      </div>

      {/* Edit Member Modal */}
      {showEditModal && editingMember && (
        <EditMemberModal
          member={editingMember}
          onClose={() => {
            setShowEditModal(false);
            setEditingMember(null);
          }}
          onSave={handleEditSave}
        />
      )}
    </div>
  );
}

// Edit Member Modal Component
function EditMemberModal({ member, onClose, onSave }: { member: Member; onClose: () => void; onSave: (member: Member) => void }) {
  const [formData, setFormData] = useState<Member>(member);
  const [isSaving, setIsSaving] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsSaving(true);
    try {
      await onSave(formData);
    } finally {
      setIsSaving(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-black/50 backdrop-blur-sm flex items-center justify-center z-50 p-4">
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 w-full max-w-2xl max-h-[90vh] overflow-y-auto">
        <div className="p-6">
          <div className="flex items-center justify-between mb-6">
            <div>
              <h2 className="text-2xl font-black text-gray-900">Edit Member</h2>
              <p className="text-sm text-gray-600 font-semibold mt-1">Update member information</p>
            </div>
            <button
              onClick={onClose}
              className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-red-500/50 hover:bg-red-50/50 transition-all"
            >
              <X className="h-5 w-5 text-gray-600" />
            </button>
          </div>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">First Name</label>
                <input
                  type="text"
                  value={formData.firstName}
                  onChange={(e) => setFormData({ ...formData, firstName: e.target.value })}
                  className="glass-input w-full h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium"
                  required
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Last Name</label>
                <input
                  type="text"
                  value={formData.lastName}
                  onChange={(e) => setFormData({ ...formData, lastName: e.target.value })}
                  className="glass-input w-full h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium"
                  required
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Email</label>
                <input
                  type="email"
                  value={formData.email}
                  onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                  className="glass-input w-full h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium"
                  required
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Phone</label>
                <input
                  type="tel"
                  value={formData.phone}
                  onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                  className="glass-input w-full h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium"
                  required
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Membership Type</label>
                <input
                  type="text"
                  value={formData.membershipType}
                  onChange={(e) => setFormData({ ...formData, membershipType: e.target.value })}
                  className="glass-input w-full h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Status</label>
                <select
                  value={formData.status}
                  onChange={(e) => setFormData({ ...formData, status: e.target.value as 'active' | 'inactive' | 'frozen' })}
                  className="glass-input w-full h-12 px-4 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium"
                >
                  <option value="active">Active</option>
                  <option value="inactive">Inactive</option>
                  <option value="frozen">Frozen</option>
                </select>
              </div>
            </div>

            <div className="flex items-center justify-end gap-3 pt-4 border-t border-white/20">
              <button
                type="button"
                onClick={onClose}
                className="btn-glass-premium px-6 py-3 h-12 rounded-xl font-bold"
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={isSaving}
                className="btn-glass-primary px-6 py-3 h-12 rounded-xl font-bold disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isSaving ? 'Saving...' : 'Save Changes'}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
}