import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { FileText, Users, BarChart2, Calendar, Clock, CheckCircle, XCircle, Settings } from 'lucide-react';
import Link from 'next/link';

export function BackOfficeDashboard() {
  const pendingTasks = [
    { id: 1, title: 'Process membership renewals', due: 'Today', priority: 'high' },
    { id: 2, title: 'Update class schedules', due: 'Tomorrow', priority: 'medium' },
    { id: 3, title: 'Generate monthly reports', due: 'In 3 days', priority: 'low' },
  ];

  const quickActions = [
    { title: 'Reports', icon: FileText, href: '/back-office/reports' },
    { title: 'Members', icon: Users, href: '/back-office/members' },
    { title: 'Schedules', icon: Calendar, href: '/back-office/schedules' },
    { title: 'Analytics', icon: BarChart2, href: '/back-office/analytics' },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Back Office Dashboard</h1>
        <p className="text-muted-foreground">
          Manage administrative tasks and reports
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
            <CardTitle>Pending Tasks</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {pendingTasks.map((task) => (
                <div key={task.id} className="flex items-start space-x-4">
                  <div className={`h-3 w-3 mt-1.5 rounded-full ${
                    task.priority === 'high' ? 'bg-red-500' : 
                    task.priority === 'medium' ? 'bg-yellow-500' : 'bg-blue-500'
                  }`} />
                  <div className="flex-1">
                    <p className="font-medium">{task.title}</p>
                    <div className="flex items-center text-sm text-muted-foreground">
                      <Clock className="mr-1 h-3 w-3" />
                      Due {task.due}
                    </div>
                  </div>
                  <button className="text-primary hover:text-primary/80">
                    <CheckCircle className="h-5 w-5" />
                  </button>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Quick Links</CardTitle>
          </CardHeader>
          <CardContent className="grid gap-4">
            <Link href="/back-office/membership">
              <div className="flex items-center p-4 rounded-lg border hover:bg-accent/50 transition-colors cursor-pointer">
                <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center mr-4">
                  <Users className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <p className="font-medium">Membership Management</p>
                  <p className="text-sm text-muted-foreground">Manage member accounts and subscriptions</p>
                </div>
              </div>
            </Link>
            
            <Link href="/back-office/reports">
              <div className="flex items-center p-4 rounded-lg border hover:bg-accent/50 transition-colors cursor-pointer">
                <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center mr-4">
                  <FileText className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <p className="font-medium">Reports & Analytics</p>
                  <p className="text-sm text-muted-foreground">Generate and view reports</p>
                </div>
              </div>
            </Link>
            
            <Link href="/back-office/settings">
              <div className="flex items-center p-4 rounded-lg border hover:bg-accent/50 transition-colors cursor-pointer">
                <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center mr-4">
                  <Settings className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <p className="font-medium">System Settings</p>
                  <p className="text-sm text-muted-foreground">Configure system preferences</p>
                </div>
              </div>
            </Link>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
