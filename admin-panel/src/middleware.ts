import { withAuth } from 'next-auth/middleware';
import { NextResponse } from 'next/server';
import { UserRole } from '@/types/user';

// Role-based route protection
export default withAuth(
  function middleware(req) {
    const { pathname } = req.nextUrl;
    const token = req.nextauth.token;

    // Redirect to login if not authenticated
    if (!token) {
      return NextResponse.redirect(new URL('/login', req.url));
    }

    // Define role-based access - superadmin has access to everything
    const allPaths = ['/admin', '/operations', '/accounting', '/accountant', '/front-desk', '/back-office', '/floor-supervisor', '/pt-manager', '/trainer', '/nutritionist', '/cafe', '/maintenance', '/housekeeping', '/assistant-manager', '/hrm', '/vendors', '/merchandise', '/transportation'];
    
    const rolePaths: Record<string, string[]> = {
      superadmin: allPaths,
      super_admin: allPaths,
      admin: ['/admin', '/operations', '/front-desk', '/hrm', '/vendors', '/merchandise', '/transportation', '/nutritionist', '/cafe', '/maintenance'],
      operations: ['/operations', '/floor-supervisor', '/trainer', '/maintenance', '/vendors'], // Operations includes floor supervisor functions
      accountant: ['/accounting', '/accountant'],
      front_desk: ['/front-desk', '/admin/members', '/admin/enquiries', '/admin/payments'],
      back_office: ['/back-office'],
      floor_supervisor: ['/operations', '/floor-supervisor', '/trainer'], // Redirect to operations
      pt_manager: ['/pt-manager', '/trainer'],
      trainer: ['/trainer'],
      nutritionist: ['/nutritionist', '/admin/members'],
      cafe: ['/cafe'],
      maintenance: ['/maintenance', '/vendors'],
      housekeeping: ['/housekeeping'],
      assistant_manager: ['/assistant-manager', '/admin/members'],
      hrm: ['/hrm', '/admin/staff'],
      studio_manager: ['/admin/classes', '/studio']
    };

    const userRole = (token.role as string)?.toLowerCase() || '';
    
    // Special handling for superadmin and super_admin - they have access to everything
    if (userRole === 'superadmin' || userRole === 'super_admin') {
      return NextResponse.next();
    }
    
    // Check if user has access to the requested path
    const hasAccess = rolePaths[userRole]?.some(path => 
      pathname.startsWith(path)
    );

    if (!hasAccess) {
      return NextResponse.redirect(new URL('/unauthorized', req.url));
    }

    return NextResponse.next();
  },
  {
    callbacks: {
      authorized: ({ token }) => !!token,
    },
  }
);

export const config = {
  matcher: [
    '/admin/:path*',
    '/operations/:path*',
    '/accounting/:path*',
    '/accountant/:path*',
    '/front-desk/:path*',
    '/back-office/:path*',
    '/floor-supervisor/:path*',
    '/pt-manager/:path*',
    '/trainer/:path*',
    '/nutritionist/:path*',
    '/cafe/:path*',
    '/maintenance/:path*',
    '/housekeeping/:path*',
    '/assistant-manager/:path*',
    '/hrm/:path*',
    '/vendors/:path*',
    '/merchandise/:path*',
    '/transportation/:path*',
    '/studio/:path*',
  ],
};
