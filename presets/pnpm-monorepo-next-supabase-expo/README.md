# Preset: pnpm-monorepo-next-supabase-expo

技术栈预设。Apply 后会安装一个可工作的 pnpm monorepo：

- **apps/web**：Next.js 14 App Router 最小骨架（layout + page + tsconfig + next.config）
- **apps/mobile**：Expo / React Native 占位（仅 README，未启用，避免 install 失败）
- **packages/core**：共享领域逻辑 + 类型 + 一个示例 vitest 测试（证明测试链路通）
- **packages/ui**：共享 UI primitives 占位
- **packages/api-client**：跨端 typed client + repository interface 占位
- **packages/config**：共享配置说明（eslint 基线由根 eslint.config.mjs 承载）
- **supabase**：migrations / seed / policies 三个 README 占位（不预设具体表结构）
- **scripts/verify-supabase-rls.mjs**：通用 RLS 静态校验（按 `supabase/rls-config.json` 校验，无依赖）
- **.github/workflows/CI.yml**：typecheck + test + lint + build + RLS verify

## Apply 后立即可跑

```bash
pnpm install
pnpm typecheck   # 全 workspace 类型检查
pnpm test        # vitest
pnpm lint        # eslint
pnpm build       # next build
node scripts/verify-supabase-rls.mjs   # 静态 RLS 校验（无 migration 时跳过）
```

## 占位符

预设内文件用 `{{PROJECT_SLUG}}` 作为 npm scope（如 `@{{PROJECT_SLUG}}/web`）。`init.sh` 在 apply 后会统一替换。

## 下一步定制

1. **apps/web**：按 PRD 实现真实页面。
2. **packages/core**：把领域规则、状态机、校验沉淀到这里。`example.test.ts` 可删。
3. **supabase**：按 ARCHITECTURE 的数据模型写第一个 migration，并把表/策略登记到 `supabase/rls-config.json`。
4. **apps/mobile**：真正开始 Expo 时，新建 `apps/mobile/package.json` 加入 workspace。
5. **CI**：按需加 deploy / preview 步骤。

## 不包含

- 业务逻辑、领域模型、具体 provider 接线
- 认证（Supabase auth）接线
- 部署 / preview 环境
- Expo 实际依赖（仅占位）
