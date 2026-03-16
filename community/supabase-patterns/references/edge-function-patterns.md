# Edge Function 模式库

> 本文件收录 Supabase Edge Function 的常见开发模式，涵盖鉴权、CORS、Webhook、定时任务等场景。

---

## 1. 共享模块：CORS Headers

所有 Edge Function 应共享同一套 CORS 配置，存放在 `supabase/functions/_shared/cors.ts`：

```typescript
export const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
}
```

---

## 2. 标准 Edge Function 骨架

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
    // 2. 鉴权：从 JWT 获取真实用户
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

    // 3. 业务逻辑
    const body = await req.json()
    const result = await processBusinessLogic(user, body)

    // 4. 返回结果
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

## 3. Webhook 接收模式（Stripe / 第三方回调）

```typescript
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  try {
    // 1. 验证 Webhook 签名（以 Stripe 为例）
    const signature = req.headers.get('stripe-signature')
    const body = await req.text()
    const event = verifyWebhookSignature(body, signature!, Deno.env.get('STRIPE_WEBHOOK_SECRET')!)

    // 2. 使用 Service Role Client（Webhook 不携带用户 JWT）
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // 3. 根据事件类型处理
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

**注意**：Webhook 场景中使用 `SUPABASE_SERVICE_ROLE_KEY`，因为请求来自第三方服务器而非已认证的用户浏览器。这个 Client 拥有绕过 RLS 的权限，绝对不要暴露给前端。

---

## 4. 定时任务模式（Cron via pg_cron）

Edge Function 本身不支持定时触发，需要配合 `pg_cron` 或外部 Cron 服务：

```sql
-- 在 Supabase SQL Editor 中设置定时调用 Edge Function
SELECT cron.schedule(
  'daily-cleanup',
  '0 3 * * *',  -- 每天凌晨 3 点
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

## 5. 多函数共享业务逻辑

将可复用逻辑抽到 `_shared/` 目录中：

```
supabase/functions/
├── _shared/
│   ├── cors.ts           # CORS 配置
│   ├── auth.ts           # 鉴权工具函数
│   ├── response.ts       # 统一响应格式
│   └── types.ts          # 共享类型定义
├── create-order/
│   └── index.ts
├── process-payment/
│   └── index.ts
└── send-notification/
    └── index.ts
```

### 统一响应工具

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
