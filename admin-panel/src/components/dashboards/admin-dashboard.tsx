import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Users, DollarSign, Activity, CreditCard, UserPlus, BarChart2 } from 'lucide-react';
import Link from 'next/link';

export function AdminDashboard() {
  const stats = [
    { title: 'Total Members', value: '1,234', icon: Users, change: '+12% from last month' },
    { title: 'Revenue', value: '$45,231', icon: DollarSign, change: '+19% from last month' },
    { title: 'Active Now', value: '573', icon: Activity, change: '+201 since last hour' },
    { title: 'Staff Members', value: '24', icon: Users, change: '+2 new this month' },
  ];

  const quickActions = [
    { title: 'Add New Member', icon: UserPlus, href: '/admin/members/new' },
    { title: 'Process Payment', icon: CreditCard, href: '/admin/payments/new' },
    { title: 'View Reports', icon: BarChart2, href: '/admin/reports' },
    { title: 'Manage Staff', icon: Users, href: '/admin/staff' },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Admin Dashboard</h1>
        <p className="text-muted-foreground">
          Welcome back! Here's what's happening with your gym today.
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        {stats.map((stat, i) => (
          <Card key={i}>
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">{stat.title}</CardTitle>
              <stat.icon className="h-4 w-4 text-muted-foreground" />
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{stat.value}</div>
              <p className="text-xs text-muted-foreground">{stat.change}</p>
            </CardContent>
          </Card>
        ))}
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        {quickActions.map((action, i) => (
          <Link key={i} href={action.href}>
            <Card className="h-full hover:bg-accent/50 transition-colors cursor-pointer">
              <CardHeader className="flex flex-col items-center justify-center space-y-2 h-full">
                <action.icon className="h-8 w-8 text-primary" />
                <CardTitle className="text-lg">{action.title}</CardTitle>
              </CardHeader>
            </Card>
          </Link>
        ))}
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>Recent Members</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {[1, 2, 3].map((i) => (
                <div key={i} className="flex items-center justify-between">
                  <div className="flex items-center space-x-4">
                    <div className="h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                      <Users className="h-5 w-5 text-gray-500" />
                    </div>
                    <div>
                      <p className="text-sm font-medium">New Member {i}</p>
                      <p className="text-sm text-muted-foreground">Joined today</p>
                    </div>
                  </div>
                  <Button variant="outline" size="sm" asChild>
                    <Link href="/admin/members/1">View</Link>
                  </Button>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Recent Payments</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {[1, 2, 3].map((i) => (
                <div key={i} className="flex items-center justify-between">
                  <div>
                    <p className="text-sm font-medium">Payment #{1000 + i}</p>
                    <p className="text-sm text-muted-foreground">Member {i}</p>
                  </div>
                  <div className="text-right">
                    <p className="font-medium">${(100 + i * 20).toFixed(2)}</p>
                    <p className="text-sm text-muted-foreground">Today</p>
                  </div>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
