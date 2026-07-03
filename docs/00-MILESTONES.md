# 里程碑与 Review Gate

最后更新：{{YEAR}}-{{MONTH}}-{{DAY}}

## 目标

本文件定义 M0-M4 的入口、退出标准和验证流程。所有 agent 在开始功能开发前必须先确认当前任务属于哪个里程碑；如果范围跨里程碑，先拆分任务，不把未准备好的后续能力混入当前分支。

> 注：以下里程碑名是**通用模板**。如果你的项目有自定义阶段划分，重命名 M0-M4 即可，但**保留"入口/退出标准 + Review 要求"这个结构**。

## 里程碑总览

| 里程碑 | 目标 | 主要产物 | 退出标准 |
| --- | --- | --- | --- |
| M0 | 产品、架构、测试和协作规则定稿 | CHARTER、PRD、TEST-PLAN、ARCHITECTURE、WORKFLOW、ADR | 事实源文档一致，核心边界无冲突，`pnpm typecheck`（若适用）通过 |
| M1 | 核心领域规则可测试 | `packages/core` 的领域规则、状态机、校验 | `pnpm test` 通过，核心规则有单测，AI/外部模块不越权有测试 |
| M2 | 主入口可用 | 主 app、核心交互、只读/付费门控 | `pnpm build` 通过，关键页面可浏览验证 |
| M3 | 持久化、API 与运营流程闭环 | migrations、RLS、API routes、运营后台 | migration 可重放，API 有集成测试，未审核内容无法进入正式态 |
| M4 | 跨端、付费和发布准备 | 跨端共享、计费、外部 provider 适配、部署配置 | 发布检查和 Review 完成 |

## M0：规格与架构基线

入口标准：

- `AGENTS.md`、CHARTER、PRD、TEST-PLAN、ARCHITECTURE 已存在。
- 长期产品边界或数据流变化必须有 ADR。

退出标准：

- `docs/00-MILESTONES.md` 与 `docs/04-DEV/WORKFLOW.md` 存在并被 `docs/index.md` 标记为活跃。
- CHARTER、PRD、TEST-PLAN、ARCHITECTURE 对核心边界的表述一致，无冲突。

推荐验证：

```bash
pnpm typecheck    # 若已 apply 技术预设
rg -n "TODO|TBD|FIXME" docs AGENTS.md   # 检查未决项
```

## M1：核心领域规则

入口标准：

- M0 事实源一致。
- 本里程碑只做可在 `packages/core` 中单测的确定性规则。

退出标准：

- 覆盖核心状态机、校验、降级、版本化、AI 越权防线均有单测。
- 失败路径（错误输入、外部模块异常）有明确测试。

推荐验证：

```bash
pnpm test
pnpm typecheck
```

## M2：主入口可用

入口标准：

- 主 app 框架就绪（如 Next.js App Router）。
- 原型文件只能作为设计参考，不得成为正式 build 入口。

退出标准：

- 核心交互、只读状态、付费墙提示有页面实现。
- 主 app 不在浏览器侧决定核心业务逻辑，只调用 server/API 层。

推荐验证：

```bash
pnpm --filter {{PROJECT_SLUG}}/web build
pnpm --filter {{PROJECT_SLUG}}/web typecheck
```

## M3：持久化、API 与运营流程

入口标准：

- M1 核心规则稳定，M2 主入口稳定。
- 数据模型变更先写 migration 和 RLS 说明（若使用 Supabase）。

退出标准：

- migrations 覆盖核心持久实体。
- API routes 使用可 mock adapter，不在 module scope 初始化外部 SDK client。
- 运营状态机和异常兜底队列有权限与状态测试。

推荐验证：

```bash
pnpm test
pnpm typecheck
node scripts/verify-supabase-rls.mjs   # 若使用 Supabase
```

## M4：跨端、计费和发布

入口标准：

- 主入口和核心后端闭环可验证。
- provider 能力已按当前日期重新核对并记录来源。

退出标准：

- 跨端共享核心逻辑和 typed client。
- 计费、权益、补偿事件可测试。
- 外部 provider 缺失或失败时有明确降级。
- Push 前完成 Review；未修复问题不得 push。

推荐验证：

```bash
pnpm test
pnpm typecheck
pnpm build
```

## Review 要求

- M0/M1 小版本自检，发现冲突先修规格。
- M2/M3/M4 完成后必须由审核 agent 或人类做交叉 Review。
- 所有未 push 的 commit 必须先经过 Review，修复后重新验证。
- 未经用户明确确认，不允许 push。
