/*
  # Simplify User Creation Trigger
  
  ## Overview
  This migration simplifies the user creation process by combining everything
  into a single trigger function to prevent conflicts and errors.
  
  ## Changes
  1. Drops all existing triggers and functions
  2. Creates a single, simplified trigger that creates both profile and office assignment
  3. Uses proper error handling and conflict resolution
*/

-- Drop all existing triggers
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP TRIGGER IF EXISTS on_profile_created ON profiles;

-- Drop all existing functions
DROP FUNCTION IF EXISTS handle_new_user() CASCADE;
DROP FUNCTION IF EXISTS assign_user_to_default_office() CASCADE;

-- Create simplified user creation function
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  -- Create profile
  INSERT INTO public.profiles (
    id,
    first_name,
    last_name,
    role,
    status,
    office_id
  )
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'first_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'last_name', ''),
    'agent',
    'active',
    '00000000-0000-0000-0000-000000000001'
  )
  ON CONFLICT (id) DO NOTHING;

  -- Assign to default office
  INSERT INTO public.user_offices (user_id, office_id, is_primary)
  VALUES (NEW.id, '00000000-0000-0000-0000-000000000001', true)
  ON CONFLICT (user_id, office_id) DO NOTHING;

  RETURN NEW;
EXCEPTION
  WHEN others THEN
    -- Log error but don't fail user creation
    RAISE WARNING 'Error in handle_new_user: %', SQLERRM;
    RETURN NEW;
END;
$$;

-- Create trigger
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_new_user();
