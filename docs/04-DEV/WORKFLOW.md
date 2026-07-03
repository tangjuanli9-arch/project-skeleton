# 开发工作流

最后更新：{{YEAR}}-{{MONTH}}-{{DAY}}

## 原则

本项目按 SPEC 优先、TDD 优先推进。任何影响用户行为、持久化、领域引擎、AI 辅助、计费或 provider 集成的改动，都必须先确认规格和测试计划，再实现。

## 日常 Harness

1. `spec_intake`：阅读 `AGENTS.md`、`docs/00-MILESTONES.md`、CHARTER、PRD、TEST-PLAN、ARCHITECTURE、WORKFLOW 和相关 ADR，确认范围、非目标和验收标准。
2. `web_research`：涉及市场、政策、竞品、provider 能力时，先做 Web Research，并把日期、来源、结论和不确定性写入规格或调研文档。
3. `test_plan`：新增或更新最贴近行为的测试计划。核心共享规则优先落到 `packages/core` 单测。
4. `tdd_red`：先写失败测试，或确认已有测试能覆盖新行为。
5. `implementation`：按最小可测试切片实现；优先 `packages/core`，再接 API、apps、provider adapter 和 UI。
6. `validation`：运行相关 `pnpm` 命令；无法验证时必须说明原因和风险。
7. `review`：小版本先自检；push 前必须 Review（审核 agent 或人类）。
8. `versioned_commit`：一个需求点完成并验证后立即 commit，commit body 写明 SPEC、测试命令、Review 状态和风险。
9. `human_confirm_push`：commit 后等待用户明确确认，才允许 push。
10. `post_merge_sync`：合并回 `main` 后同步文档、测试和里程碑状态。

## 分支策略

- `main` 只保留可发布状态。
- 涉及功能、业务规则、数据库、领域引擎、AI、计费、UI 页面、多文件改动或长期文档结构调整时，必须使用独立分支。
- 审核 agent（如 Codex）默认前缀 `codex/`；主力 agent（如 Claude）默认前缀 `claude/`；也可用通用 `feat/`、`fix/`、`chore/`。
- 如果当前分支与任务目的匹配，可以继续使用；目的不匹配时新建分支，不混入无关需求。

## Commit 规则

推荐格式：

```text
<type>(<scope>): <summary> [M0|M1|M2|M3|M4]
```

commit body 必须包含：

- 对应 SPEC 或 PRD/TEST/ARCHITECTURE/ADR 链接。
- 验证命令和结果。
- Review 状态。
- 已知风险或未验证项。

## 验证命令

常用命令（若已 apply monorepo 预设）：

```bash
pnpm test
pnpm typecheck
pnpm build
pnpm lint
pnpm --filter @{{PROJECT_SLUG}}/web build
pnpm --filter @{{PROJECT_SLUG}}/web typecheck
```

选择原则：

- 只改 `packages/core`：至少运行 `pnpm test` 和 `pnpm --filter @{{PROJECT_SLUG}}/core typecheck`。
- 改主 app：至少运行 `pnpm --filter @{{PROJECT_SLUG}}/web typecheck` 和 `pnpm --filter @{{PROJECT_SLUG}}/web build`。
- 改 workspace 配置：运行 `pnpm typecheck` 和相关 package build。
- 改文档但不改代码：运行 `rg` 检查旧规则残留，并在回复中说明未跑代码测试的原因。

## Provider 与环境变量

- 新增 provider 前先写可 mock 的 adapter interface。
- Next.js server 代码不得在 module scope 初始化 SDK client；使用 lazy getter。
- 新增环境变量必须同步 `.env.example`。
- provider 能力、价格、政策和限制属于易变事实，实现前必须按当前日期用 Web Research 或官方文档核对。

## 数据库与持久化（若使用 Supabase 等需 migration 的存储）

- 新增业务持久化行为必须添加 migration。
- migration 发布后不可随意改历史文件；需要修正时新增 migration。
- 新增表必须同步 RLS 策略说明、数据生命周期和测试计划。
- 用户可见资产必须版本化，不得无版本原地覆盖。

## Review 与 Push Gate

- 所有未 push commit 必须经过 Review（审核 agent 或人类）。
- Review 发现的问题必须修复并重新验证。
- 未经用户明确确认，不允许 push。
- 不允许 force push、改写共享历史或删除远端分支，除非用户明确授权。

## 禁止事项（通用）

- 不提交 secrets、构建产物、下载的原始数据或 `node_modules`。
- 不在 module scope 初始化外部 SDK client。
- 不在浏览器侧决定核心业务逻辑（只调用 server/API 层）。
- 不无版本覆盖用户可见产物。
- 不让 AI 绕过领域引擎直接决定最终产物（若项目含 AI）。

<!-- TODO: 在此追加项目特定的禁止事项（与业务相关的红线）。 -->
