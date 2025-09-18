# Resume Cannon - Project Structure

## Directory Structure

```
resumecannon/
├── 📄 README.md                    # Project overview and setup instructions
├── 📄 IMPLEMENTATION_PLAN.md       # Complete implementation roadmap
├── 📄 ARCHITECTURE.md              # System architecture and API docs
├── 📄 PROJECT_STRUCTURE.md         # This file - project organization
├── 📄 CLAUDE.md                    # Claude Code assistant guidance
├── 📄 .gitignore                   # Git ignore patterns
├── 📄 netlify.toml                 # Netlify deployment configuration
├── 📄 package.json                 # Node.js dependencies (for development)
│
├── 🌐 resume-cannon.html           # Main application (single file for now)
│
├── 📁 supabase/                    # Supabase backend configuration
│   ├── 📄 config.toml              # Supabase project configuration
│   ├── 📁 functions/               # Edge Functions (Deno)
│   │   ├── 📁 create-payment-intent/
│   │   │   ├── 📄 index.ts         # Payment intent creation
│   │   │   └── 📄 deno.json        # Deno configuration
│   │   ├── 📁 stripe-webhook/
│   │   │   ├── 📄 index.ts         # Stripe webhook handler
│   │   │   └── 📄 deno.json        # Deno configuration
│   │   └── 📁 send-confirmation/
│   │       ├── 📄 index.ts         # Email confirmation service
│   │       └── 📄 deno.json        # Deno configuration
│   └── 📁 migrations/              # Database migrations
│       ├── 📄 20240101_initial_schema.sql
│       └── 📄 20240102_add_email_logs.sql
│
├── 📁 sql/                         # Database schemas and queries
│   ├── 📄 schema.sql               # Complete database schema
│   ├── 📄 policies.sql             # Row Level Security policies
│   ├── 📄 functions.sql            # Database functions
│   └── 📄 seed.sql                 # Test data for development
│
├── 📁 config/                      # Configuration files
│   ├── 📄 .env.example             # Environment variables template
│   ├── 📄 stripe-config.json       # Stripe configuration
│   └── 📄 email-templates.json     # Email template configurations
│
├── 📁 docs/                        # Additional documentation
│   ├── 📄 API.md                   # API documentation
│   ├── 📄 SECURITY.md              # Security guidelines
│   ├── 📄 DEPLOYMENT.md            # Deployment instructions
│   └── 📄 TESTING.md               # Testing procedures
│
├── 📁 examples/                    # Example files and demos
│   ├── 📄 base_example.html        # Original example file
│   └── 📄 test-data.json           # Sample order data for testing
│
└── 📁 assets/                      # Static assets (future)
    ├── 📁 images/                  # Images and logos
    ├── 📁 fonts/                   # Custom fonts
    └── 📁 icons/                   # Icons and favicons
```

## File Descriptions

### Root Level Files

#### Core Application
- **`resume-cannon.html`** - Main application file containing HTML, CSS, and JavaScript
- **`netlify.toml`** - Netlify deployment configuration with security headers
- **`package.json`** - Development dependencies for local testing

#### Documentation
- **`README.md`** - Project overview, setup instructions, and quick start guide
- **`IMPLEMENTATION_PLAN.md`** - Complete implementation roadmap with stages
- **`ARCHITECTURE.md`** - System architecture diagrams and API documentation
- **`PROJECT_STRUCTURE.md`** - This file explaining project organization
- **`CLAUDE.md`** - Guidance for Claude Code assistant

### Supabase Directory (`/supabase/`)

#### Configuration
- **`config.toml`** - Supabase project settings and environment configuration

#### Edge Functions (`/supabase/functions/`)
- **`create-payment-intent/index.ts`** - Creates Stripe payment intents and stores orders
- **`stripe-webhook/index.ts`** - Handles Stripe webhook events for payment processing
- **`send-confirmation/index.ts`** - Sends order confirmation emails via Resend

#### Database Migrations (`/supabase/migrations/`)
- **`20240101_initial_schema.sql`** - Initial database schema creation
- **`20240102_add_email_logs.sql`** - Email logging table addition

### SQL Directory (`/sql/`)

#### Database Scripts
- **`schema.sql`** - Complete database schema with all tables and relationships
- **`policies.sql`** - Row Level Security (RLS) policies for data protection
- **`functions.sql`** - Custom database functions and triggers
- **`seed.sql`** - Test data for development and testing

### Configuration Directory (`/config/`)

#### Environment and Settings
- **`.env.example`** - Template for environment variables (all platforms)
- **`stripe-config.json`** - Stripe-specific configuration and webhooks
- **`email-templates.json`** - Email template configurations for different scenarios

### Documentation Directory (`/docs/`)

#### Additional Documentation
- **`API.md`** - Detailed API endpoint documentation
- **`SECURITY.md`** - Security guidelines and best practices
- **`DEPLOYMENT.md`** - Step-by-step deployment instructions
- **`TESTING.md`** - Testing procedures and quality assurance

## Implementation Stages Structure

### Stage 1: Documentation & Setup ✅
**Files Created:**
- ✅ `IMPLEMENTATION_PLAN.md`
- ✅ `ARCHITECTURE.md`
- ✅ `PROJECT_STRUCTURE.md`
- ⏳ Project directory structure

### Stage 2: Supabase Backend (Next)
**Files to Create:**
- `supabase/config.toml`
- `sql/schema.sql`
- `sql/policies.sql`
- `config/.env.example`

### Stage 3: Edge Functions
**Files to Create:**
- `supabase/functions/create-payment-intent/index.ts`
- `supabase/functions/stripe-webhook/index.ts`
- `supabase/functions/send-confirmation/index.ts`
- Individual `deno.json` configurations

### Stage 4: Frontend Integration
**Files to Modify:**
- `resume-cannon.html` (update with Supabase/Stripe integration)
- Add environment variable handling

### Stage 5: Deployment Configuration
**Files to Create:**
- `netlify.toml` (production configuration)
- `docs/DEPLOYMENT.md`
- Production environment setup

### Stage 6: Testing & Documentation
**Files to Create:**
- `docs/API.md`
- `docs/TESTING.md`
- `sql/seed.sql`
- `examples/test-data.json`

## Development Workflow

### Local Development
1. **Frontend**: Serve `resume-cannon.html` with live reload
2. **Backend**: Use Supabase CLI for local development
3. **Database**: Local PostgreSQL with Supabase migrations
4. **Functions**: Local Deno runtime for Edge Functions

### Testing Workflow
1. **Unit Tests**: Test individual functions and components
2. **Integration Tests**: Test API endpoints and database operations
3. **E2E Tests**: Test complete user workflows
4. **Security Tests**: Vulnerability scanning and penetration testing

### Deployment Workflow
1. **Development**: Push to feature branches
2. **Staging**: Merge to staging branch, deploy to preview URL
3. **Production**: Merge to main branch, automatic deployment to production
4. **Monitoring**: Real-time monitoring and alerting

## Environment Management

### Environment Variables by Platform

#### Netlify (Frontend)
```
GATSBY_SUPABASE_URL=https://your-project.supabase.co
GATSBY_SUPABASE_ANON_KEY=your-anon-key
GATSBY_STRIPE_PUBLIC_KEY=pk_test_your-stripe-public-key
```

#### Supabase (Backend)
```
STRIPE_SECRET_KEY=sk_test_your-stripe-secret-key
STRIPE_WEBHOOK_SECRET=whsec_your-webhook-secret
RESEND_API_KEY=re_your-resend-api-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

#### Development (Local)
```
# All of the above plus:
SUPABASE_URL=http://localhost:54321
SUPABASE_ANON_KEY=local-anon-key
DATABASE_URL=postgresql://localhost:54322/postgres
```

## Security Considerations

### File Security
- **Environment Variables**: Never commit real secrets to Git
- **API Keys**: Use different keys for development/staging/production
- **Database**: Row Level Security policies for all tables
- **File Uploads**: Virus scanning and type validation

### Access Control
- **Frontend**: Only public keys and configuration
- **Backend**: Encrypted environment variables in Supabase
- **Database**: RLS policies restrict data access by user context
- **APIs**: Rate limiting and input validation

## Maintenance & Updates

### Regular Tasks
- **Security Updates**: Monthly dependency updates
- **Database Backups**: Automated daily backups via Supabase
- **Performance Monitoring**: Continuous monitoring and optimization
- **Documentation**: Keep docs updated with code changes

### Scaling Considerations
- **Database**: Monitor query performance and optimize as needed
- **Functions**: Monitor execution times and memory usage
- **Storage**: Monitor file storage usage and costs
- **CDN**: Monitor bandwidth usage and cache hit rates

---

*This project structure is designed for scalability, maintainability, and security while following industry best practices for modern web applications.*