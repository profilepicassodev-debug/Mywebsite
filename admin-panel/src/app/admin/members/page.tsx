'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { membersApi } from '@/lib/services/api.service';
import { useLocation } from '@/contexts/LocationContext';
import { Button } from '@/components/ui/button';
import { Search, UserPlus, Filter, MoreHorizontal, User, Mail, Phone, Eye, Download, FileDown } from 'lucide-react';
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

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist', 'assistant_manager']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push('/login');
      return;
    }
    fetchMembers();
  }, [session, status, router, searchTerm, filterStatus, selectedLocation]);

  const fetchMembers = async () => {
    setIsLoading(true);
    try {
      // Build params object, only include location_id if it's provided
      const params: any = {
        search: searchTerm || undefined,
        status: filterStatus !== 'all' ? filterStatus : undefined,
      };
      
      // Only add location_id if we have a selected location and it's not "all"
      if (selectedLocation) {
        params.location_id = selectedLocation;
      }
      
      const response = await membersApi.getAll(params);
      
      // Transform API response to match Member interface
      let membersData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : []);
      
      // Filter by location on client side as fallback if API doesn't filter
      // For location admins, always filter by their location_id from session
      const adminLocationId = session?.user?.location_id || null
      if (selectedLocation && (isSuperAdmin || adminLocationId)) {
        const filterLocationId = adminLocationId || selectedLocation
        membersData = membersData.filter((m: any) => m.location_id === filterLocationId);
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

  return (
    <div className="space-y-6 p-6 animate-fade-in-up min-h-screen">
      {/* Header Section */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="relative">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-30"></div>
          <div className="relative z-10">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight mb-2">Members</h1>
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
                      <Link
                        href={`/admin/members/${member.id}`}
                        className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-[#87CEEB]/50 hover:bg-[#87CEEB]/10 transition-all inline-flex items-center group/btn"
                        title="View Details"
                      >
                        <Eye className="h-4 w-4 text-gray-600 group-hover/btn:text-[#87CEEB] transition-colors" />
                      </Link>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </div>
      </div>
    </div>
  );
}