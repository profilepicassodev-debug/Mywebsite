import { NextResponse } from 'next/server';
import { verifyRefreshToken, generateAccessToken } from '@/lib/jwt';

export async function POST(request: Request) {
  try {
    const { refreshToken } = await request.json();

    if (!refreshToken) {
      return NextResponse.json(
        { message: 'Refresh token is required' },
        { status: 400 }
      );
    }

    // Verify refresh token
    const payload = await verifyRefreshToken(refreshToken);

    if (!payload) {
      return NextResponse.json(
        { message: 'Invalid or expired refresh token' },
        { status: 401 }
      );
    }

    // TODO: Fetch user details from database to get role and permissions
    // For now, we'll use mock data
    const user = {
      userId: payload.userId,
      email: payload.email,
      role: 'admin', // This should come from database
      permissions: ['manage_staff', 'manage_members'] // This should come from database
    };

    // Generate new access token
    const accessToken = await generateAccessToken(user);

    return NextResponse.json({
      accessToken,
      refreshToken, // Return the same refresh token
    });
  } catch (error) {
    console.error('Token refresh error:', error);
    return NextResponse.json(
      { message: 'Failed to refresh token' },
      { status: 500 }
    );
  }
}
