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

    // Define role-based access
    const rolePaths: Record<UserRole, string[]> = {
      super_admin: ['/admin', '/operations', '/accounting', '/front-desk', '/back-office', '/floor-supervisor', '/pt-manager', '/trainer', '/nutritionist', '/cafe', '/maintenance', '/housekeeping', '/assistant-manager'],
      admin: ['/admin', '/operations', '/front-desk'],
      operations: ['/operations'],
      accountant: ['/accounting'],
      front_desk: ['/front-desk'],
      back_office: ['/back-office'],
      floor_supervisor: ['/floor-supervisor'],
      pt_manager: ['/pt-manager'],
      trainer: ['/trainer'],
      nutritionist: ['/nutritionist'],
      cafe: ['/cafe'],
      maintenance: ['/maintenance'],
      housekeeping: ['/housekeeping'],
      assistant_manager: ['/assistant-manager']
    };

    // Check if user has access to the requested path
    const hasAccess = rolePaths[token.role as UserRole]?.some(path => 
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
  ],
};
