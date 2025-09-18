# Resume Cannon - Netlify Edge Functions

This directory contains the Netlify Edge Functions for Resume Cannon's backend functionality.

## Overview

These functions handle the serverless backend operations including:
- Payment processing with Stripe
- Database operations with Supabase  
- Email sending with Resend
- Letter creation with Lob API
- Webhook handling

## Functions Structure

```
netlify/functions/
├── README.md                    # This file
├── create-payment-intent.js     # Creates Stripe payment intent and stores order
├── stripe-webhook.js            # Handles Stripe webhook events
├── send-confirmation.js         # Sends order confirmation emails
├── create-lob-letter.js         # Creates and mails letters via Lob API
├── lob-webhook.js              # Handles Lob tracking webhooks
└── utils/                      # Shared utility functions
    ├── supabase.js             # Supabase client configuration
    ├── stripe.js               # Stripe configuration
    ├── resend.js               # Email service configuration
    └── validation.js           # Input validation helpers
```

## Environment Variables Required

Each function requires specific environment variables to be set in Netlify:

### Payment Processing
- `STRIPE_SECRET_KEY` - Stripe secret key
- `STRIPE_WEBHOOK_SECRET` - Stripe webhook signature secret

### Database Operations  
- `SUPABASE_URL` - Supabase project URL
- `SUPABASE_SERVICE_ROLE_KEY` - Supabase service role key (for admin operations)

### Email Service
- `RESEND_API_KEY` - Resend API key for sending emails

### Printing & Mailing
- `LOB_API_KEY` - Lob API key for letter creation and mailing

## Function Endpoints

### 1. Create Payment Intent
- **Endpoint**: `/.netlify/functions/create-payment-intent`
- **Method**: POST
- **Purpose**: Creates Stripe payment intent and stores order in database
- **Input**: Order data and amount
- **Output**: Payment client secret and order ID

### 2. Stripe Webhook
- **Endpoint**: `/.netlify/functions/stripe-webhook`
- **Method**: POST  
- **Purpose**: Handles payment success/failure events from Stripe
- **Input**: Stripe webhook payload
- **Output**: HTTP 200/400 response

### 3. Send Confirmation Email
- **Endpoint**: `/.netlify/functions/send-confirmation`
- **Method**: POST
- **Purpose**: Sends order confirmation email to customer
- **Input**: Order data and email details
- **Output**: Email send status

### 4. Create Lob Letter
- **Endpoint**: `/.netlify/functions/create-lob-letter`
- **Method**: POST
- **Purpose**: Creates and mails letter via Lob API
- **Input**: Order data and resume file
- **Output**: Lob letter ID and tracking information

### 5. Lob Webhook
- **Endpoint**: `/.netlify/functions/lob-webhook`
- **Method**: POST
- **Purpose**: Handles tracking events from Lob API
- **Input**: Lob webhook payload
- **Output**: HTTP 200 response

## Development Status

### ✅ Current Stage: Netlify Deployment Setup (Stage 5)
These function templates are prepared for **Stage 3: Edge Functions Development**.

### 🚧 Next Steps (Stage 3):
1. Implement `create-payment-intent.js`
2. Implement `stripe-webhook.js`
3. Implement `send-confirmation.js`
4. Implement `create-lob-letter.js`
5. Implement `lob-webhook.js`
6. Create utility functions
7. Add comprehensive error handling and logging

## Testing

Each function will include:
- Unit tests for function logic
- Integration tests with external APIs
- Webhook signature verification tests
- Error handling and retry logic tests

## Security

All functions implement:
- Environment variable validation
- Input sanitization and validation
- Webhook signature verification
- Error logging without exposing sensitive data
- Rate limiting and abuse prevention

## Deployment

Functions are automatically deployed when code is pushed to the main branch. Netlify will:
1. Build the functions from this directory
2. Deploy them as serverless endpoints
3. Configure environment variables
4. Set up webhook endpoints

---

*These functions will be implemented in Stage 3 of the Resume Cannon development process.*