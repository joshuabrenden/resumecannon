# Resume Cannon - System Architecture & API Documentation

## System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                           USER JOURNEY                              │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────┐    HTTPS    ┌──────────────────┐    CDN    ┌─────────────────┐
│   User Browser  │ ────────── ►│   Netlify CDN    │ ────────► │  Static Assets  │
│                 │             │                  │           │                 │
│ • HTML Form     │             │ • Global CDN     │           │ • CSS Files     │
│ • Stripe Elem.  │             │ • HTTPS/SSL      │           │ • JS Files      │
│ • File Upload   │             │ • Security Hdrs  │           │ • Images        │
│ • Validation    │             │ • Caching        │           │ • Fonts         │
└─────────────────┘             └──────────────────┘           └─────────────────┘
         │                                                              │
         │ API Calls                                                    │
         ▼                                                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        SUPABASE PLATFORM                            │
├─────────────────┬─────────────────┬─────────────────┬───────────────┤
│  Edge Functions │    Database     │     Storage     │   Real-time   │
│                 │                 │                 │               │
│ • Payment Intnt │ • PostgreSQL    │ • File Upload   │ • WebSockets  │
│ • Webhooks      │ • RLS Policies  │ • Virus Scan    │ • Live Status │
│ • Email Send    │ • Encryption    │ • Signed URLs   │ • Updates     │
│ • Validation    │ • Backups       │ • CDN Delivery  │ • Notifications│
└─────────────────┴─────────────────┴─────────────────┴───────────────┘
         │                    │                    │
         ▼                    ▼                    ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Stripe API    │    │   Resend API    │    │     Lob API     │
│                 │    │                 │    │                 │
│ • Payment Proc. │    │ • Email Service │    │ • Letter Print  │
│ • 3D Secure     │    │ • Templates     │    │ • Address Valid │
│ • Webhooks      │    │ • Delivery      │    │ • USPS Mailing  │
│ • Fraud Detect  │    │ • Analytics     │    │ • Tracking      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Detailed Component Architecture

### Frontend Layer (Netlify)
```
┌─────────────────────────────────────────────────────────────────────┐
│                           FRONTEND LAYER                            │
├─────────────────┬─────────────────┬─────────────────┬───────────────┤
│   Static HTML   │      CSS        │   JavaScript    │   External    │
│                 │                 │                 │   Libraries   │
│ • Form Struct.  │ • Responsive    │ • Validation    │ • Stripe.js   │
│ • Semantic HTML │ • Professional  │ • File Upload   │ • Supabase.js │
│ • Accessibility │ • Animations    │ • Payment Flow  │ • Font Awesom │
│ • SEO Meta      │ • Mobile First  │ • Error Handle  │               │
└─────────────────┴─────────────────┴─────────────────┴───────────────┘
```

### Backend Layer (Supabase)
```
┌─────────────────────────────────────────────────────────────────────┐
│                          BACKEND LAYER                              │
├─────────────────┬─────────────────┬─────────────────┬───────────────┤
│ Edge Functions  │    Database     │     Storage     │   Security    │
│   (Deno Runtime)│   (PostgreSQL)  │  (S3 Compatible)│               │
│                 │                 │                 │               │
│ create-payment- │ orders          │ resumes/        │ • RLS Policies│
│ intent          │ email_logs      │ {timestamp}_    │ • JWT Auth    │
│                 │ future: users   │ {filename}      │ • Rate Limit  │
│ stripe-webhook  │ future: admin   │                 │ • Encryption  │
│                 │                 │ • Virus Scan    │ • Audit Logs  │
│ send-confirm    │ • JSONB Fields  │ • Size Limits   │ • Backup Auto │
│ create-lob-     │ • Constraints   │ • Type Valid    │               │
│ letter          │                 │                 │               │
└─────────────────┴─────────────────┴─────────────────┴───────────────┘
```

## API Flow Documentation

### 1. Complete Order Submission Flow (Updated with Lob Integration)

```
USER BROWSER    NETLIFY     SUPABASE     STRIPE      LOB API     RESEND
     │              │           │          │           │           │
     │ 1. Fill Form │           │          │           │           │
     │ ───────────► │           │          │           │           │
     │              │           │          │           │           │
     │ 2. Upload    │           │          │           │           │
     │   File       │           │          │           │           │
     │ ─────────────────────► │          │           │           │
     │              │ 3. Store │          │           │           │
     │              │   File   │          │           │           │
     │              │ 4. File  │          │           │           │
     │              │   Path   │          │           │           │
     │ ◄─────────── │           │          │           │           │
     │              │           │          │           │           │
     │ 5. Submit    │           │          │           │           │
     │   Order      │           │          │           │           │
     │ ─────────────────────► │          │           │           │
     │              │ 6. Create │          │           │           │
     │              │   Payment │          │           │           │
     │              │   Intent  │ ───────► │           │           │
     │              │           │ 7. Pay   │           │           │
     │              │           │   Intent │           │           │
     │              │           │ ◄─────── │           │           │
     │              │ 8. Client │          │           │           │
     │              │   Secret  │          │           │           │
     │ ◄─────────── │           │          │           │           │
     │              │           │          │           │           │
     │ 9. Confirm Payment       │          │           │           │
     │ ─────────────────────────────────► │           │           │
     │              │           │ 10. Pay  │           │           │
     │              │           │  Success │           │           │
     │ ◄─────────────────────────────────  │           │           │
     │              │           │          │           │           │
     │              │           │ 11. Webhook Event   │           │
     │              │           │ ◄─────── │           │           │
     │              │           │ 12. Get Resume File │           │
     │              │           │          │           │           │
     │              │           │ 13. Create Letter   │           │
     │              │           │ ─────────────────► │           │
     │              │           │ 14. Letter Created │           │
     │              │           │    + Tracking      │           │
     │              │           │ ◄───────────────── │           │
     │              │           │ 15. Update Order   │           │
     │              │           │     Status         │           │
     │              │           │ 16. Send Email     │           │
     │              │           │     (with tracking)│           │
     │              │           │ ─────────────────────────────► │
     │              │           │ 17. Email Sent     │           │
     │              │           │ ◄───────────────────────────── │
     │ 18. Success with         │          │           │           │
     │     tracking info        │          │           │           │
     │ ◄─────────── │           │          │           │           │
```

### 2. File Upload Process

```
Frontend                    Supabase Storage            Database
   │                             │                        │
   │ 1. File Selected           │                        │
   │ ────────────────────►       │                        │
   │                             │                        │
   │ 2. Validate Type/Size       │                        │
   │ ────────────────────►       │                        │
   │                             │                        │
   │ 3. Upload to Bucket         │                        │
   │ ──────────────────────► │                        │
   │                        4. Store File               │
   │                             │ ────────────────────►  │
   │                             │  5. Return Path        │
   │                             │ ◄──────────────────────│
   │ 6. File Path               │                        │
   │ ◄─────────────────────── │                        │
   │                             │                        │
   │ 7. Update Form with Path    │                        │
   │ ────────────────────►       │                        │
```

### 3. Payment Processing Flow

```
Frontend               Edge Function           Stripe API           Database
   │                        │                      │                   │
   │ 1. Order Data          │                      │                   │
   │ ─────────────────► │                      │                   │
   │                   2. Create Payment Intent │                   │
   │                        │ ──────────────► │                   │
   │                        │  3. Payment Intent │                   │
   │                        │ ◄────────────────  │                   │
   │                   4. Store Order (pending) │                   │
   │                        │ ──────────────────────────────────► │
   │ 5. Client Secret       │                      │                   │
   │ ◄─────────────────  │                      │                   │
   │                        │                      │                   │
   │ 6. Confirm Payment     │                      │                   │
   │ ─────────────────────────────────────────► │                   │
   │                        │                  7. Payment Success     │
   │                        │                      │                   │
   │                   8. Webhook (async)         │                   │
   │                        │ ◄──────────────────  │                   │
   │                   9. Update Order Status     │                   │
   │                        │ ──────────────────────────────────► │
   │ 10. Success Response   │                      │                   │
   │ ◄─────────────────  │                      │                   │
```

### 4. Lob Letter Creation Process (New)

```
Webhook Handler    Edge Function    Supabase Storage    Lob API     Database
       │                 │               │              │            │
       │ 1. Payment      │               │              │            │
       │   Success       │               │              │            │
       │ ──────────────► │               │              │            │
       │                 │ 2. Get Order  │              │            │
       │                 │   Details     │              │            │
       │                 │ ──────────────────────────────────────► │
       │                 │ 3. Order Data │              │            │
       │                 │ ◄────────────────────────────────────── │
       │                 │               │              │            │
       │                 │ 4. Get Resume │              │            │
       │                 │   File        │              │            │
       │                 │ ─────────────►│              │            │
       │                 │ 5. File Data  │              │            │
       │                 │ ◄─────────────│              │            │
       │                 │               │              │            │
       │                 │ 6. Create Letter Request     │            │
       │                 │ (addresses, file, service)   │            │
       │                 │ ─────────────────────────► │            │
       │                 │               │ 7. Address   │            │
       │                 │               │   Validation │            │
       │                 │               │ 8. Letter    │            │
       │                 │               │   Created    │            │
       │                 │               │ ◄─────────── │            │
       │                 │ 9. Lob Response              │            │
       │                 │   (ID, tracking, delivery)   │            │
       │                 │ ◄───────────────────────── │            │
       │                 │               │              │            │
       │                 │ 10. Update Order with       │            │
       │                 │     Lob tracking info        │            │
       │                 │ ──────────────────────────────────────► │
       │                 │               │              │            │
       │ 11. Letter      │               │              │            │
       │     Created     │               │              │            │
       │ ◄────────────── │               │              │            │
```

### 5. Email Confirmation Flow (Updated)

```
Webhook Handler         Edge Function          Resend API          Database
       │                     │                     │                  │
       │ 1. Letter Created   │                     │                  │
       │   (from Lob flow)   │                     │                  │
       │ ─────────────────► │                     │                  │
       │            2. Get Order with Tracking │                  │
       │                     │ ──────────────────────────────► │
       │                     │ 3. Order + Tracking Data    │
       │                     │ ◄──────────────────────────────│
       │            4. Generate Email Template  │                  │
       │               (with tracking info)     │                  │
       │                     │                     │                  │
       │                     │ 5. Send Email       │                  │
       │                     │   with Tracking     │                  │
       │                     │ ─────────────────► │                  │
       │                     │ 6. Email Sent       │                  │
       │                     │ ◄───────────────── │                  │
       │            7. Log Email Status         │                  │
       │                     │ ──────────────────────────────► │
       │ 8. Complete         │                     │                  │
       │ ◄────────────── │                     │                  │
```

### 6. Lob Error Handling Flow (New)

```
Edge Function     Lob API      Database     Admin Alert
     │               │            │             │
     │ 1. Create     │            │             │
     │   Letter      │            │             │
     │ ─────────────►│            │             │
     │               │ 2. Error   │             │
     │               │   Response │             │
     │ ◄─────────────│            │             │
     │               │            │             │
     │ 3. Log Error  │            │             │
     │ ──────────────────────────►│             │
     │               │            │             │
     │ 4. Mark Order │            │             │
     │   Failed      │            │             │
     │ ──────────────────────────►│             │
     │               │            │             │
     │ 5. Send Alert │            │             │
     │ ──────────────────────────────────────►│
     │               │            │             │
     │ 6. Queue      │            │             │
     │   Retry       │            │             │
     │ ──────────────────────────►│             │
```

## Database Entity Relationship Diagram (Updated with Lob)

```
┌─────────────────────────────────────────────────────────────────────┐
│                         DATABASE SCHEMA                             │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│                 ORDERS                  │
├─────────────────────────────────────────┤
│ id (UUID, PK)                          │
│ created_at (TIMESTAMP)                  │
│ updated_at (TIMESTAMP)                  │
│ ──────────────────────────────────────  │
│ first_name (TEXT, NOT NULL)             │
│ last_name (TEXT, NOT NULL)              │
│ email (TEXT, NOT NULL)                  │
│ phone (TEXT)                            │
│ ──────────────────────────────────────  │
│ return_address (JSONB, NOT NULL)        │
│ employer_address (JSONB, NOT NULL)      │
│ ──────────────────────────────────────  │
│ company_name (TEXT, NOT NULL)           │
│ job_title (TEXT, NOT NULL)              │
│ department (TEXT)                       │
│ additional_info (TEXT)                  │
│ ──────────────────────────────────────  │
│ service_type (TEXT, NOT NULL)           │
│ service_price (DECIMAL)                 │
│ ──────────────────────────────────────  │
│ status (TEXT, DEFAULT 'pending')        │
│ payment_status (TEXT)                   │
│ stripe_payment_intent_id (TEXT, UNIQUE) │
│ ──────────────────────────────────────  │
│ resume_file_path (TEXT)                 │
│ resume_file_url (TEXT)                  │
│ ──────────────────────────────────────  │
│ lob_letter_id (TEXT)                    │
│ tracking_number (TEXT)                  │
│ estimated_delivery (DATE)               │
│ tracking_events (JSONB)                 │
│ ──────────────────────────────────────  │
│ ip_address (INET)                       │
│ user_agent (TEXT)                       │
└─────────────────────────────────────────┘
                    │
                    │ 1:N
                    ▼
┌─────────────────────────────────────────┐
│            LOB_TRACKING_EVENTS          │
├─────────────────────────────────────────┤
│ id (UUID, PK)                          │
│ order_id (UUID, FK → orders.id)        │
│ lob_letter_id (TEXT, NOT NULL)         │
│ event_type (TEXT, NOT NULL)             │
│ event_description (TEXT)                │
│ event_date (TIMESTAMP)                  │
│ location (TEXT)                         │
│ received_at (TIMESTAMP)                 │
└─────────────────────────────────────────┘
                    │
                    │ 1:N (same order)
                    ▼
┌─────────────────────────────────────────┐
│               EMAIL_LOGS                │
├─────────────────────────────────────────┤
│ id (UUID, PK)                          │
│ order_id (UUID, FK → orders.id)        │
│ email_type (TEXT, NOT NULL)             │
│ recipient (TEXT, NOT NULL)              │
│ status (TEXT, NOT NULL)                 │
│ sent_at (TIMESTAMP)                     │
│ provider_id (TEXT)                      │
└─────────────────────────────────────────┘
```

## Security Architecture

### Authentication & Authorization Flow
```
┌─────────────────────────────────────────────────────────────────────┐
│                       SECURITY LAYERS                               │
└─────────────────────────────────────────────────────────────────────┘

Frontend (Public)              Backend (Private)              External APIs
     │                              │                             │
┌────▼────┐                    ┌────▼────┐                  ┌────▼────┐
│ No Card │                    │ JWT     │                  │ API Key │
│ Data    │                    │ Auth    │                  │ Auth    │
│         │                    │         │                  │         │
│ • Public│ ─── HTTPS ─────► │ • RLS   │ ─── HTTPS ─────► │ • Stripe│
│   Keys  │                    │   Policies                │ • Resend│
│ • Input │                    │ • Encrypted                 │ • Future│
│   Valid │                    │   Secrets│                  │   APIs  │
└─────────┘                    └─────────┘                  └─────────┘
     │                              │                             │
     ▼                              ▼                             ▼
┌─────────────────┐          ┌─────────────────┐          ┌─────────────────┐
│ CSP Headers     │          │ Rate Limiting   │          │ Webhook Verify  │
│ HTTPS Only      │          │ Input Sanitize  │          │ TLS 1.2+        │
│ No Inline JS    │          │ Prepared Stmts  │          │ API Versioning  │
└─────────────────┘          └─────────────────┘          └─────────────────┘
```

### Data Flow Security
```
User Input → Frontend Validation → HTTPS → Backend Validation → Database
    ↓               ↓                 ↓             ↓               ↓
XSS Protection  Type Checking    TLS 1.2+    SQL Injection    Encryption
CSRF Token      Size Limits      HSTS         Rate Limiting     at Rest
Input Sanitize  File Type Val    Secure Hdrs  Authentication   Audit Logs
```

## Performance Architecture

### Caching Strategy
```
┌─────────────────────────────────────────────────────────────────────┐
│                        CACHING LAYERS                               │
└─────────────────────────────────────────────────────────────────────┘

Browser Cache (304)  →  Netlify CDN (Global)  →  Supabase Edge (Regional)
      ↓                        ↓                         ↓
• Static Assets            • HTML/CSS/JS              • Database Query
• 1 Year TTL              • Image Optimization        • Connection Pool
• ETags                   • GZIP Compression          • Redis (Future)
```

### Load Balancing & Scaling
```
┌─────────────────────────────────────────────────────────────────────┐
│                      SCALING ARCHITECTURE                           │
└─────────────────────────────────────────────────────────────────────┘

Traffic Load    →    CDN Distribution    →    Auto Scaling
     ↓                      ↓                      ↓
• Geographic           • Edge Locations        • Serverless
  Distribution         • Multi-Region          • Auto Scale
• Load Balancing       • Failover             • Pay per Use
```

## Error Handling & Monitoring

### Error Flow Architecture
```
Error Source              Detection                Recovery                Notification
     │                       │                        │                       │
Frontend Error  ────►  Client Logging  ────►  User Feedback  ────►  Dev Alerts
Backend Error   ────►  Server Logging  ────►  Retry Logic    ────►  Monitoring
Payment Error   ────►  Stripe Webhooks ────►  Manual Review  ────►  Admin Alert
Email Error     ────►  Resend Webhooks ────►  Retry Queue    ────►  Status Update
```

### Monitoring Stack
```
┌─────────────────────────────────────────────────────────────────────┐
│                       MONITORING LAYERS                             │
└─────────────────────────────────────────────────────────────────────┘

Application Level        Infrastructure Level        Business Level
       │                         │                         │
┌──────▼──────┐           ┌──────▼──────┐           ┌──────▼──────┐
│ • API Logs  │           │ • Uptime    │           │ • Orders    │
│ • Errors    │           │ • Response  │           │ • Revenue   │
│ • Perf      │           │   Time      │           │ • Users     │
│ • Usage     │           │ • Resources │           │ • Success   │
└─────────────┘           └─────────────┘           └─────────────┘
```

## Deployment Architecture

### CI/CD Pipeline
```
┌─────────────────────────────────────────────────────────────────────┐
│                        DEPLOYMENT FLOW                              │
└─────────────────────────────────────────────────────────────────────┘

Git Push  →  Netlify Build  →  Deploy to CDN  →  Health Check  →  Live
   │              │               │                │              │
Webhook    →  Static Gen    →  Cache Purge   →  Smoke Test   →  Monitor
```

### Environment Management
```
Development              Staging                Production
     │                      │                      │
┌────▼────┐           ┌────▼────┐           ┌────▼────┐
│ Local   │           │ Preview │           │ Live    │
│ Testing │           │ URLs    │           │ Domain  │
│         │ ────────► │         │ ────────► │         │
│ • Mock  │           │ • Real  │           │ • Real  │
│   APIs  │           │   APIs  │           │   APIs  │
│ • Test  │           │ • Staging           │ • Prod  │
│   Data  │           │   Data  │           │   Data  │
└─────────┘           └─────────┘           └─────────┘
```

---

*This architecture documentation provides a comprehensive view of the Resume Cannon system design, API flows, and security considerations for the complete implementation.*