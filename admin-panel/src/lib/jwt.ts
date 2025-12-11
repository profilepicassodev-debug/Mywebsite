import { SignJWT, jwtVerify } from 'jose';

const JWT_SECRET = new TextEncoder().encode(
  process.env.JWT_SECRET || 'your-super-secret-jwt-key-change-this-in-production'
);

const JWT_REFRESH_SECRET = new TextEncoder().encode(
  process.env.JWT_REFRESH_SECRET || 'your-super-secret-refresh-key-change-this-in-production'
);

export interface JWTPayload {
  userId: string;
  email: string;
  role: string;
  permissions?: string[];
  location_id?: string;
}

/**
 * Generate an access token (24 hours - longer to prevent frequent timeouts)
 */
export async function generateAccessToken(payload: JWTPayload): Promise<string> {
  return await new SignJWT({ ...payload })
    .setProtectedHeader({ alg: 'HS256' })
    .setIssuedAt()
    .setExpirationTime('24h') // Increased from 15m to 24h to prevent frequent timeouts
    .setIssuer('thexl-gym-admin')
    .setAudience('thexl-gym-users')
    .sign(JWT_SECRET);
}

/**
 * Generate a refresh token (long-lived, 7 days)
 */
export async function generateRefreshToken(payload: JWTPayload): Promise<string> {
  return await new SignJWT({ userId: payload.userId, email: payload.email })
    .setProtectedHeader({ alg: 'HS256' })
    .setIssuedAt()
    .setExpirationTime('7d')
    .setIssuer('thexl-gym-admin')
    .setAudience('thexl-gym-users')
    .sign(JWT_REFRESH_SECRET);
}

/**
 * Verify an access token
 */
export async function verifyAccessToken(token: string): Promise<JWTPayload | null> {
  try {
    const { payload } = await jwtVerify(token, JWT_SECRET, {
      issuer: 'thexl-gym-admin',
      audience: 'thexl-gym-users',
    });
    
    return payload as unknown as JWTPayload;
  } catch (error) {
    console.error('Access token verification failed:', error);
    return null;
  }
}

/**
 * Verify a refresh token
 */
export async function verifyRefreshToken(token: string): Promise<{ userId: string; email: string } | null> {
  try {
    const { payload } = await jwtVerify(token, JWT_REFRESH_SECRET, {
      issuer: 'thexl-gym-admin',
      audience: 'thexl-gym-users',
    });
    
    return payload as unknown as { userId: string; email: string };
  } catch (error) {
    console.error('Refresh token verification failed:', error);
    return null;
  }
}

/**
 * Generate both access and refresh tokens
 */
export async function generateTokenPair(payload: JWTPayload): Promise<{
  accessToken: string;
  refreshToken: string;
}> {
  const [accessToken, refreshToken] = await Promise.all([
    generateAccessToken(payload),
    generateRefreshToken(payload),
  ]);

  return { accessToken, refreshToken };
}
