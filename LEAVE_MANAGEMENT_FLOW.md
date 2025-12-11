# Leave Management Flow - Implementation Summary

## Overview
Trainers apply for leave → Operations Manager approves → Leave is visible to HRM and Accountant dashboards.

## Leave Flow

### 1. Trainer Applies for Leave
- **Endpoint**: `POST /trainer/leave_applications`
- **Status**: `pending`
- Trainer fills in:
  - Start date
  - End date
  - Leave type
  - Reason

### 2. Operations Manager Approves/Rejects
- **Endpoint**: `PATCH /trainer/leave_applications/{leave_id}/approve`
- **Access**: Operations Manager only
- **Actions**:
  - **Approve**: Status changes to `approved`
  - **Reject**: Status changes to `rejected`
- **Fields Updated**:
  - `operations_manager_approved`: true/false
  - `operations_manager_id`: Operations Manager user ID
  - `operations_manager_approved_at`: Timestamp
  - `operations_manager_remarks`: Approval/rejection notes
  - `approved_by`: Operations Manager user ID
  - `approved_at`: Timestamp

### 3. Approved Leaves Visible to HRM
- **Endpoint**: `GET /hrm/leaves`
- **Default Status**: `approved`
- **Filters Available**:
  - `trainer_id`: Filter by specific trainer
  - `start_date`: Filter by start date
  - `end_date`: Filter by end date
- **Returns**: Leave details with trainer information

### 4. Approved Leaves Visible to Accountant
- **Endpoint**: `GET /accountant/leaves`
- **Default Status**: `approved`
- **Filters Available**:
  - `trainer_id`: Filter by specific trainer
  - `start_date`: Filter by start date
  - `end_date`: Filter by end date
- **Returns**: Leave details with trainer information

## Database Schema Updates

### `trainer_leave` Table
Added new fields:
- `operations_manager_approved` (BOOLEAN)
- `operations_manager_id` (UUID, references users)
- `operations_manager_approved_at` (TIMESTAMP)
- `operations_manager_remarks` (TEXT)
- `rejected_by` (UUID, references users)
- `rejected_at` (TIMESTAMP)
- `rejection_reason` (TEXT)

Legacy fields (for backward compatibility):
- `floor_supervisor_approved`
- `floor_supervisor_id`
- `floor_supervisor_approved_at`
- `floor_supervisor_remarks`

## Backend Endpoints

### Operations Manager
- `GET /operations/leaves/pending` - View pending leave applications
- `GET /operations/leaves/approved` - View all approved leaves
- `PATCH /trainer/leave_applications/{leave_id}/approve` - Approve/reject leave

### HRM
- `GET /hrm/leaves` - Get approved leaves (default status: approved)
- `GET /hrm/leaves/stats` - Get leave statistics for dashboard

### Accountant
- `GET /accountant/leaves` - Get approved leaves (default status: approved)
- `GET /accountant/leaves/stats` - Get leave statistics for dashboard

### Trainer
- `GET /trainer/leave_applications` - View own leave applications
- `POST /trainer/leave_applications` - Apply for leave

## Frontend API Service

### `operationsApi`
- `getPendingLeaves()` - Get pending leaves for approval
- `getApprovedLeaves()` - Get all approved leaves
- `approveLeave(leaveId, data)` - Approve/reject leave

### `hrmApi`
- `getLeaves(params)` - Get approved leaves with filters
- `getLeaveStats()` - Get leave statistics

### `accountantApi`
- `getLeaves(params)` - Get approved leaves with filters
- `getLeaveStats()` - Get leave statistics

## Status Flow

```
pending → [Operations Manager] → approved → [Visible to HRM & Accountant]
         ↓
      rejected
```

## Key Changes

1. **Simplified Approval Flow**: 
   - Removed second-level PT Manager approval
   - Operations Manager approval is final
   - Once approved, immediately visible to HRM and Accountant

2. **Fixed User ID References**:
   - Changed all `user.get("uid")` to `user.get("userId") or user.get("id")`
   - Ensures consistent user ID handling

3. **Enhanced Leave Information**:
   - Both HRM and Accountant endpoints return trainer details
   - Includes trainer name, email, and employee ID

4. **Statistics Endpoints**:
   - HRM and Accountant can view leave statistics
   - Includes total approved, current month, upcoming leaves

## Next Steps

1. **Frontend Pages**:
   - Operations Manager: Leave approval page
   - HRM Dashboard: Show approved leaves widget
   - Accountant Dashboard: Show approved leaves widget

2. **Notifications**:
   - Notify HRM when leave is approved
   - Notify Accountant when leave is approved
   - Notify trainer when leave is approved/rejected

3. **Calendar Integration**:
   - Show approved leaves on HRM calendar
   - Show approved leaves on Accountant calendar

