# @{{PROJECT_SLUG}}/config

共享 lint / type / build 配置的承载包。

## 当前状态（预设刚 apply 时）

为避免循环依赖和配置复杂度，**基线配置放在仓库根**：

- `tsconfig.base.json` —— 各 package 的 tsconfig 通过 `extends` 引用。
- `eslint.config.mjs` —— Flat config 基线（TypeScript + 推荐规则）。
- `vitest.config.ts` —— 全局测试配置。

本 package 暂为占位，避免空目录。

## 何时把配置迁到这里

当出现以下任一情况，考虑把共享配置从根迁到本 package 并由各处引用：

- 多个 package 需要不同的 tsconfig 变体（例如 web 用 DOM lib，core 不要）。
- 需要发布可复用的 ESLint preset（例如给外部仓库用）。
- 需要统一的 build 脚本（例如 tsup / turbo 配置）。

迁移后，根 `tsconfig.base.json` 可改为 re-export 本 package 的配置，保持向后兼容。
