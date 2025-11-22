import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { DollarSign, CreditCard, FileText, BarChart2, TrendingUp, TrendingDown, AlertCircle } from 'lucide-react';
import Link from 'next/link';

export function AccountantDashboard() {
  const recentTransactions = [
    { id: 1, description: 'Monthly Membership - John Doe', amount: 99.99, date: '2023-06-15', type: 'credit' },
    { id: 2, description: 'Personal Training - Sarah Smith', amount: 150.00, date: '2023-06-14', type: 'credit' },
    { id: 3, description: 'Equipment Purchase', amount: -2500.00, date: '2023-06-10', type: 'debit' },
  ];

  const financialOverview = [
    { name: 'Total Revenue', value: '$24,780', change: '+12.5%', trend: 'up' },
    { name: 'Expenses', value: '$8,430', change: '+3.2%', trend: 'up' },
    { name: 'Net Profit', value: '$16,350', change: '+18.7%', trend: 'up' },
    { name: 'Pending Payments', value: '$2,150', change: '-5.2%', trend: 'down' },
  ];

  const quickActions = [
    { title: 'Record Payment', icon: CreditCard, href: '/accounting/payments/new' },
    { title: 'View Reports', icon: FileText, href: '/accounting/reports' },
    { title: 'Expenses', icon: TrendingUp, href: '/accounting/expenses' },
    { title: 'Tax Records', icon: FileText, href: '/accounting/tax' },
  ];

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
    }).format(amount);
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Accounting Dashboard</h1>
        <p className="text-muted-foreground">
          Manage financial records and transactions
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        {financialOverview.map((item, i) => (
          <Card key={i}>
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">{item.name}</CardTitle>
              <div className={`h-4 w-4 ${
                item.trend === 'up' ? 'text-green-500' : 'text-red-500'
              }`}>
                {item.trend === 'up' ? <TrendingUp /> : <TrendingDown />}
              </div>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{item.value}</div>
              <p className={`text-xs ${
                item.trend === 'up' ? 'text-green-500' : 'text-red-500'
              }`}>
                {item.change} from last month
              </p>
            </CardContent>
          </Card>
        ))}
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
            <CardTitle>Recent Transactions</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {recentTransactions.map((transaction) => (
                <div key={transaction.id} className="flex items-center justify-between">
                  <div>
                    <p className="font-medium">{transaction.description}</p>
                    <p className="text-sm text-muted-foreground">{transaction.date}</p>
                  </div>
                  <div className={`font-medium ${
                    transaction.type === 'credit' ? 'text-green-600' : 'text-red-600'
                  }`}>
                    {formatCurrency(transaction.amount)}
                  </div>
                </div>
              ))}
              <div className="pt-4">
                <Button variant="outline" className="w-full" asChild>
                  <Link href="/accounting/transactions">
                    View All Transactions
                  </Link>
                </Button>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle>Financial Alerts</CardTitle>
              <AlertCircle className="h-5 w-5 text-yellow-500" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              <div className="flex items-start space-x-3">
                <div className="flex-shrink-0">
                  <div className="h-10 w-10 rounded-full bg-yellow-100 flex items-center justify-center">
                    <AlertCircle className="h-5 w-5 text-yellow-600" />
                  </div>
                </div>
                <div>
                  <p className="font-medium">Quarterly Tax Payment Due</p>
                  <p className="text-sm text-muted-foreground">Due in 15 days</p>
                </div>
              </div>
              <div className="flex items-start space-x-3">
                <div className="flex-shrink-0">
                  <div className="h-10 w-10 rounded-full bg-red-100 flex items-center justify-center">
                    <AlertCircle className="h-5 w-5 text-red-600" />
                  </div>
                </div>
                <div>
                  <p className="font-medium">Overdue Invoices</p>
                  <p className="text-sm text-muted-foreground">5 members with overdue payments</p>
                </div>
              </div>
              <div className="flex items-start space-x-3">
                <div className="flex-shrink-0">
                  <div className="h-10 w-10 rounded-full bg-blue-100 flex items-center justify-center">
                    <BarChart2 className="h-5 w-5 text-blue-600" />
                  </div>
                </div>
                <div>
                  <p className="font-medium">Monthly Financial Report</p>
                  <p className="text-sm text-muted-foreground">Ready for review</p>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
