'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { membersApi } from '@/lib/services/api.service';
import { Button } from '@/components/ui/button';
import { Search, UserPlus, Filter, MoreHorizontal, User, Mail, Phone } from 'lucide-react';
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
  const [members, setMembers] = useState<Member[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterStatus, setFilterStatus] = useState('all');

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
      router.push('/login');
      return;
    }
    fetchMembers();
  }, [session, status, router, searchTerm, filterStatus]);

  const fetchMembers = async () => {
    setIsLoading(true);
    try {
      const response = await membersApi.getAll({
        search: searchTerm || undefined,
        status: filterStatus !== 'all' ? filterStatus : undefined,
      });
      
      // Transform API response to match Member interface
      const membersData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : []);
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
      toast.error(error?.response?.data?.message || 'Failed to fetch members');
      // Fallback to empty array on error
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
        return <Badge className="bg-green-100 text-green-800 border-green-200 font-bold">Active</Badge>;
      case 'inactive':
        return <Badge className="bg-gray-100 text-gray-800 border-gray-200 font-bold">Inactive</Badge>;
      case 'frozen':
        return <Badge className="bg-blue-100 text-blue-800 border-blue-200 font-bold">Frozen</Badge>;
      default:
        return <Badge className="bg-gray-100 text-gray-800 border-gray-200 font-bold">{status}</Badge>;
    }
  };

  const getMembershipBadge = (type: string) => {
    switch (type.toLowerCase()) {
      case 'premium':
        return <Badge className="bg-purple-100 text-purple-800 border-purple-200 font-bold">Premium</Badge>;
      case 'vip':
        return <Badge className="bg-yellow-100 text-yellow-800 border-yellow-200 font-bold">VIP</Badge>;
      default:
        return <Badge className="bg-gray-100 text-gray-800 border-gray-200 font-bold">{type}</Badge>;
    }
  };

  return (
    <div className="space-y-6 animate-fade-in-up">
        {/* Header */}
      <div className="flex items-center justify-between">
            <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
                Members
              </h1>
          <p className="text-base text-gray-600 font-medium">
                Manage your gym members and their memberships
              </p>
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
      <div className="glass-card-premium p-8">
        <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center mb-8 gap-4">
          <div className="relative w-full sm:w-80">
            <Search className="absolute left-4 top-1/2 h-5 w-5 -translate-y-1/2 text-gray-400 z-10" />
            <input
              type="search"
              placeholder="Search members..."
              className="w-full pl-12 pr-4 h-12 rounded-xl border-2 border-gray-200 bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          <div className="flex items-center gap-3 w-full sm:w-auto">
            <select
              className="h-12 px-4 rounded-xl border-2 border-gray-200 bg-white/50 backdrop-blur-sm font-semibold text-gray-900 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] transition-all"
              value={filterStatus}
              onChange={(e) => setFilterStatus(e.target.value)}
            >
              <option value="all">All Status</option>
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
              <option value="frozen">Frozen</option>
            </select>
            <button className="btn-glass-premium flex items-center px-4 py-3">
              <Filter className="h-5 w-5 mr-2" />
              More Filters
            </button>
            <button className="btn-glass-premium flex items-center px-4 py-3">
              Export
            </button>
          </div>
        </div>

        <div className="rounded-2xl border-2 border-gray-200/50 overflow-hidden bg-white/30 backdrop-blur-sm">
          <Table>
            <TableHeader>
                  <TableRow className="bg-gradient-to-r from-gray-50 to-gray-100 border-b-2 border-gray-200">
                    <TableHead className="font-black text-gray-900">Member</TableHead>
                    <TableHead className="font-black text-gray-900">Contact</TableHead>
                    <TableHead className="font-black text-gray-900">Membership</TableHead>
                    <TableHead className="font-black text-gray-900">Last Visit</TableHead>
                    <TableHead className="font-black text-gray-900">Status</TableHead>
                <TableHead className="w-[50px]"></TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {isLoading ? (
                <TableRow>
                      <TableCell colSpan={6} className="h-32 text-center">
                    <div className="flex items-center justify-center space-x-2">
                          <div className="h-5 w-5 animate-spin rounded-full border-2 border-[#87CEEB] border-t-transparent"></div>
                          <span className="text-gray-600 font-semibold">Loading members...</span>
                    </div>
                  </TableCell>
                </TableRow>
              ) : filteredMembers.length === 0 ? (
                <TableRow>
                      <TableCell colSpan={6} className="h-32 text-center">
                        <div className="flex flex-col items-center justify-center space-y-3">
                          <User className="h-12 w-12 text-gray-400" />
                          <p className="text-gray-900 font-black text-lg">No members found</p>
                          <p className="text-sm text-gray-500 font-medium">Try adjusting your search or filters</p>
                    </div>
                  </TableCell>
                </TableRow>
              ) : (
                filteredMembers.map((member) => (
                      <TableRow key={member.id} className="hover:bg-blue-50/50 transition-all border-b border-gray-100">
                    <TableCell className="font-medium">
                      <div className="flex items-center">
                            <div className="h-11 w-11 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center mr-3 shadow-lg">
                              <User className="h-5 w-5 text-white" />
                        </div>
                        <div>
                              <div className="font-black text-gray-900">{member.firstName} {member.lastName}</div>
                              <div className="text-xs text-gray-500 mt-0.5 font-semibold">
                            Joined {format(new Date(member.joinDate), 'MMM d, yyyy')}
                          </div>
                        </div>
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="space-y-1.5">
                        <div className="flex items-center">
                          <Mail className="h-4 w-4 mr-2 text-gray-400" />
                              <span className="text-sm text-gray-700 font-semibold">{member.email}</span>
                        </div>
                        <div className="flex items-center">
                          <Phone className="h-4 w-4 mr-2 text-gray-400" />
                              <span className="text-sm text-gray-700 font-semibold">{member.phone}</span>
                        </div>
                      </div>
                    </TableCell>
                    <TableCell>
                          <div className="flex flex-col gap-2">
                        {getMembershipBadge(member.membershipType)}
                            <span className="text-xs text-gray-500 font-bold">
                          {member.totalVisits} visits
                        </span>
                      </div>
                    </TableCell>
                        <TableCell className="text-sm text-gray-700 font-semibold">
                      {member.lastVisit ? format(new Date(member.lastVisit), 'MMM d, yyyy') : <span className="text-gray-400">Never</span>}
                    </TableCell>
                    <TableCell>{getStatusBadge(member.status)}</TableCell>
                    <TableCell>
                          <Button variant="ghost" size="icon" asChild className="hover:bg-blue-50">
                        <Link href={`/admin/members/${member.id}`}>
                          <MoreHorizontal className="h-4 w-4" />
                        </Link>
                      </Button>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </div>
        
            <div className="flex items-center justify-between px-2 py-4 mt-4">
              <div className="text-sm text-gray-600 font-semibold">
                Showing <span className="font-black text-gray-900">1</span> to <span className="font-black text-gray-900">{filteredMembers.length}</span> of{' '}
                <span className="font-black text-gray-900">{filteredMembers.length}</span> members
          </div>
          <div className="flex space-x-2">
                <button className="btn-glass-premium px-4 py-2 text-sm" disabled>
              Previous
                </button>
                <button className="btn-glass-premium px-4 py-2 text-sm" disabled>
              Next
                </button>
          </div>
        </div>
      </div>
    </div>
  )
}
