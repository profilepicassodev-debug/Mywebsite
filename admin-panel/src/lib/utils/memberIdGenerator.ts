/**
 * Member ID and Serial Number Generator
 * Generates unique membership IDs and sequential serial numbers
 */

/**
 * Generate a unique membership ID
 * Format: TG0000XXXX where XXXX is sequential number (4 digits)
 * Database uses TG prefix with 4 leading zeros followed by 4-digit sequence number
 * Example: TG00001858 (highest in DB), TG00000002 (lowest in DB)
 */
export function generateMembershipId(sequenceNumber?: number): string {
  const prefix = 'TG';
  
  // If sequence number is provided, use it; otherwise generate random
  if (sequenceNumber !== undefined) {
    // Format: TG + 0000 + 4-digit sequence number
    // e.g., TG00001859 (next after TG00001858)
    const seq = sequenceNumber.toString().padStart(4, '0');
    return `${prefix}0000${seq}`;
  }
  
  // Fallback: use timestamp-based random number
  const random = Math.floor(Math.random() * 10000).toString().padStart(4, '0');
  return `${prefix}0000${random}`;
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
    const API_URL = process.env.NEXT_PUBLIC_API_URL || "https://backend-ten-phi-91.vercel.app";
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

