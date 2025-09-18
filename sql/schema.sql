-- Resume Cannon Database Schema
-- Updated with Lob API Integration
-- PostgreSQL with Supabase

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==========================================
-- ORDERS TABLE
-- ==========================================
-- Main table for storing all order information

CREATE TABLE orders (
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

-- Create indexes for performance
CREATE INDEX idx_orders_email ON orders(email);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_created_at ON orders(created_at);
CREATE INDEX idx_orders_stripe_payment_intent ON orders(stripe_payment_intent_id);
CREATE INDEX idx_orders_lob_letter_id ON orders(lob_letter_id);

-- ==========================================
-- LOB TRACKING EVENTS TABLE
-- ==========================================
-- Store tracking events from Lob webhooks

CREATE TABLE lob_tracking_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  lob_letter_id TEXT NOT NULL,
  event_type TEXT NOT NULL,
  event_description TEXT,
  event_date TIMESTAMP WITH TIME ZONE,
  location TEXT,
  received_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for tracking events
CREATE INDEX idx_lob_tracking_order_id ON lob_tracking_events(order_id);
CREATE INDEX idx_lob_tracking_letter_id ON lob_tracking_events(lob_letter_id);
CREATE INDEX idx_lob_tracking_event_type ON lob_tracking_events(event_type);
CREATE INDEX idx_lob_tracking_event_date ON lob_tracking_events(event_date);

-- ==========================================
-- EMAIL LOGS TABLE
-- ==========================================
-- Track all email communications

CREATE TABLE email_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  email_type TEXT NOT NULL,
  recipient TEXT NOT NULL,
  status TEXT NOT NULL,
  sent_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  provider_id TEXT,
  error_message TEXT
);

-- Create indexes for email logs
CREATE INDEX idx_email_logs_order_id ON email_logs(order_id);
CREATE INDEX idx_email_logs_email_type ON email_logs(email_type);
CREATE INDEX idx_email_logs_status ON email_logs(status);
CREATE INDEX idx_email_logs_sent_at ON email_logs(sent_at);

-- ==========================================
-- UPDATED_AT TRIGGER FUNCTION
-- ==========================================
-- Automatically update updated_at timestamp

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to orders table
CREATE TRIGGER update_orders_updated_at 
    BEFORE UPDATE ON orders 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- ==========================================
-- STORAGE BUCKET CREATION
-- ==========================================
-- Create storage bucket for resume files

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'resumes',
  'resumes',
  false,
  10485760, -- 10MB limit
  ARRAY['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document']
);

-- ==========================================
-- HELPFUL VIEWS
-- ==========================================

-- View for order summary with latest tracking
CREATE VIEW order_summary AS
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

-- View for order statistics
CREATE VIEW order_stats AS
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
-- SAMPLE DATA (Development/Testing)
-- ==========================================
-- Comment out for production

/*
-- Sample order for testing
INSERT INTO orders (
  first_name, last_name, email, phone,
  return_address, employer_address,
  company_name, job_title, department,
  service_type, service_price,
  status, payment_status
) VALUES (
  'John', 'Doe', 'john.doe@example.com', '(555) 123-4567',
  '{"line1": "123 Main St", "line2": "Apt 1", "city": "Anytown", "state": "CA", "zip": "12345"}',
  '{"line1": "456 Business Ave", "line2": "Suite 100", "city": "Business City", "state": "NY", "zip": "67890"}',
  'TechCorp Inc.', 'Software Engineer', 'Engineering',
  'simple', 6.00,
  'pending', 'pending'
);
*/

-- ==========================================
-- COMMENTS AND DOCUMENTATION
-- ==========================================

COMMENT ON TABLE orders IS 'Main table storing all resume mailing orders';
COMMENT ON COLUMN orders.return_address IS 'JSON object containing sender address details';
COMMENT ON COLUMN orders.employer_address IS 'JSON object containing recipient employer address';
COMMENT ON COLUMN orders.service_type IS 'Type of mailing service: simple or certified';
COMMENT ON COLUMN orders.lob_letter_id IS 'Lob API letter ID for tracking';
COMMENT ON COLUMN orders.tracking_events IS 'JSON array of tracking events from Lob';

COMMENT ON TABLE lob_tracking_events IS 'Tracking events received from Lob webhooks';
COMMENT ON COLUMN lob_tracking_events.event_type IS 'Type of tracking event (e.g., letter.in_transit)';

COMMENT ON TABLE email_logs IS 'Log of all email communications sent to customers';
COMMENT ON COLUMN email_logs.provider_id IS 'Email provider specific ID (e.g., Resend message ID)';

-- ==========================================
-- PERFORMANCE NOTES
-- ==========================================
/*
This schema is optimized for:
1. Fast order lookups by email, status, and payment intent
2. Efficient tracking event queries
3. Email log analysis and debugging
4. Reporting and analytics queries

Key indexes ensure:
- Order status filtering is fast
- Email lookups are efficient  
- Tracking events can be queried by order or letter ID
- Audit trails maintain good performance

JSONB fields (addresses, tracking_events) provide flexibility
while maintaining query performance with GIN indexes if needed.
*/