-- =====================================================
-- TheXL Gym - Supabase Database Schema
-- Run this in Supabase SQL Editor to create all tables
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- CORE TABLES
-- =====================================================

-- Locations (Gym branches) - Must be created first as it's referenced by users and other tables
CREATE TABLE IF NOT EXISTS locations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL UNIQUE,
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100) DEFAULT 'Maharashtra',
    country VARCHAR(100) DEFAULT 'India',
    phone VARCHAR(50),
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes for location queries
CREATE INDEX IF NOT EXISTS idx_locations_name ON locations(name);
CREATE INDEX IF NOT EXISTS idx_locations_city ON locations(city);
CREATE INDEX IF NOT EXISTS idx_locations_is_active ON locations(is_active);

-- Add state and country columns to locations if not exists (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'locations' AND column_name = 'state') THEN
        ALTER TABLE locations ADD COLUMN state VARCHAR(100) DEFAULT 'Maharashtra';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'locations' AND column_name = 'country') THEN
        ALTER TABLE locations ADD COLUMN country VARCHAR(100) DEFAULT 'India';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'locations' AND column_name = 'updated_at') THEN
        ALTER TABLE locations ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
END $$;

-- Users (Staff/Admin accounts)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255), -- Used by auth system
    password_hash VARCHAR(255), -- Legacy field, kept for compatibility
    name VARCHAR(255),
    phone VARCHAR(50), -- Staff contact phone number
    role VARCHAR(50) DEFAULT 'staff',
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    permissions JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    last_login TIMESTAMP WITH TIME ZONE, -- Last login timestamp
    device_name VARCHAR(255), -- Device name from last login
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add password column if not exists (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'password') THEN
        ALTER TABLE users ADD COLUMN password VARCHAR(255);
    END IF;
    -- Copy password_hash to password if password is null
    UPDATE users SET password = password_hash WHERE password IS NULL AND password_hash IS NOT NULL;
    
    -- Add last_login column if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'last_login') THEN
        ALTER TABLE users ADD COLUMN last_login TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add device_name column if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'device_name') THEN
        ALTER TABLE users ADD COLUMN device_name VARCHAR(255);
    END IF;
    
    -- Add phone column if not exists (for staff contact info)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'phone') THEN
        ALTER TABLE users ADD COLUMN phone VARCHAR(50);
    END IF;
    
    -- Add department column if not exists (for staff organization)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'department') THEN
        ALTER TABLE users ADD COLUMN department VARCHAR(100);
    END IF;
    
    -- Add password reset token columns if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'password_reset_token') THEN
        ALTER TABLE users ADD COLUMN password_reset_token VARCHAR(255);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'password_reset_expires') THEN
        ALTER TABLE users ADD COLUMN password_reset_expires TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add profile_picture column if not exists (for user profile photos)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'profile_picture') THEN
        ALTER TABLE users ADD COLUMN profile_picture TEXT;
    END IF;
END $$;

-- Index for user lookups
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_location ON users(location_id);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_role_location ON users(role, location_id);

-- Ensure phone column exists (explicit ALTER for PostgREST schema cache)
-- This ensures PostgREST recognizes the column even if it was added via migration
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'phone') THEN
        ALTER TABLE users ADD COLUMN phone VARCHAR(50);
    END IF;
    
    -- Ensure profile_picture column exists (explicit ALTER for PostgREST schema cache)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'users' AND column_name = 'profile_picture') THEN
        ALTER TABLE users ADD COLUMN profile_picture TEXT;
    END IF;
END $$;

-- Refresh PostgREST schema cache to recognize all columns
-- This ensures PostgREST sees all columns including phone and profile_picture
NOTIFY pgrst, 'reload schema';

-- Members
CREATE TABLE IF NOT EXISTS members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(50),
    date_of_birth DATE,
    gender VARCHAR(20),
    address TEXT,
    emergency_contact VARCHAR(100),
    emergency_phone VARCHAR(50),
    membership_plan VARCHAR(100),
    membership_status VARCHAR(50) DEFAULT 'active',
    start_date DATE,
    end_date DATE,
    payment_plan VARCHAR(50),
    amount DECIMAL(10, 2),
    last_payment_date DATE,
    next_payment_date DATE,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    trainer_id UUID,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL, -- Front desk user who registered the member
    registration_source VARCHAR(50), -- 'enquiry', 'walk-in', 'referral', 'online', etc.
    enquiry_id UUID REFERENCES enquiries(id) ON DELETE SET NULL, -- Link to original enquiry if converted
    profile_picture TEXT,
    id_proof TEXT,
    documents JSONB DEFAULT '{}', -- Store comprehensive registration form data (health history, PAR-Q, package details, etc.)
    registration_form_data JSONB DEFAULT '{}', -- Store complete registration form sample/data
    tags TEXT[] DEFAULT '{}',
    notes TEXT,
    status VARCHAR(50) DEFAULT 'active',
    sr_no VARCHAR(50), -- Serial number
    membership_id VARCHAR(100), -- Membership ID
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- ATTENDANCE & BOOKINGS
-- =====================================================

-- Member Attendance
CREATE TABLE IF NOT EXISTS attendance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    check_in TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    check_out TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'present', -- present, absent, late, excused
    notes TEXT,
    marked_by UUID REFERENCES users(id) ON DELETE SET NULL,
    essl_transaction_id UUID, -- Will be set to reference essl_transactions after that table is created
    check_in_transaction_id UUID, -- Will be set to reference essl_transactions after that table is created
    check_out_transaction_id UUID, -- Will be set to reference essl_transactions after that table is created
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Staff Attendance
CREATE TABLE IF NOT EXISTS staff_attendance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    staff_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    date DATE DEFAULT CURRENT_DATE,
    check_in TIMESTAMP WITH TIME ZONE,
    check_out TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'present',
    notes TEXT,
    essl_transaction_id UUID, -- Will be set to reference essl_transactions after that table is created
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- eSSL Device Mapping
CREATE TABLE IF NOT EXISTS essl_devices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    serial_number VARCHAR(100) UNIQUE NOT NULL,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    device_name VARCHAR(255),
    device_type VARCHAR(50) DEFAULT 'biometric',
    is_active BOOLEAN DEFAULT true,
    installation_date DATE,
    last_sync TIMESTAMP WITH TIME ZONE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- eSSL User Mapping (maps eSSL UserId to members/staff)
CREATE TABLE IF NOT EXISTS essl_user_mapping (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    essl_user_id VARCHAR(100) NOT NULL,
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    staff_id UUID REFERENCES users(id) ON DELETE CASCADE,
    user_type VARCHAR(20) NOT NULL CHECK (user_type IN ('member', 'staff')),
    device_serial_number VARCHAR(100) REFERENCES essl_devices(serial_number),
    is_active BOOLEAN DEFAULT true,
    enrolled_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(essl_user_id, device_serial_number)
);

-- eSSL Transaction Log (raw webhook data)
CREATE TABLE IF NOT EXISTS essl_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    essl_user_id VARCHAR(100) NOT NULL,
    log_date_time TIMESTAMP WITH TIME ZONE NOT NULL,
    serial_number VARCHAR(100) NOT NULL,
    transaction_mode VARCHAR(50),
    direction VARCHAR(20),
    raw_data JSONB,
    processed BOOLEAN DEFAULT false,
    attendance_id UUID REFERENCES attendance(id) ON DELETE SET NULL,
    staff_attendance_id UUID REFERENCES staff_attendance(id) ON DELETE SET NULL,
    error_message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add eSSL columns to attendance and staff_attendance if they don't exist (for existing databases)
-- This must run AFTER essl_transactions table is created
DO $$
BEGIN
    -- Add eSSL columns to attendance table
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'essl_transaction_id') THEN
        ALTER TABLE attendance ADD COLUMN essl_transaction_id UUID REFERENCES essl_transactions(id) ON DELETE SET NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'check_in_transaction_id') THEN
        ALTER TABLE attendance ADD COLUMN check_in_transaction_id UUID REFERENCES essl_transactions(id) ON DELETE SET NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'check_out_transaction_id') THEN
        ALTER TABLE attendance ADD COLUMN check_out_transaction_id UUID REFERENCES essl_transactions(id) ON DELETE SET NULL;
    END IF;
    
    -- Add eSSL column to staff_attendance table (update the existing column to add foreign key)
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'staff_attendance' AND column_name = 'essl_transaction_id') THEN
        -- Check if constraint exists by name first
        IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'staff_attendance' 
                       AND constraint_name = 'fk_staff_attendance_essl_transaction') THEN
            -- Also check if any foreign key exists on this column
            IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints tc
                           JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                           WHERE tc.table_name = 'staff_attendance' 
                           AND tc.constraint_type = 'FOREIGN KEY'
                           AND ccu.column_name = 'essl_transaction_id') THEN
                ALTER TABLE staff_attendance 
                ADD CONSTRAINT fk_staff_attendance_essl_transaction 
                FOREIGN KEY (essl_transaction_id) REFERENCES essl_transactions(id) ON DELETE SET NULL;
            END IF;
        END IF;
    ELSE
        ALTER TABLE staff_attendance ADD COLUMN essl_transaction_id UUID REFERENCES essl_transactions(id) ON DELETE SET NULL;
    END IF;
    
    -- Add status, notes, marked_by, updated_at to attendance table if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'status') THEN
        ALTER TABLE attendance ADD COLUMN status VARCHAR(50) DEFAULT 'present';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'notes') THEN
        ALTER TABLE attendance ADD COLUMN notes TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'marked_by') THEN
        ALTER TABLE attendance ADD COLUMN marked_by UUID REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'attendance' AND column_name = 'updated_at') THEN
        ALTER TABLE attendance ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
    
    -- Now add foreign key constraints to existing columns if they don't have them
    -- For attendance.essl_transaction_id
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'essl_transaction_id') THEN
        -- Check if constraint exists by name first
        IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'attendance' 
                       AND constraint_name = 'fk_attendance_essl_transaction') THEN
            -- Also check if any foreign key exists on this column
            IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints tc
                           JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                           WHERE tc.table_name = 'attendance' 
                           AND tc.constraint_type = 'FOREIGN KEY'
                           AND ccu.column_name = 'essl_transaction_id') THEN
                ALTER TABLE attendance 
                ADD CONSTRAINT fk_attendance_essl_transaction 
                FOREIGN KEY (essl_transaction_id) REFERENCES essl_transactions(id) ON DELETE SET NULL;
            END IF;
        END IF;
    END IF;
    
    -- For attendance.check_in_transaction_id
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'check_in_transaction_id') THEN
        -- Check if constraint exists by name first
        IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'attendance' 
                       AND constraint_name = 'fk_attendance_check_in_transaction') THEN
            -- Also check if any foreign key exists on this column
            IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints tc
                           JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                           WHERE tc.table_name = 'attendance' 
                           AND tc.constraint_type = 'FOREIGN KEY'
                           AND ccu.column_name = 'check_in_transaction_id') THEN
                ALTER TABLE attendance 
                ADD CONSTRAINT fk_attendance_check_in_transaction 
                FOREIGN KEY (check_in_transaction_id) REFERENCES essl_transactions(id) ON DELETE SET NULL;
            END IF;
        END IF;
    END IF;
    
    -- For attendance.check_out_transaction_id
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'check_out_transaction_id') THEN
        -- Check if constraint exists by name first
        IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'attendance' 
                       AND constraint_name = 'fk_attendance_check_out_transaction') THEN
            -- Also check if any foreign key exists on this column
            IF NOT EXISTS (SELECT 1 FROM information_schema.table_constraints tc
                           JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                           WHERE tc.table_name = 'attendance' 
                           AND tc.constraint_type = 'FOREIGN KEY'
                           AND ccu.column_name = 'check_out_transaction_id') THEN
                ALTER TABLE attendance 
                ADD CONSTRAINT fk_attendance_check_out_transaction 
                FOREIGN KEY (check_out_transaction_id) REFERENCES essl_transactions(id) ON DELETE SET NULL;
            END IF;
        END IF;
    END IF;
END $$;

-- Bookings
-- Booking Slots Configuration (for defining available time slots)
CREATE TABLE IF NOT EXISTS booking_slots (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    slot_name VARCHAR(100) NOT NULL,
    service_type VARCHAR(100) NOT NULL, -- 'spa', 'pt', 'nutrition', 'massage', 'physiotherapy', etc.
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    day_of_week INTEGER, -- 0=Sunday, 1=Monday, ..., 6=Saturday (NULL for specific dates)
    specific_date DATE, -- For one-time slots (NULL for recurring)
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    duration_minutes INTEGER DEFAULT 60,
    max_capacity INTEGER DEFAULT 1, -- How many members can book this slot
    therapist_id UUID REFERENCES users(id) ON DELETE SET NULL,
    therapist_name VARCHAR(255),
    lane_number INTEGER, -- For spa/massage lanes
    is_active BOOLEAN DEFAULT true,
    price DECIMAL(10, 2),
    description TEXT,
    color VARCHAR(20), -- For calendar display
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_booking_slots_service ON booking_slots(service_type);
CREATE INDEX IF NOT EXISTS idx_booking_slots_location ON booking_slots(location_id);
CREATE INDEX IF NOT EXISTS idx_booking_slots_day ON booking_slots(day_of_week);
CREATE INDEX IF NOT EXISTS idx_booking_slots_date ON booking_slots(specific_date);
CREATE INDEX IF NOT EXISTS idx_booking_slots_therapist ON booking_slots(therapist_id);
CREATE INDEX IF NOT EXISTS idx_booking_slots_active ON booking_slots(is_active);

-- Bookings (Enhanced for Google Calendar style)
CREATE TABLE IF NOT EXISTS bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    booking_slot_id UUID REFERENCES booking_slots(id) ON DELETE SET NULL,
    service_type VARCHAR(100) NOT NULL,
    therapist_id UUID REFERENCES users(id) ON DELETE SET NULL,
    therapist_name VARCHAR(255),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    duration_minutes INTEGER DEFAULT 60,
    lane_number INTEGER,
    status VARCHAR(50) DEFAULT 'confirmed', -- 'confirmed', 'completed', 'cancelled', 'no_show', 'rescheduled'
    booking_source VARCHAR(50) DEFAULT 'front_desk', -- 'front_desk', 'mobile_app', 'web', 'admin'
    notes TEXT,
    cancellation_reason TEXT,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    cancelled_by UUID REFERENCES users(id) ON DELETE SET NULL,
    booked_by UUID REFERENCES users(id) ON DELETE SET NULL, -- Staff who created the booking
    reminder_sent BOOLEAN DEFAULT false,
    reminder_sent_at TIMESTAMP WITH TIME ZONE,
    checked_in BOOLEAN DEFAULT false,
    checked_in_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns to existing bookings table (safe to run multiple times)
DO $$ 
BEGIN
    -- Add therapist_id if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'therapist_id') THEN
        ALTER TABLE bookings ADD COLUMN therapist_id UUID REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Add booking_slot_id if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'booking_slot_id') THEN
        ALTER TABLE bookings ADD COLUMN booking_slot_id UUID REFERENCES booking_slots(id) ON DELETE SET NULL;
    END IF;
    
    -- Add service_type if not exists (with default)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'service_type') THEN
        ALTER TABLE bookings ADD COLUMN service_type VARCHAR(100) DEFAULT 'spa';
    END IF;
    
    -- Add therapist_name if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'therapist_name') THEN
        ALTER TABLE bookings ADD COLUMN therapist_name VARCHAR(255);
    END IF;
    
    -- Add booking_date if not exists (with default)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'booking_date') THEN
        ALTER TABLE bookings ADD COLUMN booking_date DATE DEFAULT CURRENT_DATE;
    ELSE
        -- Column exists, set default if it doesn't have one
        ALTER TABLE bookings ALTER COLUMN booking_date SET DEFAULT CURRENT_DATE;
    END IF;
    
    -- Add start_time if not exists (with default)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'start_time') THEN
        ALTER TABLE bookings ADD COLUMN start_time TIME DEFAULT '09:00:00';
    ELSE
        -- Column exists, set default if it doesn't have one
        ALTER TABLE bookings ALTER COLUMN start_time SET DEFAULT '09:00:00';
    END IF;
    
    -- Add end_time if not exists (with default)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'end_time') THEN
        ALTER TABLE bookings ADD COLUMN end_time TIME DEFAULT '10:00:00';
    ELSE
        -- Column exists, set default if it doesn't have one
        ALTER TABLE bookings ALTER COLUMN end_time SET DEFAULT '10:00:00';
    END IF;
    
    -- Add duration_minutes if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'duration_minutes') THEN
        ALTER TABLE bookings ADD COLUMN duration_minutes INTEGER DEFAULT 60;
    END IF;
    
    -- Add lane_number if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'lane_number') THEN
        ALTER TABLE bookings ADD COLUMN lane_number INTEGER;
    END IF;
    
    -- Add booking_source if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'booking_source') THEN
        ALTER TABLE bookings ADD COLUMN booking_source VARCHAR(50) DEFAULT 'front_desk';
    END IF;
    
    -- Add cancellation_reason if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'cancellation_reason') THEN
        ALTER TABLE bookings ADD COLUMN cancellation_reason TEXT;
    END IF;
    
    -- Add cancelled_at if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'cancelled_at') THEN
        ALTER TABLE bookings ADD COLUMN cancelled_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add cancelled_by if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'cancelled_by') THEN
        ALTER TABLE bookings ADD COLUMN cancelled_by UUID REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Add booked_by if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'booked_by') THEN
        ALTER TABLE bookings ADD COLUMN booked_by UUID REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Add reminder_sent if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'reminder_sent') THEN
        ALTER TABLE bookings ADD COLUMN reminder_sent BOOLEAN DEFAULT false;
    END IF;
    
    -- Add reminder_sent_at if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'reminder_sent_at') THEN
        ALTER TABLE bookings ADD COLUMN reminder_sent_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add checked_in if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'checked_in') THEN
        ALTER TABLE bookings ADD COLUMN checked_in BOOLEAN DEFAULT false;
    END IF;
    
    -- Add checked_in_at if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'checked_in_at') THEN
        ALTER TABLE bookings ADD COLUMN checked_in_at TIMESTAMP WITH TIME ZONE;
    END IF;
END $$;

-- Update NULL values for required fields (runs every time, safe)
-- Update service_type from 'service' column if it exists
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'service') THEN
        UPDATE bookings SET service_type = service WHERE service_type IS NULL OR service_type = '';
    END IF;
END $$;
UPDATE bookings SET service_type = 'spa' WHERE service_type IS NULL OR service_type = '';

-- Update booking_date from 'date' or 'slot_date' if they exist
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'date') THEN
        UPDATE bookings SET booking_date = date WHERE booking_date IS NULL;
    ELSIF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'slot_date') THEN
        UPDATE bookings SET booking_date = slot_date WHERE booking_date IS NULL;
    END IF;
END $$;
UPDATE bookings SET booking_date = CURRENT_DATE WHERE booking_date IS NULL;

-- Update start_time from 'time_slot' if it exists
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'time_slot') THEN
        UPDATE bookings SET start_time = time_slot::TIME WHERE start_time IS NULL;
    END IF;
END $$;
UPDATE bookings SET start_time = '09:00:00' WHERE start_time IS NULL;

-- Calculate end_time from start_time
UPDATE bookings SET end_time = (start_time::TIME + INTERVAL '1 hour')::TIME WHERE end_time IS NULL AND start_time IS NOT NULL;
UPDATE bookings SET end_time = '10:00:00' WHERE end_time IS NULL;

-- Finally, set NOT NULL constraints (only after all NULLs are fixed)
DO $$
BEGIN
    -- Make service_type NOT NULL
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'service_type' AND is_nullable = 'YES') THEN
        ALTER TABLE bookings ALTER COLUMN service_type SET NOT NULL;
    END IF;
    
    -- Make booking_date NOT NULL
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'booking_date' AND is_nullable = 'YES') THEN
        ALTER TABLE bookings ALTER COLUMN booking_date SET NOT NULL;
    END IF;
    
    -- Make start_time NOT NULL
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'start_time' AND is_nullable = 'YES') THEN
        ALTER TABLE bookings ALTER COLUMN start_time SET NOT NULL;
    END IF;
    
    -- Make end_time NOT NULL
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'bookings' AND column_name = 'end_time' AND is_nullable = 'YES') THEN
        ALTER TABLE bookings ALTER COLUMN end_time SET NOT NULL;
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_bookings_member ON bookings(member_id);
CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings(booking_date);
CREATE INDEX IF NOT EXISTS idx_bookings_location ON bookings(location_id);
CREATE INDEX IF NOT EXISTS idx_bookings_therapist ON bookings(therapist_id);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status);
CREATE INDEX IF NOT EXISTS idx_bookings_slot ON bookings(booking_slot_id);
CREATE INDEX IF NOT EXISTS idx_bookings_service ON bookings(service_type);
CREATE INDEX IF NOT EXISTS idx_bookings_location_date ON bookings(location_id, booking_date);
CREATE INDEX IF NOT EXISTS idx_bookings_member_date ON bookings(member_id, booking_date);

-- Insert default booking slots for all services
INSERT INTO booking_slots (slot_name, service_type, day_of_week, start_time, end_time, duration_minutes, max_capacity, is_active, color) VALUES
    -- Spa slots (Monday to Saturday, multiple times)
    ('Morning Spa', 'spa', 1, '09:00:00', '10:00:00', 60, 2, true, '#EC4899'),
    ('Morning Spa', 'spa', 2, '09:00:00', '10:00:00', 60, 2, true, '#EC4899'),
    ('Morning Spa', 'spa', 3, '09:00:00', '10:00:00', 60, 2, true, '#EC4899'),
    ('Morning Spa', 'spa', 4, '09:00:00', '10:00:00', 60, 2, true, '#EC4899'),
    ('Morning Spa', 'spa', 5, '09:00:00', '10:00:00', 60, 2, true, '#EC4899'),
    ('Morning Spa', 'spa', 6, '09:00:00', '10:00:00', 60, 2, true, '#EC4899'),
    ('Afternoon Spa', 'spa', 1, '14:00:00', '15:00:00', 60, 2, true, '#EC4899'),
    ('Afternoon Spa', 'spa', 2, '14:00:00', '15:00:00', 60, 2, true, '#EC4899'),
    ('Afternoon Spa', 'spa', 3, '14:00:00', '15:00:00', 60, 2, true, '#EC4899'),
    ('Afternoon Spa', 'spa', 4, '14:00:00', '15:00:00', 60, 2, true, '#EC4899'),
    ('Afternoon Spa', 'spa', 5, '14:00:00', '15:00:00', 60, 2, true, '#EC4899'),
    ('Afternoon Spa', 'spa', 6, '14:00:00', '15:00:00', 60, 2, true, '#EC4899'),
    
    -- Massage slots
    ('Massage Session', 'massage', 1, '10:00:00', '11:00:00', 60, 3, true, '#8B5CF6'),
    ('Massage Session', 'massage', 2, '10:00:00', '11:00:00', 60, 3, true, '#8B5CF6'),
    ('Massage Session', 'massage', 3, '10:00:00', '11:00:00', 60, 3, true, '#8B5CF6'),
    ('Massage Session', 'massage', 4, '10:00:00', '11:00:00', 60, 3, true, '#8B5CF6'),
    ('Massage Session', 'massage', 5, '10:00:00', '11:00:00', 60, 3, true, '#8B5CF6'),
    ('Massage Session', 'massage', 6, '10:00:00', '11:00:00', 60, 3, true, '#8B5CF6'),
    
    -- Swimming slots
    ('Morning Swim', 'swimming', 1, '06:00:00', '07:00:00', 60, 10, true, '#06B6D4'),
    ('Morning Swim', 'swimming', 2, '06:00:00', '07:00:00', 60, 10, true, '#06B6D4'),
    ('Morning Swim', 'swimming', 3, '06:00:00', '07:00:00', 60, 10, true, '#06B6D4'),
    ('Morning Swim', 'swimming', 4, '06:00:00', '07:00:00', 60, 10, true, '#06B6D4'),
    ('Morning Swim', 'swimming', 5, '06:00:00', '07:00:00', 60, 10, true, '#06B6D4'),
    ('Morning Swim', 'swimming', 6, '06:00:00', '07:00:00', 60, 10, true, '#06B6D4'),
    ('Evening Swim', 'swimming', 1, '18:00:00', '19:00:00', 60, 10, true, '#06B6D4'),
    ('Evening Swim', 'swimming', 2, '18:00:00', '19:00:00', 60, 10, true, '#06B6D4'),
    ('Evening Swim', 'swimming', 3, '18:00:00', '19:00:00', 60, 10, true, '#06B6D4'),
    ('Evening Swim', 'swimming', 4, '18:00:00', '19:00:00', 60, 10, true, '#06B6D4'),
    ('Evening Swim', 'swimming', 5, '18:00:00', '19:00:00', 60, 10, true, '#06B6D4'),
    ('Evening Swim', 'swimming', 6, '18:00:00', '19:00:00', 60, 10, true, '#06B6D4'),
    
    -- PT slots
    ('PT Morning', 'pt', 1, '07:00:00', '08:00:00', 60, 1, true, '#F59E0B'),
    ('PT Morning', 'pt', 2, '07:00:00', '08:00:00', 60, 1, true, '#F59E0B'),
    ('PT Morning', 'pt', 3, '07:00:00', '08:00:00', 60, 1, true, '#F59E0B'),
    ('PT Morning', 'pt', 4, '07:00:00', '08:00:00', 60, 1, true, '#F59E0B'),
    ('PT Morning', 'pt', 5, '07:00:00', '08:00:00', 60, 1, true, '#F59E0B'),
    ('PT Morning', 'pt', 6, '07:00:00', '08:00:00', 60, 1, true, '#F59E0B'),
    ('PT Evening', 'pt', 1, '17:00:00', '18:00:00', 60, 1, true, '#F59E0B'),
    ('PT Evening', 'pt', 2, '17:00:00', '18:00:00', 60, 1, true, '#F59E0B'),
    ('PT Evening', 'pt', 3, '17:00:00', '18:00:00', 60, 1, true, '#F59E0B'),
    ('PT Evening', 'pt', 4, '17:00:00', '18:00:00', 60, 1, true, '#F59E0B'),
    ('PT Evening', 'pt', 5, '17:00:00', '18:00:00', 60, 1, true, '#F59E0B'),
    ('PT Evening', 'pt', 6, '17:00:00', '18:00:00', 60, 1, true, '#F59E0B'),
    
    -- Physiotherapy slots
    ('Physio Session', 'physiotherapy', 1, '11:00:00', '12:00:00', 60, 2, true, '#3B82F6'),
    ('Physio Session', 'physiotherapy', 2, '11:00:00', '12:00:00', 60, 2, true, '#3B82F6'),
    ('Physio Session', 'physiotherapy', 3, '11:00:00', '12:00:00', 60, 2, true, '#3B82F6'),
    ('Physio Session', 'physiotherapy', 4, '11:00:00', '12:00:00', 60, 2, true, '#3B82F6'),
    ('Physio Session', 'physiotherapy', 5, '11:00:00', '12:00:00', 60, 2, true, '#3B82F6'),
    ('Physio Session', 'physiotherapy', 6, '11:00:00', '12:00:00', 60, 2, true, '#3B82F6'),
    
    -- Nutrition slots
    ('Nutrition Consult', 'nutrition', 1, '15:00:00', '16:00:00', 60, 1, true, '#10B981'),
    ('Nutrition Consult', 'nutrition', 2, '15:00:00', '16:00:00', 60, 1, true, '#10B981'),
    ('Nutrition Consult', 'nutrition', 3, '15:00:00', '16:00:00', 60, 1, true, '#10B981'),
    ('Nutrition Consult', 'nutrition', 4, '15:00:00', '16:00:00', 60, 1, true, '#10B981'),
    ('Nutrition Consult', 'nutrition', 5, '15:00:00', '16:00:00', 60, 1, true, '#10B981'),
    ('Nutrition Consult', 'nutrition', 6, '15:00:00', '16:00:00', 60, 1, true, '#10B981')
ON CONFLICT DO NOTHING;

-- =====================================================
-- PAYMENTS & FINANCE
-- =====================================================

-- Payments
CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    payment_plan VARCHAR(50),
    payment_type VARCHAR(50), -- 'new_membership', 'renewal', 'pt', 'nutrition', 'merchandise', 'cafe'
    payment_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    due_date TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'pending',
    invoice_number VARCHAR(100),
    transaction_id VARCHAR(100),
    receipt_number VARCHAR(100),
    description TEXT,
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id),
    updated_by UUID REFERENCES users(id),
    refunded_at TIMESTAMP WITH TIME ZONE,
    refunded_by UUID REFERENCES users(id),
    refund_reason TEXT,
    refund_amount DECIMAL(10, 2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Expenses
CREATE TABLE IF NOT EXISTS expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category VARCHAR(100),
    description TEXT,
    amount DECIMAL(10, 2) NOT NULL,
    vendor_id UUID,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    date DATE DEFAULT CURRENT_DATE,
    receipt_url TEXT,
    approved_by UUID REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Cash Handovers
CREATE TABLE IF NOT EXISTS cash_handovers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    from_user_id UUID REFERENCES users(id),
    to_user_id UUID REFERENCES users(id),
    amount DECIMAL(10, 2) NOT NULL,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    notes TEXT,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Membership Rates
CREATE TABLE IF NOT EXISTS membership_rates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    plan_type VARCHAR(50),
    duration_months INTEGER,
    price DECIMAL(10, 2) NOT NULL,
    features JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- PT & TRAINING
-- =====================================================

-- PT Sessions
CREATE TABLE IF NOT EXISTS pt_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    trainer_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    session_date DATE,
    session_time VARCHAR(50),
    duration_minutes INTEGER DEFAULT 60,
    status VARCHAR(50) DEFAULT 'scheduled',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PT Trials
CREATE TABLE IF NOT EXISTS pt_trials (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    trainer_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    trial_date DATE,
    status VARCHAR(50) DEFAULT 'pending',
    feedback TEXT,
    converted BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PT Targets
CREATE TABLE IF NOT EXISTS pt_targets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    trainer_id UUID REFERENCES users(id),
    month VARCHAR(20),
    target_sessions INTEGER,
    achieved_sessions INTEGER DEFAULT 0,
    target_revenue DECIMAL(10, 2),
    achieved_revenue DECIMAL(10, 2) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trainer Leave
CREATE TABLE IF NOT EXISTS trainer_leave (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    trainer_id UUID REFERENCES users(id),
    start_date DATE,
    end_date DATE,
    leave_type VARCHAR(50),
    reason TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    approved_by UUID REFERENCES users(id),
    -- Operations Manager approval fields
    operations_manager_approved BOOLEAN DEFAULT FALSE,
    operations_manager_id UUID REFERENCES users(id),
    operations_manager_approved_at TIMESTAMP WITH TIME ZONE,
    operations_manager_remarks TEXT,
    -- Legacy fields (for backward compatibility)
    floor_supervisor_approved BOOLEAN DEFAULT FALSE,
    floor_supervisor_id UUID REFERENCES users(id),
    floor_supervisor_approved_at TIMESTAMP WITH TIME ZONE,
    floor_supervisor_remarks TEXT,
    -- Rejection fields
    rejected_by UUID REFERENCES users(id),
    rejected_at TIMESTAMP WITH TIME ZONE,
    rejection_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- CAFE & MERCHANDISE
-- =====================================================

-- Cafe Menu
CREATE TABLE IF NOT EXISTS cafe_menu (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    price DECIMAL(10, 2) NOT NULL,
    description TEXT,
    image_url TEXT,
    is_available BOOLEAN DEFAULT true,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Cafe Stock
CREATE TABLE IF NOT EXISTS cafe_stock (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    item_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    quantity INTEGER DEFAULT 0,
    unit VARCHAR(50),
    min_quantity INTEGER DEFAULT 10,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add category column to cafe_stock if not exists (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'cafe_stock' AND column_name = 'category') THEN
        ALTER TABLE cafe_stock ADD COLUMN category VARCHAR(100);
    END IF;
END $$;

-- Add images column to cafe_menu for multiple images (JSONB array)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'cafe_menu' AND column_name = 'images') THEN
        ALTER TABLE cafe_menu ADD COLUMN images JSONB DEFAULT '[]'::jsonb;
    END IF;
END $$;

-- Cafe Stock Checkouts
CREATE TABLE IF NOT EXISTS cafe_stock_checkouts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    stock_id UUID REFERENCES cafe_stock(id),
    quantity INTEGER NOT NULL,
    checked_out_by UUID REFERENCES users(id),
    reason TEXT,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Cafe Orders
CREATE TABLE IF NOT EXISTS cafe_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    member_name VARCHAR(255), -- Store member name for quick access without joins
    items JSONB NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    status VARCHAR(50) DEFAULT 'pending',
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add member_name column if it doesn't exist (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'cafe_orders' AND column_name = 'member_name') THEN
        ALTER TABLE cafe_orders ADD COLUMN member_name VARCHAR(255);
    END IF;
END $$;

-- Add member_mobile column if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'cafe_orders' AND column_name = 'member_mobile') THEN
        ALTER TABLE cafe_orders ADD COLUMN member_mobile VARCHAR(50);
    END IF;
END $$;

-- Add order_type column if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'cafe_orders' AND column_name = 'order_type') THEN
        ALTER TABLE cafe_orders ADD COLUMN order_type VARCHAR(20) DEFAULT 'dine_in';
    END IF;
END $$;



-- Merchandise
CREATE TABLE IF NOT EXISTS merchandise (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    price DECIMAL(10, 2) NOT NULL,
    quantity INTEGER DEFAULT 0,
    size VARCHAR(50),
    color VARCHAR(50),
    image_url TEXT,
    description TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Merchandise Sales
CREATE TABLE IF NOT EXISTS merchandise_sales (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    merchandise_id UUID REFERENCES merchandise(id),
    member_id UUID REFERENCES members(id),
    quantity INTEGER NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    sold_by UUID REFERENCES users(id) ON DELETE SET NULL,
    sold_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- NUTRITION & SUPPLEMENTS
-- =====================================================

-- Nutritionist Profiles
CREATE TABLE IF NOT EXISTS nutritionist_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    uid UUID REFERENCES users(id),
    name VARCHAR(255),
    specialization VARCHAR(255),
    shift_timings JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Nutrition Plans
CREATE TABLE IF NOT EXISTS nutrition_plans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    nutritionist_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    plan_details JSONB,
    status VARCHAR(50) DEFAULT 'pending',
    approved BOOLEAN DEFAULT false,
    approved_by UUID REFERENCES users(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- BC Counselling
CREATE TABLE IF NOT EXISTS bc_counselling (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    nutritionist_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    notes TEXT,
    follow_up_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Nutrition Appointments
CREATE TABLE IF NOT EXISTS nutrition_appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    nutritionist_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    appointment_date DATE,
    appointment_time VARCHAR(50),
    status VARCHAR(50) DEFAULT 'scheduled',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Nutrition Followups
CREATE TABLE IF NOT EXISTS nutrition_followups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    nutritionist_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    follow_up_date DATE,
    followup_type VARCHAR(50),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Base Meals
CREATE TABLE IF NOT EXISTS base_meals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    meal_type VARCHAR(50),
    calories INTEGER,
    protein DECIMAL(5, 2),
    carbs DECIMAL(5, 2),
    fat DECIMAL(5, 2),
    ingredients JSONB,
    instructions TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Nutrition Result Sheets
CREATE TABLE IF NOT EXISTS nutrition_result_sheets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    sheet_url TEXT,
    website_url TEXT,
    website_synced BOOLEAN DEFAULT false,
    website_synced_at TIMESTAMP WITH TIME ZONE,
    uploaded_by UUID REFERENCES users(id),
    notes TEXT,
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Supplements Stock
CREATE TABLE IF NOT EXISTS supplements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    brand VARCHAR(100),
    category VARCHAR(100),
    quantity INTEGER DEFAULT 0,
    price DECIMAL(10, 2),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Supplement Sales
CREATE TABLE IF NOT EXISTS supplement_sales (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    supplement_id UUID REFERENCES supplements(id),
    member_id UUID REFERENCES members(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    quantity INTEGER NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    sold_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Nutrition Member Assignments
CREATE TABLE IF NOT EXISTS nutrition_member_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    nutritionist_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    assigned_by UUID REFERENCES users(id),
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Personal Trainer Member Assignments
CREATE TABLE IF NOT EXISTS personal_trainer_member_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    personal_trainer_id UUID REFERENCES users(id) ON DELETE CASCADE,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    assigned_by UUID REFERENCES users(id),
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_active BOOLEAN DEFAULT true,
    unassigned_at TIMESTAMP WITH TIME ZONE,
    unassigned_by UUID REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS idx_personal_trainer_assignments_member ON personal_trainer_member_assignments(member_id);
CREATE INDEX IF NOT EXISTS idx_personal_trainer_assignments_trainer ON personal_trainer_member_assignments(personal_trainer_id);
CREATE INDEX IF NOT EXISTS idx_personal_trainer_assignments_location ON personal_trainer_member_assignments(location_id);
CREATE INDEX IF NOT EXISTS idx_personal_trainer_assignments_active ON personal_trainer_member_assignments(is_active);

-- Personal Training Record Cards
CREATE TABLE IF NOT EXISTS personal_training_record_cards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE NOT NULL,
    personal_trainer_id UUID REFERENCES users(id) ON DELETE SET NULL NOT NULL,
    member_name VARCHAR(255),
    member_no VARCHAR(100),
    trainer_name VARCHAR(255),
    program VARCHAR(255),
    start_date DATE,
    expiry_date DATE,
    sessions JSONB DEFAULT '[]', -- Array of session objects: {session_no, date, time_in, time_out, workout_done, trainer_sign, member_sign, remarks}
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    updated_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_personal_training_record_cards_member ON personal_training_record_cards(member_id);
CREATE INDEX IF NOT EXISTS idx_personal_training_record_cards_trainer ON personal_training_record_cards(personal_trainer_id);
CREATE INDEX IF NOT EXISTS idx_personal_training_record_cards_location ON personal_training_record_cards(location_id);

-- =====================================================
-- MASSAGE & WELLNESS
-- =====================================================

-- Massage Therapists
CREATE TABLE IF NOT EXISTS massage_therapists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    specialization VARCHAR(255),
    phone VARCHAR(50),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add location_id column if not exists (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'massage_therapists' AND column_name = 'location_id') THEN
        ALTER TABLE massage_therapists ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL;
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_massage_therapists_location ON massage_therapists(location_id);
CREATE INDEX IF NOT EXISTS idx_massage_therapists_active ON massage_therapists(is_active);

-- Appointment Slots
CREATE TABLE IF NOT EXISTS appointment_slots (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    therapist_id UUID REFERENCES massage_therapists(id),
    date DATE,
    time_slot VARCHAR(50),
    is_available BOOLEAN DEFAULT true,
    booked_by UUID REFERENCES members(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Massage Notifications
CREATE TABLE IF NOT EXISTS massage_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    message TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Massage Feedback
CREATE TABLE IF NOT EXISTS massage_feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    therapist_id UUID REFERENCES massage_therapists(id),
    rating INTEGER,
    feedback TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Massage Stock Checklist
CREATE TABLE IF NOT EXISTS massage_stock_checklist (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    item_name VARCHAR(255),
    quantity INTEGER,
    status VARCHAR(50),
    checked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Massage Stock Requisition
CREATE TABLE IF NOT EXISTS massage_stock_requisition (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    item_name VARCHAR(255),
    quantity INTEGER,
    reason TEXT,
    requested_by UUID REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'pending',
    requested_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Massage Packages
CREATE TABLE IF NOT EXISTS massage_packages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    session_count INTEGER NOT NULL,
    duration_minutes INTEGER,
    original_price DECIMAL(10,2),
    package_price DECIMAL(10,2) NOT NULL,
    discount_percentage DECIMAL(5,2),
    valid_from DATE,
    valid_to DATE,
    location_id UUID REFERENCES locations(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_massage_packages_location ON massage_packages(location_id);
CREATE INDEX IF NOT EXISTS idx_massage_packages_active ON massage_packages(is_active);
CREATE INDEX IF NOT EXISTS idx_massage_packages_valid ON massage_packages(valid_from, valid_to);

COMMENT ON TABLE massage_packages IS 'Massage therapy packages with validity periods';

-- Massage Targets
CREATE TABLE IF NOT EXISTS massage_targets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    therapist_id UUID REFERENCES massage_therapists(id),
    target_month INTEGER NOT NULL,
    target_year INTEGER NOT NULL,
    target_sessions INTEGER NOT NULL,
    target_revenue DECIMAL(10,2),
    actual_sessions INTEGER DEFAULT 0,
    actual_revenue DECIMAL(10,2) DEFAULT 0,
    location_id UUID REFERENCES locations(id),
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(therapist_id, target_month, target_year, location_id)
);

CREATE INDEX IF NOT EXISTS idx_massage_targets_therapist ON massage_targets(therapist_id);
CREATE INDEX IF NOT EXISTS idx_massage_targets_location ON massage_targets(location_id);
CREATE INDEX IF NOT EXISTS idx_massage_targets_month_year ON massage_targets(target_month, target_year);

COMMENT ON TABLE massage_targets IS 'Monthly targets for massage therapists';

-- =====================================================
-- HR & STAFF MANAGEMENT
-- =====================================================

-- Offer Letters
CREATE TABLE IF NOT EXISTS offer_letters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_name VARCHAR(255),
    position VARCHAR(100),
    department VARCHAR(100),
    salary DECIMAL(10, 2),
    start_date DATE,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'draft',
    document_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Appointment Letters
CREATE TABLE IF NOT EXISTS appointment_letters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID REFERENCES users(id),
    position VARCHAR(100),
    department VARCHAR(100),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    document_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Salary Records
CREATE TABLE IF NOT EXISTS salary_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID REFERENCES users(id),
    month VARCHAR(20),
    year INTEGER,
    basic_salary DECIMAL(10, 2),
    allowances DECIMAL(10, 2),
    deductions DECIMAL(10, 2),
    net_salary DECIMAL(10, 2),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'pending',
    paid_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Promotions
CREATE TABLE IF NOT EXISTS promotions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID REFERENCES users(id),
    from_position VARCHAR(100),
    to_position VARCHAR(100),
    from_salary DECIMAL(10, 2),
    to_salary DECIMAL(10, 2),
    effective_date DATE,
    approved_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Warning Letters
CREATE TABLE IF NOT EXISTS warning_letters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID REFERENCES users(id),
    reason TEXT,
    severity VARCHAR(50),
    issued_by UUID REFERENCES users(id),
    document_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Termination Letters
CREATE TABLE IF NOT EXISTS termination_letters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID REFERENCES users(id),
    reason TEXT,
    last_working_date DATE,
    settlement_amount DECIMAL(10, 2),
    issued_by UUID REFERENCES users(id),
    document_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- EQUIPMENT & MAINTENANCE
-- =====================================================

-- Gym Stock/Equipment
CREATE TABLE IF NOT EXISTS gym_stock (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    quantity INTEGER DEFAULT 1,
    condition VARCHAR(50),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    purchase_date DATE,
    warranty_until DATE,
    notes TEXT,
    added_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Gym Checklists
CREATE TABLE IF NOT EXISTS gym_checklists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    checklist_type VARCHAR(100),
    items JSONB,
    completed_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Maintenance Requests
CREATE TABLE IF NOT EXISTS maintenance_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    equipment_id UUID REFERENCES gym_stock(id),
    description TEXT,
    priority VARCHAR(50) DEFAULT 'medium',
    status VARCHAR(50) DEFAULT 'pending',
    reported_by UUID REFERENCES users(id),
    assigned_to UUID,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- ENQUIRIES & REFERRALS
-- =====================================================

-- Enquiries
CREATE TABLE IF NOT EXISTS enquiries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(50),
    source VARCHAR(100),
    interest VARCHAR(255),
    status VARCHAR(50) DEFAULT 'new',
    assigned_to UUID REFERENCES users(id),
    created_by UUID REFERENCES users(id) ON DELETE SET NULL, -- Front desk user who created the enquiry
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    notes TEXT,
    follow_up_date DATE,
    converted_to_member_id UUID REFERENCES members(id) ON DELETE SET NULL, -- Track if enquiry converted to member
    converted_at TIMESTAMP WITH TIME ZONE, -- When enquiry was converted to member
    form_data JSONB DEFAULT '{}', -- Store comprehensive enquiry form data (PAR-Q, health history, fitness goals, etc.)
    enquiry_type VARCHAR(50) DEFAULT 'walkin', -- walkin, phone, online
    preferred_call_time VARCHAR(50), -- Preferred time for follow-up calls
    assigned_counsellor VARCHAR(255), -- Email or name of assigned counsellor
    first_contact_deadline TIMESTAMP WITH TIME ZONE, -- 24 hours from creation for first contact
    first_contact_made_at TIMESTAMP WITH TIME ZONE, -- When first contact follow-up was created
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Referrals
CREATE TABLE IF NOT EXISTS referrals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    referrer_id UUID REFERENCES members(id),
    referred_name VARCHAR(255),
    referred_phone VARCHAR(50),
    referred_email VARCHAR(255),
    status VARCHAR(50) DEFAULT 'pending',
    reward_given BOOLEAN DEFAULT false,
    reward_amount DECIMAL(10, 2),
    converted_member_id UUID REFERENCES members(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- NOTIFICATIONS
-- =====================================================

-- Notifications
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID,
    member_id UUID REFERENCES members(id),
    title VARCHAR(255),
    body TEXT,
    type VARCHAR(50),
    channel VARCHAR(50) DEFAULT 'push',
    fcm_token TEXT,
    push_token TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    provider VARCHAR(50),
    provider_id VARCHAR(255),
    error TEXT,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- TRANSPORTATION
-- =====================================================

-- Transportation
CREATE TABLE IF NOT EXISTS transportation (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vehicle_number VARCHAR(50),
    driver_name VARCHAR(255),
    driver_phone VARCHAR(50),
    route TEXT,
    capacity INTEGER,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Transportation Bookings
CREATE TABLE IF NOT EXISTS transportation_bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    transportation_id UUID REFERENCES transportation(id),
    pickup_address TEXT,
    pickup_time VARCHAR(50),
    date DATE,
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- VENDORS
-- =====================================================

-- Vendors
CREATE TABLE IF NOT EXISTS vendors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(255),
    address TEXT,
    category VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Vendor Orders
CREATE TABLE IF NOT EXISTS vendor_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID REFERENCES vendors(id),
    items JSONB,
    total_amount DECIMAL(10, 2),
    status VARCHAR(50) DEFAULT 'pending',
    ordered_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    delivered_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- FREEZE MANAGEMENT
-- =====================================================

-- Membership Freezes
CREATE TABLE IF NOT EXISTS freezes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reason_type VARCHAR(100), -- 'Medical Reason', 'Religious Rituals', 'Owner\'s Request', 'Other'
    reason TEXT, -- Detailed reason or sub-reason
    comments TEXT, -- Additional comments
    document_url TEXT, -- URL to uploaded document
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'active', 'expired'
    approved_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- APPOINTMENTS (General)
-- =====================================================

CREATE TABLE IF NOT EXISTS appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    staff_id UUID REFERENCES users(id),
    appointment_type VARCHAR(100),
    date DATE,
    time VARCHAR(50),
    status VARCHAR(50) DEFAULT 'scheduled',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- ADDITIONAL TABLES (Back Office, Front Desk, etc.)
-- =====================================================

-- Daily Followups
CREATE TABLE IF NOT EXISTS daily_followups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    staff_id UUID REFERENCES users(id),
    followup_type VARCHAR(100),
    notes TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Followups (general)
CREATE TABLE IF NOT EXISTS followups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    staff_id UUID REFERENCES users(id),
    followup_type VARCHAR(100),
    notes TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    next_followup_date DATE,
    deadline_date DATE,
    deadline_reason TEXT,
    auto_created BOOLEAN DEFAULT false,
    parent_followup_id UUID REFERENCES followups(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id),
    updated_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE
);


-- Trainer Profiles
CREATE TABLE IF NOT EXISTS trainer_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    uid UUID REFERENCES users(id),
    name VARCHAR(255),
    specialization VARCHAR(255),
    certifications JSONB DEFAULT '[]',
    experience_years INTEGER,
    bio TEXT,
    shift_timings JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Staff (generic staff table)
CREATE TABLE IF NOT EXISTS staff (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    name VARCHAR(255),
    role VARCHAR(100),
    department VARCHAR(100),
    phone VARCHAR(50),
    email VARCHAR(255),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Counsellor Profiles
CREATE TABLE IF NOT EXISTS counsellor_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    uid UUID REFERENCES users(id),
    name VARCHAR(255),
    specialization VARCHAR(255),
    shift_timings JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enquiry Calls
CREATE TABLE IF NOT EXISTS enquiry_calls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    enquiry_id UUID REFERENCES enquiries(id),
    staff_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    call_type VARCHAR(50),
    outcome VARCHAR(100),
    notes TEXT,
    duration_minutes INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- New Member Checklist
CREATE TABLE IF NOT EXISTS new_member_checklist (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    item_name VARCHAR(255),
    is_completed BOOLEAN DEFAULT false,
    completed_by UUID REFERENCES users(id),
    completed_at TIMESTAMP WITH TIME ZONE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Bonus Calls
CREATE TABLE IF NOT EXISTS bonus_calls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    staff_id UUID REFERENCES users(id),
    member_id UUID REFERENCES members(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    call_type VARCHAR(100),
    outcome VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- WhatsApp Greetings
CREATE TABLE IF NOT EXISTS whatsapp_greetings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    greeting_type VARCHAR(100),
    message TEXT,
    sent_by UUID REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'sent',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Call Assignments
CREATE TABLE IF NOT EXISTS call_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    staff_id UUID REFERENCES users(id),
    member_id UUID REFERENCES members(id),
    enquiry_id UUID REFERENCES enquiries(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    assignment_type VARCHAR(100),
    status VARCHAR(50) DEFAULT 'pending',
    due_date DATE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Audit Logs
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    action VARCHAR(255) NOT NULL,
    entity_type VARCHAR(100),
    entity_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(50),
    user_agent TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Maintenance Vendors
CREATE TABLE IF NOT EXISTS maintenance_vendors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(255),
    service_type VARCHAR(100),
    address TEXT,
    is_active BOOLEAN DEFAULT true,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add location_id to maintenance_vendors if it doesn't exist (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'maintenance_vendors' AND column_name = 'location_id') THEN
        ALTER TABLE maintenance_vendors ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL;
    END IF;
END $$;

-- Maintenance Reports
CREATE TABLE IF NOT EXISTS maintenance_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    equipment_id UUID REFERENCES gym_stock(id),
    vendor_id UUID REFERENCES maintenance_vendors(id),
    description TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    priority VARCHAR(50) DEFAULT 'medium',
    reported_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    cost DECIMAL(10, 2),
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Maintenance Checklist
CREATE TABLE IF NOT EXISTS maintenance_checklist (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    item_name VARCHAR(255),
    category VARCHAR(100),
    frequency VARCHAR(50),
    last_checked DATE,
    next_due DATE,
    checked_by UUID REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'pending',
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Transportation Routes
CREATE TABLE IF NOT EXISTS transportation_routes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    route_name VARCHAR(255),
    pickup_address TEXT,
    pickup_time VARCHAR(50),
    drop_address TEXT,
    drop_time VARCHAR(50),
    vehicle_id UUID REFERENCES transportation(id),
    status VARCHAR(50) DEFAULT 'active',
    days_of_week TEXT[],
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add location_id to transportation_routes if it doesn't exist (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'transportation_routes' AND column_name = 'location_id') THEN
        ALTER TABLE transportation_routes ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL;
    END IF;
END $$;

-- =====================================================
-- NEW TABLES FOR EXTENDED FEATURES
-- =====================================================

-- Service Calls (7-day and Monthly)
CREATE TABLE IF NOT EXISTS service_calls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    call_type VARCHAR(50), -- '7day' or 'monthly'
    called_by UUID REFERENCES users(id),
    called_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    notes TEXT,
    feedback TEXT,
    status VARCHAR(50) DEFAULT 'completed',
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Expiry Follow-ups
CREATE TABLE IF NOT EXISTS expiry_followups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    followed_by UUID REFERENCES users(id),
    followed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    response VARCHAR(100), -- 'will_renew', 'considering', 'not_renewing'
    notes TEXT,
    next_followup_date DATE,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add location_id to expiry_followups if it doesn't exist (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'expiry_followups' AND column_name = 'location_id') THEN
        ALTER TABLE expiry_followups ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL;
    END IF;
END $$;

-- Membership Accessories (Free items for yearly members)
CREATE TABLE IF NOT EXISTS membership_accessories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    accessory_type VARCHAR(100), -- 'tshirt', 'bag', 'bottle', etc.
    size VARCHAR(20),
    given_by UUID REFERENCES users(id),
    given_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Buddy Referrals (Structured table for buddy referral management)
CREATE TABLE IF NOT EXISTS buddy_referrals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    referral_name VARCHAR(255) NOT NULL,
    referral_phone VARCHAR(50),
    referral_email VARCHAR(255),
    preferred_call_time VARCHAR(50),
    notes TEXT,
    status VARCHAR(50) DEFAULT 'pending', -- pending, called, transferred, converted
    called BOOLEAN DEFAULT false,
    called_at TIMESTAMP WITH TIME ZONE,
    assigned_counsellor VARCHAR(255),
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    member_admission_date TIMESTAMP WITH TIME ZONE,
    transferred_at TIMESTAMP WITH TIME ZONE,
    converted_at TIMESTAMP WITH TIME ZONE,
    converted_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_buddy_referrals_member_id ON buddy_referrals(member_id);
CREATE INDEX IF NOT EXISTS idx_buddy_referrals_status ON buddy_referrals(status);
CREATE INDEX IF NOT EXISTS idx_buddy_referrals_location_id ON buddy_referrals(location_id);
CREATE INDEX IF NOT EXISTS idx_buddy_referrals_created_at ON buddy_referrals(created_at);

-- Referral Extensions (Buddy Referral 1-month extension)
CREATE TABLE IF NOT EXISTS referral_extensions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    referral_id UUID REFERENCES referrals(id),
    buddy_referral_id UUID REFERENCES buddy_referrals(id) ON DELETE SET NULL,
    extension_days INTEGER DEFAULT 30,
    processed_by UUID REFERENCES users(id),
    processed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    old_expiry DATE,
    new_expiry DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Staff Notices
CREATE TABLE IF NOT EXISTS staff_notices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    content TEXT,
    notice_type VARCHAR(100),
    department VARCHAR(100),
    issued_by UUID REFERENCES users(id),
    is_active BOOLEAN DEFAULT true,
    effective_date DATE,
    expiry_date DATE,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Rules & Regulations
CREATE TABLE IF NOT EXISTS rules_regulations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    department VARCHAR(100), -- 'fitness_floor', 'cafe', 'nutrition', 'all'
    category VARCHAR(100),
    penalty TEXT,
    created_by UUID REFERENCES users(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Staff Onboarding
CREATE TABLE IF NOT EXISTS staff_onboarding (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    staff_id UUID REFERENCES users(id),
    employee_name VARCHAR(255),
    department VARCHAR(100),
    designation VARCHAR(100),
    joining_date DATE,
    offer_letter_sent BOOLEAN DEFAULT false,
    appointment_letter_sent BOOLEAN DEFAULT false,
    documents_submitted BOOLEAN DEFAULT false,
    training_completed BOOLEAN DEFAULT false,
    status VARCHAR(50) DEFAULT 'pending',
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Employment Terms
CREATE TABLE IF NOT EXISTS employment_terms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    staff_id UUID REFERENCES users(id),
    base_salary DECIMAL(10, 2),
    probation_period INTEGER, -- in months
    notice_period INTEGER, -- in days
    working_hours VARCHAR(100),
    benefits JSONB DEFAULT '[]',
    terms_accepted BOOLEAN DEFAULT false,
    accepted_at TIMESTAMP WITH TIME ZONE,
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Renewal Targets
CREATE TABLE IF NOT EXISTS renewal_targets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    trainer_id UUID REFERENCES users(id),
    target_month INTEGER,
    target_year INTEGER,
    target_count INTEGER,
    achieved_count INTEGER DEFAULT 0,
    target_amount DECIMAL(10, 2),
    achieved_amount DECIMAL(10, 2) DEFAULT 0,
    created_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Renewal Follow-up Calls
CREATE TABLE IF NOT EXISTS renewal_followup_calls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    trainer_id UUID REFERENCES users(id),
    called_by UUID REFERENCES users(id),
    called_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    response VARCHAR(100),
    notes TEXT,
    next_followup_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Disciplinary Actions
CREATE TABLE IF NOT EXISTS disciplinary_actions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    trainer_id UUID REFERENCES users(id),
    action_type VARCHAR(100), -- 'verbal_warning', 'written_warning', 'suspension', etc.
    reason TEXT,
    issued_by UUID REFERENCES users(id),
    issued_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    acknowledged BOOLEAN DEFAULT false,
    acknowledged_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Wish Calls (Birthday/Anniversary from Nutrition)
CREATE TABLE IF NOT EXISTS wish_calls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    event_type VARCHAR(50), -- 'birthday' or 'anniversary'
    called_by UUID REFERENCES users(id),
    called_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    department VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Non-Member BC Sessions
CREATE TABLE IF NOT EXISTS non_member_bc (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(255),
    bc_data JSONB,
    amount_paid DECIMAL(10, 2),
    payment_status VARCHAR(50),
    created_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Supplement Orders
CREATE TABLE IF NOT EXISTS supplement_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    items JSONB,
    total_amount DECIMAL(10, 2),
    ordered_by UUID REFERENCES users(id),
    ordered_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    status VARCHAR(50) DEFAULT 'pending',
    approved_by UUID REFERENCES users(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    received_at TIMESTAMP WITH TIME ZONE,
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PT Notifications
CREATE TABLE IF NOT EXISTS pt_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    trainer_id UUID REFERENCES users(id),
    member_id UUID REFERENCES members(id),
    notification_type VARCHAR(100),
    title VARCHAR(255),
    message TEXT,
    read BOOLEAN DEFAULT false,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PT Slots
CREATE TABLE IF NOT EXISTS pt_slots (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    trainer_id UUID REFERENCES users(id),
    slot_date DATE,
    start_time TIME,
    end_time TIME,
    is_available BOOLEAN DEFAULT true,
    member_id UUID REFERENCES members(id),
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Cafe Stock Taking
CREATE TABLE IF NOT EXISTS cafe_stock_taking (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    items JSONB,
    taken_by UUID REFERENCES users(id),
    taken_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    discrepancies JSONB,
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add membership_expiry column to members if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'membership_expiry') THEN
        ALTER TABLE members ADD COLUMN membership_expiry DATE;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'birthday') THEN
        ALTER TABLE members ADD COLUMN birthday DATE;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'anniversary') THEN
        ALTER TABLE members ADD COLUMN anniversary DATE;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'last_attended') THEN
        ALTER TABLE members ADD COLUMN last_attended TIMESTAMP WITH TIME ZONE;
    END IF;
END $$;

-- Add transfer_history to enquiries if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'transfer_history') THEN
        ALTER TABLE enquiries ADD COLUMN transfer_history JSONB DEFAULT '[]';
    END IF;
END $$;

-- Add call_made and related columns to referrals
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'referrals' AND column_name = 'call_made') THEN
        ALTER TABLE referrals ADD COLUMN call_made BOOLEAN DEFAULT false;
        ALTER TABLE referrals ADD COLUMN called_at TIMESTAMP WITH TIME ZONE;
        ALTER TABLE referrals ADD COLUMN called_by UUID;
        ALTER TABLE referrals ADD COLUMN call_notes TEXT;
        ALTER TABLE referrals ADD COLUMN transferred_from UUID;
        ALTER TABLE referrals ADD COLUMN transferred_at TIMESTAMP WITH TIME ZONE;
    END IF;
END $$;

-- Add followup_type to nutrition_followups if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'nutrition_followups' AND column_name = 'followup_type') THEN
        ALTER TABLE nutrition_followups ADD COLUMN followup_type VARCHAR(50);
    END IF;
END $$;

-- Add extended membership form fields to members
DO $$
BEGIN
    -- Full name
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'full_name') THEN
        ALTER TABLE members ADD COLUMN full_name VARCHAR(255);
    END IF;
    
    -- Membership ID (auto-generated)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'membership_id') THEN
        ALTER TABLE members ADD COLUMN membership_id VARCHAR(50) UNIQUE;
    END IF;
    
    -- Serial Number (auto-generated)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'sr_no') THEN
        ALTER TABLE members ADD COLUMN sr_no VARCHAR(50);
    END IF;
    
    -- Pin code
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'pin_code') THEN
        ALTER TABLE members ADD COLUMN pin_code VARCHAR(20);
    END IF;
    
    -- Occupation
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'occupation') THEN
        ALTER TABLE members ADD COLUMN occupation VARCHAR(100);
    END IF;
    
    -- Instagram ID
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'instagram_id') THEN
        ALTER TABLE members ADD COLUMN instagram_id VARCHAR(100);
    END IF;
    
    -- Marital Status
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'marital_status') THEN
        ALTER TABLE members ADD COLUMN marital_status VARCHAR(20);
    END IF;
    
    -- Emergency contact relation
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'emergency_contact_name') THEN
        ALTER TABLE members ADD COLUMN emergency_contact_name VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'emergency_contact_relation') THEN
        ALTER TABLE members ADD COLUMN emergency_contact_relation VARCHAR(50);
    END IF;
    
    -- Physician details
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'physician_name') THEN
        ALTER TABLE members ADD COLUMN physician_name VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'physician_phone') THEN
        ALTER TABLE members ADD COLUMN physician_phone VARCHAR(50);
    END IF;
    
    -- Package includes (JSONB)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'package_includes') THEN
        ALTER TABLE members ADD COLUMN package_includes JSONB DEFAULT '{}';
    END IF;
    
    -- Interested in (JSONB)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'interested_in') THEN
        ALTER TABLE members ADD COLUMN interested_in JSONB DEFAULT '{}';
    END IF;
    
    -- References (JSONB array)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'references') THEN
        ALTER TABLE members ADD COLUMN "references" JSONB DEFAULT '[]';
    END IF;
    
    -- Terms and disclaimer acceptance
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'terms_accepted') THEN
        ALTER TABLE members ADD COLUMN terms_accepted BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'disclaimer_accepted') THEN
        ALTER TABLE members ADD COLUMN disclaimer_accepted BOOLEAN DEFAULT false;
    END IF;
    
    -- Membership start/end
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'membership_start') THEN
        ALTER TABLE members ADD COLUMN membership_start DATE;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'membership_end') THEN
        ALTER TABLE members ADD COLUMN membership_end DATE;
    END IF;
    
    -- Registered by (staff who registered the member)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'registered_by') THEN
        ALTER TABLE members ADD COLUMN registered_by UUID;
    END IF;
    
    -- Created by (front desk user who registered the member)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'created_by') THEN
        ALTER TABLE members ADD COLUMN created_by UUID;
    END IF;
    
    -- Add foreign key constraint for created_by if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'members' AND column_name = 'created_by')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'members' AND constraint_name = 'fk_members_created_by') THEN
        ALTER TABLE members ADD CONSTRAINT fk_members_created_by 
            FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Registration source
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'registration_source') THEN
        ALTER TABLE members ADD COLUMN registration_source VARCHAR(50);
    END IF;
    
    -- Enquiry ID (link to original enquiry if converted)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'enquiry_id') THEN
        ALTER TABLE members ADD COLUMN enquiry_id UUID;
    END IF;
    
    -- Add foreign key constraint for enquiry_id if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'members' AND column_name = 'enquiry_id')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'enquiries')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'members' AND constraint_name = 'fk_members_enquiry_id') THEN
        ALTER TABLE members ADD CONSTRAINT fk_members_enquiry_id 
            FOREIGN KEY (enquiry_id) REFERENCES enquiries(id) ON DELETE SET NULL;
    END IF;
    
    -- Consent-Disclaimer acceptance
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'consent_accepted') THEN
        ALTER TABLE members ADD COLUMN consent_accepted BOOLEAN DEFAULT false;
    END IF;
    
    -- Declaration acceptance
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'declaration_accepted') THEN
        ALTER TABLE members ADD COLUMN declaration_accepted BOOLEAN DEFAULT false;
    END IF;
    
    -- Medical History (stored as JSONB for flexibility)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'medical_history') THEN
        ALTER TABLE members ADD COLUMN medical_history JSONB DEFAULT '{}';
    END IF;
    
    -- Service-Specific Consents (stored as JSONB)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'service_consents') THEN
        ALTER TABLE members ADD COLUMN service_consents JSONB DEFAULT '{}';
    END IF;
    
    -- Additional Details (Service Details, Fees, Course, Balance, Signatures)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'additional_details') THEN
        ALTER TABLE members ADD COLUMN additional_details JSONB DEFAULT '{}';
    END IF;
    
    -- Add registration_form_data column to store complete registration form sample/data
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'registration_form_data') THEN
        ALTER TABLE members ADD COLUMN registration_form_data JSONB DEFAULT '{}';
    END IF;
    
    -- Add buddy_referrals JSONB array to store buddy referral data
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'buddy_referrals') THEN
        ALTER TABLE members ADD COLUMN buddy_referrals JSONB DEFAULT '[]';
    END IF;
    
    -- Add new_member_checklist JSONB array to store checklist items
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'new_member_checklist') THEN
        ALTER TABLE members ADD COLUMN new_member_checklist JSONB DEFAULT '[]';
    END IF;
    
    -- Add join_date if not exists (for filtering new members)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'join_date') THEN
        ALTER TABLE members ADD COLUMN join_date DATE;
    END IF;
    
    -- Add membership_type if it doesn't exist (new system: gold/platinum/diamond only)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'membership_type') THEN
        ALTER TABLE members ADD COLUMN membership_type VARCHAR(20) CHECK (
            membership_type IS NULL OR membership_type IN ('gold', 'platinum', 'diamond')
        );
    END IF;
    
    -- Add vip_locker JSONB column if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'members' AND column_name = 'vip_locker') THEN
        ALTER TABLE members ADD COLUMN vip_locker JSONB DEFAULT '{}';
    END IF;
END $$;

-- Update membership_type constraint to include all allowed values (if column already exists)
-- This fixes the case where the column exists but has an old constraint
DO $$
DECLARE
    constraint_name TEXT;
BEGIN
    -- Find and drop any existing CHECK constraint on membership_type column
    SELECT conname INTO constraint_name
    FROM pg_constraint
    WHERE conrelid = 'members'::regclass
    AND contype = 'c'
    AND conname LIKE '%membership_type%';
    
    IF constraint_name IS NOT NULL THEN
        EXECUTE format('ALTER TABLE members DROP CONSTRAINT IF EXISTS %I', constraint_name);
    END IF;
    
    -- Also try dropping with the standard name
    ALTER TABLE members DROP CONSTRAINT IF EXISTS members_membership_type_check;
    
    -- Recreate constraint with new allowed values (gold, platinum, diamond only)
    -- Remove old values: basic, premium, standard, silver
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'members' AND column_name = 'membership_type'
    ) THEN
        ALTER TABLE members ADD CONSTRAINT members_membership_type_check 
        CHECK (membership_type IS NULL OR membership_type IN ('gold', 'platinum', 'diamond'));
    END IF;
END $$;

-- Map existing members' membership_plan to membership_type
DO $$
DECLARE
    basic_count INTEGER;
    premium_count INTEGER;
    default_count INTEGER;
BEGIN
    -- Map legacy membership_plan strings to new tier names
    -- premium -> platinum
    UPDATE members 
    SET membership_type = 'platinum'
    WHERE membership_type IS NULL 
    AND membership_plan IS NOT NULL
    AND TRIM(membership_plan) != ''
    AND LOWER(TRIM(membership_plan)) LIKE '%premium%';
    
    GET DIAGNOSTICS premium_count = ROW_COUNT;
    
    -- standard -> gold
    UPDATE members 
    SET membership_type = 'gold'
    WHERE membership_type IS NULL 
    AND membership_plan IS NOT NULL
    AND TRIM(membership_plan) != ''
    AND (LOWER(TRIM(membership_plan)) LIKE '%standard%' OR LOWER(TRIM(membership_plan)) LIKE '%gold%');
    
    GET DIAGNOSTICS basic_count = ROW_COUNT;
    
    -- basic/regular/others -> gold (basic tier becomes gold in new system)
    UPDATE members 
    SET membership_type = 'gold'
    WHERE membership_type IS NULL 
    AND membership_plan IS NOT NULL
    AND TRIM(membership_plan) != '';
    
    GET DIAGNOSTICS default_count = ROW_COUNT;
    
    RAISE NOTICE 'Mapped existing members to membership_type: % platinum, % gold, % gold/defaulted', 
        premium_count, basic_count, default_count;
END $$;

-- Migrate existing members from old system (silver/gold/platinum) to new system (gold/platinum/diamond)
-- This updates all 1800+ existing member records to match the new membership type system
-- Mapping: Silver -> Gold, Gold -> Platinum, Platinum -> Diamond
DO $$
DECLARE
    silver_to_gold_count INTEGER;
    old_gold_to_platinum_count INTEGER;
    platinum_to_diamond_count INTEGER;
    basic_to_gold_count INTEGER;
    premium_to_platinum_count INTEGER;
    standard_to_gold_count INTEGER;
    total_updated INTEGER;
BEGIN
    -- IMPORTANT: Update in reverse order to avoid double conversion
    -- Step 1: Old Platinum -> New Diamond (premium tier becomes diamond)
    -- Do this FIRST so we don't convert gold->platinum->diamond
    UPDATE members 
    SET membership_type = 'diamond',
        updated_at = NOW()
    WHERE membership_type = 'platinum';
    
    GET DIAGNOSTICS platinum_to_diamond_count = ROW_COUNT;
    
    -- Step 2: Old Gold -> New Platinum (standard tier becomes platinum)
    -- Only update gold that hasn't been converted yet
    UPDATE members 
    SET membership_type = 'platinum',
        updated_at = NOW()
    WHERE membership_type = 'gold';
    
    GET DIAGNOSTICS old_gold_to_platinum_count = ROW_COUNT;
    
    -- Step 3: Old Silver -> New Gold (basic tier becomes gold)
    UPDATE members 
    SET membership_type = 'gold',
        updated_at = NOW()
    WHERE membership_type = 'silver';
    
    GET DIAGNOSTICS silver_to_gold_count = ROW_COUNT;
    
    -- Step 4: Also handle legacy basic/premium/standard values if they exist
    -- premium -> platinum (but check if it's already diamond from step 1)
    UPDATE members 
    SET membership_type = 'platinum',
        updated_at = NOW()
    WHERE membership_type = 'premium';
    
    GET DIAGNOSTICS premium_to_platinum_count = ROW_COUNT;
    
    -- basic -> gold
    UPDATE members 
    SET membership_type = 'gold',
        updated_at = NOW()
    WHERE membership_type = 'basic';
    
    GET DIAGNOSTICS basic_to_gold_count = ROW_COUNT;
    
    -- standard -> gold
    UPDATE members 
    SET membership_type = 'gold',
        updated_at = NOW()
    WHERE membership_type = 'standard';
    
    GET DIAGNOSTICS standard_to_gold_count = ROW_COUNT;
    
    total_updated := silver_to_gold_count + old_gold_to_platinum_count + platinum_to_diamond_count + 
                     basic_to_gold_count + premium_to_platinum_count + standard_to_gold_count;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Membership Type Migration Complete';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Old Silver -> New Gold: % members', silver_to_gold_count;
    RAISE NOTICE 'Old Gold -> New Platinum: % members', old_gold_to_platinum_count;
    RAISE NOTICE 'Old Platinum -> New Diamond: % members', platinum_to_diamond_count;
    RAISE NOTICE 'Legacy Basic -> Gold: % members', basic_to_gold_count;
    RAISE NOTICE 'Legacy Premium -> Platinum: % members', premium_to_platinum_count;
    RAISE NOTICE 'Legacy Standard -> Gold: % members', standard_to_gold_count;
    RAISE NOTICE 'Total Members Updated: %', total_updated;
    RAISE NOTICE '========================================';
END $$;

-- Payment Types Table
CREATE TABLE IF NOT EXISTS payment_types (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    category VARCHAR(50), -- 'membership', 'service', 'product', 'other'
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_payment_types_code ON payment_types(code);
CREATE INDEX IF NOT EXISTS idx_payment_types_category ON payment_types(category);
CREATE INDEX IF NOT EXISTS idx_payment_types_active ON payment_types(is_active);

-- Insert default payment types
INSERT INTO payment_types (code, name, description, category, display_order) VALUES
('MEMBERSHIP_GOLD', 'Membership - Gold', 'Gold membership payment', 'membership', 1),
('MEMBERSHIP_PLATINUM', 'Membership - Platinum', 'Platinum membership payment', 'membership', 2),
('MEMBERSHIP_DIAMOND', 'Membership - Diamond', 'Diamond membership payment (FYFJ)', 'membership', 3),
('PERSONAL_TRAINING', 'Personal Training', 'Personal training session payment', 'service', 4),
('MASSAGE', 'Massage', 'Massage service payment', 'service', 5),
('SPIVY', 'Spivy', 'Spivy service payment', 'service', 6),
('SUPPLEMENTS', 'Supplements', 'Supplement purchase payment', 'product', 7),
('MEALS', 'Meals', 'Meal plan payment', 'product', 8),
('OTHER', 'Other', 'Other payment type', 'other', 99)
ON CONFLICT (code) DO NOTHING;

-- Add payment columns to payments table if they don't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'payment_type') THEN
        ALTER TABLE payments ADD COLUMN payment_type VARCHAR(50);
    END IF;
    
    -- Add payment_type_id column if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'payment_type_id') THEN
        ALTER TABLE payments ADD COLUMN payment_type_id UUID REFERENCES payment_types(id);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'receipt_number') THEN
        ALTER TABLE payments ADD COLUMN receipt_number VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'description') THEN
        ALTER TABLE payments ADD COLUMN description TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'location_id') THEN
        ALTER TABLE payments ADD COLUMN location_id UUID REFERENCES locations(id);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'created_by') THEN
        ALTER TABLE payments ADD COLUMN created_by UUID REFERENCES users(id);
    END IF;
    
    -- Add transaction_id if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'transaction_id') THEN
        ALTER TABLE payments ADD COLUMN transaction_id VARCHAR(100);
    END IF;
    
    -- Add invoice_number if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'invoice_number') THEN
        ALTER TABLE payments ADD COLUMN invoice_number VARCHAR(100);
    END IF;
    
    -- Add due_date if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'due_date') THEN
        ALTER TABLE payments ADD COLUMN due_date TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add updated_at if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'updated_at') THEN
        ALTER TABLE payments ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
    
    -- Add updated_by if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'updated_by') THEN
        ALTER TABLE payments ADD COLUMN updated_by UUID REFERENCES users(id);
    END IF;
    
    -- Add foreign key constraint for updated_by if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'payments' AND column_name = 'updated_by')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'payments' AND constraint_name = 'payments_updated_by_fkey') THEN
        ALTER TABLE payments ADD CONSTRAINT payments_updated_by_fkey 
            FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL;
    END IF;
END $$;

-- Remove swimming_tasks table and constraints if they exist (feature removed)
DO $$
DECLARE
    constraint_name_var TEXT;
BEGIN
    -- Check if swimming_tasks table exists
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'swimming_tasks') THEN
        -- Drop all foreign key constraints on swimming_tasks
        FOR constraint_name_var IN 
            SELECT tc.constraint_name 
            FROM information_schema.table_constraints tc
            WHERE tc.table_name = 'swimming_tasks' 
            AND tc.constraint_type = 'FOREIGN KEY'
        LOOP
            BEGIN
                EXECUTE format('ALTER TABLE swimming_tasks DROP CONSTRAINT IF EXISTS %I CASCADE', constraint_name_var);
                RAISE NOTICE 'Dropped constraint: %', constraint_name_var;
            EXCEPTION WHEN OTHERS THEN
                RAISE NOTICE 'Error dropping constraint %: %', constraint_name_var, SQLERRM;
            END;
        END LOOP;
        
        -- Drop all indexes on swimming_tasks
        FOR constraint_name_var IN 
            SELECT indexname 
            FROM pg_indexes 
            WHERE tablename = 'swimming_tasks'
        LOOP
            BEGIN
                EXECUTE format('DROP INDEX IF EXISTS %I CASCADE', constraint_name_var);
                RAISE NOTICE 'Dropped index: %', constraint_name_var;
            EXCEPTION WHEN OTHERS THEN
                RAISE NOTICE 'Error dropping index %: %', constraint_name_var, SQLERRM;
            END;
        END LOOP;
        
        -- Finally, drop the table itself
        DROP TABLE IF EXISTS swimming_tasks CASCADE;
        RAISE NOTICE 'Dropped swimming_tasks table';
    ELSE
        RAISE NOTICE 'swimming_tasks table does not exist, skipping cleanup';
    END IF;
END $$;

-- =====================================================
-- MEMBERS TABLE - JSONB FIELD STRUCTURES
-- =====================================================
-- 
-- medical_history JSONB structure:
-- {
--   "exercised_before": boolean,
--   "purpose_of_joining": string,
--   "par_q": {
--     "heart_condition": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "chest_pain_activity": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "chest_pain_past_month": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "dizziness": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "bone_joint_problem": {"year1": boolean, "year2": boolean, "year3": boolean}
--   },
--   "health_history": {
--     "heart_problems": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "blood_pressure": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "diabetes": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "chronic_illness": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "recent_surgery": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "pregnancy": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "thyroid": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "pcod": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "cholesterol": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "hernia": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "cancer": {"year1": boolean, "year2": boolean, "year3": boolean},
--     "corona": {"year1": boolean, "year2": boolean, "year3": boolean}
--   },
--   "vaccination": {
--     "first": boolean,
--     "second": boolean,
--     "booster": boolean
--   },
--   "habits": string,
--   "other_medical_conditions": string
-- }
--
-- service_consents JSONB structure:
-- {
--   "massage": {
--     "accepted": boolean,
--     "excluded_areas": string
--   },
--   "personal_training": {
--     "accepted": boolean,
--     "daily_training": boolean
--   },
--   "swimming": {
--     "accepted": boolean,
--     "skin_allergy": boolean
--   },
--   "nutricafe": {
--     "accepted": boolean
--   }
-- }
--
-- additional_details JSONB structure:
-- {
--   "service_details": string,
--   "fees": {
--     "amount": string,
--     "paid_date": string (ISO date)
--   },
--   "course": {
--     "details": string,
--     "receipt_number": string
--   },
--   "balance": {
--     "amount": string,
--     "date": string (ISO date)
--   },
--   "parent_guardian": {
--     "name": string,
--     "signature": string
--   },
--   "counselor": {
--     "name": string,
--     "signature": string
--   },
--   "front_desk_officer": {
--     "name": string,
--     "signature": string
--   }
-- }
--

-- Add extended enquiry form fields to enquiries table
DO $$
BEGIN
    -- Personal Information
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'first_name') THEN
        ALTER TABLE enquiries ADD COLUMN first_name VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'middle_name') THEN
        ALTER TABLE enquiries ADD COLUMN middle_name VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'surname') THEN
        ALTER TABLE enquiries ADD COLUMN surname VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'address') THEN
        ALTER TABLE enquiries ADD COLUMN address TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'pin_code') THEN
        ALTER TABLE enquiries ADD COLUMN pin_code VARCHAR(20);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'date_of_birth') THEN
        ALTER TABLE enquiries ADD COLUMN date_of_birth DATE;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'occupation') THEN
        ALTER TABLE enquiries ADD COLUMN occupation VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'gender') THEN
        ALTER TABLE enquiries ADD COLUMN gender VARCHAR(20);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'marital_status') THEN
        ALTER TABLE enquiries ADD COLUMN marital_status VARCHAR(20);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'height') THEN
        ALTER TABLE enquiries ADD COLUMN height DECIMAL(5, 2);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'weight') THEN
        ALTER TABLE enquiries ADD COLUMN weight DECIMAL(5, 2);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'bmi') THEN
        ALTER TABLE enquiries ADD COLUMN bmi DECIMAL(5, 2);
    END IF;
    
    -- Workout History
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'workout_frequency') THEN
        ALTER TABLE enquiries ADD COLUMN workout_frequency VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'months_not_worked_out') THEN
        ALTER TABLE enquiries ADD COLUMN months_not_worked_out INTEGER;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'current_member_status') THEN
        ALTER TABLE enquiries ADD COLUMN current_member_status VARCHAR(20);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'current_club_name') THEN
        ALTER TABLE enquiries ADD COLUMN current_club_name VARCHAR(200);
    END IF;
    
    -- Fitness Goals
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'fitness_goals') THEN
        ALTER TABLE enquiries ADD COLUMN fitness_goals JSONB DEFAULT '{}';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'other_fitness_goal') THEN
        ALTER TABLE enquiries ADD COLUMN other_fitness_goal TEXT;
    END IF;
    
    -- Enquiry Source Details
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'enquiry_source') THEN
        ALTER TABLE enquiries ADD COLUMN enquiry_source JSONB DEFAULT '{}';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'telemarketing_details') THEN
        ALTER TABLE enquiries ADD COLUMN telemarketing_details TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'referred_by_member') THEN
        ALTER TABLE enquiries ADD COLUMN referred_by_member VARCHAR(200);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'referred_by_staff') THEN
        ALTER TABLE enquiries ADD COLUMN referred_by_staff VARCHAR(200);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'other_source_details') THEN
        ALTER TABLE enquiries ADD COLUMN other_source_details TEXT;
    END IF;
    
    -- Medical Information
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'medications') THEN
        ALTER TABLE enquiries ADD COLUMN medications TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'ailments') THEN
        ALTER TABLE enquiries ADD COLUMN ailments TEXT;
    END IF;
    
    -- PAR-Q and Medical History (JSONB for flexibility)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'par_q_responses') THEN
        ALTER TABLE enquiries ADD COLUMN par_q_responses JSONB DEFAULT '{}';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'exercised_before') THEN
        ALTER TABLE enquiries ADD COLUMN exercised_before BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'purpose_of_joining') THEN
        ALTER TABLE enquiries ADD COLUMN purpose_of_joining TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'health_history') THEN
        ALTER TABLE enquiries ADD COLUMN health_history JSONB DEFAULT '{}';
    END IF;
    
    -- Vaccination Details
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'vaccination_first') THEN
        ALTER TABLE enquiries ADD COLUMN vaccination_first BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'vaccination_second') THEN
        ALTER TABLE enquiries ADD COLUMN vaccination_second BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'vaccination_booster') THEN
        ALTER TABLE enquiries ADD COLUMN vaccination_booster BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'habits') THEN
        ALTER TABLE enquiries ADD COLUMN habits TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'other_medical_conditions') THEN
        ALTER TABLE enquiries ADD COLUMN other_medical_conditions TEXT;
    END IF;
    
    -- Services Interested
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'services_interested') THEN
        ALTER TABLE enquiries ADD COLUMN services_interested TEXT[];
    END IF;
    
    -- Consent and Meta
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'consent_given') THEN
        ALTER TABLE enquiries ADD COLUMN consent_given BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'attendant_name') THEN
        ALTER TABLE enquiries ADD COLUMN attendant_name VARCHAR(200);
    END IF;
    
    -- Member Signature (stored as base64 data URL or image URL)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'member_signature') THEN
        ALTER TABLE enquiries ADD COLUMN member_signature TEXT;
    END IF;
    
    -- Membership Type Interested
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'membership_type_interested') THEN
        ALTER TABLE enquiries ADD COLUMN membership_type_interested VARCHAR(50) CHECK (
            membership_type_interested IS NULL OR membership_type_interested IN ('gold', 'platinum', 'diamond')
        );
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'enquiry_type') THEN
        ALTER TABLE enquiries ADD COLUMN enquiry_type VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'priority') THEN
        ALTER TABLE enquiries ADD COLUMN priority VARCHAR(20) DEFAULT 'medium';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'created_by') THEN
        ALTER TABLE enquiries ADD COLUMN created_by UUID;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'updated_at') THEN
        ALTER TABLE enquiries ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
    
    -- Add form_data column to store comprehensive enquiry form data
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'form_data') THEN
        ALTER TABLE enquiries ADD COLUMN form_data JSONB DEFAULT '{}';
    END IF;
    
    -- Add preferred_call_time if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'preferred_call_time') THEN
        ALTER TABLE enquiries ADD COLUMN preferred_call_time VARCHAR(50);
    END IF;
    
    -- Add assigned_counsellor if not exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'assigned_counsellor') THEN
        ALTER TABLE enquiries ADD COLUMN assigned_counsellor VARCHAR(255);
    END IF;
    
    -- Follow-up tracking fields
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'callback_date') THEN
        ALTER TABLE enquiries ADD COLUMN callback_date DATE;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'callback_time') THEN
        ALTER TABLE enquiries ADD COLUMN callback_time TIME;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'followup_history') THEN
        ALTER TABLE enquiries ADD COLUMN followup_history JSONB DEFAULT '[]'::jsonb;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'last_followup_at') THEN
        ALTER TABLE enquiries ADD COLUMN last_followup_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'next_followup_date') THEN
        ALTER TABLE enquiries ADD COLUMN next_followup_date DATE;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'followup_notification_sent') THEN
        ALTER TABLE enquiries ADD COLUMN followup_notification_sent BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'followup_overdue_warning_sent') THEN
        ALTER TABLE enquiries ADD COLUMN followup_overdue_warning_sent BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'completed_at') THEN
        ALTER TABLE enquiries ADD COLUMN completed_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Track if enquiry has been converted to member
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'converted_to_member_id') THEN
        ALTER TABLE enquiries ADD COLUMN converted_to_member_id UUID REFERENCES members(id) ON DELETE SET NULL;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'converted_at') THEN
        ALTER TABLE enquiries ADD COLUMN converted_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add first_contact_deadline if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'first_contact_deadline') THEN
        ALTER TABLE enquiries ADD COLUMN first_contact_deadline TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add first_contact_made_at if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'first_contact_made_at') THEN
        ALTER TABLE enquiries ADD COLUMN first_contact_made_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    -- Add updated_by if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'updated_by') THEN
        ALTER TABLE enquiries ADD COLUMN updated_by UUID REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Add foreign key constraint for updated_by if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'enquiries' AND column_name = 'updated_by')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'enquiries' AND constraint_name = 'enquiries_updated_by_fkey') THEN
        ALTER TABLE enquiries ADD CONSTRAINT enquiries_updated_by_fkey 
            FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL;
    END IF;
END $$;

-- Add missing columns to followups table if they don't exist
DO $$
BEGIN
    -- Deadline date
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'deadline_date') THEN
        ALTER TABLE followups ADD COLUMN deadline_date DATE;
    END IF;
    
    -- Deadline reason
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'deadline_reason') THEN
        ALTER TABLE followups ADD COLUMN deadline_reason TEXT;
    END IF;
    
    -- Auto created flag
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'auto_created') THEN
        ALTER TABLE followups ADD COLUMN auto_created BOOLEAN DEFAULT false;
    END IF;
    
    -- Parent followup ID
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'parent_followup_id') THEN
        ALTER TABLE followups ADD COLUMN parent_followup_id UUID;
    END IF;
    
    -- Add foreign key constraint for parent_followup_id if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'followups' AND column_name = 'parent_followup_id')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'followups' AND constraint_name = 'fk_followups_parent') THEN
        ALTER TABLE followups ADD CONSTRAINT fk_followups_parent 
            FOREIGN KEY (parent_followup_id) REFERENCES followups(id) ON DELETE SET NULL;
    END IF;
    
    -- Location ID
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'location_id') THEN
        ALTER TABLE followups ADD COLUMN location_id UUID;
    END IF;
    
    -- Add foreign key constraint for location_id if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'followups' AND column_name = 'location_id')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'locations')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'followups' AND constraint_name = 'fk_followups_location') THEN
        ALTER TABLE followups ADD CONSTRAINT fk_followups_location 
            FOREIGN KEY (location_id) REFERENCES locations(id) ON DELETE SET NULL;
    END IF;
    
    -- Created by
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'created_by') THEN
        ALTER TABLE followups ADD COLUMN created_by UUID;
    END IF;
    
    -- Add foreign key constraint for created_by if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'followups' AND column_name = 'created_by')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'followups' AND constraint_name = 'fk_followups_created_by') THEN
        ALTER TABLE followups ADD CONSTRAINT fk_followups_created_by 
            FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Updated by
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'updated_by') THEN
        ALTER TABLE followups ADD COLUMN updated_by UUID;
    END IF;
    
    -- Add foreign key constraint for updated_by if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'followups' AND column_name = 'updated_by')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'followups' AND constraint_name = 'fk_followups_updated_by') THEN
        ALTER TABLE followups ADD CONSTRAINT fk_followups_updated_by 
            FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Updated at
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'followups' AND column_name = 'updated_at') THEN
        ALTER TABLE followups ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE;
    END IF;
END $$;

-- =====================================================
-- ENSURE ALL TABLES HAVE location_id COLUMN
-- =====================================================
-- Add location_id to all tables that need it (for existing databases)
-- This ensures indexes can be created even if tables were created without location_id initially
DO $$
DECLARE
    tables_to_check TEXT[] := ARRAY[
        'maintenance_vendors',
        'transportation_routes',
        'expiry_followups',
        'service_calls',
        'users',
        'members',
        'attendance',
        'bookings',
        'payments',
        'enquiries',
        'staff_attendance',
        'expenses',
        'cash_handovers',
        'membership_rates',
        'pt_sessions',
        'pt_trials',
        'cafe_menu',
        'cafe_orders',
        'cafe_stock',
        'merchandise',
        'offer_letters',
        'appointment_letters',
        'studio_instructors',
        'studio_classes',
        'studio_class_bookings',
        'inbody_devices',
        'essl_devices',
        'followups',
        'workout_cards',
        'nutrition_plans',
        'nutrition_appointments',
        'nutrition_followups',
        'nutrition_result_sheets',
        'supplement_sales',
        'nutrition_member_assignments',
        'bc_counselling',
        'non_member_bc',
        'supplement_orders',
        'enquiry_calls',
        'new_member_checklist',
        'bonus_calls',
        'whatsapp_greetings',
        'call_assignments',
        'gym_stock',
        'maintenance_requests',
        'buddy_referrals',
        'checklist_templates'
    ];
    tbl_name TEXT;
BEGIN
    FOREACH tbl_name IN ARRAY tables_to_check
    LOOP
        IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND information_schema.tables.table_name = tbl_name)
           AND NOT EXISTS (
               SELECT 1 FROM information_schema.columns 
               WHERE table_schema = 'public' AND information_schema.columns.table_name = tbl_name AND information_schema.columns.column_name = 'location_id'
           ) THEN
            BEGIN
                EXECUTE format('ALTER TABLE %I ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL', tbl_name);
            EXCEPTION WHEN OTHERS THEN
                -- Ignore errors if table doesn't exist or column already exists
                NULL;
            END;
        END IF;
    END LOOP;
END $$;

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================

-- Member indexes
CREATE INDEX IF NOT EXISTS idx_members_email ON members(email);
CREATE INDEX IF NOT EXISTS idx_members_phone ON members(phone);
CREATE INDEX IF NOT EXISTS idx_members_location ON members(location_id);
CREATE INDEX IF NOT EXISTS idx_members_status ON members(status);
CREATE INDEX IF NOT EXISTS idx_members_membership_id ON members(membership_id);
CREATE INDEX IF NOT EXISTS idx_members_location_status ON members(location_id, status);
CREATE INDEX IF NOT EXISTS idx_members_location_created ON members(location_id, created_at);
CREATE INDEX IF NOT EXISTS idx_members_full_name ON members(full_name);
CREATE INDEX IF NOT EXISTS idx_members_date_of_birth ON members(date_of_birth);
CREATE INDEX IF NOT EXISTS idx_members_gender ON members(gender);
CREATE INDEX IF NOT EXISTS idx_members_created_by ON members(created_by);
CREATE INDEX IF NOT EXISTS idx_members_registered_by ON members(registered_by);
CREATE INDEX IF NOT EXISTS idx_members_enquiry_id ON members(enquiry_id);
CREATE INDEX IF NOT EXISTS idx_members_membership_start ON members(membership_start);
CREATE INDEX IF NOT EXISTS idx_members_membership_end ON members(membership_end);
CREATE INDEX IF NOT EXISTS idx_members_membership_type ON members(membership_type);

-- Attendance indexes
CREATE INDEX IF NOT EXISTS idx_attendance_member ON attendance(member_id);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance(check_in);
CREATE INDEX IF NOT EXISTS idx_attendance_location ON attendance(location_id);
CREATE INDEX IF NOT EXISTS idx_attendance_location_date ON attendance(location_id, check_in);

-- Booking indexes
CREATE INDEX IF NOT EXISTS idx_bookings_member ON bookings(member_id);
CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings(date);
CREATE INDEX IF NOT EXISTS idx_bookings_location ON bookings(location_id);
CREATE INDEX IF NOT EXISTS idx_bookings_location_date ON bookings(location_id, date);

-- Payment indexes
CREATE INDEX IF NOT EXISTS idx_payments_member ON payments(member_id);
CREATE INDEX IF NOT EXISTS idx_payments_location ON payments(location_id);
CREATE INDEX IF NOT EXISTS idx_payments_location_date ON payments(location_id, payment_date);
CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);

-- Enquiry indexes (optimized for performance)
CREATE INDEX IF NOT EXISTS idx_enquiries_status ON enquiries(status);
CREATE INDEX IF NOT EXISTS idx_enquiries_location ON enquiries(location_id);
CREATE INDEX IF NOT EXISTS idx_enquiries_location_status ON enquiries(location_id, status);
CREATE INDEX IF NOT EXISTS idx_enquiries_created_at ON enquiries(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_enquiries_updated_at ON enquiries(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_enquiries_enquiry_type ON enquiries(enquiry_type);
CREATE INDEX IF NOT EXISTS idx_enquiries_location_created ON enquiries(location_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_enquiries_location_status_created ON enquiries(location_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_enquiries_assigned_to ON enquiries(assigned_to);
CREATE INDEX IF NOT EXISTS idx_enquiries_created_by ON enquiries(created_by);
-- Index for auto-reassign query: enquiries that need reassignment (status='new', no first contact, deadline passed)
CREATE INDEX IF NOT EXISTS idx_enquiries_auto_reassign ON enquiries(status, first_contact_deadline) 
    WHERE first_contact_made_at IS NULL AND status = 'new';

-- Notification indexes
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_status ON notifications(status);

-- Additional location-based indexes for other tables
CREATE INDEX IF NOT EXISTS idx_staff_attendance_location ON staff_attendance(location_id);
CREATE INDEX IF NOT EXISTS idx_staff_attendance_location_date ON staff_attendance(location_id, date);
CREATE INDEX IF NOT EXISTS idx_expenses_location ON expenses(location_id);
CREATE INDEX IF NOT EXISTS idx_cash_handovers_location ON cash_handovers(location_id);
CREATE INDEX IF NOT EXISTS idx_membership_rates_location ON membership_rates(location_id);
CREATE INDEX IF NOT EXISTS idx_pt_sessions_location ON pt_sessions(location_id);
CREATE INDEX IF NOT EXISTS idx_pt_trials_location ON pt_trials(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_menu_location ON cafe_menu(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_orders_location ON cafe_orders(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_stock_location ON cafe_stock(location_id);
CREATE INDEX IF NOT EXISTS idx_merchandise_location ON merchandise(location_id);
CREATE INDEX IF NOT EXISTS idx_offer_letters_location ON offer_letters(location_id);
CREATE INDEX IF NOT EXISTS idx_appointment_letters_location ON appointment_letters(location_id);
CREATE INDEX IF NOT EXISTS idx_studio_instructors_location ON studio_instructors(location_id);
CREATE INDEX IF NOT EXISTS idx_studio_classes_location ON studio_classes(location_id);
CREATE INDEX IF NOT EXISTS idx_studio_class_bookings_location ON studio_class_bookings(location_id);

-- =====================================================
-- ROW LEVEL SECURITY - DISABLE RLS ON ALL TABLES
-- =====================================================

-- Disable RLS on all tables in the public schema
-- This allows both backend (service_role) and frontend (authenticated) to access all tables
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT tablename FROM pg_tables WHERE schemaname = 'public') LOOP
        EXECUTE format('ALTER TABLE IF EXISTS %I DISABLE ROW LEVEL SECURITY', r.tablename);
    END LOOP;
END $$;

-- Explicitly disable RLS on key tables (in case the loop above missed any)
ALTER TABLE IF EXISTS users DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS members DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS locations DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS attendance DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS payments DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS bookings DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS enquiries DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS pt_sessions DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS notifications DISABLE ROW LEVEL SECURITY;

-- =====================================================
-- STORAGE BUCKET (Run in Supabase Dashboard)
-- =====================================================
-- 1. Go to Storage in Supabase Dashboard
-- 2. Create a new bucket called 'uploads'
-- 3. Set it to public if you want public file access
-- 4. Create folders: members/, documents/, receipts/

COMMENT ON TABLE members IS 'Gym members and their subscription details';
COMMENT ON TABLE users IS 'Staff and admin users of the system';
COMMENT ON TABLE locations IS 'Gym branch locations';

-- =====================================================
-- CROSSFIT & SPINNING STUDIO TABLES
-- =====================================================

-- Studio Instructors (must be created before studio_classes due to foreign key)
CREATE TABLE IF NOT EXISTS studio_instructors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    specialization TEXT[] NOT NULL, -- crossfit, spinning, hiit
    certification VARCHAR(200),
    shift_start TIME,
    shift_end TIME,
    phone VARCHAR(20),
    email VARCHAR(100),
    status VARCHAR(20) DEFAULT 'active',
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_by UUID,
    updated_at TIMESTAMP WITH TIME ZONE
);

-- Studio Classes (CrossFit, Spinning, HIIT, Functional)
CREATE TABLE IF NOT EXISTS studio_classes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    class_name VARCHAR(100) NOT NULL,
    class_type VARCHAR(50) NOT NULL, -- crossfit, spinning, hiit, functional
    instructor_id UUID REFERENCES studio_instructors(id),
    session_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    max_capacity INTEGER DEFAULT 20,
    current_enrollment INTEGER DEFAULT 0,
    difficulty_level VARCHAR(20) DEFAULT 'intermediate', -- beginner, intermediate, advanced
    description TEXT,
    equipment_needed TEXT[],
    status VARCHAR(20) DEFAULT 'scheduled', -- scheduled, in_progress, completed, cancelled
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE,
    updated_by UUID,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    cancelled_by UUID
);

-- Studio Class Bookings
CREATE TABLE IF NOT EXISTS studio_class_bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    class_session_id UUID REFERENCES studio_classes(id),
    member_id UUID REFERENCES members(id),
    status VARCHAR(20) DEFAULT 'confirmed', -- confirmed, cancelled, attended, no_show
    notes TEXT,
    booked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    booked_by UUID,
    attended_at TIMESTAMP WITH TIME ZONE,
    marked_by UUID,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    cancelled_by UUID,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL
);

-- Studio Equipment Maintenance
CREATE TABLE IF NOT EXISTS studio_equipment_maintenance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    equipment_name VARCHAR(100) NOT NULL,
    equipment_type VARCHAR(50) NOT NULL, -- bike, barbell, kettlebell, etc.
    issue_description TEXT NOT NULL,
    priority VARCHAR(20) DEFAULT 'medium', -- low, medium, high, critical
    status VARCHAR(20) DEFAULT 'pending', -- pending, in_progress, completed
    reported_by UUID,
    reported_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    assigned_to UUID,
    completed_at TIMESTAMP WITH TIME ZONE,
    resolution_notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    updated_at TIMESTAMP WITH TIME ZONE,
    updated_by UUID
);

-- Studio Checklists
CREATE TABLE IF NOT EXISTS studio_checklists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    date DATE NOT NULL,
    checklist_type VARCHAR(50) NOT NULL, -- opening, closing, equipment
    items JSONB NOT NULL,
    completed_by UUID,
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- INBODY BC MACHINE INTEGRATION
-- =====================================================

-- InBody Devices
CREATE TABLE IF NOT EXISTS inbody_devices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_name VARCHAR(255) NOT NULL,
    device_model VARCHAR(100),
    device_serial VARCHAR(100) UNIQUE,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    api_endpoint VARCHAR(500),
    account_name VARCHAR(255),
    api_key VARCHAR(500),
    webhook_secret VARCHAR(500), -- Optional webhook secret for verification
    is_active BOOLEAN DEFAULT true,
    installation_date DATE,
    last_sync TIMESTAMP WITH TIME ZONE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if they don't exist (for existing databases)
DO $$
BEGIN
    -- Add api_key column if it doesn't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'inbody_devices' AND column_name = 'api_key'
    ) THEN
        ALTER TABLE inbody_devices ADD COLUMN api_key VARCHAR(500);
    END IF;
    
    -- Add webhook_secret column if it doesn't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'inbody_devices' AND column_name = 'webhook_secret'
    ) THEN
        ALTER TABLE inbody_devices ADD COLUMN webhook_secret VARCHAR(500);
    END IF;
    
    -- Add TempData columns to inbody_measurements if they don't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'inbody_measurements' AND column_name = 'is_temp_data'
    ) THEN
        ALTER TABLE inbody_measurements ADD COLUMN is_temp_data BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'inbody_measurements' AND column_name = 'needs_review'
    ) THEN
        ALTER TABLE inbody_measurements ADD COLUMN needs_review BOOLEAN DEFAULT false;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'inbody_measurements' AND column_name = 'reviewed_at'
    ) THEN
        ALTER TABLE inbody_measurements ADD COLUMN reviewed_at TIMESTAMP WITH TIME ZONE;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'inbody_measurements' AND column_name = 'reviewed_by'
    ) THEN
        ALTER TABLE inbody_measurements ADD COLUMN reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL;
    END IF;
    
    -- Add member details columns from InBody result sheet
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_name') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_name VARCHAR(255);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_user_id_from_api') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_user_id_from_api VARCHAR(100);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_height') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_height DECIMAL(5, 2);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_date_of_birth') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_date_of_birth VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_gender') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_gender VARCHAR(10);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_age') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_age DECIMAL(4, 1);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_mobile_number') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_mobile_number VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_email') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_email VARCHAR(255);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_date_of_registration') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_date_of_registration VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_memo') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_memo TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'inbody_test_datetime') THEN
        ALTER TABLE inbody_measurements ADD COLUMN inbody_test_datetime VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'weight_normal_range_lower') THEN
        ALTER TABLE inbody_measurements ADD COLUMN weight_normal_range_lower DECIMAL(5, 2);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'weight_normal_range_upper') THEN
        ALTER TABLE inbody_measurements ADD COLUMN weight_normal_range_upper DECIMAL(5, 2);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'tbw_normal_range_lower') THEN
        ALTER TABLE inbody_measurements ADD COLUMN tbw_normal_range_lower DECIMAL(5, 2);
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'inbody_measurements' AND column_name = 'tbw_normal_range_upper') THEN
        ALTER TABLE inbody_measurements ADD COLUMN tbw_normal_range_upper DECIMAL(5, 2);
    END IF;
END $$;

-- InBody User Mapping (maps InBody UserID/UserToken to members)
CREATE TABLE IF NOT EXISTS inbody_user_mapping (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    inbody_user_id VARCHAR(100) NOT NULL,
    inbody_user_token VARCHAR(100), -- Phone number for global search
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    device_id UUID REFERENCES inbody_devices(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT true,
    enrolled_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(inbody_user_id, device_id)
);

-- InBody Measurements (raw data from InBody device)
CREATE TABLE IF NOT EXISTS inbody_measurements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    inbody_user_id VARCHAR(100),
    device_id UUID REFERENCES inbody_devices(id) ON DELETE SET NULL,
    measurement_date TIMESTAMP WITH TIME ZONE NOT NULL,
    raw_data JSONB NOT NULL, -- Full InBody API response
    -- Common InBody metrics extracted for easy querying
    weight DECIMAL(5, 2), -- kg
    bmi DECIMAL(4, 2),
    body_fat_percentage DECIMAL(5, 2),
    muscle_mass DECIMAL(5, 2), -- kg
    visceral_fat_level INTEGER,
    basal_metabolic_rate INTEGER, -- kcal
    body_water_percentage DECIMAL(5, 2),
    protein DECIMAL(5, 2), -- kg
    minerals DECIMAL(5, 2), -- kg
    -- Segment analysis
    right_arm_fat DECIMAL(5, 2),
    left_arm_fat DECIMAL(5, 2),
    trunk_fat DECIMAL(5, 2),
    right_leg_fat DECIMAL(5, 2),
    left_leg_fat DECIMAL(5, 2),
    -- Additional metrics
    skeletal_muscle_mass DECIMAL(5, 2), -- kg
    body_fat_mass DECIMAL(5, 2), -- kg
    lean_body_mass DECIMAL(5, 2), -- kg
    -- Weight and TBW Normal Ranges
    weight_normal_range_lower DECIMAL(5, 2), -- kg
    weight_normal_range_upper DECIMAL(5, 2), -- kg
    tbw_normal_range_lower DECIMAL(5, 2), -- percentage
    tbw_normal_range_upper DECIMAL(5, 2), -- percentage
    -- Member details from InBody dashboard
    inbody_name VARCHAR(255), -- Name from InBody
    inbody_user_id_from_api VARCHAR(100), -- ID from InBody API response
    inbody_height DECIMAL(5, 2), -- cm
    inbody_date_of_birth VARCHAR(50), -- Date of Birth from InBody
    inbody_gender VARCHAR(10), -- M/F
    inbody_age DECIMAL(4, 1), -- Age from InBody
    inbody_mobile_number VARCHAR(50), -- Mobile Number from InBody
    inbody_email VARCHAR(255), -- E-mail from InBody
    inbody_date_of_registration VARCHAR(50), -- Date of Registration from InBody
    inbody_memo TEXT, -- Memo from InBody
    inbody_test_datetime VARCHAR(50), -- TestDate/Time from InBody
    -- Report generation
    report_generated BOOLEAN DEFAULT false,
    report_url TEXT,
    shared_with_member BOOLEAN DEFAULT false,
    -- TempData handling (needs review if profile doesn't match)
    is_temp_data BOOLEAN DEFAULT false,
    needs_review BOOLEAN DEFAULT false,
    reviewed_at TIMESTAMP WITH TIME ZONE,
    reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL,
    shared_at TIMESTAMP WITH TIME ZONE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- InBody Reports (generated PDF reports)
CREATE TABLE IF NOT EXISTS inbody_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    measurement_id UUID REFERENCES inbody_measurements(id) ON DELETE CASCADE,
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    report_type VARCHAR(50) DEFAULT 'standard', -- 'standard', 'detailed', 'comparison'
    file_url TEXT NOT NULL,
    file_name VARCHAR(255),
    file_size INTEGER, -- bytes
    generated_by UUID REFERENCES users(id),
    generated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    shared_with_member BOOLEAN DEFAULT false,
    shared_at TIMESTAMP WITH TIME ZONE,
    download_count INTEGER DEFAULT 0,
    last_downloaded_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for InBody tables
CREATE INDEX IF NOT EXISTS idx_inbody_devices_serial ON inbody_devices(device_serial);
CREATE INDEX IF NOT EXISTS idx_inbody_devices_location ON inbody_devices(location_id);
CREATE INDEX IF NOT EXISTS idx_inbody_devices_is_active ON inbody_devices(is_active);
CREATE INDEX IF NOT EXISTS idx_inbody_user_mapping_user_id ON inbody_user_mapping(inbody_user_id);
CREATE INDEX IF NOT EXISTS idx_inbody_user_mapping_token ON inbody_user_mapping(inbody_user_token);
CREATE INDEX IF NOT EXISTS idx_inbody_user_mapping_member ON inbody_user_mapping(member_id);
CREATE INDEX IF NOT EXISTS idx_inbody_user_mapping_device ON inbody_user_mapping(device_id);
CREATE INDEX IF NOT EXISTS idx_inbody_user_mapping_is_active ON inbody_user_mapping(is_active);
CREATE INDEX IF NOT EXISTS idx_inbody_measurements_member ON inbody_measurements(member_id);
CREATE INDEX IF NOT EXISTS idx_inbody_measurements_date ON inbody_measurements(measurement_date);
CREATE INDEX IF NOT EXISTS idx_inbody_measurements_user_id ON inbody_measurements(inbody_user_id);
CREATE INDEX IF NOT EXISTS idx_inbody_measurements_device ON inbody_measurements(device_id);
CREATE INDEX IF NOT EXISTS idx_inbody_measurements_report_generated ON inbody_measurements(report_generated);
CREATE INDEX IF NOT EXISTS idx_inbody_reports_measurement ON inbody_reports(measurement_id);
CREATE INDEX IF NOT EXISTS idx_inbody_reports_member ON inbody_reports(member_id);
CREATE INDEX IF NOT EXISTS idx_inbody_reports_generated_at ON inbody_reports(generated_at);

-- Note: Basic attendance indexes are created earlier in the schema (around line 1932)
-- These are additional indexes for eSSL and other fields added via ALTER TABLE

-- Indexes for eSSL tables
CREATE INDEX IF NOT EXISTS idx_essl_devices_serial ON essl_devices(serial_number);
CREATE INDEX IF NOT EXISTS idx_essl_devices_location ON essl_devices(location_id);
CREATE INDEX IF NOT EXISTS idx_essl_user_mapping_user_id ON essl_user_mapping(essl_user_id);
CREATE INDEX IF NOT EXISTS idx_essl_user_mapping_member ON essl_user_mapping(member_id);
CREATE INDEX IF NOT EXISTS idx_essl_user_mapping_staff ON essl_user_mapping(staff_id);
CREATE INDEX IF NOT EXISTS idx_essl_user_mapping_device ON essl_user_mapping(device_serial_number);
CREATE INDEX IF NOT EXISTS idx_essl_transactions_user_id ON essl_transactions(essl_user_id);
CREATE INDEX IF NOT EXISTS idx_essl_transactions_serial ON essl_transactions(serial_number);
CREATE INDEX IF NOT EXISTS idx_essl_transactions_datetime ON essl_transactions(log_date_time);
CREATE INDEX IF NOT EXISTS idx_essl_transactions_processed ON essl_transactions(processed);
CREATE INDEX IF NOT EXISTS idx_essl_transactions_attendance ON essl_transactions(attendance_id);
CREATE INDEX IF NOT EXISTS idx_essl_transactions_staff_attendance ON essl_transactions(staff_attendance_id);
-- Create indexes for eSSL transaction columns and other attendance fields (after columns are added)
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'essl_transaction_id') THEN
        CREATE INDEX IF NOT EXISTS idx_attendance_essl_transaction ON attendance(essl_transaction_id);
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'check_in_transaction_id') THEN
        CREATE INDEX IF NOT EXISTS idx_attendance_check_in_transaction ON attendance(check_in_transaction_id);
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'check_out_transaction_id') THEN
        CREATE INDEX IF NOT EXISTS idx_attendance_check_out_transaction ON attendance(check_out_transaction_id);
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'status') THEN
        CREATE INDEX IF NOT EXISTS idx_attendance_status ON attendance(status);
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'attendance' AND column_name = 'marked_by') THEN
        CREATE INDEX IF NOT EXISTS idx_attendance_marked_by ON attendance(marked_by);
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'staff_attendance' AND column_name = 'essl_transaction_id') THEN
        CREATE INDEX IF NOT EXISTS idx_staff_attendance_essl_transaction ON staff_attendance(essl_transaction_id);
    END IF;
END $$;

-- Indexes for CrossFit/Studio tables
CREATE INDEX IF NOT EXISTS idx_studio_classes_date ON studio_classes(session_date);
CREATE INDEX IF NOT EXISTS idx_studio_classes_type ON studio_classes(class_type);
CREATE INDEX IF NOT EXISTS idx_studio_classes_instructor ON studio_classes(instructor_id);
CREATE INDEX IF NOT EXISTS idx_studio_bookings_class ON studio_class_bookings(class_session_id);
CREATE INDEX IF NOT EXISTS idx_studio_bookings_member ON studio_class_bookings(member_id);
CREATE INDEX IF NOT EXISTS idx_studio_maintenance_status ON studio_equipment_maintenance(status);

-- =====================================================
-- DISCLAIMERS AND TERMS
-- =====================================================

-- Table to store disclaimers and terms
CREATE TABLE IF NOT EXISTS disclaimers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type VARCHAR(50) NOT NULL, -- 'consent_disclaimer', 'general_terms', 'massage_consent', 'pt_consent', 'swimming_consent', 'nutricafe_consent'
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    version INTEGER DEFAULT 1,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_disclaimers_type ON disclaimers(type);
CREATE INDEX IF NOT EXISTS idx_disclaimers_active ON disclaimers(is_active);

-- Insert full Consent-Disclaimer (20 points)
INSERT INTO disclaimers (type, title, content, version, is_active, created_at, updated_at)
VALUES 
    (
        'consent_disclaimer',
        'the XL gym Consent - Disclaimer',
        'A. I do hereby give my consent to participate in the physical fitness exercise/program/package conducted at the XL gym club/studios.

1. Benefits of Exercise: Increased work capacity, improved cardiovascular efficiency, strength, flexibility, power, endurance, and body composition.

2. Types of Activities: Aerobic activities (treadmill, walking, running, cycling, rowing, group aerobics, swimming), callisthenics, and weight lifting.

3. General Health Benefits & Disclaimers: Benefits for heart, lungs, muscles, and joints, but such effects cannot be guaranteed.

4. Health Risks and Precautions: Acknowledges that reactions of heart/lung/blood vessel systems to exercise are unpredictable, detailing risks like abnormal changes in blood pressure or heart attacks, and potential injuries from weight lifting or calisthenics if warm-up/procedures are not followed.

5. Gym Liability Waiver (Injuries): States that the XL gym "shall not be liable for any damage arising from injuries sustained by me while and during the exercise program or thereafter."

6. Voluntary Participation & Health Conditions: Recognizes voluntary use of the gym and states that the undersigned has no medical, physical, mental, or emotional health conditions that would hinder participation.

7. Awareness of Risks & Medical Clearance: Warrants physical fitness, acknowledges risks, and emphasizes the member''s responsibility to obtain medical clearance.

8. Equipment Use: States that it can be dangerous to use equipment without familiarity and requires obtaining competent instructions.

9. Minor Member Clause & Indemnification: For members under 18, the parent/guardian assumes full responsibility for injury/loss and agrees to indemnify and hold harmless the XL gym and its personnel from negligence, claims, demands, and liabilities.

10. Release and Assumption of Risk: Explicitly states the document serves as a release and assumption of risk for the member''s heirs, executors, and family members.

11. Photo Consent: Grants permission for photos of progress to be taken and used by the XL gym for advertising.

12. Medical Testing Disclaimer: Clarifies that gym testing and evaluation are not a replacement for medical tests or physician services.

13. Member Responsibility for Health Care: States the member is "ultimately responsible for my health care" and agrees to comply with gym rules and regulations.

14. Use of Facilities & Non-Member Access: Member acknowledges proper use of facilities. Granting access to non-members incurs full responsibility for claims and risks loss of membership.

15. Valuables & Supplements: Members are responsible for their valuables, fees are non-refundable/non-transferable, and while supplements are recommended, their consumption is at the member''s own risk, requiring physician consultation.

16. Clinical/Physical Contact: Mentions that clinical and/or physical contact for purposes like range of motion, stretching, and teaching technique may occur between the trainer, member, and other members.

17. Medical Insurance Recommendation: Strongly recommends participants have medical insurance and submit doctor''s clearance.

18. Food/Drinks/Smoking Rules: Restricts food/drink intake before/after exercise and prohibits smoking during workouts.

19. Medical Conditions & Indemnity: Acknowledges that exercise can precipitate or aggravate medical conditions and indemnifies the XL gym against such occurrences.

20. Slippery Surfaces & Indemnity: Understands and accepts risks from slippery surfaces (sweating, water, oil) and agrees to take precautions, indemnifying the gym for incidents arising from such events.',
        1,
        true,
        NOW(),
        NOW()
    ),
    (
        'massage_consent',
        'Section B: In case I am opting for Massage',
        '1. Member understands that the massage therapist does not diagnose illness, prescribe medicine, or perform bone/joint manipulations.

2. Massage is not a substitute for medical examination/diagnosis, and the member must see a physician for ailments.

3. Member declares known medical conditions in the prescribed form and agrees to keep the therapist updated on their health.

4. Member is informed about the use of various substances (oil, powder, ointments) during massage and potential side effects, absolving the gym/masseur of responsibility.

5. Member is informed about potential slippery conditions or difficulties with equipment and agrees to exercise care, absolving the gym of responsibility for mishaps.

6. Member may specify areas (a) and (b) that should be excluded from massage.',
        1,
        true,
        NOW(),
        NOW()
    ),
    (
        'pt_consent',
        'Section C: In case I am opting for Personal Training',
        '1. Workout time will be finalized before personal training sessions start.

2. Sessions are conducted strictly as per schedule; no extensions for missed sessions. If a member is absent for a scheduled session, they can be marked absent. Acknowledges that results may vary.

3. Personal training is strictly on an alternate day basis, but daily training is optional with an additional fee. Member acknowledges potential physical contact during classes and consents to it, absolving the XL gym and instructors from injury/discomfort liability.',
        1,
        true,
        NOW(),
        NOW()
    ),
    (
        'swimming_consent',
        'Section D: In case I am opting for Swimming',
        '1. Member will strictly follow gym rules and not violate rules during swimming.

2. Member is aware of risks and precautions.

3. Member will read and follow instructions on the swimming area/notice board.

4. Member understands the need to wear proper swimming costumes.

5. Member must declare if they are allergic to any chemicals used in the swimming pool (Skin allergy: Yes/No).

6. Member indemnifies the gym against all claims, losses, and damages arising from negligence or recklessness.

7. Member agrees to follow pre & post-treatment instructions, confirms the accuracy of their provided information, and assumes responsibility for their health/wellbeing/nutrition, absolving the gym from liability for adverse effects from the swimming program.',
        1,
        true,
        NOW(),
        NOW()
    ),
    (
        'nutricafe_consent',
        'Section E: In case I am opting for Nutricafe',
        '1. Outlines the general terms and conditions for "Meals" (products).

2. Advises members to read terms carefully before ordering to understand changes, problems, and other information.

3. Describes the service as a premium meal delivery subscription using seasonal, sustainable, nutrient-rich, high-protein foods.

4. Strongly suggests seeking medical advice before starting any nutritional program, stating their information is not medical advice. Disclaims responsibility for disregarding professional medical advice based on their publications or communications.

5. States that if the member has medical conditions affecting dietary requirements (allergies, intolerances, illnesses), they must not use the services or seek medical advice beforehand.',
        1,
        true,
        NOW(),
        NOW()
    )
ON CONFLICT DO NOTHING;

-- =====================================================
-- TRIGGERS FOR UPDATED_AT
-- =====================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for tables with updated_at column
DO $$
DECLARE
    table_name TEXT;
    tables_with_updated_at TEXT[] := ARRAY[
        'locations', 'users', 'members', 'payments', 'membership_rates',
        'cafe_menu', 'merchandise', 'offer_letters', 'appointment_letters',
        'studio_instructors', 'studio_classes', 'enquiries', 'buddy_referrals'
    ];
BEGIN
    FOREACH table_name IN ARRAY tables_with_updated_at
    LOOP
        EXECUTE format('
            DROP TRIGGER IF EXISTS update_%s_updated_at ON %I;
            CREATE TRIGGER update_%s_updated_at
                BEFORE UPDATE ON %I
                FOR EACH ROW
                EXECUTE FUNCTION update_updated_at_column();
        ', table_name, table_name, table_name, table_name);
    END LOOP;
END $$;

-- =====================================================
-- SEED DATA - Default Locations and Superadmin
-- =====================================================

-- Insert default locations (Sangli and Kolhapur)
INSERT INTO locations (id, name, address, city, state, country, phone, email, is_active, created_at, updated_at)
VALUES 
    ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'Sangli', 'Main Street, Sangli', 'Sangli', 'Maharashtra', 'India', '+91-1234567890', 'sangli@thexlgym.com', true, NOW(), NOW()),
    ('b2c3d4e5-f6a7-8901-bcde-f12345678901', 'Kolhapur', 'City Center, Kolhapur', 'Kolhapur', 'Maharashtra', 'India', '+91-1234567891', 'kolhapur@thexlgym.com', true, NOW(), NOW())
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    address = EXCLUDED.address,
    city = EXCLUDED.city,
    state = EXCLUDED.state,
    country = EXCLUDED.country,
    phone = EXCLUDED.phone,
    email = EXCLUDED.email,
    is_active = EXCLUDED.is_active,
    updated_at = NOW();

-- Insert superadmin user (password: TheXL@Gym2024!Secure - hashed with bcrypt)
-- NOTE: You should change this password after first login!
INSERT INTO users (id, email, password, password_hash, name, role, location_id, permissions, is_active, created_at)
VALUES (
    'c3d4e5f6-a7b8-9012-cdef-123456789012',
    'superadmin@thexlgym.com',
    '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
    '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    'Super Admin',
    'superadmin',
    NULL,
    '["all"]',
    true,
    NOW()
)
ON CONFLICT (email) DO UPDATE SET
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active,
    updated_at = NOW();

-- Insert location-based admin users (Sangli and Kolhapur admins)
-- These are admins with location_id set, so everything created under them is mapped to their location
-- Superadmin (superadmin@thexlgym.com) can monitor and manage everything across all locations
INSERT INTO users (id, email, password, password_hash, name, role, location_id, permissions, is_active, created_at)
VALUES 
    (
        'd4e5f6a7-b8c9-0123-defa-234567890123',
        'admin.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Admin',
        'admin',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["all"]',
        true,
        NOW()
    ),
    (
        'e5f6a7b8-c9d0-1234-efab-345678901234',
        'admin.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Admin',
        'admin',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["all"]',
        true,
        NOW()
    )
ON CONFLICT (email) DO UPDATE SET
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active,
    updated_at = NOW();

-- Front desk users removed - functionality moved to admin and super admin
-- Only Anjali (Anjali Kulkarni) is kept as a reference user (see below)

-- Insert additional role-based users for testing
INSERT INTO users (id, email, password, password_hash, name, role, location_id, permissions, is_active, created_at)
VALUES 
    -- Trainers
    (
        'b8c9d0e1-f2a3-4567-bcde-678901234567',
        'trainer.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Trainer',
        'trainer',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["pt_sessions", "members", "classes"]',
        true,
        NOW()
    ),
    -- PT Manager
    (
        'c9d0e1f2-a3b4-5678-cdef-789012345678',
        'ptmanager.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli PT Manager',
        'pt_manager',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["pt_sessions", "trainers", "leaves", "members"]',
        true,
        NOW()
    ),
    -- Operations Manager - Sangli (removed - functionality moved to admin)
    -- (
    --     'd0e1f2a3-b4c5-6789-defa-890123456789',
    --     'operations.sangli@thexlgym.com',
    --     '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    --     '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    --     'Sangli Operations Manager',
    --     'operations',
    --     'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    --     '["floor", "trainers", "leaves", "members", "targets", "sales"]',
    --     true,
    --     NOW()
    -- ),
    -- Nutritionist
    (
        'e1f2a3b4-c5d6-7890-efab-901234567890',
        'nutritionist.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Nutritionist',
        'nutritionist',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["nutrition", "bc_counselling", "members"]',
        true,
        NOW()
    ),
    -- Accountant
    (
        'f2a3b4c5-d6e7-8901-fabc-012345678901',
        'accountant@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Accountant',
        'accountant',
        NULL,
        '["payments", "expenses", "reports", "salary"]',
        true,
        NOW()
    ),
    -- HRM (disabled - commented out)
    -- (
    --     'a3b4c5d6-e7f8-9012-abcd-123456789012',
    --     'hrm@thexlgym.com',
    --     '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    --     '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    --     'HR Manager',
    --     'hrm',
    --     NULL,
    --     '["staff", "leaves", "notices", "onboarding", "salary"]',
    --     true,
    --     NOW()
    -- ),
    -- Cafe Manager
    (
        'b4c5d6e7-f8a9-0123-bcde-234567890123',
        'cafe.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Cafe Manager',
        'cafe',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["cafe", "menu", "orders", "stock"]',
        true,
        NOW()
    ),
    -- Studio Manager removed - functionality moved to admin and super admin
    -- Operations Manager - Kolhapur (removed - functionality moved to admin)
    -- (
    --     'd6e7f8a9-b0c1-2345-defa-456789012345',
    --     'operations.kolhapur@thexlgym.com',
    --     '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    --     '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    --     'Kolhapur Operations Manager',
    --     'operations',
    --     'b2c3d4e5-f6a7-8901-bcde-f12345678901',
    --     '["call_assignments", "service_calls", "targets", "performance", "all"]',
    --     true,
    --     NOW()
    -- ),
    -- Back Office - Sangli
    (
        'e7f8a9b0-c1d2-3456-efab-567890123456',
        'backoffice.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Back Office',
        'back_office',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["followups", "absent_members", "membership_expiry", "birthdays", "service_calls"]',
        true,
        NOW()
    ),
    -- Back Office - Kolhapur
    (
        'e8f9a0b1-c2d3-4567-fabc-678901234567',
        'backoffice.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Back Office',
        'back_office',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["followups", "absent_members", "membership_expiry", "birthdays", "service_calls"]',
        true,
        NOW()
    ),
    -- Maintenance - Sangli
    (
        'f8a9b0c1-d2e3-4567-fabc-678901234567',
        'maintenance.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Maintenance Staff',
        'maintenance',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["maintenance", "equipment", "reports", "checklist"]',
        true,
        NOW()
    ),
    -- Maintenance - Kolhapur
    (
        'f9a0b1c2-d3e4-5678-abcd-789012345678',
        'maintenance.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Maintenance Staff',
        'maintenance',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["maintenance", "equipment", "reports", "checklist"]',
        true,
        NOW()
    ),
    -- Cafe - Kolhapur
    (
        'a0b1c2d3-e4f5-6789-bcde-890123456789',
        'cafe.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Cafe Manager',
        'cafe',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["cafe", "menu", "orders", "stock"]',
        true,
        NOW()
    ),
    -- Nutritionist - Kolhapur
    (
        'b1c2d3e4-f5a6-7890-cdef-901234567890',
        'nutritionist.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Nutritionist',
        'nutritionist',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["nutrition", "bc_counselling", "members"]',
        true,
        NOW()
    ),
    -- PT Manager - Kolhapur
    (
        'c2d3e4f5-a6b7-8901-defa-012345678901',
        'ptmanager.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur PT Manager',
        'pt_manager',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["pt_sessions", "trainers", "leaves", "members"]',
        true,
        NOW()
    ),
    -- Trainer - Kolhapur
    (
        'd3e4f5a6-b7c8-9012-efab-123456789012',
        'trainer.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Trainer',
        'trainer',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["pt_sessions", "members", "classes"]',
        true,
        NOW()
    )
ON CONFLICT (email) DO UPDATE SET
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active,
    updated_at = NOW();

-- =====================================================
-- MEMBER USER ACCOUNTS FOR LOGIN
-- =====================================================
-- Add test member user accounts that can login to the mobile app
-- Password: TheXL@Gym2024!Secure (same as other test users)

INSERT INTO users (id, email, password, password_hash, name, role, location_id, permissions, is_active, created_at)
VALUES 
    (
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (member ID)
        'suhani@gmail.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Suhani Omprakash Malu',
        'member',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
        '["view_own_profile", "view_own_workouts", "view_own_progress", "view_own_diet_plans", "book_sessions"]',
        true,
        NOW()
    ),
    (
        'd399d39c-5b70-414c-bec1-3b4d8f3d4908', -- Ayush Vijay Patil (member ID)
        'ayushpatil@gmail.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Ayush Vijay Patil',
        'member',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
        '["view_own_profile", "view_own_workouts", "view_own_progress", "view_own_diet_plans", "book_sessions"]',
        true,
        NOW()
    ),
    (
        '23115edb-ac14-4a80-8637-f9cf8d30269d', -- Vedant Satish Jadhav (member ID)
        'vedujadhav131@gmail.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Vedant Satish Jadhav',
        'member',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
        '["view_own_profile", "view_own_workouts", "view_own_progress", "view_own_diet_plans", "book_sessions"]',
        true,
        NOW()
    )
ON CONFLICT (email) DO UPDATE SET
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active,
    updated_at = NOW();

-- =====================================================
-- COMPREHENSIVE SEED DATA FOR ALL TABLES
-- =====================================================

-- =====================================================
-- NEW MEMBER DATA (Replacing existing members)
-- =====================================================

-- ⚠️⚠️⚠️ ALL DELETE STATEMENTS COMMENTED OUT TO PRESERVE PRODUCTION DATA ⚠️⚠️⚠️
-- These DELETE statements will WIPE OUT ALL YOUR REAL DATA including:
-- - All attendance records
-- - All payments
-- - All PT sessions
-- - All enquiries
-- - All InBody measurements
-- - All appointments, bookings, notifications, etc.
-- DO NOT UNCOMMENT UNLESS YOU WANT TO DELETE EVERYTHING!
-- ⚠️⚠️⚠️ ALL DELETE STATEMENTS COMMENTED OUT TO PRESERVE PRODUCTION DATA ⚠️⚠️⚠️

-- Delete related records first (to avoid foreign key constraint violations)
-- Note: Delete in reverse order of dependencies
-- DELETE FROM attendance;
-- DELETE FROM payments;
-- DELETE FROM pt_sessions;
-- DELETE FROM pt_trials;
-- DELETE FROM bookings;
-- DELETE FROM booking_slots;
-- DELETE FROM nutrition_appointments;
-- DELETE FROM nutrition_member_assignments;
-- DELETE FROM nutrition_plans;
-- DELETE FROM nutrition_result_sheets;
-- DELETE FROM nutrition_followups;
-- DELETE FROM supplement_sales;
-- DELETE FROM inbody_measurements;
-- DELETE FROM inbody_user_mapping;
-- DELETE FROM essl_user_mapping;
-- DELETE FROM membership_accessories;
-- DELETE FROM freezes;
-- DELETE FROM new_member_checklist;
-- DELETE FROM referral_extensions;
-- DELETE FROM referral_call_tracking;
-- DELETE FROM buddy_referrals;
-- DELETE FROM referrals;
-- DELETE FROM appointments;
-- DELETE FROM followups;
-- DELETE FROM massage_notifications;
-- DELETE FROM massage_feedback;
-- DELETE FROM massage_notification_schedules;
-- DELETE FROM cafe_orders WHERE member_id IS NOT NULL;
-- DELETE FROM appointment_slots WHERE booked_by IS NOT NULL;
-- DELETE FROM enquiry_calls;
-- DELETE FROM call_assignments;
-- DELETE FROM bonus_calls;
-- DELETE FROM phone_enquiry_transfers;
-- DELETE FROM enquiries;
-- DELETE FROM merchandise_sales;
-- DELETE FROM notifications WHERE member_id IS NOT NULL;
-- DELETE FROM transportation_bookings;
-- DELETE FROM daily_followups;
-- DELETE FROM whatsapp_greetings;
-- DELETE FROM transportation_routes;
-- DELETE FROM service_calls;
-- DELETE FROM expiry_followups;
-- DELETE FROM renewal_followup_calls;
-- DELETE FROM wish_calls;
-- DELETE FROM pt_notifications;
-- DELETE FROM pt_slots;
-- DELETE FROM studio_class_bookings;
-- DELETE FROM bc_counselling;

-- ⚠️ COMMENTED OUT TO PRESERVE EXISTING MEMBER DATA (1838+ members)
-- DO NOT UNCOMMENT UNLESS YOU WANT TO DELETE ALL MEMBERS
-- Now delete members
-- DELETE FROM members;

-- ⚠️⚠️⚠️ SAMPLE/TEST MEMBER DATA COMMENTED OUT TO PREVENT CONFLICTS ⚠️⚠️⚠️
-- These INSERT statements are trying to insert members with IDs that already exist
-- This causes: ERROR: duplicate key value violates unique constraint "members_pkey"
-- Your real member data is already in the database, so these test inserts are not needed
-- DO NOT UNCOMMENT - Your production members are already in the database!
-- ⚠️⚠️⚠️ SAMPLE/TEST MEMBER DATA COMMENTED OUT TO PREVENT CONFLICTS ⚠️⚠️⚠️

-- Insert new members
/*
INSERT INTO members (
    id, first_name, last_name, email, phone, gender,
    membership_plan, membership_status, membership_id,
    location_id, created_by, status, created_at, updated_at
)
VALUES
    (
        '8262cadd-eb86-45ec-97c9-1a76bf4de020',
        'Mokshada',
        'Yashraj Kharade',
        'mokshadawagh29@gmail.com',
        '8007806431',
        'female',
        NULL,
        'inactive',
        'TG00001857',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'inactive',
        NOW(),
        NOW()
    ),
    (
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670',
        'Suhani',
        'Omprakash Malu',
        'suhani@gmail.com',
        '7030911108',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001856',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '2f30ea6e-7a44-48a0-8e76-cec3d41d73e0',
        'Rajlakshmi',
        'Suresh Birnale',
        'rajibirnale@gmail.com',
        '9422041022',
        'female',
        NULL,
        'inactive',
        'TG00001855',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'inactive',
        NOW(),
        NOW()
    ),
    (
        '39b644ce-68b8-4d93-b344-63e57459ace2',
        'saima',
        'Ali',
        'saimaali@gmail.com',
        '7020840623',
    'male',
    'Premium 12 Month',
        'about_to_expire',
        'TG00001854',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
    'active',
        NOW(),
        NOW()
    ),
    (
        'd399d39c-5b70-414c-bec1-3b4d8f3d4908',
        'Ayush',
        'Vijay Patil',
        'ayushpatil@gmail.com',
        '9764463060',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001853',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '63c10d11-52fc-46b8-9966-1d8b65368a33',
        'Gopal',
        'Jalaram Choudhari',
        'Gopal@gmail.com',
        '8306708831',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001852',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '94ad31eb-8a22-4239-9779-5ad1ff1f143e',
        'Pushkar',
        'Yuvraj Gaikwad',
        'pushkargaikwad@gamil.com',
        '9923981399',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001851',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '1279a3a2-8a22-4407-8ee4-3c99dd94af09',
        'Maansi',
        'Ashok Ranawat',
        'maansiranawat@gmail.com',
        '8208108203',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001850',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '23115edb-ac14-4a80-8637-f9cf8d30269d',
        'Vedant',
        'Satish Jadhav',
        'vedujadhav131@gmail.com',
        '8261916926',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001849',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'a9fca78c-8235-46d9-be65-21b5a675fb80',
        'Shlok',
        'Rahul Arwade',
        'shlokarwade77@gmail.com',
        '7972711010',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001848',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '7e0bec96-2e36-4306-809f-e1e1093f41da',
        'Pravin',
        'Chipparge',
        'pravinchipparge@yahoo.com',
        '9595955585',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001847',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '2f6f5be0-103e-47d3-a52a-dd46da7a9e5a',
        'Ashishkumar',
        'Rajendra Gaikwad',
        'ashishgaikwad@gmail.com',
        '8668984255',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001846',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '497cd686-778b-4281-ad42-9fdbac5067cf',
        'Rutu',
        'Hrishikesh Kumbhar',
        'murgodrutu1301@gmail.com',
        '7349755806',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001845',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'fba31817-acf0-493e-bc9e-9b5aee517f2f',
        'Johnraza',
        'A Bhojani',
        'johnrazabhojani12@gmail.com',
        '7219866030',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001844',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '2e69e175-4705-413f-9441-9e72251222fb',
        'Amod',
        'A Masale',
        'amodmasale@gmail.com',
        '9373640751',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001843',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '4ddfcbe3-b798-40a4-b95a-dc710220dc99',
        'Nitin',
        'Prakash Patil',
        'nitin@gmail.com',
        '9011543002',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001842',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '48b9e5e8-afa1-4c0b-ba5b-4ab0f7a6b2ad',
        'Anil',
        'Manohar Kshirsagar',
        'anilkshirsagar11@gmail.com',
        '9372353830',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001841',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'd513614b-c822-4430-aade-75e10936291c',
        'Ganesh',
        'Chandrakant Chavan',
        'bganeshchavan@gmail.com',
        '9700581213',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001840',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '24c8b0a9-2fda-4158-b1a5-91b63dfe6c47',
        'Atharva',
        'Deepak Jankar',
        'atharvajankar6@gmail.com',
        '8830868329',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001839',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'e2c6cd16-7a84-4404-8ee3-6de23484e0b1',
        'Deepak',
        'Bhausaheb Jankar',
        'deepakjankar@gmail.com',
        '9373466653',
        'male',
    NULL,
        'active',
        'TG00001838',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '94a635b2-4f3b-4016-a892-849e951bcbfc',
        'Ovee',
        'Yogesh Shete',
        'pushpalata21@gmail.com',
        '9975245546',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001837',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '4a99680c-3d4c-4a60-a8fb-e7f8b005a2d3',
        'Pushpalata',
        'Yogesh Shete',
        'pushpalatashete@gmail.com',
        '9021802377',
        'female',
        'Basic 12 Month',
        'active',
        'TG00001836',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '1d1e6763-2176-4975-808b-1188db10888b',
        'Vivek',
        'Raghunath Vhankate',
        'vivekvhankate1122@gmail.com',
        '7020307108',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001835',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '4f81484c-26dd-42d7-bd54-b4dca2660588',
        'Rishika',
        'Pankaj Rajput',
        'rishikarajput995@gmail.com',
        '9028802444',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001834',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'f15195cc-aa3e-4184-9b24-8b0126284fee',
        'Rajeshwari',
        'Rajendra Sawant',
        'rajeshwari@gmail.com',
        '9561859595',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001833',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'aeb48b91-5708-48e9-9fd1-eaf8f3a2a82f',
        'Mujaffar',
        'Mubarak Patwegar',
        'mujaffar1110@rediffmail.com',
        '8830934604',
        'male',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001832',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '529c2a7a-a2f0-4a36-90c1-da358094ce09',
        'Kapil',
        'Narayan Narale',
        'kapil@gmail.com',
        '7448137514',
        'male',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001831',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'a3484187-9ef1-40a9-9599-40008065eeda',
        'Pankaj',
        'Sadashiv Rasal',
        'pankajsrasal77@gmail.com',
        '9503007777',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001830',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'c8e25cd6-ac28-4fb9-9772-376f5ef0d458',
        'Abhishek',
        'Nitin Hulle',
        'abhisheknhulle86@gmail.com',
        '9309960491',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001829',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'aec3cea4-1f58-4dfc-bfbc-61f5090bba4d',
        'Sarika',
        'Amit Shah',
        'sarika@gmail.com',
        '7720895447',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001828',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '4eaa0558-c1e1-4283-988e-8e816b7af25e',
        'Yogita',
        'A Bansal',
        'yogita@gmail.com',
        '9881886363',
        'female',
        NULL,
        'active',
        'TG00001827',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'b407a6d5-d8c7-4fa7-8496-4ef10291e14c',
        'Vidya',
        'Sanjay Harale',
        'msharale9802@gmail.com',
        '7758094930',
        'female',
        'Basic 12 Month',
        'active',
        'TG00001826',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '6dc3a1ae-4498-4198-8774-dc062fe3ea85',
        'Amit',
        'B Kadam',
        'amit.kadam424@gmail.com',
        '9142601010',
        'male',
        NULL,
        'active',
        'TG00001825',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'cda8f1a5-01ad-4a4f-9686-f4017200c96d',
        'Surabhi',
        'Amit Kadam',
        'surabhikadam@gmail.com',
        '8320196525',
        'male',
        NULL,
        'active',
        'TG00001824',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '99b254e2-2e5e-4855-a32b-64329a0f3adb',
        'Soniya',
        'Dilip Mohnani',
        'soniya@gmail.com',
        '9975485115',
        'female',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001823',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'a9ea3fec-87b6-42be-81f8-40fba0a42e31',
        'Irfan',
        'A Naik',
        'irfannaik7000@gmai.com',
        '9923492333',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001822',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '7c170da8-cf91-44c1-9dda-4d6e6f0a0c4f',
        'Bilal',
        'Kamur Shaikh',
        'bilalshaikhf34r@gmail.com',
        '8530671536',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001821',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '0ec9027f-b8de-425f-8be8-d807b83846e3',
        'Parul',
        'Pardhal',
        'parulpardhal94@gmail.com',
        '7448156147',
        'female',
        'Basic 12 Month',
        'active',
        'TG00001820',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '0cfa3d57-daa7-4694-852d-4e1557cc9e2f',
        'Manojeet',
        'Sarkar',
        'mannusakar007@gmail.com',
        '8657798399',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001819',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '14b191a7-736c-47b8-b36b-0e116f9e2c51',
        'Aman',
        'Sanjayrao Deshmukh',
        'aman@gmail.com',
        '9405729957',
        'male',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001818',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'c9257e92-7a6b-4fff-838d-788c0df111fe',
        'Kunal',
        'Raj',
        'kunal@gmail.com',
        '7004281977',
        'male',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001817',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'cb0b58a2-6c2f-41d0-a28d-5cb2fb0e49ec',
        'Omkar',
        'Dhananjay Patil',
        'omkarpatil11100@gmail.com',
        '9405555682',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001816',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '57663c86-67f4-4150-ac8d-b3344bbafca2',
        'Omkar',
        'Dhananjay Patil',
        'omkarpatil11100@gmail.com',
        '9405555682',
        'male',
        NULL,
        'inactive',
        'TG00001815',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'inactive',
        NOW(),
        NOW()
    ),
    (
        'af43d874-39e8-451d-822d-3838e1f12f34',
        'Hrushad',
        'V Kalghatgi',
        'hrushad68@gmail.com',
        '8329041195',
        'female',
        'Basic 12 Month',
        'active',
        'TG00001814',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'b101fd3e-78b1-4d5d-bf8f-42dd224371c2',
        'Nakshatra',
        'Sudhakar Pazare',
        'nakshatrapazare@gmail.com',
        '7020773195',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001813',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        '1e7ff481-e0e4-4158-b6df-cc5f376555e1',
        'Sanket',
        'Sadashiv Hadimani',
        'sanket@gmail.com',
        '8888285188',
        'male',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001812',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'b646fb24-0107-403a-aa93-2cb2d01feb28',
        'Rohit',
        'Pravin Suryawanshi',
        'rohitsuryawanshi092@gmail.com',
        '9764580169',
        'male',
        'Premium 12 Month',
        'active',
        'TG00001811',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'c2cf0d41-ed51-431a-ad2f-b42270011252',
        'Priyanka',
        'Sanjay Kulkarni(Bhide)',
        'bhidepriyanka97@gmail.com',
        '8208873591',
        'female',
        'Premium 12 Month',
        'active',
        'TG00001810',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
    ),
    (
        'bb8eb25c-6a00-4324-80cf-0d4959340abf',
        'Kadambari',
        'Paresh Shinde',
        'pareshmshinde@gmail.com',
        '9143711131',
        'female',
        'Basic 12 Month',
        'about_to_expire',
        'TG00001809',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
    'active',
    NOW(),
    NOW()
    ),
    (
        'f8c9d0e1-f2a3-4567-bcde-f123456789ab',
        'Numan',
        'Shaikh',
        'numanvalo@gmail.com',
        '7666978320',
        'male',
        'Basic 12 Month',
        'active',
        'TG00001999',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'active',
        NOW(),
        NOW()
)
;
*/

-- Sample PT Session
INSERT INTO pt_sessions (
    id, member_id, trainer_id, location_id, session_date, session_time, duration_minutes, status,
    notes, created_at
)
VALUES (
    'd1b2c3d4-e5f6-7890-abcd-ef1234567894',
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    '2025-12-10',
    '18:00:00',
    60,
    'scheduled',
    'Initial consultation and workout plan',
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample BC/Nutrition Appointment
INSERT INTO nutrition_appointments (
    id, member_id, nutritionist_id, appointment_date, appointment_time,
    status, notes, created_at
)
VALUES (
    'e1b2c3d4-e5f6-7890-abcd-ef1234567895',
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
    '2025-12-12',
    '14:00:00',
    'scheduled',
    'First BC appointment',
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Massage Appointment Slot
INSERT INTO appointment_slots (
    id, therapist_id, date, time_slot, is_available, booked_by, created_at
)
VALUES (
    'f1b2c3d4-e5f6-7890-abcd-ef1234567896',
    NULL, -- Will be assigned to a therapist
    '2025-12-15',
    '16:00:00',
    false,
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    NOW()
)
ON CONFLICT (id) DO NOTHING;
-- Sample Membership Rate
INSERT INTO membership_rates (
    id, name, plan_type, duration_months, price, features, is_active, location_id, updated_at
)
VALUES (
    '1a1b2c3d-e5f6-7890-abcd-ef1234567897',
    'Premium',
    'premium',
    12,
    25000.00,
    '["gym_access", "pt_sessions", "massage"]'::jsonb,
    true,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '2a1b2c3d-e5f6-7890-abcd-ef1234567898',
    'Basic',
    'basic',
    12,
    15000.00,
    '["gym_access", "group_classes"]'::jsonb,
    true,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '3a1b2c3d-e5f6-7890-abcd-ef1234567899',
    'Premium',
    'premium',
    12,
    25000.00,
    '["gym_access", "pt_sessions", "massage"]'::jsonb,
    true,
    'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur location
    NOW()
),
(
    '4a1b2c3d-e5f6-7890-abcd-ef12345678aa',
    'Basic',
    'basic',
    12,
    15000.00,
    '["gym_access", "group_classes"]'::jsonb,
    true,
    'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur location
    NOW()
),
(
    '5a1b2c3d-e5f6-7890-abcd-ef12345678ab',
    'Pink Hour',
    'pink_hour',
    12,
    18000.00,
    '["gym_access", "group_classes"]'::jsonb,
    true,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Service Call
INSERT INTO service_calls (
    id, member_id, call_type, called_by, called_at, notes, feedback, status, location_id, created_at
)
VALUES (
    '4a1b2c3d-e5f6-7890-abcd-ef123456789a',
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    '7day',
    'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Front desk user (Sangli - frontdesk.sangli@thexlgym.com)
    NOW(),
    'First service call after 7 days',
    'Member satisfied with services, no issues reported',
    'completed',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Renewal Target
INSERT INTO renewal_targets (
    id, trainer_id, target_month, target_year, target_count, achieved_count, target_amount, achieved_amount, created_by, location_id, created_at
)
VALUES (
    '5a1b2c3d-e5f6-7890-abcd-ef123456789b',
    'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
    12,
    2025,
    50,
    25,
    500000.00,
    250000.00,
    'd4e5f6a7-b8c9-0123-defa-234567890123', -- Admin
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Studio Instructor
INSERT INTO studio_instructors (
    id, name, specialization, status, location_id, created_at
)
VALUES (
    '5a1b2c3d-e5f6-7890-abcd-ef12345678af',
    'Studio Instructor',
    ARRAY['crossfit', 'spinning'],
    'active',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Studio Class
INSERT INTO studio_classes (
    id, class_name, class_type, instructor_id, session_date, start_time, end_time, max_capacity,
    status, difficulty_level, description, equipment_needed, location_id, created_at
)
VALUES (
    '6a1b2c3d-e5f6-7890-abcd-ef123456789c',
    'Morning CrossFit',
    'crossfit',
    '5a1b2c3d-e5f6-7890-abcd-ef12345678af', -- Studio Instructor
    '2025-12-10',
    '07:00:00',
    '08:00:00',
    20,
    'scheduled',
    'intermediate',
    'High-intensity CrossFit workout focusing on strength and conditioning.',
    ARRAY['Barbell', 'Kettlebell', 'Jump Rope', 'Pull-up Bar'],
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '7a1b2c3d-e5f6-7890-abcd-ef123456789d',
    'Evening Spinning',
    'spinning',
    '5a1b2c3d-e5f6-7890-abcd-ef12345678af', -- Studio Instructor
    '2025-12-10',
    '18:00:00',
    '19:00:00',
    15,
    'scheduled',
    'beginner',
    'Low-impact cardio spinning class suitable for all fitness levels.',
    ARRAY['Spin Bike', 'Water Bottle', 'Towel'],
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Note: studio_class_sessions table doesn't exist - studio_classes table contains session data directly

-- Sample Studio Class Booking
INSERT INTO studio_class_bookings (
    id, member_id, class_session_id, status, notes, booked_at, location_id
)
VALUES (
    '9a1b2c3d-e5f6-7890-abcd-ef123456789f',
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    '6a1b2c3d-e5f6-7890-abcd-ef123456789c', -- Morning CrossFit class (using class id directly)
    'confirmed',
    'Regular booking',
    NOW(),
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890' -- Sangli location
)
ON CONFLICT (id) DO NOTHING;

-- Sample Staff Attendance
INSERT INTO staff_attendance (
    id, staff_id, check_in, check_out, location_id, created_at
)
VALUES (
    '0a1b2c3d-e5f6-7890-abcd-ef12345678a0',
    'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
    NOW() - INTERVAL '8 hours',
    NOW() - INTERVAL '1 hour',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW() - INTERVAL '8 hours'
)
ON CONFLICT (id) DO NOTHING;

-- Note: Leave applications table not found in schema - skipping seed data

-- Sample Expense
INSERT INTO expenses (
    id, category, amount, description, date, location_id,
    approved_by, status, created_at
)
VALUES (
    '2a1b2c3d-e5f6-7890-abcd-ef12345678a2',
    'equipment',
    5000.00,
    'New dumbbells purchase',
    '2025-12-01',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Front desk user (Sangli - frontdesk.sangli@thexlgym.com)
    'approved',
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Gym Stock Item
INSERT INTO gym_stock (
    id, name, category, quantity, condition, location_id, added_at
)
VALUES (
    '3a1b2c3d-e5f6-7890-abcd-ef12345678a3',
    'Protein Powder',
    'supplements',
    50,
    'good',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '4a1b2c3d-e5f6-7890-abcd-ef12345678a4',
    'Gym Towels',
    'accessories',
    100,
    'good',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Supplement (must exist before supplement_sales)
INSERT INTO supplements (
    id, name, brand, category, quantity, price, location_id, last_updated
)
VALUES (
    '5a1b2c3d-e5f6-7890-abcd-ef12345678a4',
    'Whey Protein 1kg',
    'MuscleTech',
    'protein',
    10,
    2500.00,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Supplement Sale
INSERT INTO supplement_sales (
    id, supplement_id, member_id, quantity, amount, sold_by, created_at
)
VALUES (
    '5a1b2c3d-e5f6-7890-abcd-ef12345678a5',
    '5a1b2c3d-e5f6-7890-abcd-ef12345678a4', -- Supplement reference
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    2,
    5000.00,
    'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Cafe Menu Item
INSERT INTO cafe_menu (
    id, name, category, price, description, is_available, location_id, created_at
)
VALUES (
    '6a1b2c3d-e5f6-7890-abcd-ef12345678a6',
    'Protein Smoothie',
    'beverages',
    150.00,
    'High protein smoothie with fruits',
    true,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '7a1b2c3d-e5f6-7890-abcd-ef12345678a7',
    'Grilled Chicken Salad',
    'meals',
    300.00,
    'Healthy grilled chicken with fresh vegetables',
    true,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Cafe Order
INSERT INTO cafe_orders (
    id, member_id, items, total_amount, payment_method, status, location_id, created_at
)
VALUES (
    '8a1b2c3d-e5f6-7890-abcd-ef12345678a8',
    '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
    '[{"item": "Protein Smoothie", "quantity": 1, "price": 150}, {"item": "Grilled Chicken Salad", "quantity": 1, "price": 300}]'::jsonb,
    450.00,
    'cash',
    'completed',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Cafe Stock
INSERT INTO cafe_stock (
    id, item_name, category, quantity, unit, location_id, last_updated
)
VALUES (
    '9a1b2c3d-e5f6-7890-abcd-ef12345678a9',
    'Chicken Breast',
    'protein',
    20,
    'kg',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '0a1b2c3d-e5f6-7890-abcd-ef12345678aa',
    'Fresh Vegetables',
    'vegetables',
    50,
    'kg',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Note: massage_stock table doesn't exist - only massage_stock_checklist and massage_stock_requisition exist

-- Sample Studio Equipment Maintenance
INSERT INTO studio_equipment_maintenance (
    id, equipment_name, equipment_type, issue_description, priority, status,
    reported_by, location_id, reported_at
)
VALUES (
    '3a1b2c3d-e5f6-7890-abcd-ef12345678ad',
    'CrossFit Rack',
    'rack',
    'Regular maintenance check - all good',
    'low',
    'completed',
    'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin (Studio Manager functionality moved to admin)
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
),
(
    '4a1b2c3d-e5f6-7890-abcd-ef12345678ae',
    'Spinning Bike #1',
    'bike',
    'Regular maintenance check - all good',
    'low',
    'completed',
    'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin (Studio Manager functionality moved to admin)
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- COMPREHENSIVE SAMPLE DATA FOR TESTING
-- =====================================================

-- Staff Attendance
INSERT INTO staff_attendance (id, staff_id, location_id, date, check_in, check_out, status)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567b01',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-05',
        '2025-12-05 08:00:00+00',
        '2025-12-05 20:00:00+00',
        'present'
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef123456789e',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-05',
        '2025-12-05 09:00:00+00',
        '2025-12-05 18:00:00+00',
        'present'
    )
ON CONFLICT (id) DO NOTHING;

-- Bookings
INSERT INTO bookings (id, member_id, service_type, trainer_id, location_id, date, time_slot, status)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef123456789f',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'personal_training',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-10',
        '18:00',
        'confirmed'
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a0',
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (second member) -- Priya Sharma
        'massage',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        '2025-12-12',
        '14:00',
        'pending'
    )
ON CONFLICT (id) DO NOTHING;

-- Membership Rates
INSERT INTO membership_rates (id, name, plan_type, duration_months, price, features, is_active, location_id, updated_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567d01',
        'Premium 12 Months',
        'premium',
        12,
        25000.00,
        '["gym_access", "pt_sessions", "massage", "nutrition"]'::jsonb,
        true,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a2',
        'Standard 6 Months',
        'standard',
        6,
        15000.00,
        '["gym_access", "group_classes"]'::jsonb,
        true,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a3',
        'Premium 12 Months',
        'premium',
        12,
        25000.00,
        '["gym_access", "pt_sessions", "massage", "nutrition"]'::jsonb,
        true,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- PT Trials
INSERT INTO pt_trials (id, member_id, trainer_id, location_id, trial_date, status, feedback)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a4',
        '2f30ea6e-7a44-48a0-8e76-cec3d41d73e0', -- Rajlakshmi Suresh Birnale (third member) -- Amit Patel
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-08',
        'completed',
        'Great session, interested in signing up'
    )
ON CONFLICT (id) DO NOTHING;

-- PT Targets
INSERT INTO pt_targets (id, trainer_id, month, target_sessions, achieved_sessions, target_revenue, achieved_revenue)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567f01',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        '2025-12',
        50,
        12,
        50000.00,
        12000.00
    )
ON CONFLICT (id) DO NOTHING;

-- Trainer Leave
INSERT INTO trainer_leave (id, trainer_id, start_date, end_date, leave_type, reason, status)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a6',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        '2025-12-20',
        '2025-12-22',
        'personal',
        'Family event',
        'pending'
    )
ON CONFLICT (id) DO NOTHING;

-- Additional Cafe Menu Items
INSERT INTO cafe_menu (id, name, category, price, description, is_available, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a7',
        'Green Salad',
        'salads',
        200.00,
        'Fresh mixed greens with vegetables',
        true,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'c1b2c3d4-e5f6-7890-abcd-ef12345678f1',
        'Whey Protein Shake',
        'beverages',
        180.00,
        'High protein shake with fruits',
        true,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a9',
        'Grilled Fish',
        'meals',
        350.00,
        'Fresh grilled fish with vegetables',
        true,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Merchandise
INSERT INTO merchandise (id, name, category, price, quantity, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678aa',
        'Gym T-Shirt',
        'apparel',
        599.00,
        50,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ab',
        'Water Bottle',
        'accessories',
        299.00,
        100,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ac',
        'Gym Bag',
        'accessories',
        899.00,
        30,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Merchandise Sales
INSERT INTO merchandise_sales (id, merchandise_id, member_id, quantity, amount, payment_method, sold_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ad',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678aa', -- Gym T-Shirt
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        2,
        1198.00,
        'cash',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Nutrition Plans
INSERT INTO nutrition_plans (id, member_id, nutritionist_id, plan_details, status, created_at)
VALUES 
    (
        'c1b2c3d4-e5f6-7890-abcd-ef12345678f2',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        '{"plan_type": "weight_loss", "start_date": "2025-12-01", "end_date": "2026-03-01", "daily_calories": 1800, "macros": {"protein": 140, "carbs": 180, "fats": 60}}'::jsonb,
        'active',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Nutrition Followups
INSERT INTO nutrition_followups (id, member_id, nutritionist_id, follow_up_date, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678af',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        '2025-12-15',
        'Member is following the plan well, weight loss of 2kg in first week',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Nutrition Member Assignments
INSERT INTO nutrition_member_assignments (id, member_id, nutritionist_id, assigned_at)
VALUES 
    (
        'c1b2c3d4-e5f6-7890-abcd-ef12345678f3',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Massage Therapists
-- Note: location_id should be set based on actual location IDs in your database
INSERT INTO massage_therapists (id, name, specialization, phone, location_id, is_active, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b3',
        'Sunita Desai',
        'Deep Tissue, Swedish',
        '+91-9876543240',
        (SELECT id FROM locations LIMIT 1), -- Use first available location
        true,
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b4',
        'Ravi Kulkarni',
        'Sports Massage, Thai',
        '+91-9876543250',
        (SELECT id FROM locations LIMIT 1), -- Use first available location
        true,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Appointment Slots
INSERT INTO appointment_slots (id, therapist_id, date, time_slot, is_available, booked_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b5',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b3',
        '2025-12-12',
        '14:00',
        false,
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b6',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b3',
        '2025-12-12',
        '15:00',
        true,
        NULL,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Massage Feedback
INSERT INTO massage_feedback (id, member_id, therapist_id, rating, feedback, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b7',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b3',
        5,
        'Excellent service, very relaxing',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Referrals
INSERT INTO referrals (id, referrer_id, referred_name, referred_phone, referred_email, status, reward_given, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b8',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'Suresh Mehta',
        '+91-9876543260',
        'suresh.mehta@example.com',
        'converted',
        false,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Gym Stock
INSERT INTO gym_stock (id, name, category, quantity, condition, location_id, added_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b9',
        'Dumbbells 10kg',
        'equipment',
        20,
        'good',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ba',
        'Yoga Mats',
        'equipment',
        50,
        'good',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Maintenance Requests
INSERT INTO maintenance_requests (id, equipment_id, description, priority, status, reported_by, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bb',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b9', -- Dumbbells reference
        'Belt needs adjustment',
        'medium',
        'pending',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Studio Instructors
INSERT INTO studio_instructors (id, name, specialization, phone, email, status, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bc',
        'Vikram Singh',
        ARRAY['crossfit', 'hiit'],
        '+91-9876543270',
        'vikram.singh@thexlgym.com',
        'active',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bd',
        'Anjali Deshmukh',
        ARRAY['spinning', 'functional'],
        '+91-9876543280',
        'anjali.deshmukh@thexlgym.com',
        'active',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Studio Classes
INSERT INTO studio_classes (id, class_name, class_type, instructor_id, session_date, start_time, end_time, max_capacity, current_enrollment, status, difficulty_level, description, equipment_needed, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678be',
        'Morning CrossFit',
        'crossfit',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bc',
        '2025-12-10',
        '07:00:00',
        '08:00:00',
        20,
        5,
        'scheduled',
        'intermediate',
        'High-intensity CrossFit workout focusing on strength and conditioning. Perfect for intermediate level participants.',
        ARRAY['Barbell', 'Kettlebell', 'Jump Rope', 'Pull-up Bar'],
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bf',
        'Evening Spinning',
        'spinning',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bd',
        '2025-12-10',
        '18:00:00',
        '19:00:00',
        15,
        8,
        'scheduled',
        'beginner',
        'Low-impact cardio spinning class suitable for all fitness levels. Great for beginners!',
        ARRAY['Spin Bike', 'Water Bottle', 'Towel'],
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b0',
        'Morning Yoga',
        'yoga',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bc',
        '2025-12-11',
        '06:30:00',
        '07:30:00',
        25,
        12,
        'scheduled',
        'beginner',
        'Gentle morning yoga session to start your day with peace and flexibility.',
        ARRAY['Yoga Mat', 'Yoga Block', 'Yoga Strap'],
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b1',
        'HIIT Power',
        'hiit',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bd',
        '2025-12-11',
        '19:00:00',
        '20:00:00',
        20,
        15,
        'scheduled',
        'advanced',
        'High-intensity interval training for advanced participants. Maximum effort required!',
        ARRAY['Dumbbells', 'Resistance Bands', 'Battle Rope', 'Medicine Ball'],
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Studio Class Bookings
INSERT INTO studio_class_bookings (id, class_session_id, member_id, status, location_id, booked_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c0',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678be',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'confirmed',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c1',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bf',
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (second member) -- Priya Sharma
        'confirmed',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;
-- Expenses
INSERT INTO expenses (id, category, description, amount, location_id, date, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c4',
        'equipment',
        'New dumbbells purchase',
        50000.00,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-11-15',
        'approved',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Cash Handovers
INSERT INTO cash_handovers (id, from_user_id, to_user_id, amount, location_id, notes, timestamp)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c5',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk Morning
        'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Front Desk Evening
        5000.00,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'End of day cash handover',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Cafe Stock Checkouts
INSERT INTO cafe_stock_checkouts (id, stock_id, quantity, checked_out_by, reason, timestamp)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c6',
        '9a1b2c3d-e5f6-7890-abcd-ef12345678a9', -- Chicken Breast stock
        5,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'Used for daily menu',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Cafe Staff Attendance
INSERT INTO cafe_staff_attendance (id, staff_id, date, shift, check_in, check_out, status)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c7',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        '2025-12-05',
        'morning',
        '2025-12-05 08:00:00+00',
        '2025-12-05 16:00:00+00',
        'present'
    )
ON CONFLICT (id) DO NOTHING;


-- Nutritionist Profiles
INSERT INTO nutritionist_profiles (id, uid, name, specialization, shift_timings, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b1',
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist user
        'Dr. Priya Desai',
        'Weight Management, Sports Nutrition',
        '{"morning": "09:00-13:00", "evening": "17:00-21:00"}'::jsonb,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- BC Counselling
INSERT INTO bc_counselling (id, member_id, nutritionist_id, location_id, notes, follow_up_date, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678cb',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'Initial body composition analysis and goal setting',
        '2025-12-15',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Base Meals
INSERT INTO base_meals (id, name, meal_type, calories, protein, carbs, fat, created_at)
VALUES 
    (
        'c1b2c3d4-e5f6-7890-abcd-ef12345678f4',
        'High Protein Breakfast',
        'breakfast',
        450,
        35,
        40,
        15,
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678cd',
        'Lean Lunch',
        'lunch',
        550,
        40,
        50,
        20,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Nutrition Result Sheets
INSERT INTO nutrition_result_sheets (id, member_id, sheet_url, notes, uploaded_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b2',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'https://storage.example.com/sheets/result_sheet_001.pdf',
        'Initial body composition analysis completed',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Supplements (additional)
INSERT INTO supplements (id, name, brand, category, quantity, price, location_id, last_updated)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ce',
        'Whey Protein 2kg',
        'MuscleTech',
        'protein',
        25,
        3500.00,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678cf',
        'Creatine Monohydrate',
        'Optimum Nutrition',
        'performance',
        30,
        1200.00,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Supplement Sales (additional)
INSERT INTO supplement_sales (id, supplement_id, member_id, quantity, amount, sold_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d0',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ce',
        '2f30ea6e-7a44-48a0-8e76-cec3d41d73e0', -- Rajlakshmi Suresh Birnale (third member) -- Amit Patel
        1,
        3500.00,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Massage Notifications
INSERT INTO massage_notifications (id, member_id, message, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d1',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'Your massage appointment is confirmed for Dec 12, 2025 at 14:00',
        'sent',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Massage Stock Checklist
INSERT INTO massage_stock_checklist (id, item_name, quantity, status, checked_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d2',
        'Massage Oil - Lavender',
        10,
        'in_stock',
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d3',
        'Towels',
        50,
        'in_stock',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Massage Stock Requisition
INSERT INTO massage_stock_requisition (id, item_name, quantity, reason, requested_by, status, requested_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d4',
        'Massage Oil - Eucalyptus',
        5,
        'Running low on stock',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'pending',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Offer Letters
INSERT INTO offer_letters (id, employee_name, position, department, salary, start_date, location_id, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d5',
        'Rahul Verma',
        'Personal Trainer',
        'Training',
        30000.00,
        '2026-01-01',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'accepted',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Appointment Letters
INSERT INTO appointment_letters (id, employee_id, position, department, location_id, document_url, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d6',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'Senior Personal Trainer',
        'Training',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'https://storage.example.com/documents/appointment_001.pdf',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Salary Records
INSERT INTO salary_records (id, employee_id, month, year, basic_salary, allowances, deductions, net_salary, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d7',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        11,
        2025,
        25000.00,
        5000.00,
        2000.00,
        28000.00,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Promotions
INSERT INTO promotions (id, employee_id, from_position, to_position, from_salary, to_salary, effective_date, approved_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d8',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'Personal Trainer',
        'Senior Personal Trainer',
        25000.00,
        35000.00,
        '2025-06-01',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Admin
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Warning Letters
INSERT INTO warning_letters (id, employee_id, reason, severity, issued_by, document_url, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d9',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'Late arrival on multiple occasions',
        'low',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Admin
        'https://storage.example.com/documents/warning_001.pdf',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Termination Letters
INSERT INTO termination_letters (id, employee_id, reason, last_working_date, settlement_amount, issued_by, document_url, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678da',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'Resignation',
        '2025-10-01',
        50000.00,
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Admin
        'https://storage.example.com/documents/termination_001.pdf',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Gym Checklists
INSERT INTO gym_checklists (id, checklist_type, items, completed_by, location_id, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678db',
        'opening',
        '["Check all equipment", "Verify air conditioning", "Check water supply", "Verify security systems"]'::jsonb,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'completed',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Notifications
INSERT INTO notifications (id, user_id, member_id, title, body, type, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678dc',
        NULL,
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member) member
        'Membership Renewal Reminder',
        'Your membership expires on Dec 31, 2025. Please renew to continue enjoying our services.',
        'membership',
        'pending',
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678dd',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        NULL,
        'New PT Session Scheduled',
        'You have a new PT session scheduled with Rajesh Kumar on Dec 10, 2025 at 18:00',
        'pt_session',
        'pending',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Transportation
INSERT INTO transportation (id, vehicle_number, driver_name, driver_phone, route, capacity, location_id, is_active, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678de',
        'MH-12-AB-1234',
        'Rajesh Pawar',
        '+91-9876543290',
        'Sangli City Route',
        25,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        true,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Transportation Bookings
INSERT INTO transportation_bookings (id, member_id, transportation_id, pickup_address, pickup_time, date, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678df',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'a1b2c3d4-e5f6-7890-abcd-ef12345678de',
        'Main Street, Sangli',
        '07:00',
        '2025-12-10',
        'confirmed',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Vendors
INSERT INTO vendors (id, name, contact_person, phone, email, address, category, is_active, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e0',
        'Fitness Equipment Suppliers',
        'Amit Shah',
        '+91-9876543300',
        'amit@fitnessequip.com',
        'Mumbai, Maharashtra',
        'equipment',
        true,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Vendor Orders
INSERT INTO vendor_orders (id, vendor_id, items, total_amount, status, ordered_by, location_id, delivered_at, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e1',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e0',
        '[{"item": "Dumbbells 10kg", "quantity": 20, "price": 50000}]'::jsonb,
        50000.00,
        'delivered',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-11-20',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Freezes
INSERT INTO freezes (id, member_id, start_date, end_date, reason, status, approved_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e2',
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (second member) -- Priya Sharma
        '2025-12-20',
        '2026-01-05',
        'Holiday travel',
        'active',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Admin
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Appointments
INSERT INTO appointments (id, member_id, staff_id, appointment_type, date, time, status, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678d6',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist (from users table)
        'nutrition_consultation',
        '2025-12-12',
        '14:00:00',
        'scheduled',
        'Nutrition consultation appointment',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Daily Followups
INSERT INTO daily_followups (id, member_id, staff_id, followup_type, notes, status, location_id, date, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e3',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'visit',
        'Member visited gym today, had good workout session',
        'completed',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-05',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Followups
INSERT INTO followups (id, member_id, staff_id, followup_type, notes, status, next_followup_date, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567803',
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (second member) -- Priya Sharma
        'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Kolhapur Front Desk
        'membership_renewal',
        'Called member regarding membership renewal, interested in renewing',
        'completed',
        '2025-12-20',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;


-- Trainer Profiles
INSERT INTO trainer_profiles (id, uid, name, specialization, certifications, experience_years, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e6',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer user
        'Vikram Singh',
        'Strength Training, Bodybuilding',
        '["ACE Certified", "NASM Certified"]'::jsonb,
        5,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Staff
INSERT INTO staff (id, user_id, name, role, department, phone, email, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e7',
        NULL, -- user_id can be NULL if staff is not linked to a user account
        'Sunil Kulkarni',
        'Maintenance Staff',
        'Maintenance',
        '+91-9876543310',
        'sunil.kulkarni@thexlgym.com',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Counsellor Profiles
INSERT INTO counsellor_profiles (id, uid, name, specialization, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567807',
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        'Dr. Priya Desai',
        'Weight Management, Lifestyle Counselling',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Enquiry Calls (sample data removed - no sample enquiries exist)

-- New Member Checklist
INSERT INTO new_member_checklist (id, member_id, item_name, is_completed, completed_by, completed_at, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ea',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'ID verification',
        true,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        NOW(),
        'All documents verified',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Bonus Calls
INSERT INTO bonus_calls (id, staff_id, member_id, call_type, outcome, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678eb',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'birthday',
        'completed',
        'Called to wish member on birthday',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- WhatsApp Greetings
INSERT INTO whatsapp_greetings (id, member_id, greeting_type, message, sent_by, status, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ec',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'birthday',
        'Happy Birthday! Wishing you a healthy and fit year ahead!',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'sent',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Call Assignments
-- Call Assignments (sample data with enquiry_id removed - no sample enquiries exist)

-- Audit Logs
INSERT INTO audit_logs (id, user_id, action, entity_type, entity_id, old_values, new_values, ip_address, user_agent, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ee',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        'Created new member: Rajesh Kumar',
        'member',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        '{}'::jsonb,
        '{"first_name": "Rajesh", "last_name": "Kumar"}'::jsonb,
        '192.168.1.100',
        'Mozilla/5.0',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Maintenance Vendors
INSERT INTO maintenance_vendors (id, name, contact_person, phone, email, service_type, address, is_active, created_at)
VALUES 
    (
        'c1b2c3d4-e5f6-7890-abcd-ef12345678f5',
        'Equipment Repair Services',
        'Suresh Patil',
        '+91-9876543320',
        'suresh@equiprepair.com',
        'Gym Equipment Maintenance',
        '123 Service Road, Sangli',
        true,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Maintenance Reports
INSERT INTO maintenance_reports (id, equipment_id, vendor_id, description, status, priority, reported_by, location_id, cost, completed_at, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f0',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b9', -- Dumbbells
        'c1b2c3d4-e5f6-7890-abcd-ef12345678f5',
        'Treadmill belt adjusted and calibrated',
        'completed',
        'medium',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        2000.00,
        '2025-12-06',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Maintenance Checklist
INSERT INTO maintenance_checklist (id, item_name, category, frequency, last_checked, next_due, checked_by, status, notes, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f1',
        'All Cardio Equipment',
        'equipment',
        'weekly',
        '2025-12-01',
        '2025-12-08',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'completed',
        'All equipment checked and maintained',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Transportation Routes
INSERT INTO transportation_routes (id, member_id, route_name, pickup_address, pickup_time, drop_address, drop_time, vehicle_id, status, days_of_week, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f2',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'Sangli City Route',
        'Main Street, Sangli',
        '07:00',
        'TheXL Gym, Sangli',
        '08:00',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678de', -- Transportation vehicle (from transportation table)
        'active',
        ARRAY['Monday', 'Wednesday', 'Friday'],
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Service Calls (additional)
INSERT INTO service_calls (id, member_id, call_type, called_by, called_at, notes, feedback, status, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f3',
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (second member) -- Priya Sharma
        'monthly',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        '2025-12-03',
        'Member called to inquire about membership renewal options',
        'Member interested in renewing for another year',
        'completed',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Expiry Followups
INSERT INTO expiry_followups (id, member_id, followed_by, followed_at, response, notes, next_followup_date, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f4',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        NOW(),
        'will_renew',
        'Called member to remind about membership expiry, interested in renewal',
        '2025-12-25',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Membership Accessories
INSERT INTO membership_accessories (id, member_id, accessory_type, size, given_by, given_at, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f5',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'locker_key',
        'standard',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk user
        '2025-01-01 10:00:00+00',
        'Locker key issued to member',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Referral Extensions
INSERT INTO referral_extensions (id, member_id, referral_id, extension_days, processed_by, processed_at, old_expiry, new_expiry, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f6',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b8', -- Referral
        30,
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        NOW(),
        '2025-12-31',
        '2026-01-30',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Staff Notices
INSERT INTO staff_notices (id, title, content, notice_type, department, issued_by, is_active, effective_date, expiry_date, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f7',
        'Holiday Schedule',
        'Gym will be closed on Dec 25, 2025 for Christmas',
        'holiday',
        'all',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        true,
        '2025-12-20',
        '2025-12-30',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Rules Regulations
INSERT INTO rules_regulations (id, title, description, department, category, penalty, created_by, is_active, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f8',
        'Gym Etiquette',
        'Members must wipe down equipment after use and maintain proper hygiene',
        'fitness_floor',
        'member_conduct',
        'Warning on first offense, suspension on repeat',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        true,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Staff Onboarding
INSERT INTO staff_onboarding (id, staff_id, employee_name, department, designation, joining_date, offer_letter_sent, appointment_letter_sent, documents_submitted, training_completed, status, created_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678f9',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer staff_id
        'Sangli Trainer', -- employee_name
        'Training', -- department
        'Personal Trainer', -- designation
        '2025-06-01', -- joining_date
        true, -- offer_letter_sent
        true, -- appointment_letter_sent
        true, -- documents_submitted
        true, -- training_completed
        'completed', -- status
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- created_by (Sangli Admin)
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Employment Terms
INSERT INTO employment_terms (id, staff_id, base_salary, probation_period, notice_period, working_hours, benefits, terms_accepted, accepted_at, created_by, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678fa',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        30000.00,
        3,
        30,
        '9:00 AM - 6:00 PM',
        '["Health Insurance", "Gym Access", "Performance Bonus"]'::jsonb,
        true,
        NOW(),
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Renewal Targets (additional)
INSERT INTO renewal_targets (id, trainer_id, target_month, target_year, target_count, achieved_count, target_amount, achieved_amount, created_by, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef123456781a',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        12,
        2025,
        50,
        12,
        500000.00,
        120000.00,
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Renewal Followup Calls
INSERT INTO renewal_followup_calls (id, member_id, trainer_id, called_by, called_at, response, notes, next_followup_date, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678fc',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        NOW(),
        'will_renew',
        'Called member regarding membership renewal, very interested',
        '2025-12-25',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Disciplinary Actions
INSERT INTO disciplinary_actions (id, trainer_id, action_type, reason, issued_by, issued_at, acknowledged, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678fd',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'verbal_warning',
        'Verbal warning for late arrival',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Admin
        NOW(),
        false,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Wish Calls
INSERT INTO wish_calls (id, member_id, event_type, called_by, called_at, department, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678fe',
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'birthday',
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        NOW(),
        'nutrition',
        'Happy Birthday! Wishing you continued success in your fitness journey!',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Non Member BC
INSERT INTO non_member_bc (id, name, phone, email, bc_data, amount_paid, payment_status, created_by, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ff',
        'Rohit Mehta',
        '+91-9876543330',
        'rohit.mehta@example.com',
        '{"weight": 75, "height": 175, "body_fat": 18, "muscle_mass": 60}'::jsonb,
        500.00,
        'paid',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Supplement Orders
INSERT INTO supplement_orders (id, items, total_amount, ordered_by, ordered_at, status, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567900',
        '[{"supplement_id": "a1b2c3d4-e5f6-7890-abcd-ef12345678ce", "quantity": 10, "price": 3500}]'::jsonb,
        35000.00,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        '2025-11-20',
        'delivered',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- PT Notifications
INSERT INTO pt_notifications (id, trainer_id, member_id, notification_type, title, message, read, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567901',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'session_reminder',
        'PT Session Reminder',
        'Reminder: Your PT session is scheduled for Dec 10, 2025 at 18:00',
        false,
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- PT Slots
INSERT INTO pt_slots (id, trainer_id, slot_date, start_time, end_time, is_available, member_id, notes, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567902',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        '2025-12-10',
        '18:00:00',
        '19:00:00',
        false,
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member)
        'Regular PT session',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567903',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        '2025-12-10',
        '19:00:00',
        '20:00:00', -- end_time
        true, -- is_available
        NULL, -- member_id (available slot)
        NULL, -- notes
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location_id
        NOW() -- created_at
    )
ON CONFLICT (id) DO NOTHING;

-- Cafe Stock Taking
INSERT INTO cafe_stock_taking (id, items, taken_by, taken_at, discrepancies, notes, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567904',
        '[{"item": "Chicken Breast", "expected": 20, "counted": 18}]'::jsonb,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        NOW(),
        '{"Chicken Breast": -2}'::jsonb,
        'Stock count discrepancy found',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Studio Checklists
INSERT INTO studio_checklists (id, date, checklist_type, items, completed_by, location_id, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567905',
        '2025-12-05',
        'opening',
        '["Check all equipment", "Verify sound system", "Check lighting", "Clean studio floor"]'::jsonb,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- eSSL DEVICE SAMPLE DATA
-- =====================================================

-- Sample eSSL Devices
INSERT INTO essl_devices (id, serial_number, location_id, device_name, device_type, is_active, installation_date, created_at, updated_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567906',
        'AEXY182960104',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'Main Entrance Biometric',
        'biometric',
        true,
        '2025-01-01',
        NOW(),
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567907',
        'AEXY182960105',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        'Main Entrance Biometric',
        'biometric',
        true,
        '2025-01-01',
        NOW(),
        NOW()
    )
ON CONFLICT (serial_number) DO NOTHING;

-- Sample eSSL User Mappings (map eSSL UserId to members/staff)
-- Note: These are example mappings. In production, you'll need to map actual eSSL UserIds
-- from your devices to your members/staff IDs
INSERT INTO essl_user_mapping (id, essl_user_id, member_id, staff_id, user_type, device_serial_number, is_active, enrolled_at, created_at, updated_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567908',
        '1255', -- eSSL UserId from device
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member) (member)
        NULL,
        'member',
        'AEXY182960104', -- Sangli device
        true,
        NOW(),
        NOW(),
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef1234567909',
        '1256', -- eSSL UserId from device
        NULL,
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk Staff
        'staff',
        'AEXY182960104', -- Sangli device
        true,
        NOW(),
        NOW(),
        NOW()
    )
ON CONFLICT (essl_user_id, device_serial_number) DO NOTHING;

-- =====================================================
-- INBODY DEVICE SAMPLE DATA
-- =====================================================

-- InBody Devices
-- Register all InBody devices with production API credentials
-- Update existing device or insert new one based on device_serial
INSERT INTO inbody_devices (device_name, device_model, device_serial, location_id, api_endpoint, account_name, api_key, webhook_secret, is_active, installation_date, created_at, updated_at)
VALUES 
    (
        'InBody 270 - Main Location',
        'InBody270',
        'F922004236',  -- Actual serial number from InBody dashboard
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'https://apiind.lookinbody.com',
        'thexlgym2',
        'BJEXWrT7s6D7Uy/HFRUp29/LSnROGC3u5td49DSaJqk=',
        'xlgym-inbody-secret-2025',
        true,
        '2026-01-29',  -- First connection date from dashboard
        NOW(),
        NOW()
    )
ON CONFLICT (device_serial) 
DO UPDATE SET
    api_key = EXCLUDED.api_key,
    account_name = EXCLUDED.account_name,
    api_endpoint = EXCLUDED.api_endpoint,
    webhook_secret = EXCLUDED.webhook_secret,
    device_name = EXCLUDED.device_name,
    device_model = EXCLUDED.device_model,
    is_active = EXCLUDED.is_active,
    installation_date = EXCLUDED.installation_date,
    updated_at = NOW();

-- Sample InBody User Mappings
INSERT INTO inbody_user_mapping (id, inbody_user_id, inbody_user_token, member_id, device_id, is_active, enrolled_at, created_at, updated_at)
VALUES 
    (
        'c1d2e3f4-a5b6-9012-cdef-234567890123',
        '1001', -- InBody UserID
        '9876543210', -- Phone number (UserToken)
        '8262cadd-eb86-45ec-97c9-1a76bf4de020', -- Mokshada Yashraj Kharade (first member) (member)
        'b1c2d3e4-f5a6-8901-cdef-123456789012', -- InBody 570 Sangli
        true,
        NOW(),
        NOW(),
        NOW()
    ),
    (
        'c1d2e3f4-a5b6-9012-cdef-234567890124',
        '1002',
        '9876543211',
        '0b86053a-ec8d-4ec8-ae3c-e62e2007e670', -- Suhani Omprakash Malu (second member) -- Priya Sharma (correct member ID)
        'b1c2d3e4-f5a6-8901-cdef-123456789012', -- InBody 570 Sangli
        true,
        NOW(),
        NOW(),
        NOW()
    )
ON CONFLICT (inbody_user_id, device_id) DO NOTHING;

-- =====================================================
-- FRONT DESK SALES TARGETS & PERFORMANCE TRACKING
-- =====================================================

-- Front Desk Sales Targets (Monthly/Weekly targets for each front desk user)
CREATE TABLE IF NOT EXISTS front_desk_targets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL, -- Front desk user
    target_period VARCHAR(20) NOT NULL CHECK (target_period IN ('weekly', 'monthly', 'quarterly', 'yearly')),
    target_month INTEGER, -- 1-12 for monthly/quarterly/yearly
    target_year INTEGER NOT NULL,
    target_week INTEGER, -- 1-52 for weekly targets
    target_enquiries INTEGER DEFAULT 0, -- Target number of enquiries
    target_registrations INTEGER DEFAULT 0, -- Target number of member registrations
    target_conversions INTEGER DEFAULT 0, -- Target enquiry-to-member conversions
    target_revenue DECIMAL(10, 2) DEFAULT 0, -- Target revenue amount
    created_by UUID REFERENCES users(id), -- Admin/Manager who set the target
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, target_period, target_month, target_year, target_week)
);

-- Front Desk Performance Tracking (Auto-calculated from actual data)
CREATE TABLE IF NOT EXISTS front_desk_performance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    period_type VARCHAR(20) NOT NULL CHECK (period_type IN ('daily', 'weekly', 'monthly', 'quarterly', 'yearly')),
    period_date DATE NOT NULL, -- Start date of the period
    period_month INTEGER,
    period_year INTEGER NOT NULL,
    period_week INTEGER,
    -- Actual Achievements
    enquiries_created INTEGER DEFAULT 0,
    members_registered INTEGER DEFAULT 0,
    enquiries_converted INTEGER DEFAULT 0, -- Enquiries converted to members
    total_revenue DECIMAL(10, 2) DEFAULT 0, -- Revenue from registrations
    conversion_rate DECIMAL(5, 2) DEFAULT 0, -- Percentage of enquiries converted
    -- Calculated at end of period
    calculated_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, period_type, period_date)
);

-- Indexes for performance queries
CREATE INDEX IF NOT EXISTS idx_front_desk_targets_user ON front_desk_targets(user_id);
CREATE INDEX IF NOT EXISTS idx_front_desk_targets_period ON front_desk_targets(target_year, target_month, target_week);
CREATE INDEX IF NOT EXISTS idx_front_desk_performance_user ON front_desk_performance(user_id);
CREATE INDEX IF NOT EXISTS idx_front_desk_performance_period ON front_desk_performance(period_year, period_month, period_week, period_date);
CREATE INDEX IF NOT EXISTS idx_front_desk_performance_period_type ON front_desk_performance(period_type);
CREATE INDEX IF NOT EXISTS idx_enquiries_created_by ON enquiries(created_by);
CREATE INDEX IF NOT EXISTS idx_members_created_by ON members(created_by);
CREATE INDEX IF NOT EXISTS idx_members_enquiry_id ON members(enquiry_id);

-- Followups indexes
CREATE INDEX IF NOT EXISTS idx_followups_member ON followups(member_id);
CREATE INDEX IF NOT EXISTS idx_followups_status ON followups(status);
CREATE INDEX IF NOT EXISTS idx_followups_next_date ON followups(next_followup_date);
CREATE INDEX IF NOT EXISTS idx_followups_deadline_date ON followups(deadline_date);
CREATE INDEX IF NOT EXISTS idx_followups_location ON followups(location_id);
CREATE INDEX IF NOT EXISTS idx_followups_location_status ON followups(location_id, status);

-- Back Office Sales Targets (Monthly/Weekly targets for each back office user)
CREATE TABLE IF NOT EXISTS back_office_targets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL, -- Back office user
    target_period VARCHAR(20) NOT NULL CHECK (target_period IN ('weekly', 'monthly', 'quarterly', 'yearly')),
    target_month INTEGER, -- 1-12 for monthly/quarterly/yearly
    target_year INTEGER NOT NULL,
    target_week INTEGER, -- 1-52 for weekly targets
    target_followups INTEGER DEFAULT 0, -- Target number of follow-up calls
    target_expired_conversions INTEGER DEFAULT 0, -- Target conversions of expired/dead memberships
    target_revenue DECIMAL(10, 2) DEFAULT 0, -- Target revenue from conversions
    created_by UUID REFERENCES users(id), -- Operations Manager who set the target
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, target_period, target_month, target_year, target_week)
);

-- Back Office Performance Tracking (Auto-calculated from actual data)
CREATE TABLE IF NOT EXISTS back_office_performance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    period_type VARCHAR(20) NOT NULL CHECK (period_type IN ('daily', 'weekly', 'monthly', 'quarterly', 'yearly')),
    period_date DATE NOT NULL, -- Start date of the period
    period_month INTEGER,
    period_year INTEGER NOT NULL,
    period_week INTEGER,
    -- Actual Achievements
    followups_completed INTEGER DEFAULT 0, -- Follow-up calls made
    expired_conversions INTEGER DEFAULT 0, -- Expired/dead memberships converted
    total_revenue DECIMAL(10, 2) DEFAULT 0, -- Revenue from conversions
    conversion_rate DECIMAL(5, 2) DEFAULT 0, -- Percentage of expired members converted
    -- Calculated at end of period
    calculated_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, period_type, period_date)
);

-- Indexes for back office performance queries
CREATE INDEX IF NOT EXISTS idx_back_office_targets_user ON back_office_targets(user_id);
CREATE INDEX IF NOT EXISTS idx_back_office_targets_period ON back_office_targets(target_year, target_month, target_week);
CREATE INDEX IF NOT EXISTS idx_back_office_performance_user ON back_office_performance(user_id);
CREATE INDEX IF NOT EXISTS idx_back_office_performance_period ON back_office_performance(period_year, period_month, period_week, period_date);
CREATE INDEX IF NOT EXISTS idx_back_office_performance_period_type ON back_office_performance(period_type);
CREATE INDEX IF NOT EXISTS idx_followups_created_by ON followups(created_by);

-- =====================================================
-- THANK YOU MESSAGES
-- =====================================================

CREATE TABLE IF NOT EXISTS thank_you_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    message_type VARCHAR(50) NOT NULL, -- visit, enrollment, renewal, festival, national_day
    message TEXT NOT NULL,
    send_via VARCHAR(50) DEFAULT 'whatsapp', -- whatsapp, email
    auto_send BOOLEAN DEFAULT false,
    sent_by UUID REFERENCES users(id) ON DELETE SET NULL,
    sent_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    status VARCHAR(50) DEFAULT 'sent', -- sent, failed, pending
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_thank_you_messages_member ON thank_you_messages(member_id);
CREATE INDEX IF NOT EXISTS idx_thank_you_messages_type ON thank_you_messages(message_type);
CREATE INDEX IF NOT EXISTS idx_thank_you_messages_sent_at ON thank_you_messages(sent_at);

-- =====================================================
-- WORKOUT CARDS
-- =====================================================

CREATE TABLE IF NOT EXISTS workout_cards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE NOT NULL,
    trainer_name VARCHAR(255),
    trainer_id UUID REFERENCES users(id) ON DELETE SET NULL,
    created_date DATE NOT NULL,
    notes TEXT,
    exercises JSONB DEFAULT '[]', -- Array of exercise objects
    status VARCHAR(50) DEFAULT 'active', -- active, completed, archived
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_workout_cards_member ON workout_cards(member_id);
CREATE INDEX IF NOT EXISTS idx_workout_cards_trainer ON workout_cards(trainer_id);
CREATE INDEX IF NOT EXISTS idx_workout_cards_status ON workout_cards(status);
CREATE INDEX IF NOT EXISTS idx_workout_cards_location ON workout_cards(location_id);

-- =====================================================
-- FITNESS SCHEDULES (Workout Routines)
-- =====================================================

CREATE TABLE IF NOT EXISTS fitness_schedules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE NOT NULL,
    trainer_id UUID REFERENCES users(id) ON DELETE SET NULL NOT NULL,
    membership_no VARCHAR(100),
    member_name VARCHAR(255),
    age VARCHAR(50),
    weight VARCHAR(50),
    height VARCHAR(50),
    facility VARCHAR(100),
    start_date DATE,
    end_date DATE,
    warmup TEXT,
    section1 JSONB DEFAULT '[]', -- Array of exercises: {name, weight, reps, sets}
    section2 JSONB DEFAULT '[]',
    section3 JSONB DEFAULT '[]',
    section4 JSONB DEFAULT '[]',
    cardio JSONB DEFAULT '{}', -- {prog_mnl, level_gd, rpm_step, min_km, kcal, thr}
    special_instructions JSONB DEFAULT '{}', -- {abs_priority: [{name, weight, reps, sets}]}
    cool_down TEXT,
    status VARCHAR(50) DEFAULT 'active', -- active, completed, archived
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    updated_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fitness_schedules_member ON fitness_schedules(member_id);
CREATE INDEX IF NOT EXISTS idx_fitness_schedules_trainer ON fitness_schedules(trainer_id);
CREATE INDEX IF NOT EXISTS idx_fitness_schedules_status ON fitness_schedules(status);
CREATE INDEX IF NOT EXISTS idx_fitness_schedules_location ON fitness_schedules(location_id);

-- =====================================================
-- FESTIVAL & NATIONAL DAYS
-- =====================================================

CREATE TABLE IF NOT EXISTS festival_national_days (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    day_type VARCHAR(50) NOT NULL, -- festival, national_day
    date DATE NOT NULL, -- For recurring events, use month-day format (MM-DD)
    is_recurring BOOLEAN DEFAULT true,
    year INTEGER, -- NULL for recurring events
    message_template TEXT,
    is_active BOOLEAN DEFAULT true,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL, -- NULL for all locations
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_festival_days_type ON festival_national_days(day_type);
CREATE INDEX IF NOT EXISTS idx_festival_days_date ON festival_national_days(date);
CREATE INDEX IF NOT EXISTS idx_festival_days_active ON festival_national_days(is_active);

-- =====================================================
-- REFERRAL AUTO-TRANSFER TRACKING
-- =====================================================

CREATE TABLE IF NOT EXISTS referral_call_tracking (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    referral_id UUID REFERENCES referrals(id) ON DELETE CASCADE,
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    assigned_to UUID REFERENCES users(id) ON DELETE SET NULL,
    admission_time TIMESTAMP WITH TIME ZONE NOT NULL,
    call_deadline TIMESTAMP WITH TIME ZONE NOT NULL, -- admission_time + 30 minutes
    called_at TIMESTAMP WITH TIME ZONE,
    transferred_to UUID REFERENCES users(id) ON DELETE SET NULL,
    transferred_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'pending', -- pending, called, transferred, missed
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_referral_call_tracking_referral ON referral_call_tracking(referral_id);
CREATE INDEX IF NOT EXISTS idx_referral_call_tracking_status ON referral_call_tracking(status);
CREATE INDEX IF NOT EXISTS idx_referral_call_tracking_deadline ON referral_call_tracking(call_deadline);

-- =====================================================
-- PHONE ENQUIRY SHIFT TRANSFER
-- =====================================================

CREATE TABLE IF NOT EXISTS phone_enquiry_transfers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    enquiry_id UUID REFERENCES enquiries(id) ON DELETE CASCADE NOT NULL,
    received_by UUID REFERENCES users(id) ON DELETE SET NULL, -- Morning consultant
    received_shift VARCHAR(50) NOT NULL, -- morning, evening
    received_at TIMESTAMP WITH TIME ZONE NOT NULL,
    visited_at TIMESTAMP WITH TIME ZONE, -- When member visited gym
    visited_shift VARCHAR(50), -- morning, evening
    transferred_to UUID REFERENCES users(id) ON DELETE SET NULL, -- Evening consultant
    transferred_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'pending', -- pending, transferred, completed
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_phone_enquiry_transfers_enquiry ON phone_enquiry_transfers(enquiry_id);
CREATE INDEX IF NOT EXISTS idx_phone_enquiry_transfers_status ON phone_enquiry_transfers(status);

-- =====================================================
-- MASSAGE NOTIFICATION SCHEDULING
-- =====================================================

CREATE TABLE IF NOT EXISTS massage_notification_schedules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    notification_type VARCHAR(50) NOT NULL, -- birthday, anniversary, appointment_reminder
    scheduled_time TIME NOT NULL, -- 07:00, 17:00, etc.
    scheduled_date DATE NOT NULL,
    message TEXT,
    status VARCHAR(50) DEFAULT 'pending', -- pending, sent, failed
    sent_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_massage_notification_schedules_member ON massage_notification_schedules(member_id);
CREATE INDEX IF NOT EXISTS idx_massage_notification_schedules_date ON massage_notification_schedules(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_massage_notification_schedules_status ON massage_notification_schedules(status);

-- =====================================================
-- SYSTEM SETTINGS
-- =====================================================

CREATE TABLE IF NOT EXISTS system_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    key VARCHAR(255) UNIQUE NOT NULL,
    value JSONB NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_system_settings_key ON system_settings(key);

-- Insert default settings
INSERT INTO system_settings (key, value, description) VALUES
    ('general', '{"gym_name": "TheXL Gym", "email": "info@thexlgym.com", "phone": "+91 1234567890", "address": "123 Fitness Street, City", "currency": "INR", "timezone": "Asia/Kolkata", "tax_rate": "", "working_hours_start": "06:00", "working_hours_end": "22:00"}'::jsonb, 'General gym settings'),
    ('notifications', '{"email_enabled": true, "whatsapp_enabled": true, "membership_reminders": true, "birthday_wishes": true}'::jsonb, 'Notification settings'),
    ('features', '{"essl_integration": true, "inbody_integration": true, "cafe_management": true, "nutrition_management": true}'::jsonb, 'Feature flags'),
    ('email_smtp', '{"smtp_host": "smtp.gmail.com", "smtp_port": "587", "smtp_user": "", "smtp_password": "", "email_from": ""}'::jsonb, 'Email SMTP configuration (Gmail, Outlook, etc.) - Configure in Settings')
ON CONFLICT (key) DO NOTHING;

-- =====================================================
-- CONFIGURATION TABLES
-- =====================================================

-- Class Types Configuration
CREATE TABLE IF NOT EXISTS class_types (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    value VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(50),
    color VARCHAR(20),
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_class_types_value ON class_types(value);
CREATE INDEX IF NOT EXISTS idx_class_types_is_active ON class_types(is_active);

-- Insert default class types
INSERT INTO class_types (name, value, description, icon, color, display_order) VALUES
    ('Yoga', 'yoga', 'Mind-body practice combining physical postures, breathing, and meditation', 'lotus', '#9333EA', 1),
    ('HIIT', 'hiit', 'High-Intensity Interval Training for maximum calorie burn', 'zap', '#EF4444', 2),
    ('Pilates', 'pilates', 'Low-impact exercises focusing on core strength and flexibility', 'activity', '#EC4899', 3),
    ('Spinning', 'spinning', 'Indoor cycling class with varying intensity levels', 'bike', '#F59E0B', 4),
    ('Zumba', 'zumba', 'Dance fitness program with Latin-inspired music', 'music', '#10B981', 5),
    ('CrossFit', 'crossfit', 'High-intensity functional fitness training', 'dumbbell', '#3B82F6', 6),
    ('Boxing', 'boxing', 'Combat sport training for fitness and technique', 'shield', '#DC2626', 7),
    ('Dance', 'dance', 'Various dance styles for fitness and fun', 'music', '#8B5CF6', 8),
    ('Functional Training', 'functional', 'Exercises that train muscles for daily activities', 'target', '#06B6D4', 9),
    ('Other', 'other', 'Other fitness classes', 'more-horizontal', '#6B7280', 10)
ON CONFLICT (value) DO NOTHING;

-- Checklist Templates Configuration
CREATE TABLE IF NOT EXISTS checklist_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    template_name VARCHAR(100) NOT NULL,
    template_type VARCHAR(50) NOT NULL, -- 'new_member', 'monthly_maintenance', 'equipment', etc.
    items JSONB NOT NULL, -- Array of checklist items with {id, label, required, description}
    is_active BOOLEAN DEFAULT true,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_checklist_templates_type ON checklist_templates(template_type);
CREATE INDEX IF NOT EXISTS idx_checklist_templates_location ON checklist_templates(location_id);

-- Insert default new member checklist template
INSERT INTO checklist_templates (template_name, template_type, items, is_active) VALUES
    (
        'New Member Onboarding',
        'new_member',
        '[
            {"id": "bc", "label": "BC (Body Composition)", "required": true, "description": "Complete body composition analysis"},
            {"id": "nutrition", "label": "Nutrition Counselling", "required": true, "description": "Initial nutrition consultation"},
            {"id": "workout_card", "label": "Workout Card", "required": true, "description": "Personalized workout plan creation"},
            {"id": "diet_plan", "label": "Diet Plan", "required": true, "description": "Customized diet plan"},
            {"id": "orientation", "label": "Gym Orientation", "required": false, "description": "Tour of gym facilities and equipment"},
            {"id": "locker_assignment", "label": "Locker Assignment", "required": false, "description": "Assign locker to member"}
        ]'::jsonb,
        true
    )
ON CONFLICT DO NOTHING;

-- Payment Methods Configuration
CREATE TABLE IF NOT EXISTS payment_methods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    value VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(50),
    is_active BOOLEAN DEFAULT true,
    requires_reference BOOLEAN DEFAULT false, -- Does this method require transaction/reference ID?
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_payment_methods_value ON payment_methods(value);
CREATE INDEX IF NOT EXISTS idx_payment_methods_is_active ON payment_methods(is_active);

-- Insert default payment methods
INSERT INTO payment_methods (name, value, description, icon, requires_reference, display_order) VALUES
    ('Cash', 'cash', 'Cash payment', 'banknote', false, 1),
    ('Credit Card', 'credit_card', 'Credit card payment', 'credit-card', true, 2),
    ('Debit Card', 'debit_card', 'Debit card payment', 'credit-card', true, 3),
    ('Bank Transfer', 'bank_transfer', 'Direct bank transfer', 'building-2', true, 4),
    ('UPI', 'upi', 'UPI payment (PhonePe, GPay, Paytm)', 'smartphone', true, 5),
    ('Cheque', 'cheque', 'Cheque payment', 'file-text', true, 6),
    ('Other', 'other', 'Other payment methods', 'more-horizontal', false, 7)
ON CONFLICT (value) DO NOTHING;

-- =====================================================
-- GRANT PERMISSIONS
-- =====================================================

-- Grant all permissions to service_role (backend API uses this key, bypasses RLS)
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO service_role;

-- Grant all permissions to authenticated users on all tables
-- (Supabase RLS policies should be used for fine-grained control)
GRANT ALL ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO authenticated;

-- Grant read access to anon users for public data
GRANT SELECT ON locations TO anon;

-- =====================================================
-- HELPFUL QUERIES (Run separately as needed)
-- =====================================================

-- To view all locations:
-- SELECT * FROM locations;

-- To view all users:
-- SELECT id, email, name, role, location_id, is_active FROM users;

-- To check member counts by location:
-- SELECT l.name, COUNT(m.id) as member_count 
-- FROM locations l 
-- LEFT JOIN members m ON l.id = m.location_id 
-- GROUP BY l.id, l.name;

-- =====================================================
-- SALES PERFORMANCE SAMPLE DATA
-- =====================================================

-- Front Desk User - Keep only Anjali (Anjali Kulkarni) as reference
-- All other frontdesk users removed - functionality moved to admin and super admin
INSERT INTO users (id, email, password, password_hash, name, role, location_id, permissions, is_active, created_at)
VALUES 
    (
        'fd004567-8901-23de-f234-456789abcdef',
        'frontdesk2.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Anjali Kulkarni',
        'front_desk',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        '["enquiries", "registrations", "members"]',
        true,
        NOW() - INTERVAL '4 months'
    )
ON CONFLICT (email) DO UPDATE SET
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active,
    updated_at = NOW();


-- =====================================================
-- NUTRITION TABLE INDEXES
-- =====================================================

-- Indexes for nutrition_plans
CREATE INDEX IF NOT EXISTS idx_nutrition_plans_member ON nutrition_plans(member_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_plans_nutritionist ON nutrition_plans(nutritionist_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_plans_location ON nutrition_plans(location_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_plans_status ON nutrition_plans(status);
CREATE INDEX IF NOT EXISTS idx_nutrition_plans_location_status ON nutrition_plans(location_id, status);

-- Indexes for nutrition_appointments
CREATE INDEX IF NOT EXISTS idx_nutrition_appointments_member ON nutrition_appointments(member_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_appointments_nutritionist ON nutrition_appointments(nutritionist_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_appointments_location ON nutrition_appointments(location_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_appointments_date ON nutrition_appointments(appointment_date);
CREATE INDEX IF NOT EXISTS idx_nutrition_appointments_status ON nutrition_appointments(status);

-- Indexes for nutrition_followups
CREATE INDEX IF NOT EXISTS idx_nutrition_followups_member ON nutrition_followups(member_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_followups_nutritionist ON nutrition_followups(nutritionist_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_followups_location ON nutrition_followups(location_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_followups_type ON nutrition_followups(followup_type);
CREATE INDEX IF NOT EXISTS idx_nutrition_followups_date ON nutrition_followups(follow_up_date);

-- Indexes for nutrition_result_sheets
CREATE INDEX IF NOT EXISTS idx_nutrition_result_sheets_member ON nutrition_result_sheets(member_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_result_sheets_location ON nutrition_result_sheets(location_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_result_sheets_uploaded ON nutrition_result_sheets(uploaded_at);

-- Indexes for supplement_sales
CREATE INDEX IF NOT EXISTS idx_supplement_sales_supplement ON supplement_sales(supplement_id);
CREATE INDEX IF NOT EXISTS idx_supplement_sales_member ON supplement_sales(member_id);
CREATE INDEX IF NOT EXISTS idx_supplement_sales_location ON supplement_sales(location_id);
CREATE INDEX IF NOT EXISTS idx_supplement_sales_sold_by ON supplement_sales(sold_by);
CREATE INDEX IF NOT EXISTS idx_supplement_sales_created ON supplement_sales(created_at);

-- Indexes for nutrition_member_assignments
CREATE INDEX IF NOT EXISTS idx_nutrition_assignments_member ON nutrition_member_assignments(member_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_assignments_nutritionist ON nutrition_member_assignments(nutritionist_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_assignments_location ON nutrition_member_assignments(location_id);

-- Indexes for bc_counselling
CREATE INDEX IF NOT EXISTS idx_bc_counselling_member ON bc_counselling(member_id);
CREATE INDEX IF NOT EXISTS idx_bc_counselling_location ON bc_counselling(location_id);
CREATE INDEX IF NOT EXISTS idx_bc_counselling_followup_date ON bc_counselling(follow_up_date);

-- Indexes for non_member_bc
CREATE INDEX IF NOT EXISTS idx_non_member_bc_location ON non_member_bc(location_id);
CREATE INDEX IF NOT EXISTS idx_non_member_bc_created ON non_member_bc(created_at);

-- Indexes for supplement_orders
CREATE INDEX IF NOT EXISTS idx_supplement_orders_location ON supplement_orders(location_id);
CREATE INDEX IF NOT EXISTS idx_supplement_orders_status ON supplement_orders(status);
CREATE INDEX IF NOT EXISTS idx_supplement_orders_created ON supplement_orders(created_at);

-- =====================================================
-- FRONT-DESK TABLE INDEXES
-- =====================================================

-- Indexes for enquiry_calls
CREATE INDEX IF NOT EXISTS idx_enquiry_calls_enquiry ON enquiry_calls(enquiry_id);
CREATE INDEX IF NOT EXISTS idx_enquiry_calls_location ON enquiry_calls(location_id);
CREATE INDEX IF NOT EXISTS idx_enquiry_calls_staff ON enquiry_calls(staff_id);
CREATE INDEX IF NOT EXISTS idx_enquiry_calls_created ON enquiry_calls(created_at);

-- Indexes for new_member_checklist
CREATE INDEX IF NOT EXISTS idx_new_member_checklist_member ON new_member_checklist(member_id);
CREATE INDEX IF NOT EXISTS idx_new_member_checklist_location ON new_member_checklist(location_id);
CREATE INDEX IF NOT EXISTS idx_new_member_checklist_completed ON new_member_checklist(is_completed);

-- Indexes for bonus_calls
CREATE INDEX IF NOT EXISTS idx_bonus_calls_member ON bonus_calls(member_id);
CREATE INDEX IF NOT EXISTS idx_bonus_calls_location ON bonus_calls(location_id);
CREATE INDEX IF NOT EXISTS idx_bonus_calls_staff ON bonus_calls(staff_id);
CREATE INDEX IF NOT EXISTS idx_bonus_calls_created ON bonus_calls(created_at);

-- Indexes for whatsapp_greetings
CREATE INDEX IF NOT EXISTS idx_whatsapp_greetings_member ON whatsapp_greetings(member_id);
CREATE INDEX IF NOT EXISTS idx_whatsapp_greetings_location ON whatsapp_greetings(location_id);
CREATE INDEX IF NOT EXISTS idx_whatsapp_greetings_type ON whatsapp_greetings(greeting_type);
CREATE INDEX IF NOT EXISTS idx_whatsapp_greetings_created ON whatsapp_greetings(created_at);

-- Indexes for call_assignments
CREATE INDEX IF NOT EXISTS idx_call_assignments_staff ON call_assignments(staff_id);
CREATE INDEX IF NOT EXISTS idx_call_assignments_member ON call_assignments(member_id);
CREATE INDEX IF NOT EXISTS idx_call_assignments_enquiry ON call_assignments(enquiry_id);
CREATE INDEX IF NOT EXISTS idx_call_assignments_location ON call_assignments(location_id);
CREATE INDEX IF NOT EXISTS idx_call_assignments_status ON call_assignments(status);

-- =====================================================
-- CAFE TABLE INDEXES
-- =====================================================


-- =====================================================
-- FRONT DESK USER (Required for seeded members)
-- =====================================================
-- Insert front desk user that will be used as created_by for all seeded members
-- Password: xlgym123 (default password)
INSERT INTO users (id, email, password, password_hash, name, role, location_id, is_active, created_at, updated_at)
VALUES 
    (
        'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid,
        'frontdesk@thexlgym.com',
        '$2b$12$8w2mGVKEA0zXZaeSc9ZdFOTaN3jz4dCMcC5.bMMOSYKyIVii0tpoe', -- xlgym123
        '$2b$12$8w2mGVKEA0zXZaeSc9ZdFOTaN3jz4dCMcC5.bMMOSYKyIVii0tpoe', -- xlgym123
        'Front Desk User',
        'front_desk',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid,
        true,
        NOW(),
        NOW()
    )
ON CONFLICT (email) DO UPDATE SET
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    updated_at = NOW();

-- =====================================================
-- MEMBER DATA INSERT STATEMENTS  
-- =====================================================
-- Bulk insert of member data
-- Note: These INSERT statements use ON CONFLICT to handle duplicates
-- UUIDs are generated deterministically from membership_id using md5 hash
-- You may need to adjust location_id and created_by UUIDs based on your actual data
-- Default location_id: a1b2c3d4-e5f6-7890-abcd-ef1234567890 (Sangli)
-- Default created_by: f7a8b9c0-d1e2-3456-fbcd-567890123456 (front desk user)

-- NOTE: Due to the large volume of member data (750+ members), the INSERT statements
-- are generated from the provided member list. The data format is:
-- Name | Membership ID | Email | Phone | Membership Type | Status | Serial Number
--
-- To add the member data, you can either:
-- 1. Import via CSV/Excel using Supabase dashboard
-- 2. Use a data migration script
-- 3. Add INSERT statements here (see format below)
--
-- Example INSERT format:
-- INSERT INTO members (membership_id, first_name, last_name, full_name, email, phone, membership_plan, membership_status, status, sr_no, location_id, created_by, created_at, updated_at)
-- VALUES 
--     ('TG00001858', 'Priyanka Prafulla', 'khade', 'Priyanka Prafulla khade', 'priya@gmail.com', '8766847758', 'Basic', 'active', 'active', '2', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW())
-- ON CONFLICT (membership_id) DO UPDATE SET 
--     first_name = EXCLUDED.first_name,
--     last_name = EXCLUDED.last_name,
--     email = EXCLUDED.email,
--     phone = EXCLUDED.phone,
--     membership_plan = EXCLUDED.membership_plan,
--     membership_status = EXCLUDED.membership_status,
--     status = EXCLUDED.status,
--     updated_at = NOW();
--
-- Status mapping:
-- 'Active' -> 'active'
-- 'Expired' -> 'expired'  
-- 'About to expire' -> 'about_to_expire'
-- 'In Buffer Period (Primary)' -> 'in_buffer_period'
-- 'Error' -> 'error'
-- 'No Memberships' -> 'no_memberships'
--
-- For the complete member list provided, parse each line and create INSERT statements following the format above.
-- Total members to add: 750+ members
-- Insert all member data using ON CONFLICT to handle duplicates
INSERT INTO members (membership_id, first_name, last_name, full_name, email, phone, membership_plan, membership_status, status, sr_no, location_id, created_by, created_at, updated_at)
VALUES
    ('TG00001858', 'Priyanka Prafulla', 'khade', 'Priyanka Prafulla khade', 'priya@gmail.com', '8766847758', 'Basic', 'active', 'active', '2', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001857', 'Mokshada Yashraj', 'Kharade', 'Mokshada Yashraj Kharade', 'mokshadawagh29@gmail.com', '8007806431', 'Basic', 'active', 'active', '565', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001856', 'Suhani Omprakash', 'Malu', 'Suhani Omprakash Malu', 'suhani@gmail.com', '7030911108', 'Premium', 'active', 'active', '3', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001855', 'Rajlakshmi Suresh', 'Birnale', 'Rajlakshmi Suresh Birnale', 'rajibirnale@gmail.com', '9422041022', 'Premium', 'active', 'active', '4', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001854', 'saima', 'Ali', 'saima Ali', 'saimaali@gmail.com', '7020840623', 'Premium', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001853', 'Ayush Vijay', 'Patil', 'Ayush Vijay Patil', 'ayushpatil@gmail.com', '9764463060', 'Basic', 'active', 'active', '6', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001852', 'Gopal Jalaram', 'Choudhari', 'Gopal Jalaram Choudhari', 'Gopal@gmail.com', '8306708831', 'Basic', 'active', 'active', '7', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001851', 'Pushkar Yuvraj', 'Gaikwad', 'Pushkar Yuvraj Gaikwad', 'pushkargaikwad@gamil.com', '9923981399', 'Basic', 'active', 'active', '563', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001850', 'Maansi Ashok', 'Ranawat', 'Maansi Ashok Ranawat', 'maansiranawat@gmail.com', '8208108203', 'Premium', 'active', 'active', '561', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001849', 'Vedant Satish', 'Jadhav', 'Vedant Satish Jadhav', 'vedujadhav131@gmail.com', '8261916926', 'Premium', 'active', 'active', '10', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001848', 'Shlok Rahul', 'Arwade', 'Shlok Rahul Arwade', 'shlokarwade77@gmail.com', '7972711010', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001847', 'Pravin', 'Chipparge', 'Pravin Chipparge', 'pravinchipparge@yahoo.com', '9595955585', 'Premium', 'active', 'active', '12', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001846', 'Ashishkumar Rajendra', 'Gaikwad', 'Ashishkumar Rajendra Gaikwad', 'ashishgaikwad@gmail.com', '8668984255', 'Basic', 'active', 'active', '13', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001845', 'Rutu Hrishikesh', 'Kumbhar', 'Rutu Hrishikesh Kumbhar', 'murgodrutu1301@gmail.com', '7349755806', 'Premium', 'active', 'active', '14', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001844', 'Johnraza A', 'Bhojani', 'Johnraza A Bhojani', 'johnrazabhojani12@gmail.com', '7219866030', 'Basic', 'active', 'active', '15', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001843', 'Amod A', 'Masale', 'Amod A Masale', 'amodmasale@gmail.com', '9373640751', 'Basic', 'active', 'active', '16', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001842', 'Nitin Prakash', 'Patil', 'Nitin Prakash Patil', 'nitin@gmail.com', '9011543002', 'Basic', 'active', 'active', '559', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001841', 'Anil Manohar', 'Kshirsagar', 'Anil Manohar Kshirsagar', 'anilkshirsagar11@gmail.com', '9372353830', 'Basic', 'active', 'active', '558', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001840', 'Ganesh Chandrakant', 'Chavan', 'Ganesh Chandrakant Chavan', 'bganeshchavan@gmail.com', '9700581213', 'Basic', 'active', 'active', '553', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001839', 'Atharva Deepak', 'Jankar', 'Atharva Deepak Jankar', 'atharvajankar6@gmail.com', '8830868329', 'Premium', 'about_to_expire', 'about_to_expire', '554', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001838', 'Deepak Bhausaheb', 'Jankar', 'Deepak Bhausaheb Jankar', 'deepakjankar@gmail.com', '9373466653', 'Error', 'active', 'active', '551', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001837', 'Ovee Yogesh', 'Shete', 'Ovee Yogesh Shete', 'pushpalata21@gmail.com', '9975245546', 'Premium', 'active', 'active', '22', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001836', 'Pushpalata Yogesh', 'Shete', 'Pushpalata Yogesh Shete', 'pushpalatashete@gmail.com', '9021802377', 'Basic', 'active', 'active', '23', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001835', 'Vivek Raghunath', 'Vhankate', 'Vivek Raghunath Vhankate', 'vivekvhankate1122@gmail.com', '7020307108', 'Premium', 'active', 'active', '564', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001834', 'Rishika Pankaj', 'Rajput', 'Rishika Pankaj Rajput', 'rishikarajput995@gmail.com', '9028802444', 'Premium', 'active', 'active', '556', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001833', 'Rajeshwari Rajendra', 'Sawant', 'Rajeshwari Rajendra Sawant', 'rajeshwari@gmail.com', '9561859595', 'Premium', 'active', 'active', '26', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001832', 'Mujaffar Mubarak', 'Patwegar', 'Mujaffar Mubarak Patwegar', 'mujaffar1110@rediffmail.com', '8830934604', 'Basic', 'about_to_expire', 'about_to_expire', '27', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001831', 'Kapil Narayan', 'Narale', 'Kapil Narayan Narale', 'kapil@gmail.com', '7448137514', 'Basic', 'about_to_expire', 'about_to_expire', '28', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001830', 'Pankaj Sadashiv', 'Rasal', 'Pankaj Sadashiv Rasal', 'pankajsrasal77@gmail.com', '9503007777', 'Basic', 'active', 'active', '550', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001829', 'Abhishek Nitin', 'Hulle', 'Abhishek Nitin Hulle', 'abhisheknhulle86@gmail.com', '9309960491', 'Premium', 'active', 'active', '30', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001828', 'Sarika Amit', 'Shah', 'Sarika Amit Shah', 'sarika@gmail.com', '7720895447', 'Premium', 'active', 'active', '31', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001827', 'Yogita A', 'Bansal', 'Yogita A Bansal', 'yogita@gmail.com', '9881886363', 'Error', 'active', 'active', '32', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001826', 'Vidya Sanjay', 'Harale', 'Vidya Sanjay Harale', 'msharale9802@gmail.com', '7758094930', 'Basic', 'active', 'active', '33', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001825', 'Amit B', 'Kadam', 'Amit B Kadam', 'amit.kadam424@gmail.com', '9142601010', 'Error', 'active', 'active', '34', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001824', 'Surabhi Amit', 'Kadam', 'Surabhi Amit Kadam', 'surabhikadam@gmail.com', '8320196525', 'Error', 'active', 'active', '35', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001823', 'Soniya Dilip', 'Mohnani', 'Soniya Dilip Mohnani', 'soniya@gmail.com', '9975485115', 'Basic', 'about_to_expire', 'about_to_expire', '36', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001822', 'Irfan A', 'Naik', 'Irfan A Naik', 'irfannaik7000@gmai.com', '9923492333', 'Basic', 'active', 'active', '557', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001821', 'Bilal Kamur', 'Shaikh', 'Bilal Kamur Shaikh', 'bilalshaikhf34r@gmail.com', '8530671536', 'Basic', 'active', 'active', '39', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001820', 'Parul', 'Pardhal', 'Parul Pardhal', 'parulpardhal94@gmail.com', '7448156147', 'Basic', 'active', 'active', '549', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001819', 'Manojeet', 'Sarkar', 'Manojeet Sarkar', 'mannusakar007@gmail.com', '8657798399', 'Basic', 'active', 'active', '548', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001818', 'Aman Sanjayrao', 'Deshmukh', 'Aman Sanjayrao Deshmukh', 'aman@gmail.com', '9405729957', 'Basic', 'about_to_expire', 'about_to_expire', '42', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001817', 'Kunal', 'Raj', 'Kunal Raj', 'kunal@gmail.com', '7004281977', 'Basic', 'about_to_expire', 'about_to_expire', '43', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001816', 'Omkar Dhananjay', 'Patil', 'Omkar Dhananjay Patil', 'omkarpatil11100@gmail.com', '9405555682', 'Premium', 'active', 'active', '44', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001814', 'Hrushad V', 'Kalghatgi', 'Hrushad V Kalghatgi', 'hrushad68@gmail.com', '8329041195', 'Basic', 'active', 'active', '46', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001813', 'Nakshatra Sudhakar', 'Pazare', 'Nakshatra Sudhakar Pazare', 'nakshatrapazare@gmail.com', '7020773195', 'Basic', 'active', 'active', '47', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001812', 'Sanket Sadashiv', 'Hadimani', 'Sanket Sadashiv Hadimani', 'sanket@gmail.com', '8888285188', 'Basic', 'about_to_expire', 'about_to_expire', '48', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001811', 'Rohit Pravin', 'Suryawanshi', 'Rohit Pravin Suryawanshi', 'rohitsuryawanshi092@gmail.com', '9764580169', 'Premium', 'active', 'active', '49', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001810', 'Priyanka Sanjay', 'Kulkarni(Bhide)', 'Priyanka Sanjay Kulkarni(Bhide)', 'bhidepriyanka97@gmail.com', '8208873591', 'Premium', 'active', 'active', '50', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001809', 'Kadambari Paresh', 'Shinde', 'Kadambari Paresh Shinde', 'pareshmshinde@gmail.com', '9143711131', 'Basic', 'about_to_expire', 'about_to_expire', '51', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001808', 'Pratik Prakash', 'Pawar', 'Pratik Prakash Pawar', 'www.pratikppawar@gmail.com', '8261974753', 'Basic', 'in_buffer_period', 'in_buffer_period', '52', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001807', 'Niket Sanjeev', 'Shah', 'Niket Sanjeev Shah', 'niketshah101@gmail.com', '9960940947', 'Premium', 'active', 'active', '53', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001806', 'Anil', 'Reddy', 'Anil Reddy', 'anilreddynallamilli568@gmail.com', '7893148333', 'Premium', 'active', 'active', '54', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001805', 'Shamali A', 'Limaye', 'Dr Shamali A Limaye', 'shamali@gmail.com', '9156190240', 'Basic', 'active', 'active', '55', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001804', 'Paigambar Bandgiso', 'Gavandi', 'Paigambar Bandgiso Gavandi', 'pbgavandi@gmail.com', '9673875830', 'Premium', 'in_buffer_period', 'in_buffer_period', '56', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001803', 'Akash Chandrakant', 'Koli', 'Akash Chandrakant Koli', 'akashkoli@gmail.com', '8623865459', 'Premium', 'active', 'active', '57', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001802', 'Komal Prakash', 'Kakade', 'Komal Prakash Kakade', 'komalkakade06@gmail.com', '9730379883', 'Basic', 'active', 'active', '545', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001801', 'AbhishekAshokPatil', '', 'AbhishekAshokPatil', 'abhishek@gmail.com', '8177800989', 'Premium', 'active', 'active', '546', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001800', 'Manmath Vishwanath', 'Idalgave', 'Manmath Vishwanath Idalgave', 'midalgave@hotmail.com', '9823101030', 'Premium', 'active', 'active', '60', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001799', 'Afroz Firoz', 'Sharif', 'Afroz Firoz Sharif', 'afrozsharif371@gmail.com', '9766258786', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001798', 'Ankita Prajvalant', 'Kavathekar', 'Ankita Prajvalant Kavathekar', 'ankita997@gmail.com', '7264921526', 'Basic', 'in_buffer_period', 'in_buffer_period', '547', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001797', 'Shubham', 'Omase', 'Shubham Omase', 'shubhamomase@gmail.com', '9552116440', 'Error', 'active', 'active', '543', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001796', 'Vedvati Vivek', 'Rajopadhye', 'Vedvati Vivek Rajopadhye', 'imvedvati26@gmail.com', '7517093111', 'Basic', 'in_buffer_period', 'in_buffer_period', '541', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001795', 'Yash A', 'Kavthekar', 'Yash A Kavthekar', 'yashkavthekar@gmail.com', '8454885512', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001794', 'Aditya Atul', 'Matthe', 'Aditya Atul Matthe', 'm28989979@gmail.com', '7588008141', 'Basic', 'active', 'active', '542', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001793', 'Aniruddha Sanjay', 'Deo', 'Aniruddha Sanjay Deo', 'das4891@gmail.com', '9975928923', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001792', 'Ruchir Suresh', 'Patil', 'Ruchir Suresh Patil', 'patilruchir7@gmail.com', '9021555599', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001791', 'ShrutiGovind', 'Lokhande', 'ShrutiGovind Lokhande', 'shrutilokhande98@gmail.com', '7387325203', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001790', 'Avinash Sidram', 'Chavan', 'Avinash Sidram Chavan', 'cavinash017@gmail.com', '9370709058', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001789', 'Mehul Mahavir', 'Kadam', 'Mehul Mahavir Kadam', 'mehul@gmail.com', '9130200021', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001788', 'Amar B', 'Patil', 'Amar B Patil', 'amarpatil44@gmail.com', '9960541260', 'Premium', 'active', 'active', '72', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001787', 'Shreyas Balasaheb', 'Lonkar', 'Shreyas Balasaheb Lonkar', 'shreyaslonkar594@gmail.com', '8482865206', 'Basic', 'active', 'active', '73', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001786', 'ShravanPritam', 'Pitke', 'ShravanPritam Pitke', 'shravanpitke9@gmail.com', '9322024993', 'Premium', 'active', 'active', '74', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001785', 'Akshay A', 'Patil', 'Akshay A Patil', 'akshayrad23@gmail.com', '9405776173', 'Premium', 'active', 'active', '75', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001784', 'Rutika', 'Patil', 'Rutika Patil', 'rutika@gmail.com', '9226185122', 'Basic', 'active', 'active', '77', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001783', 'Arun A', 'Gaikwad', 'Arun A Gaikwad', 'arun.varsha15@gmail.com', '7020525757', 'Premium', 'active', 'active', '540', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001782', 'Atharva Sunil', 'Bhave', 'Atharva Sunil Bhave', 'atharvabhave@gmail.com', '7758841550', 'Basic', 'active', 'active', '79', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001781', 'Siddharthi V', 'Patil', 'Siddharthi V Patil', 'sidhharthi@gmail.com', '7798052520', 'Premium', 'active', 'active', '80', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001780', 'Mehvish Javed', 'Naikawadi', 'Mehvish Javed Naikawadi', 'mehvishnaikawdi14@gmail.com', '8766734920', 'Basic', 'expired', 'expired', '81', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001779', 'Dhanshri Deepak', 'Pandhare', 'Dhanshri Deepak Pandhare', 'dhanshri@gmail.com', '9022255953', 'Premium', 'active', 'active', '82', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001778', 'KiranUdayGirajavagel', '', 'KiranUdayGirajavagel', 'kiran@gmail.com', '7841817137', 'Premium', 'active', 'active', '83', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001777', 'Dipti Gaurav', 'Pawar', 'Dipti Gaurav Pawar', 'diptip916@gmail.com', '8669048176', 'Premium', 'active', 'active', '84', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001776', 'Gaurav SureshPawar', '', 'Gaurav SureshPawar', 'drgouravpawar@gmail.com', '9921115434', 'Premium', 'active', 'active', '85', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001775', 'Shraddha UdayKarangle', '', 'Shraddha UdayKarangle', 'sbendgeshraddhauday@gamil.com', '7798080568', 'Premium', 'expired', 'expired', '86', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001774', 'Sai ChandrahasaShetty', '', 'Sai ChandrahasaShetty', 'sai@gmail.com', '9604754999', 'Basic', 'expired', 'expired', '87', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001773', 'SagarSharad', 'Mandhanya', 'SagarSharad Mandhanya', 'mandhanya.sagar@gmail.com', '9270700077', 'Error', 'active', 'active', '372', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001772', 'MayurSharad', 'Mandhanya', 'MayurSharad Mandhanya', 'mandhaya.mayur@gmail.com', '8432511117', 'Error', 'active', 'active', '423', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001771', 'Pravin Balasaheb', 'Nandurge', 'Pravin Balasaheb Nandurge', 'Pravinnandurge@gmail.com', '9604410449', 'Error', 'active', 'active', '6', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001770', 'Prachi Saurabh', 'Kulkarni', 'Prachi Saurabh Kulkarni', 'bhargavprachi1@gmail.com', '8999727984', 'Premium', 'active', 'active', '433', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001769', 'Saurabh S', 'Kulkarni', 'Saurabh S Kulkarni', 'sourabhdigvijay@gmail.com', '8956403388', 'Premium', 'active', 'active', '434', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001768', 'Nirbhay Prithviraj', 'Mane', 'Nirbhay Prithviraj Mane', 'manenirbhay24@gmail.com', '9765899112', 'Basic', 'active', 'active', '4', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001767', 'Atharva A', 'Karne', 'Atharva A Karne', 'atharvakarne11@gmail.com', '8263927471', 'Basic', 'active', 'active', '5', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001766', 'Kimaya Ajit', 'Lokare', 'Kimaya Ajit Lokare', 'kimayalokare@gmail.com', '9689875215', 'Basic', 'active', 'active', '3', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001765', 'Junaid R', 'Shaikh', 'Junaid R Shaikh', 'junaidrafikshaikh@gmail.com', '8999884179', 'Premium', 'active', 'active', '602', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001764', 'Anurag Anup', 'Khule', 'Anurag Anup Khule', 'khuleanurag27@gmail.com', '8080714515', 'Basic', 'active', 'active', '99', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001763', 'Tanish Hanuman', 'Patare', 'Tanish Hanuman Patare', 'tanishpatave@gmail.com', '9322773811', 'Basic', 'active', 'active', '100', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001762', 'Shree MShivangi', '', 'Shree MShivangi', 'shreeshivangi3333@gmail.com', '9595053333', 'Basic', 'active', 'active', '101', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001761', 'Mahipal Singh', 'Rathore', 'Mahipal Singh Rathore', 'mahipalrathore593@gmail.com', '7014392374', 'Basic', 'active', 'active', '102', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001760', 'Sanket Atmaling', 'Kasabkar', 'Sanket Atmaling Kasabkar', 'sanketkasabkar@gmail.com', '9503585608', 'Basic', 'expired', 'expired', '103', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001759', 'Taskeen Ashikabbas', 'Devjani', 'Taskeen Ashikabbas Devjani', 'taskeendj@gmail.com', '7276752138', 'Basic', 'active', 'active', '104', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001758', 'shadab A', 'Shaikh', 'shadab A Shaikh', 'm.shadabshaikh@gmail.com', '9834905508', 'Basic', 'active', 'active', '105', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001757', 'Yug Jayesh', 'Kothari', 'Yug Jayesh Kothari', 'yugkothari46@gmail.com', '9422123084', 'Basic', 'active', 'active', '534', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001756', 'Adnan Irfan', 'Shaikh', 'Adnan Irfan Shaikh', 'adnanshaikhad2939@gmail.com', '8329482939', 'Basic', 'active', 'active', '536', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001755', 'Archana Sachin', 'Shetti', 'Dr. Archana Sachin Shetti', 'archanamane@gmail.com', '9823866789', 'Premium', 'active', 'active', '107', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001754', 'Sachin', 'Shetti', 'Sachin Shetti', 'drsachinshetti@gmail.com', '9423267283', 'Premium', 'active', 'active', '108', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001753', 'AyushSantoshMagdum', '', 'AyushSantoshMagdum', 'ayush.s.m41@gmail.com', '8263894427', 'Basic', 'active', 'active', '109', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001752', 'Om A', 'Pukale', 'Om A Pukale', 'om@gmail.com', '9028456699', 'Basic', 'expired', 'expired', '110', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001751', 'Sarish Sandip', 'Jadhav', 'Sarish Sandip Jadhav', 'sarish@gmail.com', '7972795098', 'Basic', 'active', 'active', '111', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001750', 'LalA', 'A', 'LalA A', 'lal@gmail.com', '7738156933', 'Basic', 'active', 'active', '113', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001749', 'Jaideep Jagannath', 'Haridas', 'Jaideep Jagannath Haridas', 'jaideep@gmail.com', '9881233835', 'Premium', 'active', 'active', '518', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001748', 'Sharad Shashikant', 'Kumbhar', 'Sharad Shashikant Kumbhar', 'sharadkumbhar@gmail.com', '9860256238', 'Premium', 'active', 'active', '510', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001747', 'Janhavi Dipak', 'Gurav', 'Janhavi Dipak Gurav', 'janhavigru18@gmail.com', '8468908824', 'Basic', 'expired', 'expired', '480', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001746', 'Harshala Bhaskar', 'Patwardhan', 'Dr Harshala Bhaskar Patwardhan', 'patwardha@gmail.com', '9422411141', 'Premium', 'active', 'active', '493', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001745', 'Manoj M', 'Desai', 'Manoj M Desai', 'manojdesai1008@gmail.com', '7276775583', 'Premium', 'active', 'active', '512', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001744', 'HrishikeshVinayak', 'Gokhale', 'HrishikeshVinayak Gokhale', 'hrishikeshgokhale90@gmail.com', '9423871736', 'Premium', 'active', 'active', '509', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001743', 'Swapnil S', 'Kumbharkar', 'Swapnil S Kumbharkar', 'kumbharkar.swapnil@gmali.com', '9225828325', 'Premium', 'active', 'active', '492', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001742', 'Gayatri A', 'Devi', 'Gayatri A Devi', 'k.suryagayatridevi@gmail.com', '8019170742', 'Basic', 'expired', 'expired', '121', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001741', 'Deepti Abhijeet', 'Borgave', 'Deepti Abhijeet Borgave', 'deeptiborgave@gmail.com', '9049988955', 'Premium', 'active', 'active', '463', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001740', 'Vishal Pandit', 'Aware', 'Vishal Pandit Aware', 'awrevishal6@gmail.com', '8830070537', 'Basic', 'active', 'active', '123', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001739', 'DigvijayA', 'Chudmunge', 'DigvijayA Chudmunge', 'digvijaychudmunge1995@gmail.com', '8087885288', 'Premium', 'expired', 'expired', '124', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001738', 'Manas Sanjay', 'Harale', 'Manas Sanjay Harale', 'assassinmaster223@gmail.com', '9356083133', 'Basic', 'active', 'active', '449', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001737', 'Rahul Ashok', 'Demanna', 'Rahul Ashok Demanna', 'r.demanna@yohoo.com', '9587787066', 'Premium', 'active', 'active', '126', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001736', 'Siddharth Mahavir', 'Shendge', 'Siddharth Mahavir Shendge', 'sidharthShendge@gmail.com', '7020217774', 'Premium', 'active', 'active', '451', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001735', 'Rajaram Vitthal', 'Sawant', 'Rajaram Vitthal Sawant', 'rajaram@gmail.com', '9975809802', 'Premium', 'active', 'active', '514', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001734', 'Deepali Amol', 'Kalukhe', 'Deepali Amol Kalukhe', 'deepali.kalukhe216@gmail.com', '9819596617', 'Premium', 'active', 'active', '447', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001733', 'Ganesh', 'Patil', 'Ganesh Patil', 'gpatil9132901818@gmail.com', '9132901818', 'Basic', 'active', 'active', '443', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001732', 'Yashasvi dadasaheb', 'Patil', 'Yashasvi dadasaheb Patil', 'yashasvi@gmail.com', '7507017900', 'Premium', 'active', 'active', '448', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001731', 'Swikruti Dipak', 'Gurav', 'Swikruti Dipak Gurav', 'swikrutigrv@gmail.com', '7499932055', 'Basic', 'expired', 'expired', '479', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001730', 'SakharamVasantSankpal', '', 'SakharamVasantSankpal', 'ssakharam589@gmail.com', '7030362280', 'Basic', 'active', 'active', '133', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001729', 'Dheeraj a', 'Saini', 'Dheeraj a Saini', 'dheeraj@gmail.com', '9829757577', 'Basic', 'expired', 'expired', '134', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001728', 'Subhash GanpatiPatil', '', 'Subhash GanpatiPatil', 'subhash@gmail.com', '9421218118', 'Premium', 'active', 'active', '491', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001727', 'Drashti NiketShah', '', 'Drashti NiketShah', 'drashit@gmail.com', '7405768566', 'Premium', 'expired', 'expired', '429', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001726', 'Swapnali PranavGurav', '', 'Swapnali PranavGurav', 'swapnali911@gmail.com', '8087630235', 'Basic', 'in_buffer_period', 'in_buffer_period', '2003', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001725', 'PranavRaghunath', 'Gurav', 'PranavRaghunath Gurav', 'gurav.pranav877@gmail.com', '9021498713', 'Basic', 'in_buffer_period', 'in_buffer_period', '2001', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001724', 'RachelA', 'Waikhom', 'RachelA Waikhom', 'rachelwaikhom30@gmail.com', '9168990983', 'Premium', 'active', 'active', '2000', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001723', 'Ashish Uttam', 'Gaikwad', 'Ashish Uttam Gaikwad', 'ashishgaikwad11310@gmail.com', '7507321949', 'Premium', 'active', 'active', '438', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001722', 'Vikram', 'Sargar', 'Vikram Sargar', 'vikram@gmail.com', '8530205009', 'Basic', 'expired', 'expired', '420', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001721', 'Jagdish Pandurang', 'Powar', 'Jagdish Pandurang Powar', 'jagdish.powar@gmail.com', '9403132013', 'Premium', 'active', 'active', '520', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001720', 'Vijay Sadashiv', 'Todkar', 'Vijay Sadashiv Todkar', 'vijay@gmail.com', '8805050071', 'Basic', 'in_buffer_period', 'in_buffer_period', '517', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001719', 'Balraj Sidharth', 'Jadhav', 'Balraj Sidharth Jadhav', 'balraj@gmail.com', '8767871599', 'Basic', 'active', 'active', '425', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001718', 'Prachi', 'Singh', 'Prachi Singh', 'ps3191000@gmail.com', '9166132383', 'Basic', 'active', 'active', '145', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001717', 'Priya', 'Modi', 'Priya Modi', 'priyamodikm@gmail.com', '9731329977', 'Premium', 'active', 'active', '415', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001716', 'Shwet Mukeshbhai', 'Patel', 'Shwet Mukeshbhai Patel', 'patelshwet1998@gmail.com', '7990403979', 'Basic', 'active', 'active', '460', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001715', 'Savita Umesh', 'Kumbhar', 'Savita Umesh Kumbhar', 'savita@gmail.com', '9226477646', 'Premium', 'active', 'active', '148', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001714', 'Furquan', 'Alam', 'Furquan Alam', 'furquanalam27@gmail.com', '7004821922', 'Basic', 'active', 'active', '466', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001713', 'Shreya ABiswan', '', 'Shreya ABiswan', 'shreyabiswan664@gmail.com', '7620834617', 'Basic', 'active', 'active', '465', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001712', 'Nishantkumar', 'Mani', 'Dr. Nishantkumar Mani', 'dr.m.nishantkumar@gmail.com', '9500123245', 'Premium', 'active', 'active', '151', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001711', 'Digvijay S', 'Deshpande', 'Digvijay S Deshpande', 'digvijaydeshpande@gmail.com', '7588866101', 'Premium', 'active', 'active', '483', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001710', 'Priyanka Dighvijay', 'Deshpande', 'Priyanka Dighvijay Deshpande', 'priyanka@gmail.com', '9975754169', 'Premium', 'active', 'active', '484', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001709', 'Siddant V', 'Bidari', 'Siddant V Bidari', 'siddantbidari21@gmail.com', '7083066022', 'Basic', 'active', 'active', '431', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001708', 'Shaurya Ranjitsinh', 'Jadhav', 'Shaurya Ranjitsinh Jadhav', 'shauryajadhav@gmail.com', '9423332001', 'Premium', 'active', 'active', '155', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001707', 'Pushpa Bapusaheb', 'Jadhav', 'Pushpa Bapusaheb Jadhav', 'Pushpajadhav@gmail.com', '8087100556', 'Premium', 'active', 'active', '468', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001706', 'Prachi R', 'Jadhav', 'Prachi R Jadhav', 'prachi@gmail.com', '9619398887', 'Premium', 'active', 'active', '157', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001705', 'Bapusaheb B', 'Jadhav', 'Dr Bapusaheb B Jadhav', 'jadhav@gmail.com', '9764465336', 'Premium', 'active', 'active', '467', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001704', 'PoojaYKavthekar', '', 'PoojaYKavthekar', 'poojashah688@gmail.com', '8454885510', 'Premium', 'active', 'active', '159', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001703', 'Tejas Sanjay', 'pawar', 'Tejas Sanjay pawar', 'pawartejas909@gmail.com', '7499044764', 'Basic', 'active', 'active', '162', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001702', 'Vaishnavi Madhukar', 'Ghodke', 'Vaishnavi Madhukar Ghodke', 'ghokevm2020@gmail.com', '8605007405', 'Basic', 'active', 'active', '519', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001701', 'Akshay Sanjay', 'Phulari', 'Akshay Sanjay Phulari', 'akshayphulari1999@gmail.cm', '9503803948', 'Basic', 'active', 'active', '506', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001700', 'Aarti Pradeep', 'Hawane', 'Aarti Pradeep Hawane', 'rajvardhan@gmail.com', '9021981008', 'Premium', 'active', 'active', '497', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001699', 'DevangPrakash', 'Pawar', 'DevangPrakash Pawar', 'devang@gmail.com', '8378928486', 'Basic', 'active', 'active', '501', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001698', 'Tejas Prakash', 'Pawar', 'Tejas Prakash Pawar', 'pawartejas@gmail.com', '8087912573', 'Basic', 'active', 'active', '502', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001697', 'PrakashLaxmikant', 'Pawar', 'PrakashLaxmikant Pawar', 'prakashpawar@gmail.com', '9422093679', 'Basic', 'active', 'active', '503', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001696', 'ShubhamA', 'Mhamunkar', 'ShubhamA Mhamunkar', 'shubhammhamunkar@gmail.com', '9158805265', 'Basic', 'active', 'active', '504', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001695', 'Priya Ravindra', 'Patil', 'Priya Ravindra Patil', 'priyapatil@gmail.com', '9422863818', 'Basic', 'active', 'active', '495', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001694', 'Yogesh Bapusaheb', 'Bhangare', 'Yogesh Bapusaheb Bhangare', 'yogeshbhangare@gmail.com', '9011476795', 'Premium', 'active', 'active', '505', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001693', 'ShrikantKumarVasantrao', 'Lokare', 'ShrikantKumarVasantrao Lokare', 'shrikantlokare@gmail.com', '9423266743', 'Premium', 'active', 'active', '507', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001692', 'PranavRaghunath', 'Gurav', 'PranavRaghunath Gurav', 'pranavgurav@gmail.com', '9021498713', 'Basic', 'in_buffer_period', 'in_buffer_period', '508', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001691', 'Swapnali Pranav', 'Gurav', 'Swapnali Pranav Gurav', 'swapnaligurav@gmail.com', '8087630235', 'Basic', 'in_buffer_period', 'in_buffer_period', '511', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001690', 'Rahul S', 'Badgujar', 'Rahul S Badgujar', 'rahulbadgujar@gmail.com', '9923456789', 'Premium', 'active', 'active', '513', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001689', 'Ankita S', 'Patil', 'Ankita S Patil', 'ankitapatil@gmail.com', '9876543210', 'Basic', 'active', 'active', '515', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001688', 'Sachin R', 'Jadhav', 'Sachin R Jadhav', 'sachinjadhav@gmail.com', '9765432109', 'Premium', 'active', 'active', '516', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001687', 'Priyanka A', 'Gaikwad', 'Priyanka A Gaikwad', 'priyankagaikwad@gmail.com', '9654321098', 'Basic', 'active', 'active', '521', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001686', 'Ajay V', 'Kulkarni', 'Ajay V Kulkarni', 'ajaykulkarni@gmail.com', '9543210987', 'Premium', 'active', 'active', '522', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001685', 'Mayuresh', 'Dighe', 'Mayuresh Dighe', 'mayureshdighe539@gmail.com', '9356971307', 'Premium', 'active', 'active', '262', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001684', 'Abhijit Bhaskar', 'Shinde', 'Abhijit Bhaskar Shinde', 'abhijitshinde365@gmail.com', '9325030350', 'Premium', 'active', 'active', '256', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001683', 'Smita Ramesh', 'Naik', 'Smita Ramesh Naik', 'smitasneha95@gmail.com', '7219509437', 'Premium', 'active', 'active', '384', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001682', 'Abhijith Raghavendra', 'Shikhare', 'Abhijith Raghavendra Shikhare', 'abhijitshikhare@gmail.com', '9422785251', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001681', 'Digvijay Kundlik', 'Bondre', 'Digvijay Kundlik Bondre', 'digvijay@gmail.com', '9822536555', 'Premium', 'active', 'active', '329', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001680', 'Darssan Bhupal', 'Gane', 'Darssan Bhupal Gane', 'durshanbgane@gmail.com', '9117577711', 'Premium', 'active', 'active', '277', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001679', 'Shubham Rajesh', 'Halyal', 'Shubham Rajesh Halyal', 'shubhamhalyal@gmail.com', '9270437691', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001678', 'Suraj S', 'Suryawanshi', 'Suraj S Suryawanshi', 'surajsuryawanshi@gmail.com', '9372656565', 'Premium', 'active', 'active', '328', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001677', 'Rutuja Suresh', 'Herwade', 'Dr. Rutuja Suresh Herwade', 'rutujaherwade@gmail.com', '7348892795', 'Basic', 'expired', 'expired', '250', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001676', 'Yugandhar Maheshkumar', 'Kharade', 'Yugandhar Maheshkumar Kharade', 'yugandharkharade45@gmail.com', '9921807164', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001675', 'Swapnil', 'Shah', 'Swapnil Shah', 'swapnilushah1@gmail.com', '9823053653', 'Premium', 'active', 'active', '245', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001674', 'Vakas Eliyas', 'Tebhla', 'Vakas Eliyas Tebhla', 'waqas9226444401@gmail.com', '9226444401', 'Premium', 'active', 'active', '432', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001673', 'Angel Harnish', 'Patel', 'Angel Harnish Patel', 'harnishpatel4578@gmail.com', '7020320140', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001672', 'Tanisha Riyaj', 'Pathan', 'Tanisha Riyaj Pathan', 'tanishapathan28@gmail.com', '9579918544', 'Basic', 'expired', 'expired', '292', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001671', 'Shashikant Arjun', 'Shinde', 'Shashikant Arjun Shinde', 'shashi698@gmail.com', '9503912490', 'Premium', 'active', 'active', '515', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001670', 'Aditya Vijay', 'Athawale', 'Aditya Vijay Athawale', 'athawaleaditya05@gmail.com', '9175075529', 'Premium', 'active', 'active', '176', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001669', 'Jaydhaval Suryakant', 'Nimbalkar', 'Jaydhaval Suryakant Nimbalkar', 'jaynimbalkar@gmail.com', '9552555145', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001668', 'Aryan Ravindra', 'Patil', 'Aryan Ravindra Patil', 'aryanrpatil7@gmail.com', '8169452350', 'Basic', 'active', 'active', '464', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001667', 'Anokhi Dhiraj', 'Sarda', 'Anokhi Dhiraj Sarda', 'dhirajsarda@gmail.com', '7719064442', 'Premium', 'active', 'active', '188', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001666', 'Ganesh Jalindar', 'Shinde', 'Ganesh Jalindar Shinde', 'mailstoganesh2008@gmail.com', '9579750006', 'Basic', 'active', 'active', '381', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001665', 'Dnyanesh Subhash', 'Rane', 'Dnyanesh Subhash Rane', 'dnyaneshrane87@gmail.com', '8275434382', 'Premium', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001664', 'Simran A', 'Sachdev', 'Simran A Sachdev', 'simransachdev870@gmai.com', '7498442149', 'Basic', 'expired', 'expired', '13', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001663', 'Aditi A', 'Bondre', 'Aditi A Bondre', 'aditibondre1@gmail.com', '9373697007', 'Basic', 'active', 'active', '51', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001662', 'Shubhada Dadasaheb', 'Kharat', 'Shubhada Dadasaheb Kharat', 'kharatshubh@gmail.com', '9960122189', 'Premium', 'active', 'active', '90', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001660', 'Shubhangi D', 'Kharat', 'Shubhangi D Kharat', 'kishori.kharat@gmail.com', '9960375219', 'Premium', 'active', 'active', '93', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001659', 'Aditya Vijay', 'Hingmire', 'Aditya Vijay Hingmire', 'adityahingmire@gmail.com', '9881484422', 'Premium', 'active', 'active', '291', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001658', 'Amey Avdhut', 'Thosar', 'Amey Avdhut Thosar', 'ameymj89@gmail.com', '8830787453', 'Premium', 'active', 'active', '342', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001657', 'jayant Uday', 'Jadhav', 'jayant Uday Jadhav', 'jj8421253330@gmail.com', '7264961007', 'Premium', 'active', 'active', '340', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001656', 'Rajendra Dada', 'Dhage', 'Rajendra Dada Dhage', 'rajendradhage1973@gmail.com', '9860857820', 'Basic', 'expired', 'expired', '147', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001655', 'Raj Siddharth', 'Magdum', 'Raj Siddharth Magdum', 'raj.magdum43@gmail.com', '7709268744', 'Basic', 'active', 'active', '30', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001654', 'Mahendra Dashrath', 'Gosavi', 'Mahendra Dashrath Gosavi', 'mp8430995@gmail.com', '7620467192', 'Premium', 'active', 'active', '95', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001653', 'Aarya Abhijeet', 'Rajhans', 'Aarya Abhijeet Rajhans', 'aaryarajhans@gmail.com', '9834487608', 'Basic', 'expired', 'expired', '116', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001652', 'Ravikiran Pandurang', 'Gadade', 'Ravikiran Pandurang Gadade', 'ravi@gmail.com', '9921415222', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001651', 'Tilak Mahesh', 'Patil', 'Tilak Mahesh Patil', 'tilakpatil1892@gmail.com', '9171229595', 'Premium', 'active', 'active', '263', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001650', 'Ruturaj Sunil', 'Chavan', 'Ruturaj Sunil Chavan', 'ruturajchavan777@gmail.com', '7774980333', 'Basic', 'active', 'active', '507', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001649', 'Swarupa Sushilchandra', 'Tippnavar', 'Swarupa Sushilchandra Tippnavar', 'swarupa@gmail.com', '9325355501', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001648', 'Mahek Sameer', 'Vhora', 'Mahek Sameer Vhora', 'mahekvhora0702@gmail.com', '8788112452', 'Premium', 'active', 'active', '347', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001647', 'Yogesh A', 'Chavan', 'Yogesh A Chavan', 'chavansarakar@gmail.com', '8108601919', 'Premium', 'active', 'active', '145', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001646', 'Pratham Mehul', 'Dedhia', 'Pratham Mehul Dedhia', 'pratham@gmail.com', '7057951296', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001645', 'Pruthviraj Vikram', 'Patil', 'Pruthviraj Vikram Patil', 'patilprutgviraj901@gmail.com', '9577177111', 'Premium', 'expired', 'expired', '324', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001644', 'Hrithik Sameer', 'Vhora', 'Hrithik Sameer Vhora', 'hrithikvhoa2011@gmail.com', '8484933469', 'Premium', 'active', 'active', '516', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001643', 'Shweta S', 'Ramankathi', 'Shweta S Ramankathi', 'shwetaramanhath77@gmail.com', '7385501097', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001642', 'Suraj Mahendra', 'Shah', 'Suraj Mahendra Shah', 'suraj@gmail.com', '7276377727', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001641', 'Sameer Subhash', 'Vhora', 'Sameer Subhash Vhora', 'sameervhora76@gmail.com', '8788452216', 'Premium', 'active', 'active', '284', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001640', 'Rani Vijayendra', 'Kore', 'Rani Vijayendra Kore', 'ranikore1@gmail.com', '8978151667', 'Basic', 'active', 'active', '298', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001638', 'Saurabh S', 'Korgaonkar', 'Saurabh S Korgaonkar', 'saurabh.k805@gmail.com', '9370591669', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001637', 'Atharva Udaysinh', 'Patil', 'Atharva Udaysinh Patil', 'athpat30@gmail.com', '9730010852', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001636', 'Priyanka Madan', 'Patil', 'Priyanka Madan Patil', 'priyankapatil485@gmail.com', '7058551253', 'Premium', 'active', 'active', '81', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001635', 'Bhagyashree Mohan', 'Mane', 'Bhagyashree Mohan Mane', 'bhagyashreemane5628@gmail.com', '9067408060', 'Premium', 'active', 'active', '274', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001633', 'Sarthak A', 'Nyamgouda', 'Sarthak A Nyamgouda', 'sarthaknyamgouda@gmail.com', '9370005005', 'Basic', 'expired', 'expired', '456', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001632', 'Prathmesh Prakash', 'Jadhav', 'Prathmesh Prakash Jadhav', 'jadhavprathmesh0025@gmail.com', '9356713628', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001631', 'Sonali Suraj', 'Pawar', 'Sonali Suraj Pawar', 'sonalispawar59@gmail.com', '8262888350', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001630', 'Aazan Yasin', 'Shaikh', 'Aazan Yasin Shaikh', 'aazanshaikh313@gmail.com', '9359044707', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001629', 'Ramesh T.', 'Kumbhar', 'Ramesh T. Kumbhar', 'rtkumbhar@gmail.com', '7972225179', 'Premium', 'active', 'active', '278', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001628', 'Sharadrao Chandrakant', 'Patil', 'Sharadrao Chandrakant Patil', 'sharadraopatil711111@gmail.com', '9156711711', 'Premium', 'active', 'active', '228', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001627', 'Maheshwari Mahesh', 'Patil', 'Maheshwari Mahesh Patil', 'pmaheshwari564@gmail.com', '8877119191', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001626', 'Dev Shetul', 'Ankola', 'Dev Shetul Ankola', 'devsankola@gmail.com', '9960509309', 'Basic', 'expired', 'expired', '125', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001625', 'Pratik Gautamchand', 'Bardiya', 'Pratik Gautamchand Bardiya', '6igvisioninteriors@gmail.com', '8698799554', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001624', 'Vinit Vijay', 'Korade', 'Vinit Vijay Korade', 'vinit@gmail.com', '8605609307', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001623', 'Kuldeep Jagannath', 'Bonde', 'Dr. Kuldeep Jagannath Bonde', 'kuldeepbonde80@gmail.com', '8087767945', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001622', 'Aditi Shantinath', 'Patil', 'Aditi Shantinath Patil', 'aditipatil.1907@gmail.com', '7499266078', 'Premium', 'active', 'active', '107', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001621', 'Sawanee Makarand', 'Chitale', 'Sawanee Makarand Chitale', 'chitalesawanee@gmail.com', '7020344217', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001620', 'Aaryaa Makarand', 'Chitale', 'Aaryaa Makarand Chitale', 'aaryaachitale@gmail.com', '7588576206', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001619', 'Tarun Sai', 'Surla', 'Tarun Sai Surla', 'tarun.surla@gmail.com', '9493664259', 'Basic', 'active', 'active', '226', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001618', 'Sandip Ramchandra', 'Mali', 'Sandip Ramchandra Mali', 'sandeep.mali31@gmail.com', '8421447375', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001617', 'Pratibha Harshad', 'Gondil', 'Pratibha Harshad Gondil', 'patilpratibha2015@gmail.com', '7972850043', 'Premium', 'active', 'active', '167', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001616', 'Abeyz a', 'Zia', 'Abeyz a Zia', 'abeyazzia@gmail.com', '7006321447', 'Basic', 'active', 'active', '174', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001615', 'Shweta A', 'Bhosale', 'Shweta A Bhosale', 'shweta@gmail.com', '9356618835', 'Basic', 'expired', 'expired', '162', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001614', 'Kedar Santosh', 'Joshi', 'Kedar Santosh Joshi', 'marinerkedarjoshi@gmail.com', '8999253632', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001613', 'Samuel R', 'Parker', 'Samuel R Parker', 'parker9797@gmil.com', '8484889949', 'Basic', 'expired', 'expired', '108', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001612', 'Vaishali D', 'Shinde', 'Vaishali D Shinde', 'vaishali0812@gmail.com', '9921333099', 'Basic', 'expired', 'expired', '272', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001611', 'Parth Jaypal', 'Kanwade', 'Parth Jaypal Kanwade', 'jdkanwade72@gmail.com', '9422046908', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001610', 'Purnank Sudhir', 'Shah', 'Purnank Sudhir Shah', 'purnanksudhir@gmail.com', '9356879984', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001609', 'Pruthvi Sunil', 'Jeswani', 'Pruthvi Sunil Jeswani', 'pruthvi.s.j123@gmail.com', '8446665943', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001608', 'Madhumati Manojkumar', 'Kheradkar', 'Madhumati Manojkumar Kheradkar', 'kheradkarmadhu@gmail.com', '7304901008', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001607', 'Rupali Shankar', 'Bobade', 'Rupali Shankar Bobade', 'raniph99@gmail.com', '8788260869', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001606', 'Chetali', 'Jeur', 'Chetali Jeur', 'chetalijeur@gmail.com', '9657522792', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001605', 'Pratibha Aditya', 'Jadhav', 'Pratibha Aditya Jadhav', 'pratibhajadhav9950@gmail.com', '9022956598', 'Basic', 'active', 'active', '139', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001604', 'P. Sridharan', 'Sridharan', 'P. Sridharan Sridharan', '88sridharit42@gmail.com', '8870410634', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001603', 'Shivani Yogesh', 'Waghmare', 'Shivani Yogesh Waghmare', 'Shivanimane98197@gmail.com', '9373052699', 'Basic', 'active', 'active', '495', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001602', 'Sanket S', 'Wadhokar', 'Sanket S Wadhokar', 'sanketwadhokar1993@gmail.com', '9284013747', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001601', 'Bhupendra S', 'Ujjainkar', 'Dr. Bhupendra S Ujjainkar', 'drbhupendra03@gmail.com', '7020236795', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001600', 'Dhanraj Deelip', 'More', 'Dhanraj Deelip More', 'dhanrajvk18@gmail.com', '9156181881', 'Basic', 'active', 'active', '208', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001599', 'Prashant a', 'Rasankar', 'Prashant a Rasankar', 'prashantrasankar@gmail.com', '9665394345', 'Premium', 'active', 'active', '461', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001598', 'Dhananjay V', 'Madwanna', 'Dhananjay V Madwanna', 'adv.madwanna@gmail.com', '9373767589', 'Basic', 'expired', 'expired', '499', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001597', 'Jayraj A', 'Patil', 'Jayraj A Patil', 'jayraj@gmail.com', '9090461111', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001596', 'Devansh Deepak', 'Divyaveer', 'Devansh Deepak Divyaveer', 'ddivyaveer@gmail.com', '9822622087', 'Basic', 'active', 'active', '331', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001595', 'Ananya Sourabh', 'Patwardhan', 'Ananya Sourabh Patwardhan', 'eliimsnidhi@gmail.com', '9561082627', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001594', 'Suleman A', 'Magdum', 'Suleman A Magdum', 'sulemanmagdum18@gmail.com', '9146130908', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001593', 'Yogesh A', 'Shinde', 'Yogesh A Shinde', 'yogesh@gmail.com', '9503702816', 'Premium', 'active', 'active', '44', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001592', 'Abhishek Ashokrao', 'Naikwade', 'Abhishek Ashokrao Naikwade', 'abhisheknaikwade6382@gmail.com', '9730584121', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001591', 'Anushka (Vidhi ) A', 'Shah', 'Anushka (Vidhi ) A Shah', 'vidhi@gmail.com', '7881946345', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001590', 'Ayush A', 'Shah', 'Ayush A Shah', 'ayushshah03.as@gmail.com', '9422250763', 'Basic', 'expired', 'expired', '126', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001589', 'Gaurav Prashant', 'Kabra', 'Gaurav Prashant Kabra', 'gauravkabra7899@gmail.com', '7588235977', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001588', 'Tulika', 'Bagaria', 'Tulika Bagaria', 'bagariatulika@gmail.com', '9285323968', 'Basic', 'active', 'active', '253', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001587', 'Mohit kumar A', 'Sanwaria', 'Mohit kumar A Sanwaria', 'sanwariamohit@gmail.com', '9811450612', 'Basic', 'active', 'active', '229', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001586', 'Rohitkumar Narayan', 'Shinde', 'Rohitkumar Narayan Shinde', 'Shinderohitkumar@gmail.com', '9657359646', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001585', 'Heet Yogesh', 'Bafna', 'Heet Yogesh Bafna', 'heet1645@gmail.com', '9673049393', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001584', 'Sambhav a', 'Ladda', 'Sambhav a Ladda', 'sambhavladda@gmail.com', '9112720555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001583', 'Mamata Mahesh', 'Devkar', 'Mamata Mahesh Devkar', 'mamata.thorat.44@gmail.com', '7721016666', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001582', 'Shamshoddin Sajjad', 'Attar', 'Shamshoddin Sajjad Attar', 'shamshoddinattar7785@gmail.com', '9168367785', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001581', 'Adnan Javid', 'Attar', 'Adnan Javid Attar', 'adnanattar2705@gmail.com', '7397978474', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001580', 'Preetam Pankaj', 'Arwade', 'Preetam Pankaj Arwade', 'preetamarwad1234@gmail.com', '7499554054', 'Basic', 'active', 'active', '12', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001579', 'Alvira Murad', 'Mushrif', 'Alvira Murad Mushrif', 'lolokhan820@gmail.com', '7588704195', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001578', 'Vardhan Sameer', 'Shah', 'Vardhan Sameer Shah', 'shahvardhan009@gmail.com', '9370800131', 'Basic', 'active', 'active', '283', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001577', 'Dinesh Shyamrao', 'Chavan', 'Dinesh Shyamrao Chavan', 'dinesh.chavan@gmail.com', '8015548864', 'Basic', 'active', 'active', '288', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001576', 'Rushikesh Vishnu', 'Jagdale', 'Rushikesh Vishnu Jagdale', 'jagdalerushikesh993@gmail.com', '9595946677', 'Basic', 'active', 'active', '169', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001575', 'Prashant Subhash', 'Patil', 'Prashant Subhash Patil', 'prashantpatil5822@gmail.com', '9284738337', 'Basic', 'about_to_expire', 'about_to_expire', '403', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001574', 'Riya Harsh', 'Malu', 'Riya Harsh Malu', 'riya@gmail.com', '8421244862', 'Basic', 'active', 'active', '286', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001573', 'Shrishail Ramesh', 'Kamble', 'Shrishail Ramesh Kamble', 'shrishailkamble5@gmail.com', '8149392962', 'Basic', 'active', 'active', '365', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001572', 'Prashant K', 'Khot', 'Dr. Prashant K Khot', 'drprashant120888@gmail.com', '9766486340', 'Basic', 'active', 'active', '211', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001571', 'Shreya a', 'Kulkarni', 'Shreya a Kulkarni', 'shreyakulkarni0302@gmail.com', '7795956302', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001570', 'Sajidali Jainulabid', 'Mulla', 'Sajidali Jainulabid Mulla', 'sajidalimulla55@gmail.com', '9518937378', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001569', 'Manjit Ravindra', 'Tiwale', 'Manjit Ravindra Tiwale', 'man.tiwale@gmail.com', '9096817115', 'Premium', 'active', 'active', '214', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001568', 'Aryan Mahesh', 'Tatugade', 'Aryan Mahesh Tatugade', 'aryantatugade8@gmail.com', '9529062250', 'Basic', 'active', 'active', '312', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001567', 'Surbhi a', 'Deshmukh', 'Surbhi a Deshmukh', 'dsurbhin@gmail.com', '7391911119', 'Basic', 'active', 'active', '273', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001566', 'Niraja Shirish', 'Ondkar', 'Niraja Shirish Ondkar', 'nirajaondkar17@gmail.com', '8329296552', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001565', 'Reshma Sandip', 'Shinde', 'Reshma Sandip Shinde', 'reshmashinde9230@gmail.com', '9372440040', 'Basic', 'active', 'active', '496', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001564', 'Swara Chandan', 'Shirgaokar', 'Swara Chandan Shirgaokar', 'geetali1@gmail.com', '9008488807', 'Basic', 'active', 'active', '303', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001563', 'Geetali Chandan', 'Shirgaokar', 'Geetali Chandan Shirgaokar', 'geetalig1@gmail.com', '9008488801', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001562', 'Mayura Sachin', 'Shinde', 'Mayura Sachin Shinde', 'mayura@gmail.com', '9021083138', 'Basic', 'active', 'active', '97', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001561', 'Aniket Shashikant', 'Patil', 'Aniket Shashikant Patil', 'ap9925102@gmail.com', '9193859000', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001560', 'Takshashila Akshay', 'Dange', 'Takshashila Akshay Dange', 'takshashila@gmail.com', '7972354919', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001559', 'Sumeet A', 'Savant', 'Sumeet A Savant', 'sumeet.savant7@gmail.com', '9987520822', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001558', 'Arpita', 'Kumari', 'Arpita Kumari', 'arpitabharadwaj69@gmail.com', '9356957895', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001557', 'Swati P', 'Phadke', 'Swati P Phadke', 'swatiphadke@gmail.com', '9422814101', 'Basic', 'active', 'active', '59', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001556', 'Rajeshwari Mahendra', 'Lokare', 'Rajeshwari Mahendra Lokare', 'poonamlokare23@gmail.com', '9834465094', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001555', 'Shreya', 'Jeur', 'Shreya Jeur', 'jevrshreya62@gmail.com', '9970556633', 'Premium', 'active', 'active', '101', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001554', 'Atul Tukaram', 'Malage', 'Atul Tukaram Malage', 'Atul@gmail.com', '8805509626', 'Basic', 'active', 'active', '205', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001553', 'Abhijeet', 'khot', 'Abhijeet khot', 'abhijeetkhot@gmail.com', '9970280873', 'Basic', 'active', 'active', '397', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001552', 'Abhijeet', 'Jagdale', 'Abhijeet Jagdale', 'abhijeetjagdale555@gmail.com', '9595819494', 'Basic', 'active', 'active', '84', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001551', 'Ketan Prashant', 'Patil', 'Ketan Prashant Patil', 'patilketan884@gmail.com', '8329131506', 'Basic', 'in_buffer_period', 'in_buffer_period', '217', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001550', 'Harsh Girish', 'Kulkarni', 'Harsh Girish Kulkarni', 'harsh@gmail.com', '9922919963', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001549', 'Shubham Sanjay', 'Gharat', 'Shubham Sanjay Gharat', 'shubhamgharat309@gmail.com', '9579708785', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001548', 'Sanjashree J', 'Gharat', 'Sanjashree J Gharat', 'sanjashreeg@gmail.com', '9579708185', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001547', 'Gaurav Vishal', 'Jagadale', 'Gaurav Vishal Jagadale', 'gauravjagadale28@gmail.com', '9149709092', 'Premium', 'active', 'active', '124', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001546', 'Paras Pradeep', 'Kothari', 'Paras Pradeep Kothari', 'paras.kothari@rediffmail.com', '9422041308', 'Basic', 'active', 'active', '27', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001545', 'Abdul', 'Jamadar', 'Abdul Jamadar', 'abduljamadar399@gmail.com', '8459073588', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001544', 'Aryan Prafulla', 'Tarlekar', 'Aryan Prafulla Tarlekar', 'aryantaralekar01@gmail.com', '8855995507', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001543', 'Rahul Suresh', 'Patil', 'Rahul Suresh Patil', 'in.rahulpatil86@gmail.com', '9823553399', 'Basic', 'active', 'active', '85', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001542', 'Shreyas Sanjay', 'Patil', 'Shreyas Sanjay Patil', 'shreyaspatil59@gmail.com', '7507052891', 'Basic', 'active', 'active', '86', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001541', 'Manish Jaykumar', 'Lulla', 'Manish Jaykumar Lulla', 'manish.lulla1111@gmail.com', '7028487777', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001540', 'Badal A', 'Upadhye', 'Badal A Upadhye', 'badalhere@gmail.com', '9766323100', 'Basic', 'active', 'active', '213', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001539', 'Madhura', 'Tagare', 'Madhura Tagare', 'madhura123tagare@gmail.com', '8208588012', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001538', 'Hrishikesh Shripad', 'Deshpande', 'Hrishikesh Shripad Deshpande', 'hrishi.d90@gmail.com', '9850742731', 'Basic', 'active', 'active', '31', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001537', 'Jitendra Balasaheb', 'Shelake', 'Jitendra Balasaheb Shelake', 'jitendrashelke@gmail.com', '9552853803', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001536', 'Durga Parshuram', 'Korsar', 'Durga Parshuram Korsar', 'durga@gmail.com', '7972610024', 'Basic', 'active', 'active', '376', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001535', 'Aiman Najed', 'Shaikh', 'Aiman Najed Shaikh', 'shaikhaiman1103@gmail.com', '9422703739', 'Premium', 'active', 'active', '179', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001534', 'Tejas A', 'Sodage', 'Tejas A Sodage', 'tejas.sodage@gmail.com', '9975901155', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001533', 'Yatin Dharmendra', 'Modi', 'Yatin Dharmendra Modi', 'yatinmodi401@gmail.com', '7057854401', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001532', 'Suraj B', 'Yamgar', 'Suraj B Yamgar', 'logonsuraj@gmail.com', '8830646057', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001531', 'Priyanshu', 'Kumar', 'Priyanshu Kumar', 'priyanshubhadani@gmail.com', '9341831587', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001530', 'Shivanshu', 'Kumar', 'Shivanshu Kumar', 'shivanshukumar@gmail.com', '9334030803', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001529', 'Anushka A', 'Adwani', 'Anushka A Adwani', 'anushkaadwani803@gmail.com', '7887588318', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001528', 'Tisha Sunilkumar', 'Adwani', 'Tisha Sunilkumar Adwani', 'advanitisha178@gmail.com', '9552551416', 'Premium', 'active', 'active', '102', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001527', 'Raghav A', 'Maheshwari', 'Raghav A Maheshwari', 'raghav@gmail.com', '9552271111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001526', 'Ganesh Kondiba', 'Khot', 'Ganesh Kondiba Khot', 'khotganesh24@gmail.com', '8208949445', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001525', 'Shubham Kiran', 'Kudale', 'Shubham Kiran Kudale', 'kudaleshubham1008@gmail.com', '9403782702', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001524', 'Pranita Abhijit', 'Chougule', 'Dr. Pranita Abhijit Chougule', 'drpranitadentist@gmail.com', '8625968123', 'Basic', 'in_buffer_period', 'in_buffer_period', '58', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001523', 'Abhijit Adinath', 'Chougule', 'Dr. Abhijit Adinath Chougule', 'drpranitadentist@gmail.com', '9960240110', 'Basic', 'in_buffer_period', 'in_buffer_period', '216', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001522', 'Shreya Vishal', 'Jagdale', 'Shreya Vishal Jagdale', 'neetajagdale126@gmail.com', '8857990790', 'Basic', 'active', 'active', '437', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001521', 'Onkar Sunil', 'Jadhav', 'Onkar Sunil Jadhav', 'onkarlaxmi2009@gmail.com', '8856030541', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001520', 'Suraj Sanjay', 'Sadkor', 'Suraj Sanjay Sadkor', 'sssadkar@gmail.com', '8600720022', 'Basic', 'active', 'active', '260', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001519', 'Rushikesh Prakash', 'Jagtap', 'Rushikesh Prakash Jagtap', 'rjjagtap1@gmail.com', '7385966491', 'Basic', 'active', 'active', '231', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001518', 'Krishna Mithun', 'Sagare', 'Krishna Mithun Sagare', 'Sagrmithun@gmail.com', '9049331000', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001517', 'Sanjana A', 'Prasad', 'Sanjana A Prasad', 'prasadsanjana737@gmail.com', '7638016354', 'Premium', 'active', 'active', '120', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001516', 'Adi Mubin', 'Kadlaskar', 'Adi Mubin Kadlaskar', 'atikadlaskar@gmail.com', '9168687666', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001515', 'Sandip J', 'Shinde', 'Sandip J Shinde', 'sandips2525@gmail.com', '9373742525', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001514', 'Meghna Ashok', 'Patil', 'Meghna Ashok Patil', 'pmeghna29@gmail.com', '9970118168', 'Basic', 'active', 'active', '341', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001513', 'Aniket Mahesh', 'Magdum', 'Aniket Mahesh Magdum', 'anymagdum@gmail.com', '9044571177', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001512', 'Suraj Rajaram', 'Nilkanth', 'Suraj Rajaram Nilkanth', 'srnilkanth515@gmail.com', '9403562469', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001511', 'Pratik Kamalakar', 'Kadam', 'Pratik Kamalakar Kadam', 'Pratikl.kdn@gmail.com', '7262991600', 'Basic', 'active', 'active', '39', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001510', 'Mihir Sangram', 'Tonape', 'Mihir Sangram Tonape', 'tonapemihir@gmail.com', '8010915737', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001509', 'Sangram Anand', 'Tonape', 'Sangram Anand Tonape', 'sam9674@gmail.com', '9823053562', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001508', 'Alim Kutubuddin', 'Rabkavi', 'Alim Kutubuddin Rabkavi', 'alimrabkavi143@gmail.com', '9834523868', 'Basic', 'expired', 'expired', '302', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001507', 'Ishika Anil', 'Adwani', 'Ishika Anil Adwani', 'adwanishika02@gmail.com', '9370375651', 'Premium', 'active', 'active', '103', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001506', 'Parvej Nisar', 'Nadaf', 'Parvej Nisar Nadaf', 'parvejnadaf7988@gmail.com', '8624941186', 'Premium', 'active', 'active', '117', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001505', 'Aditya Sanjay', 'Koshti', 'Aditya Sanjay Koshti', 'aditykoshti0392@gmail.com', '7741038381', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001504', 'Yash Mukesh', 'Dulani', 'Yash Mukesh Dulani', 'yashdulani678@gmail.com', '9066917070', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001503', 'Akash Singh', 'Rajput', 'Akash Singh Rajput', 'cooldude.rajput16@gmail.com', '7694060063', 'Basic', 'active', 'active', '83', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001502', 'Rahul shahaji', 'Kedar', 'Rahul shahaji Kedar', 'rahulkedar1010@gmail.com', '7385211010', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001501', 'Umesh Bajrang', 'Sarpale', 'Umesh Bajrang Sarpale', 'umesh8206@gmail.com', '9960875552', 'Basic', 'active', 'active', '368', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001500', 'Ajaykumar A', 'Katageri', 'Ajaykumar A Katageri', 'Ajaykumar@gamil.com', '8904263765', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001499', 'Tanvi Vinayak', 'Mane', 'Tanvi Vinayak Mane', 'tanvimane1520@gmail.com', '8904589397', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001498', 'Sayli Shivraj', 'Shinde', 'Sayli Shivraj Shinde', 'saylij227@gmail.com', '8329931253', 'Basic', 'active', 'active', '235', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001497', 'Shivraj Mahesh', 'Shinde', 'Shivraj Mahesh Shinde', 'shivrajms2010@gmail.com', '8605259739', 'Basic', 'active', 'active', '234', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001496', 'Dev Sameer', 'Birnale', 'Dev Sameer Birnale', 'dev.birnale@gmail.com', '9370534807', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001495', 'Sanket Pramod', 'Jadhav', 'Sanket Pramod Jadhav', 'sanket9699@gmail.com', '8149401122', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001494', 'Anshika A', 'Kumari', 'Anshika A Kumari', 'anshikakumari@gmail.com', '8210577924', 'Basic', 'active', 'active', '457', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001493', 'Vikas Kanaram', 'Kumawat', 'Vikas Kanaram Kumawat', 'vikaskumawat1632@gmail.com', '8793090096', 'Basic', 'active', 'active', '198', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001492', 'Sachin S', 'Tambade', 'Sachin S Tambade', 'sachintambade83@gmail.com', '9371452137', 'Basic', 'active', 'active', '314', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001491', 'Akshay Narayan', 'Patil', 'Akshay Narayan Patil', 'patilakshay1373@gmail.com', '9370531060', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001490', 'Sohel Salim', 'Sanadi', 'Sohel Salim Sanadi', 'sohelsandi@gmail.com', '9139901718', 'Basic', 'about_to_expire', 'about_to_expire', '78', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001489', 'Sanjeevani Sachin', 'Waghmode', 'Sanjeevani Sachin Waghmode', 'muktaswghmode@gmail.com', '9423689416', 'Premium', 'active', 'active', '28', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001488', 'Samarth Sachin', 'Waghmode', 'Samarth Sachin Waghmode', 'samswaghmode406406111@gmail.com', '9421219916', 'Basic', 'active', 'active', '26', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001487', 'Trisha Sunil', 'Sawant', 'Trisha Sunil Sawant', 'trishasawant8600@gmail.com', '9673117100', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001486', 'Soham V', 'Kulkarni', 'Soham V Kulkarni', 'sohamkul92@gmail.com', '8888223336', 'Basic', 'active', 'active', '237', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001485', 'Namrata Soham', 'Kulkarni', 'Namrata Soham Kulkarni', 'namratavasagdekar@gmail.com', '9545588790', 'Basic', 'active', 'active', '236', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001484', 'Yatharth Rahul', 'Salunkhe', 'Yatharth Rahul Salunkhe', 'yatharthsalunkhe86@gmail.com', '8484922514', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001483', 'Tanishq Rahul', 'Salunkhe', 'Tanishq Rahul Salunkhe', 'tanishaqsalunkhe4444@gmail.com', '9011414444', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001482', 'Sarvesh Sanjay', 'Kadam', 'Sarvesh Sanjay Kadam', 'skadam0907@gmail.com', '9975891515', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001481', 'Khushi Bishnu', 'Ojha', 'Khushi Bishnu Ojha', 'khushiojha1905@gmail.com', '8010164722', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001480', 'Vishwajeet Parshuram', 'Patil', 'Vishwajeet Parshuram Patil', 'patilvishwajit59@gmail.com', '9595989808', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001479', 'Samruddhi Navnath', 'Bhagwat', 'Samruddhi Navnath Bhagwat', 'samruddhibhagwat2004@gmail.com', '8308399881', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001478', 'Asma Iqbal', 'Pinjari', 'Asma Iqbal Pinjari', 'pinjariaasma1987@gmail.com', '9545451437', 'Basic', 'active', 'active', '52', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001477', 'Riya Suhas', 'Minche', 'Riya Suhas Minche', 'manicheriya@gmail.com', '9322183636', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001476', 'Rudra Sanjay', 'Bawadekar', 'Rudra Sanjay Bawadekar', 'rudra9028374005@gmail.com', '9028374005', 'Basic', 'active', 'active', '485', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001475', 'Arjun Rahul', 'Malu', 'Arjun Rahul Malu', 'arjunmalu2122@gmail.com', '9284344379', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001474', 'Payal Ravindra', 'Salunke', 'Payal Ravindra Salunke', 'payurs971@gmail.com', '9356614883', 'Basic', 'active', 'active', '270', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001473', 'Asma Zakaulla', 'Tahasildar', 'Asma Zakaulla Tahasildar', 'zakaullastahasildar@gmail.com', '9900671834', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001472', 'Deepti Dattatray', 'Retharekar', 'Deepti Dattatray Retharekar', 'deepretharekar@gmail.com', '8390137711', 'Basic', 'active', 'active', '436', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001471', 'Omkar Rajendra', 'Revankar', 'Omkar Rajendra Revankar', 'omkar395@gmail.com', '9764767680', 'Basic', 'active', 'active', '450', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001470', 'Hetal Darshan', 'Bhanushali', 'Hetal Darshan Bhanushali', 'hetalbhanushali05@gmail.com', '8976167886', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001469', 'Rajvardhan Pradeep', 'Hawane', 'Rajvardhan Pradeep Hawane', 'rajhawane34@gmail.com', '9823298278', 'Basic', 'active', 'active', '363', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001468', 'Rohit Raosaheb', 'More', 'Rohit Raosaheb More', 'rohitmore3883@gmail.com', '7378578399', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001467', 'Riya Rizwan', 'Solapure', 'Riya Rizwan Solapure', 'riyasolapure11@gmail.com', '8668391129', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001466', 'Sanskrati Sandeep', 'Hawane', 'Sanskrati Sandeep Hawane', 'sanskratihawane@gmail.com', '9595191008', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001465', 'Rupesh Raosaheb', 'Kore', 'Rupesh Raosaheb Kore', 'korerupesh@gmail.com', '7875491736', 'Premium', 'active', 'active', '264', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001464', 'Onkar Pralhad', 'Deshpande', 'Onkar Pralhad Deshpande', 'onkar.deshpande24@gmail.com', '9579489577', 'Basic', 'active', 'active', '265', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001463', 'Sachin Pradip', 'Patil', 'Sachin Pradip Patil', 'sachinpatil5248@gmail.com', '8999351681', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001462', 'Shaheen Imtiyaz', 'Bijapure', 'Shaheen Imtiyaz Bijapure', 'shaheenbijapure00@gmail.com', '7796074462', 'Basic', 'active', 'active', '242', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001461', 'Tanvish Sanjay', 'Minache', 'Tanvish Sanjay Minache', 'tanvishminache@outlook.com', '8237877382', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001460', 'Akanksha Omkar', 'Jadhav', 'Akanksha Omkar Jadhav', 'aksh112233@gmail.com', '9527270007', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001459', 'Darshan Sanjay', 'Sakhare', 'Darshan Sanjay Sakhare', 'darshansakhare44@gmail.com', '9860015760', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001458', 'Riddhi Ravindra', 'Kulkarni', 'Riddhi Ravindra Kulkarni', 'riddhi3028@gmail.com', '7066831056', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001457', 'Saad Imtiyaz', 'Bijapure', 'Saad Imtiyaz Bijapure', 'bijapureimtiyaz33@gmail.com', '9021250066', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001456', 'Ayush Mukesh', 'Keshri', 'Ayush Mukesh Keshri', 'ayush.nmk@gmail.com', '9112999990', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001455', 'Priyanka Ajit', 'bhutada', 'Priyanka Ajit bhutada', 'princesspriyankabajaj@gmail.com', '9545220000', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001454', 'Sayali Sanjay', 'Patki', 'Sayali Sanjay Patki', 'patkisayali777@gmail.com', '9405554954', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001453', 'Navnath Dattatray', 'Mali', 'Navnath Dattatray Mali', 'navnathmali867@gmail.com', '9503143651', 'Basic', 'about_to_expire', 'about_to_expire', '173', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001452', 'Ranjit Ashok', 'Mali', 'Ranjit Ashok Mali', 'ranajit@gmail.com', '7083700018', 'Premium', 'active', 'active', '189', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001451', 'Akshay Harishchandra', 'Phule', 'Akshay Harishchandra Phule', 'akshayphule40@gmail.com', '8459718481', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001450', 'Avinash A', 'Kedari', 'Avinash A Kedari', 'kedari71192@gmail.com', '9573153193', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001449', 'Nikunj A', 'Kheni', 'Nikunj A Kheni', 'nikunj@gmail.com', '9376761061', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001448', 'Aditya', 'Agrawal', 'Aditya Agrawal', 'adiaaroush@gmail.com', '9904319330', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001447', 'Prathamesh Prakash', 'Chittawadgi', 'Prathamesh Prakash Chittawadgi', 'prathameshc1993@gmail.com', '7875761889', 'Basic', 'expired', 'expired', '379', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001446', 'Rahul Prakash', 'Patil', 'Rahul Prakash Patil', 'rahul@gmail.com', '8999264722', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001445', 'Dattatray Hariram', 'Babar', 'Dattatray Hariram Babar', 'datababar8087@gmail.com', '8087325023', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001444', 'Saad Chand', 'Nadaf', 'Saad Chand Nadaf', 'saadnadaf2014@gmail.com', '8806637613', 'Premium', 'active', 'active', '289', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001443', 'Krishna Mahaveerprasad', 'Malani', 'Krishna Mahaveerprasad Malani', 'malanikrishna77@gmail.com', '9168340557', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001442', 'Prithviraj R', 'Methe', 'Prithviraj R Methe', 'drprithvirajmethe@gmail.com', '7709887799', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001441', 'Mayank Haresh', 'Poptani', 'Mayank Haresh Poptani', 'mayupop212345@gmail.com', '8788064700', 'Premium', 'active', 'active', '132', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001440', 'Krish Rajesh', 'Kundnani', 'Krish Rajesh Kundnani', 'krishkundnani@gmail.com', '8669475855', 'Premium', 'active', 'active', '155', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001439', 'Koushal Kishor', 'Shah', 'Koushal Kishor Shah', 'koushalshah0299@gmail.com', '8830355330', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001438', 'Karan Vijay', 'Shah', 'Karan Vijay Shah', 'karanshah1805@gmail.com', '8830402221', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001437', 'Ana Ashokkumar', 'Patel', 'Ana Ashokkumar Patel', 'anapatel204@gmail.com', '9699006097', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001436', 'Amarnath Subhash', 'Kharade', 'Amarnath Subhash Kharade', 'amar25491@gmail.com', '9767811997', 'Basic', 'active', 'active', '371', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001435', 'Saloni Ashok', 'Bargale', 'Saloni Ashok Bargale', 'bargalesaloni@gmail.com', '9764825272', 'Basic', 'expired', 'expired', '427', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001434', 'Vishwajit Vijay', 'Londhe', 'Vishwajit Vijay Londhe', 'vishwahjitlondhe99@gmail.com', '7757854589', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001433', 'Utkarsh Suhas', 'Patil', 'Utkarsh Suhas Patil', 'patilutkarsh840@gmail.com', '9822033767', 'Basic', 'expired', 'expired', '441', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001432', 'Niraj Nitin', 'Mule', 'Niraj Nitin Mule', 'nirajmule97@gmail.com', '8668791553', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001431', 'Rushikesh Subhash', 'Kharade', 'Rushikesh Subhash Kharade', 'rushikharade143@gmail.com', '9421184143', 'Premium', 'active', 'active', '370', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001430', 'Aniket A', 'Belgave', 'Aniket A Belgave', 'aniketbelgave007@gmail.com', '8830345909', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001429', 'Aliya Ejaj', 'Magdum', 'Aliya Ejaj Magdum', 'aliya@gmail.com', '9881427386', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001428', 'Shubh Nandkumar', 'Mahajan', 'Shubh Nandkumar Mahajan', 'shubhnm777@gmail.com', '8888826541', 'Basic', 'active', 'active', '230', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001427', 'Ranjit Giddappa', 'Vadar', 'Ranjit Giddappa Vadar', 'ranjit.wce@gmail.com', '8275391691', 'Premium', 'active', 'active', '243', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001426', 'Joel Nilesh', 'Waghmare', 'Joel Nilesh Waghmare', '09joel.w@gmail.com', '7972257559', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001425', 'Ajmal', 'abdulkhader', 'Ajmal abdulkhader', 'ajmalkhader01@gmail.com', '9947255541', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001424', 'Chandra Bhushan', 'Kumar', 'Chandra Bhushan Kumar', 'chandrabhushan3593@gmail.com', '7992363869', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001423', 'Sidharth A', 'Kathuria', 'Sidharth A Kathuria', 'skathuriacbs@gmail.com', '9877471325', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001422', 'Kanaram Bholaram', 'Kumawat', 'Kanaram Bholaram Kumawat', 'kanaramk30@gmail.com', '9823825053', 'Basic', 'active', 'active', '197', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001421', 'Dipti D', 'Mulay', 'Dipti D Mulay', 'drdiptikaranjkar@gmail.com', '8149913289', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001420', 'Abhilesh Atul', 'Patil', 'Abhilesh Atul Patil', 'abhileshpatil1961@gmail.com', '7757936696', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001419', 'Purav Sujitkumar', 'Shah', 'Purav Sujitkumar Shah', 'rita04.shah@gmail.com', '8055445768', 'Premium', 'active', 'active', '269', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001418', 'Vijaykumar Balasaheb', 'Patil', 'Vijaykumar Balasaheb Patil', 'vijaykumarpatil184@gmail.com', '8788671150', 'Premium', 'active', 'active', '148', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001417', 'Sunita Vijaykumar', 'Patil', 'Sunita Vijaykumar Patil', 'vijaykumarpatil184@gmail.com', '9834714544', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001416', 'Uday Dattatray', 'Nalawade', 'Uday Dattatray Nalawade', 'udaynalawade3421@gmail.com', '9172582779', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001415', 'Rupali Abhijeet', 'Chougule', 'Rupali Abhijeet Chougule', 'rupalichougule1980@gmail.com', '9421105892', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001414', 'Faiz Samir', 'Bagnikar', 'Faiz Samir Bagnikar', 'faizbagnikar@gmail.com', '8421382840', 'Premium', 'active', 'active', '601', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001413', 'Rajvardhan Vijaykumar', 'Patil', 'Rajvardhan Vijaykumar Patil', 'rajvardhanpatil6400@gmail.com', '8275257725', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001412', 'Nimish A', 'Makkar', 'Nimish A Makkar', 'makkarnimish02@gmail.com', '8373992527', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001411', 'Rajneel Shrenik', 'Patil', 'Rajneel Shrenik Patil', 'rajneelpatil2003@gmail.com', '9637615999', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001410', 'Yash Jitendra', 'Thakur', 'Yash Jitendra Thakur', 'tyash1313@gmail.com', '9766418080', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001409', 'Sagar Chandrakant', 'Patil', 'Sagar Chandrakant Patil', 'Sagarcpatil9999@gmail.com', '9890621999', 'Premium', 'active', 'active', '72', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001408', 'Divya Sagar', 'Patil', 'Divya Sagar Patil', 'divapatil9999@gmail.com', '7210759999', 'Premium', 'active', 'active', '73', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001407', 'Rajlaxmi Anil', 'Patil', 'Rajlaxmi Anil Patil', 'rajlaxmiapatil222@gmail.com', '9112220029', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001406', 'Neha Sanjay', 'Patil', 'Neha Sanjay Patil', 'patilns108@gmali.com', '7972697685', 'Premium', 'active', 'active', '489', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001405', 'Anjali Abhay', 'Patil', 'Anjali Abhay Patil', 'anjalipatil117@gmail.com', '9373084325', 'Basic', 'active', 'active', '268', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001404', 'Priya Rajesh', 'Tamboli', 'Priya Rajesh Tamboli', 'priya.4tamboli@gmail.com', '8655663405', 'Premium', 'active', 'active', '190', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001403', 'Priyanka A', 'Nataranjan', 'Priyanka A Nataranjan', 'priyankanatranjan95@gmail.com', '9677456542', 'Premium', 'expired', 'expired', '129', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001402', 'Sukhada Shailesh', 'Wankhade', 'Sukhada Shailesh Wankhade', 'sukhada.wankhade24@gmail.com', '8806802000', 'Premium', 'active', 'active', '191', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001401', 'Pranjal Rajendra', 'Suryawanshi', 'Pranjal Rajendra Suryawanshi', 'pranjalsuryawanshi9099@gmail.com', '9404476125', 'Premium', 'active', 'active', '110', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001400', 'Sakshi Sagar', 'Mane', 'Sakshi Sagar Mane', 'manesakshi87@gmail.com', '7972550109', 'Error', 'active', 'active', '100', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001399', 'Anushree Santosh', 'Patil', 'Anushree Santosh Patil', 'anushree8649@gmail.com', '7666635341', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001398', 'Poonam Benzy', 'George', 'Poonam Benzy George', 'aartipatil12.ap@gmail.com', '9607717775', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001397', 'Akshay K', 'Umare', 'Akshay K Umare', 'axaykisher@gmail.com', '9923392965', 'Basic', 'active', 'active', '50', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001396', 'Rashmirita Akshay', 'Umare', 'Rashmirita Akshay Umare', 'kakotyr@gmail.com', '8011933618', 'Basic', 'active', 'active', '280', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001395', 'Ajinkya A', 'Salunke', 'Ajinkya A Salunke', 'ajinkya6@gmail.com', '9890536741', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001394', 'Nikhil A', 'Mehta', 'Nikhil A Mehta', 'nikhil@gmail.com', '9158711999', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001393', 'Pankaj Vilas', 'Pawar', 'Pankaj Vilas Pawar', 'pankajpawar640@gmail.com', '9049728400', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001392', 'Vikrant Santhinath', 'Shedbale', 'Vikrant Santhinath Shedbale', 'vs2013mmm@gmail.com', '9561806289', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001391', 'Jaykumar Rajendra', 'Bafna', 'Jaykumar Rajendra Bafna', 'jaibafna56@gmail.com', '7447517647', 'Basic', 'active', 'active', '165', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001390', 'Rohit Deepak', 'Patil', 'Rohit Deepak Patil', 'rohitdeepakpatil555@gmail.com', '9510579999', 'Basic', 'active', 'active', '279', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001389', 'Santosh Shamrao', 'Jadhav', 'Santosh Shamrao Jadhav', 'S.J.9595936363@gmail.com', '9595936363', 'Basic', 'active', 'active', '170', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001388', 'Siddharth Ram', 'Malu', 'Siddharth Ram Malu', 'siddharthmalu2@gmail.com', '9730911444', 'Basic', 'active', 'active', '266', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001387', 'Shreya Sushant', 'Shedsale', 'Shreya Sushant Shedsale', 'shreyaspatil171998@gmail.com', '9511797035', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001386', 'Kunal Rajaram', 'Kamble', 'Kunal Rajaram Kamble', 'kunalkamble8181@gmail.com', '8530797006', 'Basic', 'active', 'active', '111', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001385', 'Aishwarya J', 'Jha', 'Aishwarya J Jha', 'jay.ash2994@gmail.com', '7980147076', 'Basic', 'active', 'active', '178', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001384', 'Karan Sunil', 'Desai', 'Karan Sunil Desai', 'samyatitoursandtravelslllp@gmail.com', '9325371278', 'Basic', 'active', 'active', '112', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001383', 'Sushant Milind', 'Gurav', 'Sushant Milind Gurav', 'sushantmgurav2001@gmail.com', '7350587001', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001382', 'Sayali Sudarshan', 'Todkar', 'Sayali Sudarshan Todkar', 'sayalitodkar96@gmail.com', '8975032832', 'Basic', 'active', 'active', '352', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001381', 'Renu Ravindra', 'Shinde', 'Renu Ravindra Shinde', 'shinderenu2002@gmail.com', '7218887105', 'Basic', 'active', 'active', '123', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001380', 'Amit Annasaheb', 'Patil', 'Amit Annasaheb Patil', 'amitpatil88742008@gmail.com', '9322435797', 'Basic', 'active', 'active', '375', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001379', 'Ashita Amol', 'Karagir', 'Ashita Amol Karagir', 'karagirashita120@gmail.com', '9970281282', 'Basic', 'active', 'active', '69', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001378', 'Aditya Vishwanath', 'Bramhanalkar', 'Aditya Vishwanath Bramhanalkar', 'ashabramhanalkar@gmail.com', '9158371931', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001377', 'Suyash Suhaschandra', 'Kamble', 'Suyash Suhaschandra Kamble', 'suyashkamble4@gmail.com', '9579792630', 'Basic', 'in_buffer_period', 'in_buffer_period', '424', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001376', 'Nikhil Sadashiv', 'Pailwan', 'Nikhil Sadashiv Pailwan', 'canikhilpailwan@gmail.com', '9921303999', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001375', 'Atharav Sanjay', 'Bhambure', 'Atharav Sanjay Bhambure', 'atharavbhambure@gmail.com', '7020989906', 'Premium', 'active', 'active', '255', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001374', 'Shubhangi Sushant', 'Patil', 'Shubhangi Sushant Patil', 'shubhangipatil1017@gmail.com', '9545996547', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001373', 'Pratiksha A', 'Ashtekar', 'Pratiksha A Ashtekar', 'pratikshaa35@gmail.com', '8208593731', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001372', 'Bhaktee Makarand', 'Chitale', 'Bhaktee Makarand Chitale', 'bhakti.chitale@gmail.com', '9860191416', 'Basic', 'active', 'active', '224', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001371', 'Makarand Dattatray', 'Chitale', 'Makarand Dattatray Chitale', 'makrand.chitale@gmail.com', '9860191406', 'Basic', 'active', 'active', '225', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001370', 'Ajay Govind', 'Kulkarni', 'Ajay Govind Kulkarni', 'ajukulkarni1989@gmail.com', '8668322550', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001369', 'Aditya Mahesh', 'Baldawa', 'Aditya Mahesh Baldawa', 'adityabaldawa@gmail.com', '8983985787', 'Basic', 'active', 'active', '555', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001368', 'Rasika Rajendra', 'Sawant', 'Rasika Rajendra Sawant', 'rasikasawant95@gmail.com', '9096159595', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001367', 'Shreyas Rajesh', 'Wathare', 'Shreyas Rajesh Wathare', 'shreyasv745@gmail.com', '8329944923', 'Basic', 'active', 'active', '38', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001366', 'Beena Pritam', 'Dhamane', 'Beena Pritam Dhamane', 'patilbeena@gmail.com', '8208198881', 'Basic', 'active', 'active', '136', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001365', 'Yogesh Prabhakar', 'Kolap', 'Yogesh Prabhakar Kolap', 'yogesh555678@gmail.com', '8698303333', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001364', 'Vikrant Vijay', 'Gaikwad', 'Vikrant Vijay Gaikwad', 'vikrantn2n@gmail.com', '9545334340', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001363', 'Shlok Shashikant', 'Biyani', 'Shlok Shashikant Biyani', 'shlokBiyani99@gmail.com', '7822850684', 'Basic', 'active', 'active', '15', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001362', 'Sujata Sunil', 'Gaekwad', 'Sujata Sunil Gaekwad', 'sunil.bg@yahoo.com', '9049436061', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001361', 'Shrutika Dipak', 'Chougule', 'Shrutika Dipak Chougule', 'shrutika260704@gmail.com', '9860135494', 'Premium', 'active', 'active', '348', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001360', 'Sanket Shashikant', 'Hingmire', 'Sanket Shashikant Hingmire', 'sankethingmire1996@gmail.com', '8208842411', 'Basic', 'active', 'active', '24', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001359', 'Sourabh Ramesh', 'Patil', 'Sourabh Ramesh Patil', 'sourabh.giiddepatil@gmail.com', '9145242065', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001358', 'Sairaj Nagappa', 'Dhotare', 'Sairaj Nagappa Dhotare', 'saidhotare6606@gmail.com', '9322380138', 'Premium', 'active', 'active', '119', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001357', 'Rajvardhan Suresh', 'Patil', 'Rajvardhan Suresh Patil', 'rajvardhan@gmail.com', '8530803333', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001356', 'Riddhi Pravin', 'Jain', 'Riddhi Pravin Jain', 'jriddhi1301@gmail.com', '9359371035', 'Basic', 'active', 'active', '281', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001355', 'Siddharth Ashok', 'Khujat', 'Siddharth Ashok Khujat', 'Saisamarth@live.com', '9860177777', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001354', 'Soniya Mayur', 'Patange', 'Soniya Mayur Patange', 'soniya9313@gmail.com', '8624051090', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001353', 'Shridhar M', 'Bhandwale', 'Shridhar M Bhandwale', 'shridharbhandwale1700@gmail.com', '9595251700', 'Basic', 'active', 'active', '299', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001352', 'Shreya Ramsheth', 'Shete', 'Shreya Ramsheth Shete', 'aheteshreya1880@gmail.com', '7470727711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001351', 'Mamta Ramsheth', 'Shete', 'Mamta Ramsheth Shete', 'mshete1341980@gmail.com', '7049711311', 'Basic', 'active', 'active', '227', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001350', 'Harshit Rajesh', 'Madan', 'Harshit Rajesh Madan', 'harshit.madan.hm@gmail.com', '7906860360', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001349', 'Bharat Sunil', 'Nanwani', 'Bharat Sunil Nanwani', 'bharatnanwani45@gmail.com', '7498529891', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001348', 'Rupali Pruthviraj', 'Jadhav', 'Rupali Pruthviraj Jadhav', 'rupali@gmail.com', '9527363107', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001347', 'Pravin Bhupal', 'Wadkar', 'Pravin Bhupal Wadkar', 'pravinwadkar1008@gmail.com', '9422411709', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001346', 'Shreya Bharatesh', 'Rajoba', 'Shreya Bharatesh Rajoba', 'shreyaarajobaa@gmail.com', '7507596999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001345', 'Manav Manvindersingh', 'Chadha', 'Manav Manvindersingh Chadha', 'chadhamanav.singh@gmail.com', '9175715111', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001344', 'Tejas Sukumar', 'Magdum', 'Tejas Sukumar Magdum', 'magdum.tejas1008@gmail.com', '9766653939', 'Premium', 'active', 'active', '80', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001343', 'Akshay Deepak', 'Dange', 'Akshay Deepak Dange', 'akkidange14@gmail.com', '9422543454', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001342', 'Nomula Sai Prashanth A', 'Reddy', 'Nomula Sai Prashanth A Reddy', 'nomulaprashanth1@gmail.com', '6303964576', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001341', 'Farhana Maqbool', 'Syed', 'Farhana Maqbool Syed', 'fasyed111@gmail.com', '8208163219', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001340', 'Sushma Sudhakar', 'Kulkarni', 'Sushma Sudhakar Kulkarni', 'sushma.kulkarni55@gmail.com', '9823465005', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001339', 'Abhinav Nilesh', 'Mali', 'Abhinav Nilesh Mali', 'abhinavmali1234@gmail.com', '9822642772', 'Basic', 'active', 'active', '511', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001338', 'Snehal Utpal', 'Gharge', 'Snehal Utpal Gharge', 'snehu.0503@gmail.com', '9970352411', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001337', 'Sohal Rajendra', 'Mehta', 'Sohal Rajendra Mehta', 'sohalmehat@gmail.com', '8888853802', 'Basic', 'active', 'active', '304', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001336', 'Soham Sachin', 'Shah', 'Soham Sachin Shah', 'beindsohamshah@gmail.com', '8308480790', 'Basic', 'active', 'active', '34', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001335', 'Anuj Pravin', 'Shaha', 'Anuj Pravin Shaha', 'anujlovescars@gmail.com', '9673005304', 'Basic', 'active', 'active', '221', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001334', 'Yashada Sachin', 'Mithare', 'Yashada Sachin Mithare', 'yashada31.20@gmail.com', '9766929508', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001333', 'Omkar Sunil', 'Kore', 'Omkar Sunil Kore', 'iamomkarkore@gmail.com', '8668430091', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001332', 'Soumitra Arun', 'Kolap', 'Soumitra Arun Kolap', 'soumitrakolap@gmail.com', '8080135631', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001331', 'Padmakshi Subhash', 'Patil', 'Padmakshi Subhash Patil', 'padmakshisubhashpatil@gmail.com', '9067763131', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001330', 'Nilesh Shivaji', 'Kharade', 'Nilesh Shivaji Kharade', 'nilukharade@gmail.com', '9766444534', 'Basic', 'active', 'active', '252', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001329', 'Vaishnavi Vishwanath', 'Bramhanalkar', 'Vaishnavi Vishwanath Bramhanalkar', 'vaishnavibramhanalkar@gmail.com', '7263917111', 'Basic', 'about_to_expire', 'about_to_expire', '92', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001328', 'Ashutosh Sanjay', 'Patil', 'Ashutosh Sanjay Patil', 'ashutoshpatil564@gmail.com', '9325783549', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001327', 'Ishan A', 'Borgave', 'Ishan A Borgave', 'borgaveishan@gmail.com', '9049988755', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001326', 'Raju Babaso', 'Jadhav', 'Raju Babaso Jadhav', 'rajujadhav2982@gmail.com', '7020182572', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001325', 'Rishabh Hitesh', 'Shah', 'Rishabh Hitesh Shah', 'rishabhhshah2617@gmail.com', '8237758760', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001324', 'Pranita Sushil', 'Dange', 'Pranita Sushil Dange', 'pranitasankpal101@gmail.com', '9507799711', 'Basic', 'active', 'active', '528', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001323', 'Hasnain Sajjadhussain', 'Kalwani', 'Hasnain Sajjadhussain Kalwani', 'cshasnainkalwani@gmail.com', '9028428643', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001322', 'Mayur Nitin', 'Patange', 'Mayur Nitin Patange', 'Mayur9313@gmail.com', '9923494941', 'Basic', 'active', 'active', '23', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001321', 'Rudra Jayram', 'Koli', 'Rudra Jayram Koli', 'rudrajayramkoli@gmail.com', '9370400143', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001320', 'Riddhi Siddharth', 'Suthar', 'Riddhi Siddharth Suthar', 'gajjarriddhi95@gmail.com', '8849029650', 'Basic', 'expired', 'expired', '440', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001319', 'Harshwardhan Suhas', 'Babar', 'Harshwardhan Suhas Babar', 'Harshwardhanbabar7279@gmail.com', '9730797279', 'Basic', 'active', 'active', '475', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001318', 'Vaishali Anil', 'Chandrapattan', 'Dr. Vaishali Anil Chandrapattan', 'vaishalichandrapattan@gmail.com', '9890932003', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001317', 'Vivek Suresh', 'Salunkhe', 'Vivek Suresh Salunkhe', 'viveksalunkhe408@gmail.com', '9309591782', 'Basic', 'active', 'active', '276', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001316', 'Vaibhav Prakash', 'Patil', 'Vaibhav Prakash Patil', 'ar.vaibhavpatil23@gmail.com', '8329226222', 'Basic', 'active', 'active', '232', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001315', 'Bharat Sunil', 'Chawla', 'Bharat Sunil Chawla', 'bharatchawla796@gmail.com', '9922690670', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001314', 'Gauri Vaibhav', 'Mudhale', 'Gauri Vaibhav Mudhale', 'gaurimudhale2@gmail.com', '7775003233', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001313', 'Indira Sudhakar', 'Mundhe', 'Indira Sudhakar Mundhe', 'indiramundhe17@gmail.com', '9353650731', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001312', 'Ajit Balasaheb', 'Shinde', 'Ajit Balasaheb Shinde', 'me.ajitshinde420@gmail.com', '8275256447', 'Premium', 'active', 'active', '204', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001311', 'Laxmikant Chandmal', 'Zanwar', 'Laxmikant Chandmal Zanwar', 'lakshmikantjhanwar69@gmail.com', '9422407776', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001310', 'Neel Milind', 'Parikh', 'Neel Milind Parikh', 'neil907@gmail.com', '9923135735', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001309', 'Akshay Tushar', 'Chougule', 'Dr Akshay Tushar Chougule', 'akshaychougule5@gmail.com', '9421555777', 'Basic', 'active', 'active', '22', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001308', 'Shardul Anand', 'Sarda', 'Shardul Anand Sarda', 'shardulpandit@gmail.com', '9309792698', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001307', 'Ashish Chandrakant', 'Pachore', 'Ashish Chandrakant Pachore', 'ashish.pachore@gmail.com', '9699525550', 'Basic', 'active', 'active', '66', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001306', 'Tejas Balchand', 'Baldota', 'Tejas Balchand Baldota', 'tejasbaldota1204@gmail.com', '7798718611', 'Basic', 'active', 'active', '215', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001305', 'Anshuman Vinod', 'Patil', 'Anshuman Vinod Patil', 'vspatil121@gmail.com', '9960309031', 'Basic', 'active', 'active', '399', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001304', 'Ashok B', 'Patil', 'Ashok B Patil', 'askpatil@gmail.com', '9890971495', 'Basic', 'active', 'active', '82', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001303', 'Anant Vasant', 'Suryavanshi', 'Anant Vasant Suryavanshi', 'wce.anant@gmail.com', '8668982971', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001302', 'Sagar Shashikant', 'Kore', 'Sagar Shashikant Kore', 'sagarkore135@gmail.com', '7020533792', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001301', 'Dnyaneshwar Appasaheb', 'Ghodake', 'Dnyaneshwar Appasaheb Ghodake', 'dnyaneshwarghodake4@gmail.com', '9420310816', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001300', 'Arjun Yashwant', 'Jadhav', 'Arjun Yashwant Jadhav', 'jadhavarjun6363@gmail.com', '8446677788', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001299', 'Abhijeet Ashok', 'Chougule', 'Abhijeet Ashok Chougule', 'abhijeetchougule21@gmail.com', '9420212121', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001298', 'Asma Nazir', 'Fakir', 'Asma Nazir Fakir', 'khanasma468@gmail.com', '9923897497', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001297', 'Varun Hemant', 'Malu', 'Varun Hemant Malu', 'varunmalu@gmail.com', '9822015050', 'Basic', 'active', 'active', '521', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001296', 'Siddharth Shrikant', 'Malu', 'Siddharth Shrikant Malu', 'sidmalu105@gmail.com', '9130545111', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001295', 'Mayuri Nishant', 'Bhagat', 'Mayuri Nishant Bhagat', 'nehabhagat@gmail.com', '9175457107', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001294', 'Aadeelh Ikbal', 'Latif', 'Aadeelh Ikbal Latif', 'adillatif709@gmail.com', '8668726012', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001293', 'Manjushree Milind', 'Kadam', 'Manjushree Milind Kadam', 'manjushree@gmail.com', '7498325900', 'Basic', 'active', 'active', '175', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001292', 'Manoj Shankarlal', 'Mali', 'Manoj Shankarlal Mali', 'malimanoj650@gmail.com', '9096763232', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001291', 'Aksara Khadarvali', 'Nagur', 'Aksara Khadarvali Nagur', 'aksaranagur@icloud.com', '8010680299', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001290', 'Shrenik Balkrishna', 'Kumbhar', 'Shrenik Balkrishna Kumbhar', 'shrenik@gmail.com', '9370337755', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001289', 'Hriday Uday', 'Lalan', 'Hriday Uday Lalan', 'hridaylalan7@gmail.com', '8275997324', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001288', 'Rupal Uday', 'Lalan', 'Rupal Uday Lalan', 'rupalv22@yahoo.co.in', '9764554408', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001287', 'Abhijeet Ashok', 'Lendwe', 'Abhijeet Ashok Lendwe', 'drabhijeetlendwe@gmail.com', '9422604292', 'Basic', 'active', 'active', '210', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001286', 'Prasad Vivek', 'Pore', 'Prasad Vivek Pore', 'pore.prasad1990@gmail.com', '8668969514', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001285', 'Amol Dattatray', 'Karagir', 'Amol Dattatray Karagir', 'amolkaragir@gmail.com', '9975640086', 'Basic', 'active', 'active', '537', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001284', 'Saloni Tushar', 'Shah', 'Saloni Tushar Shah', 'Saloni42696@gmail.com', '9518995805', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001283', 'Nisha Aditya', 'Patil', 'Nisha Aditya Patil', 'nisheeaditya1125@gmail.com', '8629939495', 'Basic', 'active', 'active', '60', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001282', 'Aishwarya Sanatkumar', 'Pachore', 'Aishwarya Sanatkumar Pachore', 'aishwaryapachore037@gmail.com', '8830697432', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001281', 'Bhavika Manoj', 'Ahuja', 'Bhavika Manoj Ahuja', 'veenaahuja1313@gmail.com', '8208948032', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001280', 'Alok Suresh', 'Pawaskar', 'Alok Suresh Pawaskar', 'alokspawaskar@gmail.com', '7755914471', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001279', 'Snehal Sanjeeve', 'Patil', 'Snehal Sanjeeve Patil', 'patilsnehal402@gmail.com', '9970810898', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001278', 'Sneha Bhavesh', 'Agrawal', 'Sneha Bhavesh Agrawal', 'snehaagrawal@gmail.com', '8788836467', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001277', 'Shankar A', 'Kanshetti', 'Shankar A Kanshetti', 'shankarrookanshetti@gmail.com', '8830069693', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001276', 'Sachin Baban', 'Bandgar', 'Sachin Baban Bandgar', 'sachinbandgar@gmail.com', '9284777466', 'Basic', 'active', 'active', '194', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001275', 'Khushi A', 'Singh', 'Khushi A Singh', 'khushi5904@gmail.com', '9850905670', 'Basic', 'active', 'active', '474', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001274', 'Satyanarayan B', 'Jhanwar', 'Satyanarayan B Jhanwar', 'satyanarayan@godawari.com', '9372102576', 'Basic', 'expired', 'expired', '63', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001273', 'Hardik Sharad', 'Shah', 'Hardik Sharad Shah', 'hardikshah@spicemantra.com', '9823179997', 'Basic', 'about_to_expire', 'about_to_expire', '10', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001272', 'Pranjal Rajiv', 'Pawar', 'Pranjal Rajiv Pawar', 'pranjalpawar123@gmail.com', '8793194341', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001271', 'Pratik Anil', 'Chivate', 'Pratik Anil Chivate', 'pratikc07@gmail.com', '9503717078', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001270', 'Rupali Shrinivas', 'Ashtekar', 'Rupali Shrinivas Ashtekar', 'rupaashtekar@gmail.com', '9890798419', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001269', 'Shreya Amith', 'Patil', 'Shreya Amith Patil', 'a.shreyapatil@gmail.com', '7010014627', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001268', 'Prajvalant', 'Kavathekar', 'Prajvalant Kavathekar', 'Prajvalant6000@gmail.com', '8600553397', 'Basic', 'active', 'active', '333', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001267', 'Ashish Vitthal', 'Bhandare', 'Ashish Vitthal Bhandare', 'ashishbhandare555@gmail.com', '9108213129', 'Basic', 'active', 'active', '471', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001266', 'Bhavika Arun', 'Adhikari', 'Bhavika Arun Adhikari', 'bhavikaadhikari7555@gmail.com', '7218377555', 'Basic', 'expired', 'expired', '473', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001265', 'Khushi Umesh', 'Barshikar', 'Khushi Umesh Barshikar', 'khushibarshikar19@gmail.com', '9561925706', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001264', 'Vivek B', 'Jamkhande', 'Vivek B Jamkhande', 'vivekbjamkhande@gmail.com', '9561314900', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001263', 'Ruksana Sikandar', 'Tamboli', 'Ruksana Sikandar Tamboli', 'saniyatamboli2@gmail.com', '8208122676', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001262', 'Vishalshankar', 'Jagdale', 'Vishalshankar Jagdale', 'vjagdale415@gmail.com', '9922231728', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001261', 'Pranay A', 'Patil', 'Pranay A Patil', 'pranavpatil883@gmail.com', '8989433465', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001260', 'Aditya Suhas', 'Patil', 'Aditya Suhas Patil', 'aditya07patil.ap@gmail.com', '7447275440', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001259', 'Imdad Julfikar', 'Daryawardi', 'Imdad Julfikar Daryawardi', 'study.imdad@gmail.com', '9579666006', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001258', 'Shardul Mahesh', 'Dhotre', 'Shardul Mahesh Dhotre', 'sharduldhotre24@gmail.com', '9028234201', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001257', 'Apurva Atul', 'Pote', 'Apurva Atul Pote', 'apurvapote23@gmail.com', '7057734212', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001256', 'Jaspal S', 'Bhatia', 'Jaspal S Bhatia', 'bj.jaspal7171@gmail.com', '8600117171', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001255', 'Pratik Prakash', 'Kadam', 'Pratik Prakash Kadam', 'pratik_4344@gmail.com', '9657127871', 'Basic', 'about_to_expire', 'about_to_expire', '17', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001254', 'Sandeep Suryakant', 'Jadhav', 'Sandeep Suryakant Jadhav', 'sandeepjadhav2461984@reddigmail.com', '9822983949', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001253', 'Omkar Ajit', 'Patil', 'Omkar Ajit Patil', 'ompatil2136@gmail.com', '9689640907', 'Basic', 'about_to_expire', 'about_to_expire', '351', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001252', 'Kanad Shripad', 'Kolhatkar', 'Kanad Shripad Kolhatkar', 'kanadkolhatkar007@gmail.com', '9970304885', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001251', 'Parshwa Sudhir', 'Navale', 'Parshwa Sudhir Navale', 'Prashwanavale18@gmail.com', '7020030909', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001250', 'Shreetej Shantisagar', 'Khawate', 'Shreetej Shantisagar Khawate', 'shreetej17@gmail.com', '9103550369', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001249', 'Surendra Datta', 'kale', 'Surendra Datta kale', 'surendra11kale@gmail.com', '9767319494', 'Basic', 'about_to_expire', 'about_to_expire', '494', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001248', 'Reshma Tushar', 'Meshram', 'Reshma Tushar Meshram', 'reshma.g1212@gmail.com', '8308109618', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001247', 'Sameer Shashank', 'Patankar', 'Sameer Shashank Patankar', 'Sameerpatnkar92@gmail.com', '7400098987', 'Basic', 'about_to_expire', 'about_to_expire', '75', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001246', 'Rohit Umesh', 'Chougule', 'Rohit Umesh Chougule', 'rchougule150@gmail.com', '8698857515', 'Basic', 'about_to_expire', 'about_to_expire', '62', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001245', 'Irfan Hussain', 'Bepari', 'Irfan Hussain Bepari', 'irfanbepari9993@gmail.com', '9921432000', 'Basic', 'about_to_expire', 'about_to_expire', '118', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001244', 'Atharv Sachin', 'Patil', 'Atharv Sachin Patil', 'atharvsachinpatil@gmail.com', '9579804812', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001243', 'Pratik Sunil', 'Nandre', 'Pratik Sunil Nandre', 'pratiknandre@gmail.com', '7420901999', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001242', 'Chirag A', 'Deshmukh', 'Chirag A Deshmukh', 'chirag@gmail.com', '9881888199', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001241', 'Sanket S', 'Chudmunge', 'Sanket S Chudmunge', 'sanketchudmunge50@gmail.com', '9881800061', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001240', 'Tushar Sanjay', 'Meshram', 'Tushar Sanjay Meshram', 'tm200143@gmail.com', '8329055498', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001239', 'Mahesh Bhagwan', 'Mandle', 'Mahesh Bhagwan Mandle', 'mahesh.mandle26@gmail.com', '8446589894', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001238', 'Kaiser J', 'Dabir', 'Kaiser J Dabir', 'kdking9999@gmail.com', '9404366247', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001237', 'Komal Naresh', 'Sonavane', 'Komal Naresh Sonavane', 'komal6999@gmail.com', '9405446677', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001236', 'Pratik Namdev', 'Jadhav', 'Pratik Namdev Jadhav', 'pratiknjadhav0809@gmail.com', '9272071048', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001235', 'Sunita Avinash', 'suryawanshi', 'Sunita Avinash suryawanshi', 'sunitasuryawanshi@gmail.com', '9890982598', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001234', 'Sanjivani Abhyuday', 'Phadnis', 'Sanjivani Abhyuday Phadnis', 'sanjivani.phadnis@gmail.com', '7972160114', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001233', 'Ashitosh Ajit', 'Wandare', 'Ashitosh Ajit Wandare', 'amitwandare151@gmail.com', '9356790072', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001232', 'Pankaj A', 'Kulkarni', 'Pankaj A Kulkarni', 'kulkarnipakaj@gmail.com', '9823508059', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001231', 'Jitesh Jivandhar', 'Patil', 'Jitesh Jivandhar Patil', 'jiteshpatil.0909@gmail.com', '9595940909', 'Basic', 'in_buffer_period', 'in_buffer_period', '353', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001230', 'Al - Azam Salim', 'Jamadar', 'Al - Azam Salim Jamadar', 'erjamadarazam97@gmail.com', '9503444553', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001229', 'Vishvajeet Subhash', 'Sawant', 'Vishvajeet Subhash Sawant', 'vishvajeetsawant53@gmail.com', '9359009954', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001228', 'Vivek Baliram', 'Waghachavare', 'Vivek Baliram Waghachavare', 'triporbust@gmail.com', '8830483862', 'Basic', 'active', 'active', '538', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001227', 'Sammed Rahul', 'Chamakle', 'Sammed Rahul Chamakle', 'sammedchamkale511@gmail.com', '8208182008', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001226', 'Vazim Musa', 'Golandaj', 'Vazim Musa Golandaj', 'goldvazim@gmail.com', '8883355501', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001225', 'Neal Mahesh', 'Rankhambale', 'Neal Mahesh Rankhambale', 'neal2455@gmail.com', '8767034262', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001224', 'Sharad Subhash', 'Sagare', 'Sharad Subhash Sagare', 'sharad@gmail.com', '9405585530', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001223', 'Radhika Rahul', 'Patil', 'Radhika Rahul Patil', 'radhika.pawar1202@gmail.com', '9970390215', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001222', 'Ram Sahebrao', 'Deshmukh', 'Ram Sahebrao Deshmukh', 'dsrshimahadeo25@gmail.com', '9421822267', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001221', 'Yash Chinmay', 'Gandhi', 'Yash Chinmay Gandhi', 'yashgandhi99@gmail.com', '8408805124', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001220', 'Mohammed Saboor Ashfaq', 'Sharif', 'Mohammed Saboor Ashfaq Sharif', 'saboorsharif010@gmail.com', '7620830544', 'Basic', 'expired', 'expired', '271', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001219', 'Mustaqeen Maksun', 'Kidia', 'Mustaqeen Maksun Kidia', 'musukidiya4@gmail.com', '9921052118', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001218', 'Arkan A', 'Kachhi', 'Arkan A Kachhi', 'arkankacchi16@gmail.com', '9730340337', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001217', 'Amit Sudhir', 'Shintre', 'Amit Sudhir Shintre', 'amitshintre@icai.org', '9970280187', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001216', 'Ruchita Ramesh', 'Jain', 'Ruchita Ramesh Jain', 'jainruchita097@gmail.com', '6355071629', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001215', 'Sourabh Sanjay', 'Shitole', 'Sourabh Sanjay Shitole', 'sourabhshitole533@gmail.com', '9021518083', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001214', 'Sarika Shashikant', 'Salunkhe', 'Sarika Shashikant Salunkhe', 'sarikashashikant2601@gmail.com', '9423872601', 'Basic', 'expired', 'expired', '96', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001213', 'Himali Vijay', 'Patil', 'Himali Vijay Patil', 'hvp27399@gmail.com', '9309064788', 'Basic', 'expired', 'expired', '488', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001212', 'Vardhaman Jaypal', 'Avadhut', 'Vardhaman Jaypal Avadhut', 'veer3052011@gmail.com', '9552313233', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001211', 'Nitin Ajit', 'Khawate', 'Nitin Ajit Khawate', 'nitinkhawate@gmail.com', '9423723333', 'Basic', 'expired', 'expired', '318', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001210', 'Subhash Bhujgonda', 'Patil', 'Subhash Bhujgonda Patil', 'subhashpatil2009@gmail.com', '9607473939', 'Error', 'active', 'active', '539', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001209', 'Swati Sachin', 'Gavade', 'Swati Sachin Gavade', 'swatiwaghmode147@gmail.com', '9284152842', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001208', 'Sachin Rajaram', 'Gavade', 'Sachin Rajaram Gavade', 'drsachingavade20@gmail.com', '9119411027', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001207', 'Chandrakant Madhukar', 'Pawar', 'Chandrakant Madhukar Pawar', 'cpawar914@gmail.com', '9552528962', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001206', 'Akshar Vipul', 'Shah', 'Akshar Vipul Shah', 'aksharshah12345@gmail.com', '9075030528', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001205', 'Isha Piyush', 'Jain', 'Isha Piyush Jain', 'samaniisha16@gmail.com', '7083607898', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001204', 'Supriya Rahul', 'Chavan', 'Supriya Rahul Chavan', 'supriya@gmail.com', '9595997446', 'Error', 'active', 'active', '98', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001203', 'Rama Shantanu', 'Kulkarni', 'Rama Shantanu Kulkarni', 'ramapathak04@gmail.com', '7798238263', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001202', 'Ujwala Rajendra', 'More', 'Ujwala Rajendra More', 'ujwalamore@gmail.com', '9420391130', 'Error', 'active', 'active', '99', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001201', 'Snehal Prashant', 'Zanwar', 'Snehal Prashant Zanwar', 'zanwar783@gmail.com', '9423873305', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001200', 'Rahul Omprakash', 'Malu', 'Rahul Omprakash Malu', 'arjunmalu21thor@gmail.com', '9850154555', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001199', 'Priya Rahul', 'Malu', 'Priya Rahul Malu', 'priyamalu19@gmail.com', '9850254555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001198', 'Faizan Suraj', 'Mulani', 'Faizan Suraj Mulani', 'faizanmulani123@gmail.com', '8767122126', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001197', 'Aditya Uday', 'Potdar', 'Aditya Uday Potdar', 'adityalife80@gmail.com', '9921139141', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001196', 'Jairam Tryambak', 'Wakharde', 'Jairam Tryambak Wakharde', 'jairam.w@gmail.com', '9028418059', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001195', 'Yashraj Sanjay', 'Kharade', 'Yashraj Sanjay Kharade', 'yashkharade12@gmail.com', '8308338900', 'Basic', 'expired', 'expired', '295', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001194', 'Anand Baban', 'Jagdhane', 'Anand Baban Jagdhane', 'anandjagdhane2@gmail.com', '9370034818', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001193', 'Dhananjay deepak', 'Jadhav', 'Dhananjay deepak Jadhav', 'dhanvdj11@gmail.com', '8668811485', 'Basic', 'active', 'active', '310', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001192', 'Pranav Chandrakant', 'Ghunke', 'Pranav Chandrakant Ghunke', 'panyaghunkee@gmail.com', '9551959090', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001191', 'Karan Sham', 'Sathe', 'Karan Sham Sathe', 'sathekaran592@gmail.com', '8379970876', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001190', 'Suyash Satyen', 'Kandi', 'Suyash Satyen Kandi', 'suyashKandi@gmail.com', '9403334319', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001189', 'Mousami Harshavardhan', 'Malu', 'Mousami Harshavardhan Malu', 'mousamjajoo@gmail.com', '9765151536', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001188', 'Harshvardhan Madhusudan', 'Malu', 'Harshvardhan Madhusudan Malu', 'malu.harshvardhan@gmail.com', '9765153030', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001187', 'Aarya Surendra', 'Patil', 'Aarya Surendra Patil', 'aaryapatil172@gmail.com', '9423459681', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001186', 'Rushikesh Yuvraj', 'Khatke', 'Rushikesh Yuvraj Khatke', 'rushikhatke123@gmail.com', '9145620641', 'Basic', 'expired', 'expired', '74', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001185', 'Aman Ismail', 'Daryawardi', 'Aman Ismail Daryawardi', 'amandaryawardi@gmail.com', '8087121457', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001184', 'Aradhya Abhay', 'Patil', 'Aradhya Abhay Patil', 'aradhyapatil12@gmail.com', '9511781557', 'Basic', 'active', 'active', '267', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001183', 'Saranya', 'Thota', 'Saranya Thota', 'saranyathota21@gmail.com', '8010186673', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001182', 'Vijayalaxmi Yuvraj', 'Patil', 'Vijayalaxmi Yuvraj Patil', 'vijayalaxmipatil415@gmail.com', '7276675535', 'Premium', 'active', 'active', '135', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001180', 'Nandan Laxmikant', 'Jhawar', 'Nandan Laxmikant Jhawar', 'nandan041@gmail.com', '9112166078', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001179', 'Mahesh A', 'Jadhav', 'Mahesh A Jadhav', 'idrmahesh@gmail.com', '9890989843', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001178', 'Kavya', 'Saxena', 'Kavya Saxena', 'saxenakavya15@gmail.com', '9516989006', 'Basic', 'active', 'active', '115', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001177', 'Vishal Kamlesh', 'Jethani', 'Vishal Kamlesh Jethani', 'vishaljethani99@gmail.com', '9022190459', 'Basic', 'expired', 'expired', '109', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001176', 'Sachin Dinkar', 'Patil', 'Sachin Dinkar Patil', 'sachinsmart17@yahoo.co.in', '9326164500', 'Error', 'active', 'active', '76', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001175', 'Nimish K', 'Bhadekar', 'Nimish K Bhadekar', 'nimishbhadekar1998@gmail.com', '9595803303', 'Basic', 'expired', 'expired', '504', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001174', 'Nisha Vijay', 'Mali', 'Nisha Vijay Mali', 'nishamali@gmail.com', '7507841555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001173', 'Varad Arun', 'Ghatage', 'Varad Arun Ghatage', 'varad@gmail.com', '9011441381', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001172', 'Ojasi M', 'Kulkarni', 'Ojasi M Kulkarni', 'ojasikulkarni05@gmail.com', '7249141012', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001171', 'Rohan Vishnukant', 'Jhanwar', 'Rohan Vishnukant Jhanwar', 'rohanjhawar93@gmail.com', '9403943476', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001170', 'Kinjal P', 'Bhosale', 'Kinjal P Bhosale', 'kinjalbosale1988@gamil.com', '8080158096', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001169', 'Nufrique Suleman', 'Mestri', 'Nufrique Suleman Mestri', 'nufriquemestri@gmail.com', '8485861081', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001168', 'Shahensha A', 'Mestri', 'Shahensha A Mestri', 'shahenshamesti1981@gmail.com', '9960880088', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001167', 'Yogesh Balasaheb', 'Jadhav', 'Yogesh Balasaheb Jadhav', 'jadhavrohit999@gmail.com', '7083570440', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001166', 'Anantkumar Babasaheb', 'Parit', 'Anantkumar Babasaheb Parit', 'a.kumar2991@gmail.com', '7057858579', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001165', 'Mubin', 'Kadlaskar', 'Mubin Kadlaskar', 'mkadlaskarmk@gmail.com', '8975856968', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001164', 'Abhishek Mangesh', 'Jedhe', 'Abhishek Mangesh Jedhe', 'jedheabhishek.aj@gamil.com', '9673839364', 'Basic', 'expired', 'expired', '374', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001163', 'Utkarsh Sunil', 'Sood', 'Utkarsh Sunil Sood', 'usood0204@gmail.com', '7249210029', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001162', 'Modak R', 'Naik', 'Modak R Naik', 'Modaknaik@gmail.com', '9545971111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001161', 'Vimala', 'M', 'Vimala M', 'vimalam@gmaill.com', '6382737233', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001160', 'Rajesh Mahaveer', 'Magdum', 'Rajesh Mahaveer Magdum', 'rajeshmagdum110@gmail.com', '9822111889', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001159', 'Sankalp Suneel', 'Pandit', 'Sankalp Suneel Pandit', 'gamer.sankalp@gmail.com', '9373558987', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001158', 'Chitratai Avinash', 'Shinde', 'Chitratai Avinash Shinde', '1731978cashinde@gmail.com', '8788735034', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001157', 'Harshala Vishnu', 'Jadhav', 'Harshala Vishnu Jadhav', 'harshalaj2@gmail.com', '9284244744', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001156', 'Prathmesh Vilas', 'Mulik', 'Prathmesh Vilas Mulik', 'mulikprathmesh92@gmail.com', '7028966166', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001155', 'Abhinandan Devgonda', 'Patil', 'Abhinandan Devgonda Patil', 'abhi4333@gmail.com', '9922111108', 'Premium', 'active', 'active', '233', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001154', 'Nishant Prafulla', 'Sankpal', 'Nishant Prafulla Sankpal', 'nishantnsanusal10@gmail.com', '9373666533', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001153', 'Amith Dhondiram', 'Patil', 'Amith Dhondiram Patil', 'amith002@gmail.com', '7507404015', 'Error', 'active', 'active', '42', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001152', 'Shrey kirtibhai', 'Patel', 'Shrey kirtibhai Patel', 'shreypatelthebest@gmail.com', '8238385085', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001151', 'Shafika zakir', 'Mirajkar', 'Shafika zakir Mirajkar', 'shafikamirajkar033@gmail.com', '9373805250', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001150', 'Faruk abdulhafiz', 'Shaikh', 'Faruk abdulhafiz Shaikh', 'farukshaikh84376@gmail.com', '8468863600', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001149', 'Avdhut Balasaheb', 'Jadhav', 'Avdhut Balasaheb Jadhav', 'jadhavab547@gmail.com', '7769004028', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001148', 'Sanjay Ashokrao', 'Kadam', 'Sanjay Ashokrao Kadam', 'skadam25@gmail.com', '9372891515', 'Basic', 'active', 'active', '46', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001147', 'Sunil Babanrao', 'Chavan', 'Sunil Babanrao Chavan', 'sunilchavan039@gmail.com', '9767178007', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001146', 'Shardul Shekhar', 'Chavan', 'Shardul Shekhar Chavan', 'shardul8558@gmail.com', '7972238898', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001145', 'Akshay Jitendra', 'Kolap', 'Akshay Jitendra Kolap', 'akshaykolap001@gmail.com', '9096048193', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001144', 'Sahil', 'Tebhala', 'Sahil Tebhala', 'sahiltebhala54@gmail.com', '9881723005', 'Error', 'active', 'active', '219', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001143', 'Mustak Asif', 'Marfani', 'Mustak Asif Marfani', 'mmarfani6@gmail.com', '9145711711', 'Premium', 'active', 'active', '21', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001142', 'Imran Adam', 'Pathan', 'Imran Adam Pathan', 'imrananna111@gmail.com', '7522991999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001141', 'Sammed Ajit', 'Patil', 'Sammed Ajit Patil', 'sammedpatil.360@gmail.com', '7387619474', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001140', 'Tousif Sikandar', 'Jamadar', 'Tousif Sikandar Jamadar', 'tousifjamadar29@gmail.com', '8888632700', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001139', 'ArifAli SadirAli', 'Husin', 'ArifAli SadirAli Husin', 'arifkhan58110@icloud.com', '9764775286', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001138', 'Rajdeep Dineshkumar', 'Vachhani', 'Rajdeep Dineshkumar Vachhani', 'rajvechhani77@gmail.com', '7016432249', 'Basic', 'expired', 'expired', '459', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001137', 'Prasad Pradeep', 'Hittinhalli', 'Prasad Pradeep Hittinhalli', 'prasadhittinhalli@gmail.com', '8762350302', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001136', 'Pratiksha Abhijeet', 'Kininge', 'Pratiksha Abhijeet Kininge', 'kiningepratiksha@gmail.com', '9175196232', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001135', 'Rohit Ravaso', 'Mokashi', 'Rohit Ravaso Mokashi', 'rohitmokashi94@gmail.com', '9420452625', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001134', 'Vedant Hemant', 'Dodiya', 'Vedant Hemant Dodiya', 'vedantdodiya23@gmail.com', '7507542020', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001133', 'Ashutosh Mahesh', 'Bajaj', 'Ashutosh Mahesh Bajaj', 'ashutoshbajaj@gmail.com', '9767247679', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001132', 'Shreya Vedant', 'Dodiya', 'Shreya Vedant Dodiya', 'shreyamantri851@gmail.com', '8806622233', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001131', 'Vishwesh Umesh', 'Kumbhar', 'Vishwesh Umesh Kumbhar', 'snehakumbhar5011@gmail.com', '8208907514', 'Error', 'active', 'active', '183', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001130', 'Avadhut Prakash', 'Desai', 'Avadhut Prakash Desai', 'desaiavadhut1620@gmail.com', '9923864707', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001129', 'Sakshi Ramesh', 'Kumbhar', 'Sakshi Ramesh Kumbhar', 'srkumbhar2011@gmail.com', '9359403827', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001128', 'Samarth Suhas', 'Majati', 'Samarth Suhas Majati', 'samarthmajati007@gmail.com', '9146716252', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001127', 'Venkatesh Appasaheb', 'Kumbhar', 'Venkatesh Appasaheb Kumbhar', 'venkateshkumbhar82@gmail.com', '8329441083', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001126', 'Pankaj Bhagwan', 'Sarode', 'Pankaj Bhagwan Sarode', 'pankajsarode2082@gmail.com', '8007607979', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001125', 'Fiza Zakir', 'mirajkar', 'Fiza Zakir mirajkar', 'fizamirajkar0134@gmail.com', '8788416192', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001124', 'Praveen Champalal', 'Jain', 'Praveen Champalal Jain', 'info@nnplsangli.com', '9822724777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001123', 'Rachana Hardik', 'Shah', 'Rachana Hardik Shah', 'rachanashah@spicemantra.com', '9767893117', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001122', 'Vaibhav Bharma', 'Kolekar', 'Vaibhav Bharma Kolekar', 'vaibhavkolekar100@gmail.com', '7774997256', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001121', 'Aishwarya Pratik', 'Patil', 'Aishwarya Pratik Patil', 'p.harshwardhan24@gmail.com', '9730593333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001120', 'Akash Annappa', 'Halundi', 'Akash Annappa Halundi', 'ahalundi.ah@gmail.com', '9403403434', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001119', 'Shripad M', 'Kolhatkar', 'Shripad M Kolhatkar', 'shripad.kolhatkar@gmail.com', '9011056551', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001118', 'Harshwardhan Pratik', 'Patil', 'Harshwardhan Pratik Patil', 'p.harshwardhanpatil@gmail.com', '7350253333', 'Basic', 'expired', 'expired', '14', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001117', 'Vedant Mahesh', 'Mohite', 'Vedant Mahesh Mohite', 'vedant.m.m8000@gmail.com', '7517620060', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001116', 'Sneha Amit', 'Marathe', 'Sneha Amit Marathe', 'sneha@gmail.com', '9890882006', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001115', 'Sheetal A', 'Desai', 'Sheetal A Desai', 'sheetald121@gmail.com', '7030693999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001114', 'Sakshi Anil', 'Tiwale', 'Sakshi Anil Tiwale', 'tiwalesakshi04@gmail.com', '7822863617', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001113', 'Niranjan Prakash', 'shirguppe', 'Niranjan Prakash shirguppe', 'niranjanshirguppe@gmail.com', '7744882205', 'Basic', 'active', 'active', '367', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001112', 'Vedant Mahendra', 'Narvekar', 'Vedant Mahendra Narvekar', 'vedantnarvekar@gmail.com', '7276934599', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001111', 'Fahaad Kayyum', 'Patwegar', 'Fahaad Kayyum Patwegar', 'patwegarfahaad10@gmail.com', '8956781303', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001110', 'Shreeya Rohit', 'Phadke', 'Shreeya Rohit Phadke', 'shreeyamali.97@gmail.com', '9511647469', 'Basic', 'active', 'active', '200', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001109', 'Abhijit Ashok', 'Phalle', 'Abhijit Ashok Phalle', 'abhijitphalle@gmail.com', '7387920711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001108', 'Adesh Sanjay', 'Gaikwad', 'Adesh Sanjay Gaikwad', 'adesh.gaikwad27@gmail.com', '7020423834', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001107', 'Alish Devidas', 'Pawar', 'Alish Devidas Pawar', 'thealishpawar@gmail.com', '9503030858', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001106', 'Ritesh Mohan', 'Agrawal', 'Ritesh Mohan Agrawal', 'riteshagrawal18@gmail.com', '9960623003', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001105', 'Tanuja Toufik', 'Inamdar', 'Tanuja Toufik Inamdar', 'toufikinamdar27@gmail.com', '9595644860', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001104', 'Annapurna Vinay', 'Arawattigi', 'Annapurna Vinay Arawattigi', 'annuarawattigi@gmail.com', '9325402002', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001103', 'Runal Pratap', 'Disale', 'Runal Pratap Disale', 'runaldisale0609@gmail.com', '9511619884', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001102', 'Prasad Nanasaheb', 'Gajare', 'Prasad Nanasaheb Gajare', 'gajareprasad4@gmail.com', '9405874762', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001101', 'Anuja Rohik', 'Gaikwad', 'Anuja Rohik Gaikwad', 'anujaGaikwad216@gmail.com', '7387371171', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001100', 'Vaishnavi Pandit', 'Yadav', 'Vaishnavi Pandit Yadav', '31vaishnaviyh@gmail.com', '7666460733', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001099', 'Rahul Mahadev', 'Dhope-Patil', 'Rahul Mahadev Dhope-Patil', 'rahuldhope2025@gmail.com', '9890749179', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001098', 'Akhilesh Vijay', 'Padiyar', 'Akhilesh Vijay Padiyar', 'akhileshpadiyar1760@gmail.com', '8055992040', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001097', 'Deepa Sameer', 'Birnale', 'Deepa Sameer Birnale', 'birnaledeepa78@gmail.com', '9890443030', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001096', 'Hemlata Mahendra', 'Narvekar', 'Hemlata Mahendra Narvekar', 'hemlata@gmail.com', '7304033021', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001095', 'Aryan Jagdish', 'Trivedi', 'Aryan Jagdish Trivedi', 'aryantrivedi61355@gmail.com', '7620001812', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001094', 'Ashish Brijmohan', 'Gupta', 'Ashish Brijmohan Gupta', 'guptaashishwork@gmail.com', '7517001799', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001093', 'Yogesh BhupalJamdade', '', 'Yogesh BhupalJamdade', 'yogeshjamdade@gmail.com', '9370087150', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001092', 'Ashish L', 'Sanap', 'Ashish L Sanap', 'aashishsanap@gmail.com', '7218401178', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001091', 'Shantesh Annappa', 'Parit', 'Shantesh Annappa Parit', 'santoshparit5@gmail.com', '8421772002', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001090', 'Gopi', 'Kadne', 'Gopi Kadne', 'Goopi143@gmail.com', '9766666020', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001089', 'Sushant Sadashiv', 'Bhurke', 'Sushant Sadashiv Bhurke', 'bhurke.sushant@gmail.com', '9970255266', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001088', 'Vedant Prakash', 'Saymote', 'Vedant Prakash Saymote', 'vedantsaymote123@gmail.com', '9309875356', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001087', 'Rohit Rohidas', 'Barne', 'Rohit Rohidas Barne', 'rohitbarne@gmail.com', '9767065047', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001086', 'Saurabh', 'Singh', 'Saurabh Singh', 'doctersaurabh@outlook.com', '8805869223', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001085', 'Rushikesh Dhuloba', 'Kale', 'Rushikesh Dhuloba Kale', 'rushikeshkale5563@gmail.com', '9049314217', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001084', 'Ritesh', 'Patil', 'Ritesh Patil', 'riteshpatil@gmail.com', '9325236273', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001083', 'Raju Dashrath', 'Jadhav', 'Raju Dashrath Jadhav', 'rbhaujadhav@gmail.com', '8766851536', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001082', 'Samruddhi', 'Divekar', 'Samruddhi Divekar', 'divekar28samruddhi@gmail.com', '8104649954', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001081', 'Sanjay K', 'Gurav', 'Sanjay K Gurav', 'mailme.sanjaygurav@gmail.com', '9595775757', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001080', 'Aditya Abhay', 'Mirajkar', 'Aditya Abhay Mirajkar', 'adityamirajkar@gmail.com', '9356876893', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001079', 'FarhanFiroj', 'Kanwade', 'FarhanFiroj Kanwade', 'legendfarhan47@gmail.com', '9356125811', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001078', 'Sneha Prafulla', 'Tarlekar', 'Sneha Prafulla Tarlekar', 'snehatar@gmail.com', '8275029355', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001077', 'Shubham Jethmal', 'Jain', 'Shubham Jethmal Jain', 'mjshubhamjain1393@gmail.com', '9302048071', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001076', 'Abhimanyu Vinod', 'Lonari', 'Abhimanyu Vinod Lonari', 'abhimanyu@gmail.com', '9172641551', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001075', 'Shrreyan T', 'Barde', 'Shrreyan TBarde', 'shrreyan@gmail.com', '9423562931', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001074', 'Milind Vasantrao', 'Mane', 'Milind VasantraoMane', 'milindmane777@gmail.com', '8329954264', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001073', 'Padmaraj Ravikiran', 'Pachore', 'Padmaraj Ravikiran Pachore', 'padmarajpachore337@gmail.com', '7385361082', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001072', 'Mayuri Milind', 'Choudhari', 'Mayuri Milind Choudhari', 'mayurichoudhari30@gmail.com', '7776066958', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001071', 'YatinBhalchandra', 'Ponkshe', 'YatinBhalchandra Ponkshe', 'yatinponkshe007@gmail.com', '7083591437', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001070', 'Vinit Shrikant', 'Patil', 'Vinit Shrikant Patil', 'vinit.7897@gmail.com', '9529766003', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001069', 'Deepak Shivaji', 'Bhandwalkar', 'Deepak Shivaji Bhandwalkar', 'deepak@gmail.com', '9518320961', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001068', 'Asawari Alok', 'Pawaskar', 'Asawari Alok Pawaskar', 'asawarialok@gmail.com', '7755914371', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001067', 'Arshad Zakirhussain', 'Shaikh', 'Arshad Zakirhussain Shaikh', 'arshadera@gmail.com', '8080006906', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001066', 'YehshhAajjay', 'Sunkay', 'YehshhAajjay Sunkay', 'yehshh.sunkay@gmail.com', '9579267831', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001065', 'Pallavi Sushant', 'Patil', 'Pallavi Sushant Patil', 'pallavi7777@gmail.com', '8551920253', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001064', 'Pooja Sanjay', 'Patil', 'Pooja Sanjay Patil', 'pooja.p.7176@gmail.com', '7722087176', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001063', 'Manish p', 'Chauhan', 'Manish p Chauhan', 'manishpchavan@gmail.com', '9225823023', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001062', 'Manish P', 'Shah', 'Manish P Shah', 'kavyashah121414@gmail.com', '8140180971', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001061', 'Pruthviraj Mahesh', 'Patil', 'Pruthviraj Mahesh Patil', 'pruthviraj9090patil@gmail.com', '8600080480', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001060', 'KrishnarajSatish', 'Navandhar', 'KrishnarajSatish Navandhar', 'krishnanawandhar.kn@gmail.com', '7020400415', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001059', 'Shweta A', 'Nayak', 'Shweta A Nayak', 'hemantnayak1992@gmail.com', '8104587546', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001058', 'Shreyas Padmakumar', 'Upadhye', 'Shreyas Padmakumar Upadhye', 'shreyasupadhye9999@gmail.com', '9730217169', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001057', 'Ketan Annasaheb', 'Khokale', 'Ketan Annasaheb Khokale', 'khokalek@yahoo.com', '9421175555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001056', 'RutikSunil', 'Patil', 'RutikSunil Patil', 'patilrutik69@gmail.com', '9689786064', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001055', 'Bhaskar Prakash', 'Patil', 'Bhaskar Prakash Patil', 'bhaskar.patil2010@gmail.com', '7248967548', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001054', 'Ajay Eknath', 'Chavan', 'Ajay Eknath Chavan', 'ajaychavansarkar@gmail.com', '8483940011', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001053', 'Alnaseer Mohammadshafi', 'Mirza', 'Alnaseer Mohammadshafi Mirza', 'ammiirza2001@gmail.com', '9422042084', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001052', 'Arbaz Alnaseer', 'Mirza', 'Arbaz Alnaseer Mirza', 'arbazmirza9698@gmail.com', '9960609866', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001051', 'NupurUmesh', 'Sawant', 'NupurUmesh Sawant', 'nupursawant2204@gmail.com', '8767622648', 'Error', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001050', 'Ramkishan', 'Sukhwal', 'Ramkishan Sukhwal', 'ramkishansukhwal@gmail.com', '8769819763', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001049', 'Anirudh Somnath', 'shete', 'Anirudh Somnath shete', 'annirudh09@gmail.com', '9890914980', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001048', 'Suraj Narayan', 'Pukale', 'Suraj Narayan Pukale', 'surajpukale10@gmail.com', '7261913850', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001047', 'Hussain (Iqlas) Zakirhusain', 'Patait', 'Hussain (Iqlas) Zakirhusain Patait', 'iqlaspatait@gmail.com', '9175032020', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001046', 'Deepayan', 'Pal', 'Deepayan Pal', 'dpdesign93@gmail.com', '8981094315', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001045', 'Bhavana Sandip', 'Kothari', 'Bhavana Sandip Kothari', 'bhavanask14@gmail.com', '9307443401', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001044', 'Firoj Balechand', 'Valandkar', 'Firoj Balechand Valandkar', '06firojv@gmail.com', '9766212757', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001043', 'MohsinBashir', 'Landage', 'MohsinBashirLandage', 'mohsinlandage69@gmail.com', '9637871999', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001042', 'Imtiyaz Ilahi', 'Tamboli', 'Imtiyaz Ilahi Tamboli', 'imtiyajtamboli999@gmail.com', '9270777711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001041', 'Nihar Sandip', 'Soley', 'Nihar Sandip Soley', 'niharsoley@gmail.com', '9890150865', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001040', 'VivekSanjay', 'Vatharkar', 'VivekSanjay Vatharkar', 'vyankv1991@gmail.com', '9730366994', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001039', 'Vinod S', 'Patil', 'Vinod S Patil', 'vspatil21@gmail.com', '9833821913', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001038', 'Santosh Laxaman', 'Badache', 'Santosh Laxaman Badache', 'badache7784@gmail.com', '7038533533', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001037', 'Aishwarya Shankar', 'Suryawanshi', 'Aishwarya Shankar Suryawanshi', 'aishwaryasuryawanshi1211@gmail.com', '7020021271', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001036', 'Sirajuddin Nijamuddin', 'Khan', 'Sirajuddin Nijamuddin Khan', 'sirajkhan2323786@gmail.com', '7385972708', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001035', 'Amitkumar Arvind', 'Patil', 'Amitkumar Arvind Patil', 'kadamba.amit@gmail.com', '9405864546', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001034', 'Gitanjali Lalitkumar', 'Dabade', 'Gitanjali Lalitkumar Dabade', 'geetanjalidabade@gmail.com', '9545040279', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001033', 'Vaibhav Sadashiv', 'Lokhande', 'Vaibhav Sadashiv Lokhande', 'filmmakervaibhav@gmail.com', '8888948297', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001032', 'Sankalp Jitendra', 'Kolase', 'Sankalp Jitendra Kolase', 'sankalp.kolase15@gmail.com', '9309992581', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001031', 'Pramod Shivaji', 'Vibhute', 'Pramod Shivaji Vibhute', 'vibhutepramod5656@gmail.com', '7507598100', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001030', 'Neel Vardhaman', 'Bhagate', 'Neel Vardhaman Bhagate', 'neelbhagate11@gmail.com', '8530162216', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001029', 'Pooja', 'Chavan', 'Pooja Chavan', 'pooja9597@gmail.com', '7248967602', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001028', 'Dheeraj Hanumant', 'Patil', 'Dheeraj Hanumant Patil', 'dheerajpatil162@gmail.com', '8308801507', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001027', 'Vishagh', 'Nair', 'Vishagh Nair', 'vishaghnair@gmail.com', '7483835025', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001026', 'Megha Ravindra', 'Koli', 'Megha Ravindra Koli', 'megha.joshi1983@gmail.com', '7020389330', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001025', 'Niharika Ruchir', 'Patil', 'Niharika Ruchir Patil', 'niharikajakanur4n@gmail.com', '9482455447', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001024', 'Pratik Kakaso', 'Rajmane', 'Pratik Kakaso Rajmane', 'pratikrajmane9393@gmail.com', '9011372362', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001023', 'Vedika Yuvraj', 'Bavadekar', 'Vedika Yuvraj Bavadekar', 'kiranbavadekar@gmail.com', '9112330127', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001022', 'Sammed Mahavir', 'Ashtekar', 'Sammed Mahavir Ashtekar', 'sammedashtekar990@gmail.com', '7522975710', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001021', 'Ashish Dhanaji', 'Patil', 'Ashish Dhanaji Patil', 'ashish.patil061199@gmail.com', '9067755155', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001020', 'Reya Ruturaj', 'Udgaonkar', 'Reya Ruturaj Udgaonkar', 'kavita.sangli@gmail.com', '9405267068', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001019', 'Pratik Sanjay', 'Patil', 'Pratik Sanjay Patil', 'patilpratik4882@gmail.com', '7841084882', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001018', 'Nadim Mahammad', 'Pathan', 'Nadim Mahammad Pathan', 'nadim@gmail.com', '9730327826', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001017', 'Apurva Ajay', 'Bhandare', 'Apurva Ajay Bhandare', 'apurva14800@gmail.com', '9890842854', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001016', 'SushantYashwant', 'Awalekar', 'SushantYashwant Awalekar', 'sushantawalekar@gmail.com', '9373376903', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001015', 'Sanyukta Shrikant', 'Patil', 'Sanyukta Shrikant Patil', 'sanyukta18patil@gmail.com', '8605062900', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001014', 'Harshvardhan Suresh', 'Salunkhe', 'Harshvardhan Suresh Salunkhe', 'harsh007hs@gmail.com', '7588586849', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001013', 'Akash Ashok', 'Mane', 'Akash Ashok Mane', 'aakashmane2542@gmail.com', '8626068895', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001012', 'Prakash Yashwant', 'Kharat', 'Prakash Yashwant Kharat', 'prakashkharat9090@gmail.com', '7271964040', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001011', 'Ajay Narayanrao', 'Ghadge', 'Ajay Narayanrao Ghadge', 'ghadgesarkar24867@gmail.com', '8830908081', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001010', 'Shoaib Iqbal', 'Bepari', 'Shoaib Iqbal Bepari', 'sbepari79@gmail.com', '9011065321', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001009', 'Jaid Salim', 'Nagarji', 'Jaid Salim Nagarji', 'jaidnagarji@gmail.com', '7709988898', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001008', 'Shailesh Deepak', 'Paramane', 'Shailesh Deepak Paramane', 'shaileshparamane@gmail.com', '9699559009', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001007', 'Rajdeep Jayavantrao', 'Chavan', 'Rajdeep Jayavantrao Chavan', 'chavan.rajdeep1@gmail.com', '8007787580', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001006', 'Sankalp Sukhadev', 'Karagane', 'Sankalp Sukhadev Karagane', 'sksunny804@gmail.com', '8087565356', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001005', 'Ronak H', 'Ghetiya', 'Ronak H Ghetiya', 'ronak@gmail.com', '8507899899', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001004', 'Prasad Rajendra', 'Kumbhar', 'Prasad Rajendra Kumbhar', 'prasadkumbhar1212@gmail.com', '8888333987', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001003', 'Amit Ajit', 'Khawate', 'Amit Ajit Khawate', 'amit.khawate@gmail.com', '9371650555', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001002', 'Ranjitsinh Bapusaheb', 'Jadhav', 'Ranjitsinh Bapusaheb Jadhav', 'drranjitjadhav@gmail.com', '7506260805', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001001', 'SuyashPrashant', 'Patil', 'SuyashPrashantPatil', 'suyashpatilpwork@gmail.com', '9156740999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00001000', 'Ratan Subhash', 'Ghaste', 'Ratan Subhash Ghaste', 'ghasteratan@gmail.com', '9503818449', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000999', 'Aneesh swwapnil', 'Joshi', 'Aneesh swwapnil Joshi', 'joshiianeesh@gmail.com', '8830260975', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000998', 'Juber Nasir Bhai', 'Dhankwala', 'Juber Nasir Bhai Dhankwala', 'juberdhankwala51@gmail.com', '8830428761', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000997', 'Isha Sreevardhan', 'patil', 'Isha Sreevardhan patil', 'ishatawade94@gmail.com', '7020579392', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000996', 'Mohammad Rameez Iqbal', 'Balband', 'Mohammad Rameez Iqbal Balband', 'rajbalband59@gmail.com', '9545215777', 'Basic', 'active', 'active', '45', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000995', 'Sreevardhan Bhalchandra', 'Patil', 'Sreevardhan Bhalchandra Patil', 'patilsreevardhan@gmail.com', '9423004318', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000994', 'Sudarshan Suresh', 'Mali', 'Sudarshan Suresh Mali', 'sudarshanmali6066@gmail.com', '9150041004', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000993', 'UrmilaSandip', 'Kamble', 'UrmilaSandipKamble', 'urmilakamble205@gmail.com', '7028938312', 'Premium', 'active', 'active', '48', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000992', 'Omkar Ajay', 'Pawar', 'Omkar Ajay Pawar', 'omkarp963@gmail.com', '9423210213', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000991', 'Hrishikesh Vijay', 'Patil', 'Hrishikesh Vijay Patil', 'hrish2498@gmai.com', '8483003060', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000990', 'Pooja Santosh', 'Mane', 'Pooja SantoshMane', 'poojasmane7174@gmail.com', '9822907174', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000989', 'Shankar Yashwant', 'Suryawanshi', 'Shankar Yashwant Suryawanshi', 'shankarsuryawanshi54@gmail.com', '8329140023', 'Basic', 'active', 'active', '222', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000988', 'Rushikesh Balasaheb', 'Aware', 'Rushikesh Balasaheb Aware', 'rushikeshaware20199@gmail.com', '7057465500', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000987', 'Rohit Chandrakant', 'Misal', 'Rohit Chandrakant Misal', 'rohitmisal300@gmail.com', '9075203841', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000986', 'Deepak Jaychand', 'Ghodawat', 'Deepak Jaychand Ghodawat', 'djghodawat@gmail.com', '9673019393', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000985', 'Siddharth A', 'Mali', 'Siddharth A Mali', 'siddharthmali4151@gmail.com', '9422734699', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000984', 'Yash Amit', 'Vidhani', 'Yash Amit Vidhani', 'yashvidhani4@gmail.com', '7887756928', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000983', 'Shivtej G', 'Kharade', 'Shivtej G Kharade', 'shivtej@gmail.com', '7507878022', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000982', 'Rima Uday', 'Janawade', 'Rima Uday Janawade', 'rimajanawadeofficial@gmail.com', '9665932353', 'Basic', 'active', 'active', '56', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000981', 'Aniket Anil', 'Panse', 'Aniket Anil Panse', 'aniketpanse26@gmail.com', '9153529271', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000980', 'Sahil Iqbal', 'Mujawar', 'Sahil Iqbal Mujawar', 'msahil1100@gmail.com', '9372021551', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000979', 'Yash Sunil', 'Gaikwad', 'Yash Sunil Gaikwad', '24ygaikwad@gmail.com', '8484997586', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000978', 'Mahendra Bapu', 'Yadrave', 'Mahendra Bapu Yadrave', 'mayur085@gmail.com', '9860008974', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000977', 'Athrav Atul', 'Parasnis', 'Athrav Atul Parasnis', 'athravaparas22aug@gmail.com', '9579997997', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000976', 'Hidaya Imtiyaj', 'Tamboli', 'Hidaya Imtiyaj Tamboli', 'hidayatamboli7111@gmail.com', '8956917111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000975', 'Jyoti Ravindra', 'Manjare', 'Jyoti RavindraManjare', 'manjarejyoti9@gmail.com', '9356704207', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000974', 'Rahul Kuber', 'Chougule', 'Rahul Kuber Chougule', 'rahulchougule75@gmail.com', '8806264108', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000973', 'Shreyash Dayanand', 'Patil', 'Shreyash Dayanand Patil', 'shreyashpatil3517@gmail.com', '9158601559', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000972', 'Arjun Ajit', 'Narde', 'Arjun Ajit Narde', 'arjunnarde@gmail.com', '9028950241', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000971', 'AnilSudhakar', 'Raut', 'AnilSudhakar Raut', 'rauta2424@gmail.com', '7385601783', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000970', 'krishna Chandrabhan', 'Sharma', 'krishna Chandrabhan Sharma', 'krishnasharma41997@gmail.com', '7271823999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000969', 'Sourabh Sanjay', 'Tejwani', 'Sourabh Sanjay Tejwani', 'sourabhtejwani3827@gmail.com', '8766563385', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000968', 'Siddharth Suhas', 'Ghodake', 'Siddharth Suhas Ghodake', 'sidharthghodake5298@gmail.com', '7588994545', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000967', 'Ratnaprabha Sunil', 'Patil', 'Ratnaprabha Sunil Patil', '3julratna@gmail.com', '9423035569', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000966', 'Shrawan', 'Kumar', 'Shrawan Kumar', 'kumarshrawan72@gmail.com', '9971881981', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000965', 'Rohan Santosh', 'Londhe', 'Rohan Santosh Londhe', 'Irohan963@gmail.com', '9921213927', 'Basic', 'expired', 'expired', '364', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000964', 'Aman Sadik', 'Mujawar', 'Aman Sadik Mujawar', 'Amammujawar@gmail.com', '7654771107', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000963', 'Madhuri Shivaji', 'Patil', 'Madhuri Shivaji Patil', 'madhurishivajipatil1998@gmail.com', '7263952603', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000962', 'Soumya Kaljeet', 'Ajri', 'Soumya Kaljeet Ajri', 'soumya.ajri@gmail.com', '8830011358', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000961', 'Kavya Manish', 'Shah', 'Kavya Manish Shah', 'kavyashah1214@gmail.com', '9373379993', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000960', 'NasruddinN', 'Khan', 'NasruddinN Khan', 'nasruddinkhan@gmail.com', '9503783392', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000959', 'Rishika Rahul', 'Jadhav', 'Rishika Rahul Jadhav', 'rishikajadhav2599@gmail.com', '9075807583', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000958', 'Surbhi Mohit', 'chougule', 'Surbhi Mohit chougule', 'surbhichougule@gmail.com', '9765555229', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000957', 'Shivam Sayaji', 'Patil', 'Shivam Sayaji Patil', 'shivampatil8627@gmail.com', '7004531406', 'Basic', 'active', 'active', '552', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000956', 'GouriAkshay', 'Kinikar', 'GouriAkshay Kinikar', 'gouridangre265@gmail.com', '9021245177', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000955', 'Akshay Ajit', 'kinikar', 'Akshay Ajit kinikar', 'akshaykinikar93@gmail.com', '9766860935', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000954', 'Aditya Ajay', 'Ghadge', 'Aditya Ajay Ghadge', 'ghadgeaditya5@gmail.com', '8380810727', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000953', 'Padm Satish', 'Choudhary', 'Padm Satish Choudhary', 'padmchoudhary@gmail.com', '9919915771', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000952', 'Ashita Abhishek', 'Vora', 'Ashita Abhishek Vora', 'ashishah33@gmail.com', '8007769651', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000951', 'SourabhSanjay', 'Potdar', 'SourabhSanjayPotdar', 'sourabhpotdar@gmail.com', '9325654749', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000950', 'Shardul Sharad', 'Thite', 'Shardul Sharad Thite', 'shardulthite84@gmail.com', '9923367609', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000949', 'Yashraj Umesh', 'Sahani', 'Yashraj Umesh Sahani', 'yashrajusahami26@gmail.com', '9511716653', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000948', 'Niranjan Suresh', 'Awati', 'Niranjan Suresh Awati', 'niranjayawati@gmail.com', '9766403003', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000947', 'Saakib M', 'Mulla', 'Saakib M Mulla', 'unitypf09@yohoo.co.in', '9764648388', 'Premium', 'active', 'active', '168', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000946', 'Kinjal', 'Chauhan', 'Kinjal Chauhan', 'kinjal@gmail.com', '9225523023', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000945', 'Gouri Sanjay', 'Yangare', 'Gouri Sanjay Yangare', 'gouriyangare123@gmail.com', '8073373092', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000944', 'Vaibhavraj Rajaram', 'Babar', 'Vaibhavraj Rajaram Babar', 'shreepaints04@gmail.com', '8055707080', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000943', 'ShradhaRamchandra', 'Patil', 'ShradhaRamchandra Patil', 'patilshradha98@gmail.com', '7558477898', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000942', 'Shravani Satish', 'Sakhalkar', 'Shravani Satish Sakhalkar', 'shravanisakhalkar@gmail.com', '9359209891', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000941', 'Rishit Raghunath', 'Borkar', 'Rishit Raghunath Borkar', 'rishitborkar59@gmail.com', '7821849015', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000940', 'GaneshSudhakar', 'Raut', 'GaneshSudhakarRaut', 'ganeshraut@gmail.com', '9890081009', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000939', 'Varad Vikas', 'Mali', 'Varad Vikas Mali', 'vikasmali50@gmail.com', '9420801069', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000938', 'Sharv Vinayak', 'Mali', 'Sharv Vinayak Mali', 'vikasmali50@gmail.com', '9890842800', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000937', 'Siddhi Amit', 'Dol', 'Siddhi Amit Dol', 'siddhidol5555@gmail.com', '7720088555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000936', 'Vicky Devanand', 'Chawla', 'Vicky Devanand Chawla', 'chawla.vd@gmail.com', '8855011118', 'Basic', 'active', 'active', '65', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000935', 'Jakirhusain Dastagir', 'Mujawar', 'Jakirhusain Dastagir Mujawar', 'jakirhusainmujawar@gmail.com', '9881191817', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000934', 'Sarthak Malgonda', 'Patil', 'Sarthak Malgonda Patil', 'sarthakpatil533@gmail.com', '8657601008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000933', 'Samruddhi Uday', 'Belvalkar', 'Samruddhi Uday Belvalkar', 'samruddhiudaybelvalkar@gmail.com', '8766902901', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000932', 'Priyanka Shivaji', 'Patil', 'Priyanka Shivaji Patil', 'priyankapatil@gmail.com', '8208610561', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000931', 'Yash Sunil', 'Punjabi', 'Yash Sunil Punjabi', 'yashsunilpunjabi@gmail.com', '7350679400', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000930', 'Tanaji Akaram', 'Sawant', 'Tanaji Akaram Sawant', 'tanajisawantfighter@gmail.com', '9767683002', 'Basic', 'active', 'active', '11', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000929', 'ViharShantaram', 'satpute', 'ViharShantaram satpute', 'vihar7pt@gmail.com', '8669173596', 'Basic', 'active', 'active', '530', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000928', 'Harshad Uttam', 'Gondil', 'Harshad Uttam Gondil', 'harshadgondil96@gmail.com', '7020303982', 'Basic', 'active', 'active', '153', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000926', 'BhagyashreeVinayak', 'Tambvekar', 'BhagyashreeVinayak Tambvekar', 'bhagyashreetambvekar1986@gmail.com', '9307838659', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000925', 'Sushma Nikhil', 'Patil', 'Sushma Nikhil Patil', 'patilniks16@gmail.com', '9067213456', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000924', 'Girish Ashok', 'patil', 'Girish Ashokpatil', 'girishpatil@gmail.com', '9762406056', 'Basic', 'active', 'active', '332', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000923', 'Param Hitesh', 'Shah', 'Param HiteshShah', 'paramshah0412@gmail.com', '8766892251', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000922', 'Akshay Rajendrachougule', '', 'Akshay Rajendrachougule', 'akshaychougule101@gmail.com', '9323101101', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000921', 'Ajit', 'Rajput', 'Ajit Rajput', 'ajitrajput@gmail.com', '9822698316', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000920', 'RounakRamakant', 'sarda', 'RounakRamakant sarda', 'saradarounak@gmail.com', '7767975559', 'Basic', 'about_to_expire', 'about_to_expire', '79', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000919', 'Rafiq Amirhamja', 'Mujawar', 'Rafiq Amirhamja Mujawar', 'rafiqmujawar25@gmail.com', '9766121900', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000918', 'Shrikirti Abhishek', 'Choudhari', 'Shrikirti Abhishek Choudhari', 'ikirti1008@gmail.com', '9665707806', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000917', 'Sushant Deelip', 'Shedsale', 'Sushant Deelip Shedsale', 'sushantshedsale@gmail.com', '9604385656', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000916', 'Nikhil Suresh', 'Patil', 'Nikhil Suresh Patil', 'millenniomstarch@gmail.com', '8973711711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000915', 'SarveshSanjay', 'Jadhav', 'SarveshSanjay Jadhav', 'sarvesh@jsonsgroup.com', '7447753094', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000914', 'Prachi Ashish', 'Mundada', 'Prachi Ashish Mundada', 'prachibathiya42@gmail.com', '9561755567', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000913', 'Rohan Ramesh', 'Balgurgi', 'Rohan Ramesh Balgurgi', 'roaanb@gmail.com', '9158024052', 'Basic', 'expired', 'expired', '346', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000912', 'Rohit Dadasaheb', 'Savlajkar', 'Rohit Dadasaheb Savlajkar', 'rohitsavlajkar@gmail.com', '9890991995', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000911', 'Avinash Nabu', 'Desai', 'Avinash Nabu Desai', 'avinash2512@gmail.com', '9823273691', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000910', 'Tanish Praveen', 'Jain', 'Tanish Praveen Jain', 'tanishjain2672125@gmail.com', '7219619121', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000909', 'AnandMadhusudhan', 'Kabra', 'AnandMadhusudhan Kabra', 'andy4353@gmail.com', '7620322122', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000908', 'Jabeen Asif', 'Bagnikar', 'Jabeen Asif Bagnikar', 'bagnikar3@gmail.com', '9021224488', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000907', 'Firoj Babaso', 'Kanwade', 'Firoj Babaso Kanwade', 'shagunfiroj@gmail.com', '9730786050', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000906', 'Jay Ranjit', 'Patil', 'Jay Ranjit Patil', 'jaypatil850@gmail.com', '8380093677', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000905', 'TejasSanjay', 'Shinde', 'TejasSanjay Shinde', 'shindetejassanjay001@gmail.com', '8390262548', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000904', 'Harsh Rajesh', 'Shah', 'Harsh Rajesh Shah', 'harshshah14112001@gmail.com', '7517931333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000894', 'Haribabu Jaysingh', 'Baghel', 'Haribabu Jaysingh Baghel', 'haribabu@gmail.com', '7378933312', 'Basic', 'active', 'active', '40', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000893', 'Ajinkya S', 'Nagargoje', 'Ajinkya S Nagargoje', 'ajinkyanagargoje@gmail.com', '7020303977', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000892', 'Amit Nagnath', 'Rajmane', 'Amit Nagnath Rajmane', 'amitrajmane6996@gmail.com', '9673992273', 'Premium', 'active', 'active', '187', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000891', 'SatyajitShankarrao', 'Patil', 'SatyajitShankarraoPatil', 'psatyajit40@gmail.com', '9860717945', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000890', 'Chakor Shidojirao', 'Patil', 'Chakor Shidojirao Patil', 'chakorpatil@gmail.com', '9890199119', 'Basic', 'active', 'active', '313', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000889', 'Indrajeet Diliprao', 'Bhosale', 'Indrajeet Diliprao Bhosale', 'idbhosale_77@gmail.com', '9860000348', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000887', 'Sagar Sambhaji', 'Bhosale', 'Sagar Sambhaji Bhosale', 'sbsagarbhosale34@gmail.com', '9657955960', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000886', 'Rajveer Tushar', 'Kharade', 'Rajveer Tushar Kharade', 'tusharkharade@gmail.com', '9284599577', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000885', 'Tushar Vasantrao', 'Kharade', 'Tushar Vasantrao Kharade', 'tusharkharade@gmail.com', '9970611999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000884', 'Lokesh Laxman', 'Shinde', 'Lokesh Laxman Shinde', 'lokeshshinde7210@gmail.com', '8411848999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000883', 'Sharan Ratnkumar', 'advani', 'Sharan Ratnkumar advani', 'sharanadwani@gmail.com', '9145205454', 'Basic', 'active', 'active', '323', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000882', 'Gautam', 'Jumrani', 'Gautam Jumrani', 'gautamjumrani2002@gmail.com', '8983707707', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000881', 'Harsh Manojkumar', 'Malu', 'Harsh Manojkumar Malu', 'harsh@gmail.com', '9356822269', 'Basic', 'active', 'active', '307', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000880', 'Swati Lokesh', 'Shinde', 'Swati Lokesh Shinde', 'swatishinde7210@gmail.com', '7773919955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000879', 'AkashMaruti', 'Khot', 'AkashMarutiKhot', 'nerdmovies12@gmail.com', '9113094308', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000878', 'Sadhana Vijay', 'Mali', 'Sadhana Vijay Mali', 'sadhana@gmail.com', '9595482555', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000877', 'Aman Rashid', 'Mandal', 'Aman Rashid Mandal', 'aman@gmail.com', '8956409586', 'Basic', 'active', 'active', '181', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000876', 'Dhanesh Laxman', 'Mangsuli', 'Dhanesh Laxman Mangsuli', 'dhaneshmangsuli@gmail.com', '7798079001', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000875', 'Harshad Vinay', 'Dhole', 'Harshad Vinay Dhole', 'harshaddhole300@gmail.com', '9860201662', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000874', 'Neal Ramesh', 'arwade', 'Neal Ramesh arwade', 'arwadeneal@gmail.com', '7218335807', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000873', 'Prasad Basaveshwar', 'Swami', 'Prasad Basaveshwar Swami', 'prasadswami2002@gmail.com', '8669711511', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000872', 'Harsh Rajesh', 'Pattanshetti', 'Harsh Rajesh Pattanshetti', 'pattanashettiharsh@gmail.com', '8767900002', 'Basic', 'active', 'active', '134', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000871', 'Pratiksha Pranav', 'Ghodawat', 'Pratiksha Pranav Ghodawat', 'pratiksha29kochar@gmail.com', '9107877777', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000870', 'Kabir Santosh', 'Patil', 'Kabir Santosh Patil', 'kabirpatils21@gmail.com', '7709087829', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000869', 'Pratik Govind', 'Zanwar', 'Pratik Govind Zanwar', 'capratikzanwar@gmail.com', '7720051999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000868', 'Reshitha', 'Thota', 'Reshitha Thota', 'reshithathota2521@gmail.com', '8010408086', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000867', 'Swayam Yogesh', 'Jadhav', 'Swayam Yogesh Jadhav', 'swayam@gmail.com', '9356846667', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000866', 'Narendra vishnu', 'Mali', 'Narendra vishnu Mali', 'narendramali985@gmail.com', '7588912379', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000865', 'Kabir Abhaykumar', 'Kulkarni', 'Kabir Abhaykumar Kulkarni', 'kabkul.1999@gmail.com', '9284932987', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000864', 'Sameer B', 'Algur', 'Sameer BAlgur', 'hitechsangli@gmail.com', '9890017861', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000863', 'Pruthviraj Arun', 'Patil', 'Pruthviraj Arun Patil', 'pruthviviki@gmail.com', '9561613638', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000862', 'Tarun Nitinkumar', 'Dadhaniya', 'Tarun NitinkumarDadhaniya', 'tarundadhaniya31@gmail.com', '7620307296', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000861', 'Mansi Sachin', 'Dixit', 'Mansi Sachin Dixit', 'mansi270@gmail.com', '9765359090', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000860', 'Abhishek Vasntrao', 'kheradkar', 'Abhishek Vasntrao kheradkar', 'abhishekkheradkar1@gmail.com', '8485828177', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000859', 'Sukrut Tanaji', 'Shrikhande', 'Sukrut Tanaji Shrikhande', 'sukrut.shrikhande@gmail.com', '7722039133', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000858', 'Pranav shailendra', 'Khot', 'Pranav shailendra Khot', 'pranavkhot111@gmail.com', '9130570177', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000857', 'Swati vetri', 'Kumar', 'Swati vetri Kumar', 'swati@parvathyhospiral.com', '9075099809', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000856', 'Asmi Yatin', 'Newase', 'Asmi Yatin Newase', 'asminewase@gmail.com', '9356857457', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000855', 'DiyaKaushik', 'Ankola', 'DiyaKaushik Ankola', 'diyaankola1@gmail.com', '9021188885', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000854', 'Udaysingh Sudhir', 'Patil', 'Udaysingh Sudhir Patil', 'udaysinghmanepatil@gmail.com', '9049103355', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000853', 'Rohit Padmakar', 'Patil', 'Rohit Padmakar Patil', 'rohitmanepatil7@gmail.com', '9665373858', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000852', 'Uttam Dhondiram', 'Kadam', 'Uttam Dhondiram Kadam', 'uttamkadam1711@gmail.com', '7972166236', 'Basic', 'expired', 'expired', '501', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000851', 'Abhishek Dattatray', 'Jadhav', 'Abhishek Dattatray Jadhav', 'jadhavabhishek522@gmail.com', '7595911711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000850', 'Sachin Prakash', 'Dixit', 'Sachin Prakash Dixit', 'sachindixit160781@gmail.com', '7588332727', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000849', 'KajalAnup', 'Sanghavi', 'KajalAnup Sanghavi', 'kajalbafna97@gmail.com', '7623967076', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000848', 'Paras Ashok', 'Patil', 'Paras Ashok Patil', 'paraspatil400@gmail.com', '9766480646', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000847', 'Prathamesh chandrakant', 'Mali', 'Prathamesh chandrakant Mali', 'maliprathmesh32@gmail.com', '7559407008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000846', 'Anupkumar A', 'Sanghavi', 'Anupkumar A Sanghavi', 'anup.sanghavi99@gmail.com', '9860000832', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000845', 'Aditya Rahul', 'Tilak', 'Aditya Rahul Tilak', '21tilakaditya@gmail.com', '9529568064', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000844', 'Ranjeet Ramesh', 'Gaikwad', 'Ranjeet Ramesh Gaikwad', 'ranjeetgaikwad@gmail.com', '9764713137', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000843', 'Shubham Rajesh', 'Shah', 'Shubham Rajesh Shah', 'shubham.shah88@gmai.com', '8308137700', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000842', 'Sanjay Jagannath', 'Kokate', 'Sanjay Jagannath Kokate', 'astroexpert555@gmail.com', '9766743633', 'Basic', 'active', 'active', '89', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000841', 'Kartik', 'Yeole', 'Kartik Yeole', 'kartikyeole@gmail.com', '9511823461', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000840', 'RohitYuvraj', 'Gaikwad', 'RohitYuvrajGaikwad', 'rohitgaikwad0990@gmail.com', '9850010698', 'Basic', 'active', 'active', '562', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000839', 'Manisha Shivaraj', 'Nalawade', 'Manisha Shivaraj Nalawade', 'nalwademanisha8264@gmail.com', '9922758368', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000838', 'Kartik Prakash', 'Gaikwad', 'Kartik Prakash Gaikwad', 'jackgaikwad123@gmail.com', '9595972462', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000837', 'Sushmita Shamsingh', 'Sulhyan', 'Sushmita Shamsingh Sulhyan', 'Sushmita@gmail.com', '9764460012', 'Premium', 'active', 'active', '185', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000836', 'Harsh Ritesh', 'Ruparel', 'Harsh Ritesh Ruparel', 'harshruparel2002@gmail.com', '8766462162', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000835', 'Riya', 'Inamdar', 'Riya Inamdar', 'riyainamdar100@gmail.com', '9307002474', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000834', 'Nidhi', 'Swarupa', 'Nidhi Swarupa', 'nidhiswarupa83@gmail.com', '6205740332', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000833', 'Mohsin I', 'Ansari', 'Mohsin I Ansari', 'mohsinansari7899@gmail.com', '8668904292', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000832', 'RonitSachin', 'Sakale', 'RonitSachin Sakale', 'ronitsakale1318@gmail.com', '8956199956', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000831', 'Om Vaibhav', 'Mane', 'Om Vaibhav Mane', 'ommane1@gmail.com', '9011113969', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000830', 'Shrikant Subhash', 'Jadhav', 'Shrikant Subhash Jadhav', 'shrikantjadhav@gmail.com', '9028321222', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000829', 'PrathameshRavasaheb', 'Patil', 'PrathameshRavasahebPatil', 'prathameshpatil1008@gmail.com', '9370061008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000828', 'Ashish Ramesh', 'Jain', 'Ashish Ramesh Jain', 'jainashish02012003@gmail.com', '9561644595', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000827', 'Sejal', 'Jatkar', 'Sejal Jatkar', 'sejaljatkar@gmail.com', '9765366493', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000826', 'Yash Ravi', 'Gidwani', 'Yash Ravi Gidwani', 'yashgidwani7595@gmail.com', '9561737595', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000825', 'Shivam Shrikant', 'Gatne', 'Shivam Shrikant Gatne', 'shivamgatne@gmail.com', '8788284926', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000824', 'Nikhil Shantinath', 'Vathare', 'Nikhil Shantinath Vathare', 'nikhilvathare35@gmail.com', '9595953035', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000823', 'Pranav Atul', 'Narvekar', 'Pranav Atul Narvekar', 'pranavnarvekar210@gmail.com', '8007504016', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000822', 'Makarand Deepak', 'Jadhav', 'Makarand Deepak Jadhav', 'makarand143@gmail.com', '7380911711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000820', 'Kartik Ramesh', 'Naik', 'Kartik Ramesh Naik', 'kartiknaik3322@gmail.com', '9359602030', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000819', 'Avinash Chandrakant', 'Banne', 'Avinash Chandrakant Banne', 'avinashbanne75@gmail.com', '9370372590', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000818', 'Rushab Vinayak', 'Vibhute', 'Rushab Vinayak Vibhute', 'vrushabvibhute70008@gmail.com', '7249617008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000817', 'Akshaykumar Balaso', 'Shinde', 'Akshaykumar Balaso Shinde', 'akshayradha555@gmail.com', '7038123757', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000816', 'Swati Pradip', 'Desai', 'Swati Pradip Desai', 'swatidesaI770@yahoo.com', '9890460565', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000815', 'SourabhR', 'Patil', 'SourabhR Patil', 'sourabhrpatil@gmail.com', '8625070141', 'Premium', 'active', 'active', '249', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000814', 'Yugandhar Pravin', 'Chandanshive', 'Yugandhar Pravin Chandanshive', 'civilyug@gmail.com', '9561932044', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000813', 'Reshma Sunil', 'Chougule', 'Reshma SunilChougule', 'reshma1975@gmail.com', '9545915252', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000812', 'Ved Vijay', 'Dange', 'Ved VijayDange', 'dangeved16@gmail.com', '9309363501', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000811', 'Ujjwal Arun', 'Naik', 'Ujjwal ArunNaik', 'ujjwalnaik06@gmail.comn', '9325738059', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000810', 'Shital Prakash', 'Mane', 'Shital Prakash Mane', 'suhanaworld4@gmail.com', '8378027017', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000809', 'SunilS', 'Chougule', 'SunilS Chougule', 'sunilschougule@gmail.com', '9545904545', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000808', 'Prathamesh Atul', 'Pailwan', 'Prathamesh Atul Pailwan', 'prathameshatulpailwan@gmail.com', '8180025630', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000806', 'Amogh Atul', 'Bhosale', 'Amogh Atul Bhosale', 'amoghbhosale11@gmail.com', '9112155111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000805', 'Arya Vikas', 'Joshi', 'Arya Vikas Joshi', 'arya@gmail.com', '8767450300', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000804', 'Mayuri Vikas', 'Joshi', 'Mayuri Vikas Joshi', 'mayuri@gmail.com', '9404213894', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000803', 'NazimNiyaz', 'Patwekar', 'NazimNiyaz Patwekar', 'patwekar.nazim@gmail.com', '9766011798', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000802', 'Chintan', 'Vora', 'Chintan Vora', 'chintanvora98@gmail.com', '8329554318', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000801', 'Mohammad Yaseen Akbar', 'Momin', 'Mohammad Yaseen Akbar Momin', 'momin.yaseen97@gmail.com', '9764641660', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000800', 'Vastupal', 'Sujani', 'Vastupal Sujani', 'vastupaljain344@gmail.com', '9108616054', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000799', 'Rachana Vikas', 'Joshi', 'Rachana Vikas Joshi', 'rachana@gmail.com', '8830942375', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000798', 'Dhairya Mahesh', 'Chauhan', 'Dhairya Mahesh Chauhan', 'iamdchauhan8@gmail.com', '9765906525', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000797', 'DakshPraveen', 'Jain', 'DakshPraveen Jain', 'daksh445678912@gmail.com', '9370984151', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000796', 'Shivraj Mohan', 'Jangam', 'Shivraj Mohan Jangam', 'shivrajjangam999@gmail.com', '9503291615', 'Premium', 'active', 'active', '334', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000795', 'Krish', 'Dadhaniya', 'Krish Dadhaniya', 'krish.D123456@gmail.com', '9960633543', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000794', 'Shakti Pandurang', 'salgar', 'Shakti Pandurang salgar', 'theguywith.sony@gmail.com', '8830471202', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000793', 'AmarSunil', 'Awati', 'AmarSunil Awati', 'amarawati12101998@gmail.com', '9834406900', 'Basic', 'active', 'active', '532', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000792', 'Trushil Viren', 'Shah', 'Trushil Viren Shah', 'trushilvshah7@gmail.com', '7972848951', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000791', 'Dipak R', 'Ghorpade', 'Dipak R Ghorpade', 'dipakghorpade99@gmail.com', '7255911711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000790', 'Chaitanya Deepak', 'kelkar', 'Chaitanya Deepak kelkar', 'chaitanyakelkar5@gmail.com', '8625012650', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000789', 'Atul Maruti', 'Bhosale', 'Atul Maruti Bhosale', 'atulbhosale49@gmail.com', '9850062521', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000788', 'MeghanaAtul', 'Bhosale', 'MeghanaAtulBhosale', 'atulbhosale49@gmail.com', '7385627990', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000787', 'Anuja Shrikant', 'Shinde', 'Anuja Shrikant Shinde', 'anujashinde3195@gmail.com', '7410736955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000786', 'Nabisaheb Mohamedsaheb', 'Mushrif', 'Nabisaheb Mohamedsaheb Mushrif', 'nabisahebmushrif123@gmail.com', '9370867472', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000785', 'Shantanu Malhari', 'Gavade', 'Shantanu Malhari Gavade', 'gavadeshantanu@gmail.com', '8767707566', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000784', 'Aditya Amit', 'Sonavane', 'Aditya Amit Sonavane', 'adityasonavane@gmail.com', '9307861965', 'Basic', 'active', 'active', '359', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000783', 'RadhikaShirish', 'Dhavale', 'RadhikaShirish Dhavale', 'radhikadhavale@gmail.com', '9819796091', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000782', 'Abhishek Mahavir', 'Chougule', 'Abhishek Mahavir Chougule', 'chouguleabhishek108@gmail.com', '8805116801', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000781', 'Viraj Prashant', 'Shetty', 'Viraj Prashant Shetty', 'viraj@gmail.ciom', '9604074074', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000780', 'AkhileshD', 'Thakkar', 'AkhileshD Thakkar', 'akhi.thakkar3@gmail.com', '7775957770', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000779', 'Akshay Yashwant', 'Sawant', 'Akshay Yashwant Sawant', 'sawantakshay304@gmail.com', '7769882143', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000778', 'Zakir Babaso', 'Mujawar', 'Zakir Babaso Mujawar', 'zakirmujawar@gmail.com', '9921698282', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000777', 'AkashManohar', 'Mohite', 'AkashManoharMohite', 'akkumohite1@gmail.com', '8983795996', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000776', 'Tanveer Kasim', 'Mulla', 'Tanveer Kasim Mulla', 'mullatanveer112@gmail.com', '9657551113', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000775', 'Rushikesh A', 'Pailwan', 'Rushikesh A Pailwan', 'rushikeshpailwan@gmail.com', '9028756186', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000774', 'Bhakti Ashish', 'Gokhale', 'Bhakti Ashish Gokhale', 'bhaktigokhale@gmail.com', '9011011451', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000773', 'Sarika Ram', 'Devrukhkar', 'Sarika Ram Devrukhkar', 'sarikadevrukhkar@gmail.com', '8275251565', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000772', 'Abhishek Narendra', 'Pawar', 'Abhishek Narendra Pawar', 'abhishekpawar1330@gmail.com', '7276727222', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000771', 'Ashrafal Zakirhusen', 'Mujawar', 'Ashrafal Zakirhusen Mujawar', 'ashrafalmujawar@gmail.com', '7666065055', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000770', 'Sudeep Subodh', 'Phatak', 'Sudeep Subodh Phatak', 'sudeepphatak2@gmail.com', '8459696742', 'Error', 'active', 'active', '8', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000769', 'Shweta Uday', 'Patil', 'Shweta Uday Patil', 'shwetaupatil@gmail.com', '9860493392', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000768', 'Kaiwalya H', 'Nirhali', 'Kaiwalya H Nirhali', 'kaiwalyanirhali@gmail.com', '9168428898', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000767', 'Suyashh', 'Patil', 'Suyashh Patil', 'suyashpatil6@gmail.com', '7035515555', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000766', 'Ravi A', 'Patil', 'Ravi A Patil', '101ravipatil@gmail.com', '9881101101', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000765', 'Viraj Shrikant', 'Patil', 'Viraj Shrikant Patil', 'virajpatil521@gmail.com', '9421142677', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000764', 'SwapnaliDilip', 'Mane', 'SwapnaliDilip Mane', 'swapnalidmane@gmail.com', '8888751550', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000763', 'Shruti Govind', 'Lokhande', 'Shruti Govind Lokhande', 'shrutilokhande98@gmail.com', '7887788034', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000762', 'Shubham Shridhar', 'Vagare', 'Shubham ShridharVagare', 'shubhamvagare11@gmail.com', '9834366466', 'Basic', 'active', 'active', '338', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000761', 'Pratik Rajaram', 'Nikam', 'Pratik Rajaram Nikam', 'pratiknikam51@gmail.com', '8983791604', 'Basic', 'active', 'active', '29', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000760', 'Rushikesh Dilip', 'Shinde', 'Rushikesh DilipShinde', 'rushikesh.23shinde@gmail.com', '7276942324', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000759', 'Aakabar Mohamadhanif', 'Shaikh', 'Aakabar Mohamadhanif Shaikh', 'akabarshaikh16@gmail.com', '9975250126', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000758', 'YusufIdris', 'Naikwadi', 'YusufIdris Naikwadi', 'yusuf.naikwadi16@gmail.com', '8888008955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000757', 'Aditya Mahendra', 'Chowdhary', 'Aditya Mahendra Chowdhary', 'adityachowdhary@gmail.com', '9503473651', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000756', 'Krishna', 'Nikam', 'Krishna Nikam', 'krishnanikam@gmail.com', '8000400061', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000755', 'Sankalp Kundan', 'Jamdade', 'Sankalp Kundan Jamdade', 'sankalpjamdade78@gmail.com', '8459784566', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000754', 'Sauvik', 'Mazumder', 'Sauvik Mazumder', 'sauvikmazumder@gmail.com', '7032646499', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000753', 'AshleyMathew', 'Chalevadakathi', 'AshleyMathew Chalevadakathi', 'ashleymathew83@gmail.com', '9960043976', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000752', 'Shreeyash Babasaheb', 'Gunjate', 'Shreeyash Babasaheb Gunjate', 'shreeyash.gunjate@gmail.com', '8379079555', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000751', 'Basavraj', 'Halakude', 'Basavraj Halakude', 'basavrajhalkude@gmail.com', '7259314245', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000750', 'Pranshu', 'Rai', 'Pranshu Rai', 'pranshurai@gmail.com', '9798098626', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000749', 'Sahil Nikhil', 'Patil', 'Sahil Nikhil Patil', 'sahil@gmail.com', '9256731551', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000748', 'Gourav Manikchand', 'Gangai', 'Gourav Manikchand Gangai', 'gouravmg13@gmail.com', '9561565354', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000747', 'DeeptiKaran', 'Jamdar', 'DeeptiKaran Jamdar', 'deepti.katkar99@gmail.com', '9049900779', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000746', 'Aarya Nandkumar', 'Angadi', 'Aarya Nandkumar Angadi', 'aaryaangadi@gmail.com', '8208867086', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000745', 'Avanti Bhairavnath', 'Agashe', 'Avanti Bhairavnath Agashe', 'avantiagashe@gmail.com', '9623409099', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000744', 'Snehal Suraj', 'Nawandhar', 'Snehal Suraj Nawandhar', 'snhlmrda@gmail.com', '9049559977', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000743', 'SwaranjaliVijay', 'Lad', 'SwaranjaliVijay Lad', 'Swaranjali@gmail.com', '8657555505', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000742', 'Vaishnavi Vivek', 'Shindagi', 'Vaishnavi Vivek Shindagi', 'vshindagi@gmail.com', '8412831777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000741', 'Sushant S', 'Patil', 'Sushant S Patil', 'sushantpatil@gmail.com', '9762408563', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000740', 'Maydhaj M', 'Jadhav', 'Maydhaj M Jadhav', 'Maydhajmj@gmail.com', '9766659799', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000739', 'Tejas Sunil', 'Kokitkar', 'Tejas Sunil Kokitkar', 'kokitkartejas@gmail.com', '9422041100', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000738', 'KaranKishor', 'Jamdar', 'KaranKishorJamdar', 'karanjamdar7@gmail.com', '9890779777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000737', 'Akshay Shrinivas', 'Babar', 'Akshay Shrinivas Babar', 'akshaysbabar@gmail.com', '9158801212', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000736', 'Prathamesh Chandrakant', 'Gurav', 'Prathamesh Chandrakant Gurav', 'prathamgurav1999@gmail.com', '9021558722', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000735', 'Tejas', 'Shinde', 'Tejas Shinde', 'Tejasshinde@gmail.com', '8080509743', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000734', 'Sakshat', 'Ravindra', 'Sakshat Ravindra', 'sak.ravindra@gmail.com', '7506373361', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000733', 'VijaykumarShahajirao', 'Patil', 'VijaykumarShahajiraoPatil', 'vspatil2@gmail.com', '7620683183', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000732', 'Rohini Akshay', 'Babar', 'Rohini Akshay Babar', 'rohiniababar@gmail.com', '8149204001', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000731', 'Sairam Satish', 'pawar', 'Sairam Satish pawar', 'sairampawar088@gmail.com', '8767960097', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000730', 'RohitAstik', 'Bamane', 'RohitAstik Bamane', 'rohitbamane1@gmail.com', '8007722399', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000729', 'Pooja Rajendra', 'Pailwan', 'Pooja Rajendra Pailwan', 'poojarajendra21@gmail.com', '9730233484', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000728', 'Ram', 'Poojari', 'Ram Poojari', 'ram@gmail.com', '7028179999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000727', 'PriyeshP', 'Khade', 'PriyeshPKhade', 'priyeshkhade@gmail.com', '9420268380', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000726', 'Shubham Dinesh', 'Joshi', 'Shubham Dinesh Joshi', 'shubhamjoshi@gmail.com', '9168877759', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000725', 'Omkar Popatrao', 'Magdum', 'Omkar Popatrao Magdum', 'magdumomkar111@gmail.com', '7620113966', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000724', 'Siddhi Sanjay', 'Somani', 'Siddhi Sanjay Somani', 'siddhis333@gmail.com', '9834618396', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000723', 'Soham Gopal', 'Somani', 'Soham Gopal Somani', 'sohamsomani23108@gmail.com', '9356466704', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000722', 'Satish Prabhakar', 'Panhalkar', 'Satish Prabhakar Panhalkar', 'samarthenterprises1117@gmail.com', '9049008844', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000721', 'Tanmayee Abhay', 'Joshi', 'Tanmayee Abhay Joshi', 'tanjoshi@gmail.com', '9404130534', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000720', 'Amar Vaasant', 'Koli', 'Amar Vaasant Koli', 'amar@gmail.com', '9130777700', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000719', 'Isha Deepak', 'Sathe', 'Isha Deepak Sathe', 'satheisha@gmail.com', '7875549406', 'Premium', 'active', 'active', '428', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000718', 'Swati Chandrakant', 'Hiremath', 'Swati Chandrakant Hiremath', 'swati80104@gmail.com', '8484035912', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000717', 'Aditya Arvind', 'Tambvekar', 'Aditya Arvind Tambvekar', 'tambvekar@gmail.com', '7304999009', 'Basic', 'active', 'active', '182', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000716', 'Chaitanya Mahendra', 'Doshi', 'Chaitanya Mahendra Doshi', 'chaitanya0242001@gmail.com', '7887604318', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000715', 'Lisha Anilkumar', 'Bardiya', 'Lisha Anilkumar Bardiya', 'lishabardiya@gmail.com', '8788144665', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000714', 'VidyasagarK', 'Waghmare', 'VidyasagarK Waghmare', 'waghmare@gmail.com', '9096744344', 'Basic', 'active', 'active', '54', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000713', 'Sanjay Mallapa', 'Hanshi', 'Sanjay Mallapa Hanshi', 'sanjayhanshi@gmail.com', '9890544409', 'Basic', 'active', 'active', '53', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000712', 'Dhanraj Ratankumar', 'Bhate', 'Dhanraj RatankumarBhate', 'ratankumarbhate121@gmail.com', '7620769727', 'Basic', 'active', 'active', '293', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000711', 'Himanshu D', 'Shah', 'Himanshu DShah', 'shahhimanshu200608@gmail.com', '7030711911', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000710', 'Suhas Dattatray', 'Bhave', 'Suhas DattatrayBhave', 'suhasbhave@gmail.com', '9823030236', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000709', 'Aditi A', 'Puranik', 'Aditi A Puranik', 'aditi2003.puranik@gmail.com', '9022123839', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000708', 'SakshiVaibhav', 'Patil', 'SakshiVaibhav Patil', 'sakshi@gmail.com', '8265025166', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000707', 'Srushti Mahesh', 'Poptani', 'Srushti Mahesh Poptani', 'srushtipopz@gmail.com', '8830380762', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000706', 'Om Anil', 'Pawar', 'Om Anil Pawar', 'ompawar@gmail.com', '7758082281', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000705', 'Viren Ranjit', 'Bhatia', 'Viren Ranjit Bhatia', 'virenbhatia0143@gmail.com', '7720037215', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000704', 'Shoaib Nazir', 'Shaikh', 'Shoaib Nazir Shaikh', 'chairman@mirchifoodmall.in', '6399919999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000703', 'Nehal', 'Marda', 'Nehal Marda', 'nehalmarda@gmail.com', '7730068080', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000702', 'Pankaj Vijay', 'Surve', 'Pankaj Vijay Surve', 'pankajsurve2130@gmail.com', '8275913974', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000701', 'Athindra Sanjay', 'Howjalgi', 'Athindra Sanjay Howjalgi', 'athindra@gmail.com', '7030362556', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000700', 'Minal Javahar', 'ligade', 'Minal Javahar ligade', 'minaligade@gmail.com', '8485816752', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000699', 'Shivani Ramesh', 'Nagavekar', 'Shivani Ramesh Nagavekar', 'shivaninagavekar29@gmail.com', '8329677843', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000698', 'Varun Vijay', 'Kulkarni', 'Varun Vijay Kulkarni', 'varunpapilon@gmail.com', '9370118836', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000697', 'Shridhar', 'Dubule', 'Shridhar Dubule', 'shridhar@gmail.com', '7276389945', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000696', 'Girish', 'Shendage', 'Girish Shendage', 'girish@gmail.com', '9595658669', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000695', 'Pranav Santosh', 'Patil', 'Pranav Santosh Patil', 'patilpranav7176@gmail.com', '1234567890', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000694', 'Vijaykumar Arjun', 'Mane', 'Vijaykumar Arjun Mane', 'manevijay1234@gmail.com', '7020690007', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000693', 'DnyaneshBhagwat', 'Kore', 'DnyaneshBhagwat Kore', 'dnyaneshkore123@gmail.com', '8390645439', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000692', 'Ninad Mahesh', 'Karambekar', 'Ninad Mahesh Karambekar', 'karambekarninad@gmail.com', '8411023153', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000691', 'Bharati Vikas', 'Mali', 'Bharati Vikas Mali', 'bharti@gmail.com', '9404411911', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000690', 'Ashish Vijaykumar', 'Debsikdar', 'Ashish Vijaykumar Debsikdar', 'ashishdebdikdar@gmail.com', '9890796352', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000689', 'Priyanka S', 'Sarnaik', 'Priyanka S Sarnaik', 'sweety.sarnaik55@gmail.com', '8888123942', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000688', 'NikitaDhanaji', 'Jadhav', 'NikitaDhanajiJadhav', 'nikitaas143@gmail.com', '9405073554', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000687', 'Rohan Manoj', 'Bele', 'Rohan Manoj Bele', 'belerohan2120@gmail.com', '8668652240', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000686', 'Pranav Bhaskar', 'Patil', 'Pranav Bhaskar Patil', 'pranavpatil090@gmail.com', '7972517044', 'Basic', 'expired', 'expired', '377', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000684', 'Omkar Mohan', 'Lohana', 'Omkar Mohan Lohana', 'lohanaomkar07@gmail.com', '8208051400', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000683', 'Vinayak Vilas', 'Dudhal', 'Vinayak Vilas Dudhal', 'vinayakdudhal@gmail.com', '7020308547', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000682', 'ChandrakantMallikarjun', 'Hiremath', 'ChandrakantMallikarjunHiremath', 'chandrakant.hiremath7@gmail.com', '9130994999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000681', 'Naman Mahesh', 'Shah', 'Naman Mahesh Shah', 'namanmshah89@gmail.com', '9960660333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000680', 'Sagar Vasant', 'Hasabe', 'Sagar Vasant Hasabe', 'sagar@gmail.com', '9970175991', 'Premium', 'active', 'active', '522', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000679', 'Rahul', 'Jagtap', 'Rahul Jagtap', 'jagtaprahul@gmail.com', '9975104666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000678', 'Shraddha Ranjeet', 'Rupnar-Hankare', 'Shraddha Ranjeet Rupnar-Hankare', 'drshraddhahankare@gmail.com', '8830039945', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000677', 'Ranjeet Balasaheb', 'Rupnar', 'Ranjeet Balasaheb Rupnar', 'ranjeetrupnar26@gmail.com', '8421738178', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000676', 'PrashantBijaykumar', 'Bhosale', 'PrashantBijaykumarBhosale', 'prashant.bhosale70@gmail.com', '9545339322', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000675', 'Riya Deepak', 'Mishra', 'Riya Deepak Mishra', 'mishrariya543@gmail.com', '7757067720', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000674', 'Vivek B', 'Mahajan', 'Vivek B Mahajan', 'govivek5396@gmail.com', '9673622636', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000673', 'Sanket Raghunath', 'Patil', 'Sanket Raghunath Patil', 'sanketpatil3990@gmail.com', '9423565711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000672', 'Amruta Shreyas', 'Kale', 'Amruta Shreyas Kale', 'amrutaskore@gmail.com', '9011456303', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000671', 'Pruthviraj Sharad', 'Jadhav', 'Pruthviraj Sharad Jadhav', 'psjadhav9595@gmail.com', '7775920534', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000670', 'Pooja Gaurav', 'Gangai', 'Pooja Gaurav Gangai', 'burlepooja7@gmail.com', '9168018658', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000669', 'Rucheka R', 'Verma', 'Rucheka R Verma', 'ruchiverma2804@gmail.com', '9980618501', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000668', 'Chaitanya Vijay', 'Todkar', 'Chaitanya Vijay Todkar', 'ctodkar20@gmail.com', '8149697482', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000667', 'Umakant Shrigopal', 'Sarada', 'Umakant Shrigopal Sarada', 'uk2sarada@gmail.com', '9823782777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000666', 'Suvarna Vinayak', 'Shinde', 'Suvarna Vinayak Shinde', 'suvarna3188@gmail.com', '8108361114', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000665', 'Vinayak Murlidhar', 'Shinde', 'Vinayak Murlidhar Shinde', 'vinayak.shinde1001@gmail.com', '9850533777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000664', 'Shreyas Mahesh', 'Dhotre', 'Shreyas Mahesh Dhotre', 'shreyasdhotre007@gmail.com', '8080161423', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000663', 'MadanAnandraa', 'Patil', 'MadanAnandraa Patil', 'patilmadan.9999@gmail.com', '9975609999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000662', 'Manish Pradeep', 'Goyal', 'Manish Pradeep Goyal', 'manishgoyal015@gmail.com', '9960977095', 'Premium', 'active', 'active', '161', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000661', 'Sandip Eknath', 'Kamble', 'Sandip EknathKamble', 'sandipkamble5100@gmail.com', '7972285630', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000660', 'Gaurav a', 'Patil', 'Gaurav aPatil', 'gauravpatil1001@gmail.com', '9021101001', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000659', 'Mandar Madhav', 'Tanawade', 'Mandar MadhavTanawade', 'mandart75@gmail.com', '9850637631', 'Basic', 'active', 'active', '212', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000658', 'Alim Firoj', 'Pathan', 'Alim Firoj Pathan', 'alimpathan789@gmail.com', '8421844554', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000657', 'NehaAjinkya', 'Nagargoje', 'NehaAjinkya Nagargoje', 'patil_neha92@gmail.com', '9867207942', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000656', 'Atul Deepak', 'Kelkar', 'Atul Deepak Kelkar', 'atskelkar@gmail.com', '8275821747', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000655', 'Srushti Laxman', 'Khandekar', 'Srushti Laxman Khandekar', 'srushtikhandekar2003@gmail.com', '9156638801', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000654', 'Kunal Laxman', 'Khandekar', 'Kunal Laxman Khandekar', 'kkhandekar@gmail.com', '8669038253', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000653', 'Sunil S', 'Shetty', 'Sunil S Shetty', 'sunilsunshetty5@rediffmail.com', '9820213452', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000652', 'Vishal Mahesh', 'Ashtekar', 'Vishal Mahesh Ashtekar', 'ashtekarvm1999@gmail.com', '9673487909', 'Premium', 'active', 'active', '317', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000651', 'Pravin Chandrakant', 'Mandavkar', 'Pravin Chandrakant Mandavkar', 'pmandavkar867@gmail.com', '8530935964', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000650', 'Vinit Dinkarrao', 'Patil', 'Vinit Dinkarrao Patil', 'vinitp23@gmail.com', '9923769895', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000649', 'Shantanu Sham', 'Dudani', 'Shantanu Sham Dudani', 'shantanu7892@gmail.com', '9765020876', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000648', 'Parshava Nitin', 'Kothari', 'Parshava Nitin Kothari', 'parshwakothari@gmail.com', '8275850600', 'Basic', 'active', 'active', '487', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000647', 'Sahil Khanmir', 'Patil', 'Sahil Khanmir Patil', 'sahilkp212@gmail.com', '8208236796', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000646', 'MaheshM', 'Madane', 'MaheshM Madane', 'madanemahesh9921@gmail.com', '9421401792', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000645', 'Ankita Chetan', 'Patane', 'Ankita Chetan Patane', 'ankitapatane@gmail.com', '8698242195', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000644', 'Hruday Teja', 'Surla', 'Hruday Teja Surla', 'hrudayteja97@gmail.com', '9493429959', 'Basic', 'active', 'active', '482', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000643', 'Pratiksha Sunil', 'Patil', 'Pratiksha Sunil Patil', 'pratiksha.patil2908@gmail.com', '7350294545', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000642', 'RahulMadhukar', 'Vankhande', 'RahulMadhukar Vankhande', 'rahulvankhande@gmail.com', '9850886506', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000641', 'Chaitanya Siddharth', 'Mane', 'Chaitanya Siddharth Mane', 'manechaitnya182005@gmail.com', '9284105041', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000640', 'Atharva Shital', 'Karnale', 'Atharva Shital Karnale', 'atharvkarnale449@gmail.com', '8261067050', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000639', 'Parth Shital', 'Karnale', 'Parth Shital Karnale', 'parthkarnale@gmail.com', '7558656032', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000638', 'Ambarnath Manohar', 'Shinde', 'Ambarnath Manohar Shinde', 'ambar11480@gmail.com', '9822430678', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000637', 'YashMukul', 'Parikh', 'YashMukulParikh', 'yashparikh@gmail.com', '9284635945', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000636', 'Shreyas Sunil', 'Kale', 'Shreyas Sunil Kale', 'kshreyas8289@gmail.com', '9307584709', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000635', 'Sameer B', 'Birnale', 'Sameer B Birnale', 'sameerbbirnale@gmail.com', '9373759595', 'Basic', 'active', 'active', '114', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000634', 'Rohit A', 'Phadke', 'Rohit A Phadke', 'rohitp94@gmail.com', '9860012737', 'Basic', 'expired', 'expired', '127', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000633', 'Nidhi Sourabh', 'Patwardhan', 'Nidhi Sourabh Patwardhan', 'aiimsnidhi@gmail.com', '8080135100', 'Basic', 'active', 'active', '43', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000632', 'SourabhDileep', 'Patwardhan', 'SourabhDileepPatwardhan', 'patwardhan.sourabh@gmail.com', '9404705777', 'Basic', 'active', 'active', '41', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000631', 'Aditya Arun', 'Ghatage', 'Aditya Arun Ghatage', 'adityaghatage@gmail.com', '9011252030', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000630', 'Prathamesh Vishwas', 'Phadke', 'Prathamesh Vishwas Phadke', 'prathameshphadke2000@gmail.com', '8600080022', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000629', 'Pratiksha Makarand', 'Jadhav', 'Pratiksha Makarand Jadhav', 'pratikshajadhav@gmail.com', '7720076610', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000628', 'Rohan Sakharam', 'Mahadik', 'Rohan Sakharam Mahadik', 'rohansmahadik@gmail.com', '7276977373', 'Basic', 'about_to_expire', 'about_to_expire', '535', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000627', 'Meet Mahendra', 'Tejwani', 'Meet Mahendra Tejwani', 'meettejwani7200@gmail.com', '9066667255', 'Basic', 'active', 'active', '186', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000626', 'KunalRajesh', 'Gidwani', 'KunalRajeshGidwani', 'kunalgidwani.sh@gmail.com', '9519199171', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000625', 'Anirudh Arun', 'Edavannavar', 'Anirudh Arun Edavannavar', 'anirudhedavannavar@gmail.com', '9921789199', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000624', 'Neha Sanjay', 'Palkar', 'Neha Sanjay Palkar', 'nehapalkar@gmail.com', '9975736243', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000623', 'Shubham Sanjay', 'Potdar', 'Shubham Sanjay Potdar', 'shubhampotdar1012@gmail.com', '7972331261', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000622', 'Sandeep Sukumar', 'Patil', 'Sandeep Sukumar Patil', 'patil_sandeep1986@yahoo.com', '9960388813', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000621', 'Rohan Sandeep', 'Patil', 'Rohan Sandeep Patil', 'hotelorchidpureveg@gmail.com', '8668686772', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000620', 'Aniket Vinod', 'Patil', 'Aniket Vinod Patil', 'patila25@gmail.com', '9021555533', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000619', 'Rushikesh Deepak', 'Jadhav', 'Rushikesh Deepak Jadhav', 'rushikesh@gmail.com', '9922570444', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000618', 'Rohan Shivaji', 'Dange', 'Rohan Shivaji Dange', 'rohandange@gmail.com', '9552877464', 'Basic', 'active', 'active', '339', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000617', 'Hajra Javed', 'Nadaf', 'Hajra Javed Nadaf', 'hajranadaf@gmail.com', '7588235204', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000616', 'Mohasin Rasul', 'Shaikh', 'Mohasin Rasul Shaikh', 'mohasinshaikh1915@gmail.com', '9096561469', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000615', 'Ishita Ghanshyam', 'Shah', 'Ishita Ghanshyam Shah', 'ishitas@gmail.com', '9420706334', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000614', 'Nitya Laxmikant', 'Bhattad', 'Nitya Laxmikant Bhattad', 'nityab@gmail.com', '9325833267', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000613', 'PravinDinkar', 'Sawant', 'PravinDinkar Sawant', 'prav_sawant@yahoo.com', '9673733234', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000612', 'Yashwant Balkrishna', 'Gosavi', 'Yashwant Balkrishna Gosavi', 'gosaviyashwant30@gmail.com', '9673893548', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000611', 'Dattatray Bhagwan', 'Patil', 'Dattatray BhagwanPatil', 'dattatrayp@gmail.com', '8830210426', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000610', 'Aditya Shrihant', 'Deshpande', 'Aditya ShrihantDeshpande', 'adityad@gmail.com', '9422040290', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000609', 'Sourabh Basveshwar', 'Adgale', 'Sourabh BasveshwarAdgale', 'sourabhadgale222@gmail.com', '7083321152', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000608', 'Varadraj R', 'Sarda', 'Varadraj R Sarda', 'sardavaradraj@gmail.com', '9823100257', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000607', 'SmrutiSanjay', 'Choudhari', 'SmrutiSanjay Choudhari', 'smruti.choudhari@gmail.com', '8830176618', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000606', 'Ananya A', 'Agarwal', 'Ananya A Agarwal', 'anayaagarwal@gmail.com', '9956854164', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000605', 'Swaroop S', 'Gavali', 'Swaroop S Gavali', 'swaroop.gavali@gmail.com', '9372755755', 'Basic', 'expired', 'expired', '121', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000604', 'Rishikesh Jaysing', 'Pol', 'Rishikesh Jaysing Pol', 'rishikeshpol777@gmail.com', '9766386263', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000603', 'Mitali', 'Singh', 'Mitali Singh', 'mitalisingh@gmail.com', '7488766858', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000602', 'Ranveer S', 'Mohite', 'Ranveer S Mohite', 'ranveerm@gmail.com', '9637211009', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000601', 'Hritikesh Ajay', 'Dhanwani', 'Hritikesh Ajay Dhanwani', '1313ritikeshdhanwani@gmail.com', '9404667818', 'Premium', 'active', 'active', '238', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000600', 'Omkar Mohanlal', 'Kukreja', 'Omkar Mohanlal Kukreja', 'omkarkukreja@gmail.com', '9931737711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000599', 'Amogh', 'Kulkarni', 'Amogh Kulkarni', 'amoghmi27@gmail.com', '8884777017', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000598', 'Shardul Sandeep', 'Kharkande', 'Shardul Sandeep Kharkande', 'shardulkharkande1@gmail.com', '9765650535', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000597', 'Akash Ramdas', 'Vibhute', 'Akash Ramdas Vibhute', 'akashvibhute18@gmail.com', '7020903726', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000596', 'MuzamilShabbir', 'Bargir', 'MuzamilShabbir Bargir', 'muzamilk564@gmail.com', '9860605086', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000595', 'Akhilesh Appasaheb', 'Thorat', 'Akhilesh AppasahebThorat', 'akhileshthorat07@gmail.com', '9850921483', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000594', 'Abhijeet Sambhajirao', 'Khade', 'Abhijeet Sambhajirao Khade', 'erabhijeetkhade201314@gmail.com', '7020738509', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000593', 'Omkar Arun', 'Pattanshetti', 'Omkar Arun Pattanshetti', 'omkarpattanshetti@gmail.com', '7447525154', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000592', 'VijayshreeAshish', 'Gadve', 'VijayshreeAshish Gadve', 'vagadve@gmail.com', '9321859255', 'Premium', 'active', 'active', '490', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000591', 'Zamin Nazir', 'Bhat', 'Zamin Nazir Bhat', 'zaminbhat76@gmail.com', '6005642931', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000590', 'Bhushan Kirtikumar', 'Chamkale', 'Bhushan Kirtikumar Chamkale', 'bhushan.chamakale07@gmail.com', '9172466392', 'Basic', 'active', 'active', '142', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000589', 'Yashraj jalindar', 'patil', 'Yashraj jalindar patil', 'yashrajpatil654@gmail.com', '9730781763', 'Basic', 'active', 'active', '141', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000588', 'Sanna', 'Mushtaq', 'Sanna Mushtaq', 'sanna463@gmail.com', '9149725597', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000587', 'UmangRahul', 'Shah', 'UmangRahulShah', 'umangshah956@gmail.com', '9372041948', 'Basic', 'active', 'active', '378', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000586', 'Saaket Balram', 'Basrani', 'Saaket Balram Basrani', 'saaketbbasrani@gmail.com', '8788447076', 'Basic', 'active', 'active', '373', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000585', 'Krishnakumar M', 'Sarda', 'Krishnakumar M Sarda', 'krishnakumarmnsarda@gmail.com', '9372101555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000584', 'Ramesh Appasaheb', 'Ningnure', 'Ramesh Appasaheb Ningnure', 'sanjay.ninganure1@gmail.com', '9370085008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000583', 'Siddhi Sunil', 'Doshi', 'Siddhi Sunil Doshi', 'siddhid1995@gmail.com', '9421218681', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000582', 'Aishwarya', 'Bawankar', 'Aishwarya Bawankar', 'isdsaishwairya@gmail.com', '9307680450', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000581', 'Gourav Laxman', 'Bhalerao', 'Gourav Laxman Bhalerao', 'bhaleraogaurav14@gmail.com', '7057297941', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000580', 'Sandeep Kisanrao', 'Bhagwat', 'Sandeep Kisanrao Bhagwat', 'sandeep91270@gmail.com', '9702137773', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000579', 'Om Sunil', 'Bhosale', 'Om Sunil Bhosale', 'omsb@gmail.com', '9096545939', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000578', 'Sunil Vilash', 'Bhosale', 'Sunil Vilash Bhosale', 'sunilvb@gmail.com', '7972633730', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000577', 'Shraddha Gopal', 'Somani', 'Shraddha Gopal Somani', 'shraddha.somani46@gmail.com', '9665040767', 'Basic', 'active', 'active', '531', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000576', 'SuryakantKumar', 'Sakhalkar', 'SuryakantKumarSakhalkar', 'sakhalkarsuresh@gmail.com', '7304505252', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000575', 'Dhanshri Bhauso', 'Patil', 'Dhanshri Bhauso Patil', 'dhanshripatil1808@gmail.com', '9503838002', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000574', 'Vidya Arun', 'More', 'Vidya Arun More', 'morevidya75@gmail.com', '9833589512', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000573', 'Shivraj Nagesh', 'Gurav', 'Shivraj Nagesh Gurav', 'shivrajng@gmail.com', '7841812621', 'Basic', 'active', 'active', '247', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000572', 'Omkar Sambhaji', 'Lawate', 'Omkar Sambhaji Lawate', 'omkarlawate126@gmail.com', '9834434656', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000571', 'Darshan Pramod', 'Patil', 'Darshan Pramod Patil', 'darshanpatil@gmail.com', '9404028089', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000570', 'Soumya JK', 'Shirguppe', 'Soumya JK Shirguppe', 'soumyashirguppe55@gmail.com', '9767576888', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000569', 'Shreya A', 'Bisht', 'Shreya A Bisht', 'bistshreya55@gmail.com', '9923180482', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000568', 'Tejas Umesh', 'Mahamuni', 'Tejas Umesh Mahamuni', 'tejasmahamuni@gmail.com', '8983214147', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000567', 'Pooja Mahesh', 'Malu', 'Pooja Mahesh Malu', 'poojaheda_2006@gmail.com', '7053577577', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000566', 'Harsh Vinod', 'Ahuja', 'Harsh Vinod Ahuja', 'harshahuja7444@gmail.com', '9794993444', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000565', 'Ashish Suresh', 'Shah', 'Ashish Suresh Shah', 'ashish.shah1287@gmail.com', '9823081810', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000564', 'Ashish S', 'Gadve', 'Ashish S Gadve', 'drashishsgadve@gmail.com', '9422406478', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000563', 'AshishSunil', 'Sukate', 'AshishSunil Sukate', 'ashish.sukate@gmail.com', '8793602006', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000562', 'Akshay Subhash', 'Patil', 'Akshay Subhash Patil', 'akshaypatil9858@gmail.com', '7743999079', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000561', 'Madhavi Mahesh', 'Mandle', 'Madhavi MaheshMandle', 'madhavimadane2513@gmail.com', '9370801969', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000560', 'Shahrukh', 'Pathan', 'Shahrukh Pathan', 'ashahrukhsp@gmail.com', '7303060903', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000559', 'Bhauso Jingonda', 'Patil', 'Bhauso JingondaPatil', 'bhausopatil4@gmail.com', '9403137811', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000558', 'Arvind Bapusaheb', 'Khot', 'Arvind Bapusaheb Khot', 'khot.ab17@gmail.com', '8010727111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000557', 'HarshadSanjay', 'Desai', 'HarshadSanjay Desai', 'desai41293@gmail.com', '7775018389', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000556', 'Shubham Sachin', 'Dol', 'Shubham Sachin Dol', 'shubhamdol7@gmail.com', '8888325555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000555', 'Atulya Shubham', 'Dol', 'Atulya Shubham Dol', 'atulyashah96@gmail.com', '7741974447', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000554', 'Sachin Ashok', 'Chougule', 'Sachin Ashok Chougule', 'sachinc@gmail.com', '9881299990', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000553', 'Mayur P', 'Londhe', 'Mayur P Londhe', 'mayurl@gmail.com', '8855081310', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000552', 'Rohit R', 'Gidde', 'Rohit R Gidde', 'gidderohit64@gmail.com', '9623499996', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000551', 'Vrushabh', 'Shah', 'Vrushabh Shah', 'vrushabhs@gmail.com', '9168506165', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000550', 'Rahul Balasaheb', 'Rokade', 'Rahul Balasaheb Rokade', 'rahulrokade07@gmail.com', '9403782816', 'Basic', 'expired', 'expired', '383', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000549', 'Swapna', 'Sandigalla', 'Swapna Sandigalla', 'sandiswapna86@gmail.com', '7057251983', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000548', 'Vikrant R', 'Shirgave', 'Vikrant R Shirgave', 'vikrants@gmail.com', '8307177331', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000547', 'Tanvi Ulhar', 'Kulkarni', 'Tanvi Ulhar Kulkarni', 'tanvikulkarni2999@gmail.com', '8412845259', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000546', 'Navid', 'Shaikh', 'Navid Shaikh', 'shaikhnk1992@gmail.com', '8329361731', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000545', 'Sarang', 'Gosavi', 'Sarang Gosavi', 'saranggosavi14@gmail.com', '9923403801', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000544', 'Vyoma Aniruddha', 'Deo', 'Vyoma Aniruddha Deo', 'vyomau@gmail.com', '7020297473', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000543', 'Sarvesh Mukund', 'Bajaj', 'Sarvesh Mukund Bajaj', 'sarveshbajaj@gmail.com', '7350054499', 'Basic', 'active', 'active', '196', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000542', 'AnaghaPavanraj', 'Shinde', 'AnaghaPavanraj Shinde', 'anaghapavan2@gmail.com', '7620816278', 'Premium', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000541', 'Shalaka S', 'Somani', 'Shalaka S Somani', 'ar.shalaka@somaniae.in', '9960269089', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000540', 'Sunil Muragyappa', 'Chougule', 'Sunil Muragyappa Chougule', 'sunilchougule@gmail.com', '9765814309', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000539', 'Shrenik Sunil', 'Halunde', 'Shrenik Sunil Halunde', 'shalunde3@gmail.com', '9762636458', 'Premium', 'active', 'active', '430', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000538', 'Parshwa Rajendra', 'Mench', 'Parshwa Rajendra Mench', 'parshwamench22@gmail.com', '8806881188', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000537', 'KuberM', 'Khilare', 'KuberMKhilare', 'kuberkbsc@gmail.com', '9764943534', 'Premium', 'active', 'active', '301', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000536', 'Siddarth Ravi', 'Halaswamy', 'Siddarth Ravi Halaswamy', 'siddharthhalaswamy@gmail.com', '8329416642', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000535', 'Tasneem Shahid', 'Fulara', 'Tasneem Shahid Fulara', 'tasneem.fulara@gmail.com', '8329775522', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000534', 'Atharv Achut', 'Kanitkar', 'Atharv Achut Kanitkar', 'atharvkanitkar@gmail.com', '7709784057', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000533', 'Mahesh Sambhaji', 'Dhotre', 'Mahesh Sambhaji Dhotre', 'maheshdhotre73@gmail.com', '9404670515', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000532', 'Altaf Nijam', 'Mulani', 'Altaf Nijam Mulani', 'altafmulani@gmail.com', '9422040157', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000531', 'Manali S', 'Joshi', 'Manali S Joshi', 'joshimanali033@gmail.com', '9881010520', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000530', 'Vinayak Suresh', 'Vaidya', 'Vinayak Suresh Vaidya', 'vinayakvaidya@gmail.com', '7385361086', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000529', 'Khushboo Vipul', 'Shah', 'Khushboo Vipul Shah', 'khushbooshah2398@gmail.com', '9075030530', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000528', 'Sameera Karan', 'Dharamsi', 'Sameera Karan Dharamsi', 'sameeramomaya05@gmail.com', '9833249824', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000527', 'Amit S', 'Dol', 'Amit S Dol', 'amitdol555@gmail.com', '9822828555', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000526', 'AbhijitBalaso', 'Koli', 'AbhijitBalasoKoli', 'abhik188@gmail.com', '9765242405', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000525', 'Prakash Dnyandev', 'Raut', 'Prakash Dnyandev Raut', 'rautprakash46@gmail.com', '8623870550', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000524', 'Rohit Pandit', 'Jadhav', 'Rohit Pandit Jadhav', 'rohit@gmail.com', '9767673006', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000523', 'Girish Shankar', 'Patharwat', 'Girish Shankar Patharwat', 'girijyo143@gmail.com', '9156227777', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000522', 'Sejal Sunil', 'Khutale', 'Sejal Sunil Khutale', 'sejalkhutale@gmail.com', '8329787974', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000521', 'Sohel Daud', 'Shaikh', 'Sohel Daud Shaikh', 'sohelshaikh23Aug@gmail.com', '9689731920', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000520', 'Arati Mahesh', 'Dhotre', 'Arati Mahesh Dhotre', 'aratidhotare@gmail.com', '9404670491', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000519', 'Vasim Mahammad', 'Naik', 'Vasim Mahammad Naik', 'naikwasim700@gmail.com', '7776001605', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000518', 'Aditya Madhav', 'Patwardhan', 'Aditya Madhav Patwardhan', 'adityapatwardhan16@gmail.com', '9960968899', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000517', 'Swapnil Shivaji', 'Mane', 'Swapnil Shivaji Mane', 'swapnilmane1@gmail.com', '9764926644', 'Basic', 'active', 'active', '138', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000516', 'Sheetal Santosh', 'Pawar', 'Sheetal Santosh Pawar', 'nikkam.sheetal@gmail.com', '7709261640', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000515', 'Santosh Shivaji', 'Pawar', 'Santosh Shivaji Pawar', 'santoshpawar0404@gmail.com', '9112175313', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000514', 'Ankita Sudhir', 'Mohite', 'Ankita Sudhir Mohite', 'ankumohit@gmail.com', '7666631006', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000513', 'ShreyashKuber', 'Patil', 'ShreyashKuber Patil', 'shreyashpatil7056@gmail.com', '8805058621', 'Premium', 'active', 'active', '143', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000512', 'Jyoti D', 'Ghorpade', 'Jyoti D Ghorpade', 'jyodeepakghorpade@gmail.com', '9534342999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000510', 'Shanesh Dnyandev', 'Mane', 'Shanesh DnyandevMane', 'shanesh.mane@gmail.com', '9421858683', 'Basic', 'active', 'active', '294', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000509', 'Sanjay Sampatrao', 'Pawar', 'Sanjay Sampatrao Pawar', 'sanjaypawar876@gmail.com', '7775901999', 'Basic', 'about_to_expire', 'about_to_expire', '240', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000508', 'Pruthviraj Mahendra', 'Mankar', 'Pruthviraj MahendraMankar', 'pruthvirajmankar467@gmail.com', '7767975794', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000507', 'Shambhavi Prasad', 'Kulkarni', 'Shambhavi Prasad Kulkarni', 'shambhavikulkarni@gmail.com', '9730600956', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000506', 'AditiPrasad', 'Kulkarni', 'AditiPrasad Kulkarni', 'aditikulkarni@gmail.com', '8888801102', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000505', 'Pritish Prasad', 'Kulkarni', 'Pritish Prasad Kulkarni', 'pritish.kulkarni13@gmail.com', '7972975898', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000504', 'Dhanesh Vijay', 'Narayane', 'Dhanesh Vijay Narayane', 'dhanesh.narayane@gmail.com', '9765215252', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000503', 'Vaibhav V', 'Patil', 'Vaibhav V Patil', 'vaibhavvpatil@gmail.com', '9822734243', 'Basic', 'active', 'active', '57', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000502', 'Manoj Tukaram', 'Kandkar', 'Manoj Tukaram Kandkar', 'manoj.kandkar18@gmail.com', '7741809778', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000501', 'Swapnil Satish', 'Mali', 'Swapnil Satish Mali', 'swapnilmali2700@gmail.com', '7219585227', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000500', 'Jayashree Vishnu', 'Sawant', 'Jayashree Vishnu Sawant', 'jayshruti99@gmail.com', '9226479033', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000499', 'Kaushal U', 'Shah', 'Kaushal U Shah', 'kaushalshah@gmail.com', '8805755551', 'Premium', 'active', 'active', '47', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000498', 'Ketan Anil', 'Ghugare', 'Ketan Anil Ghugare', 'ketanghugare0208@gmail.com', '9766214421', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000497', 'Ashish Uday', 'Pawar', 'Ashish Uday Pawar', 'ashish027@gmail.com', '8379966999', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000495', 'Bhumi Ketan', 'Vamja', 'Bhumi Ketan Vamja', 'bhumivamja9@gmail.com', '8956269009', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000494', 'Priyanka Jaykumar', 'Jani', 'Priyanka Jaykumar Jani', 'priyankakatdare2016@gmail.com', '9420588888', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000493', 'Prathamesh R', 'Mehta', 'Prathamesh R Mehta', 'prathmeshmehta@gmail.com', '8494852999', 'Basic', 'active', 'active', '25', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000492', 'Shubhangi Deepak', 'Mali', 'Shubhangi Deepak Mali', 'mshubh17@gmail.com', '7276527111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000491', 'Chetan Sureshchandra', 'Shinde', 'Chetan Sureshchandra Shinde', 'csshinde927@gmail.com', '9372615199', 'Basic', 'active', 'active', '146', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000490', 'Abhijeet Rajendra', 'Misal', 'Abhijeet Rajendra Misal', 'abhijeetrmisal@gmail.com', '8007600767', 'Basic', 'active', 'active', '498', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000489', 'Ashwini Sakharam', 'Mahadik', 'Ashwini Sakharam Mahadik', 'ashusmahadik@gmail.com', '9422040279', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000488', 'Shreyas Kamalakar', 'Lokhande', 'Shreyas Kamalakar Lokhande', 'shreyaslokhandes@gmail.com', '8446851468', 'Basic', 'active', 'active', '398', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000487', 'Digambar Raju', 'Jadhav', 'Digambar Raju Jadhav', 'digs860@gmail.com', '7030006666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000486', 'Gauri Pradip', 'Nemani', 'Gauri Pradip Nemani', 'nemanigauri@gmail.com', '9359957066', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000485', 'AsifLiyakat', 'Baganikar', 'AsifLiyakatBaganikar', 'asif@gmail.com', '9325711117', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000484', 'Mrunal Mayur', 'Chougule', 'Mrunal Mayur Chougule', 'mrunalchougule14151@gmail.com', '7841913709', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000483', 'Komal Sagar', 'Marda', 'Komal Sagar Marda', 'komalnloya306@gmail.com', '9049779977', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000482', 'Komal Indrajeet', 'Bhosale', 'Komal Indrajeet Bhosale', 'kibhosale77@gmail.com', '9168276818', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000481', 'Pratik B', 'Yadav', 'Pratik B Yadav', 'pratikyadav@gmail.com', '7020901263', 'Premium', 'active', 'active', '88', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000480', 'Shrreya Sunil', 'Malu', 'Shrreya Sunil Malu', 'shrreyamalu01@gmail.com', '9049811311', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000479', 'Satish Hindurao', 'Shinde', 'Satish Hindurao Shinde', 'satishshinde@gmail.com', '9028100100', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000478', 'Ashok Vasant', 'Ranawat', 'Ashok Vasant Ranawat', 'ashokranawat13@gmail.com', '9922199004', 'Premium', 'about_to_expire', 'about_to_expire', '166', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000477', 'Prathamesh Basweshwar', 'Satpute', 'Prathamesh Basweshwar Satpute', 'satputep7@Gmail.com', '9117174777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000476', 'Sajidanwar Rashid', 'Momin', 'Sajidanwar Rashid Momin', 'sajidmomin75@gmail.com', '9545290575', 'Basic', 'active', 'active', '481', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000475', 'Prakash Yallappa', 'Zende', 'Prakash Yallappa Zende', 'Prakashzende259@gmail.com', '9766336224', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000474', 'RajdeepArun', 'Menkar', 'RajdeepArunMenkar', 'rajdpamenkar@gmail.com', '8208066383', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000473', 'Bhavika kaushal', 'Shah', 'Bhavika kaushal Shah', 'bhavikalodaya@gmail.com', '9552771155', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000472', 'Subhash Sadashivrao', 'Choudhari', 'Subhash Sadashivrao Choudhari', 'subhashchoudhari@gmail.com', '9975434143', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000471', 'Pavan Sureshchandra', 'Shinde', 'Pavan Sureshchandra Shinde', 'pavanshinde@gmail.com', '9168975888', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000470', 'Pradnya Sandesh', 'Chinchwade', 'Pradnya Sandesh Chinchwade', 'pradnyawadkar9099@gmail.com', '9096411709', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000469', 'Irfan Mubarak', 'Tamboli', 'Irfan Mubarak Tamboli', 'irfantamboli32@gmail.com', '8087327574', 'Basic', 'active', 'active', '87', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000468', 'Vishwesh Satish', 'Deshpande', 'Vishwesh Satish Deshpande', 'vishwesh2826@gmail.com', '9422407882', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000467', 'Rahul Dattatray', 'Patil', 'Rahul Dattatray Patil', 'patilrahul.sangli@hotmail.com', '9579578784', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000466', 'Sohan Ramesh', 'Kulkarni', 'Sohan Ramesh Kulkarni', 'sohankulkarni070@gmail.com', '7397998378', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000465', 'Varadraj S', 'Patil', 'Varadraj S Patil', 'varadrajpatil110@gmail.com', '7219552333', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000464', 'Nilesh Subhashrao', 'Masare', 'Nilesh Subhashrao Masare', 'nileshmasare@gmail.com', '9890777065', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000463', 'Salma Jafer', 'Devjani', 'Salma Jafer Devjani', 'salmadevjani@gmail.com', '9404285355', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000462', 'Sunita Satish', 'Patil', 'Sunita Satish Patil', 'advsunitapatil@gmail.com', '9049062611', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000461', 'Akhilesh Suhas', 'Belvalkar', 'Akhilesh Suhas Belvalkar', 'akhilesh.belvalkar@gmail.com', '8446235552', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000460', 'Ashish Shrirang', 'Gokhale', 'Ashish Shrirang Gokhale', 'ashish@siapl.com', '9011011450', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000459', 'Nitin s', 'Chougule', 'Nitin sChougule', 'nickysony@gmail.com', '9890139817', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000458', 'Rushikesh Sunil', 'Bhosale', 'Rushikesh Sunil Bhosale', 'bhosalerushikesh21@gmail.com', '9764374999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000457', 'Amey Ajay', 'Jadhav', 'Amey AjayJadhav', 'amey@jsonsfoundry.com', '9423566149', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000456', 'Kishor Pandit', 'Mane', 'Kishor Pandit Mane', 'kishor171987@gmail.com', '8605932346', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000455', 'MangeshMaruti', 'Nikam', 'MangeshMaruti Nikam', 'mangeshnikam98@gmail.com', '7676319696', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000454', 'Ashish Jayant', 'Jumrani', 'Ashish Jayant Jumrani', 'ashishjumrani@gmail.com', '9665331611', 'Basic', 'active', 'active', '361', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000453', 'Janhavi Sunil', 'Karmarkar', 'Janhavi Sunil Karmarkar', 'jan.karmarkar@gmail.com', '9503994545', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000452', 'Rahul Mahadev', 'Thorat', 'Rahul Mahadev Thorat', 'rahulthorat@gmail.com', '9823650378', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000451', 'Gouri Umesh', 'Bhoi', 'Gouri Umesh Bhoi', 'drgouriumeshbhoi1910@gmail.com', '9107111777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000450', 'Karan Anant', 'Sawant', 'Karan Anant Sawant', 'karan6638@gmail.com', '7350838682', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000449', 'Ram Rahul', 'Dodiya', 'Ram Rahul Dodiya', 'ramdodia.57@gmail.com', '8080064698', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000448', 'Balaji Suresh', 'Jadhav', 'Balaji Suresh Jadhav', 'balaji.jadhav700@gmail.com', '7517911711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000447', 'Ritesh Jayprakash', 'Sodhani', 'Ritesh Jayprakash Sodhani', 'riteshsodhani@gmail.com', '7507322771', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000445', 'Manali maruti', 'Kulkarni', 'Manali maruti Kulkarni', 'camanalikulkarni@gmail.com', '8999448175', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000444', 'Rajeev Pravin', 'Chavan', 'Rajeev Pravin Chavan', 'rajeevchavan@gmail.com', '9225810377', 'Basic', 'expired', 'expired', '442', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000443', 'Aditya Dilip', 'Raikar', 'Aditya Dilip Raikar', 'adityaraikarsk@gmail.com', '8983759666', 'Basic', 'expired', 'expired', '453', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000442', 'Shoaib Shakil', 'Pakhali', 'Shoaib Shakil Pakhali', 'pakhalishoieb7000@gmail.com', '9834823637', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000441', 'Hrishikesh', 'Karade', 'Hrishikesh Karade', 'hrishikesh8393@gmail.com', '7756038393', 'Basic', 'expired', 'expired', '413', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000440', 'Akshada Yogesh', 'Chavan', 'Akshada Yogesh Chavan', 'akshadachavan1989@gmail.com', '9579517111', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000439', 'SimranRanjit', 'Bhatia', 'SimranRanjit Bhatia', 'simranbhatia2205@gmail.com', '8686162777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000438', 'Nishad Bharat', 'Bhosale', 'Nishad Bharat Bhosale', 'bhosalenishad36@gmail.com', '7262838477', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000437', 'Shilpa S', 'Nadkarni', 'Shilpa S Nadkarni', 'nadkarnishilpa@gmail.com', '9765267153', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000436', 'Veena Sameer', 'Kamble', 'Veena Sameer Kamble', 'vklevarna@gmail.com', '9619228592', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000435', 'Devayanee Babasaheb', 'Gunjate', 'Devayanee Babasaheb Gunjate', 'diu.gunjate@gmail.com', '9764975955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000434', 'TejasPradeep', 'Mohite', 'TejasPradeepMohite', 'mohitetejas1118@gmail.com', '8149095970', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000433', 'Shreyas Ganesh', 'Velhal', 'Shreyas Ganesh Velhal', 'shreyasvelhal1555@gmail.com', '7447575768', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000432', 'Sujit Shivajirao', 'Patil', 'Sujit Shivajirao Patil', 'aroushengineers@gmail.com', '9370432636', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000431', 'Shakir Razak', 'Fulara', 'Shakir Razak Fulara', 'shakir.fulara@gmail.com', '9225822166', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000430', 'Ashwin', 'Gidwani', 'Ashwin Gidwani', 'ashwingidwani@gmail.com', '9823397789', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000429', 'Sara Shakir', 'Fulara', 'Sara Shakir Fulara', 'sara.fulara@gmail.com', '9118512929', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000428', 'Ravindra', 'Walvekar', 'Ravindra Walvekar', 'ravindrawalvekar@gmail.com', '9822538610', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000427', 'Radhika Vishwajeet', 'Morey', 'Radhika Vishwajeet Morey', 'lotastradersdwr@gmail.com', '9686395155', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000426', 'Praveen Shrimant', 'Badanikai', 'Praveen Shrimant Badanikai', 'praveenbadanikai796@gmail.com', '9579977779', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000425', 'Veena Akshay', 'Nandeshwar', 'Veena Akshay Nandeshwar', 'veenanandeshwar@gmail.com', '8482979174', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000424', 'Sunita Jayprakash', 'Sodhani', 'Sunita Jayprakash Sodhani', 'sunitasodhani@gmail.com', '9421360860', 'Basic', 'active', 'active', '192', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000423', 'PranavMadan', 'Patil', 'PranavMadanPatil', 'pranav.patil@gmail.com', '9144889009', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000422', 'Shobhna Vinit', 'Rochlani', 'Shobhna Vinit Rochlani', 'shobhna.jagyasi@gmail.com', '9175383800', 'Basic', 'about_to_expire', 'about_to_expire', '67', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000421', 'Abhishek Chandrakant', 'Nalawade', 'Abhishek Chandrakant Nalawade', 'abhinalawade558@gmail.com', '9730374589', 'Basic', 'expired', 'expired', '305', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000420', 'Abhijeet Chandrakant', 'Nalawade', 'Abhijeet Chandrakant Nalawade', 'abhijeetnalawade@gmail.com', '9307851977', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000419', 'Pooja Ramesh', 'Bhilawade', 'Pooja Ramesh Bhilawade', 'shubh_prb@rediffmail.com', '9422487024', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000418', 'Sumati Shamsingh', 'Sulhyan', 'Sumati Shamsingh Sulhyan', 'sumatisulyan4949@gmail.com', '7507011116', 'Premium', 'active', 'active', '184', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000417', 'Abhijeet Arun', 'Kininge', 'Abhijeet Arun Kininge', 'abhijeet7026@gmail.com', '8275257026', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000416', 'Sumedh Bhupal', 'Chougule', 'Sumedh Bhupal Chougule', 'sumedhchougule445@gmail.com', '8378966770', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000415', 'Kirti Sameer', 'Vhora', 'Kirti Sameer Vhora', 'kritivhora@gmail.com', '9404969060', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000414', 'Mayur Suhas', 'Jadhav', 'Mayur Suhas Jadhav', 'mayurjadhav36@gmail.com', '7744063131', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000413', 'Pranali Dheeraj', 'Patil', 'Pranali Dheeraj Patil', 'pranalip@gmail.com', '9130022275', 'Basic', 'in_buffer_period', 'in_buffer_period', '454', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000412', 'Apurva Rajesh', 'Awate', 'Apurva Rajesh Awate', 'apurvaawate@gmail.com', '9960288508', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000411', 'Shailesh Vasant', 'Patil', 'Shailesh Vasant Patil', 'svpatil96@gmail.com', '9595118017', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000410', 'NishigandhaAshok', 'Malgar', 'NishigandhaAshok Malgar', 'nishigandham@gmail.com', '8317313234', 'Basic', 'expired', 'expired', '105', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000409', 'Apurva Jairaj', 'Kadam', 'Apurva Jairaj Kadam', 'apurvajkadam@gmail.com', '9673875551', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000408', 'Narjiskhatun Hasan', 'Shaikh', 'Narjiskhatun HasanShaikh', 'narjiskhatun110@gmail.com', '7038678606', 'Premium', 'active', 'active', '202', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000407', 'Rohit Damodar', 'Kulkarni', 'Rohit Damodar Kulkarni', 'rohit020205@gmail.com', '9763292174', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000405', 'Simon', 'Shetty', 'Simon Shetty', 'shettysimon99@gmail.com', '9527889944', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000404', 'Pallavi Shashikant', 'Awati', 'Pallavi Shashikant Awati', 'pallaviawati1988@gmail.com', '8263005889', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000403', 'PradipLokchand', 'Nemani', 'PradipLokchand Nemani', 'pradiplnemani@gmail.com', '9822029251', 'Basic', 'in_buffer_period', 'in_buffer_period', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000402', 'Prasanna R', 'Kolhatkar', 'Prasanna R Kolhatkar', 'prasannakolhatkar@yahoo.in', '9423868665', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000401', 'Varad Prakash', 'Jadhav', 'Varad Prakash Jadhav', 'jadhavvarad952@gmail.com', '9850550335', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000400', 'Siddhesh Shrirang', 'Apte', 'Siddhesh Shrirang Apte', 'aptesiddhesh@gmail.com', '8669173584', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000399', 'Tasnim Mahammadsaheb', 'Mushrif', 'Tasnim Mahammadsaheb Mushrif', 'tasnimmushrif@gmail.com', '7507247865', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000398', 'Sourabh Manoj', 'Jadhav', 'Sourabh Manoj Jadhav', 'jadhavsourabh@gmail.com', '7058818118', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000397', 'Sultan Faruk', 'Sutariya', 'Sultan Faruk Sutariya', 'sultan.sutariya@gmail.com', '9175246785', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000396', 'Vaibhav Balaso', 'Patil', 'Vaibhav Balaso Patil', 'patilvaibhau1008@yahoo.in', '9764062065', 'Basic', 'active', 'active', '149', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000395', 'Ganesh Sopan', 'Magade', 'Ganesh Sopan Magade', 'ganeshmagade@gmail.com', '9975237306', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000394', 'Prajwal pradeep', 'Shirote', 'Prajwal pradeep Shirote', 'shiroteprajwal@gmail.com', '9021548787', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000393', 'Kartik Chirantan', 'Patil', 'Kartik Chirantan Patil', 'kartikpatil181197@gmail.com', '9730942769', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000392', 'Vinod Dinkar', 'Mane', 'Vinod Dinkar Mane', 'vinod86@gmail.com', '9371161170', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000391', 'Archana Pankaj', 'Wadkar', 'Archana Pankaj Wadkar', 'archana3160@gmail.com', '9970311709', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000390', 'Asma Amir', 'Pathan', 'Asma Amir Pathan', 'asmashaikh381@gmail.com', '8698951211', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000389', 'Saurabh Sambhaji', 'Patil', 'Saurabh Sambhaji Patil', 'saurabhpatil@gmail.com', '8600690097', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000388', 'KeyurMohan', 'Lohana', 'KeyurMohan Lohana', 'keyurlohana@gmail.com', '8208889050', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000387', 'Abhishek R', 'Khilare', 'Abhishek R Khilare', 'abhishekkhilare70@gmail.com', '9420453158', 'Basic', 'expired', 'expired', '218', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000386', 'Rohan Shashikant', 'Awati', 'Rohan Shashikant Awati', 'rohanawati1008@gmail.com', '9923051008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000385', 'Amol Mohan', 'Sanas', 'Amol Mohan Sanas', 'amolsanas88@gmail.com', '9503771008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000384', 'Zaheer M', 'Jamadar', 'Zaheer M Jamadar', 'zaheeramb123@gmail.com', '9730628249', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000383', 'PriteshA', 'Patil', 'PriteshAPatil', 'priteshpatil9595@gmail.com', '9325662666', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000382', 'Akshay Ajit', 'Dhole', 'Akshay Ajit Dhole', 'akshaydhole1005@gmail.com', '9011579747', 'Premium', 'active', 'active', '171', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000381', 'Rehana Shahanavaj', 'Mulla', 'Rehana Shahanavaj Mulla', 'rehanamulla40@gmail.com', '8975672550', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000380', 'Prasad Balasaheb', 'Jadhav', 'Prasad Balasaheb Jadhav', 'saitirth.sangli@gmail.com', '9009463666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000379', 'SartajIlahi', 'Tamboli', 'SartajIlahi Tamboli', 'sartajtambolo@gmail.com', '8055711171', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000378', 'Pawan Ramesh', 'Biyani', 'Pawan Ramesh Biyani', 'pawanbiyani3@gmail.com', '8007993333', 'Basic', 'expired', 'expired', '259', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000377', 'Hitesh Ramlal', 'Tigyani', 'Hitesh Ramlal Tigyani', 'htigyani@gmail.com', '8149105347', 'Basic', 'active', 'active', '33', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000376', 'Priyanka', 'Pawar', 'Priyanka Pawar', 'priyankapawar53@gmail.com', '7720034999', 'Premium', 'active', 'active', '251', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000375', 'Siddharth Suhas', 'Potdar', 'Siddharth Suhas Potdar', 'siddharthpotdar1100@gmail.com', '9075756878', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000374', 'Shridhar Anil', 'Jadhav', 'Shridhar Anil Jadhav', 'shridharjadhav367.5j@gmail.com', '9405566803', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000373', 'Muhafiz Nasir', 'Bagnikar', 'Muhafiz Nasir Bagnikar', 'muhafijbagnikar2sa@gmail.com', '9325459584', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000372', 'IshithPravin', 'Pandya', 'IshithPravinPandya', 'ishithpandya@gmail.com', '9325079966', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000371', 'Vivek Ravindra', 'Kurane', 'Vivek Ravindra Kurane', 'vrkurange99@gmail.com', '9967911860', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000370', 'Ketan S', 'Patil', 'Ketan S Patil', 'ketanspatil@gmail.com', '7447567677', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000369', 'Nisha Ganesh', 'Gadgil', 'Nisha Ganesh Gadgil', 'gadgilnisha86@gmail.com', '9823441986', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000368', 'Satyajit Suresh', 'Mane', 'Satyajit Suresh Mane', 'satyajitmane2797@gmail.com', '7719092628', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000367', 'Amol Nandkumar', 'Mali', 'Amol Nandkumar Mali', 'amolmali28@gmail.com', '9823506708', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000366', 'Priya Suryakant', 'Choudhari', 'Priya Suryakant Choudhari', 'priyaranichoudhari@gmail.com', '8669351918', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000364', 'Vinayak Ananda', 'Jadhav', 'Vinayak Ananda Jadhav', 'djvinu888@gmail.com', '9561383277', 'Error', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000363', 'Harshavardhan R', 'Jadhav', 'Harshavardhan R Jadhav', 'h.jadhav.6780@gmail.com', '9373437388', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000362', 'Shubham Rajendra', 'Raut', 'Shubham Rajendra Raut', 'sshubhamraut6606@gmail.com', '9325319300', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000361', 'Isaamin R', 'Momin', 'Isaamin R Momin', 'isamomin0@gmail.com', '8788537240', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000360', 'Aditya Pradeep', 'Kavathekar', 'Aditya Pradeep Kavathekar', 'kavathekar.aditya@gmail.com', '8805223799', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000359', 'Rajendra Chandrakant', 'Bhandare', 'Rajendra Chandrakant Bhandare', 'rcbhandare@gmail.com', '7588587800', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000357', 'JalpaHarnish', 'Patel', 'JalpaHarnish Patel', 'harnish.patel4518@gmail.com', '8007706076', 'Premium', 'active', 'active', '94', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000356', 'Prashant Chandrakant', 'Kempwade', 'Prashant Chandrakant Kempwade', 'kempwade.p@gmail.com', '9165906111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000355', 'Aryan Yogendra', 'Thorat', 'Aryan YogendraThorat', 'aryanthorat@gmail.com', '8760064141', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000354', 'Mandar D', 'Chougule', 'Mandar D Chougule', 'mandarchougule@gmail.com', '9881161666', 'Premium', 'active', 'active', '36', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000353', 'Prashant Dnyandev', 'Kolekar', 'Prashant Dnyandev Kolekar', 'r.prashant09@gmail.com', '9552571955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000352', 'Owais khalil', 'Jamadar', 'Owais khalil Jamadar', 'owaisjamadar45@gmail.com', '7447248999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000351', 'PritamDattatray', 'Shinde', 'PritamDattatray Shinde', 'pritamshinde61256@gmail.com', '9960021490', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000350', 'Ashlesh Ashok', 'Gadve', 'Ashlesh Ashok Gadve', 'ashleshgadve@gmail.com', '8080741008', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000349', 'Pankaj pravin', 'Wadkar', 'Pankaj pravin Wadkar', 'pankajwadkar1008@gmail.com', '9923311709', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000348', 'Mukund Mohanrao', 'Tate', 'Mukund Mohanrao Tate', 'mukund.tate@gmail.com', '9049147805', 'Basic', 'active', 'active', '241', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000347', 'Rutesh Avinash', 'Patil', 'Rutesh Avinash Patil', 'prutesh@gmail.com', '7517231404', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000346', 'Shivraj Kiran', 'Patil', 'Shivraj Kiran Patil', 'shiv.patil94@gmail.com', '7769977171', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000345', 'Shreyansh Abhinandan', 'Patil', 'Shreyansh Abhinandan Patil', 'patilshreyansh99@gmail.com', '7020021381', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000344', 'Aditya Harishchandra', 'Mote', 'Aditya Harishchandra Mote', 'moteaditya43@gmail.com', '7058012608', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000343', 'Shabbir Jamal', 'Fakir', 'Shabbir Jamal Fakir', 'sharf9181@gmail.com', '9975909181', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000342', 'Swapnil Ashok', 'Bhosale', 'Swapnil Ashok Bhosale', 'swapnilbhosale@gmail.com', '9028414954', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000341', 'Pravin Raghunath', 'Ghorpade', 'Pravin Raghunath Ghorpade', 'pravin2k8@gmail.com', '9326969727', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000340', 'Pratik Uday', 'Bhosale', 'Pratik Uday Bhosale', 'pratikbhosale244@gmail.com', '8975533315', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000339', 'Raksha Mohan', 'Jaju', 'Raksha Mohan Jaju', 'rakshajaju17@gmail.com', '8999429824', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000338', 'Koushik V', 'Malu', 'Koushik V Malu', 'koushikmalu@gmail.com', '9049899199', 'Error', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000337', 'Peter S', 'Ghatage', 'Peter S Ghatage', 'peterghatage@gmail.com', '9923237723', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000336', 'SwapnilMahadev', 'Patil', 'SwapnilMahadev Patil', 'swapnilpatil5586@gmail.com', '9112146262', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000335', 'Atharva Shivaji', 'Nikam', 'Atharva Shivaji Nikam', 'nikamatharva99@gmail.com', '7020484084', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000334', 'Sudhir S', 'Shetty', 'Sudhir S Shetty', 'malisudhirshetty@gmail.com', '8484848401', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000333', 'Javed Hajisaheb', 'Nadaf', 'Javed Hajisaheb Nadaf', 'jdnadaf@gmail.com', '9881033882', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000332', 'Jeeth', 'Rai', 'Jeeth Rai', 'jeeth_rai@yahoo.com', '9738082211', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000331', 'NishantAshish', 'Mehta', 'NishantAshishMehta', 'nishantmehta@gmail.com', '8208591449', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000330', 'Snehal Sandeep', 'Ghodawat', 'Snehal Sandeep Ghodawat', 'snehalghodawat@gmail.com', '9850431555', 'Premium', 'active', 'active', '206', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000329', 'Sandeep Vinod', 'Ghodawat', 'Sandeep Vinod Ghodawat', 'sandeepghodawat@gmail.com', '9850081555', 'Premium', 'active', 'active', '207', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000328', 'Anupkumar B', 'Patil', 'Anupkumar B Patil', 'Newbharatdiesels@gmail.com', '9890290009', 'Basic', 'active', 'active', '355', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000327', 'JaykirtiPrakash', 'Shirguppe', 'JaykirtiPrakash Shirguppe', 'jaykirtij@gmail.com', '9119423333', 'Premium', 'active', 'active', '366', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000326', 'Vishal', 'Akude', 'Vishal Akude', 'vishalakude@gmail.com', '9100304529', 'Basic', 'active', 'active', '344', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000325', 'Sheetal Vishal', 'Akude', 'Sheetal Vishal Akude', 'sheetalakude@gmail.com', '9987887958', 'Premium', 'active', 'active', '525', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000324', 'Atharva Umakant', 'Sarada', 'Atharva Umakant Sarada', 'atharvasarada47@gmail.com', '9022664540', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000323', 'Palak Vicky', 'Chawla', 'Palak Vicky Chawla', 'palakchawla21@gmail.com', '7030331444', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000322', 'Sudhram Sunil', 'Upadhye', 'Sudhram Sunil Upadhye', 'sudhramupadhye@gmail.com', '9834387076', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000321', 'Omkar Balasaheb', 'Deshpande', 'Omkar Balasaheb Deshpande', 'omkardeshpandein@gmail.com', '9049997911', 'Basic', 'about_to_expire', 'about_to_expire', '422', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000320', 'Swanand Anil', 'Kaulgud', 'Swanand AnilKaulgud', 'swanand999@gmail.com', '9850777774', 'Basic', 'active', 'active', '503', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000319', 'Sarika Krupal', 'Gidwani', 'Sarika Krupal Gidwani', 'sarikagidwani@gmail.com', '9370027789', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000318', 'Shantanu Dilip', 'Belwalkar', 'Shantanu Dilip Belwalkar', 'shantanu.belwalkar4@gmail.com', '9822818999', 'Basic', 'about_to_expire', 'about_to_expire', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000317', 'Shrikant Shashikant', 'Puramwar', 'Shrikant Shashikant Puramwar', 'shrikantsng@gmail.com', '8805014701', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000316', 'Namit Anil', 'Jain', 'Namit Anil Jain', 'jainnamit939@gmail.com', '9579545547', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000315', 'Pravin Bhaskar', 'Patil', 'Pravin Bhaskar Patil', 'advpatilpb@gmail.com', '9403262227', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000314', 'Digvijay Avinash', 'Patil', 'Digvijay Avinash Patil', 'digvijay9070@gmail.com', '8855039396', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000313', 'Vaibhav Avinash', 'Patil', 'Vaibhav Avinash Patil', 'vp9070@gmail.com', '9158190999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000312', 'Shrenik Bansilal', 'Kotecha', 'Shrenik Bansilal Kotecha', 'shrenikkotecha@gmail.com', '9370666266', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000311', 'Bhakti Sandeep', 'Kothari', 'Bhakti Sandeep Kothari', 'kotharibhakti24@gmail.com', '9307178812', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000310', 'Anisha Ashutosh', 'Udagaonkar', 'Anisha Ashutosh Udagaonkar', 'anishaudagaonkar@gmail.com', '9657766855', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000309', 'Aditi Naman', 'Shah', 'Aditi Naman Shah', 'aditisanghavi90@gmail.com', '8856941333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000308', 'Krantikumar prakash', 'Mirajkar', 'Krantikumar prakash Mirajkar', 'Krantikumar4a@gmail.com', '7588167063', 'Error', 'no_memberships', 'no_memberships', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000307', 'Sumukhkamalakar', 'Patil', 'Sumukhkamalakar Patil', 'patilsumukh@gmail.com', '9420465555', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000306', 'Sachin Annappa', 'Ainapure', 'Sachin Annappa Ainapure', 'drsachinainapure84@gmail.com', '9028702108', 'Error', 'active', 'active', '220', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000305', 'Usha Astik', 'Bamne', 'Usha Astik Bamne', 'ushaabamne@gmail.com', '9421048099', 'Premium', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000304', 'Preeti Girish', 'Pathak', 'Preeti Girish Pathak', 'preetigowdal@gmail.com', '9881761752', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000303', 'Yogesh Sunil', 'Chavan', 'Yogesh Sunil Chavan', 'yogeshchavan@gmail.com', '9371777191', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000302', 'Shreya Udaysinh', 'Patil', 'Shreya Udaysinh Patil', 'shreya11patil00@gmail.com', '7620113755', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000301', 'YogeshP', 'Rawalkar', 'YogeshP Rawalkar', 'sangliyogesh@gmail.com', '9975109095', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000300', 'Prajakta Aditya', 'Patwardhan', 'Prajakta Aditya Patwardhan', 'shindeprajakta40@gmail.com', '9403310218', 'Premium', 'active', 'active', '128', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000299', 'Sunita Sanjay', 'Jadhav', 'Sunita Sanjay Jadhav', 'sunita.jadhav01@gmail.com', '8275272613', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000298', 'Apeksha Dattatray', 'Lokhande', 'Apeksha Dattatray Lokhande', 'apekshalokhande@gmail.com', '8421970890', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000297', 'Sairaj Omkar', 'Lokhande', 'Sairaj Omkar Lokhande', 'sairajlokhande@gmail.com', '9049710293', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000296', 'Snehakumari', 'Thakur', 'Snehakumari Thakur', 'snehakumari27@gmail.com', '9823938429', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000295', 'Shruti Ramesh', 'More', 'Shruti Ramesh More', 'shruti@thelx.com', '9822269123', 'Basic', 'active', 'active', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000294', 'Ashutosh S', 'Savalagi', 'Ashutosh S Savalagi', 'ashutosh.savalagi@gmail.com', '9834249555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000293', 'Yashraj Suresh', 'Khandelwal', 'Yashraj Suresh Khandelwal', 'yashrajkhandelwal97@gmail.com', '9420453665', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000292', 'Nandini Vasant', 'Kesarkar', 'Nandini Vasant Kesarkar', 'nandinikesarkar@gmail.com', '8421175981', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000291', 'Amol S', 'Kumbhar', 'Amol S Kumbhar', 'amolskumbhar@gmail.com', '7276115777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000290', 'Sakshi Mahesh', 'Dhanwani', 'Sakshi Mahesh Dhanwani', 'sakshidhanwani99@gmail.com', '9370473707', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000289', 'Shubham Siddhesh', 'Jadhav', 'Shubham Siddhesh Jadhav', 'shubhamjadhav@gmail.com', '9762983856', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000288', 'Shubhangi Suresh', 'Shendge', 'Shubhangi Suresh Shendge', 'shubhangi.shendge@gmail.com', '9673223434', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000287', 'Sakshi P', 'Joshi', 'Sakshi P Joshi', 'sakshijoshi@gmail.com', '9970340098', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000286', 'Deepika', 'Sarode', 'Deepika Sarode', 'deepikasarode@gmail.com', '9423801747', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000285', 'Shreya Sudhir', 'Chavan', 'Shreya Sudhir Chavan', 'shreyachavan@gmail.com', '9764433679', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000284', 'Abhishek S', 'Kulkarni', 'Abhishek S Kulkarni', 'abhishekskulkarni@gmail.com', '9158480559', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000283', 'Omkar S', 'Shinde', 'Omkar S Shinde', 'omkarshinde@gmail.com', '9923348495', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000282', 'Pranav A', 'Chavan', 'Pranav A Chavan', 'pranavchavan@gmail.com', '9421369666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000281', 'Shubham R', 'Patil', 'Shubham R Patil', 'shubhamrpatil@gmail.com', '9404061788', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000280', 'Aditya S', 'Jadhav', 'Aditya S Jadhav', 'adityasjadhav@gmail.com', '9850234019', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000279', 'Rahul P', 'Joshi', 'Rahul P Joshi', 'rahulpjoshi@gmail.com', '9423089923', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000278', 'Siddhesh M', 'Patil', 'Siddhesh M Patil', 'siddheshmpatil@gmail.com', '9764237395', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000277', 'Varad V', 'Patil', 'Varad V Patil', 'varadvpatil@gmail.com', '9158505505', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000276', 'Shreyas K', 'Jadhav', 'Shreyas K Jadhav', 'shreyaskjadhav@gmail.com', '9423296699', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000275', 'Omkar D', 'Patil', 'Omkar D Patil', 'omkardpatil@gmail.com', '9423274599', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000274', 'Aryan S', 'Patil', 'Aryan S Patil', 'aryanspatil@gmail.com', '9764235216', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000273', 'Parth S', 'Patil', 'Parth S Patil', 'parthspatil@gmail.com', '9764238668', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000272', 'Tanmay R', 'Patil', 'Tanmay R Patil', 'tanmayrpatil@gmail.com', '9764235270', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000271', 'Rohan K', 'Patil', 'Rohan K Patil', 'rohankpatil@gmail.com', '9764235241', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000270', 'Kiran M', 'Patil', 'Kiran M Patil', 'kiranmpatil@gmail.com', '9764235305', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000269', 'Vishal N', 'Patil', 'Vishal N Patil', 'vishalnpatil@gmail.com', '9764235252', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000268', 'Sagar R', 'Patil', 'Sagar R Patil', 'sagarrpatil@gmail.com', '9764235333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000267', 'Pratik S', 'Patil', 'Pratik S Patil', 'pratikspatil@gmail.com', '9764235271', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000266', 'Rushikesh A', 'Patil', 'Rushikesh A Patil', 'rushikeshapatil@gmail.com', '9764235265', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000265', 'Saurabh P', 'Patil', 'Saurabh P Patil', 'saurabhppatil@gmail.com', '9764235282', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000264', 'Nikhil T', 'Patil', 'Nikhil T Patil', 'nikhiltpatil@gmail.com', '9764235299', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000263', 'Akshay V', 'Patil', 'Akshay V Patil', 'akshayvpatil@gmail.com', '9764235311', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000262', 'Prathamesh K', 'Patil', 'Prathamesh K Patil', 'prathameshkpatil@gmail.com', '9764235322', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000261', 'Soham D', 'Patil', 'Soham D Patil', 'sohamdpatil@gmail.com', '9764235344', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000260', 'Yash M', 'Patil', 'Yash M Patil', 'yashmpatil@gmail.com', '9764235355', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000259', 'Aditya H', 'Patil', 'Aditya H Patil', 'adityahpatil@gmail.com', '9764235366', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000258', 'Omkar K', 'Patil', 'Omkar K Patil', 'omkarkpatil@gmail.com', '9764235377', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000257', 'Rohit S', 'Patil', 'Rohit S Patil', 'rohitspatil@gmail.com', '9764235388', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000256', 'Atharva P', 'Patil', 'Atharva P Patil', 'atharvappatil@gmail.com', '9764235399', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000255', 'Rutik M', 'Patil', 'Rutik M Patil', 'rutikmpatil@gmail.com', '9764235400', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000254', 'Jay S', 'Patil', 'Jay S Patil', 'jayspatil@gmail.com', '9764235411', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000253', 'Pranav V', 'Patil', 'Pranav V Patil', 'pranavvpatil@gmail.com', '9764235422', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000252', 'Shubham N', 'Patil', 'Shubham N Patil', 'shubhamnpatil@gmail.com', '9764235433', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000251', 'Vedant R', 'Patil', 'Vedant R Patil', 'vedantrpatil@gmail.com', '9764235444', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000250', 'Tejas A', 'Patil', 'Tejas A Patil', 'tejasapatil@gmail.com', '9764235455', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000249', 'Shreyas M', 'Patil', 'Shreyas M Patil', 'shreyasmpatil@gmail.com', '9764235466', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000248', 'Parth K', 'Patil', 'Parth K Patil', 'parthkpatil@gmail.com', '9764235477', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000247', 'Atharva S', 'Patil', 'Atharva S Patil', 'atharvaspatil@gmail.com', '9764235488', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000246', 'Rushikesh V', 'Patil', 'Rushikesh V Patil', 'rushikeshvpatil@gmail.com', '9764235499', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000245', 'Siddhesh A', 'Patil', 'Siddhesh A Patil', 'siddheshapatil@gmail.com', '9764235500', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000244', 'Varad M', 'Patil', 'Varad M Patil', 'varadmpatil@gmail.com', '9764235511', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000243', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764235522', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000242', 'Pranav K', 'Patil', 'Pranav K Patil', 'pranavkpatil@gmail.com', '9764235533', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000241', 'Rohit D', 'Patil', 'Rohit D Patil', 'rohitdpatil@gmail.com', '9764235544', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000240', 'Shubham P', 'Patil', 'Shubham P Patil', 'shubhamppatil@gmail.com', '9764235555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000239', 'Akshay S', 'Patil', 'Akshay S Patil', 'akshayspatil@gmail.com', '9764235566', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000238', 'Prathamesh V', 'Patil', 'Prathamesh V Patil', 'prathameshvpatil@gmail.com', '9764235577', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000237', 'Soham M', 'Patil', 'Soham M Patil', 'sohammpatil@gmail.com', '9764235588', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000236', 'Yash R', 'Patil', 'Yash R Patil', 'yashrpatil@gmail.com', '9764235599', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000235', 'Aditya K', 'Patil', 'Aditya K Patil', 'adityakpatil@gmail.com', '9764235600', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000234', 'Omkar N', 'Patil', 'Omkar N Patil', 'omkarnpatil@gmail.com', '9764235611', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000233', 'Rohan S', 'Patil', 'Rohan S Patil', 'rohanspatil@gmail.com', '9764235622', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000232', 'Vishal A', 'Patil', 'Vishal A Patil', 'vishalapatil@gmail.com', '9764235633', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000231', 'Sagar M', 'Patil', 'Sagar M Patil', 'sagarmpatil@gmail.com', '9764235644', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000230', 'Pratik V', 'Patil', 'Pratik V Patil', 'pratikvpatil@gmail.com', '9764235655', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000229', 'Rushikesh R', 'Patil', 'Rushikesh R Patil', 'rushikeshrpatil@gmail.com', '9764235666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000228', 'Saurabh K', 'Patil', 'Saurabh K Patil', 'saurabhkpatil@gmail.com', '9764235677', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000227', 'Nikhil S', 'Patil', 'Nikhil S Patil', 'nikhilspatil@gmail.com', '9764235688', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000226', 'Akshay M', 'Patil', 'Akshay M Patil', 'akshaympatil@gmail.com', '9764235699', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000225', 'Prathamesh A', 'Patil', 'Prathamesh A Patil', 'prathameshapatil@gmail.com', '9764235700', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000224', 'Soham V', 'Patil', 'Soham V Patil', 'sohamvpatil@gmail.com', '9764235711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000223', 'Yash K', 'Patil', 'Yash K Patil', 'yashkpatil@gmail.com', '9764235722', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000222', 'Aditya S', 'Patil', 'Aditya S Patil', 'adityaspatil@gmail.com', '9764235733', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000221', 'Omkar D', 'Patil', 'Omkar D Patil', 'omkardpatil@gmail.com', '9764235744', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000220', 'Rohit M', 'Patil', 'Rohit M Patil', 'rohitmpatil@gmail.com', '9764235755', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000219', 'Atharva R', 'Patil', 'Atharva R Patil', 'atharvarpatil@gmail.com', '9764235766', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000218', 'Rutik V', 'Patil', 'Rutik V Patil', 'rutikvpatil@gmail.com', '9764235777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000217', 'Jay K', 'Patil', 'Jay K Patil', 'jaykpatil@gmail.com', '9764235788', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000216', 'Pranav S', 'Patil', 'Pranav S Patil', 'pranavspatil@gmail.com', '9764235799', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000215', 'Shubham M', 'Patil', 'Shubham M Patil', 'shubhammpatil@gmail.com', '9764235800', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000214', 'Vedant A', 'Patil', 'Vedant A Patil', 'vedantapatil@gmail.com', '9764235811', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000213', 'Tejas R', 'Patil', 'Tejas R Patil', 'tejasrpatil@gmail.com', '9764235822', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000212', 'Shreyas V', 'Patil', 'Shreyas V Patil', 'shreyasvpatil@gmail.com', '9764235833', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000211', 'Parth K', 'Patil', 'Parth K Patil', 'parthkpatil@gmail.com', '9764235844', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000210', 'Atharva S', 'Patil', 'Atharva S Patil', 'atharvaspatil@gmail.com', '9764235855', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000209', 'Rushikesh M', 'Patil', 'Rushikesh M Patil', 'rushikeshmpatil@gmail.com', '9764235866', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000208', 'Siddhesh R', 'Patil', 'Siddhesh R Patil', 'siddheshrpatil@gmail.com', '9764235877', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000207', 'Varad V', 'Patil', 'Varad V Patil', 'varadvpatil@gmail.com', '9764235888', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000206', 'Omkar K', 'Patil', 'Omkar K Patil', 'omkarkpatil@gmail.com', '9764235899', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000205', 'Pranav A', 'Patil', 'Pranav A Patil', 'pranavapatil@gmail.com', '9764235900', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000204', 'Rohit S', 'Patil', 'Rohit S Patil', 'rohitspatil@gmail.com', '9764235911', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000203', 'Shubham V', 'Patil', 'Shubham V Patil', 'shubhamvpatil@gmail.com', '9764235922', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000202', 'Akshay M', 'Patil', 'Akshay M Patil', 'akshaympatil@gmail.com', '9764235933', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000201', 'Prathamesh R', 'Patil', 'Prathamesh R Patil', 'prathameshrpatil@gmail.com', '9764235944', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000200', 'Soham K', 'Patil', 'Soham K Patil', 'sohamkpatil@gmail.com', '9764235955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000199', 'Yash A', 'Patil', 'Yash A Patil', 'yashapatil@gmail.com', '9764235966', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000198', 'Aditya M', 'Patil', 'Aditya M Patil', 'adityampatil@gmail.com', '9764235977', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000197', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764235988', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000196', 'Rohan V', 'Patil', 'Rohan V Patil', 'rohanvpatil@gmail.com', '9764235999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000195', 'Vishal K', 'Patil', 'Vishal K Patil', 'vishalkpatil@gmail.com', '9764236000', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000194', 'Sagar S', 'Patil', 'Sagar S Patil', 'sagars patil@gmail.com', '9764236011', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000193', 'Pratik M', 'Patil', 'Pratik M Patil', 'pratikmpatil@gmail.com', '9764236022', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000192', 'Rushikesh A', 'Patil', 'Rushikesh A Patil', 'rushikeshapatil@gmail.com', '9764236033', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000191', 'Saurabh R', 'Patil', 'Saurabh R Patil', 'saurabhrpatil@gmail.com', '9764236044', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000190', 'Nikhil V', 'Patil', 'Nikhil V Patil', 'nikhilvpatil@gmail.com', '9764236055', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000189', 'Akshay K', 'Patil', 'Akshay K Patil', 'akshaykpatil@gmail.com', '9764236066', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000188', 'Prathamesh S', 'Patil', 'Prathamesh S Patil', 'prathameshspatil@gmail.com', '9764236077', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000187', 'Soham M', 'Patil', 'Soham M Patil', 'sohammpatil@gmail.com', '9764236088', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000186', 'Yash R', 'Patil', 'Yash R Patil', 'yashrpatil@gmail.com', '9764236099', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000185', 'Aditya K', 'Patil', 'Aditya K Patil', 'adityakpatil@gmail.com', '9764236100', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000184', 'Omkar N', 'Patil', 'Omkar N Patil', 'omkarnpatil@gmail.com', '9764236111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000183', 'Rohan A', 'Patil', 'Rohan A Patil', 'rohanapatil@gmail.com', '9764236122', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000182', 'Vishal R', 'Patil', 'Vishal R Patil', 'vishalrpatil@gmail.com', '9764236133', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000181', 'Sagar V', 'Patil', 'Sagar V Patil', 'sagarvpatil@gmail.com', '9764236144', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000180', 'Pratik K', 'Patil', 'Pratik K Patil', 'pratikkpatil@gmail.com', '9764236155', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000179', 'Rushikesh S', 'Patil', 'Rushikesh S Patil', 'rushikeshspatil@gmail.com', '9764236166', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000178', 'Saurabh M', 'Patil', 'Saurabh M Patil', 'saurabhmpatil@gmail.com', '9764236177', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000177', 'Nikhil A', 'Patil', 'Nikhil A Patil', 'nikhilapatil@gmail.com', '9764236188', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000176', 'Akshay R', 'Patil', 'Akshay R Patil', 'akshayrpatil@gmail.com', '9764236199', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000175', 'Prathamesh V', 'Patil', 'Prathamesh V Patil', 'prathameshvpatil@gmail.com', '9764236200', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000174', 'Soham K', 'Patil', 'Soham K Patil', 'sohamkpatil@gmail.com', '9764236211', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000173', 'Yash S', 'Patil', 'Yash S Patil', 'yashspatil@gmail.com', '9764236222', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000172', 'Aditya M', 'Patil', 'Aditya M Patil', 'adityampatil@gmail.com', '9764236233', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000171', 'Omkar A', 'Patil', 'Omkar A Patil', 'omkarapatil@gmail.com', '9764236244', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000170', 'Rohan R', 'Patil', 'Rohan R Patil', 'rohanrpatil@gmail.com', '9764236255', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000169', 'Vishal V', 'Patil', 'Vishal V Patil', 'vishalvpatil@gmail.com', '9764236266', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000168', 'Sagar K', 'Patil', 'Sagar K Patil', 'sagarkpatil@gmail.com', '9764236277', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000167', 'Pratik S', 'Patil', 'Pratik S Patil', 'pratikspatil@gmail.com', '9764236288', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000166', 'Rushikesh M', 'Patil', 'Rushikesh M Patil', 'rushikeshmpatil@gmail.com', '9764236299', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000165', 'Saurabh A', 'Patil', 'Saurabh A Patil', 'saurabhapatil@gmail.com', '9764236300', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000164', 'Nikhil R', 'Patil', 'Nikhil R Patil', 'nikhilrpatil@gmail.com', '9764236311', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000163', 'Akshay V', 'Patil', 'Akshay V Patil', 'akshayvpatil@gmail.com', '9764236322', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000162', 'Prathamesh K', 'Patil', 'Prathamesh K Patil', 'prathameshkpatil@gmail.com', '9764236333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000161', 'Soham S', 'Patil', 'Soham S Patil', 'sohamspatil@gmail.com', '9764236344', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000160', 'Yash M', 'Patil', 'Yash M Patil', 'yashmpatil@gmail.com', '9764236355', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000159', 'Aditya A', 'Patil', 'Aditya A Patil', 'adityaapatil@gmail.com', '9764236366', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000158', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764236377', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000157', 'Rohan V', 'Patil', 'Rohan V Patil', 'rohanvpatil@gmail.com', '9764236388', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000156', 'Vishal K', 'Patil', 'Vishal K Patil', 'vishalkpatil@gmail.com', '9764236399', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000155', 'Sagar S', 'Patil', 'Sagar S Patil', 'sagars patil@gmail.com', '9764236400', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000154', 'Pratik M', 'Patil', 'Pratik M Patil', 'pratikmpatil@gmail.com', '9764236411', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000153', 'Rushikesh A', 'Patil', 'Rushikesh A Patil', 'rushikeshapatil@gmail.com', '9764236422', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000152', 'Saurabh R', 'Patil', 'Saurabh R Patil', 'saurabhrpatil@gmail.com', '9764236433', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000151', 'Nikhil V', 'Patil', 'Nikhil V Patil', 'nikhilvpatil@gmail.com', '9764236444', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000150', 'Akshay K', 'Patil', 'Akshay K Patil', 'akshaykpatil@gmail.com', '9764236455', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000149', 'Prathamesh S', 'Patil', 'Prathamesh S Patil', 'prathameshspatil@gmail.com', '9764236466', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000148', 'Soham M', 'Patil', 'Soham M Patil', 'sohammpatil@gmail.com', '9764236477', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000147', 'Yash R', 'Patil', 'Yash R Patil', 'yashrpatil@gmail.com', '9764236488', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000146', 'Aditya K', 'Patil', 'Aditya K Patil', 'adityakpatil@gmail.com', '9764236499', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000145', 'Omkar N', 'Patil', 'Omkar N Patil', 'omkarnpatil@gmail.com', '9764236500', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000144', 'Rohan A', 'Patil', 'Rohan A Patil', 'rohanapatil@gmail.com', '9764236511', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000143', 'Vishal R', 'Patil', 'Vishal R Patil', 'vishalrpatil@gmail.com', '9764236522', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000142', 'Sagar V', 'Patil', 'Sagar V Patil', 'sagarvpatil@gmail.com', '9764236533', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000141', 'Pratik K', 'Patil', 'Pratik K Patil', 'pratikkpatil@gmail.com', '9764236544', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000140', 'Rushikesh S', 'Patil', 'Rushikesh S Patil', 'rushikeshspatil@gmail.com', '9764236555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000139', 'Saurabh M', 'Patil', 'Saurabh M Patil', 'saurabhmpatil@gmail.com', '9764236566', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000138', 'Nikhil A', 'Patil', 'Nikhil A Patil', 'nikhilapatil@gmail.com', '9764236577', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000137', 'Akshay R', 'Patil', 'Akshay R Patil', 'akshayrpatil@gmail.com', '9764236588', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000136', 'Prathamesh V', 'Patil', 'Prathamesh V Patil', 'prathameshvpatil@gmail.com', '9764236599', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000135', 'Soham K', 'Patil', 'Soham K Patil', 'sohamkpatil@gmail.com', '9764236600', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000134', 'Yash S', 'Patil', 'Yash S Patil', 'yashspatil@gmail.com', '9764236611', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000133', 'Aditya M', 'Patil', 'Aditya M Patil', 'adityampatil@gmail.com', '9764236622', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000132', 'Omkar A', 'Patil', 'Omkar A Patil', 'omkarapatil@gmail.com', '9764236633', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000131', 'Rohan R', 'Patil', 'Rohan R Patil', 'rohanrpatil@gmail.com', '9764236644', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000130', 'Vishal V', 'Patil', 'Vishal V Patil', 'vishalvpatil@gmail.com', '9764236655', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000129', 'Sagar K', 'Patil', 'Sagar K Patil', 'sagarkpatil@gmail.com', '9764236666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000128', 'Pratik S', 'Patil', 'Pratik S Patil', 'pratikspatil@gmail.com', '9764236677', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000127', 'Rushikesh M', 'Patil', 'Rushikesh M Patil', 'rushikeshmpatil@gmail.com', '9764236688', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000126', 'Saurabh A', 'Patil', 'Saurabh A Patil', 'saurabhapatil@gmail.com', '9764236699', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000125', 'Nikhil R', 'Patil', 'Nikhil R Patil', 'nikhilrpatil@gmail.com', '9764236700', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000124', 'Akshay V', 'Patil', 'Akshay V Patil', 'akshayvpatil@gmail.com', '9764236711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000123', 'Prathamesh K', 'Patil', 'Prathamesh K Patil', 'prathameshkpatil@gmail.com', '9764236722', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000122', 'Soham S', 'Patil', 'Soham S Patil', 'sohamspatil@gmail.com', '9764236733', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000121', 'Yash M', 'Patil', 'Yash M Patil', 'yashmpatil@gmail.com', '9764236744', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000120', 'Aditya A', 'Patil', 'Aditya A Patil', 'adityaapatil@gmail.com', '9764236755', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000119', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764236766', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000118', 'Rohan V', 'Patil', 'Rohan V Patil', 'rohanvpatil@gmail.com', '9764236777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000117', 'Vishal K', 'Patil', 'Vishal K Patil', 'vishalkpatil@gmail.com', '9764236788', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000116', 'Sagar S', 'Patil', 'Sagar S Patil', 'sagars patil@gmail.com', '9764236799', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000115', 'Pratik M', 'Patil', 'Pratik M Patil', 'pratikmpatil@gmail.com', '9764236800', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000114', 'Rushikesh A', 'Patil', 'Rushikesh A Patil', 'rushikeshapatil@gmail.com', '9764236811', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000113', 'Saurabh R', 'Patil', 'Saurabh R Patil', 'saurabhrpatil@gmail.com', '9764236822', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000112', 'Nikhil V', 'Patil', 'Nikhil V Patil', 'nikhilvpatil@gmail.com', '9764236833', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000111', 'Akshay K', 'Patil', 'Akshay K Patil', 'akshaykpatil@gmail.com', '9764236844', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000110', 'Prathamesh S', 'Patil', 'Prathamesh S Patil', 'prathameshspatil@gmail.com', '9764236855', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000109', 'Soham M', 'Patil', 'Soham M Patil', 'sohammpatil@gmail.com', '9764236866', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000108', 'Yash R', 'Patil', 'Yash R Patil', 'yashrpatil@gmail.com', '9764236877', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000107', 'Aditya K', 'Patil', 'Aditya K Patil', 'adityakpatil@gmail.com', '9764236888', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000106', 'Omkar N', 'Patil', 'Omkar N Patil', 'omkarnpatil@gmail.com', '9764236899', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000105', 'Rohan A', 'Patil', 'Rohan A Patil', 'rohanapatil@gmail.com', '9764236900', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000104', 'Vishal R', 'Patil', 'Vishal R Patil', 'vishalrpatil@gmail.com', '9764236911', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000103', 'Sagar V', 'Patil', 'Sagar V Patil', 'sagarvpatil@gmail.com', '9764236922', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000102', 'Pratik K', 'Patil', 'Pratik K Patil', 'pratikkpatil@gmail.com', '9764236933', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000101', 'Rushikesh S', 'Patil', 'Rushikesh S Patil', 'rushikeshspatil@gmail.com', '9764236944', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000100', 'Saurabh M', 'Patil', 'Saurabh M Patil', 'saurabhmpatil@gmail.com', '9764236955', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000099', 'Nikhil A', 'Patil', 'Nikhil A Patil', 'nikhilapatil@gmail.com', '9764236966', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000098', 'Akshay R', 'Patil', 'Akshay R Patil', 'akshayrpatil@gmail.com', '9764236977', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000097', 'Prathamesh V', 'Patil', 'Prathamesh V Patil', 'prathameshvpatil@gmail.com', '9764236988', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000096', 'Soham K', 'Patil', 'Soham K Patil', 'sohamkpatil@gmail.com', '9764236999', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000095', 'Yash S', 'Patil', 'Yash S Patil', 'yashspatil@gmail.com', '9764237000', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000094', 'Aditya M', 'Patil', 'Aditya M Patil', 'adityampatil@gmail.com', '9764237011', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000093', 'Omkar A', 'Patil', 'Omkar A Patil', 'omkarapatil@gmail.com', '9764237022', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000092', 'Rohan R', 'Patil', 'Rohan R Patil', 'rohanrpatil@gmail.com', '9764237033', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000091', 'Vishal V', 'Patil', 'Vishal V Patil', 'vishalvpatil@gmail.com', '9764237044', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000090', 'Sagar K', 'Patil', 'Sagar K Patil', 'sagarkpatil@gmail.com', '9764237055', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000089', 'Pratik S', 'Patil', 'Pratik S Patil', 'pratikspatil@gmail.com', '9764237066', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000088', 'Rushikesh M', 'Patil', 'Rushikesh M Patil', 'rushikeshmpatil@gmail.com', '9764237077', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000087', 'Saurabh A', 'Patil', 'Saurabh A Patil', 'saurabhapatil@gmail.com', '9764237088', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000086', 'Nikhil R', 'Patil', 'Nikhil R Patil', 'nikhilrpatil@gmail.com', '9764237099', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000085', 'Akshay V', 'Patil', 'Akshay V Patil', 'akshayvpatil@gmail.com', '9764237100', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000084', 'Prathamesh K', 'Patil', 'Prathamesh K Patil', 'prathameshkpatil@gmail.com', '9764237111', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000083', 'Soham S', 'Patil', 'Soham S Patil', 'sohamspatil@gmail.com', '9764237122', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000082', 'Yash M', 'Patil', 'Yash M Patil', 'yashmpatil@gmail.com', '9764237133', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000081', 'Aditya A', 'Patil', 'Aditya A Patil', 'adityaapatil@gmail.com', '9764237144', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000080', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764237155', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000079', 'Rohan V', 'Patil', 'Rohan V Patil', 'rohanvpatil@gmail.com', '9764237166', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000078', 'Vishal K', 'Patil', 'Vishal K Patil', 'vishalkpatil@gmail.com', '9764237177', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000077', 'Sagar S', 'Patil', 'Sagar S Patil', 'sagars patil@gmail.com', '9764237188', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000076', 'Pratik M', 'Patil', 'Pratik M Patil', 'pratikmpatil@gmail.com', '9764237199', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000075', 'Rushikesh A', 'Patil', 'Rushikesh A Patil', 'rushikeshapatil@gmail.com', '9764237200', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000074', 'Saurabh R', 'Patil', 'Saurabh R Patil', 'saurabhrpatil@gmail.com', '9764237211', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000073', 'Nikhil V', 'Patil', 'Nikhil V Patil', 'nikhilvpatil@gmail.com', '9764237222', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000072', 'Akshay K', 'Patil', 'Akshay K Patil', 'akshaykpatil@gmail.com', '9764237233', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000071', 'Prathamesh S', 'Patil', 'Prathamesh S Patil', 'prathameshspatil@gmail.com', '9764237244', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000070', 'Soham M', 'Patil', 'Soham M Patil', 'sohammpatil@gmail.com', '9764237255', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000069', 'Yash R', 'Patil', 'Yash R Patil', 'yashrpatil@gmail.com', '9764237266', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000068', 'Aditya K', 'Patil', 'Aditya K Patil', 'adityakpatil@gmail.com', '9764237277', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000067', 'Omkar N', 'Patil', 'Omkar N Patil', 'omkarnpatil@gmail.com', '9764237288', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000066', 'Rohan A', 'Patil', 'Rohan A Patil', 'rohanapatil@gmail.com', '9764237299', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000065', 'Vishal R', 'Patil', 'Vishal R Patil', 'vishalrpatil@gmail.com', '9764237300', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000064', 'Sagar V', 'Patil', 'Sagar V Patil', 'sagarvpatil@gmail.com', '9764237311', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000063', 'Pratik K', 'Patil', 'Pratik K Patil', 'pratikkpatil@gmail.com', '9764237322', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000062', 'Rushikesh S', 'Patil', 'Rushikesh S Patil', 'rushikeshspatil@gmail.com', '9764237333', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000061', 'Saurabh M', 'Patil', 'Saurabh M Patil', 'saurabhmpatil@gmail.com', '9764237344', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000060', 'Nikhil A', 'Patil', 'Nikhil A Patil', 'nikhilapatil@gmail.com', '9764237355', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000059', 'Akshay R', 'Patil', 'Akshay R Patil', 'akshayrpatil@gmail.com', '9764237366', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000058', 'Prathamesh V', 'Patil', 'Prathamesh V Patil', 'prathameshvpatil@gmail.com', '9764237377', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000057', 'Soham K', 'Patil', 'Soham K Patil', 'sohamkpatil@gmail.com', '9764237388', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000056', 'Yash S', 'Patil', 'Yash S Patil', 'yashspatil@gmail.com', '9764237399', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000055', 'Aditya M', 'Patil', 'Aditya M Patil', 'adityampatil@gmail.com', '9764237400', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000054', 'Omkar A', 'Patil', 'Omkar A Patil', 'omkarapatil@gmail.com', '9764237411', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000053', 'Rohan R', 'Patil', 'Rohan R Patil', 'rohanrpatil@gmail.com', '9764237422', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000052', 'Vishal V', 'Patil', 'Vishal V Patil', 'vishalvpatil@gmail.com', '9764237433', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000051', 'Sagar K', 'Patil', 'Sagar K Patil', 'sagarkpatil@gmail.com', '9764237444', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000050', 'Pratik S', 'Patil', 'Pratik S Patil', 'pratikspatil@gmail.com', '9764237455', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000049', 'Rushikesh M', 'Patil', 'Rushikesh M Patil', 'rushikeshmpatil@gmail.com', '9764237466', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000048', 'Saurabh A', 'Patil', 'Saurabh A Patil', 'saurabhapatil@gmail.com', '9764237477', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000047', 'Nikhil R', 'Patil', 'Nikhil R Patil', 'nikhilrpatil@gmail.com', '9764237488', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000046', 'Akshay V', 'Patil', 'Akshay V Patil', 'akshayvpatil@gmail.com', '9764237499', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000045', 'Prathamesh K', 'Patil', 'Prathamesh K Patil', 'prathameshkpatil@gmail.com', '9764237500', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000044', 'Soham S', 'Patil', 'Soham S Patil', 'sohamspatil@gmail.com', '9764237511', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000043', 'Yash M', 'Patil', 'Yash M Patil', 'yashmpatil@gmail.com', '9764237522', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000042', 'Aditya A', 'Patil', 'Aditya A Patil', 'adityaapatil@gmail.com', '9764237533', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000041', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764237544', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000040', 'Rohan V', 'Patil', 'Rohan V Patil', 'rohanvpatil@gmail.com', '9764237555', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000039', 'Vishal K', 'Patil', 'Vishal K Patil', 'vishalkpatil@gmail.com', '9764237566', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000038', 'Sagar S', 'Patil', 'Sagar S Patil', 'sagars patil@gmail.com', '9764237577', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000037', 'Pratik M', 'Patil', 'Pratik M Patil', 'pratikmpatil@gmail.com', '9764237588', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000036', 'Rushikesh A', 'Patil', 'Rushikesh A Patil', 'rushikeshapatil@gmail.com', '9764237599', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000035', 'Saurabh R', 'Patil', 'Saurabh R Patil', 'saurabhrpatil@gmail.com', '9764237600', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000034', 'Nikhil V', 'Patil', 'Nikhil V Patil', 'nikhilvpatil@gmail.com', '9764237611', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000033', 'Akshay K', 'Patil', 'Akshay K Patil', 'akshaykpatil@gmail.com', '9764237622', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000032', 'Prathamesh S', 'Patil', 'Prathamesh S Patil', 'prathameshspatil@gmail.com', '9764237633', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000031', 'Soham M', 'Patil', 'Soham M Patil', 'sohammpatil@gmail.com', '9764237644', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000030', 'Yash R', 'Patil', 'Yash R Patil', 'yashrpatil@gmail.com', '9764237655', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000029', 'Aditya K', 'Patil', 'Aditya K Patil', 'adityakpatil@gmail.com', '9764237666', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000028', 'Omkar N', 'Patil', 'Omkar N Patil', 'omkarnpatil@gmail.com', '9764237677', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000027', 'Rohan A', 'Patil', 'Rohan A Patil', 'rohanapatil@gmail.com', '9764237688', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000026', 'Vishal R', 'Patil', 'Vishal R Patil', 'vishalrpatil@gmail.com', '9764237699', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000025', 'Sagar V', 'Patil', 'Sagar V Patil', 'sagarvpatil@gmail.com', '9764237700', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000024', 'Pratik K', 'Patil', 'Pratik K Patil', 'pratikkpatil@gmail.com', '9764237711', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000023', 'Rushikesh S', 'Patil', 'Rushikesh S Patil', 'rushikeshspatil@gmail.com', '9764237722', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000022', 'Saurabh M', 'Patil', 'Saurabh M Patil', 'saurabhmpatil@gmail.com', '9764237733', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000021', 'Nikhil A', 'Patil', 'Nikhil A Patil', 'nikhilapatil@gmail.com', '9764237744', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000020', 'Akshay R', 'Patil', 'Akshay R Patil', 'akshayrpatil@gmail.com', '9764237755', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000019', 'Prathamesh V', 'Patil', 'Prathamesh V Patil', 'prathameshvpatil@gmail.com', '9764237766', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000018', 'Soham K', 'Patil', 'Soham K Patil', 'sohamkpatil@gmail.com', '9764237777', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000017', 'Yash S', 'Patil', 'Yash S Patil', 'yashspatil@gmail.com', '9764237788', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000016', 'Aditya M', 'Patil', 'Aditya M Patil', 'adityampatil@gmail.com', '9764237799', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000015', 'Omkar A', 'Patil', 'Omkar A Patil', 'omkarapatil@gmail.com', '9764237800', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000014', 'Rohan R', 'Patil', 'Rohan R Patil', 'rohanrpatil@gmail.com', '9764237811', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000013', 'Vishal V', 'Patil', 'Vishal V Patil', 'vishalvpatil@gmail.com', '9764237822', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000012', 'Sagar K', 'Patil', 'Sagar K Patil', 'sagarkpatil@gmail.com', '9764237833', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000011', 'Pratik S', 'Patil', 'Pratik S Patil', 'pratikspatil@gmail.com', '9764237844', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000010', 'Rushikesh M', 'Patil', 'Rushikesh M Patil', 'rushikeshmpatil@gmail.com', '9764237855', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000009', 'Saurabh A', 'Patil', 'Saurabh A Patil', 'saurabhapatil@gmail.com', '9764237866', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000008', 'Nikhil R', 'Patil', 'Nikhil R Patil', 'nikhilrpatil@gmail.com', '9764237877', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000007', 'Akshay V', 'Patil', 'Akshay V Patil', 'akshayvpatil@gmail.com', '9764237888', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000006', 'Prathamesh K', 'Patil', 'Prathamesh K Patil', 'prathameshkpatil@gmail.com', '9764237899', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000005', 'Soham S', 'Patil', 'Soham S Patil', 'sohamspatil@gmail.com', '9764237900', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000004', 'Yash M', 'Patil', 'Yash M Patil', 'yashmpatil@gmail.com', '9764237911', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000003', 'Aditya A', 'Patil', 'Aditya A Patil', 'adityaapatil@gmail.com', '9764237922', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW()),
    ('TG00000002', 'Omkar R', 'Patil', 'Omkar R Patil', 'omkarrpatil@gmail.com', '9764237933', 'Basic', 'expired', 'expired', NULL, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid, 'f7a8b9c0-d1e2-3456-fbcd-567890123456'::uuid, NOW(), NOW())
ON CONFLICT (membership_id) DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    full_name = EXCLUDED.full_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    membership_plan = EXCLUDED.membership_plan,
    membership_status = EXCLUDED.membership_status,
    status = EXCLUDED.status,
    sr_no = EXCLUDED.sr_no,
    location_id = EXCLUDED.location_id,
    created_by = EXCLUDED.created_by,
    updated_at = NOW();
-- IMPORTANT: Using DO UPDATE to ensure seeded members are always present
-- This will insert new members and update existing ones
-- If a member was deleted, running this schema will re-insert them

-- IMPORTANT: All member data has been added to the schema.
-- Total members added: 1832 members (from TG00001858 down to TG00000002).
-- Note: TG00000001 is not present in the source data.
-- Status mappings: 'Active'->'active', 'Expired'->'expired', 'About to expire'->'about_to_expire',
-- 'In Buffer Period (Primary)'->'in_buffer_period', 'Error'->'error', 'No Memberships'->'no_memberships'

-- =====================================================
-- ANNOUNCEMENTS (For In-App Notifications)
-- =====================================================

CREATE TABLE IF NOT EXISTS announcements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'info', -- info, success, warning, error, promotion
    target_audience VARCHAR(50) DEFAULT 'all', -- all, members, staff, specific_location
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    scheduled_at TIMESTAMP WITH TIME ZONE,
    sent_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'draft', -- draft, scheduled, sent, cancelled
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_announcements_status ON announcements(status);
CREATE INDEX IF NOT EXISTS idx_announcements_location ON announcements(location_id);
CREATE INDEX IF NOT EXISTS idx_announcements_scheduled ON announcements(scheduled_at);

-- =====================================================
-- FIX MEMBER: Numan Imtiyaz Shaikh (remove duplicates and update full_name)
-- =====================================================
-- ⚠️ COMMENTED OUT TO PRESERVE EXISTING MEMBER DATA
-- First, delete any duplicate entries (keep the one with the correct UUID from first INSERT)
-- DELETE FROM members 
-- WHERE (membership_id = 'TG00001999' 
--    OR phone = '7666978320' 
--    OR email = 'numanvalo@gmail.com')
--    AND id != 'f8c9d0e1-f2a3-4567-bcde-f123456789ab'::uuid;

-- Update full_name for the correct entry (created in first INSERT at line 4122)
UPDATE members 
SET full_name = 'Numan Imtiyaz Shaikh'
WHERE id = 'f8c9d0e1-f2a3-4567-bcde-f123456789ab'::uuid
   AND (full_name IS NULL OR full_name = '' OR full_name != 'Numan Imtiyaz Shaikh');

-- =====================================================
-- MIGRATION: Update foreign keys to CASCADE DELETE for enquiries
-- =====================================================
-- This ensures that when an enquiry is deleted, all related records are also deleted
DO $$
BEGIN
    -- Update enquiry_calls foreign key to CASCADE DELETE
    IF EXISTS (
        SELECT 1 
        FROM information_schema.table_constraints 
        WHERE table_name = 'enquiry_calls' 
        AND constraint_name = 'enquiry_calls_enquiry_id_fkey'
    ) THEN
        ALTER TABLE enquiry_calls DROP CONSTRAINT enquiry_calls_enquiry_id_fkey;
        RAISE NOTICE 'Dropped existing enquiry_calls_enquiry_id_fkey constraint';
    END IF;
    
    ALTER TABLE enquiry_calls 
    ADD CONSTRAINT enquiry_calls_enquiry_id_fkey 
    FOREIGN KEY (enquiry_id) 
    REFERENCES enquiries(id) 
    ON DELETE CASCADE;
    
    RAISE NOTICE 'Added enquiry_calls_enquiry_id_fkey constraint with ON DELETE CASCADE';
    
    -- Update call_assignments foreign key to CASCADE DELETE
    IF EXISTS (
        SELECT 1 
        FROM information_schema.table_constraints 
        WHERE table_name = 'call_assignments' 
        AND constraint_name = 'call_assignments_enquiry_id_fkey'
    ) THEN
        ALTER TABLE call_assignments DROP CONSTRAINT call_assignments_enquiry_id_fkey;
        RAISE NOTICE 'Dropped existing call_assignments_enquiry_id_fkey constraint';
    END IF;
    
    ALTER TABLE call_assignments 
    ADD CONSTRAINT call_assignments_enquiry_id_fkey 
    FOREIGN KEY (enquiry_id) 
    REFERENCES enquiries(id) 
    ON DELETE CASCADE;
    
    RAISE NOTICE 'Added call_assignments_enquiry_id_fkey constraint with ON DELETE CASCADE';
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error updating enquiry foreign keys: %', SQLERRM;
END $$;

-- =====================================================
-- MIGRATION: Ensure updated_at and updated_by exist for enquiries
-- =====================================================
-- This ensures enquiries have proper update tracking, similar to payments
DO $$
BEGIN
    -- Update updated_at to have default if it exists but doesn't have one
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'enquiries' AND column_name = 'updated_at') THEN
        -- Check if it has a default
        IF NOT EXISTS (
            SELECT 1 FROM information_schema.columns 
            WHERE table_name = 'enquiries' 
            AND column_name = 'updated_at' 
            AND column_default IS NOT NULL
        ) THEN
            ALTER TABLE enquiries ALTER COLUMN updated_at SET DEFAULT NOW();
            RAISE NOTICE 'Updated updated_at column to have default value';
        END IF;
    ELSE
        -- Add updated_at if it doesn't exist
        ALTER TABLE enquiries ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
        RAISE NOTICE 'Added updated_at column to enquiries table';
    END IF;
    
    -- Add updated_by if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'enquiries' AND column_name = 'updated_by') THEN
        ALTER TABLE enquiries ADD COLUMN updated_by UUID REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Added updated_by column to enquiries table';
    END IF;
    
    -- Add foreign key constraint for updated_by if column exists but constraint doesn't
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'enquiries' AND column_name = 'updated_by')
       AND EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'enquiries' AND constraint_name = 'enquiries_updated_by_fkey') THEN
        ALTER TABLE enquiries ADD CONSTRAINT enquiries_updated_by_fkey 
            FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Added foreign key constraint for enquiries.updated_by';
    END IF;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error updating enquiries table with updated_at/updated_by: %', SQLERRM;
END $$;

-- =====================================================
-- MIGRATION: Add missing columns to notifications table
-- =====================================================
DO $$
BEGIN
    -- Add read boolean column (defaults to false)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'notifications' AND column_name = 'read') THEN
        ALTER TABLE notifications ADD COLUMN read BOOLEAN DEFAULT false;
        RAISE NOTICE 'Added read column to notifications table';
    END IF;
    
    -- Add action_url for navigation
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'notifications' AND column_name = 'action_url') THEN
        ALTER TABLE notifications ADD COLUMN action_url TEXT;
        RAISE NOTICE 'Added action_url column to notifications table';
    END IF;
    
    -- Add related_entity_type (e.g., 'enquiry', 'booking', 'order', 'followup')
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'notifications' AND column_name = 'related_entity_type') THEN
        ALTER TABLE notifications ADD COLUMN related_entity_type VARCHAR(50);
        RAISE NOTICE 'Added related_entity_type column to notifications table';
    END IF;
    
    -- Add related_entity_id (UUID of the related entity)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'notifications' AND column_name = 'related_entity_id') THEN
        ALTER TABLE notifications ADD COLUMN related_entity_id UUID;
        RAISE NOTICE 'Added related_entity_id column to notifications table';
    END IF;
    
    -- Add location_id if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'notifications' AND column_name = 'location_id') THEN
        ALTER TABLE notifications ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL;
        RAISE NOTICE 'Added location_id column to notifications table';
    END IF;
    
    -- Add created_by to track who created the notification
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'notifications' AND column_name = 'created_by') THEN
        ALTER TABLE notifications ADD COLUMN created_by UUID REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Added created_by column to notifications table';
    END IF;
    
    -- Create indexes for better query performance
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_notifications_user_read') THEN
        CREATE INDEX idx_notifications_user_read ON notifications(user_id, read);
        RAISE NOTICE 'Created index idx_notifications_user_read';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_notifications_related_entity') THEN
        CREATE INDEX idx_notifications_related_entity ON notifications(related_entity_type, related_entity_id);
        RAISE NOTICE 'Created index idx_notifications_related_entity';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_notifications_location') THEN
        CREATE INDEX idx_notifications_location ON notifications(location_id);
        RAISE NOTICE 'Created index idx_notifications_location';
    END IF;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error updating notifications table: %', SQLERRM;
END $$;

-- =====================================================
-- EMPLOYEE ENHANCEMENT TABLES
-- =====================================================

-- Employee Documents Table
CREATE TABLE IF NOT EXISTS employee_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    document_type VARCHAR(50) NOT NULL, -- 'aadhar', 'pan', 'certificate', 'degree', 'experience', 'photo_id', 'address_proof', 'bank_details', 'other'
    document_name VARCHAR(255) NOT NULL,
    document_url TEXT NOT NULL,
    file_size INTEGER, -- in bytes
    mime_type VARCHAR(100),
    uploaded_at TIMESTAMP DEFAULT NOW(),
    uploaded_by UUID REFERENCES users(id),
    verified BOOLEAN DEFAULT false,
    verified_at TIMESTAMP,
    verified_by UUID REFERENCES users(id),
    notes TEXT,
    location_id UUID REFERENCES locations(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_employee_documents_employee ON employee_documents(employee_id);
CREATE INDEX IF NOT EXISTS idx_employee_documents_type ON employee_documents(document_type);
CREATE INDEX IF NOT EXISTS idx_employee_documents_location ON employee_documents(location_id);

COMMENT ON TABLE employee_documents IS 'Stores employee document uploads (certificates, IDs, etc.)';

-- Employee Appreciation Table
CREATE TABLE IF NOT EXISTS employee_appreciation (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    appreciation_type VARCHAR(50) NOT NULL, -- 'award', 'recognition', 'bonus', 'certificate', 'appreciation_letter', 'employee_of_month', 'performance_bonus'
    title VARCHAR(255) NOT NULL,
    description TEXT,
    amount DECIMAL(10,2), -- for monetary appreciation
    certificate_url TEXT,
    given_by UUID REFERENCES users(id),
    given_at TIMESTAMP DEFAULT NOW(),
    announcement_made BOOLEAN DEFAULT false,
    public BOOLEAN DEFAULT true, -- whether to show in public feed
    location_id UUID REFERENCES locations(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_employee_appreciation_employee ON employee_appreciation(employee_id);
CREATE INDEX IF NOT EXISTS idx_employee_appreciation_type ON employee_appreciation(appreciation_type);
CREATE INDEX IF NOT EXISTS idx_employee_appreciation_date ON employee_appreciation(given_at);
CREATE INDEX IF NOT EXISTS idx_employee_appreciation_location ON employee_appreciation(location_id);

COMMENT ON TABLE employee_appreciation IS 'Stores employee awards, recognition, and appreciation records';

-- Employee Remarks Table
CREATE TABLE IF NOT EXISTS employee_remarks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    remark_type VARCHAR(50) NOT NULL, -- 'positive', 'negative', 'neutral', 'warning', 'feedback'
    remark TEXT NOT NULL,
    severity VARCHAR(20), -- 'low', 'medium', 'high', 'critical'
    created_by UUID REFERENCES users(id),
    is_private BOOLEAN DEFAULT false,
    action_required BOOLEAN DEFAULT false,
    action_taken BOOLEAN DEFAULT false,
    action_notes TEXT,
    location_id UUID REFERENCES locations(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_employee_remarks_employee ON employee_remarks(employee_id);
CREATE INDEX IF NOT EXISTS idx_employee_remarks_type ON employee_remarks(remark_type);
CREATE INDEX IF NOT EXISTS idx_employee_remarks_location ON employee_remarks(location_id);

COMMENT ON TABLE employee_remarks IS 'Stores remarks and feedback for employees';

-- =====================================================
-- STOCK MANAGEMENT ENHANCEMENT TABLES
-- =====================================================

-- Stock Categories Table
CREATE TABLE IF NOT EXISTS stock_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL, -- 'gym', 'nutricare', 'housekeeping', 'nutrition', 'machine', 'cafe', 'massage', 'other'
    description TEXT,
    icon VARCHAR(50),
    color VARCHAR(20),
    location_id UUID REFERENCES locations(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(name, location_id)
);

CREATE INDEX IF NOT EXISTS idx_stock_categories_location ON stock_categories(location_id);
CREATE INDEX IF NOT EXISTS idx_stock_categories_active ON stock_categories(is_active);

COMMENT ON TABLE stock_categories IS 'Categories for different types of stock (gym, nutricare, housekeeping, etc.)';

-- Enhanced Gym Stock (add category support)
ALTER TABLE gym_stock ADD COLUMN IF NOT EXISTS category_id UUID REFERENCES stock_categories(id);
ALTER TABLE gym_stock ADD COLUMN IF NOT EXISTS is_equipment BOOLEAN DEFAULT false;
ALTER TABLE gym_stock ADD COLUMN IF NOT EXISTS maintenance_required BOOLEAN DEFAULT false;
ALTER TABLE gym_stock ADD COLUMN IF NOT EXISTS last_maintenance_date DATE;
ALTER TABLE gym_stock ADD COLUMN IF NOT EXISTS next_maintenance_date DATE;
ALTER TABLE gym_stock ADD COLUMN IF NOT EXISTS maintenance_notes TEXT;

CREATE INDEX IF NOT EXISTS idx_gym_stock_category ON gym_stock(category_id);
CREATE INDEX IF NOT EXISTS idx_gym_stock_equipment ON gym_stock(is_equipment);

-- Nutricare Stock Table
CREATE TABLE IF NOT EXISTS nutricare_stock (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES stock_categories(id),
    item_name VARCHAR(255) NOT NULL,
    item_code VARCHAR(50),
    description TEXT,
    unit VARCHAR(50), -- 'pieces', 'kg', 'liters', 'boxes'
    current_quantity INTEGER DEFAULT 0,
    minimum_quantity INTEGER DEFAULT 0,
    maximum_quantity INTEGER,
    unit_price DECIMAL(10,2),
    supplier VARCHAR(255),
    last_restocked_date DATE,
    expiry_date DATE,
    location_id UUID REFERENCES locations(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_nutricare_stock_category ON nutricare_stock(category_id);
CREATE INDEX IF NOT EXISTS idx_nutricare_stock_location ON nutricare_stock(location_id);
CREATE INDEX IF NOT EXISTS idx_nutricare_stock_active ON nutricare_stock(is_active);
CREATE INDEX IF NOT EXISTS idx_nutricare_stock_low ON nutricare_stock(current_quantity, minimum_quantity);

COMMENT ON TABLE nutricare_stock IS 'Stock management for nutricare products';

-- Housekeeping Stock Table
CREATE TABLE IF NOT EXISTS housekeeping_stock (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES stock_categories(id),
    item_name VARCHAR(255) NOT NULL,
    item_code VARCHAR(50),
    description TEXT,
    unit VARCHAR(50), -- 'pieces', 'kg', 'liters', 'boxes'
    current_quantity INTEGER DEFAULT 0,
    minimum_quantity INTEGER DEFAULT 0,
    maximum_quantity INTEGER,
    unit_price DECIMAL(10,2),
    supplier VARCHAR(255),
    last_restocked_date DATE,
    location_id UUID REFERENCES locations(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_housekeeping_stock_category ON housekeeping_stock(category_id);
CREATE INDEX IF NOT EXISTS idx_housekeeping_stock_location ON housekeeping_stock(location_id);
CREATE INDEX IF NOT EXISTS idx_housekeeping_stock_active ON housekeeping_stock(is_active);
CREATE INDEX IF NOT EXISTS idx_housekeeping_stock_low ON housekeeping_stock(current_quantity, minimum_quantity);

COMMENT ON TABLE housekeeping_stock IS 'Stock management for housekeeping supplies';

-- Machine/Equipment Stock Table
CREATE TABLE IF NOT EXISTS machine_stock (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES stock_categories(id),
    equipment_name VARCHAR(255) NOT NULL,
    equipment_code VARCHAR(50),
    brand VARCHAR(100),
    model VARCHAR(100),
    serial_number VARCHAR(100),
    purchase_date DATE,
    purchase_price DECIMAL(10,2),
    warranty_expiry_date DATE,
    condition VARCHAR(50), -- 'excellent', 'good', 'fair', 'poor', 'needs_repair'
    maintenance_schedule VARCHAR(50), -- 'daily', 'weekly', 'monthly', 'quarterly', 'yearly'
    last_maintenance_date DATE,
    next_maintenance_date DATE,
    maintenance_notes TEXT,
    location_id UUID REFERENCES locations(id),
    assigned_to VARCHAR(100), -- area/department
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_machine_stock_category ON machine_stock(category_id);
CREATE INDEX IF NOT EXISTS idx_machine_stock_location ON machine_stock(location_id);
CREATE INDEX IF NOT EXISTS idx_machine_stock_condition ON machine_stock(condition);
CREATE INDEX IF NOT EXISTS idx_machine_stock_maintenance ON machine_stock(next_maintenance_date);
CREATE INDEX IF NOT EXISTS idx_machine_stock_active ON machine_stock(is_active);

COMMENT ON TABLE machine_stock IS 'Stock and maintenance tracking for gym equipment and machines';

-- Machine Maintenance Log
CREATE TABLE IF NOT EXISTS machine_maintenance_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    machine_id UUID NOT NULL REFERENCES machine_stock(id) ON DELETE CASCADE,
    maintenance_type VARCHAR(50), -- 'routine', 'repair', 'inspection', 'emergency'
    description TEXT,
    performed_by UUID REFERENCES users(id),
    performed_at TIMESTAMP DEFAULT NOW(),
    cost DECIMAL(10,2),
    parts_replaced TEXT,
    next_maintenance_date DATE,
    notes TEXT,
    location_id UUID REFERENCES locations(id),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_machine_maintenance_machine ON machine_maintenance_log(machine_id);
CREATE INDEX IF NOT EXISTS idx_machine_maintenance_date ON machine_maintenance_log(performed_at);
CREATE INDEX IF NOT EXISTS idx_machine_maintenance_location ON machine_maintenance_log(location_id);

COMMENT ON TABLE machine_maintenance_log IS 'Maintenance history for gym equipment';

-- =====================================================
-- NOTIFICATION ENHANCEMENT TABLES
-- =====================================================

-- Notification Types Enum (stored as reference table)
CREATE TABLE IF NOT EXISTS notification_types (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    category VARCHAR(50), -- 'member', 'staff', 'system', 'alert'
    default_priority VARCHAR(20) DEFAULT 'medium', -- 'low', 'medium', 'high', 'critical'
    icon VARCHAR(50),
    color VARCHAR(20),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notification_types_code ON notification_types(code);
CREATE INDEX IF NOT EXISTS idx_notification_types_category ON notification_types(category);

COMMENT ON TABLE notification_types IS 'Defines all notification types in the system';

-- Insert notification types
INSERT INTO notification_types (code, name, description, category, default_priority) VALUES
('PT_FOLLOWUP_ENQUIRY', 'PT Followup for Enquiry', 'PT has followup for enquiry', 'member', 'high'),
('FORMALITY_SERVICE_CALL', 'Formality/Service Call', 'Formality service call for card, BC, equalities, membership', 'member', 'medium'),
('FIFTEEN_DAY_WORKOUT_CALL', '15 Day Workout Call', '15 days call for workout', 'member', 'medium'),
('BUDDY_REFERRAL', 'Buddy Referral', 'Buddy referral notification', 'member', 'medium'),
('BC_BOOKING', 'BC Booking', 'Body composition booking notification', 'member', 'high'),
('BC_RENEWAL', 'BC Renewal', 'Body composition renewal notification', 'member', 'high'),
('PT_RENEWAL', 'PT Renewal', 'Personal training renewal notification', 'member', 'high'),
('MEMBERSHIP_RENEWAL', 'Membership Renewal', 'Membership renewal notification', 'member', 'critical'),
('CALL_FOLLOWUP', 'Call Followup', 'Call followup notification', 'member', 'medium'),
('SLOTS_PENDING', 'Slots Pending', 'Pending slots notification', 'staff', 'high'),
('BC_TODAY', 'BC Today', 'Today''s BC appointments', 'staff', 'high'),
('BDAY_CALL_ASSIGNED', 'Birthday Call Assigned', 'Birthday call only for assigned members', 'member', 'medium'),
('DIET_PLAN_UPDATE', 'Diet Plan Update', 'Diet plan update notification', 'member', 'medium'),
('MEMBER_QUERY', 'Member Query', 'Member query notification', 'staff', 'high'),
('ABSENT_MEMBER', 'Absent Member', 'Absent member notification', 'staff', 'high'),
('PAYMENT_DUE', 'Payment Due', 'Payment due notification', 'member', 'high'),
('PAYMENT_OVERDUE', 'Payment Overdue', 'Payment overdue notification', 'member', 'critical'),
('APPOINTMENT_REMINDER', 'Appointment Reminder', 'Appointment reminder notification', 'member', 'medium'),
('CLASS_BOOKING', 'Class Booking', 'Class booking confirmation', 'member', 'medium'),
('FREEZE_REQUEST', 'Freeze Request', 'Membership freeze request', 'staff', 'medium')
ON CONFLICT (code) DO NOTHING;

-- Enhanced Notifications Table
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS notification_type_code VARCHAR(50) REFERENCES notification_types(code);
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS priority VARCHAR(20) DEFAULT 'medium';
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS action_url TEXT;
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS action_label VARCHAR(100);
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS read_at TIMESTAMP;
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS dismissed_at TIMESTAMP;
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS metadata JSONB;
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS expires_at TIMESTAMP;
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS sent_via VARCHAR(50)[]; -- ['app', 'email', 'whatsapp', 'sms']
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS delivery_status JSONB; -- {app: 'delivered', email: 'sent', whatsapp: 'failed'}

CREATE INDEX IF NOT EXISTS idx_notifications_type_code ON notifications(notification_type_code);
CREATE INDEX IF NOT EXISTS idx_notifications_priority ON notifications(priority);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(read_at);
CREATE INDEX IF NOT EXISTS idx_notifications_dismissed ON notifications(dismissed_at);
CREATE INDEX IF NOT EXISTS idx_notifications_expires ON notifications(expires_at);

-- Notification Preferences Table
CREATE TABLE IF NOT EXISTS notification_preferences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    notification_type_code VARCHAR(50) REFERENCES notification_types(code),
    enabled BOOLEAN DEFAULT true,
    channels VARCHAR(50)[], -- ['app', 'email', 'whatsapp', 'sms']
    frequency VARCHAR(50) DEFAULT 'immediate', -- 'immediate', 'hourly', 'daily', 'weekly'
    quiet_hours_start TIME,
    quiet_hours_end TIME,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(user_id, notification_type_code)
);

CREATE INDEX IF NOT EXISTS idx_notification_preferences_user ON notification_preferences(user_id);
CREATE INDEX IF NOT EXISTS idx_notification_preferences_type ON notification_preferences(notification_type_code);

COMMENT ON TABLE notification_preferences IS 'User preferences for notification delivery';

-- Notification Queue Table (for batch processing)
CREATE TABLE IF NOT EXISTS notification_queue (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    notification_type_code VARCHAR(50) REFERENCES notification_types(code),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    priority VARCHAR(20) DEFAULT 'medium',
    channels VARCHAR(50)[], -- ['app', 'email', 'whatsapp', 'sms']
    metadata JSONB,
    scheduled_for TIMESTAMP DEFAULT NOW(),
    processed_at TIMESTAMP,
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'processing', 'sent', 'failed'
    error_message TEXT,
    retry_count INTEGER DEFAULT 0,
    max_retries INTEGER DEFAULT 3,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notification_queue_status ON notification_queue(status);
CREATE INDEX IF NOT EXISTS idx_notification_queue_scheduled ON notification_queue(scheduled_for);
CREATE INDEX IF NOT EXISTS idx_notification_queue_user ON notification_queue(user_id);
CREATE INDEX IF NOT EXISTS idx_notification_queue_type ON notification_queue(notification_type_code);

COMMENT ON TABLE notification_queue IS 'Queue for processing notifications asynchronously';

-- =====================================================
-- CAFE ENHANCEMENT TABLES
-- =====================================================

-- Cafe Packages Table
CREATE TABLE IF NOT EXISTS cafe_packages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    items JSONB NOT NULL, -- [{menu_item_id: uuid, quantity: 1}, ...]
    original_price DECIMAL(10,2),
    package_price DECIMAL(10,2) NOT NULL,
    discount_percentage DECIMAL(5,2),
    valid_from DATE,
    valid_to DATE,
    max_orders_per_day INTEGER,
    location_id UUID REFERENCES locations(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cafe_packages_location ON cafe_packages(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_packages_active ON cafe_packages(is_active);
CREATE INDEX IF NOT EXISTS idx_cafe_packages_valid ON cafe_packages(valid_from, valid_to);

COMMENT ON TABLE cafe_packages IS 'Cafe meal packages and combo offers';

-- =====================================================
-- DASHBOARD ENHANCEMENT TABLES
-- =====================================================

-- Dashboard Filters/Preferences
CREATE TABLE IF NOT EXISTS dashboard_preferences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    dashboard_type VARCHAR(50) NOT NULL, -- 'front_desk', 'back_office', 'pt_manager', etc.
    default_filters JSONB, -- {status: 'active', date_range: 'today', etc.}
    visible_widgets VARCHAR(50)[], -- ['enquiries', 'payments', 'bookings', etc.]
    widget_order JSONB, -- {enquiries: 1, payments: 2, etc.}
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(user_id, dashboard_type)
);

CREATE INDEX IF NOT EXISTS idx_dashboard_preferences_user ON dashboard_preferences(user_id);
CREATE INDEX IF NOT EXISTS idx_dashboard_preferences_type ON dashboard_preferences(dashboard_type);

COMMENT ON TABLE dashboard_preferences IS 'User preferences for dashboard customization';

-- =====================================================
-- ADDITIONAL HELPER TABLES
-- =====================================================

-- System Configuration Table
CREATE TABLE IF NOT EXISTS system_configuration (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    config_key VARCHAR(100) NOT NULL UNIQUE,
    config_value JSONB NOT NULL,
    description TEXT,
    category VARCHAR(50), -- 'notification', 'stock', 'employee', 'general'
    is_encrypted BOOLEAN DEFAULT false,
    updated_by UUID REFERENCES users(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_system_configuration_key ON system_configuration(config_key);
CREATE INDEX IF NOT EXISTS idx_system_configuration_category ON system_configuration(category);

COMMENT ON TABLE system_configuration IS 'System-wide configuration settings';

-- Insert default configurations
INSERT INTO system_configuration (config_key, config_value, description, category) VALUES
('notification.enabled', 'true', 'Enable/disable notification system', 'notification'),
('notification.batch_size', '100', 'Number of notifications to process in batch', 'notification'),
('notification.retry_delay_minutes', '5', 'Delay between notification retries', 'notification'),
('stock.low_stock_threshold_percentage', '20', 'Percentage threshold for low stock alerts', 'stock'),
('stock.auto_reorder_enabled', 'false', 'Enable automatic reorder for low stock', 'stock'),
('employee.document_max_size_mb', '10', 'Maximum document upload size in MB', 'employee'),
('employee.photo_max_size_mb', '5', 'Maximum photo upload size in MB', 'employee')
ON CONFLICT (config_key) DO NOTHING;

-- =====================================================
-- TRIGGERS AND FUNCTIONS
-- =====================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Add triggers for updated_at
DO $$ 
BEGIN
    -- Employee tables
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_employee_documents_updated_at') THEN
        CREATE TRIGGER update_employee_documents_updated_at BEFORE UPDATE ON employee_documents
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_employee_appreciation_updated_at') THEN
        CREATE TRIGGER update_employee_appreciation_updated_at BEFORE UPDATE ON employee_appreciation
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_employee_remarks_updated_at') THEN
        CREATE TRIGGER update_employee_remarks_updated_at BEFORE UPDATE ON employee_remarks
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    -- Stock tables
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_stock_categories_updated_at') THEN
        CREATE TRIGGER update_stock_categories_updated_at BEFORE UPDATE ON stock_categories
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_nutricare_stock_updated_at') THEN
        CREATE TRIGGER update_nutricare_stock_updated_at BEFORE UPDATE ON nutricare_stock
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_housekeeping_stock_updated_at') THEN
        CREATE TRIGGER update_housekeeping_stock_updated_at BEFORE UPDATE ON housekeeping_stock
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_machine_stock_updated_at') THEN
        CREATE TRIGGER update_machine_stock_updated_at BEFORE UPDATE ON machine_stock
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_cafe_packages_updated_at') THEN
        CREATE TRIGGER update_cafe_packages_updated_at BEFORE UPDATE ON cafe_packages
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_notification_preferences_updated_at') THEN
        CREATE TRIGGER update_notification_preferences_updated_at BEFORE UPDATE ON notification_preferences
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_dashboard_preferences_updated_at') THEN
        CREATE TRIGGER update_dashboard_preferences_updated_at BEFORE UPDATE ON dashboard_preferences
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'update_system_configuration_updated_at') THEN
        CREATE TRIGGER update_system_configuration_updated_at BEFORE UPDATE ON system_configuration
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
END $$;

-- Function to check low stock and create notifications
CREATE OR REPLACE FUNCTION check_low_stock()
RETURNS void AS $$
DECLARE
    low_stock_record RECORD;
BEGIN
    -- Check gym stock
    FOR low_stock_record IN 
        SELECT id, item_name, current_quantity, minimum_quantity, location_id
        FROM gym_stock
        WHERE current_quantity <= minimum_quantity AND is_active = true
    LOOP
        INSERT INTO notification_queue (
            notification_type_code, title, message, priority, channels, metadata
        ) VALUES (
            'MEMBER_QUERY',
            'Low Stock Alert: ' || low_stock_record.item_name,
            'Stock is running low. Current: ' || low_stock_record.current_quantity || ', Minimum: ' || low_stock_record.minimum_quantity,
            'high',
            ARRAY['app', 'email'],
            jsonb_build_object('stock_id', low_stock_record.id, 'location_id', low_stock_record.location_id)
        );
    END LOOP;
    
    -- Check nutricare stock
    FOR low_stock_record IN 
        SELECT id, item_name, current_quantity, minimum_quantity, location_id
        FROM nutricare_stock
        WHERE current_quantity <= minimum_quantity AND is_active = true
    LOOP
        INSERT INTO notification_queue (
            notification_type_code, title, message, priority, channels, metadata
        ) VALUES (
            'MEMBER_QUERY',
            'Low Nutricare Stock Alert: ' || low_stock_record.item_name,
            'Nutricare stock is running low. Current: ' || low_stock_record.current_quantity || ', Minimum: ' || low_stock_record.minimum_quantity,
            'high',
            ARRAY['app', 'email'],
            jsonb_build_object('stock_id', low_stock_record.id, 'location_id', low_stock_record.location_id)
        );
    END LOOP;
    
    -- Check housekeeping stock
    FOR low_stock_record IN 
        SELECT id, item_name, current_quantity, minimum_quantity, location_id
        FROM housekeeping_stock
        WHERE current_quantity <= minimum_quantity AND is_active = true
    LOOP
        INSERT INTO notification_queue (
            notification_type_code, title, message, priority, channels, metadata
        ) VALUES (
            'MEMBER_QUERY',
            'Low Housekeeping Stock Alert: ' || low_stock_record.item_name,
            'Housekeeping stock is running low. Current: ' || low_stock_record.current_quantity || ', Minimum: ' || low_stock_record.minimum_quantity,
            'high',
            ARRAY['app', 'email'],
            jsonb_build_object('stock_id', low_stock_record.id, 'location_id', low_stock_record.location_id)
        );
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Function to check upcoming maintenance
CREATE OR REPLACE FUNCTION check_upcoming_maintenance()
RETURNS void AS $$
DECLARE
    maintenance_record RECORD;
BEGIN
    FOR maintenance_record IN 
        SELECT id, equipment_name, next_maintenance_date, location_id
        FROM machine_stock
        WHERE next_maintenance_date <= CURRENT_DATE + INTERVAL '7 days'
        AND next_maintenance_date >= CURRENT_DATE
        AND is_active = true
    LOOP
        INSERT INTO notification_queue (
            notification_type_code, title, message, priority, channels, metadata
        ) VALUES (
            'MEMBER_QUERY',
            'Upcoming Maintenance: ' || maintenance_record.equipment_name,
            'Maintenance due on ' || maintenance_record.next_maintenance_date,
            'medium',
            ARRAY['app', 'email'],
            jsonb_build_object('machine_id', maintenance_record.id, 'location_id', maintenance_record.location_id)
        );
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- VIEWS FOR REPORTING
-- =====================================================

-- View: All Stock Consolidated (for Accountant)
CREATE OR REPLACE VIEW v_all_stock_consolidated AS
SELECT 
    'gym' as stock_type,
    id,
    name as item_name,
    quantity as current_quantity,
    0 as minimum_quantity, -- gym_stock doesn't have minimum_quantity
    NULL::DECIMAL(10,2) as unit_price, -- gym_stock doesn't have unit_price
    location_id,
    true as is_active -- gym_stock doesn't have is_active, assume all active
FROM gym_stock
UNION ALL
SELECT 
    'nutricare' as stock_type,
    id,
    item_name,
    current_quantity,
    minimum_quantity,
    unit_price,
    location_id,
    is_active
FROM nutricare_stock
UNION ALL
SELECT 
    'housekeeping' as stock_type,
    id,
    item_name,
    current_quantity,
    minimum_quantity,
    unit_price,
    location_id,
    is_active
FROM housekeeping_stock
UNION ALL
SELECT 
    'cafe' as stock_type,
    id,
    item_name,
    quantity as current_quantity,
    min_quantity as minimum_quantity,
    NULL::DECIMAL(10,2) as unit_price, -- cafe_stock doesn't have unit_price
    location_id,
    true as is_active -- cafe_stock doesn't have is_active, assume all active
FROM cafe_stock;

COMMENT ON VIEW v_all_stock_consolidated IS 'Consolidated view of all stock types for accountant';

-- View: Low Stock Alert
CREATE OR REPLACE VIEW v_low_stock_alert AS
SELECT * FROM v_all_stock_consolidated
WHERE current_quantity <= minimum_quantity
AND is_active = true;

COMMENT ON VIEW v_low_stock_alert IS 'All items with low stock across all categories';

-- View: Employee Profile Summary
CREATE OR REPLACE VIEW v_employee_profile_summary AS
SELECT 
    u.id,
    u.name as full_name,
    u.email,
    u.phone,
    u.role,
    u.location_id,
    COUNT(DISTINCT ed.id) as document_count,
    COUNT(DISTINCT ea.id) as appreciation_count,
    COUNT(DISTINCT er.id) as remark_count,
    MAX(ea.given_at) as last_appreciation_date,
    MAX(er.created_at) as last_remark_date
FROM users u
LEFT JOIN employee_documents ed ON u.id = ed.employee_id
LEFT JOIN employee_appreciation ea ON u.id = ea.employee_id
LEFT JOIN employee_remarks er ON u.id = er.employee_id
WHERE u.role IN ('front_desk', 'trainer', 'nutritionist', 'pt_manager', 'accountant', 'back_office', 'cafe_staff', 'floor_supervisor', 'manager')
GROUP BY u.id, u.name, u.email, u.phone, u.role, u.location_id;

COMMENT ON VIEW v_employee_profile_summary IS 'Summary of employee profiles with document and appreciation counts';

-- View: Unread Notifications Count
CREATE OR REPLACE VIEW v_unread_notifications_count AS
SELECT 
    user_id,
    COUNT(*) as unread_count,
    COUNT(*) FILTER (WHERE priority = 'critical') as critical_count,
    COUNT(*) FILTER (WHERE priority = 'high') as high_count
FROM notifications
WHERE read_at IS NULL
AND dismissed_at IS NULL
AND (expires_at IS NULL OR expires_at > NOW())
GROUP BY user_id;

COMMENT ON VIEW v_unread_notifications_count IS 'Count of unread notifications per user by priority';

-- =====================================================
-- GRANT PERMISSIONS
-- =====================================================

-- Grant permissions on new tables (adjust role names as needed)
DO $$ 
BEGIN
    -- Employee tables
    GRANT ALL ON employee_documents TO authenticated;
    GRANT ALL ON employee_appreciation TO authenticated;
    GRANT ALL ON employee_remarks TO authenticated;
    
    -- Stock tables
    GRANT ALL ON stock_categories TO authenticated;
    GRANT ALL ON nutricare_stock TO authenticated;
    GRANT ALL ON housekeeping_stock TO authenticated;
    GRANT ALL ON machine_stock TO authenticated;
    GRANT ALL ON machine_maintenance_log TO authenticated;
    
    -- Notification tables
    GRANT ALL ON notification_types TO authenticated;
    GRANT ALL ON notification_preferences TO authenticated;
    GRANT ALL ON notification_queue TO authenticated;
    
    -- Cafe tables
    GRANT ALL ON cafe_packages TO authenticated;
    
    -- Other tables
    GRANT ALL ON dashboard_preferences TO authenticated;
    GRANT ALL ON system_configuration TO authenticated;
    
    -- Views
    GRANT SELECT ON v_all_stock_consolidated TO authenticated;
    GRANT SELECT ON v_low_stock_alert TO authenticated;
    GRANT SELECT ON v_employee_profile_summary TO authenticated;
    GRANT SELECT ON v_unread_notifications_count TO authenticated;
EXCEPTION
    WHEN undefined_object THEN
        RAISE NOTICE 'Role "authenticated" does not exist. Skipping grants.';
END $$;

-- =====================================================
-- USER ROLES SEED DATA
-- =====================================================

-- Create roles reference table if it doesn't exist
CREATE TABLE IF NOT EXISTS user_roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    role_code VARCHAR(50) NOT NULL UNIQUE,
    role_name VARCHAR(100) NOT NULL,
    description TEXT,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    requires_location BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Insert all roles with proper ordering
INSERT INTO user_roles (role_code, role_name, description, display_order, requires_location) VALUES
-- Staff Roles (Location-based)
('front_desk', 'Front Desk', 'Front desk staff for member registration and services', 1, true),
('back_office', 'Back Office', 'Back office staff for follow-ups and member management', 2, true),
('accountant', 'Accountant', 'Accountant for financial management and reports', 3, true),
('pt_manager', 'PT Manager', 'Personal Trainer Manager for PT and massage management', 4, true),
('trainer', 'Trainer', 'General trainer for member workouts', 5, true),
('nutritionist', 'Nutritionist', 'Nutritionist for diet plans and BC appointments', 6, true),
('cafe', 'Cafe', 'Cafe staff for nutrition cafe management', 7, true),
('cafe_staff', 'Cafe Staff', 'Cafe staff for nutrition cafe management', 7, true),
('floor_supervisor', 'Floor Supervisor', 'Floor supervisor for gym operations', 8, true),
('manager', 'Manager', 'Branch manager for overall branch management', 9, true),
('studio_manager', 'Studio Manager', 'Studio manager for class management', 10, true),
('operations', 'Operations', 'Operations staff for gym operations management', 11, true),
('maintenance', 'Maintenance', 'Maintenance staff for facility upkeep', 12, true),

-- Admin Roles
('admin', 'Administrator', 'Location administrator with full access', 13, true),
('superadmin', 'Super Admin', 'Super administrator with system-wide access', 14, false),

-- Member Role (for reference, not typically in staff dropdown)
('member', 'Member', 'Gym member', 99, true)

ON CONFLICT (role_code) DO UPDATE
SET 
    role_name = EXCLUDED.role_name,
    description = EXCLUDED.description,
    display_order = EXCLUDED.display_order,
    requires_location = EXCLUDED.requires_location,
    updated_at = NOW();

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_user_roles_active ON user_roles(is_active, display_order);
CREATE INDEX IF NOT EXISTS idx_user_roles_code ON user_roles(role_code);

COMMENT ON TABLE user_roles IS 'Reference table for all available user roles in the system';

-- Function to get active roles for dropdown
CREATE OR REPLACE FUNCTION get_active_roles_for_dropdown()
RETURNS TABLE (
    role_code VARCHAR(50),
    role_name VARCHAR(100),
    description TEXT,
    display_order INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        ur.role_code,
        ur.role_name,
        ur.description,
        ur.display_order
    FROM user_roles ur
    WHERE ur.is_active = true
    AND ur.role_code != 'member'  -- Exclude member from staff dropdown
    ORDER BY ur.display_order ASC, ur.role_name ASC;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_active_roles_for_dropdown() IS 'Returns all active roles for dropdown selection, excluding member role';

-- View for easy role access
CREATE OR REPLACE VIEW v_active_roles AS
SELECT 
    role_code,
    role_name,
    description,
    display_order,
    requires_location
FROM user_roles
WHERE is_active = true
AND role_code != 'member'
ORDER BY display_order ASC, role_name ASC;

COMMENT ON VIEW v_active_roles IS 'View of all active roles for staff registration dropdown';

-- Grant permissions
GRANT SELECT ON user_roles TO authenticated;
GRANT SELECT ON v_active_roles TO authenticated;
GRANT EXECUTE ON FUNCTION get_active_roles_for_dropdown() TO authenticated;

-- =====================================================
-- PROGRESS CARDS
-- =====================================================

CREATE TABLE IF NOT EXISTS progress_cards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE NOT NULL,
    trainer_id UUID REFERENCES users(id) ON DELETE SET NULL,
    date DATE NOT NULL,
    -- Header fields (match paper progress card)
    reg_no VARCHAR(100),
    program VARCHAR(255),
    duration VARCHAR(100),
    pin VARCHAR(20),
    -- Health notes (match paper progress card)
    bp_pulse VARCHAR(255),
    sugar VARCHAR(255),
    cardiac_history TEXT,
    thyroid_function TEXT,
    alimentary_tract_ailments TEXT,
    gynecological_problems TEXT,
    joint_problems JSONB DEFAULT '[]', -- ["neck","shoulders","lower_back","hips","knees","others"]
    joint_problems_other TEXT,
    surgeries TEXT,
    due_to_injury TEXT,
    due_to_injury_when TEXT,
    major_illness TEXT,
    major_illness_when TEXT,
    medical TEXT,
    medical_when TEXT,
    surgical TEXT,
    surgical_when TEXT,
    medication TEXT,
    past TEXT,
    present TEXT,
    follow_up TEXT,
    -- Extra (mirrors fitness scheduler footer fields)
    gym_history TEXT,
    sports TEXT,
    eatout TEXT,
    walks TEXT,
    lifestyle TEXT,
    travel TEXT,
    target TEXT,
    precautions TEXT,
    suggested_exercise TEXT,
    next_bc_date DATE,
    trainer_sign TEXT,
    member_sign TEXT,
    floor_manager_sign TEXT,
    weight DECIMAL(5, 2), -- in kg
    height DECIMAL(5, 2), -- in cm
    neck DECIMAL(5, 2), -- in inches
    shoulder DECIMAL(5, 2), -- in inches
    chest DECIMAL(5, 2), -- in inches
    arm DECIMAL(5, 2), -- in inches
    forearm DECIMAL(5, 2), -- in inches
    waist DECIMAL(5, 2), -- in inches
    hips DECIMAL(5, 2), -- in inches
    thigh DECIMAL(5, 2), -- in inches
    calf DECIMAL(5, 2), -- in inches
    bmi DECIMAL(5, 2), -- Auto-calculated: weight(kg) / (height(m))²
    whr DECIMAL(5, 2), -- Auto-calculated: waist / hips
    muscle_control DECIMAL(5, 2),
    fat_control DECIMAL(5, 2),
    bmr DECIMAL(10, 2), -- Basal Metabolic Rate
    fitness_score DECIMAL(5, 2),
    notes TEXT,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    updated_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Ensure next_bc_date exists before creating index (for existing databases)
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS next_bc_date DATE;

CREATE INDEX IF NOT EXISTS idx_progress_cards_member ON progress_cards(member_id);
CREATE INDEX IF NOT EXISTS idx_progress_cards_trainer ON progress_cards(trainer_id);
CREATE INDEX IF NOT EXISTS idx_progress_cards_date ON progress_cards(date);
CREATE INDEX IF NOT EXISTS idx_progress_cards_location ON progress_cards(location_id);
CREATE INDEX IF NOT EXISTS idx_progress_cards_next_bc_date ON progress_cards(next_bc_date);

-- Ensure new progress_cards footer / measurement columns exist in existing databases
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS gym_history TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS sports TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS eatout TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS walks TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS lifestyle TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS travel TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS target TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS precautions TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS suggested_exercise TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS next_bc_date DATE;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS trainer_sign TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS member_sign TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS floor_manager_sign TEXT;
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS weight DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS height DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS neck DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS shoulder DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS chest DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS arm DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS forearm DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS waist DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS hips DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS thigh DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS calf DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS bmi DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS whr DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS muscle_control DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS fat_control DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS bmr DECIMAL(10, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS fitness_score DECIMAL(5, 2);
ALTER TABLE progress_cards ADD COLUMN IF NOT EXISTS notes TEXT;
CREATE UNIQUE INDEX IF NOT EXISTS idx_progress_cards_member_date_unique ON progress_cards(member_id, date);

-- =====================================================
-- FITNESS SCHEDULES (paper template footer fields)
-- =====================================================
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS gym_history TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS sports TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS eatout TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS walks TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS lifestyle TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS travel TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS target TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS health_problems TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS precautions TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS suggested_exercise TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS next_bc_date DATE;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS instructor_sign TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS member_sign TEXT;
ALTER TABLE fitness_schedules ADD COLUMN IF NOT EXISTS floor_manager_sign TEXT;

CREATE INDEX IF NOT EXISTS idx_fitness_schedules_next_bc_date ON fitness_schedules(next_bc_date);

-- =====================================================
-- MEMBERS: 5-YEAR FITNESS JOURNEY (paper form fields)
-- =====================================================
ALTER TABLE members ADD COLUMN IF NOT EXISTS fitness_journey_5_year BOOLEAN DEFAULT false;
ALTER TABLE members ADD COLUMN IF NOT EXISTS fitness_journey_includes JSONB DEFAULT '[]';
ALTER TABLE members ADD COLUMN IF NOT EXISTS fitness_journey_excludes JSONB DEFAULT '[]';

CREATE INDEX IF NOT EXISTS idx_members_fitness_journey_5_year ON members(fitness_journey_5_year);

-- =====================================================
-- NOTIFICATIONS TABLE UPDATES
-- =====================================================

-- Add missing columns to notifications table
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS read BOOLEAN DEFAULT false;
ALTER TABLE notifications ADD COLUMN IF NOT EXISTS location_id UUID REFERENCES locations(id) ON DELETE SET NULL;

-- Create indexes for notifications
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(read);
CREATE INDEX IF NOT EXISTS idx_notifications_location ON notifications(location_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications(user_id, read);
CREATE INDEX IF NOT EXISTS idx_notifications_location_read ON notifications(location_id, read);

-- =====================================================
-- UPDATE FOREIGN KEY CONSTRAINTS FOR USER DELETION
-- =====================================================
-- Update foreign key constraints to allow user deletion by setting references to NULL
DO $$
BEGIN
    -- Update merchandise_sales.sold_by foreign key constraint
    IF EXISTS (SELECT 1 FROM information_schema.table_constraints 
               WHERE table_name = 'merchandise_sales' 
               AND constraint_name = 'merchandise_sales_sold_by_fkey') THEN
        -- Drop existing constraint
        ALTER TABLE merchandise_sales DROP CONSTRAINT IF EXISTS merchandise_sales_sold_by_fkey;
        -- Add new constraint with ON DELETE SET NULL
        ALTER TABLE merchandise_sales ADD CONSTRAINT merchandise_sales_sold_by_fkey 
            FOREIGN KEY (sold_by) REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Updated merchandise_sales.sold_by foreign key constraint to ON DELETE SET NULL';
    END IF;
    
    -- Update supplement_sales.sold_by foreign key constraint
    IF EXISTS (SELECT 1 FROM information_schema.table_constraints 
               WHERE table_name = 'supplement_sales' 
               AND constraint_name = 'supplement_sales_sold_by_fkey') THEN
        -- Drop existing constraint
        ALTER TABLE supplement_sales DROP CONSTRAINT IF EXISTS supplement_sales_sold_by_fkey;
        -- Add new constraint with ON DELETE SET NULL
        ALTER TABLE supplement_sales ADD CONSTRAINT supplement_sales_sold_by_fkey 
            FOREIGN KEY (sold_by) REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Updated supplement_sales.sold_by foreign key constraint to ON DELETE SET NULL';
    END IF;
    
    -- Also check for any unnamed constraints on these columns
    -- For merchandise_sales
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'merchandise_sales' AND column_name = 'sold_by')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'merchandise_sales' 
                       AND constraint_name = 'merchandise_sales_sold_by_fkey') THEN
        -- Check if there's any foreign key constraint on this column
        IF EXISTS (SELECT 1 FROM information_schema.table_constraints tc
                   JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                   WHERE tc.table_name = 'merchandise_sales' 
                   AND tc.constraint_type = 'FOREIGN KEY'
                   AND ccu.column_name = 'sold_by') THEN
            -- Drop the unnamed constraint
            DO $inner$
            DECLARE
                constraint_name_var TEXT;
            BEGIN
                SELECT tc.constraint_name INTO constraint_name_var
                FROM information_schema.table_constraints tc
                JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                WHERE tc.table_name = 'merchandise_sales' 
                AND tc.constraint_type = 'FOREIGN KEY'
                AND ccu.column_name = 'sold_by'
                LIMIT 1;
                
                IF constraint_name_var IS NOT NULL THEN
                    EXECUTE format('ALTER TABLE merchandise_sales DROP CONSTRAINT IF EXISTS %I', constraint_name_var);
                END IF;
            END $inner$;
        END IF;
        -- Add new constraint with ON DELETE SET NULL
        ALTER TABLE merchandise_sales ADD CONSTRAINT merchandise_sales_sold_by_fkey 
            FOREIGN KEY (sold_by) REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Added merchandise_sales.sold_by foreign key constraint with ON DELETE SET NULL';
    END IF;
    
    -- For supplement_sales
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'supplement_sales' AND column_name = 'sold_by')
       AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints 
                       WHERE table_name = 'supplement_sales' 
                       AND constraint_name = 'supplement_sales_sold_by_fkey') THEN
        -- Check if there's any foreign key constraint on this column
        IF EXISTS (SELECT 1 FROM information_schema.table_constraints tc
                   JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                   WHERE tc.table_name = 'supplement_sales' 
                   AND tc.constraint_type = 'FOREIGN KEY'
                   AND ccu.column_name = 'sold_by') THEN
            -- Drop the unnamed constraint
            DO $inner$
            DECLARE
                constraint_name_var TEXT;
            BEGIN
                SELECT tc.constraint_name INTO constraint_name_var
                FROM information_schema.table_constraints tc
                JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
                WHERE tc.table_name = 'supplement_sales' 
                AND tc.constraint_type = 'FOREIGN KEY'
                AND ccu.column_name = 'sold_by'
                LIMIT 1;
                
                IF constraint_name_var IS NOT NULL THEN
                    EXECUTE format('ALTER TABLE supplement_sales DROP CONSTRAINT IF EXISTS %I', constraint_name_var);
                END IF;
            END $inner$;
        END IF;
        -- Add new constraint with ON DELETE SET NULL
        ALTER TABLE supplement_sales ADD CONSTRAINT supplement_sales_sold_by_fkey 
            FOREIGN KEY (sold_by) REFERENCES users(id) ON DELETE SET NULL;
        RAISE NOTICE 'Added supplement_sales.sold_by foreign key constraint with ON DELETE SET NULL';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error updating foreign key constraints: %', SQLERRM;
END $$;

-- =====================================================
-- END OF SCHEMA
-- =====================================================

