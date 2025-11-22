import { NextResponse } from 'next/server';
import { getServerSession } from 'next-auth/next';
import { authOptions } from '@/lib/auth';
import { verifyAccessToken } from '@/lib/jwt';

interface StaffMember {
  id?: string;
  name: string;
  email: string;
  phone: string;
  role: string;
  status: 'active' | 'inactive' | 'on_leave' | 'terminated';
  hireDate: string;
  dateOfBirth?: string;
  address?: string;
  emergencyContact?: string;
  emergencyPhone?: string;
  permissions: string[];
  notes?: string;
  profileImage?: string;
  lastActive?: string;
  createdAt?: string;
  updatedAt?: string;
}

// Mock staff database - Replace with actual database
let staffDatabase: StaffMember[] = [
  {
    id: '1',
    name: 'John Doe',
    email: 'john@thexlgym.com',
    phone: '+1234567890',
    role: 'admin',
    status: 'active',
    hireDate: '2024-01-01',
    permissions: ['manage_staff', 'manage_members', 'manage_classes'],
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  }
];

// Helper function to verify JWT from request
async function verifyRequest(request: Request) {
  const authHeader = request.headers.get('authorization');
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return null;
  }

  const token = authHeader.substring(7);
  return await verifyAccessToken(token);
}

// GET /api/staff
export async function GET(request: Request) {
  try {
    // Verify JWT token
    const payload = await verifyRequest(request);
    
    if (!payload) {
      return NextResponse.json(
        { message: 'Unauthorized' },
        { status: 401 }
      );
    }

    // Check if user has admin role
    if (payload.role !== 'admin') {
      return NextResponse.json(
        { message: 'Forbidden - Admin access required' },
        { status: 403 }
      );
    }

    // TODO: Fetch from actual database
    // const staff = await db.staff.findMany();
    
    return NextResponse.json(staffDatabase);
  } catch (error) {
    console.error('Error fetching staff:', error);
    return NextResponse.json(
      { message: 'Internal server error' },
      { status: 500 }
    );
  }
}

// POST /api/staff
export async function POST(request: Request) {
  try {
    // Verify JWT token
    const payload = await verifyRequest(request);
    
    if (!payload) {
      return NextResponse.json(
        { message: 'Unauthorized' },
        { status: 401 }
      );
    }

    // Check if user has admin role
    if (payload.role !== 'admin') {
      return NextResponse.json(
        { message: 'Forbidden - Admin access required' },
        { status: 403 }
      );
    }

    const data = await request.json();
    const now = new Date().toISOString();
    
    // TODO: Create user account and hash password
    // const hashedPassword = await bcrypt.hash(generateTemporaryPassword(), 10);
    
    // Create staff member
    const newStaff: StaffMember = {
      id: Date.now().toString(), // Replace with proper ID generation
      ...data,
      createdAt: now,
      updatedAt: now,
    };

    // TODO: Save to actual database
    // await db.staff.create({ data: newStaff });
    staffDatabase.push(newStaff);

    return NextResponse.json(newStaff, { status: 201 });
  } catch (error: any) {
    console.error('Error creating staff:', error);
    return NextResponse.json(
      { message: error.message || 'Failed to create staff' },
      { status: 500 }
    );
  }
}

// Helper function to generate temporary password
function generateTemporaryPassword(): string {
  const length = 12;
  const charset = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*';
  let password = '';
  for (let i = 0; i < length; i++) {
    password += charset.charAt(Math.floor(Math.random() * charset.length));
  }
  return password;
}
