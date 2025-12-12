import { DashboardLayout } from '@/components/layout/dashboard-layout';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { redirect } from 'next/navigation';

export default async function NutritionistLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const session = await getServerSession(authOptions);

  if (!session) {
    redirect('/login');
  }

  // Allow admin, super_admin, superadmin, and nutritionist roles (case-insensitive)
  const allowedRoles = ['admin', 'super_admin', 'superadmin', 'nutritionist'];
  const userRole = (session?.user?.role || '').toLowerCase().trim();

  // Debug logging
  if (process.env.NODE_ENV === 'development') {
    console.log('🔍 [NUTRITIONIST LAYOUT] Checking access:', {
      userRole: `"${userRole}"`,
      originalRole: `"${session?.user?.role}"`,
      allowedRoles,
      hasAccess: allowedRoles.includes(userRole),
      sessionUser: session?.user
    });
  }

  if (!allowedRoles.includes(userRole)) {
    console.error('🚫 [NUTRITIONIST LAYOUT] Access denied:', {
      userRole: `"${userRole}"`,
      originalRole: `"${session?.user?.role}"`,
      allowedRoles
    });
    redirect('/unauthorized');
  }

  return <DashboardLayout>{children}</DashboardLayout>;
}

