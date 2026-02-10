import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Search, Plus, Download, Edit, Trash2 } from 'lucide-react';
import Link from 'next/link';

type StaffMember = {
  id: string;
  name: string;
  email: string;
  role: string;
  phone: string;
  joinDate: string;
  status: 'active' | 'inactive';
};

export default function StaffPage() {
  // Mock data - replace with actual data fetching
  const staffMembers: StaffMember[] = [
    { 
      id: '1', 
      name: 'Alex Johnson', 
      email: 'alex@example.com', 
      role: 'Trainer',
      phone: '123-456-7890', 
      joinDate: '2023-01-15',
      status: 'active'
    },
    { 
      id: '2', 
      name: 'Sarah Williams', 
      email: 'sarah@example.com', 
      role: 'Receptionist',
      phone: '123-456-7891', 
      joinDate: '2023-02-20',
      status: 'active'
    },
  ];

  return (
    <div className="space-y-4 sm:space-y-6 relative px-4 sm:px-6 lg:px-8 py-4 sm:py-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-white tracking-tight">Staff Management</h1>
          <p className="text-sm sm:text-base text-muted-foreground">
            Manage your gym staff and their roles
          </p>
        </div>
        <Button asChild className="w-full sm:w-auto">
          <Link href="/admin/staff/new">
            <Plus className="mr-2 h-4 w-4" />
            Add Staff
          </Link>
        </Button>
      </div>

      <Card>
        <CardHeader className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 sm:gap-0 pb-2">
          <CardTitle className="text-base sm:text-lg">Staff Members</CardTitle>
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:space-x-2 w-full sm:w-auto">
            <div className="relative w-full sm:w-auto">
              <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                type="search"
                placeholder="Search staff..."
                className="pl-8 w-full sm:w-[300px]"
              />
            </div>
            <Button variant="outline" size="sm" className="h-9 w-full sm:w-auto">
              <Download className="mr-2 h-4 w-4" />
              Export
            </Button>
          </div>
        </CardHeader>
        <CardContent>
          <div className="rounded-md border">
            <div className="relative w-full overflow-auto">
              <table className="w-full caption-bottom text-sm min-w-[640px]">
                <thead className="[&_tr]:border-b">
                  <tr className="border-b transition-colors hover:bg-muted/50">
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-left align-middle font-medium text-muted-foreground text-xs sm:text-sm">Name</th>
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-left align-middle font-medium text-muted-foreground text-xs sm:text-sm">Email</th>
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-left align-middle font-medium text-muted-foreground text-xs sm:text-sm">Role</th>
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-left align-middle font-medium text-muted-foreground text-xs sm:text-sm">Phone</th>
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-left align-middle font-medium text-muted-foreground text-xs sm:text-sm">Join Date</th>
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-left align-middle font-medium text-muted-foreground text-xs sm:text-sm">Status</th>
                    <th className="h-10 sm:h-12 px-2 sm:px-4 text-right align-middle font-medium text-muted-foreground text-xs sm:text-sm">Actions</th>
                  </tr>
                </thead>
                <tbody className="[&_tr:last-child]:border-0">
                  {staffMembers.map((staff) => (
                    <tr key={staff.id} className="border-b transition-colors hover:bg-muted/50">
                      <td className="p-2 sm:p-4 align-middle font-medium text-xs sm:text-sm">{staff.name}</td>
                      <td className="p-2 sm:p-4 align-middle text-xs sm:text-sm">{staff.email}</td>
                      <td className="p-2 sm:p-4 align-middle">
                        <span className="inline-flex items-center rounded-full border px-2 sm:px-2.5 py-0.5 text-xs font-semibold transition-colors focus:outline-none focus:ring-2 focus:ring-ring focus:ring-offset-2">
                          {staff.role}
                        </span>
                      </td>
                      <td className="p-2 sm:p-4 align-middle text-xs sm:text-sm">{staff.phone}</td>
                      <td className="p-2 sm:p-4 align-middle text-xs sm:text-sm">{staff.joinDate}</td>
                      <td className="p-2 sm:p-4 align-middle">
                        <span className={`inline-flex items-center rounded-full px-2 sm:px-2.5 py-0.5 text-xs font-medium ${
                          staff.status === 'active' 
                            ? 'bg-green-100 text-green-800' 
                            : 'bg-red-100 text-red-800'
                        }`}>
                          {staff.status.charAt(0).toUpperCase() + staff.status.slice(1)}
                        </span>
                      </td>
                      <td className="p-2 sm:p-4 text-right align-middle">
                        <div className="flex justify-end gap-1 sm:space-x-2">
                          <Button variant="outline" size="sm" asChild>
                            <Link href={`/admin/staff/${staff.id}`}>
                              <Edit className="h-4 w-4" />
                            </Link>
                          </Button>
                          <Button variant="outline" size="sm" className="text-red-600 hover:bg-red-50 hover:text-red-700">
                            <Trash2 className="h-4 w-4" />
                          </Button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
