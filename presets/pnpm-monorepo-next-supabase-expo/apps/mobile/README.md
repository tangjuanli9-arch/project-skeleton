# apps/mobile

Expo / React Native 占位。本预设**未启用** mobile workspace（避免 `pnpm install` 拉取未使用的 expo 依赖失败）。

## 真正开始 mobile 时

1. 初始化：

   ```bash
   pnpm dlx create-expo-app@latest apps/mobile
   ```

   或手动创建 `apps/mobile/package.json`，name 用 `@{{PROJECT_SLUG}}/mobile`。

2. 把 `pnpm-workspace.yaml` 的 `apps/web` 改为 `apps/*`：

   ```yaml
   packages:
     - "apps/*"
     - "packages/*"
   ```

3. 共享核心逻辑：

   ```json
   "dependencies": {
     "@{{PROJECT_SLUG}}/core": "workspace:*",
     "@{{PROJECT_SLUG}}/api-client": "workspace:*"
   }
   ```

4. 在 `apps/mobile/app.json` 或构建配置里确保 `@{{PROJECT_SLUG}}/core` 等包被正确解析（Expo Metro 需配置 monorepo 支持）。

## 约束（来自 AGENTS.md）

- 与 Web 共享 `packages/core` 类型与核心逻辑。
- 不在客户端侧决定核心业务逻辑，只调用 API 层。
