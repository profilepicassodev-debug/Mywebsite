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
    const allPaths = ['/admin', '/operations', '/accounting', '/accountant', '/front-desk', '/back-office', '/floor-supervisor', '/pt-manager', '/trainer', '/nutritionist', '/cafe', '/housekeeping', '/assistant-manager', '/hrm', '/vendors', '/merchandise'];
    
    const rolePaths: Record<string, string[]> = {
      superadmin: allPaths,
      'super_admin': allPaths,
      'super-admin': allPaths, // Handle hyphenated version
      admin: ['/admin', '/operations', '/front-desk', '/hrm', '/vendors', '/merchandise', '/nutritionist', '/cafe', '/admin/classes'],
      'Admin': ['/admin', '/operations', '/front-desk', '/hrm', '/vendors', '/merchandise', '/nutritionist', '/cafe', '/admin/classes'], // Handle capitalized
      operations: ['/operations', '/floor-supervisor', '/trainer', '/vendors', '/admin/classes'], // Operations includes floor supervisor functions
      accountant: ['/accounting', '/accountant'],
      front_desk: ['/front-desk', '/admin/members', '/admin/enquiries', '/admin/payments', '/admin/classes'],
      back_office: ['/back-office'],
      floor_supervisor: ['/operations', '/floor-supervisor', '/trainer'], // Redirect to operations
      pt_manager: ['/pt-manager', '/trainer', '/admin/classes'],
      trainer: ['/trainer'],
      nutritionist: ['/nutritionist', '/admin/members'],
      cafe: ['/cafe'],
      housekeeping: ['/housekeeping'],
      assistant_manager: ['/assistant-manager', '/admin/members'],
      hrm: ['/hrm', '/admin/staff'],
      studio_manager: ['/admin/classes', '/studio']
    };

    // Normalize role - handle both original and lowercase versions
    const originalRole = (token.role as string) || '';
    const userRole = originalRole.toLowerCase().trim();
    
    // Special handling for superadmin and super_admin - they have access to everything
    if (userRole === 'superadmin' || userRole === 'super_admin' || userRole === 'super-admin') {
      return NextResponse.next();
    }
    
    // Explicit check for admin role accessing nutritionist routes
    if (userRole === 'admin' && pathname.startsWith('/nutritionist')) {
      return NextResponse.next();
    }
    
    // Check both lowercase and original role in rolePaths
    const allowedPaths = rolePaths[userRole] || rolePaths[originalRole] || [];
    const hasAccess = allowedPaths.some(path => 
      pathname.startsWith(path)
    );

    if (!hasAccess) {
      // Log for debugging - this will appear in server logs
      console.error('🚫 [MIDDLEWARE] Access denied:', {
        pathname,
        originalRole: `"${originalRole}"`,
        userRole: `"${userRole}"`,
        allowedPaths,
        hasAccess,
        rolePathsKeys: Object.keys(rolePaths),
        tokenRoleType: typeof token.role,
        tokenKeys: Object.keys(token)
      });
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
    '/housekeeping/:path*',
    '/assistant-manager/:path*',
    '/hrm/:path*',
    '/vendors/:path*',
    '/merchandise/:path*',
    '/studio/:path*',
  ],
};
