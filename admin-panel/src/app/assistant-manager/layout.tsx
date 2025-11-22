import { DashboardLayout } from '@/components/layout/dashboard-layout';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { redirect } from 'next/navigation';

export default async function AssistantManagerLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const session = await getServerSession(authOptions);

  if (!session || session.user?.role !== 'assistant_manager') {
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}


