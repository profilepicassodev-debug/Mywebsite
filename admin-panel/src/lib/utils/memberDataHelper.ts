/**
 * Helper function to standardize member data fetching from API responses
 * Handles both paginated format {data: [...], pagination: {...}} and direct array format
 */
export function normalizeMemberData(response: any): any[] {
  let membersData: any[] = []
  
  if (response?.data) {
    if (Array.isArray(response.data)) {
      membersData = response.data
    } else if (response.data?.data && Array.isArray(response.data.data)) {
      // Paginated format: { data: [...], pagination: {...} }
      membersData = response.data.data
    }
  } else if (Array.isArray(response)) {
    membersData = response
  }
  
  return membersData
}

/**
 * Helper to get member display name (handles full_name, first_name/last_name, or name)
 */
export function getMemberDisplayName(member: any): string {
  return member?.full_name || 
         `${member?.first_name || ''} ${member?.last_name || ''}`.trim() || 
         member?.name || 
         'Unknown'
}

/**
 * Helper to filter members by location (with fallback)
 */
export function filterMembersByLocation(members: any[], locationId: string | null | undefined): any[] {
  if (!locationId) return members
  return members.filter((m: any) => !m.location_id || m.location_id === locationId)
}

