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

  // Allow admin and super_admin roles
  if (session.user?.role !== 'admin' && session.user?.role !== 'super_admin') {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}

