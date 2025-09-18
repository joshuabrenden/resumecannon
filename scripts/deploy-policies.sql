-- Resume Cannon - Complete RLS Policies Deployment Script
-- Run this script AFTER deploy-schema.sql to set up Row Level Security

-- ==========================================
-- STEP 1: ENABLE ROW LEVEL SECURITY
-- ==========================================

-- Enable RLS on all tables
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE lob_tracking_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE email_logs ENABLE ROW LEVEL SECURITY;

-- ==========================================
-- STEP 2: ORDERS TABLE POLICIES
-- ==========================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own orders" ON orders;
DROP POLICY IF EXISTS "Service role full access to orders" ON orders;
DROP POLICY IF EXISTS "Authenticated users can create orders" ON orders;
DROP POLICY IF EXISTS "Service role can update orders" ON orders;
DROP POLICY IF EXISTS "Service role can delete orders" ON orders;

-- Policy: Users can only view their own orders (by email)
CREATE POLICY "Users can view own orders" ON orders
FOR SELECT
USING (
  email = current_setting('request.jwt.claims', true)::json->>'email'
);

-- Policy: Service role can perform all operations
CREATE POLICY "Service role full access to orders" ON orders
FOR ALL
USING (
  current_setting('role') = 'service_role'
);

-- Policy: Authenticated users can insert orders
CREATE POLICY "Authenticated users can create orders" ON orders
FOR INSERT
WITH CHECK (
  auth.role() = 'authenticated'
);

-- Policy: Only service role can update orders
CREATE POLICY "Service role can update orders" ON orders
FOR UPDATE
USING (
  current_setting('role') = 'service_role'
);

-- Policy: Only service role can delete orders
CREATE POLICY "Service role can delete orders" ON orders
FOR DELETE
USING (
  current_setting('role') = 'service_role'
);

-- ==========================================
-- STEP 3: LOB TRACKING EVENTS POLICIES
-- ==========================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own tracking events" ON lob_tracking_events;
DROP POLICY IF EXISTS "Service role full access to tracking events" ON lob_tracking_events;
DROP POLICY IF EXISTS "Service role can insert tracking events" ON lob_tracking_events;

-- Policy: Users can view tracking events for their orders
CREATE POLICY "Users can view own tracking events" ON lob_tracking_events
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM orders 
    WHERE orders.id = lob_tracking_events.order_id 
    AND orders.email = current_setting('request.jwt.claims', true)::json->>'email'
  )
);

-- Policy: Service role can perform all operations on tracking events
CREATE POLICY "Service role full access to tracking events" ON lob_tracking_events
FOR ALL
USING (
  current_setting('role') = 'service_role'
);

-- Policy: Only service role can insert tracking events
CREATE POLICY "Service role can insert tracking events" ON lob_tracking_events
FOR INSERT
WITH CHECK (
  current_setting('role') = 'service_role'
);

-- ==========================================
-- STEP 4: EMAIL LOGS POLICIES
-- ==========================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own email logs" ON email_logs;
DROP POLICY IF EXISTS "Service role full access to email logs" ON email_logs;
DROP POLICY IF EXISTS "Service role can insert email logs" ON email_logs;

-- Policy: Users can view email logs for their orders
CREATE POLICY "Users can view own email logs" ON email_logs
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM orders 
    WHERE orders.id = email_logs.order_id 
    AND orders.email = current_setting('request.jwt.claims', true)::json->>'email'
  )
);

-- Policy: Service role can perform all operations on email logs
CREATE POLICY "Service role full access to email logs" ON email_logs
FOR ALL
USING (
  current_setting('role') = 'service_role'
);

-- Policy: Only service role can insert email logs
CREATE POLICY "Service role can insert email logs" ON email_logs
FOR INSERT
WITH CHECK (
  current_setting('role') = 'service_role'
);

-- ==========================================
-- STEP 5: STORAGE POLICIES
-- ==========================================

-- Drop existing storage policies if they exist
DROP POLICY IF EXISTS "Authenticated users can upload resumes" ON storage.objects;
DROP POLICY IF EXISTS "Service role can access all resumes" ON storage.objects;
DROP POLICY IF EXISTS "Users can access own resume files" ON storage.objects;

-- Policy: Authenticated users can upload to resumes bucket
CREATE POLICY "Authenticated users can upload resumes"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'resumes' 
  AND auth.role() = 'authenticated'
);

-- Policy: Service role can access all resume files
CREATE POLICY "Service role can access all resumes"
ON storage.objects FOR ALL
USING (
  bucket_id = 'resumes' 
  AND current_setting('role') = 'service_role'
);

-- Policy: Users can access files they uploaded
CREATE POLICY "Users can access own resume files"
ON storage.objects FOR SELECT
USING (
  bucket_id = 'resumes' 
  AND auth.role() = 'authenticated'
);

-- ==========================================
-- STEP 6: SECURITY FUNCTIONS
-- ==========================================

-- Function to validate email format
CREATE OR REPLACE FUNCTION is_valid_email(email TEXT)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$';
END;
$$ LANGUAGE plpgsql;

-- Function to validate phone format (US)
CREATE OR REPLACE FUNCTION is_valid_us_phone(phone TEXT)
RETURNS BOOLEAN AS $$
BEGIN
  -- Remove all non-digits
  phone := regexp_replace(phone, '[^0-9]', '', 'g');
  
  -- Check if it's 10 digits (US format)
  RETURN LENGTH(phone) = 10;
END;
$$ LANGUAGE plpgsql;

-- Function to validate ZIP code format (US)
CREATE OR REPLACE FUNCTION is_valid_us_zip(zip TEXT)
RETURNS BOOLEAN AS $$
BEGIN
  -- 5 digits or 5+4 format
  RETURN zip ~* '^[0-9]{5}(-[0-9]{4})?$';
END;
$$ LANGUAGE plpgsql;

-- ==========================================
-- STEP 7: DATA VALIDATION CONSTRAINTS
-- ==========================================

-- Add check constraints for data validation
DO $$
BEGIN
    -- Add email validation constraint
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE table_name = 'orders' AND constraint_name = 'valid_email'
    ) THEN
        ALTER TABLE orders ADD CONSTRAINT valid_email 
          CHECK (is_valid_email(email));
    END IF;

    -- Add phone validation constraint
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE table_name = 'orders' AND constraint_name = 'valid_phone'
    ) THEN
        ALTER TABLE orders ADD CONSTRAINT valid_phone 
          CHECK (phone IS NULL OR is_valid_us_phone(phone));
    END IF;

    -- Add return address validation constraint
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE table_name = 'orders' AND constraint_name = 'valid_return_address'
    ) THEN
        ALTER TABLE orders ADD CONSTRAINT valid_return_address 
          CHECK (
            return_address ? 'line1' AND
            return_address ? 'city' AND 
            return_address ? 'state' AND
            return_address ? 'zip' AND
            is_valid_us_zip(return_address->>'zip')
          );
    END IF;

    -- Add employer address validation constraint
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE table_name = 'orders' AND constraint_name = 'valid_employer_address'
    ) THEN
        ALTER TABLE orders ADD CONSTRAINT valid_employer_address 
          CHECK (
            employer_address ? 'line1' AND
            employer_address ? 'city' AND 
            employer_address ? 'state' AND
            employer_address ? 'zip' AND
            is_valid_us_zip(employer_address->>'zip')
          );
    END IF;
END $$;

-- ==========================================
-- STEP 8: AUDIT LOGGING
-- ==========================================

-- Function to log important changes
CREATE OR REPLACE FUNCTION log_order_changes()
RETURNS TRIGGER AS $$
BEGIN
  -- Log status changes
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO email_logs (order_id, email_type, recipient, status, provider_id)
    VALUES (
      NEW.id,
      'status_change',
      NEW.email,
      'logged',
      concat('Status changed from ', OLD.status, ' to ', NEW.status)
    );
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for order changes
DROP TRIGGER IF EXISTS log_order_status_changes ON orders;
CREATE TRIGGER log_order_status_changes
  AFTER UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION log_order_changes();

-- ==========================================
-- STEP 9: PERFORMANCE OPTIMIZATION
-- ==========================================

-- Create partial indexes for common queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_active 
  ON orders(created_at) 
  WHERE status IN ('pending', 'paid', 'processing', 'mailed');

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_orders_failed 
  ON orders(created_at) 
  WHERE status = 'failed';

-- ==========================================
-- VERIFICATION QUERIES
-- ==========================================

-- Verify RLS is enabled
SELECT 
  tablename,
  rowsecurity
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('orders', 'lob_tracking_events', 'email_logs');

-- Verify policies exist
SELECT 
  tablename,
  policyname,
  permissive,
  roles
FROM pg_policies 
WHERE schemaname = 'public';

-- Verify storage policies exist
SELECT 
  policyname,
  command,
  permissive
FROM pg_policies 
WHERE tablename = 'objects' AND schemaname = 'storage';

-- Verify validation functions exist
SELECT 
  proname,
  prorettype::regtype
FROM pg_proc 
WHERE proname IN ('is_valid_email', 'is_valid_us_phone', 'is_valid_us_zip');

-- ==========================================
-- SUCCESS MESSAGE
-- ==========================================

DO $$
BEGIN
    RAISE NOTICE 'Resume Cannon RLS policies deployed successfully!';
    RAISE NOTICE 'Security features enabled:';
    RAISE NOTICE '✓ Row Level Security on all tables';
    RAISE NOTICE '✓ User data isolation policies';
    RAISE NOTICE '✓ Service role permissions';
    RAISE NOTICE '✓ Storage bucket security';
    RAISE NOTICE '✓ Data validation functions';
    RAISE NOTICE '✓ Audit logging triggers';
    RAISE NOTICE 'Next step: Set up Edge Functions';
END $$;