import { AuthOptions } from 'next-auth';
import CredentialsProvider from 'next-auth/providers/credentials';
import { generateTokenPair, verifyAccessToken } from './jwt';
import bcrypt from 'bcryptjs';

// This would typically come from your database
// For now, we'll use a simple in-memory store or you can connect to your backend
interface User {
  id: string;
  email: string;
  password: string;
  name: string;
  role: string;
  permissions: string[];
  location_id?: string;
}

// Mock user database - Replace this with actual database calls
// Password for all users: TheXL@Gym2024!Secure
const users: User[] = [
  {
    id: '0',
    email: 'superadmin@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma', // bcrypt hash of 'TheXL@Gym2024!Secure'
    name: 'Super Admin',
    role: 'superadmin',
    permissions: ['manage_locations', 'manage_staff', 'manage_members', 'manage_classes', 'manage_payments', 'view_reports', 'manage_inventory', 'view_all_locations'],
    location_id: undefined // Superadmin has access to all locations
  },
  {
    id: '1',
    email: 'admin@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma', // bcrypt hash of 'TheXL@Gym2024!Secure'
    name: 'Admin User',
    role: 'admin',
    permissions: ['manage_staff', 'manage_members', 'manage_classes', 'manage_payments', 'view_reports', 'manage_inventory'],
    location_id: 'location_1' // Example location ID
  },
  {
    id: '2',
    email: 'accountant@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Accountant',
    role: 'accountant',
    permissions: ['payment:read', 'payment:write', 'report:view']
  },
  {
    id: '3',
    email: 'frontdesk@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Front Desk Staff',
    role: 'front_desk',
    permissions: ['member:read', 'member:write', 'booking:read', 'booking:write']
  },
  {
    id: '4',
    email: 'backoffice@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Back Office Staff',
    role: 'back_office',
    permissions: ['member:read', 'attendance:read', 'attendance:write']
  },
  {
    id: '5',
    email: 'operations@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Operations Manager',
    role: 'operations',
    permissions: ['staff:read', 'member:read', 'report:view']
  },
  {
    id: '6',
    email: 'trainer@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Trainer',
    role: 'trainer',
    permissions: ['member:read', 'workout:read', 'workout:write']
  },
  {
    id: '7',
    email: 'nutritionist@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Nutritionist',
    role: 'nutritionist',
    permissions: ['member:read', 'nutrition:read', 'nutrition:write']
  },
  {
    id: '8',
    email: 'ptmanager@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'PT Manager',
    role: 'pt_manager',
    permissions: ['pt:read', 'pt:write', 'trainer:read', 'trainer:write']
  },
  {
    id: '9',
    email: 'floorsupervisor@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Floor Supervisor',
    role: 'floor_supervisor',
    permissions: ['trainer:read', 'leave:approve']
  },
  {
    id: '10',
    email: 'cafe@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Cafe Staff',
    role: 'cafe',
    permissions: ['cafe:read', 'cafe:write', 'menu:read', 'menu:write']
  },
  {
    id: '11',
    email: 'maintenance@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'Maintenance Staff',
    role: 'maintenance',
    permissions: ['maintenance:read', 'maintenance:write', 'vendor:read']
  },
  {
    id: '12',
    email: 'hrm@thexlgym.com',
    password: '$2b$10$LrgsalcB1tJc9GIbsN7L.eDpOz4tepWP48nUJb8Zjj515JcVvq7Ma',
    name: 'HR Manager',
    role: 'hrm',
    permissions: ['staff:read', 'staff:write', 'salary:read', 'salary:write']
  }
];

// Helper function to find user by email
async function getUserByEmail(email: string): Promise<User | null> {
  // TODO: Replace with actual database query
  // Example: const user = await db.user.findUnique({ where: { email } });
  return users.find(u => u.email === email) || null;
}

// Helper function to verify password
async function verifyPassword(password: string, hashedPassword: string): Promise<boolean> {
  return await bcrypt.compare(password, hashedPassword);
}

declare module 'next-auth' {
  interface Session {
    user: {
      id: string;
      email: string;
      name: string;
      role: string;
      permissions: string[];
      location_id?: string;
    };
    accessToken: string;
    refreshToken: string;
  }

  interface User {
    id: string;
    email: string;
    name: string;
    role: string;
    permissions: string[];
    location_id?: string;
  }
}

declare module 'next-auth/jwt' {
  interface JWT {
    id: string;
    email: string;
    name: string;
    role: string;
    permissions: string[];
    location_id?: string;
    accessToken: string;
    refreshToken: string;
  }
}

export const authOptions: AuthOptions = {
  providers: [
    CredentialsProvider({
      name: 'Credentials',
      credentials: {
        email: { label: 'Email', type: 'email', placeholder: 'admin@thexlgym.com' },
        password: { label: 'Password', type: 'password' }
      },
      async authorize(credentials) {
        console.log('🔐 [AUTH] Authorize called with:', { email: credentials?.email });
        
        if (!credentials?.email || !credentials?.password) {
          console.error('❌ [AUTH] Missing credentials');
          throw new Error('Email and password are required');
        }

        // Find user by email
        const user = await getUserByEmail(credentials.email);
        console.log('🔐 [AUTH] User found:', user ? 'Yes' : 'No');
        
        if (!user) {
          console.error('❌ [AUTH] User not found');
          throw new Error('Invalid email or password');
        }

        // Verify password
        const isValidPassword = await verifyPassword(credentials.password, user.password);
        console.log('🔐 [AUTH] Password valid:', isValidPassword);
        
        if (!isValidPassword) {
          console.error('❌ [AUTH] Invalid password');
          throw new Error('Invalid email or password');
        }

        // Generate JWT tokens
        const { accessToken, refreshToken } = await generateTokenPair({
          userId: user.id,
          email: user.email,
          role: user.role,
          permissions: user.permissions,
          location_id: user.location_id
        });

        console.log('✅ [AUTH] Login successful for:', user.email);

        return {
          id: user.id,
          email: user.email,
          name: user.name,
          role: user.role,
          permissions: user.permissions,
          location_id: user.location_id,
          accessToken,
          refreshToken
        } as any;
      },
    }),
  ],
  session: {
    strategy: 'jwt',
    maxAge: 7 * 24 * 60 * 60, // 7 days
  },
  callbacks: {
    async jwt({ token, user, account }) {
      // Initial sign in
      if (user) {
        token.id = user.id;
        token.email = user.email;
        token.name = user.name;
        token.role = user.role;
        token.permissions = user.permissions;
        token.location_id = (user as any).location_id;
        token.accessToken = (user as any).accessToken;
        token.refreshToken = (user as any).refreshToken;
        
        // Debug log to verify user data is correct
        console.log('🔐 [JWT] Token created for:', {
          email: user.email,
          name: user.name,
          role: user.role
        });
      }
      
      return token;
    },
    async session({ session, token }) {
      if (token) {
        // Ensure all user data is properly set from token
        session.user = {
          id: token.id as string,
          email: (token.email as string) || '',
          name: (token.name as string) || '',
          role: (token.role as string) || '',
          permissions: (token.permissions as string[]) || [],
          location_id: (token.location_id as string) || undefined
        };
        session.accessToken = token.accessToken as string;
        session.refreshToken = token.refreshToken as string;
        
        // Debug log to verify email is correct
        console.log('🔐 [SESSION] Session created for:', {
          email: session.user.email,
          name: session.user.name,
          role: session.user.role
        });
      }
      
      return session;
    },
  },
  pages: {
    signIn: '/login',
    error: '/login',
  },
  secret: process.env.NEXTAUTH_SECRET || 'fallback-secret-for-build-only-change-in-production',
  debug: process.env.NODE_ENV === 'development',
};

export default authOptions;
