# Environment Variables Setup Guide

## Overview
Resume Cannon requires different environment variables for frontend (Netlify) and backend (Supabase). This guide provides step-by-step setup for all required variables.

## Frontend Environment Variables (Netlify)

### Public Variables (Safe for Frontend)
These variables are prefixed with `GATSBY_` and are safe to expose to the frontend:

```bash
# Supabase Configuration
GATSBY_SUPABASE_URL=https://your-project-id.supabase.co
GATSBY_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Stripe Configuration
GATSBY_STRIPE_PUBLIC_KEY=pk_test_your_stripe_public_key_here
```

### Setting Up in Netlify Dashboard
1. Go to your site in Netlify dashboard
2. Navigate to **Site settings > Environment variables**
3. Click **Add variable** for each:
   - **Key**: `GATSBY_SUPABASE_URL`
   - **Value**: Your Supabase project URL
   - **Scopes**: All scopes (builds, deploy previews, branch deploys)
4. Repeat for `GATSBY_SUPABASE_ANON_KEY` and `GATSBY_STRIPE_PUBLIC_KEY`

### Local Development (.env.local)
Create `.env.local` in your project root:

```bash
# Frontend Environment Variables (Local Development)
GATSBY_SUPABASE_URL=https://your-project-id.supabase.co
GATSBY_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
GATSBY_STRIPE_PUBLIC_KEY=pk_test_your_development_stripe_key
```

## Backend Environment Variables (Supabase)

### Secret Variables (Server-Side Only)
These variables are kept secret and only accessible to Edge Functions:

```bash
# Payment Processing
STRIPE_SECRET_KEY=sk_test_your_stripe_secret_key_here
STRIPE_WEBHOOK_SECRET=whsec_your_stripe_webhook_secret_here

# Email Service
RESEND_API_KEY=re_your_resend_api_key_here

# Printing & Mailing Service
LOB_API_KEY=test_your_lob_api_key_here

# Supabase Service Role
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
SUPABASE_URL=https://your-project-id.supabase.co
```

### Setting Up in Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to **Settings > Environment Variables**
3. Add each variable:
   - **Name**: Variable name (e.g., `STRIPE_SECRET_KEY`)
   - **Value**: The actual secret value
   - **Environment**: All environments
4. Click **Add variable**

### Getting API Keys

#### Supabase Keys
1. Go to **Settings > API** in Supabase dashboard
2. Copy **URL** and **anon/public key** for frontend
3. Copy **service_role key** for backend (keep secret!)

#### Stripe Keys
1. Go to [Stripe Dashboard](https://dashboard.stripe.com)
2. Navigate to **Developers > API keys**
3. Copy **Publishable key** for frontend
4. Copy **Secret key** for backend
5. For webhook secret:
   - Go to **Developers > Webhooks**
   - Create webhook endpoint
   - Copy **Signing secret**

#### Resend API Key
1. Go to [Resend Dashboard](https://resend.com/dashboard)
2. Navigate to **API Keys**
3. Create new API key
4. Copy the generated key

#### Lob API Key
1. Go to [Lob Dashboard](https://dashboard.lob.com)
2. Navigate to **Settings > API Keys**
3. Copy **Test key** for development
4. Copy **Live key** for production (when ready)

## Environment Variable Validation

### Frontend Validation Script
Create `scripts/validate-frontend-env.js`:

```javascript
// Validate frontend environment variables
const requiredVars = [
  'GATSBY_SUPABASE_URL',
  'GATSBY_SUPABASE_ANON_KEY',
  'GATSBY_STRIPE_PUBLIC_KEY'
];

const missing = requiredVars.filter(varName => !process.env[varName]);

if (missing.length > 0) {
  console.error('❌ Missing frontend environment variables:');
  missing.forEach(varName => console.error(`  - ${varName}`));
  process.exit(1);
} else {
  console.log('✅ All frontend environment variables are set');
}
```

### Backend Validation (Edge Function)
```typescript
// In Edge Functions, validate backend environment variables
const requiredEnvVars = [
  'STRIPE_SECRET_KEY',
  'STRIPE_WEBHOOK_SECRET', 
  'RESEND_API_KEY',
  'LOB_API_KEY',
  'SUPABASE_SERVICE_ROLE_KEY',
  'SUPABASE_URL'
];

function validateEnvironment() {
  const missing = requiredEnvVars.filter(varName => !Deno.env.get(varName));
  
  if (missing.length > 0) {
    throw new Error(`Missing environment variables: ${missing.join(', ')}`);
  }
}
```

## Security Best Practices

### DO ✅
- Use different keys for development, staging, and production
- Rotate keys regularly (every 90 days)
- Use Stripe test keys until ready for production
- Keep service role keys absolutely secret
- Use environment-specific webhook endpoints

### DON'T ❌
- Commit actual keys to Git (use .env.example instead)
- Share service role keys in chat/email
- Use production keys in development
- Hardcode keys in source code
- Mix up public and secret keys

## Environment-Specific Configuration

### Development Environment
```bash
# Use test/development keys only
GATSBY_STRIPE_PUBLIC_KEY=pk_test_...
STRIPE_SECRET_KEY=sk_test_...
LOB_API_KEY=test_...  # Lob test key
```

### Production Environment
```bash
# Use live keys for production
GATSBY_STRIPE_PUBLIC_KEY=pk_live_...
STRIPE_SECRET_KEY=sk_live_...
LOB_API_KEY=live_...  # Lob live key
```

## Webhook Endpoint Configuration

### Development Webhooks
```bash
# Netlify Deploy Preview
https://deploy-preview-123--your-site.netlify.app/.netlify/functions/stripe-webhook

# Branch Deploy
https://branch-name--your-site.netlify.app/.netlify/functions/stripe-webhook
```

### Production Webhooks
```bash
# Production Domain
https://resumecannon.com/.netlify/functions/stripe-webhook
```

### Webhook Events to Enable
In Stripe Dashboard > Webhooks, enable these events:
- `payment_intent.succeeded`
- `payment_intent.payment_failed`
- `payment_intent.requires_action`

## Testing Environment Setup

### Test with Real Services
Create `scripts/test-env.js`:

```javascript
const { createClient } = require('@supabase/supabase-js');
const Stripe = require('stripe');

// Test Supabase connection
async function testSupabase() {
  const supabase = createClient(
    process.env.GATSBY_SUPABASE_URL,
    process.env.GATSBY_SUPABASE_ANON_KEY
  );
  
  const { data, error } = await supabase.from('orders').select('count');
  return !error;
}

// Test Stripe connection
async function testStripe() {
  const stripe = new Stripe(process.env.STRIPE_SECRET_KEY);
  
  try {
    await stripe.paymentIntents.list({ limit: 1 });
    return true;
  } catch (error) {
    return false;
  }
}

// Run tests
Promise.all([testSupabase(), testStripe()])
  .then(results => {
    console.log('Supabase:', results[0] ? '✅' : '❌');
    console.log('Stripe:', results[1] ? '✅' : '❌');
  });
```

## Troubleshooting

### Common Issues

**Supabase connection fails:**
- Verify URL format: `https://[project-id].supabase.co`
- Check anon key is correct (starts with `eyJ`)
- Ensure RLS policies allow anonymous access where needed

**Stripe errors:**
- Verify test vs live key environments match
- Check webhook secret is from correct webhook endpoint
- Ensure webhook endpoint URL is accessible

**Resend email fails:**
- Verify API key format (starts with `re_`)
- Check domain is verified in Resend dashboard
- Ensure from address matches verified domain

**Lob API errors:**
- Verify using correct test vs live API key
- Check API key format (test keys start with `test_`)
- Ensure account has sufficient balance

### Debug Commands

```bash
# Check if environment variables are loaded
node -e "console.log(Object.keys(process.env).filter(k => k.includes('GATSBY')))"

# Test Netlify environment
netlify dev --debug

# Test Supabase Edge Functions locally
supabase functions serve --env-file .env.local
```

## Deployment Checklist

### Before Going Live
- [ ] All development environment variables working
- [ ] All production keys obtained and tested
- [ ] Webhook endpoints configured for production domain
- [ ] Stripe account activated for live payments
- [ ] Resend domain verified
- [ ] Lob account activated with live keys
- [ ] Environment variables set in production (Netlify + Supabase)
- [ ] Test complete payment flow in production

---

*Complete this setup before deploying to production.*