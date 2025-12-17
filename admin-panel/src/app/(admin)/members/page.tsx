import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Search, Plus, Download } from 'lucide-react';
import Link from 'next/link';

export default function MembersPage() {
  // Mock data - replace with actual data fetching
  const members = [
    { id: '1', name: 'John Doe', email: 'john@example.com', phone: '123-456-7890', membershipType: 'Premium', joinDate: '2023-01-15' },
    { id: '2', name: 'Jane Smith', email: 'jane@example.com', phone: '123-456-7891', membershipType: 'Standard', joinDate: '2023-02-20' },
  ];

  return (
    <div className="space-y-6 relative">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-white tracking-tight">Members</h1>
          <p className="text-base text-muted-foreground">
            Manage your gym members and their memberships
          </p>
        </div>
        <Button asChild>
          <Link href="/admin/members/new">
            <Plus className="mr-2 h-4 w-4" />
            Add Member
          </Link>
        </Button>
      </div>

      <Card>
        <CardHeader className="flex flex-row items-center justify-between pb-2">
          <CardTitle className="text-lg">All Members</CardTitle>
          <div className="flex items-center space-x-2">
            <div className="relative">
              <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                type="search"
                id="member-search-admin"
                name="member-search-admin"
                placeholder="Search members..."
                className="pl-8 sm:w-[300px]"
              />
            </div>
            <Button variant="outline" size="sm" className="h-9">
              <Download className="mr-2 h-4 w-4" />
              Export
            </Button>
          </div>
        </CardHeader>
        <CardContent>
          <div className="rounded-md border">
            <div className="relative w-full overflow-auto
            ">
              <table className="w-full caption-bottom text-sm">
                <thead className="[&_tr]:border-b">
                  <tr className="border-b transition-colors hover:bg-muted/50">
                    <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Name</th>
                    <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Email</th>
                    <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Phone</th>
                    <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Membership</th>
                    <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Join Date</th>
                    <th className="h-12 px-4 text-right align-middle font-medium text-muted-foreground">Actions</th>
                  </tr>
                </thead>
                <tbody className="[&_tr:last-child]:border-0">
                  {members.map((member) => (
                    <tr key={member.id} className="border-b transition-colors hover:bg-muted/50">
                      <td className="p-4 align-middle font-medium">{member.name}</td>
                      <td className="p-4 align-middle">{member.email}</td>
                      <td className="p-4 align-middle">{member.phone}</td>
                      <td className="p-4 align-middle">
                        <span className="inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-semibold transition-colors focus:outline-none focus:ring-2 focus:ring-ring focus:ring-offset-2">
                          {member.membershipType}
                        </span>
                      </td>
                      <td className="p-4 align-middle">{member.joinDate}</td>
                      <td className="p-4 text-right align-middle">
                        <div className="flex justify-end space-x-2">
                          <Button variant="outline" size="sm" asChild>
                            <Link href={`/admin/members/${member.id}`}>View</Link>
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
