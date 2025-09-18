# Resume Cannon - Netlify Deployment Guide

## Overview
This guide walks you through deploying Resume Cannon to Netlify, a powerful platform for hosting static sites with serverless functions and edge computing capabilities.

## Prerequisites

### Required Accounts
- ✅ **GitHub** - Repository hosting
- ✅ **Netlify** - Static site hosting and edge functions
- ✅ **Supabase** - Backend database and storage (completed in Stage 2)
- 🔄 **Stripe** - Payment processing (test account for development)
- 🔄 **Resend** - Email service (free tier available)
- 🔄 **Lob** - Printing and mailing service (test account)

### Required API Keys
- `GATSBY_SUPABASE_URL` - From Supabase project settings
- `GATSBY_SUPABASE_ANON_KEY` - From Supabase API settings  
- `GATSBY_STRIPE_PUBLIC_KEY` - From Stripe dashboard

## Step 1: Prepare Repository

### 1.1 Commit Current Changes
```bash
# Add all files to git
git add .

# Commit with descriptive message
git commit -m "feat: Add Netlify deployment configuration

- Add environment variable injection system
- Configure build script and package.json
- Set up Edge Functions directory structure
- Add comprehensive .gitignore
- Prepare for Stage 5 deployment

🤖 Generated with Claude Code

Co-Authored-By: Claude <noreply@anthropic.com>"

# Push to GitHub
git push origin main
```

### 1.2 Verify Repository Structure
Ensure your repository has:
```
resumecannon/
├── .gitignore                    # ✅ Prevents committing sensitive files
├── build.js                      # ✅ Environment variable injection script  
├── netlify.toml                  # ✅ Netlify configuration
├── package.json                  # ✅ Build dependencies and scripts
├── resume-cannon.html            # ✅ Main application file
├── netlify/functions/            # ✅ Edge Functions directory (Stage 3)
├── sql/                         # ✅ Database schema and policies
├── scripts/                     # ✅ Setup and deployment scripts
└── config/                      # ✅ Configuration templates
```

## Step 2: Netlify Site Setup

### 2.1 Create New Site
1. Go to [netlify.com](https://netlify.com) and log in
2. Click **"New site from Git"**
3. Choose **"GitHub"** as your Git provider
4. Select your **resumecannon** repository
5. Configure build settings:
   - **Build command**: `npm run build`
   - **Publish directory**: `dist`
   - **Node version**: `18` (in Environment variables)

### 2.2 Configure Build Settings
In **Site settings > Build & deploy > Build settings**:
- **Base directory**: _(leave empty)_
- **Build command**: `npm run build`
- **Publish directory**: `dist`
- **Functions directory**: `netlify/functions`

## Step 3: Environment Variables Setup

### 3.1 Required Frontend Variables
In **Site settings > Environment variables**, add:

```bash
# Supabase Configuration
GATSBY_SUPABASE_URL=https://your-project-id.supabase.co
GATSBY_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Stripe Configuration  
GATSBY_STRIPE_PUBLIC_KEY=pk_test_your_stripe_public_key_here

# Node.js Version
NODE_VERSION=18
```

### 3.2 Variable Configuration Steps
1. Navigate to **Site settings > Environment variables**
2. Click **"Add variable"**
3. For each variable:
   - **Key**: Variable name (e.g., `GATSBY_SUPABASE_URL`)
   - **Value**: Your actual value
   - **Scopes**: All scopes (Production, Deploy Previews, Branch deploys)
4. Click **"Create variable"**

### 3.3 Getting API Keys

#### Supabase Keys
1. Go to your Supabase project dashboard
2. Navigate to **Settings > API**
3. Copy **URL** for `GATSBY_SUPABASE_URL`
4. Copy **anon/public** key for `GATSBY_SUPABASE_ANON_KEY`

#### Stripe Keys
1. Go to [Stripe Dashboard](https://dashboard.stripe.com)
2. Navigate to **Developers > API keys**
3. Copy **Publishable key** for `GATSBY_STRIPE_PUBLIC_KEY`
4. Use **test keys** (starting with `pk_test_`) for development

## Step 4: Initial Deployment

### 4.1 Trigger First Build
1. In Netlify dashboard, go to **Deploys**
2. Click **"Trigger deploy"** > **"Deploy site"**
3. Monitor build logs for any errors
4. Build should complete successfully

### 4.2 Verify Deployment
Once deployed:
1. Click on the generated **site URL** (e.g., `https://amazing-site-123456.netlify.app`)
2. Verify the site loads correctly
3. Check browser console for any JavaScript errors
4. Test form functionality (should work up to payment step)

## Step 5: Custom Domain (Optional)

### 5.1 Add Custom Domain
1. Go to **Site settings > Domain management**
2. Click **"Add custom domain"**
3. Enter your domain (e.g., `resumecannon.com`)
4. Follow DNS configuration instructions

### 5.2 SSL Certificate
- Netlify automatically provisions SSL certificates
- Verify HTTPS is working after domain setup
- All traffic is automatically redirected to HTTPS

## Step 6: Testing & Validation

### 6.1 Frontend Testing
Test these core features:
- ✅ Site loads without errors
- ✅ Form validation works
- ✅ Service selection functions
- ✅ File upload interface works
- ⚠️  Payment processing (simulated until Stage 3)
- ⚠️  Database submission (requires Edge Functions)

### 6.2 Build Validation
```bash
# Test build locally
npm install
npm run build

# Verify dist directory is created
ls -la dist/

# Check environment variable injection
grep -r "GATSBY_" dist/index.html
```

### 6.3 Environment Variables Test
In browser console, verify variables are injected:
```javascript
// These should NOT show placeholders like {{GATSBY_SUPABASE_URL}}
console.log('Supabase URL configured:', CONFIG.SUPABASE_URL !== '{{GATSBY_SUPABASE_URL}}');
console.log('Stripe key configured:', CONFIG.STRIPE_PUBLIC_KEY !== '{{GATSBY_STRIPE_PUBLIC_KEY}}');
```

## Step 7: Deploy Previews & Branch Deploys

### 7.1 Configure Deploy Previews
Netlify automatically creates:
- **Deploy previews** for pull requests
- **Branch deploys** for different git branches
- **Production deploys** from main branch

### 7.2 Preview URLs
- Production: `https://your-site.netlify.app`
- Deploy preview: `https://deploy-preview-123--your-site.netlify.app`
- Branch deploy: `https://branch-name--your-site.netlify.app`

## Step 8: Monitoring & Analytics

### 8.1 Enable Netlify Analytics
1. Go to **Site overview > Analytics**
2. Enable **Netlify Analytics** (paid feature, optional)
3. Monitor traffic, performance, and errors

### 8.2 Build Notifications
1. Go to **Site settings > Build & deploy > Deploy notifications**
2. Add notifications for:
   - Deploy succeeded
   - Deploy failed
   - Deploy started

## Troubleshooting

### Common Issues

#### Build Fails with "Command not found: npm"
**Solution**: Add `NODE_VERSION=18` to environment variables

#### Environment Variables Not Injected
**Solution**: 
- Verify variables are set in Netlify dashboard
- Check they start with `GATSBY_` prefix
- Trigger a new deploy after adding variables

#### Site Loads but Functions Missing
**Solution**:
- Functions will be implemented in Stage 3
- Current deployment is frontend-only
- Database operations will fail until Edge Functions are deployed

#### "Access Denied" Supabase Errors
**Solution**:
- Verify RLS policies are correctly applied
- Check anon key permissions
- Test database connection in Supabase dashboard

### Debug Commands

```bash
# Check Netlify CLI status
npx netlify status

# Test local build
npx netlify dev

# Check environment variables
npx netlify env:list

# View deploy logs
npx netlify logs:deploy
```

## Next Steps

### Immediate (Current Deployment)
- ✅ Static site is live and functional
- ✅ Frontend form validation works
- ✅ Environment variables properly injected
- ⚠️  Payment and database operations are placeholders

### Stage 3: Edge Functions Development
Once Stage 3 is complete, redeploy to add:
- Real payment processing with Stripe
- Database operations with Supabase
- Email sending with Resend
- Letter creation with Lob API

### Production Readiness Checklist
- [ ] Switch to production API keys (Stripe live keys)
- [ ] Configure webhook endpoints for production domain
- [ ] Set up monitoring and error tracking
- [ ] Configure backup and recovery procedures
- [ ] Test complete end-to-end order flow

## Support & Resources

### Documentation
- [Netlify Documentation](https://docs.netlify.com)
- [Netlify Functions](https://docs.netlify.com/functions/overview/)
- [Environment Variables](https://docs.netlify.com/environment-variables/overview/)

### Resume Cannon Resources
- `SUPABASE_SETUP.md` - Database setup guide
- `ARCHITECTURE.md` - System architecture documentation
- `IMPLEMENTATION_PLAN.md` - Complete development roadmap

---

**Deployment Status**: ✅ Ready for Netlify deployment
**Next Stage**: Stage 3 - Edge Functions Development