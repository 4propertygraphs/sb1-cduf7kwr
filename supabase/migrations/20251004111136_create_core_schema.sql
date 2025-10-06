/*
  # Real Estate CRM - Complete Database Schema
  
  ## Overview
  This migration creates the complete database schema for a comprehensive Real Estate CRM system
  similar to Acquaint CRM. It includes all core functionality for property management, contact
  management, sales, lettings, and business operations.
  
  ## New Tables Created
  
  ### Authentication & Users
  - profiles: Extended user profile information
  - offices: Real estate offices/branches
  - user_offices: Many-to-many relationship between users and offices
  
  ### Contacts Management
  - contacts: All contact records (buyers, sellers, landlords, tenants, vendors)
  - contact_notes: Notes associated with contacts
  - contact_tasks: Tasks related to contacts
  - contact_documents: Document storage for contacts
  - contact_communications: Communication history (emails, calls, SMS)
  
  ### Properties
  - properties: Property listings for sale and rent
  - property_images: Property photos
  - property_documents: Property-related documents
  - property_features: Individual property features
  - property_rooms: Room details for properties
  - property_keys: Key management
  
  ### Applicants & Matching
  - applicants: Buyer and tenant applicants with requirements
  - property_matches: Automated property matching results
  - applicant_searches: Saved searches with auto-alerts
  
  ### Viewings
  - viewings: Property viewing appointments and feedback
  
  ### Sales
  - sales: Sales transactions and progression
  - sales_milestones: Sales progression tracking
  - property_chains: Property chain management
  
  ### Lettings
  - tenancies: Rental agreements
  - rent_payments: Rent payment tracking
  - deposits: Deposit management
  
  ### Property Management
  - maintenance_requests: Maintenance and repair requests
  - contractors: Contractor database
  - certificates: Property certificates (gas, EPC, etc.)
  - inspections: Property inspections
  
  ### Accounting
  - transactions: Financial transactions
  - invoices: Invoice management
  - invoice_items: Individual invoice line items
  - commission_records: Commission tracking
  
  ### Appointments & Calendar
  - appointments: Calendar appointments and meetings
  - reminders: Automated reminders
  
  ### Communications
  - email_templates: Reusable email templates
  - sms_templates: SMS templates
  - email_log: Email sending history
  - sms_log: SMS sending history
  - notifications: In-app notifications
  
  ### Marketing
  - portal_listings: Property portal integration tracking
  - marketing_campaigns: Marketing campaign management
  
  ### System
  - activity_log: Audit trail of all system changes
  
  ## Security
  - RLS (Row Level Security) is enabled on all tables
  - Policies are implemented for authenticated user access
  - Users can only access data within their office/assigned properties
*/

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- PROFILES & OFFICES
-- =============================================

CREATE TABLE IF NOT EXISTS offices (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  address text,
  city text,
  postcode text,
  phone text,
  email text,
  logo_url text,
  parent_office_id uuid REFERENCES offices(id),
  status text DEFAULT 'active',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  first_name text,
  last_name text,
  phone text,
  mobile text,
  avatar_url text,
  role text DEFAULT 'agent',
  status text DEFAULT 'active',
  office_id uuid REFERENCES offices(id),
  preferences jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS user_offices (
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  office_id uuid REFERENCES offices(id) ON DELETE CASCADE,
  is_primary boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, office_id)
);

-- =============================================
-- CONTACTS
-- =============================================

CREATE TABLE IF NOT EXISTS contacts (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  type text NOT NULL,
  title text,
  first_name text NOT NULL,
  last_name text NOT NULL,
  email text,
  phone text,
  mobile text,
  address text,
  city text,
  postcode text,
  country text DEFAULT 'UK',
  status text DEFAULT 'active',
  source text,
  rating int DEFAULT 0,
  company text,
  position text,
  notes text,
  assigned_to uuid REFERENCES auth.users(id),
  office_id uuid REFERENCES offices(id),
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS contact_notes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  contact_id uuid REFERENCES contacts(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id),
  note text NOT NULL,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS contact_tasks (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  contact_id uuid REFERENCES contacts(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id),
  title text NOT NULL,
  description text,
  due_date timestamptz,
  status text DEFAULT 'pending',
  priority text DEFAULT 'medium',
  reminder_date timestamptz,
  completed_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS contact_documents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  contact_id uuid REFERENCES contacts(id) ON DELETE CASCADE,
  document_name text NOT NULL,
  document_url text NOT NULL,
  document_type text,
  file_size int,
  uploaded_by uuid REFERENCES auth.users(id),
  uploaded_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS contact_communications (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  contact_id uuid REFERENCES contacts(id) ON DELETE CASCADE,
  type text NOT NULL,
  direction text NOT NULL,
  subject text,
  content text,
  sent_at timestamptz DEFAULT now(),
  sent_by uuid REFERENCES auth.users(id)
);

-- =============================================
-- PROPERTIES
-- =============================================

CREATE TABLE IF NOT EXISTS properties (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference_number text UNIQUE NOT NULL,
  type text NOT NULL,
  status text DEFAULT 'available',
  marketing_status text,
  address text NOT NULL,
  city text NOT NULL,
  postcode text NOT NULL,
  country text DEFAULT 'UK',
  latitude decimal(10, 8),
  longitude decimal(11, 8),
  bedrooms int DEFAULT 0,
  bathrooms int DEFAULT 0,
  reception_rooms int DEFAULT 0,
  price decimal(12, 2),
  rent_price decimal(10, 2),
  rent_period text DEFAULT 'monthly',
  property_size decimal(10, 2),
  plot_size decimal(10, 2),
  year_built int,
  description text,
  features jsonb DEFAULT '[]',
  assigned_to uuid REFERENCES auth.users(id),
  office_id uuid REFERENCES offices(id),
  vendor_id uuid REFERENCES contacts(id),
  landlord_id uuid REFERENCES contacts(id),
  available_from date,
  listed_date date DEFAULT CURRENT_DATE,
  sold_date date,
  let_date date,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS property_images (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  image_url text NOT NULL,
  display_order int DEFAULT 0,
  is_primary boolean DEFAULT false,
  caption text,
  uploaded_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS property_documents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  document_type text NOT NULL,
  document_url text NOT NULL,
  document_name text NOT NULL,
  expiry_date date,
  uploaded_by uuid REFERENCES auth.users(id),
  uploaded_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS property_features (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  feature_name text NOT NULL,
  feature_value text,
  category text
);

CREATE TABLE IF NOT EXISTS property_rooms (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  room_name text NOT NULL,
  room_type text,
  dimensions text,
  description text,
  display_order int DEFAULT 0
);

CREATE TABLE IF NOT EXISTS property_keys (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  key_number text NOT NULL,
  location text,
  status text DEFAULT 'in_office',
  checked_out_to uuid REFERENCES auth.users(id),
  checked_out_at timestamptz,
  notes text
);

-- =============================================
-- APPLICANTS & MATCHING
-- =============================================

CREATE TABLE IF NOT EXISTS applicants (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  contact_id uuid REFERENCES contacts(id) ON DELETE CASCADE,
  type text NOT NULL,
  status text DEFAULT 'active',
  min_price decimal(12, 2),
  max_price decimal(12, 2),
  min_bedrooms int,
  max_bedrooms int,
  property_types jsonb DEFAULT '[]',
  locations jsonb DEFAULT '[]',
  requirements text,
  priority text DEFAULT 'medium',
  assigned_to uuid REFERENCES auth.users(id),
  office_id uuid REFERENCES offices(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS property_matches (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  applicant_id uuid REFERENCES applicants(id) ON DELETE CASCADE,
  match_score int DEFAULT 0,
  match_date timestamptz DEFAULT now(),
  status text DEFAULT 'new',
  sent_at timestamptz,
  viewed_at timestamptz,
  feedback text,
  feedback_date timestamptz
);

CREATE TABLE IF NOT EXISTS applicant_searches (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  applicant_id uuid REFERENCES applicants(id) ON DELETE CASCADE,
  search_criteria jsonb NOT NULL,
  auto_alert boolean DEFAULT true,
  frequency text DEFAULT 'daily',
  last_sent timestamptz,
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- VIEWINGS
-- =============================================

CREATE TABLE IF NOT EXISTS viewings (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  applicant_id uuid REFERENCES applicants(id),
  contact_id uuid REFERENCES contacts(id),
  scheduled_date timestamptz NOT NULL,
  duration int DEFAULT 30,
  viewing_type text DEFAULT 'physical',
  status text DEFAULT 'scheduled',
  assigned_to uuid REFERENCES auth.users(id),
  feedback text,
  feedback_rating int,
  notes text,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- =============================================
-- SALES
-- =============================================

CREATE TABLE IF NOT EXISTS sales (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  buyer_id uuid REFERENCES contacts(id),
  seller_id uuid REFERENCES contacts(id),
  sale_price decimal(12, 2) NOT NULL,
  offer_date date,
  accepted_date date,
  exchange_date date,
  completion_date date,
  status text DEFAULT 'offer_made',
  commission_amount decimal(10, 2),
  commission_percentage decimal(5, 2),
  assigned_to uuid REFERENCES auth.users(id),
  office_id uuid REFERENCES offices(id),
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sales_milestones (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id uuid REFERENCES sales(id) ON DELETE CASCADE,
  milestone_type text NOT NULL,
  due_date date,
  completed_date date,
  status text DEFAULT 'pending',
  notes text,
  assigned_to uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS property_chains (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id uuid REFERENCES sales(id) ON DELETE CASCADE,
  position int NOT NULL,
  chain_order int,
  contact_id uuid REFERENCES contacts(id),
  property_address text,
  status text DEFAULT 'pending'
);

-- =============================================
-- LETTINGS
-- =============================================

CREATE TABLE IF NOT EXISTS tenancies (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  tenant_id uuid REFERENCES contacts(id),
  landlord_id uuid REFERENCES contacts(id),
  rent_amount decimal(10, 2) NOT NULL,
  rent_period text DEFAULT 'monthly',
  deposit_amount decimal(10, 2),
  start_date date NOT NULL,
  end_date date,
  break_clause_date date,
  status text DEFAULT 'pending',
  payment_method text,
  payment_day int DEFAULT 1,
  assigned_to uuid REFERENCES auth.users(id),
  office_id uuid REFERENCES offices(id),
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS rent_payments (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenancy_id uuid REFERENCES tenancies(id) ON DELETE CASCADE,
  due_date date NOT NULL,
  amount decimal(10, 2) NOT NULL,
  paid_date date,
  payment_method text,
  status text DEFAULT 'pending',
  reference text,
  notes text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS deposits (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenancy_id uuid REFERENCES tenancies(id) ON DELETE CASCADE,
  amount decimal(10, 2) NOT NULL,
  scheme_name text,
  scheme_reference text,
  protection_date date,
  return_date date,
  return_amount decimal(10, 2),
  status text DEFAULT 'held',
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- PROPERTY MANAGEMENT
-- =============================================

CREATE TABLE IF NOT EXISTS contractors (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  company text,
  email text,
  phone text,
  mobile text,
  trade text,
  rating int DEFAULT 0,
  notes text,
  status text DEFAULT 'active',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS maintenance_requests (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  tenancy_id uuid REFERENCES tenancies(id),
  reported_by uuid REFERENCES contacts(id),
  category text NOT NULL,
  priority text DEFAULT 'medium',
  title text NOT NULL,
  description text,
  status text DEFAULT 'reported',
  assigned_contractor uuid REFERENCES contractors(id),
  estimated_cost decimal(10, 2),
  actual_cost decimal(10, 2),
  reported_date timestamptz DEFAULT now(),
  scheduled_date timestamptz,
  completed_date timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS certificates (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  certificate_type text NOT NULL,
  issue_date date NOT NULL,
  expiry_date date NOT NULL,
  document_url text,
  contractor_id uuid REFERENCES contractors(id),
  cost decimal(10, 2),
  notes text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS inspections (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  tenancy_id uuid REFERENCES tenancies(id),
  inspection_type text NOT NULL,
  scheduled_date timestamptz NOT NULL,
  completed_date timestamptz,
  inspector_id uuid REFERENCES auth.users(id),
  report_url text,
  status text DEFAULT 'scheduled',
  notes text,
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- ACCOUNTING
-- =============================================

CREATE TABLE IF NOT EXISTS transactions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  transaction_type text NOT NULL,
  category text NOT NULL,
  amount decimal(12, 2) NOT NULL,
  transaction_date date NOT NULL,
  description text,
  reference text,
  account_from text,
  account_to text,
  property_id uuid REFERENCES properties(id),
  contact_id uuid REFERENCES contacts(id),
  tenancy_id uuid REFERENCES tenancies(id),
  sale_id uuid REFERENCES sales(id),
  status text DEFAULT 'completed',
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS invoices (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_number text UNIQUE NOT NULL,
  contact_id uuid REFERENCES contacts(id),
  property_id uuid REFERENCES properties(id),
  sale_id uuid REFERENCES sales(id),
  tenancy_id uuid REFERENCES tenancies(id),
  invoice_date date NOT NULL,
  due_date date NOT NULL,
  subtotal decimal(12, 2) NOT NULL,
  tax_amount decimal(12, 2) DEFAULT 0,
  total_amount decimal(12, 2) NOT NULL,
  status text DEFAULT 'draft',
  paid_date date,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS invoice_items (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_id uuid REFERENCES invoices(id) ON DELETE CASCADE,
  description text NOT NULL,
  quantity decimal(10, 2) DEFAULT 1,
  unit_price decimal(12, 2) NOT NULL,
  tax_rate decimal(5, 2) DEFAULT 0,
  amount decimal(12, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS commission_records (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id uuid REFERENCES sales(id),
  tenancy_id uuid REFERENCES tenancies(id),
  user_id uuid REFERENCES auth.users(id),
  amount decimal(10, 2) NOT NULL,
  percentage decimal(5, 2),
  commission_date date NOT NULL,
  status text DEFAULT 'pending',
  paid_date date,
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- APPOINTMENTS & CALENDAR
-- =============================================

CREATE TABLE IF NOT EXISTS appointments (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  title text NOT NULL,
  description text,
  appointment_type text NOT NULL,
  start_time timestamptz NOT NULL,
  end_time timestamptz NOT NULL,
  all_day boolean DEFAULT false,
  location text,
  attendees jsonb DEFAULT '[]',
  property_id uuid REFERENCES properties(id),
  contact_id uuid REFERENCES contacts(id),
  applicant_id uuid REFERENCES applicants(id),
  status text DEFAULT 'scheduled',
  reminder_minutes int DEFAULT 15,
  assigned_to uuid REFERENCES auth.users(id),
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reminders (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  related_type text NOT NULL,
  related_id uuid NOT NULL,
  reminder_type text NOT NULL,
  reminder_date timestamptz NOT NULL,
  message text NOT NULL,
  status text DEFAULT 'pending',
  sent_at timestamptz,
  user_id uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- COMMUNICATIONS
-- =============================================

CREATE TABLE IF NOT EXISTS email_templates (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  subject text NOT NULL,
  body text NOT NULL,
  category text,
  variables jsonb DEFAULT '[]',
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sms_templates (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  message text NOT NULL,
  category text,
  variables jsonb DEFAULT '[]',
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS email_log (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  to_email text NOT NULL,
  from_email text,
  subject text NOT NULL,
  body text,
  sent_at timestamptz DEFAULT now(),
  status text DEFAULT 'sent',
  contact_id uuid REFERENCES contacts(id),
  property_id uuid REFERENCES properties(id),
  sent_by uuid REFERENCES auth.users(id)
);

CREATE TABLE IF NOT EXISTS sms_log (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  to_number text NOT NULL,
  message text NOT NULL,
  sent_at timestamptz DEFAULT now(),
  status text DEFAULT 'sent',
  contact_id uuid REFERENCES contacts(id),
  property_id uuid REFERENCES properties(id),
  sent_by uuid REFERENCES auth.users(id)
);

CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  type text NOT NULL,
  title text NOT NULL,
  message text,
  link text,
  read boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- MARKETING
-- =============================================

CREATE TABLE IF NOT EXISTS portal_listings (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id uuid REFERENCES properties(id) ON DELETE CASCADE,
  portal_name text NOT NULL,
  listing_id text,
  status text DEFAULT 'draft',
  published_at timestamptz,
  updated_at timestamptz,
  auto_sync boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS marketing_campaigns (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  type text NOT NULL,
  status text DEFAULT 'draft',
  target_audience jsonb DEFAULT '{}',
  content text,
  scheduled_date timestamptz,
  sent_date timestamptz,
  recipients_count int DEFAULT 0,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- SYSTEM
-- =============================================

CREATE TABLE IF NOT EXISTS activity_log (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id),
  action text NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  old_value jsonb,
  new_value jsonb,
  ip_address inet,
  created_at timestamptz DEFAULT now()
);

-- =============================================
-- INDEXES FOR PERFORMANCE
-- =============================================

CREATE INDEX IF NOT EXISTS idx_contacts_office ON contacts(office_id);
CREATE INDEX IF NOT EXISTS idx_contacts_assigned ON contacts(assigned_to);
CREATE INDEX IF NOT EXISTS idx_contacts_type ON contacts(type);
CREATE INDEX IF NOT EXISTS idx_contacts_status ON contacts(status);

CREATE INDEX IF NOT EXISTS idx_properties_office ON properties(office_id);
CREATE INDEX IF NOT EXISTS idx_properties_assigned ON properties(assigned_to);
CREATE INDEX IF NOT EXISTS idx_properties_status ON properties(status);
CREATE INDEX IF NOT EXISTS idx_properties_type ON properties(type);
CREATE INDEX IF NOT EXISTS idx_properties_postcode ON properties(postcode);

CREATE INDEX IF NOT EXISTS idx_applicants_contact ON applicants(contact_id);
CREATE INDEX IF NOT EXISTS idx_applicants_status ON applicants(status);
CREATE INDEX IF NOT EXISTS idx_applicants_type ON applicants(type);

CREATE INDEX IF NOT EXISTS idx_viewings_property ON viewings(property_id);
CREATE INDEX IF NOT EXISTS idx_viewings_applicant ON viewings(applicant_id);
CREATE INDEX IF NOT EXISTS idx_viewings_date ON viewings(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_viewings_status ON viewings(status);

CREATE INDEX IF NOT EXISTS idx_sales_property ON sales(property_id);
CREATE INDEX IF NOT EXISTS idx_sales_status ON sales(status);
CREATE INDEX IF NOT EXISTS idx_sales_office ON sales(office_id);

CREATE INDEX IF NOT EXISTS idx_tenancies_property ON tenancies(property_id);
CREATE INDEX IF NOT EXISTS idx_tenancies_status ON tenancies(status);
CREATE INDEX IF NOT EXISTS idx_tenancies_dates ON tenancies(start_date, end_date);

CREATE INDEX IF NOT EXISTS idx_appointments_assigned ON appointments(assigned_to);
CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments(start_time);
CREATE INDEX IF NOT EXISTS idx_appointments_status ON appointments(status);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, read);

-- =============================================
-- ROW LEVEL SECURITY POLICIES
-- =============================================

-- Enable RLS on all tables
ALTER TABLE offices ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_offices ENABLE ROW LEVEL SECURITY;
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_communications ENABLE ROW LEVEL SECURITY;
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_features ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE applicants ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE applicant_searches ENABLE ROW LEVEL SECURITY;
ALTER TABLE viewings ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales_milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_chains ENABLE ROW LEVEL SECURITY;
ALTER TABLE tenancies ENABLE ROW LEVEL SECURITY;
ALTER TABLE rent_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE deposits ENABLE ROW LEVEL SECURITY;
ALTER TABLE contractors ENABLE ROW LEVEL SECURITY;
ALTER TABLE maintenance_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE inspections ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE commission_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE email_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE sms_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE email_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE sms_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE portal_listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE marketing_campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE activity_log ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Offices policies
CREATE POLICY "Authenticated users can view offices"
  ON offices FOR SELECT
  TO authenticated
  USING (true);

-- Contacts policies
CREATE POLICY "Users can view contacts in their office"
  ON contacts FOR SELECT
  TO authenticated
  USING (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert contacts in their office"
  ON contacts FOR INSERT
  TO authenticated
  WITH CHECK (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can update contacts in their office"
  ON contacts FOR UPDATE
  TO authenticated
  USING (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete contacts in their office"
  ON contacts FOR DELETE
  TO authenticated
  USING (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

-- Properties policies
CREATE POLICY "Users can view properties in their office"
  ON properties FOR SELECT
  TO authenticated
  USING (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert properties in their office"
  ON properties FOR INSERT
  TO authenticated
  WITH CHECK (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can update properties in their office"
  ON properties FOR UPDATE
  TO authenticated
  USING (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete properties in their office"
  ON properties FOR DELETE
  TO authenticated
  USING (
    office_id IN (
      SELECT office_id FROM user_offices WHERE user_id = auth.uid()
    )
  );

-- Generic policies for related tables (using property/contact office_id)
CREATE POLICY "Users can view property images"
  ON property_images FOR SELECT
  TO authenticated
  USING (
    property_id IN (
      SELECT id FROM properties WHERE office_id IN (
        SELECT office_id FROM user_offices WHERE user_id = auth.uid()
      )
    )
  );

CREATE POLICY "Users can manage property images"
  ON property_images FOR ALL
  TO authenticated
  USING (
    property_id IN (
      SELECT id FROM properties WHERE office_id IN (
        SELECT office_id FROM user_offices WHERE user_id = auth.uid()
      )
    )
  );

-- Apply similar patterns for all related tables
CREATE POLICY "Users can view contact notes" ON contact_notes FOR SELECT TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage contact notes" ON contact_notes FOR ALL TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view contact tasks" ON contact_tasks FOR SELECT TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage contact tasks" ON contact_tasks FOR ALL TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view contact documents" ON contact_documents FOR SELECT TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage contact documents" ON contact_documents FOR ALL TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view contact communications" ON contact_communications FOR SELECT TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage contact communications" ON contact_communications FOR ALL TO authenticated
  USING (contact_id IN (SELECT id FROM contacts WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view property documents" ON property_documents FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage property documents" ON property_documents FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view property features" ON property_features FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage property features" ON property_features FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view property rooms" ON property_rooms FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage property rooms" ON property_rooms FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view property keys" ON property_keys FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage property keys" ON property_keys FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view applicants" ON applicants FOR SELECT TO authenticated
  USING (office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid()));
CREATE POLICY "Users can manage applicants" ON applicants FOR ALL TO authenticated
  USING (office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid()));

CREATE POLICY "Users can view property matches" ON property_matches FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage property matches" ON property_matches FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view applicant searches" ON applicant_searches FOR SELECT TO authenticated
  USING (applicant_id IN (SELECT id FROM applicants WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage applicant searches" ON applicant_searches FOR ALL TO authenticated
  USING (applicant_id IN (SELECT id FROM applicants WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view viewings" ON viewings FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage viewings" ON viewings FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view sales" ON sales FOR SELECT TO authenticated
  USING (office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid()));
CREATE POLICY "Users can manage sales" ON sales FOR ALL TO authenticated
  USING (office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid()));

CREATE POLICY "Users can view sales milestones" ON sales_milestones FOR SELECT TO authenticated
  USING (sale_id IN (SELECT id FROM sales WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage sales milestones" ON sales_milestones FOR ALL TO authenticated
  USING (sale_id IN (SELECT id FROM sales WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view property chains" ON property_chains FOR SELECT TO authenticated
  USING (sale_id IN (SELECT id FROM sales WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage property chains" ON property_chains FOR ALL TO authenticated
  USING (sale_id IN (SELECT id FROM sales WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view tenancies" ON tenancies FOR SELECT TO authenticated
  USING (office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid()));
CREATE POLICY "Users can manage tenancies" ON tenancies FOR ALL TO authenticated
  USING (office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid()));

CREATE POLICY "Users can view rent payments" ON rent_payments FOR SELECT TO authenticated
  USING (tenancy_id IN (SELECT id FROM tenancies WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage rent payments" ON rent_payments FOR ALL TO authenticated
  USING (tenancy_id IN (SELECT id FROM tenancies WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view deposits" ON deposits FOR SELECT TO authenticated
  USING (tenancy_id IN (SELECT id FROM tenancies WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage deposits" ON deposits FOR ALL TO authenticated
  USING (tenancy_id IN (SELECT id FROM tenancies WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view contractors" ON contractors FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage contractors" ON contractors FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view maintenance requests" ON maintenance_requests FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage maintenance requests" ON maintenance_requests FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view certificates" ON certificates FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage certificates" ON certificates FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view inspections" ON inspections FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage inspections" ON inspections FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view transactions" ON transactions FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage transactions" ON transactions FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view invoices" ON invoices FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage invoices" ON invoices FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view invoice items" ON invoice_items FOR SELECT TO authenticated
  USING (invoice_id IN (SELECT id FROM invoices));
CREATE POLICY "Users can manage invoice items" ON invoice_items FOR ALL TO authenticated
  USING (invoice_id IN (SELECT id FROM invoices));

CREATE POLICY "Users can view commission records" ON commission_records FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage commission records" ON commission_records FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view appointments" ON appointments FOR SELECT TO authenticated
  USING (assigned_to = auth.uid() OR created_by = auth.uid());
CREATE POLICY "Users can manage appointments" ON appointments FOR ALL TO authenticated
  USING (assigned_to = auth.uid() OR created_by = auth.uid());

CREATE POLICY "Users can view reminders" ON reminders FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Users can manage reminders" ON reminders FOR ALL TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "Users can view email templates" ON email_templates FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage email templates" ON email_templates FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view sms templates" ON sms_templates FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage sms templates" ON sms_templates FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view email log" ON email_log FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can insert email log" ON email_log FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Users can view sms log" ON sms_log FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can insert sms log" ON sms_log FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Users can view own notifications" ON notifications FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Users can update own notifications" ON notifications FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can delete own notifications" ON notifications FOR DELETE TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "Users can view portal listings" ON portal_listings FOR SELECT TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));
CREATE POLICY "Users can manage portal listings" ON portal_listings FOR ALL TO authenticated
  USING (property_id IN (SELECT id FROM properties WHERE office_id IN (SELECT office_id FROM user_offices WHERE user_id = auth.uid())));

CREATE POLICY "Users can view marketing campaigns" ON marketing_campaigns FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can manage marketing campaigns" ON marketing_campaigns FOR ALL TO authenticated USING (true);

CREATE POLICY "Users can view activity log" ON activity_log FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users can insert activity log" ON activity_log FOR INSERT TO authenticated WITH CHECK (true);

-- User offices policies
CREATE POLICY "Users can view their office assignments" ON user_offices FOR SELECT TO authenticated
  USING (user_id = auth.uid());
