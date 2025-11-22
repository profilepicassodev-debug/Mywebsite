import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Users, Clock, Calendar, UserPlus, CheckCircle, XCircle, DollarSign, BarChart2 } from 'lucide-react';
import Link from 'next/link';

export function FrontOfficeDashboard() {
  const todayCheckIns = [
    { id: 1, name: 'John Doe', time: '09:30 AM', status: 'checked-in' },
    { id: 2, name: 'Jane Smith', time: '10:15 AM', status: 'checked-in' },
    { id: 3, name: 'Mike Johnson', time: '11:00 AM', status: 'scheduled' },
  ];

  const quickActions = [
    { title: 'Check-in Member', icon: CheckCircle, href: '/front-desk/check-in' },
    { title: 'New Member', icon: UserPlus, href: '/front-desk/members/new' },
    { title: 'View Schedule', icon: Calendar, href: '/front-desk/schedule' },
    { title: 'Members List', icon: Users, href: '/front-desk/members' },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Front Desk Dashboard</h1>
        <p className="text-muted-foreground">
          Manage member check-ins and front desk operations
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        {quickActions.map((action, i) => (
          <Link key={i} href={action.href}>
            <Card className="h-full hover:bg-accent/50 transition-colors cursor-pointer">
              <CardHeader className="flex flex-col items-center justify-center space-y-2 h-full">
                <action.icon className="h-8 w-8 text-primary" />
                <CardTitle className="text-lg text-center">{action.title}</CardTitle>
              </CardHeader>
            </Card>
          </Link>
        ))}
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>Today's Check-ins</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {todayCheckIns.map((checkIn) => (
                <div key={checkIn.id} className="flex items-center justify-between">
                  <div className="flex items-center space-x-4">
                    <div className="h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                      <Users className="h-5 w-5 text-gray-500" />
                    </div>
                    <div>
                      <p className="font-medium">{checkIn.name}</p>
                      <div className="flex items-center text-sm text-muted-foreground">
                        <Clock className="mr-1 h-3 w-3" />
                        {checkIn.time}
                      </div>
                    </div>
                  </div>
                  <span className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ${
                    checkIn.status === 'checked-in' 
                      ? 'bg-green-100 text-green-800' 
                      : 'bg-yellow-100 text-yellow-800'
                  }`}>
                    {checkIn.status === 'checked-in' ? 'Checked In' : 'Scheduled'}
                  </span>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Quick Actions</CardTitle>
          </CardHeader>
          <CardContent className="grid gap-4">
            <Link href="/front-desk/payments">
              <div className="flex items-center p-4 rounded-lg border hover:bg-accent/50 transition-colors cursor-pointer">
                <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center mr-4">
                  <DollarSign className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <p className="font-medium">Process Payment</p>
                  <p className="text-sm text-muted-foreground">Record member payments</p>
                </div>
              </div>
            </Link>
            
            <Link href="/front-desk/classes">
              <div className="flex items-center p-4 rounded-lg border hover:bg-accent/50 transition-colors cursor-pointer">
                <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center mr-4">
                  <Calendar className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <p className="font-medium">Class Schedule</p>
                  <p className="text-sm text-muted-foreground">View and manage classes</p>
                </div>
              </div>
            </Link>
            
            <Link href="/front-desk/reports">
              <div className="flex items-center p-4 rounded-lg border hover:bg-accent/50 transition-colors cursor-pointer">
                <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center mr-4">
                  <BarChart2 className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <p className="font-medium">Daily Report</p>
                  <p className="text-sm text-muted-foreground">View today's summary</p>
                </div>
              </div>
            </Link>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
