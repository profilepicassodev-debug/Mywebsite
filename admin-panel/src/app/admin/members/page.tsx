'use client';

import { useEffect, useState, useCallback, useRef, useMemo } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { membersApi } from '@/lib/services/api.service';
import { useLocation } from '@/contexts/LocationContext';
import { useDebounce } from '@/hooks/useDebounce';
import { useRealtimeQuery } from '@/hooks/useRealtimeQuery';
import { Button } from '@/components/ui/button';
import { Search, UserPlus, Filter, MoreHorizontal, User, Mail, Phone, Eye, Download, FileDown, Edit, Trash2, X, ChevronLeft, ChevronRight } from 'lucide-react';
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
  const debouncedSearchTerm = useDebounce(searchTerm, 300);
  const [filterStatus, setFilterStatus] = useState('all');
  const queryClient = useQueryClient();
  const [editingMember, setEditingMember] = useState<Member | null>(null);
  const [showEditModal, setShowEditModal] = useState(false);
  const [deletingMemberId, setDeletingMemberId] = useState<string | null>(null);
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalCount, setTotalCount] = useState(0);
  const pageSize = 50;
  const fullMembersArrayRef = useRef<any[]>([]); // Store full array for client-side pagination


  // Reset to page 1 when search or filters change (but not when currentPage changes)
  useEffect(() => {
    setCurrentPage(1);
    fullMembersArrayRef.current = []; // Clear stored array when filters change
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [debouncedSearchTerm, filterStatus, selectedLocation]);

  // OLD fetchMembers - replaced by React Query above
  const _old_fetchMembers = useCallback(async () => {
    if (!session) return;
    setIsLoading(true);
    try {
      // Get location_id: For location admins, use session location_id; for superadmins, use selectedLocation
      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      
      // Build params object with pagination
      const params: any = {
        page: currentPage,
        limit: pageSize,
        search: debouncedSearchTerm || undefined,
        status: filterStatus !== 'all' ? filterStatus : undefined,
      };
      
      // Add location_id if we have one (for both superadmin and location admin)
      if (locationId) {
        params.location_id = locationId;
      }
      
      const response = await membersApi.getAll(params);
      
      // Debug logging
      console.log('🔍 [MEMBERS PAGE] API Response:', {
        status: response?.status,
        dataType: Array.isArray(response?.data) ? 'array' : typeof response?.data,
        dataLength: Array.isArray(response?.data) ? response.data.length : 'N/A',
        hasData: !!response?.data?.data,
        hasPagination: !!response?.data?.pagination,
        pagination: response?.data?.pagination,
        firstItem: Array.isArray(response?.data) ? response.data[0] : response?.data?.data?.[0],
        params: params
      });
      
      // Handle both old array format and new paginated format
      // response is the axios response object, so response.data contains the backend response
      let membersData: any[] = [];
      let paginationInfo = null;
      
      if (response && response.data) {
        // Check if it's the new paginated format: {data: [], pagination: {}}
        if (response.data.data && response.data.pagination) {
          membersData = response.data.data;
          paginationInfo = response.data.pagination;
          console.log('✅ [MEMBERS PAGE] Using paginated format:', {
            membersCount: membersData.length,
            pagination: paginationInfo
          });
        } else if (Array.isArray(response.data)) {
          // Old array format (fallback for backward compatibility)
          // Store full array for client-side pagination
          fullMembersArrayRef.current = response.data;
          const allMembers = response.data;
          
          // If we got exactly 500 items, it's likely a backend limit, not the actual total
          // We'll fetch the actual count from the API
          const isLikelyLimit = allMembers.length === 500;
          
          const startIndex = (currentPage - 1) * pageSize;
          const endIndex = startIndex + pageSize;
          membersData = allMembers.slice(startIndex, endIndex);
          console.warn('⚠️ [MEMBERS PAGE] Using old array format, applying client-side pagination:', {
            totalReceived: allMembers.length,
            showingItems: `${startIndex + 1}-${Math.min(endIndex, allMembers.length)}`,
            currentPage,
            pageSize,
            isLikelyLimit,
            note: isLikelyLimit ? 'Detected 500-item limit, will estimate higher total' : 'Using received count as total'
          });
        } else {
          console.error('❌ [MEMBERS PAGE] Unexpected response format:', response.data);
        }
      }
      
      // Map members to display format
      const membersToDisplay = membersData.map((member: any) => ({
        id: member.id || member._id,
        firstName: member.first_name || member.firstName,
        lastName: member.last_name || member.lastName,
        email: member.email,
        phone: member.phone || member.phone_number,
        membershipType: member.membership_plan || member.membership_type || member.membershipType || '',
        joinDate: member.join_date || member.joinDate || member.created_at,
        status: member.status || 'active',
        lastVisit: member.last_visit || member.lastVisit,
        totalVisits: member.total_visits || member.totalVisits || 0,
      }));
      
      setMembers(membersToDisplay);
      
      // Update pagination info
      if (paginationInfo) {
        const totalPages = paginationInfo.total_pages || 1;
        const total = paginationInfo.total || membersData.length;
        console.log('📄 [MEMBERS PAGE] Setting pagination:', {
          totalPages,
          total,
          currentPage,
          pageSize,
          membersDataLength: membersData.length
        });
        setTotalPages(totalPages);
        setTotalCount(total);
        // Only reset to page 1 if we're beyond total pages AND total pages is valid (> 0)
        // This should only happen in edge cases, not during normal pagination
        if (totalPages > 0 && currentPage > totalPages) {
          console.log('⚠️ [MEMBERS PAGE] Current page exceeds total pages, will reset on next render', {
            currentPage,
            totalPages,
            total
          });
          // Don't reset here as it can cause infinite loops - let the user navigate
        }
      } else {
        // Fallback: use full array length if available (from old array format with client-side pagination)
        const fullArrayLength = fullMembersArrayRef.current.length || 0;
        const receivedCount = fullArrayLength > 0 ? fullArrayLength : membersData.length;
        
        // Always fetch actual count from API when we don't have pagination info
        // This ensures we get the real total, not a limited subset
        let totalCount = receivedCount;
        try {
          console.log('🔢 [MEMBERS PAGE] No pagination info, fetching actual count from API...');
          const userLocationId = session?.user?.location_id || null;
          const locationId = isSuperAdmin ? selectedLocation : userLocationId;
          const countParams: any = {};
          if (locationId) {
            countParams.location_id = locationId;
          }
          const countResponse = await membersApi.getCount(countParams);
          const actualCount = countResponse?.count;
          if (actualCount !== undefined && actualCount !== null) {
            totalCount = actualCount;
            console.log('✅ [MEMBERS PAGE] Got actual count from API:', actualCount);
          } else {
            console.warn('⚠️ [MEMBERS PAGE] Count API returned invalid value, using received count:', receivedCount);
            totalCount = receivedCount;
          }
        } catch (countError) {
          console.warn('⚠️ [MEMBERS PAGE] Failed to fetch count, using received count as fallback:', countError);
          // Use received count as fallback - no artificial limits
          totalCount = receivedCount;
        }
        
        const totalPages = Math.ceil(totalCount / pageSize);
        
        console.log('📊 [MEMBERS PAGE] Fallback pagination (client-side):', {
          receivedCount,
          totalCount,
          membersDisplayed: membersData.length,
          totalPages,
          pageSize,
          currentPage,
          hasFullArray: fullArrayLength > 0,
          usingActualCount: totalCount !== receivedCount,
          willShowPagination: totalPages > 1 || receivedCount > pageSize
        });
        setTotalPages(Math.max(1, totalPages));
        setTotalCount(totalCount);
      }
      
      // Debug: Log final pagination state (after state updates)
      // Note: State won't update immediately, so log what we're setting
      const finalTotalPages = paginationInfo ? (paginationInfo.total_pages || 1) : (Math.ceil((membersData.length >= pageSize ? Math.max(membersData.length * 3, 100) : membersData.length) / pageSize));
      const finalTotalCount = paginationInfo ? (paginationInfo.total || membersData.length) : (membersData.length >= pageSize ? Math.max(membersData.length * 3, 100) : membersData.length);
      console.log('🔢 [MEMBERS PAGE] Final pagination state (setting):', {
        finalTotalPages,
        finalTotalCount,
        membersDataLength: membersData.length,
        pageSize,
        currentPage,
        willShowPaginationControls: finalTotalPages > 1 || membersData.length >= pageSize || finalTotalCount > pageSize
      });
    } catch (error: any) {
      console.error('Error fetching members:', error);
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view members.');
      } else {
      toast.error(error?.response?.data?.message || 'Failed to fetch members');
      }
      setMembers([]);
      setTotalPages(1);
      setTotalCount(0);
    } finally {
      setIsLoading(false);
    }
  }, [session, debouncedSearchTerm, filterStatus, selectedLocation, currentPage, isSuperAdmin]);

  // Get location_id for queries
  const userLocationId = session?.user?.location_id || null
  const locationId = isSuperAdmin ? selectedLocation : userLocationId

  // Real-time data fetching with React Query
  const { data: membersData, isLoading: membersLoading, error: membersError } = useRealtimeQuery<{
    members: any[];
    pagination: {
      totalPages: number;
      totalCount: number;
    };
  }>(
    ['members', currentPage, debouncedSearchTerm, filterStatus, locationId],
    async () => {
      if (!session) throw new Error('No session');
      
      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      
      const params: any = {
        page: currentPage,
        limit: pageSize,
        search: debouncedSearchTerm || undefined,
        status: filterStatus !== 'all' ? filterStatus : undefined,
      };
      
      if (locationId) {
        params.location_id = locationId;
      }
      
      const response = await membersApi.getAll(params);
      
      let membersData: any[] = [];
      let paginationInfo = null;
      
      if (response && response.data) {
        if (response.data.data && response.data.pagination) {
          membersData = response.data.data;
          paginationInfo = response.data.pagination;
        } else if (Array.isArray(response.data)) {
          fullMembersArrayRef.current = response.data;
          const allMembers = response.data;
          const startIndex = (currentPage - 1) * pageSize;
          const endIndex = startIndex + pageSize;
          membersData = allMembers.slice(startIndex, endIndex);
        }
      }
      
      const membersToDisplay = membersData.map((member: any) => ({
        id: member.id || member._id,
        firstName: member.first_name || member.firstName,
        lastName: member.last_name || member.lastName,
        email: member.email,
        phone: member.phone || member.phone_number,
        membershipType: member.membership_plan || member.membership_type || member.membershipType || '',
        joinDate: member.join_date || member.joinDate || member.created_at,
        status: member.status || 'active',
        lastVisit: member.last_visit || member.lastVisit,
        totalVisits: member.total_visits || member.totalVisits || 0,
      }));
      
      let totalPages = 1;
      let totalCount = 0;
      
      if (paginationInfo) {
        totalPages = paginationInfo.total_pages || 1;
        totalCount = paginationInfo.total || membersData.length;
      } else {
        const fullArrayLength = fullMembersArrayRef.current.length || 0;
        const receivedCount = fullArrayLength > 0 ? fullArrayLength : membersData.length;
        
        let calculatedTotalCount = receivedCount;
        try {
          const countParams: any = {};
          if (locationId) {
            countParams.location_id = locationId;
          }
          const countResponse = await membersApi.getCount(countParams);
          const actualCount = countResponse?.count;
          if (actualCount !== undefined && actualCount !== null) {
            calculatedTotalCount = actualCount;
          }
        } catch (countError) {
          // Use received count as fallback
        }
        
        totalCount = calculatedTotalCount;
        totalPages = Math.ceil(totalCount / pageSize);
      }
      
      return {
        members: membersToDisplay,
        pagination: {
          totalPages,
          totalCount,
        }
      };
    },
    {}
  )

  // Update local state when query data changes
  useEffect(() => {
    if (membersData) {
      setMembers(membersData.members)
      setTotalPages(membersData.pagination.totalPages)
      setTotalCount(membersData.pagination.totalCount)
    }
  }, [membersData])

  // Set loading state
  useEffect(() => {
    setIsLoading(membersLoading)
  }, [membersLoading])

  // Handle errors
  useEffect(() => {
    if (membersError) {
      const error: any = membersError
      console.error('Error fetching members:', error);
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view members.');
      } else {
        toast.error(error?.response?.data?.message || 'Failed to fetch members');
      }
    }
  }, [membersError])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push('/login');
      return;
    }
  }, [status, session, router])

  // Debug: Log pagination state after render
  useEffect(() => {
    console.log('🎯 [MEMBERS PAGE] Pagination state after render:', {
      totalPages,
      totalCount,
      currentPage,
      membersLength: members.length,
      pageSize,
      shouldShowControls: (totalPages > 1 || members.length >= pageSize || totalCount > pageSize),
      conditionBreakdown: {
        totalPagesGT1: totalPages > 1,
        membersLengthGEPageSize: members.length >= pageSize,
        totalCountGTPageSize: totalCount > pageSize
      }
    });
  }, [totalPages, totalCount, currentPage, members.length, pageSize]);

  // Since we're doing server-side pagination and filtering, use members directly
  // Client-side filtering is removed as search and status filters are handled by backend
  const filteredMembers = members;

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
      case 'standard':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-blue-100/80 border-2 border-blue-300/50 text-blue-700 font-black text-xs">
            Standard
          </span>
        );
      case 'basic':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-gray-100/80 border-2 border-gray-300/50 text-gray-700 font-black text-xs">
            Basic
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
            {type || 'N/A'}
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
                          onClick={() => router.push(`/admin/members/new?id=${member.id}&edit=true&return=/admin/members`)}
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

        {/* Pagination - Always show if we have members */}
        {members.length > 0 && (
          <div className="relative z-10 flex items-center justify-between mt-6 pt-4 border-t border-white/20">
            <div className="text-sm text-gray-600 font-semibold">
              Showing {(currentPage - 1) * pageSize + 1} to {Math.min(currentPage * pageSize, totalCount || members.length)} of {totalCount || members.length} members
              {totalPages > 1 && ` (Page ${currentPage} of ${totalPages})`}
            </div>
            {(totalPages > 1 || members.length >= pageSize || totalCount > pageSize) && (
              <div className="flex items-center gap-2">
                <button
                  onClick={(e) => {
                    e.preventDefault();
                    const newPage = Math.max(1, currentPage - 1);
                    console.log('⬅️ [MEMBERS PAGE] Previous button clicked, changing page from', currentPage, 'to', newPage);
                    setCurrentPage(newPage);
                  }}
                  disabled={currentPage === 1 || isLoading}
                  className="glass-card-subtle p-2 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/60 disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                  title="Previous page"
                >
                  <ChevronLeft className="h-5 w-5 text-gray-600" />
                </button>
                
                <div className="flex items-center gap-1">
                  {Array.from({ length: Math.min(5, totalPages) }, (_, i) => {
                    let pageNum;
                    if (totalPages <= 5) {
                      pageNum = i + 1;
                    } else if (currentPage <= 3) {
                      pageNum = i + 1;
                    } else if (currentPage >= totalPages - 2) {
                      pageNum = totalPages - 4 + i;
                    } else {
                      pageNum = currentPage - 2 + i;
                    }
                    
                    return (
                      <button
                        key={pageNum}
                        onClick={(e) => {
                          e.preventDefault();
                          console.log('🔢 [MEMBERS PAGE] Page number clicked, changing page from', currentPage, 'to', pageNum);
                          setCurrentPage(pageNum);
                        }}
                        disabled={isLoading}
                        className={`px-4 py-2 rounded-xl font-bold text-sm transition-all ${
                          currentPage === pageNum
                            ? 'bg-[#87CEEB] text-white border-2 border-[#87CEEB]'
                            : 'glass-card-subtle border-2 border-white/60 hover:border-[#87CEEB]/60 text-gray-700'
                        } disabled:opacity-50 disabled:cursor-not-allowed`}
                      >
                        {pageNum}
                      </button>
                    );
                  })}
                </div>

                <button
                  onClick={(e) => {
                    e.preventDefault();
                    const newPage = Math.min(totalPages || 1, currentPage + 1);
                    console.log('➡️ [MEMBERS PAGE] Next button clicked, changing page from', currentPage, 'to', newPage);
                    setCurrentPage(newPage);
                  }}
                  disabled={(totalPages > 0 && currentPage === totalPages) || isLoading}
                  className="glass-card-subtle p-2 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/60 disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                  title="Next page"
                >
                  <ChevronRight className="h-5 w-5 text-gray-600" />
                </button>
              </div>
            )}
          </div>
        )}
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