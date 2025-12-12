/**
 * Member ID and Serial Number Generator
 * Generates unique membership IDs and sequential serial numbers
 */

/**
 * Generate a unique membership ID
 * Format: XL{YY}{XXXX} where YY is last 2 digits of year, XXXX is sequential number
 */
export function generateMembershipId(sequenceNumber?: number): string {
  const prefix = 'XL';
  const year = new Date().getFullYear().toString().slice(-2);
  
  // If sequence number is provided, use it; otherwise generate random
  if (sequenceNumber !== undefined) {
    const seq = sequenceNumber.toString().padStart(4, '0');
    return `${prefix}${year}${seq}`;
  }
  
  // Fallback: use timestamp-based random number
  const random = Math.floor(Math.random() * 10000).toString().padStart(4, '0');
  return `${prefix}${year}${random}`;
}

/**
 * Generate serial number based on total member count
 * Format: {YYYYMMDD}-{XXXX} where XXXX is sequential number
 */
export function generateSerialNumber(sequenceNumber: number): string {
  const today = new Date();
  const dateStr = today.toISOString().split('T')[0].replace(/-/g, '');
  const seq = sequenceNumber.toString().padStart(4, '0');
  return `${dateStr}-${seq}`;
}

/**
 * Get next sequence number from API
 * This should fetch the count of members from the backend
 */
export async function getNextSequenceNumber(locationId?: string): Promise<number> {
  try {
    const API_URL = process.env.NEXT_PUBLIC_API_URL || "https://xlgym-backend.vercel.app";
    const params = locationId ? `?location_id=${locationId}` : '';
    const response = await fetch(`${API_URL}/members/count${params}`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
      credentials: 'include',
    });
    
    if (response.ok) {
      const data = await response.json();
      return (data.count || 0) + 1;
    }
  } catch (error) {
    console.warn('Failed to fetch member count, using timestamp-based sequence:', error);
  }
  
  // Fallback: use timestamp-based sequence
  return Math.floor(Date.now() / 1000) % 10000;
}

/**
 * Auto-generate both Sr. No. and Membership ID
 */
export async function generateMemberIdentifiers(locationId?: string): Promise<{
  srNo: string;
  membershipId: string;
}> {
  const sequenceNumber = await getNextSequenceNumber(locationId);
  
  return {
    srNo: generateSerialNumber(sequenceNumber),
    membershipId: generateMembershipId(sequenceNumber),
  };
}

