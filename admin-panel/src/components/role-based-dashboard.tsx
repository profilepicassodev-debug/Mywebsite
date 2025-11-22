'use client';

import { useSession } from 'next-auth/react';
import { UserRole } from '@/types/user';
import { AdminDashboard } from './dashboards/admin-dashboard';
import { FrontOfficeDashboard } from './dashboards/front-office-dashboard';
import { BackOfficeDashboard } from './dashboards/back-office-dashboard';
import { AccountantDashboard } from './dashboards/accountant-dashboard';
import { OperationsDashboard } from './dashboards/operations-dashboard';
import { Unauthorized } from './unauthorized';

export function RoleBasedDashboard() {
  const { data: session, status } = useSession();

  if (status === 'loading') {
    return <div>Loading...</div>;
  }

  if (!session) {
    return <Unauthorized />;
  }

  const userRole = session.user?.role as UserRole;

  switch (userRole) {
    case 'admin':
      return <AdminDashboard />;
    case 'front_desk':
      return <FrontOfficeDashboard />;
    case 'back_office':
      return <BackOfficeDashboard />;
    case 'accountant':
      return <AccountantDashboard />;
    case 'operations':
      return <OperationsDashboard />;
    default:
      return <Unauthorized />;
  }
}
