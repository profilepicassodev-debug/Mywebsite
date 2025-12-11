-- Update all user passwords to the correct hash for "TheXL@Gym2024!Secure"
-- Run this in Supabase SQL Editor to fix existing users
-- This updates ALL users to use the correct password hash

UPDATE users 
SET 
    password = '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu',
    password_hash = '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu'
WHERE 
    -- Update users with old hash
    password_hash = '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.SbRKzKg7jQQbAS'
    OR password = '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.SbRKzKg7jQQbAS'
    -- Also update users with no password or different hash (for seeded users)
    OR password IS NULL
    OR password_hash IS NULL
    OR (password IS NOT NULL AND password != '$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu');

