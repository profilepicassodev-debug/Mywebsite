import { DashboardLayout } from '@/components/layout/dashboard-layout';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { redirect } from 'next/navigation';

export default async function FrontDeskLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const session = await getServerSession(authOptions);

  // Allow front_desk, admin, superadmin, and super_admin roles to access front-desk routes
  const allowedRoles = ['front_desk', 'admin', 'superadmin', 'super_admin', 'super-admin'];
  const userRole = session?.user?.role || '';
  
  if (!session || !allowedRoles.includes(userRole)) {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}

