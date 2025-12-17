# eSSL Biometric Device Integration

## Overview
This system integrates eSSL biometric punch machines to automatically track attendance for both members and staff, trigger follow-up notifications, and power dashboard statistics.

## Webhook Endpoint
**URL:** `POST /webhook/essl/punch`

### Configuration in eBioserver
1. Go to Master Settings in eBioserver Application
2. Set Web URL: `https://thexlgymapi.agsapplications.com/webhook/essl/punch`
   (or your deployed backend URL + `/webhook/essl/punch`)
3. (Optional) Set Password: `Thexlgym@2025`
   - eSSL will automatically pad this to 32 characters: `Thexlgym@202511111111111111111`
   - If password is set, data will be encrypted
   - If password is not set, data will be sent unencrypted

### Request Format

#### Encrypted (with password):
```json
{
  "data": "g7SnMsM4vv4EpO50Vc+XmqBMsr4J45bgyEX7U+tZ/ZzpUkfr94mVLNN5QMu+X6+4gnBlHMAomYWdGvxoGP2Yz9k9Ht09CSGUS30t/lo+1p+QOneLNwVsG99AoP3fgJuAcMA3tAEg8mQzoNhDfwHaR7iZJ56IO5NF8ZzyN6gFO6446NOQ+DeGoFHatE1N3EYC"
}
```

#### Unencrypted (without password):
```json
{
  "UserId": "1255",
  "LogDateTime": "2023-05-19 16:27:09",
  "SerialNumber": "AEXY182960104",
  "TransactionMode": "VS_FP",
  "Direction": ""
}
```

### Response Format
```json
{
  "StatusCode": "200",
  "Message": "Success"
}
```

## Database Tables

### 1. `essl_devices`
Stores eSSL device information:
- `serial_number` (unique): Device serial number from eSSL
- `location_id`: Which location this device is at
- `device_name`: Friendly name
- `is_active`: Whether device is currently active

### 2. `essl_user_mapping`
Maps eSSL UserId to members/staff:
- `essl_user_id`: UserId from eSSL device
- `member_id`: Maps to members table (if user_type = 'member')
- `staff_id`: Maps to users table (if user_type = 'staff')
- `user_type`: 'member' or 'staff'
- `device_serial_number`: Which device this mapping is for

### 3. `essl_transactions`
Raw transaction log from eSSL:
- Stores all punch data
- Links to attendance records
- Tracks processing status

## Setup Instructions

### 1. Register Devices
Use the `/essl/devices` endpoint to register each eSSL device:
```bash
POST /essl/devices
{
  "serial_number": "AEXY182960104",
  "location_id": "uuid-of-location",
  "device_name": "Main Entrance Biometric",
  "device_type": "biometric"
}
```

### 2. Map Users
Map eSSL UserIds to your members/staff:
```bash
POST /essl/user-mapping
{
  "essl_user_id": "1255",
  "member_id": "uuid-of-member",  // or staff_id
  "user_type": "member",  // or "staff"
  "device_serial_number": "AEXY182960104"
}
```

### 3. Configure eBioserver
In eBioserver Master Settings:
- Web URL: `https://your-backend-url.vercel.app/webhook/essl/punch`
- Password (optional): `essl1234111111111111111111111111`

## How It Works

1. **Punch Event**: Member/staff punches eSSL device
2. **Webhook**: eSSL sends data to `/webhook/essl/punch`
3. **Decryption**: System decrypts data if password is set
4. **User Mapping**: System looks up eSSL UserId in `essl_user_mapping`
5. **Attendance Creation**:
   - If member: Creates/updates `attendance` record
   - If staff: Creates/updates `staff_attendance` record
6. **Transaction Log**: Saves raw data to `essl_transactions`
7. **Follow-ups**: Triggers automatic follow-up notifications for:
   - Absent members (no attendance in 3+ days)
   - Late arrivals
   - Membership expirations

## Integration Points

### Attendance Tracking
- All attendance records now link to eSSL transactions
- `attendance.check_in_transaction_id` / `check_out_transaction_id`
- `staff_attendance.essl_transaction_id`

### Dashboard Stats
- `/dashboard/stats` - Uses eSSL attendance data
- `/dashboard/attendance-trends` - 7-day trends from eSSL

### Follow-up System
- Automatic follow-ups for absent members
- Late arrival tracking
- Membership expiry reminders

### Back Office
- `/back_office/thumb_attendance` - Shows eSSL attendance data
- `/back_office/absent_members` - Uses eSSL data to find absent members

## API Endpoints

### Webhook
- `POST /webhook/essl/punch` - Receive punch data from eSSL

### Management
- `POST /essl/devices` - Register device
- `GET /essl/devices` - List devices
- `POST /essl/user-mapping` - Map user
- `GET /essl/user-mapping` - List mappings
- `GET /essl/transactions` - View transactions
- `GET /essl/stats` - Get eSSL statistics

### Dashboard
- `GET /dashboard/stats` - Dashboard statistics (uses eSSL data)
- `GET /dashboard/attendance-trends` - Attendance trends

## Environment Variables
No additional environment variables needed. Encryption key is hardcoded as per eSSL documentation: `essl1234111111111111111111111111`

## Testing
You can test the webhook using curl:

```bash
# Unencrypted format
curl -X POST https://your-backend-url.vercel.app/webhook/essl/punch \
  -H "Content-Type: application/json" \
  -d '{
    "UserId": "1255",
    "LogDateTime": "2025-12-10 09:00:00",
    "SerialNumber": "AEXY182960104",
    "TransactionMode": "VS_FP",
    "Direction": ""
  }'
```

## Notes
- If a user is not mapped, the transaction is still saved but marked as unprocessed
- You can manually process unprocessed transactions later after mapping users
- Each device can have different UserIds for the same person (if they're enrolled on multiple devices)
- The system automatically handles check-in/check-out pairing for members
- Staff attendance is tracked per day (one record per staff per day)
