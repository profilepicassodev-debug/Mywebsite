# Location-Based Roles Summary

## Role Structure

### 1. Superadmin (One Global Admin)
- **Email**: `superadmin@thexlgym.com`
- **Role**: `superadmin`
- **Location**: `NULL` (can monitor and manage everything across all locations)
- **Access**: Full access to all locations (Sangli and Kolhapur)
- **Purpose**: Monitor, see, and manage everything across all locations

### 2. Location Admins (Location-Specific)
- **Sangli Admin**: `admin.sangli@thexlgym.com` (role: `admin`, location: Sangli)
- **Kolhapur Admin**: `admin.kolhapur@thexlgym.com` (role: `admin`, location: Kolhapur)
- **Access**: Full access to their respective location only
- **Purpose**: Manage everything within their location

### 3. Location-Based Roles (All Have Location Assignment)

All roles now have location_id assigned. When logged in, users see their location context (e.g., "Front Desk - Sangli Location").

#### Front Desk
- **Sangli**: `frontdesk.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `frontdesk.kolhapur@thexlgym.com` (location: Kolhapur)
- **Generic (for testing)**: `frontdesk@thexlgym.com` (location: Sangli)

#### Operations Manager
- **Sangli**: `operations.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `operations.kolhapur@thexlgym.com` (location: Kolhapur)

#### Back Office
- **Sangli**: `backoffice.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `backoffice.kolhapur@thexlgym.com` (location: Kolhapur)

#### Cafe
- **Sangli**: `cafe.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `cafe.kolhapur@thexlgym.com` (location: Kolhapur)

#### Nutritionist
- **Sangli**: `nutritionist.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `nutritionist.kolhapur@thexlgym.com` (location: Kolhapur)

#### PT Manager
- **Sangli**: `ptmanager.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `ptmanager.kolhapur@thexlgym.com` (location: Kolhapur)

#### Trainer
- **Sangli**: `trainer.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `trainer.kolhapur@thexlgym.com` (location: Kolhapur)

#### Maintenance
- **Sangli**: `maintenance.sangli@thexlgym.com` (location: Sangli)
- **Kolhapur**: `maintenance.kolhapur@thexlgym.com` (location: Kolhapur)

#### Studio Manager
- **Sangli**: `studio.sangli@thexlgym.com` (location: Sangli)

### 4. Cross-Location Roles (No Location Assignment)

These roles work across all locations:

#### Accountant
- **Email**: `accountant@thexlgym.com`
- **Location**: `NULL` (works across all locations)

#### HRM
- **Email**: `hrm@thexlgym.com`
- **Location**: `NULL` (works across all locations)

## Data Isolation

### Location-Based Data
- **Sangli**: All data created by Sangli users stays within Sangli admin controls
- **Kolhapur**: All data created by Kolhapur users stays within Kolhapur admin controls
- **Superadmin**: Can see and manage data from both locations

### How It Works
1. When a user logs in, their `location_id` is set based on their user record
2. All data created by that user is automatically tagged with their `location_id`
3. Location admins can only see/manage data from their location
4. Superadmin can see/manage data from all locations

## Password
All users have the same default password: `TheXL@Gym2024!Secure`

## Summary

✅ **Superadmin**: One global admin (`superadmin@thexlgym.com`) - monitors everything
✅ **Location Admins**: Sangli and Kolhapur admins (`admin` role) - manage their location
✅ **All Roles Have Location**: Front desk, operations, back office, cafe, etc. all have location_id
✅ **Data Isolation**: Sangli data stays in Sangli, Kolhapur data stays in Kolhapur
✅ **Superadmin Access**: Can monitor and manage everything across all locations

