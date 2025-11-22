import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Users, Calendar, Clock, AlertCircle, BarChart2, Settings, CheckCircle } from 'lucide-react';
import Link from 'next/link';

export function OperationsDashboard() {
  const upcomingClasses = [
    { id: 1, name: 'Morning Yoga', time: '06:00 AM', instructor: 'Sarah Johnson', capacity: '12/15' },
    { id: 2, name: 'HIIT Training', time: '07:30 AM', instructor: 'Mike Chen', capacity: '18/20' },
    { id: 3, name: 'Zumba', time: '05:30 PM', instructor: 'Emma Davis', capacity: '10/15' },
  ];

  const maintenanceIssues = [
    { id: 1, title: 'Treadmill #3 not working', reported: '2h ago', priority: 'high' },
    { id: 2, title: 'AC in studio B needs service', reported: '1d ago', priority: 'medium' },
    { id: 3, title: 'Water cooler refill needed', reported: '3h ago', priority: 'low' },
  ];

  const quickActions = [
    { title: 'Class Schedule', icon: Calendar, href: '/operations/schedule' },
    { title: 'Equipment', icon: Settings, href: '/operations/equipment' },
    { title: 'Staff Roster', icon: Users, href: '/operations/staff' },
    { title: 'Reports', icon: BarChart2, href: '/operations/reports' },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Operations Dashboard</h1>
        <p className="text-muted-foreground">
          Manage gym operations and staff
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
            <CardTitle>Upcoming Classes</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {upcomingClasses.map((cls) => (
                <div key={cls.id} className="flex items-start space-x-4">
                  <div className="flex-1">
                    <p className="font-medium">{cls.name}</p>
                    <div className="flex items-center text-sm text-muted-foreground">
                      <Clock className="mr-1 h-3 w-3" />
                      {cls.time} • {cls.instructor}
                    </div>
                  </div>
                  <div className="text-sm text-muted-foreground">
                    {cls.capacity}
                  </div>
                </div>
              ))}
              <div className="pt-4">
                <Button variant="outline" className="w-full" asChild>
                  <Link href="/operations/schedule">
                    View Full Schedule
                  </Link>
                </Button>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle>Maintenance Issues</CardTitle>
              <AlertCircle className="h-5 w-5 text-yellow-500" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {maintenanceIssues.map((issue) => (
                <div key={issue.id} className="flex items-start space-x-3">
                  <div className={`h-3 w-3 mt-1.5 rounded-full flex-shrink-0 ${
                    issue.priority === 'high' ? 'bg-red-500' : 
                    issue.priority === 'medium' ? 'bg-yellow-500' : 'bg-blue-500'
                  }`} />
                  <div className="flex-1">
                    <p className="font-medium">{issue.title}</p>
                    <p className="text-sm text-muted-foreground">Reported {issue.reported}</p>
                  </div>
                  <button className="text-green-600 hover:text-green-700">
                    <CheckCircle className="h-5 w-5" />
                  </button>
                </div>
              ))}
              <div className="pt-2">
                <Button variant="outline" className="w-full" asChild>
                  <Link href="/operations/maintenance">
                    View All Issues
                  </Link>
                </Button>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Quick Stats</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-4">
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-muted/50">
              <div className="h-12 w-12 rounded-full bg-primary/10 flex items-center justify-center">
                <Users className="h-6 w-6 text-primary" />
              </div>
              <div>
                <p className="text-sm text-muted-foreground">Active Members</p>
                <p className="text-xl font-bold">1,245</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-muted/50">
              <div className="h-12 w-12 rounded-full bg-green-100 flex items-center justify-center">
                <CheckCircle className="h-6 w-6 text-green-600" />
              </div>
              <div>
                <p className="text-sm text-muted-foreground">Classes Today</p>
                <p className="text-xl font-bold">12</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-muted/50">
              <div className="h-12 w-12 rounded-full bg-yellow-100 flex items-center justify-center">
                <AlertCircle className="h-6 w-6 text-yellow-600" />
              </div>
              <div>
                <p className="text-sm text-muted-foreground">Open Issues</p>
                <p className="text-xl font-bold">8</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-muted/50">
              <div className="h-12 w-12 rounded-full bg-blue-100 flex items-center justify-center">
                <Clock className="h-6 w-6 text-blue-600" />
              </div>
              <div>
                <p className="text-sm text-muted-foreground">Avg. Check-ins</p>
                <p className="text-xl font-bold">342/day</p>
              </div>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
