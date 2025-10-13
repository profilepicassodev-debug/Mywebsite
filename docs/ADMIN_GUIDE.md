# TheXL Gym - Admin Guide

## Table of Contents
1. [Introduction](#introduction)
2. [Staff Management](#staff-management)
3. [Payment Management](#payment-management)
4. [Audit Trail](#audit-trail)
5. [Reports Suite](#reports-suite)
6. [System Configuration](#system-configuration)
7. [Integrations](#integrations)
8. [Export Utilities](#export-utilities)

---

## Introduction

Welcome to TheXL Gym Management System. This guide covers the administrator features and workflows available in the app.

### Admin Dashboard
The admin dashboard provides a centralized view of:
- Quick stats (members, revenue, attendance)
- Recent activities
- System alerts
- Quick actions for common tasks

---

## Staff Management

### Adding New Staff
1. Navigate to **Admin Dashboard → Staff Management**
2. Tap the **+ icon** in the app bar
3. Fill in staff details:
   - Name
   - Email
   - Phone
   - Role (Trainer, Nutritionist, Front Desk, Cafe)
   - Specialization (for Trainers)
4. Tap **Add Staff**

### Assigning Roles
1. Open **Staff Management**
2. Tap on a staff member
3. Select **Assign Role**
4. Choose the new role
5. Confirm assignment

### Revoking Roles
1. Open **Staff Management**
2. Tap on a staff member
3. Select **Revoke Role**
4. Confirm revocation

---

## Payment Management

### Viewing Payments
- Navigate to **Admin Dashboard → Payment Management**
- View all payments with filters:
  - Payment type (Membership, PT Session, etc.)
  - Payment mode (Cash, Card, UPI)
  - Date range

### Processing Refunds
1. Open **Payment Management**
2. Tap on a payment record
3. Select **Initiate Refund**
4. Enter refund amount and reason
5. Confirm refund

### Exporting Payment Data
1. Open **Payment Management**
2. Tap **Export** icon
3. Select date range and filters
4. Choose format (CSV, PDF)
5. Export or share

---

## Audit Trail

### Viewing Audit Logs
- Navigate to **Admin Dashboard → Audit Trail**
- View all system events with details:
  - User who performed the action
  - Entity affected (Member, Payment, etc.)
  - Action type (Create, Update, Delete)
  - Timestamp
  - Additional metadata

### Filtering Audit Logs
- Use filters to narrow down events:
  - Entity type
  - Action type
  - Date range
  - User

### Exporting Audit Logs
- Tap **Export** to download audit logs for compliance or review

---

## Reports Suite

The Reports Suite provides comprehensive business intelligence across four key areas:

### 1. Membership Report
- Total members, active members, frozen, expired
- Member details with plan types
- Filter by status and plan
- Export as CSV

### 2. Accounts Report
- Total revenue, pending payments, refunds
- Transaction history
- Filter by date and payment type
- Export as CSV

### 3. Enquiry Report
- Total enquiries, converted, follow-ups, lost
- Enquiry source tracking (Walk-in, Website, Referral)
- Conversion funnel analysis
- Export as CSV

### 4. Attendance Report
- Total check-ins, average daily attendance
- Peak hours analysis
- Absentee tracking
- Export as CSV

**To generate a report:**
1. Navigate to **Reports Suite**
2. Select the report tab
3. Apply filters (date range, status, etc.)
4. Tap **Export** to download

---

## System Configuration

### WhatsApp Templates
- Navigate to **System Config → WhatsApp Templates**
- Configure the business phone number
- Set up default message templates

### SPIVI Integration
- Enter the SPIVI app deep-link URL
- This allows members to book cycling sessions directly

### Absentee Follow-up Rules
- Set the number of days after which absentees are flagged
- Configure follow-up reminder intervals

---

## Integrations

### WhatsApp Integration
1. Navigate to **Integrations → WhatsApp Templates**
2. Manage templates for common messages:
   - Welcome messages
   - Payment reminders
   - Diet plan updates
   - Workout reminders
   - Follow-ups
3. Send test messages
4. Use templates in bulk messaging

### Thumb Machine Sync
1. Navigate to **Integrations → Thumb Machine Sync**
2. Configure IP address and port
3. Enable auto-sync (default: every 15 minutes)
4. Manual CSV import:
   - Export CSV from Thumb Machine
   - Tap **Import CSV File**
   - Select file and confirm

### SPIVI Cycling
- SPIVI deep-links are automatically available in:
  - Member Training Plan page
  - Booking page
- Members can tap "Book SPIVI" to reserve cycling sessions

---

## Export Utilities

### Exporting Data
1. Navigate to **Export Utilities**
2. Select data type:
   - Members
   - Payments
   - Attendance
   - Enquiries
   - Training Plans
   - Diet Plans
   - Bookings
   - Staff
3. Select format: CSV, PDF, or Excel
4. Apply filters (date range, status)
5. Tap **Generate Export**

### Quick Export Templates
Pre-configured exports for common use cases:
- Active Members List
- Monthly Payment Report
- Attendance Log (Last 30 days)
- Enquiry Report

### Scheduled Exports
- Set up automatic exports to run daily, weekly, or monthly
- Exports can be emailed or uploaded to cloud storage

---

## Notifications & Deep Links

### Notification Management
- The app sends automatic notifications for:
  - Membership expirations
  - Payment reminders
  - Diet plan updates
  - Workout reminders
  - Follow-ups

### Testing Notifications
1. Navigate to **Integrations → Notification Deep Link Debug**
2. Test various notification types
3. Verify deep-links navigate to correct pages

---

## Global Search & Quick Navigation

### Quick Nav Overlay
- Access from any screen via the floating action button
- Search across all pages, features, and members
- Recently visited pages
- Quick actions based on your role

---

## Troubleshooting

### Thumb Machine Sync Issues
- Verify IP address and port
- Ensure Thumb Machine is on the same network
- Check firewall settings
- Try manual CSV import if auto-sync fails

### WhatsApp Integration Issues
- Verify business phone number
- Check internet connection
- Ensure WhatsApp Business API is configured

### Export Failures
- Check available storage space
- Verify date range is valid
- Try exporting smaller datasets

---

## Best Practices

1. **Staff Management**: Review staff roles quarterly
2. **Payment Management**: Process refunds within 24 hours
3. **Audit Trail**: Review audit logs weekly for security
4. **Reports**: Generate monthly business reports for analysis
5. **Backups**: Export data monthly for backup purposes

---

## Support

For technical support or feature requests, contact:
- **Email**: support@warpvision.tech
- **Phone**: +91 98765 43210

---

*Last Updated: January 2025*
*Version: 1.0.0*

