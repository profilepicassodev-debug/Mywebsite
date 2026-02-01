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
    const allPaths = ['/admin', '/operations', '/accounting', '/accountant', '/manager', '/floor-supervisor', '/front-desk', '/back-office', '/pt-manager', '/trainer', '/nutritionist', '/cafe', '/vendors', '/merchandise', '/notifications']; // Operations manager removed - admin has access
    
    const rolePaths: Record<string, string[]> = {
      superadmin: allPaths,
      'super_admin': allPaths,
      'super-admin': allPaths, // Handle hyphenated version
      admin: ['/admin', '/operations', '/front-desk', '/vendors', '/merchandise', '/nutritionist', '/cafe', '/admin/classes', '/trainer'], // Operations manager removed - admin has all operations access
      'Admin': ['/admin', '/operations', '/front-desk', '/vendors', '/merchandise', '/nutritionist', '/cafe', '/admin/classes', '/trainer'], // Handle capitalized, operations manager removed
      accountant: ['/accounting', '/accountant'],
      manager: ['/manager', '/accountant', '/accounting', '/front-desk', '/back-office', '/nutritionist', '/cafe'],
      front_desk: ['/front-desk', '/admin/members', '/admin/enquiries', '/admin/payments', '/admin/classes'],
      back_office: ['/back-office'],
      pt_manager: ['/pt-manager', '/trainer', '/admin/classes'],
      trainer: ['/trainer', '/pt-manager/fitness-scheduler', '/pt-manager/progress-card', '/front-desk/pt-record-card'],
      nutritionist: ['/nutritionist', '/admin/members', '/member/progress-cards', '/front-desk/pt-record-card'],
      member: ['/front-desk/pt-record-card', '/member/fitness-schedules', '/member/progress-cards'],
      cafe: ['/cafe'],
      floor_supervisor: ['/operations', '/trainer', '/pt-manager', '/front-desk', '/floor-supervisor'],
      // hrm: ['/hrm', '/admin/staff'], // HRM disabled
      studio_manager: ['/admin/classes', '/admin', '/studio']
    };

    // Normalize role - handle both original and lowercase versions
    const originalRole = (token.role as string) || '';
    const userRole = originalRole.toLowerCase().trim();
    
    // Allow all authenticated users to access their profile
    if (pathname.startsWith('/profile')) {
      return NextResponse.next();
    }
    
    // If role is missing, empty, or 'member' (default for new users), redirect to profile
    // This handles the case where a new user's role hasn't been set yet or is set to 'member'
    if (!originalRole || !userRole || userRole === 'member') {
      console.warn('⚠️ [MIDDLEWARE] User has no role or member role (new user):', {
        pathname,
        originalRole: `"${originalRole}"`,
        userRole: `"${userRole}"`,
        tokenId: token.id,
        tokenEmail: token.email
      });
      // Allow access to profile page so user can see their account
      if (pathname.startsWith('/profile')) {
        return NextResponse.next();
      }
      // For other pages, redirect to profile instead of /unauthorized
      // This is better as it gives user a chance to see their account and doesn't show 403 error
      return NextResponse.redirect(new URL('/profile', req.url));
    }
    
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
    '/manager/:path*',
    '/floor-supervisor/:path*',
    '/front-desk/:path*',
    '/back-office/:path*',
    '/pt-manager/:path*',
    '/trainer/:path*',
    '/nutritionist/:path*',
    '/cafe/:path*',
    '/vendors/:path*',
    '/merchandise/:path*',
    '/studio/:path*',
    '/notifications/:path*',
    '/profile/:path*',
    '/member/:path*',
  ],
};
