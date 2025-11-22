import { NextResponse } from 'next/server';
import api from '@/lib/api';

/**
 * User registration endpoint
 * This proxies to the backend API which uses Firestore
 * Note: Backend should handle user creation via /users endpoint or similar
 */
export async function POST(req: Request) {
  try {
    const { name, email, password, role } = await req.json();

    // For now, user registration should be done through admin panel
    // or we need to add a proper user creation endpoint in the backend
    // Since we're using Firestore, user creation should go through the backend
    
    // TODO: Add proper user creation endpoint in backend
    // For now, return error suggesting to use admin panel for user creation
    return NextResponse.json(
      { error: 'User registration should be done through the admin panel. Please contact an administrator.' },
      { status: 400 }
    );
  } catch (error: any) {
    console.error('Registration error:', error);
    return NextResponse.json(
      { error: 'Error processing registration request' },
      { status: 500 }
    );
  }
}
