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
END $$;

-- Note: After running this schema, you may need to refresh PostgREST schema cache
-- In Supabase Dashboard: Go to Settings > API > Reload Schema
-- Or via SQL: SELECT pg_notify('pgrst', 'reload schema');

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
CREATE TABLE IF NOT EXISTS bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    service_type VARCHAR(100),
    trainer_id UUID,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    date DATE,
    time_slot VARCHAR(50),
    status VARCHAR(50) DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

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
    items JSONB NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    status VARCHAR(50) DEFAULT 'pending',
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Cafe Staff Attendance
CREATE TABLE IF NOT EXISTS cafe_staff_attendance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    staff_id UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    date DATE DEFAULT CURRENT_DATE,
    shift VARCHAR(50),
    check_in TIMESTAMP WITH TIME ZONE,
    check_out TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'present'
);

-- Cafe Asset Checklist
CREATE TABLE IF NOT EXISTS cafe_asset_checklist (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_name VARCHAR(255),
    condition VARCHAR(50),
    checked_by UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Cafe Monthly Audits
CREATE TABLE IF NOT EXISTS cafe_monthly_audits (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    month INTEGER,
    year INTEGER,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    total_sales DECIMAL(10, 2),
    total_expenses DECIMAL(10, 2),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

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
    sold_by UUID REFERENCES users(id),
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
    sold_by UUID REFERENCES users(id),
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

-- =====================================================
-- MASSAGE & WELLNESS
-- =====================================================

-- Massage Therapists
CREATE TABLE IF NOT EXISTS massage_therapists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    specialization VARCHAR(255),
    phone VARCHAR(50),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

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
    reason TEXT,
    status VARCHAR(50) DEFAULT 'active',
    approved_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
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

-- Swimming Tasks
CREATE TABLE IF NOT EXISTS swimming_tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    task_type VARCHAR(100),
    description TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    assigned_to UUID REFERENCES users(id),
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    due_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add location_id to swimming_tasks if it doesn't exist (for existing databases)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'swimming_tasks' AND column_name = 'location_id') THEN
        ALTER TABLE swimming_tasks ADD COLUMN location_id UUID REFERENCES locations(id) ON DELETE SET NULL;
    END IF;
END $$;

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

-- Referral Extensions (Buddy Referral 1-month extension)
CREATE TABLE IF NOT EXISTS referral_extensions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    member_id UUID REFERENCES members(id),
    referral_id UUID REFERENCES referrals(id),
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
END $$;

-- Add payment columns to payments table if they don't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'payments' AND column_name = 'payment_type') THEN
        ALTER TABLE payments ADD COLUMN payment_type VARCHAR(50);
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
        ALTER TABLE enquiries ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE;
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
        'swimming_tasks',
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
        'cafe_staff_attendance',
        'cafe_asset_checklist',
        'cafe_monthly_audits',
        'gym_stock',
        'maintenance_requests'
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

-- Enquiry indexes
CREATE INDEX IF NOT EXISTS idx_enquiries_status ON enquiries(status);
CREATE INDEX IF NOT EXISTS idx_enquiries_location ON enquiries(location_id);
CREATE INDEX IF NOT EXISTS idx_enquiries_location_status ON enquiries(location_id, status);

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
-- ROW LEVEL SECURITY (Optional - Enable as needed)
-- =====================================================

-- ALTER TABLE members ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE users ENABLE ROW LEVEL SECURITY;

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
    is_active BOOLEAN DEFAULT true,
    installation_date DATE,
    last_sync TIMESTAMP WITH TIME ZONE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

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
    -- Report generation
    report_generated BOOLEAN DEFAULT false,
    report_url TEXT,
    shared_with_member BOOLEAN DEFAULT false,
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
        'studio_instructors', 'studio_classes', 'enquiries'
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
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active;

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
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active;

-- Insert front desk users for each location
-- Keep only: frontdesk.sangli, frontdesk.kolhapur, and anjali (Anjali Kulkarni)
INSERT INTO users (id, email, password, password_hash, name, role, location_id, permissions, is_active, created_at)
VALUES 
    (
        'f7a8b9c0-d1e2-3456-fbcd-567890123456',
        'frontdesk.sangli@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Front Desk',
        'front_desk',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["enquiries", "registrations", "members"]',
        true,
        NOW()
    ),
    (
        'a7b8c9d0-e1f2-3456-abcd-567890123456',
        'frontdesk.kolhapur@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu', -- TheXL@Gym2024!Secure
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Kolhapur Front Desk',
        'front_desk',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        '["enquiries", "registrations", "members"]',
        true,
        NOW()
    )
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active;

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
    -- CrossFit/Studio Manager (Muzaffer)
    (
        'c5d6e7f8-a9b0-1234-cdef-345678901234',
        'studio@thexlgym.com',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
        'Sangli Studio Manager (Muzaffer)',
        'studio_manager',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        '["crossfit", "spinning", "classes", "instructors", "equipment"]',
        true,
        NOW()
    ),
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
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active;

-- =====================================================
-- COMPREHENSIVE SEED DATA FOR ALL TABLES
-- =====================================================

-- Sample Member with complete form data
INSERT INTO members (
    id, first_name, last_name, email, phone, date_of_birth, gender, 
    address, emergency_contact, emergency_phone,
    membership_plan, membership_status, start_date, end_date,
    payment_plan, amount, last_payment_date, next_payment_date,
    location_id, trainer_id, created_by, enquiry_id, documents, tags, notes, status, created_at, updated_at
)
VALUES (
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891',
    'Rajesh',
    'Kumar',
    'rajesh.kumar@example.com',
    '+91-9876543210',
    '1990-05-15',
    'male',
    '123 Main Street, Sangli',
    'Priya Kumar',
    '+91-9876543211',
    'Premium 12 Month',
    'active',
    '2025-01-01',
    '2025-12-31',
    'one_time',
    25000.00,
    '2025-01-01',
    NULL,
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
    'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Created by Front Desk (frontdesk.sangli@thexlgym.com)
    NULL, -- No enquiry_id (direct registration)
    '{
        "membership_id": "XL25001",
        "pin_code": "416416",
        "occupation": "Software Engineer",
        "instagram_id": "@rajesh_kumar",
        "marital_status": "married",
        "anniversary": "2015-06-20",
        "physician_name": "Dr. Anil Patil",
        "physician_phone": "+91-9876543212",
        "package_includes": {"gym_activity": true, "crossfit_spinning": true},
        "interested_in": {"personal_training": true, "massage_steam": true},
        "references": [{"name": "Amit Sharma", "contact": "+91-9876543213"}],
        "medical_history": {"exercised_before": true, "purpose_of_joining": "Weight loss"},
        "service_consents": {"massage": {"accepted": true}, "personal_training": {"accepted": true}},
        "additional_details": {"service_details": "Premium membership with PT and Massage"}
    }'::jsonb,
    ARRAY['premium', 'pt_member'],
    'Active member with premium membership',
    'active',
    NOW(),
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Enquiry
INSERT INTO enquiries (
    id, name, email, phone, source, interest, status, assigned_to, created_by, location_id, notes, follow_up_date, created_at
)
VALUES (
    'b1b2c3d4-e5f6-7890-abcd-ef1234567892',
    'Priya Anil Sharma',
    'priya.sharma@example.com',
    '+91-9876543220',
    'referral',
    'Weight loss and fitness',
    'new',
    'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Assigned to Front Desk (frontdesk.sangli@thexlgym.com)
    'f6a7b8c9-d0e1-2345-fabc-456789012345', -- Created by Front Desk
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
    'Interested in weight loss program. Referred by member. Height: 165cm, Weight: 65kg, BMI: 23.9. Works out 1-3 days per week.',
    '2025-12-10',
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Payment
INSERT INTO payments (
    id, member_id, amount, payment_type, payment_method, payment_date,
    receipt_number, description, location_id, created_by, status
)
VALUES (
    'c1b2c3d4-e5f6-7890-abcd-ef1234567893',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
    25000.00,
    'new_membership',
    'cash',
    '2025-01-01 10:00:00+00',
    'REC-2025-001',
    '12 Month Premium Membership',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Front desk user (Sangli - frontdesk.sangli@thexlgym.com)
    'completed'
)
ON CONFLICT (id) DO NOTHING;

-- Sample PT Session
INSERT INTO pt_sessions (
    id, member_id, trainer_id, location_id, session_date, session_time, duration_minutes, status,
    notes, created_at
)
VALUES (
    'd1b2c3d4-e5f6-7890-abcd-ef1234567894',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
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
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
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
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Member for Kolhapur
INSERT INTO members (
    id, first_name, last_name, email, phone, date_of_birth, gender, 
    address, emergency_contact, emergency_phone,
    membership_plan, membership_status, start_date, end_date,
    payment_plan, amount, last_payment_date, next_payment_date,
    location_id, created_by, enquiry_id, documents, tags, notes, status, created_at, updated_at
)
VALUES (
    'b1b2c3d4-e5f6-7890-abcd-ef1234567892',
    'Amit',
    'Patil',
    'amit.patil@example.com',
    '+91-9876543220',
    '1988-03-20',
    'male',
    '789 MG Road, Kolhapur',
    'Sunita Patil',
    '+91-9876543221',
    'Premium 12 Month',
    'active',
    '2025-01-15',
    '2026-01-15',
    'one_time',
    25000.00,
    '2025-01-15',
    NULL,
    'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur location
    'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Created by Kolhapur Front Desk
    NULL, -- No enquiry_id (direct registration)
    '{"membership_id": "XL25002", "pin_code": "416001", "occupation": "Business Owner"}'::jsonb,
    ARRAY['premium'],
    'Active member',
    'active',
    NOW(),
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Sample Payment for Kolhapur Member
INSERT INTO payments (
    id, member_id, amount, payment_type, payment_method, payment_date,
    receipt_number, description, location_id, created_by, status
)
VALUES (
    'c2b2c3d4-e5f6-7890-abcd-ef1234567894',
    'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Kolhapur member
    25000.00,
    'new_membership',
    'card',
    '2025-01-15 11:00:00+00',
    'REC-2025-002',
    '12 Month Premium Membership',
    'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur location
    'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Front desk user (Kolhapur)
    'completed'
)
ON CONFLICT (id) DO NOTHING;

-- Sample Attendance
INSERT INTO attendance (
    id, member_id, location_id, check_in, check_out, status, created_at, updated_at
)
VALUES (
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member (Sangli)
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW() - INTERVAL '2 hours',
    NOW() - INTERVAL '1 hour',
    'present',
    NOW() - INTERVAL '2 hours',
    NOW() - INTERVAL '2 hours'
),
(
    'a2b2c3d4-e5f6-7890-abcd-ef1234567891',
    'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Kolhapur member
    'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur location
    NOW() - INTERVAL '3 hours',
    NOW() - INTERVAL '2 hours',
    'present',
    NOW() - INTERVAL '3 hours',
    NOW() - INTERVAL '3 hours'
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
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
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
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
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
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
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
    'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Sample member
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
    'c5d6e7f8-a9b0-1234-cdef-345678901234', -- Studio Manager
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
    'c5d6e7f8-a9b0-1234-cdef-345678901234', -- Studio Manager
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- COMPREHENSIVE SAMPLE DATA FOR TESTING
-- =====================================================

-- Additional Members (Kolhapur location)
INSERT INTO members (
    id, first_name, last_name, email, phone, date_of_birth, gender,
    address, emergency_contact, emergency_phone,
    membership_plan, membership_status, start_date, end_date,
    payment_plan, amount, last_payment_date, next_payment_date,
    location_id, created_by, enquiry_id, documents, tags, notes, status, created_at, updated_at
)
VALUES 
    (
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892',
        'Priya',
        'Sharma',
        'priya.sharma@example.com',
        '+91-9876543220',
        '1995-08-20',
        'female',
        '456 Park Avenue, Kolhapur',
        'Emergency Contact',
        '+91-9876543221',
        'Premium 12 Month',
        'active',
        '2025-01-15',
        '2026-01-15',
        'one_time',
        25000.00,
        '2025-01-15',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur location
        'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Created by Kolhapur Front Desk
        NULL, -- No enquiry_id
        '{"membership_id": "XL25002", "pin_code": "416001"}'::jsonb,
        ARRAY['premium'],
        'Active member',
        'active',
        NOW(),
        NOW()
    ),
    (
        'c1b2c3d4-e5f6-7890-abcd-ef1234567893',
        'Amit',
        'Patel',
        'amit.patel@example.com',
        '+91-9876543230',
        '1988-03-10',
        'male',
        '789 Business District, Sangli',
        'Emergency Contact',
        '+91-9876543231',
        'Premium 12 Month',
        'active',
        '2025-02-01',
        '2026-02-01',
        'one_time',
        25000.00,
        '2025-02-01',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli location
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Created by Front Desk
        NULL, -- No enquiry_id
        '{"membership_id": "XL25003", "pin_code": "416416"}'::jsonb,
        ARRAY['premium'],
        'Active member',
        'active',
        NOW(),
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Attendance Records
INSERT INTO attendance (id, member_id, location_id, check_in, check_out, status, created_at, updated_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef123456789a',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-05 07:00:00+00',
        '2025-12-05 08:30:00+00',
        'present',
        NOW(),
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef123456789b',
        'c1b2c3d4-e5f6-7890-abcd-ef1234567893', -- Amit Patel
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-05 18:00:00+00',
        '2025-12-05 19:30:00+00',
        'present',
        NOW(),
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef123456789c',
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        '2025-12-05 09:00:00+00',
        '2025-12-05 10:30:00+00',
        'present',
        NOW(),
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        'personal_training',
        'b8c9d0e1-f2a3-4567-bcde-678901234567', -- Trainer
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-10',
        '18:00',
        'confirmed'
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678a0',
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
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
        'c1b2c3d4-e5f6-7890-abcd-ef1234567893', -- Amit Patel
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        'e1f2a3b4-c5d6-7890-efab-901234567890', -- Nutritionist
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Massage Therapists
INSERT INTO massage_therapists (id, name, specialization, phone, is_active, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b3',
        'Sunita Desai',
        'Deep Tissue, Swedish',
        '+91-9876543240',
        true,
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678b4',
        'Ravi Kulkarni',
        'Sports Massage, Thai',
        '+91-9876543250',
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        'confirmed',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c1',
        'a1b2c3d4-e5f6-7890-abcd-ef12345678bf',
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
        'confirmed',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Additional Payments
INSERT INTO payments (id, member_id, amount, payment_type, payment_method, payment_date, receipt_number, description, location_id, created_by, status)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c2',
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
        25000.00,
        'new_membership',
        'card',
        '2025-01-15 11:00:00+00',
        'REC-2025-002',
        '12 Month Premium Membership',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Kolhapur Front Desk
        'completed'
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c3',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        5000.00,
        'pt',
        'cash',
        '2025-12-01 10:00:00+00',
        'REC-2025-003',
        'PT Package - 10 Sessions',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'completed'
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

-- Cafe Asset Checklist
INSERT INTO cafe_asset_checklist (id, asset_name, condition, checked_by, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c8',
        'Coffee Machine',
        'good',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'Regular maintenance done',
        NOW()
    ),
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678c9',
        'Refrigerator',
        'good',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'Working properly',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Cafe Monthly Audits
INSERT INTO cafe_monthly_audits (id, month, year, total_sales, total_expenses, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ca',
        11,
        2025,
        150000.00,
        80000.00,
        'November 2025 audit - good performance',
        NOW()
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'c1b2c3d4-e5f6-7890-abcd-ef1234567893', -- Amit Patel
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar member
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
        'a7b8c9d0-e1f2-3456-abcd-567890123456', -- Kolhapur Front Desk
        'membership_renewal',
        'Called member regarding membership renewal, interested in renewing',
        'completed',
        '2025-12-20',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Swimming Tasks
INSERT INTO swimming_tasks (id, member_id, task_type, description, status, assigned_to, location_id, due_date, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e5',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        'pool_maintenance',
        'Clean and maintain swimming pool',
        'pending',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        '2025-12-06',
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

-- Enquiry Calls
INSERT INTO enquiry_calls (id, enquiry_id, staff_id, call_type, outcome, notes, duration_minutes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678e9',
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Enquiry ID
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'follow_up', -- call_type
        'interested', -- outcome
        'Called to follow up on enquiry, member interested in visiting',
        10, -- duration_minutes
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- New Member Checklist
INSERT INTO new_member_checklist (id, member_id, item_name, is_completed, completed_by, completed_at, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ea',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
        'birthday',
        'Happy Birthday! Wishing you a healthy and fit year ahead!',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk
        'sent',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Call Assignments
INSERT INTO call_assignments (id, staff_id, member_id, enquiry_id, assignment_type, status, due_date, notes, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ed',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from frontdesk@thexlgym.com to frontdesk.sangli@thexlgym.com -- Front Desk (staff_id)
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Member (member_id)
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Enquiry (enquiry_id)
        'follow_up', -- assignment_type
        'pending', -- status
        '2025-12-10', -- due_date
        'Follow up call assignment for enquiry',
        NOW()
    )
ON CONFLICT (id) DO NOTHING;

-- Audit Logs
INSERT INTO audit_logs (id, user_id, action, entity_type, entity_id, old_values, new_values, ip_address, user_agent, created_at)
VALUES 
    (
        'a1b2c3d4-e5f6-7890-abcd-ef12345678ee',
        'd4e5f6a7-b8c9-0123-defa-234567890123', -- Sangli Admin
        'Created new member: Rajesh Kumar',
        'member',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891',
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar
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
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar (member)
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

-- Sample InBody Devices
INSERT INTO inbody_devices (id, device_name, device_model, device_serial, location_id, api_endpoint, account_name, is_active, installation_date, created_at, updated_at)
VALUES 
    (
        'b1c2d3e4-f5a6-8901-cdef-123456789012',
        'InBody 570',
        'InBody 570',
        'INB570-001',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890', -- Sangli
        'https://apiusa.lookinbody.com',
        'thexlgym',
        true,
        '2025-01-01',
        NOW(),
        NOW()
    ),
    (
        'b1c2d3e4-f5a6-8901-cdef-123456789013',
        'InBody 570',
        'InBody 570',
        'INB570-002',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901', -- Kolhapur
        'https://apiusa.lookinbody.com',
        'thexlgym',
        true,
        '2025-01-01',
        NOW(),
        NOW()
    )
ON CONFLICT (device_serial) DO NOTHING;

-- Sample InBody User Mappings
INSERT INTO inbody_user_mapping (id, inbody_user_id, inbody_user_token, member_id, device_id, is_active, enrolled_at, created_at, updated_at)
VALUES 
    (
        'c1d2e3f4-a5b6-9012-cdef-234567890123',
        '1001', -- InBody UserID
        '9876543210', -- Phone number (UserToken)
        'a1b2c3d4-e5f6-7890-abcd-ef1234567891', -- Rajesh Kumar (member)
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
        'b1b2c3d4-e5f6-7890-abcd-ef1234567892', -- Priya Sharma (correct member ID)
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
    send_via VARCHAR(50) DEFAULT 'whatsapp', -- whatsapp, sms, email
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
    ('notifications', '{"email_enabled": true, "sms_enabled": false, "membership_reminders": true, "birthday_wishes": true}'::jsonb, 'Notification settings'),
    ('features', '{"essl_integration": true, "inbody_integration": true, "cafe_management": true, "nutrition_management": true}'::jsonb, 'Feature flags')
ON CONFLICT (key) DO NOTHING;

-- =====================================================
-- GRANT PERMISSIONS
-- =====================================================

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

-- Additional Front Desk Users - Keep only Anjali (Anjali Kulkarni)
-- Other sample users removed - only anjali, frontdesk.sangli, and frontdesk.kolhapur remain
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
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    password = EXCLUDED.password,
    password_hash = EXCLUDED.password_hash,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    location_id = EXCLUDED.location_id,
    permissions = EXCLUDED.permissions,
    is_active = EXCLUDED.is_active;

-- Sample Enquiries for Current Month (December 2025) - Created by different front desk users
INSERT INTO enquiries (
    id, name, email, phone, source, interest, status, assigned_to, created_by, location_id, notes, follow_up_date, created_at
)
VALUES 
    -- Sangli Location - Created by frontdesk.sangli@thexlgym.com
    (
        'e0e01234-5678-90ab-cdef-123456789abc',
        'Arjun Singh',
        'arjun.singh@example.com',
        '+91-9876544001',
        'walk_in',
        'Muscle building and strength training',
        'converted',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Interested in premium membership with PT',
        '2025-12-15',
        '2025-12-01 10:30:00'
    ),
    (
        'e0e02345-6789-01bc-def2-23456789abcd',
        'Meera Joshi',
        'meera.joshi@example.com',
        '+91-9876544002',
        'online',
        'Weight loss and cardio',
        'converted',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Looking for 6-month membership',
        '2025-12-18',
        '2025-12-02 14:20:00'
    ),
    (
        'e0e03456-7890-12cd-ef23-3456789abcde',
        'Karan Malhotra',
        'karan.malhotra@example.com',
        '+91-9876544003',
        'referral',
        'General fitness',
        'converted',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Referred by existing member',
        '2025-12-20',
        '2025-12-03 11:15:00'
    ),
    (
        'e0e04567-8901-23de-f234-456789abcdef',
        'Priya Reddy',
        'priya.reddy@example.com',
        '+91-9876544004',
        'walk_in',
        'Yoga and flexibility',
        'new',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Interested in classes',
        '2025-12-22',
        '2025-12-05 09:45:00'
    ),
    (
        'e0e05678-9012-34ef-f345-56789abcdef0',
        'Rohit Sharma',
        'rohit.sharma@example.com',
        '+91-9876544005',
        'online',
        'Body transformation',
        'converted',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Premium membership with nutrition',
        '2025-12-25',
        '2025-12-07 16:30:00'
    ),
    -- Sangli Location - Created by frontdesk.sangli@thexlgym.com
    (
        'e0e06789-0123-45f0-f456-6789abcdef01',
        'Anita Deshmukh',
        'anita.deshmukh@example.com',
        '+91-9876544006',
        'walk_in',
        'Weight loss',
        'converted',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Standard membership',
        '2025-12-28',
        '2025-12-08 13:20:00'
    ),
    (
        'e0e07890-1234-5601-f567-789abcdef012',
        'Suresh Iyer',
        'suresh.iyer@example.com',
        '+91-9876544007',
        'referral',
        'Muscle building',
        'converted',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Premium membership',
        '2025-12-30',
        '2025-12-10 10:00:00'
    ),
    (
        'e0e08901-2345-6712-f678-89abcdef0123',
        'Deepika Nair',
        'deepika.nair@example.com',
        '+91-9876544008',
        'online',
        'Cardio and fitness',
        'new',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'Pending follow-up',
        '2025-12-31',
        '2025-12-12 15:45:00'
    ),
    -- Kolhapur Location - Created by Anjali Kulkarni (anjali - frontdesk2.kolhapur@thexlgym.com)
    (
        'e0e09012-3456-7823-f789-9abcdef01234',
        'Rajesh Pawar',
        'rajesh.pawar@example.com',
        '+91-9876544009',
        'walk_in',
        'Strength training',
        'converted',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'Premium membership',
        '2026-01-02',
        '2025-12-01 11:00:00'
    ),
    (
        'e0e10123-4567-8934-f890-abcdef012345',
        'Sunita Kulkarni',
        'sunita.kulkarni@example.com',
        '+91-9876544010',
        'referral',
        'Weight loss',
        'converted',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'Standard membership',
        '2026-01-05',
        '2025-12-03 14:30:00'
    ),
    (
        'e0e11234-5678-9045-f901-bcdef0123456',
        'Manoj Gaikwad',
        'manoj.gaikwad@example.com',
        '+91-9876544011',
        'online',
        'Body transformation',
        'converted',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'Premium with PT',
        '2026-01-08',
        '2025-12-05 09:15:00'
    ),
    (
        'e0e12345-6789-0156-f012-cdef01234567',
        'Kavita More',
        'kavita.more@example.com',
        '+91-9876544012',
        'walk_in',
        'Yoga and wellness',
        'new',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'Pending',
        '2026-01-10',
        '2025-12-07 16:00:00'
    ),
    -- Kolhapur Location - Created by Anjali Kulkarni
    (
        'e0e13456-7890-1267-f123-def012345678',
        'Amit Chavan',
        'amit.chavan@example.com',
        '+91-9876544013',
        'referral',
        'Muscle building',
        'converted',
        'fd004567-8901-23de-f234-456789abcdef',
        'fd004567-8901-23de-f234-456789abcdef',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'Premium membership',
        '2026-01-12',
        '2025-12-09 10:30:00'
    ),
    (
        'e0e14567-8901-2378-f234-ef0123456789',
        'Neha Patil',
        'neha.patil@example.com',
        '+91-9876544014',
        'online',
        'Cardio fitness',
        'converted',
        'fd004567-8901-23de-f234-456789abcdef',
        'fd004567-8901-23de-f234-456789abcdef',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'Standard membership',
        '2026-01-15',
        '2025-12-11 13:45:00'
    )
ON CONFLICT (id) DO NOTHING;

-- Sample Members (Converted from Enquiries) - December 2025
INSERT INTO members (
    id, first_name, last_name, email, phone, date_of_birth, gender,
    address, emergency_contact, emergency_phone,
    membership_plan, membership_status, start_date, end_date,
    payment_plan, amount, last_payment_date, next_payment_date,
    location_id, created_by, enquiry_id, documents, tags, notes, status, created_at, updated_at
)
VALUES 
    -- Converted by frontdesk.sangli@thexlgym.com (Sangli)
    (
        'a0a01234-5678-90ab-cdef-123456789abc',
        'Arjun',
        'Singh',
        'arjun.singh@example.com',
        '+91-9876544001',
        '1992-08-15',
        'male',
        '123 Main Street, Sangli',
        'Emergency Contact',
        '+91-9876544001',
        'Premium 12 Month',
        'active',
        '2025-12-02',
        '2026-12-02',
        'one_time',
        30000.00,
        '2025-12-02',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'e0e01234-5678-90ab-cdef-123456789abc',
        '{"membership_id": "XL30001"}'::jsonb,
        ARRAY['premium', 'pt_member'],
        'Converted from enquiry',
        'active',
        '2025-12-02 11:00:00',
        '2025-12-02 11:00:00'
    ),
    (
        'a0a02345-6789-01bc-def2-23456789abcd',
        'Meera',
        'Joshi',
        'meera.joshi@example.com',
        '+91-9876544002',
        '1995-03-22',
        'female',
        '456 Park Avenue, Sangli',
        'Emergency Contact',
        '+91-9876544002',
        'Standard 6 Month',
        'active',
        '2025-12-03',
        '2026-06-03',
        'one_time',
        15000.00,
        '2025-12-03',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'e0e02345-6789-01bc-def2-23456789abcd',
        '{"membership_id": "XL30002"}'::jsonb,
        ARRAY['standard'],
        'Converted from enquiry',
        'active',
        '2025-12-03 15:00:00',
        '2025-12-03 15:00:00'
    ),
    (
        'a0a03456-7890-12cd-ef23-3456789abcde',
        'Karan',
        'Malhotra',
        'karan.malhotra@example.com',
        '+91-9876544003',
        '1989-11-10',
        'male',
        '789 Business District, Sangli',
        'Emergency Contact',
        '+91-9876544003',
        'Premium 12 Month',
        'active',
        '2025-12-04',
        '2026-12-04',
        'one_time',
        30000.00,
        '2025-12-04',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'e0e03456-7890-12cd-ef23-3456789abcde',
        '{"membership_id": "XL30003"}'::jsonb,
        ARRAY['premium'],
        'Converted from enquiry',
        'active',
        '2025-12-04 12:00:00',
        '2025-12-04 12:00:00'
    ),
    (
        'a0a05678-9012-34ef-f345-56789abcdef0',
        'Rohit',
        'Sharma',
        'rohit.sharma@example.com',
        '+91-9876544005',
        '1991-07-25',
        'male',
        '321 Fitness Road, Sangli',
        'Emergency Contact',
        '+91-9876544005',
        'Premium 12 Month',
        'active',
        '2025-12-08',
        '2026-12-08',
        'one_time',
        35000.00,
        '2025-12-08',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'e0e05678-9012-34ef-f345-56789abcdef0',
        '{"membership_id": "XL30005"}'::jsonb,
        ARRAY['premium', 'nutrition'],
        'Converted from enquiry',
        'active',
        '2025-12-08 17:00:00',
        '2025-12-08 17:00:00'
    ),
    -- Converted by frontdesk.sangli@thexlgym.com (Sangli)
    (
        'a0a06789-0123-45f0-f456-6789abcdef01',
        'Anita',
        'Deshmukh',
        'anita.deshmukh@example.com',
        '+91-9876544006',
        '1993-04-18',
        'female',
        '654 Wellness Street, Sangli',
        'Emergency Contact',
        '+91-9876544006',
        'Standard 6 Month',
        'active',
        '2025-12-09',
        '2026-06-09',
        'one_time',
        15000.00,
        '2025-12-09',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'e0e06789-0123-45f0-f456-6789abcdef01',
        '{"membership_id": "XL30006"}'::jsonb,
        ARRAY['standard'],
        'Converted from enquiry',
        'active',
        '2025-12-09 14:00:00',
        '2025-12-09 14:00:00'
    ),
    (
        'a0a07890-1234-5601-f567-789abcdef012',
        'Suresh',
        'Iyer',
        'suresh.iyer@example.com',
        '+91-9876544007',
        '1987-09-30',
        'male',
        '987 Health Avenue, Sangli',
        'Emergency Contact',
        '+91-9876544007',
        'Premium 12 Month',
        'active',
        '2025-12-11',
        '2026-12-11',
        'one_time',
        30000.00,
        '2025-12-11',
        NULL,
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'e0e07890-1234-5601-f567-789abcdef012',
        '{"membership_id": "XL30007"}'::jsonb,
        ARRAY['premium'],
        'Converted from enquiry',
        'active',
        '2025-12-11 11:00:00',
        '2025-12-11 11:00:00'
    ),
    -- Converted by Anjali Kulkarni (anjali - Kolhapur)
    (
        'a0a09012-3456-7823-f789-9abcdef01234',
        'Rajesh',
        'Pawar',
        'rajesh.pawar@example.com',
        '+91-9876544009',
        '1990-06-12',
        'male',
        '111 Strength Road, Kolhapur',
        'Emergency Contact',
        '+91-9876544009',
        'Premium 12 Month',
        'active',
        '2025-12-02',
        '2026-12-02',
        'one_time',
        30000.00,
        '2025-12-02',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'e0e09012-3456-7823-f789-9abcdef01234',
        '{"membership_id": "XL30009"}'::jsonb,
        ARRAY['premium'],
        'Converted from enquiry',
        'active',
        '2025-12-02 12:00:00',
        '2025-12-02 12:00:00'
    ),
    (
        'a0a10123-4567-8934-f890-abcdef012345',
        'Sunita',
        'Kulkarni',
        'sunita.kulkarni@example.com',
        '+91-9876544010',
        '1994-02-28',
        'female',
        '222 Fitness Lane, Kolhapur',
        'Emergency Contact',
        '+91-9876544010',
        'Standard 6 Month',
        'active',
        '2025-12-04',
        '2026-06-04',
        'one_time',
        15000.00,
        '2025-12-04',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'e0e10123-4567-8934-f890-abcdef012345',
        '{"membership_id": "XL30010"}'::jsonb,
        ARRAY['standard'],
        'Converted from enquiry',
        'active',
        '2025-12-04 15:00:00',
        '2025-12-04 15:00:00'
    ),
    (
        'a0a11234-5678-9045-f901-bcdef0123456',
        'Manoj',
        'Gaikwad',
        'manoj.gaikwad@example.com',
        '+91-9876544011',
        '1988-12-05',
        'male',
        '333 Power Street, Kolhapur',
        'Emergency Contact',
        '+91-9876544011',
        'Premium 12 Month',
        'active',
        '2025-12-06',
        '2026-12-06',
        'one_time',
        35000.00,
        '2025-12-06',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'e0e11234-5678-9045-f901-bcdef0123456',
        '{"membership_id": "XL30011"}'::jsonb,
        ARRAY['premium', 'pt_member'],
        'Converted from enquiry',
        'active',
        '2025-12-06 10:00:00',
        '2025-12-06 10:00:00'
    ),
    -- Converted by Anjali Kulkarni (Kolhapur)
    (
        'a0a13456-7890-1267-f123-def012345678',
        'Amit',
        'Chavan',
        'amit.chavan@example.com',
        '+91-9876544013',
        '1992-10-20',
        'male',
        '444 Muscle Avenue, Kolhapur',
        'Emergency Contact',
        '+91-9876544013',
        'Premium 12 Month',
        'active',
        '2025-12-10',
        '2026-12-10',
        'one_time',
        30000.00,
        '2025-12-10',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef',
        'e0e13456-7890-1267-f123-def012345678',
        '{"membership_id": "XL30013"}'::jsonb,
        ARRAY['premium'],
        'Converted from enquiry',
        'active',
        '2025-12-10 11:30:00',
        '2025-12-10 11:30:00'
    ),
    (
        'a0a14567-8901-2378-f234-ef0123456789',
        'Neha',
        'Patil',
        'neha.patil@example.com',
        '+91-9876544014',
        '1996-01-15',
        'female',
        '555 Cardio Road, Kolhapur',
        'Emergency Contact',
        '+91-9876544014',
        'Standard 6 Month',
        'active',
        '2025-12-12',
        '2026-06-12',
        'one_time',
        15000.00,
        '2025-12-12',
        NULL,
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef',
        'e0e14567-8901-2378-f234-ef0123456789',
        '{"membership_id": "XL30014"}'::jsonb,
        ARRAY['standard'],
        'Converted from enquiry',
        'active',
        '2025-12-12 14:30:00',
        '2025-12-12 14:30:00'
    )
ON CONFLICT (id) DO NOTHING;

-- Sample Payments for Converted Members (December 2025)
INSERT INTO payments (
    id, member_id, amount, payment_type, payment_method, payment_date,
    receipt_number, description, location_id, created_by, status
)
VALUES 
    (
        'b0b01234-5678-90ab-cdef-123456789abc',
        'a0a01234-5678-90ab-cdef-123456789abc',
        30000.00,
        'membership',
        'cash',
        '2025-12-02',
        'RCP-2025-12001',
        'Premium 12 Month Membership',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'completed'
    ),
    (
        'b0b02345-6789-01bc-def2-23456789abcd',
        'a0a02345-6789-01bc-def2-23456789abcd',
        15000.00,
        'membership',
        'card',
        '2025-12-03',
        'RCP-2025-12002',
        'Standard 6 Month Membership',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'completed'
    ),
    (
        'b0b03456-7890-12cd-ef23-3456789abcde',
        'a0a03456-7890-12cd-ef23-3456789abcde',
        30000.00,
        'membership',
        'upi',
        '2025-12-04',
        'RCP-2025-12003',
        'Premium 12 Month Membership',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'completed'
    ),
    (
        'b0b05678-9012-34ef-f345-56789abcdef0',
        'a0a05678-9012-34ef-f345-56789abcdef0',
        35000.00,
        'membership',
        'card',
        '2025-12-08',
        'RCP-2025-12005',
        'Premium 12 Month Membership with Nutrition',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Rahul Desai to frontdesk.sangli@thexlgym.com
        'completed'
    ),
    (
        'b0b06789-0123-45f0-f456-6789abcdef01',
        'a0a06789-0123-45f0-f456-6789abcdef01',
        15000.00,
        'membership',
        'cash',
        '2025-12-09',
        'RCP-2025-12006',
        'Standard 6 Month Membership',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'completed'
    ),
    (
        'b0b07890-1234-5601-f567-789abcdef012',
        'a0a07890-1234-5601-f567-789abcdef012',
        30000.00,
        'membership',
        'upi',
        '2025-12-11',
        'RCP-2025-12007',
        'Premium 12 Month Membership',
        'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
        'f7a8b9c0-d1e2-3456-fbcd-567890123456', -- Changed from Sneha Patil to frontdesk.sangli@thexlgym.com
        'completed'
    ),
    (
        'b0b09012-3456-7823-f789-9abcdef01234',
        'a0a09012-3456-7823-f789-9abcdef01234',
        30000.00,
        'membership',
        'card',
        '2025-12-02',
        'RCP-2025-12009',
        'Premium 12 Month Membership',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'completed'
    ),
    (
        'b0b10123-4567-8934-f890-abcdef012345',
        'a0a10123-4567-8934-f890-abcdef012345',
        15000.00,
        'membership',
        'cash',
        '2025-12-04',
        'RCP-2025-12010',
        'Standard 6 Month Membership',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'completed'
    ),
    (
        'b0b11234-5678-9045-f901-bcdef0123456',
        'a0a11234-5678-9045-f901-bcdef0123456',
        35000.00,
        'membership',
        'upi',
        '2025-12-06',
        'RCP-2025-12011',
        'Premium 12 Month Membership with PT',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef', -- Changed from Vikram Jadhav to Anjali Kulkarni
        'completed'
    ),
    (
        'b0b13456-7890-1267-f123-def012345678',
        'a0a13456-7890-1267-f123-def012345678',
        30000.00,
        'membership',
        'card',
        '2025-12-10',
        'RCP-2025-12013',
        'Premium 12 Month Membership',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef',
        'completed'
    ),
    (
        'b0b14567-8901-2378-f234-ef0123456789',
        'a0a14567-8901-2378-f234-ef0123456789',
        15000.00,
        'membership',
        'cash',
        '2025-12-12',
        'RCP-2025-12014',
        'Standard 6 Month Membership',
        'b2c3d4e5-f6a7-8901-bcde-f12345678901',
        'fd004567-8901-23de-f234-456789abcdef',
        'completed'
    )
ON CONFLICT (id) DO NOTHING;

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

-- Indexes for cafe_staff_attendance
CREATE INDEX IF NOT EXISTS idx_cafe_staff_attendance_staff ON cafe_staff_attendance(staff_id);
CREATE INDEX IF NOT EXISTS idx_cafe_staff_attendance_location ON cafe_staff_attendance(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_staff_attendance_date ON cafe_staff_attendance(date);
CREATE INDEX IF NOT EXISTS idx_cafe_staff_attendance_location_date ON cafe_staff_attendance(location_id, date);

-- Indexes for cafe_asset_checklist
CREATE INDEX IF NOT EXISTS idx_cafe_asset_checklist_location ON cafe_asset_checklist(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_asset_checklist_checked_by ON cafe_asset_checklist(checked_by);
CREATE INDEX IF NOT EXISTS idx_cafe_asset_checklist_created ON cafe_asset_checklist(created_at);

-- Indexes for cafe_monthly_audits
CREATE INDEX IF NOT EXISTS idx_cafe_monthly_audits_location ON cafe_monthly_audits(location_id);
CREATE INDEX IF NOT EXISTS idx_cafe_monthly_audits_month_year ON cafe_monthly_audits(month, year);
CREATE INDEX IF NOT EXISTS idx_cafe_monthly_audits_location_month_year ON cafe_monthly_audits(location_id, month, year);

-- =====================================================
-- END OF SCHEMA
-- =====================================================
