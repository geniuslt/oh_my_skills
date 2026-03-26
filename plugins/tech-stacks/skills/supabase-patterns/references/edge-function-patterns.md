# Edge Function Pattern Library

> This file contains common development patterns for Supabase Edge Functions, covering authentication, CORS, Webhooks, scheduled tasks, and more.

---

## 1. Shared Module: CORS Headers

All Edge Functions should share the same CORS configuration, stored in `supabase/functions/_shared/cors.ts`:

```typescript
export const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
}
```

---

## 2. Standard Edge Function Skeleton

```typescript
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { corsHeaders } from '../_shared/cors.ts'

serve(async (req) => {
  // 1. CORS Preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // 2. Auth: get real user from JWT
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )
    const { data: { user }, error: authError } = await supabase.auth.getUser()
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 401,
      })
    }

    // 3. Business logic
    const body = await req.json()
    const result = await processBusinessLogic(user, body)

    // 4. Return result
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    })
  }
})
```

---

## 3. Webhook Receiver Pattern (Stripe / Third-Party Callbacks)

```typescript
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  try {
    // 1. Verify Webhook signature (Stripe example)
    const signature = req.headers.get('stripe-signature')
    const body = await req.text()
    const event = verifyWebhookSignature(body, signature!, Deno.env.get('STRIPE_WEBHOOK_SECRET')!)

    // 2. Use Service Role Client (Webhooks don't carry user JWT)
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // 3. Handle by event type
    switch (event.type) {
      case 'checkout.session.completed':
        await handleCheckoutCompleted(supabaseAdmin, event.data.object)
        break
      case 'invoice.paid':
        await handleInvoicePaid(supabaseAdmin, event.data.object)
        break
      default:
        console.log(`Unhandled event type: ${event.type}`)
    }

    return new Response(JSON.stringify({ received: true }), { status: 200 })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), { status: 400 })
  }
})
```

**Note**: In Webhook scenarios, `SUPABASE_SERVICE_ROLE_KEY` is used because requests come from third-party servers, not authenticated user browsers. This Client has privileges to bypass RLS and must never be exposed to the frontend.

---

## 4. Scheduled Task Pattern (Cron via pg_cron)

Edge Functions do not natively support scheduled triggers; they need to be paired with `pg_cron` or an external Cron service:

```sql
-- Set up scheduled Edge Function invocation in Supabase SQL Editor
SELECT cron.schedule(
  'daily-cleanup',
  '0 3 * * *',  -- Every day at 3 AM
  $$
  SELECT net.http_post(
    url := 'https://{PROJECT_REF}.supabase.co/functions/v1/daily-cleanup',
    headers := jsonb_build_object(
      'Authorization', 'Bearer ' || current_setting('app.settings.service_role_key'),
      'Content-Type', 'application/json'
    ),
    body := '{}'::jsonb
  );
  $$
);
```

---

## 5. Sharing Business Logic Across Functions

Extract reusable logic into the `_shared/` directory:

```
supabase/functions/
├── _shared/
│   ├── cors.ts           # CORS configuration
│   ├── auth.ts           # Auth utility functions
│   ├── response.ts       # Unified response format
│   └── types.ts          # Shared type definitions
├── create-order/
│   └── index.ts
├── process-payment/
│   └── index.ts
└── send-notification/
    └── index.ts
```

### Unified Response Utility

```typescript
// supabase/functions/_shared/response.ts
import { corsHeaders } from './cors.ts'

export function jsonResponse(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    status,
  })
}

export function errorResponse(message: string, status = 400) {
  return new Response(JSON.stringify({ error: message }), {
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    status,
  })
}
```
