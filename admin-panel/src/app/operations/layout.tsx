import { DashboardLayout } from '@/components/layout/dashboard-layout';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { redirect } from 'next/navigation';

export default async function OperationsLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const session = await getServerSession(authOptions);

  const allowedRoles = ['operations', 'admin', 'super_admin', 'superadmin'];
  const userRole = session?.user?.role?.toLowerCase() || '';
  
  if (!session || !allowedRoles.includes(userRole)) {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}

