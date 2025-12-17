import { DashboardLayout } from '@/components/layout/dashboard-layout';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { redirect } from 'next/navigation';

export default async function VendorsLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const session = await getServerSession(authOptions);

  if (!session) {
    redirect('/login');
  }

  const allowedRoles = ['admin', 'super_admin', 'superadmin', 'maintenance']; // Operations manager removed
  const userRole = session.user?.role?.toLowerCase() || '';
  
  if (!allowedRoles.includes(userRole)) {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}

