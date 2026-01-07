'use client';

import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';

export default function PaymentsPage() {
  const router = useRouter();
  const { data: session, status } = useSession();

  useEffect(() => {
    if (status === 'loading') return;

    // Redirect based on user role to the appropriate payments page
    const role = session?.user?.role?.toLowerCase();
    
    if (role === 'front_desk' || role === 'front-desk') {
      router.replace('/front-desk/payments');
    } else if (role === 'accountant') {
      router.replace('/accounting/payments');
    } else {
      // Default to admin payments for admin, superadmin, etc.
      router.replace('/admin/payments');
    }
  }, [session, status, router]);

  // Show loading state while redirecting
  return (
    <div className="flex items-center justify-center min-h-screen">
      <div className="text-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto mb-4"></div>
        <p className="text-gray-600">Redirecting to payments...</p>
      </div>
    </div>
  );
}
