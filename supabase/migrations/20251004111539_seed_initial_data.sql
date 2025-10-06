/*
  # Seed Initial Data
  
  ## Overview
  This migration seeds the database with initial data for testing and demonstration purposes.
  
  ## Changes
  1. Creates a default office
  2. Adds sample property types and statuses for reference
  
  ## Notes
  - This is sample data for development/testing
  - In production, you would remove or modify this migration
*/

-- Insert default office
INSERT INTO offices (id, name, address, city, postcode, phone, email, status)
VALUES (
  '00000000-0000-0000-0000-000000000001',
  'Main Office',
  '123 High Street',
  'London',
  'SW1A 1AA',
  '+44 20 7123 4567',
  'info@estatecrm.com',
  'active'
) ON CONFLICT (id) DO NOTHING;

-- Function to automatically assign new users to the default office
CREATE OR REPLACE FUNCTION assign_user_to_default_office()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO user_offices (user_id, office_id, is_primary)
  VALUES (NEW.id, '00000000-0000-0000-0000-000000000001', true)
  ON CONFLICT (user_id, office_id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to automatically assign users to default office on profile creation
DROP TRIGGER IF EXISTS on_profile_created ON profiles;
CREATE TRIGGER on_profile_created
  AFTER INSERT ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION assign_user_to_default_office();

-- Function to create profile on user signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, role, status, office_id)
  VALUES (
    NEW.id,
    'agent',
    'active',
    '00000000-0000-0000-0000-000000000001'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to automatically create profile on user signup
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_new_user();
