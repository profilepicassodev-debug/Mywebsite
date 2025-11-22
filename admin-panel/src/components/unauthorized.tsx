import { AlertCircle } from 'lucide-react';
import { Button } from '@/components/ui/button';
import Link from 'next/link';

export function Unauthorized() {
  return (
    <div className="flex flex-col items-center justify-center min-h-[60vh] space-y-6 text-center px-4">
      <div className="p-4 rounded-full bg-red-100 dark:bg-red-900/30">
        <AlertCircle className="h-12 w-12 text-red-600 dark:text-red-400" />
      </div>
      <div className="space-y-2">
        <h1 className="text-3xl font-bold tracking-tight">Access Denied</h1>
        <p className="text-muted-foreground max-w-md">
          You don't have permission to view this page. Please contact your administrator if you believe this is an error.
        </p>
      </div>
      <div className="flex flex-col sm:flex-row gap-4 pt-4">
        <Button asChild>
          <Link href="/">
            Go to Home
          </Link>
        </Button>
        <Button variant="outline" asChild>
          <Link href="/login">
            Sign in with a different account
          </Link>
        </Button>
      </div>
    </div>
  );
}
