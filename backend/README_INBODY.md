# InBody BC Machine Integration

This document describes the InBody BC (Body Composition) machine integration with TheXL Gym application.

## Overview

The InBody integration allows automatic receipt of body composition measurements from InBody devices, stores them in the database, and displays them across the application for admins, super admins, front desk, and nutritionists.

## Database Tables

### `inbody_devices`
Stores InBody device information:
- Device name, model, serial number
- Location assignment
- API endpoint, account name, API key
- Installation and sync information

### `inbody_user_mapping`
Maps InBody UserID/UserToken to gym members:
- `inbody_user_id`: Local UserID from device (location-specific)
- `inbody_user_token`: Global UserToken (phone number - searches all locations)
- Links to `members` table
- Can be device-specific or global

### `inbody_measurements`
Stores all InBody measurement data:
- Full raw JSON data from InBody API
- Extracted common metrics (weight, BMI, body fat, muscle mass, etc.)
- Links to member and device
- Report generation status

### `inbody_reports`
Stores generated PDF reports:
- Links to measurements
- File URLs and metadata
- Download/share tracking

## Webhook Configuration

### Device Setup
In the InBody device configuration (as shown in your screenshot):
- **Server URL**: `https://thexlgymapi.agsapplications.com`
- **InBody Data(API)**: `setinbodydata`
- **Content-Type**: `application/json`
- **Charset**: `utf-8`
- **Account**: Your InBody account name
- **API-KEY**: Your InBody API key (from LookinBody Web)

### Endpoints

1. **POST /setinbodydata** (Root level - for device compatibility)
   - Receives InBody measurement data
   - Headers: `Account`, `API-KEY`
   - Body: JSON data from InBody device

2. **POST /webhook/inbody/setinbodydata** (Alternative endpoint)
   - Same functionality as above

3. **GET /webhook/inbody/test** (Connection test)
   - Tests InBody API connection
   - Returns success if headers are valid

## API Endpoints

### Device Management
- `GET /inbody/devices` - List all InBody devices
- `POST /inbody/devices` - Create new device entry

### Measurements
- `GET /inbody/measurements` - Get measurements (optionally filtered by member)
- `GET /inbody/measurements/{id}` - Get specific measurement details
- `GET /inbody/members/{member_id}/measurements` - Get all measurements for a member

### User Mapping
- `GET /inbody/user-mapping` - Get all user mappings
- `POST /inbody/user-mapping` - Create new mapping

### Statistics
- `GET /inbody/stats` - Get InBody statistics (today's measurements, totals, etc.)

### Reports
- `POST /inbody/reports/{measurement_id}/generate` - Generate PDF report
- `GET /inbody/reports/{report_id}/download` - Download report
- `POST /inbody/reports/{report_id}/share` - Share report with member

## Frontend Pages

### Admin/Super Admin
- `/admin/inbody` - View all InBody measurements
- `/admin/inbody/[id]` - View specific measurement details
- `/admin/inbody/user-mapping` - Manage InBody user mappings

### Front Desk
- Accessible via `/admin/inbody` (same as admin)

### Nutritionist
- Accessible via `/admin/inbody` (same as admin)

### Member Detail Pages
- `/admin/members/[id]` - Shows InBody measurements section for each member

## Data Flow

1. **Measurement Taken**: Member uses InBody device
2. **Device Sends Data**: InBody device sends JSON data to `/setinbodydata` endpoint
3. **Webhook Processing**:
   - Extracts UserID or UserToken (phone)
   - Looks up member from `inbody_user_mapping`
   - Saves measurement to `inbody_measurements` table
   - Extracts common metrics for easy querying
4. **Data Available**: Measurement appears in:
   - Admin InBody page
   - Member detail page
   - Nutritionist dashboard
   - Front desk view

## User Mapping

Before measurements can be received, you must map InBody users to gym members:

1. Go to `/admin/inbody/user-mapping`
2. Create mapping with:
   - Member selection
   - InBody UserID (from device)
   - InBody UserToken (phone number - optional, for global search)
   - Device (optional)

**Note**: 
- UserID is location-specific (searches only that device's location)
- UserToken (phone) is global (searches across all connected locations)

## Report Generation & Sharing

1. **Generate Report**: 
   - Click "Generate Report" on measurement detail page
   - Creates PDF report (TODO: Implement actual PDF generation)

2. **Download Report**:
   - Click download button
   - Opens PDF in new tab

3. **Share with Member**:
   - Click share button
   - Marks report as shared
   - Member can access via their portal (if implemented)

## Location-Based Filtering

- Admins see only their location's data
- Super admins see all locations' data
- Front desk sees their location's data
- Nutritionists see their assigned members' data

## Sample Data

The schema includes sample data for:
- 2 InBody devices (Sangli and Kolhapur)
- 2 user mappings (example members)

## Next Steps

1. **Configure InBody Device**: 
   - Set Server URL to your backend URL
   - Set API endpoint to `setinbodydata`
   - Add Account and API-KEY headers

2. **Map Users**: 
   - Create mappings for all members who will use InBody
   - Use UserID for location-specific, UserToken for global

3. **Test Integration**:
   - Take a test measurement
   - Verify data appears in `/admin/inbody`
   - Check member detail page shows measurement

4. **Generate Reports** (TODO):
   - Implement PDF generation from measurement data
   - Use InBody report templates or create custom

## Troubleshooting

- **No member found**: Check user mapping exists
- **Data not appearing**: Check webhook endpoint is accessible
- **401 errors**: Verify Account and API-KEY headers are set correctly
- **Missing metrics**: Check raw_data JSON structure matches expected format
