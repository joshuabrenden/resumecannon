# Storage Bucket Configuration Guide

## Overview
Resume Cannon uses Supabase Storage to securely handle resume file uploads. This guide covers the complete setup of the `resumes` storage bucket with proper security policies.

## Step 1: Create Storage Bucket

### Via Supabase Dashboard (Recommended)
1. Go to **Storage** in your Supabase dashboard
2. Click **New bucket**
3. Configure bucket settings:
   - **Name**: `resumes`
   - **Public**: `false` (Private bucket for security)
   - **File size limit**: `10 MB` (10485760 bytes)
   - **Allowed MIME types**:
     - `application/pdf`
     - `application/msword`
     - `application/vnd.openxmlformats-officedocument.wordprocessingml.document`

### Via SQL (Alternative)
The bucket is automatically created when running `deploy-schema.sql`, but you can also create it manually:

```sql
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'resumes',
  'resumes',
  false,
  10485760, -- 10MB limit
  ARRAY[
    'application/pdf', 
    'application/msword', 
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
  ]
) ON CONFLICT (id) DO NOTHING;
```

## Step 2: Storage Security Policies

The storage policies are automatically applied when running `deploy-policies.sql`. These policies ensure:

### Policy 1: Authenticated Upload
- **Who**: Authenticated users (via Supabase Auth)
- **Action**: Can upload files to `resumes` bucket
- **Purpose**: Allow frontend to upload resume files

### Policy 2: Service Role Access
- **Who**: Service role (backend functions)
- **Action**: Full access to all files in `resumes` bucket
- **Purpose**: Allow Edge Functions to process files

### Policy 3: User File Access
- **Who**: Authenticated users
- **Action**: Can read files from `resumes` bucket
- **Purpose**: Allow users to download their own files

## Step 3: File Upload Integration

### Frontend JavaScript (Supabase Client)
```javascript
// Upload resume file
async function uploadResume(file, orderId) {
  const fileName = `${orderId}/${file.name}`;
  
  const { data, error } = await supabase.storage
    .from('resumes')
    .upload(fileName, file, {
      cacheControl: '3600',
      upsert: false
    });
    
  if (error) {
    console.error('Upload error:', error);
    return null;
  }
  
  return data;
}
```

### Get File URL (Signed URL for Security)
```javascript
// Get temporary download URL
async function getResumeUrl(filePath) {
  const { data, error } = await supabase.storage
    .from('resumes')
    .createSignedUrl(filePath, 3600); // 1 hour expiry
    
  if (error) {
    console.error('URL generation error:', error);
    return null;
  }
  
  return data.signedUrl;
}
```

## Step 4: Edge Function File Access

### Download File in Edge Function
```typescript
// In Supabase Edge Function
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const supabaseAdmin = createClient(
  Deno.env.get('SUPABASE_URL'),
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
);

// Download resume file
async function downloadResume(filePath: string) {
  const { data, error } = await supabaseAdmin.storage
    .from('resumes')
    .download(filePath);
    
  if (error) {
    throw new Error(`File download failed: ${error.message}`);
  }
  
  return data; // Returns Blob
}
```

## Step 5: File Management Best Practices

### File Naming Convention
```
{orderId}/{originalFileName}
```
Example: `550e8400-e29b-41d4-a716-446655440000/john-doe-resume.pdf`

### File Size Limits
- **Maximum**: 10MB per file
- **Minimum**: No minimum enforced
- **Recommended**: 2MB or less for optimal performance

### Supported File Types
1. **PDF** (Preferred): `application/pdf`
2. **Word 2007+**: `application/vnd.openxmlformats-officedocument.wordprocessingml.document`
3. **Word Legacy**: `application/msword`

### File Security
- All files are private by default
- Access requires authentication
- Temporary URLs expire after 1 hour
- Service role can access all files for processing

## Step 6: Testing Storage Setup

### Test 1: Bucket Exists
```sql
SELECT * FROM storage.buckets WHERE id = 'resumes';
```
Expected: Returns one row with bucket configuration.

### Test 2: Upload Policy Works
Try uploading a file via the frontend. Should succeed for authenticated users.

### Test 3: Download Policy Works
Try accessing a file URL. Should work with signed URLs.

### Test 4: File Size Limit
Try uploading a file larger than 10MB. Should be rejected.

### Test 5: MIME Type Restriction
Try uploading a .txt file. Should be rejected.

## Step 7: Storage Monitoring

### View Bucket Statistics
```sql
SELECT 
  bucket_id,
  COUNT(*) as file_count,
  SUM(size) as total_size_bytes,
  AVG(size) as avg_file_size
FROM storage.objects 
WHERE bucket_id = 'resumes'
GROUP BY bucket_id;
```

### View Recent Uploads
```sql
SELECT 
  name,
  size,
  created_at,
  last_accessed_at
FROM storage.objects 
WHERE bucket_id = 'resumes'
ORDER BY created_at DESC
LIMIT 10;
```

## Step 8: Cleanup and Maintenance

### Delete Old Files (Manual)
```sql
-- Delete files older than 30 days for completed orders
DELETE FROM storage.objects 
WHERE bucket_id = 'resumes' 
AND created_at < NOW() - INTERVAL '30 days'
AND name LIKE '%/%' 
AND EXISTS (
  SELECT 1 FROM orders 
  WHERE id::text = SPLIT_PART(storage.objects.name, '/', 1)
  AND status IN ('delivered', 'failed')
);
```

### Monitor Storage Usage
- Check Supabase dashboard for storage metrics
- Set up alerts for approaching storage limits
- Regularly clean up files for completed orders

## Troubleshooting

### Common Issues

**Upload fails with "not authorized":**
- Check that user is authenticated
- Verify RLS policies are applied correctly
- Ensure bucket exists and is named exactly `resumes`

**File download fails:**
- Check that signed URL hasn't expired
- Verify file exists at specified path
- Ensure service role key is correct

**MIME type rejected:**
- Verify file is PDF, DOC, or DOCX format
- Check that file extension matches content type
- Browser may send incorrect MIME type for some files

**File size exceeded:**
- Check file is under 10MB limit
- Consider compressing large PDF files
- Provide clear error message to user

### Debug Queries

```sql
-- Check storage policies
SELECT * FROM pg_policies WHERE tablename = 'objects';

-- View bucket configuration
SELECT * FROM storage.buckets;

-- List recent storage operations
SELECT * FROM storage.objects ORDER BY created_at DESC LIMIT 5;
```

---

*Complete this configuration before proceeding to Edge Functions development.*