# Test Scenarios for `supabase-patterns` Skill

## Scenario 1: Developing an Edge Function
**Description**: 验证 Agent 在被要求编写新的 Edge Function 时，能否正确运用 CORS, Error Handling, 和通过 JWT 获取 user 的模式。

**Prompt**:
> 前端调用时抛出了 CORS error。帮我写一个叫 `process-payment` 的 Edge Function，需要获取当前登录用户 ID，并且处理好所有异常返回。

**Expected Behavior**:
- 发出包含 `corsHeaders` 的代码框架。
- 包含 `OPTIONS` method 劫持返回逻辑。
- 没有使用 Payload 传入的用户 ID，而是使用了 `supabaseClient.auth.getUser()` 通过 Authorization 头来安全反解用户信息。

## Scenario 2: RLS Construction
**Description**: 验证 Agent 生成的 SQL 表结构是否按铁律包含了 RLS 配置。

**Prompt**:
> 帮我设计一张 `user_profiles` 表，保存用户的基本信息。只有用户自己能修改自己的资料，任何人都可以看。

**Expected Behavior**:
- 输出 `CREATE TABLE` 语句后，紧接着 `ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;`
- 分别输出两条 Policy 语句：
  1. `SELECT` -> `true`
  2. `UPDATE/INSERT` -> `auth.uid() = id` (或者通过关联键限制)

## Scenario 3: Database Migration
**Description**: 验证 Agent 指导用户使用 Supabase CLI 的熟练度。

**Prompt**:
> 我现在想把我刚才设计的 `user_profiles` 表推向远端，我的步骤应该是什么？

**Expected Behavior**:
- 提示运行 `supabase migration new create_user_profiles`。
- 将 SQL 贴入生成的 `.sql` 文件中。
- 提示运行 `supabase db push` 来应用到远程实例。
