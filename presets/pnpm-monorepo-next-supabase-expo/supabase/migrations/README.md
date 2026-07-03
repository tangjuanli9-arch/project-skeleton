# Supabase Migrations

SQL migration 文件放这里。命名约定：`YYYYMMDDHHMMSS_<short-description>.sql`。

## 规则（来自 AGENTS.md / WORKFLOW.md）

- migration 发布后**不可随意改历史文件**；需要修正时新增 migration。
- 新增表必须同步 RLS 策略说明（`supabase/policies/`）、数据生命周期和测试计划。
- 用户可见资产必须版本化（主表 + `*_versions` 表分离，唯一约束 `(parent_id, version)`）。
- 账本类（计费/权益）必须 append-only：UPDATE/DELETE 由触发器拒绝。
- `enable row level security` 必须对每张业务表显式声明。

## 与 RLS 校验脚本配合

把每张需要 RLS 的表登记到 `supabase/rls-config.json`。CI 会运行 `node scripts/verify-supabase-rls.mjs` 做静态校验。

## 本地验证

```bash
# 有 supabase CLI 时
supabase db reset

# 无 CLI 时（静态）
node scripts/verify-supabase-rls.mjs
```

## 当前状态

预设 apply 时**不预设任何具体表结构**（业务特定）。第一个 migration 由项目按 ARCHITECTURE 的数据模型自行添加。
