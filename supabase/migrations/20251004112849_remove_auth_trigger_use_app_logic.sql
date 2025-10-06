/*
  # Remove Auth Trigger - Use Application Logic
  
  ## Overview
  This migration removes the automatic trigger on auth.users to prevent 500 errors
  during signup. Profile creation will be handled by application logic instead.
  
  ## Changes
  1. Removes the trigger on auth.users
  2. Keeps the function for potential manual use
  3. Application will handle profile creation with proper error handling
*/

-- Drop the trigger (keep function for potential use)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Update profiles policies to allow inserts during signup
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);
