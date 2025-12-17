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

  // Operations manager removed - allow admin and superadmin
  const allowedRoles = ['admin', 'super_admin', 'superadmin'];
  if (!session || !allowedRoles.includes(session.user?.role || '')) {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}
