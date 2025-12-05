import { DashboardLayout } from '@/components/layout/dashboard-layout';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { redirect } from 'next/navigation';

export default async function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const session = await getServerSession(authOptions);

  if (!session) {
    redirect('/login');
  }

  // Allow admin, superadmin, and roles that need access to specific admin pages
  const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist', 'assistant_manager', 'accountant', 'hrm'];
  if (!allowedRoles.includes(session.user?.role || '')) {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}

