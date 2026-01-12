-- =====================================================
-- SEED ALL USER ROLES FOR DROPDOWN
-- =====================================================
-- This script creates a reference table for all available roles
-- and ensures they are properly configured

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
('cafe_staff', 'Cafe Staff', 'Cafe staff for nutrition cafe management', 7, true),
('floor_supervisor', 'Floor Supervisor', 'Floor supervisor for gym operations', 8, true),
('manager', 'Manager', 'Branch manager for overall branch management', 9, true),
('studio_manager', 'Studio Manager', 'Studio manager for class management', 10, true),

-- Admin Roles
('admin', 'Administrator', 'Location administrator with full access', 11, true),
('superadmin', 'Super Admin', 'Super administrator with system-wide access', 12, false),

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

-- Add comment
COMMENT ON TABLE user_roles IS 'Reference table for all available user roles in the system';

-- =====================================================
-- FUNCTION TO GET ACTIVE ROLES FOR DROPDOWN
-- =====================================================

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

-- =====================================================
-- VIEW FOR EASY ROLE ACCESS
-- =====================================================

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

-- =====================================================
-- GRANT PERMISSIONS
-- =====================================================

GRANT SELECT ON user_roles TO authenticated;
GRANT SELECT ON v_active_roles TO authenticated;
GRANT EXECUTE ON FUNCTION get_active_roles_for_dropdown() TO authenticated;
