-- Resume Cannon - Complete Database Deployment Script
-- Run this entire script in Supabase SQL Editor to set up the complete database

-- ==========================================
-- STEP 1: ENABLE EXTENSIONS
-- ==========================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==========================================
-- STEP 2: CREATE TABLES
-- ==========================================

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- User Information
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  
  -- Addresses (JSONB for flexibility)
  return_address JSONB NOT NULL,
  employer_address JSONB NOT NULL,
  
  -- Job Details
  company_name TEXT NOT NULL,
  job_title TEXT NOT NULL,
  department TEXT,
  additional_info TEXT,
  
  -- Service Configuration
  service_type TEXT NOT NULL CHECK (service_type IN ('simple', 'certified')),
  service_price DECIMAL(10,2) NOT NULL,
  
  -- Status Tracking
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'processing', 'printed', 'mailed', 'delivered', 'failed')),
  
  -- Payment Integration
  stripe_payment_intent_id TEXT UNIQUE,
  payment_status TEXT DEFAULT 'pending',
  
  -- File Management
  resume_file_path TEXT,
  resume_file_url TEXT,
  
  -- Lob API Integration
  lob_letter_id TEXT,
  tracking_number TEXT,
  estimated_delivery DATE,
  tracking_events JSONB DEFAULT '[]',
  
  -- Audit Trail
  ip_address INET,
  user_agent TEXT
);

-- Lob tracking events table
CREATE TABLE IF NOT EXISTS lob_tracking_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  lob_letter_id TEXT NOT NULL,
  event_type TEXT NOT NULL,
  event_description TEXT,
  event_date TIMESTAMP WITH TIME ZONE,
  location TEXT,
  received_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Email logs table
CREATE TABLE IF NOT EXISTS email_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  email_type TEXT NOT NULL,
  recipient TEXT NOT NULL,
  status TEXT NOT NULL,
  sent_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  provider_id TEXT,
  error_message TEXT
);

-- ==========================================
-- STEP 3: CREATE INDEXES
-- ==========================================

-- Orders indexes
CREATE INDEX IF NOT EXISTS idx_orders_email ON orders(email);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_stripe_payment_intent ON orders(stripe_payment_intent_id);
CREATE INDEX IF NOT EXISTS idx_orders_lob_letter_id ON orders(lob_letter_id);

-- Tracking events indexes
CREATE INDEX IF NOT EXISTS idx_lob_tracking_order_id ON lob_tracking_events(order_id);
CREATE INDEX IF NOT EXISTS idx_lob_tracking_letter_id ON lob_tracking_events(lob_letter_id);
CREATE INDEX IF NOT EXISTS idx_lob_tracking_event_type ON lob_tracking_events(event_type);
CREATE INDEX IF NOT EXISTS idx_lob_tracking_event_date ON lob_tracking_events(event_date);

-- Email logs indexes
CREATE INDEX IF NOT EXISTS idx_email_logs_order_id ON email_logs(order_id);
CREATE INDEX IF NOT EXISTS idx_email_logs_email_type ON email_logs(email_type);
CREATE INDEX IF NOT EXISTS idx_email_logs_status ON email_logs(status);
CREATE INDEX IF NOT EXISTS idx_email_logs_sent_at ON email_logs(sent_at);

-- ==========================================
-- STEP 4: CREATE TRIGGERS
-- ==========================================

-- Updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to orders table
DROP TRIGGER IF EXISTS update_orders_updated_at ON orders;
CREATE TRIGGER update_orders_updated_at 
    BEFORE UPDATE ON orders 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- ==========================================
-- STEP 5: CREATE STORAGE BUCKET
-- ==========================================

-- Create storage bucket for resume files
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'resumes',
  'resumes',
  false,
  10485760, -- 10MB limit
  ARRAY['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document']
) ON CONFLICT (id) DO NOTHING;

-- ==========================================
-- STEP 6: CREATE VIEWS
-- ==========================================

-- Order summary view
CREATE OR REPLACE VIEW order_summary AS
SELECT 
  o.id,
  o.created_at,
  o.first_name,
  o.last_name,
  o.email,
  o.company_name,
  o.job_title,
  o.service_type,
  o.service_price,
  o.status,
  o.payment_status,
  o.lob_letter_id,
  o.tracking_number,
  o.estimated_delivery,
  (
    SELECT event_type 
    FROM lob_tracking_events 
    WHERE order_id = o.id 
    ORDER BY event_date DESC 
    LIMIT 1
  ) AS latest_tracking_event,
  (
    SELECT COUNT(*) 
    FROM email_logs 
    WHERE order_id = o.id AND status = 'sent'
  ) AS emails_sent
FROM orders o;

-- Order statistics view
CREATE OR REPLACE VIEW order_stats AS
SELECT 
  COUNT(*) as total_orders,
  COUNT(*) FILTER (WHERE status = 'pending') as pending_orders,
  COUNT(*) FILTER (WHERE status = 'paid') as paid_orders,
  COUNT(*) FILTER (WHERE status = 'mailed') as mailed_orders,
  COUNT(*) FILTER (WHERE status = 'delivered') as delivered_orders,
  COUNT(*) FILTER (WHERE service_type = 'simple') as simple_orders,
  COUNT(*) FILTER (WHERE service_type = 'certified') as certified_orders,
  SUM(service_price) as total_revenue,
  AVG(service_price) as avg_order_value,
  DATE_TRUNC('day', created_at) as order_date
FROM orders
GROUP BY DATE_TRUNC('day', created_at)
ORDER BY order_date DESC;

-- ==========================================
-- VERIFICATION QUERIES
-- ==========================================

-- Verify tables created
SELECT 
  schemaname,
  tablename,
  tableowner
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('orders', 'lob_tracking_events', 'email_logs');

-- Verify indexes created  
SELECT 
  indexname,
  tablename
FROM pg_indexes 
WHERE schemaname = 'public' 
AND tablename IN ('orders', 'lob_tracking_events', 'email_logs');

-- Verify storage bucket created
SELECT * FROM storage.buckets WHERE id = 'resumes';

-- ==========================================
-- SUCCESS MESSAGE
-- ==========================================

DO $$
BEGIN
    RAISE NOTICE 'Resume Cannon database schema deployed successfully!';
    RAISE NOTICE 'Next step: Apply RLS policies from sql/policies.sql';
END $$;