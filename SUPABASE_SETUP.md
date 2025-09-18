# Supabase Setup Guide - Resume Cannon

## Step 1: Create Supabase Project

1. Go to [supabase.com](https://supabase.com) and create account
2. Create new project:
   - **Project Name**: Resume Cannon
   - **Database Password**: Generate secure password (save it!)
   - **Region**: Choose closest to your users
3. Wait for project initialization (~2 minutes)
4. Note your project details:
   - **Project URL**: `https://[project-id].supabase.co`
   - **Anon Key**: Found in Settings > API
   - **Service Role Key**: Found in Settings > API (keep secret!)

## Step 2: Database Schema Setup

### Option A: Using Supabase Dashboard (Recommended)
1. Go to **SQL Editor** in your Supabase dashboard
2. Copy contents of `sql/schema.sql`
3. Paste and run in SQL Editor
4. Verify tables created in **Table Editor**

### Option B: Using Supabase CLI (Advanced)
```bash
npx supabase login
npx supabase init
npx supabase link --project-ref [your-project-id]
npx supabase db push
```

## Step 3: Row Level Security Setup

1. In **SQL Editor**, copy contents of `sql/policies.sql`
2. Run the policies script
3. Verify RLS is enabled:
   - Go to **Authentication > Policies**
   - Should see policies for `orders`, `lob_tracking_events`, `email_logs`

## Step 4: Storage Configuration

1. Go to **Storage** in Supabase dashboard
2. Create new bucket:
   - **Name**: `resumes`
   - **Public**: `false`
   - **File size limit**: `10MB`
   - **Allowed MIME types**: 
     - `application/pdf`
     - `application/msword` 
     - `application/vnd.openxmlformats-officedocument.wordprocessingml.document`

## Step 5: Environment Variables

### Frontend (Netlify)
Add these to your Netlify environment variables:
```
GATSBY_SUPABASE_URL=https://[your-project-id].supabase.co
GATSBY_SUPABASE_ANON_KEY=[your-anon-key]
GATSBY_STRIPE_PUBLIC_KEY=pk_test_[your-stripe-public-key]
```

### Backend (Supabase)
Add these to Supabase **Settings > Environment Variables**:
```
STRIPE_SECRET_KEY=sk_test_[your-stripe-secret-key]
STRIPE_WEBHOOK_SECRET=whsec_[your-webhook-secret]
RESEND_API_KEY=re_[your-resend-api-key]
LOB_API_KEY=test_[your-lob-api-key]
SUPABASE_SERVICE_ROLE_KEY=[your-service-role-key]
SUPABASE_URL=https://[your-project-id].supabase.co
```

## Step 6: Test Database Connection

### Quick Test Query
Run this in SQL Editor to verify setup:
```sql
-- Test query to verify schema
SELECT table_name, column_name, data_type 
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name IN ('orders', 'lob_tracking_events', 'email_logs')
ORDER BY table_name, ordinal_position;
```

Expected result: Should return all columns from your tables.

## Step 7: Verify RLS Policies

Run this test to ensure RLS is working:
```sql
-- Test RLS (should return no rows when run as anon user)
SELECT COUNT(*) FROM orders;

-- Test as service role (should work)
SET role service_role;
SELECT COUNT(*) FROM orders;
RESET role;
```

## Step 8: Storage Bucket Test

1. Go to **Storage > resumes**
2. Try uploading a test PDF file
3. Verify it appears in bucket
4. Delete test file

## Verification Checklist

- [ ] Supabase project created and running
- [ ] Database schema deployed successfully
- [ ] All tables visible in Table Editor
- [ ] RLS policies applied and working
- [ ] Storage bucket `resumes` created with correct settings
- [ ] Environment variables documented
- [ ] Test queries run successfully

## Next Steps

After completing this setup:
1. **Stage 3**: Edge Functions Development
2. **Stage 4**: Frontend Integration  
3. **Stage 5**: Netlify Deployment

## Troubleshooting

### Common Issues:

**Schema deployment fails:**
- Check for syntax errors in SQL
- Ensure UUID extension is enabled
- Run `CREATE EXTENSION IF NOT EXISTS "uuid-ossp";` first

**RLS policies not working:**
- Verify RLS is enabled: `ALTER TABLE [table] ENABLE ROW LEVEL SECURITY;`
- Check policy syntax in **Authentication > Policies**

**Storage bucket issues:**
- Ensure bucket name is exactly `resumes`
- Verify MIME types are correct
- Check file size limits

**Connection issues:**
- Double-check project URL format
- Verify API keys are copied correctly
- Ensure no extra spaces in environment variables

---

*Complete this setup before proceeding to Edge Functions development.*