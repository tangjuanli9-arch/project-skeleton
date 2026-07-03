# AGENTS.md

> 这是**项目骨架模板**。本文是 agent 协作规则与工程约束的通用层，与具体业务无关。
> 项目特定的使命、MVP 范围、业务规则、数据模型放在 `docs/01-PRODUCT/CHARTER.md`（由 `CHARTER.template.md` 复制而来）。
> 模板内 `{{PLACEHOLDER}}` 占位符在 `scripts/init.sh` 跑完后会被替换；也可手动改。

## 项目使命

见 `docs/01-PRODUCT/CHARTER.md`。本文不重复业务描述，只约束 agent 行为。

一句话提示：{{PROJECT_MISSION}}

## Agent 工作原则

- 开始新功能前，先阅读本文件、当前里程碑（`docs/00-MILESTONES.md`）、PRD（`docs/01-PRODUCT/PRD.md`）、TEST-PLAN（`docs/03-TEST/TEST-PLAN.md`）、ARCHITECTURE（`docs/04-DEV/ARCHITECTURE.md`）和 WORKFLOW（`docs/04-DEV/WORKFLOW.md`）；相关文档缺失或过期时，先补规格再开发。
- 核心开发原则是 **SPEC 优先、TDD 优先**。任何功能、计费规则、AI 辅助行为、领域引擎行为或长期架构行为，在规格、测试计划和架构约束未确认前，不进入实现。
- 业务需求、市场判断、竞品、政策、第三方平台能力、provider 能力和用户行为假设，在确认前必须做 Web Research；记录日期、来源链接、关键结论和不确定性。纯本地技术事实可通过代码、测试和官方文档验证。
- 项目文档默认使用 {{PRIMARY_DOC_LANGUAGE}}；代码标识符、数据库字段、API 路径和公开 UI 文案保持英文。
- 优先把确定性的共享业务逻辑放在 `packages/core`（若已 apply monorepo 预设），再接入外部服务。
- 用户可见的生成产物必须被视为带版本、输入来源、约束校验结果和审计信息的产品资产，不得原地覆盖。
- 优先写小而可测试的模块，避免巨大的 route、component 或 service 文件。
- 新增持久业务行为时，必须在最贴近的 package 中补测试。
- 新增长期架构决策时，必须在 `docs/decisions/` 下写简短 ADR（格式见 `docs/decisions/_ADR-TEMPLATE.md`）。

## 多 Agent 协作

如果项目使用多 agent（例如 Claude + Codex）结合开发，两个 agent 对同一子项目工作时，必须以最新版规格文档为唯一依据，避免信息不一致。

- `CLAUDE.md` 必须通过软链接指向 `AGENTS.md`，确保 Claude 和其他 agent 读取相同项目指导（`ln -s AGENTS.md CLAUDE.md`）。
- **主力 agent**（如 Claude）负责主要功能开发、小版本 Review、单元测试和 E2E 测试编写与执行、Prompt 调优、文档更新、Web Research 业务调研。
- **审核 agent**（如 Codex，额度有限）精打细用：大版本 Review、Push 前 Review、主力 agent 多次尝试（3 次以上）仍未解决的顽固问题攻坚。
- 调用审核 agent 前必须确认当前场景是否值得消耗额度；常规实现和普通文档维护不默认消耗。
- 所有未 push 的 commit 必须经过审核 agent Review；Review 发现的问题修复并重新验证后，才允许进入 push 流程。
- 若项目只使用单一 agent，可忽略本节，由人类承担 Review 职责。

## 目标目录结构

仓库目录应围绕稳定的产品边界组织。下面的结构假设已 apply `pnpm-monorepo-next-supabase-expo` 预设；未 apply 时只保留 `docs/` 和 `scripts/`：

```text
.
├── AGENTS.md
├── CLAUDE.md -> AGENTS.md
├── apps/
│   ├── web/                 # Next.js Web app、公开页面、后台、API routes
│   └── mobile/              # Expo / React Native app（可选）
├── packages/
│   ├── core/                # 共享领域规则、领域引擎合约、AI 辅助合约、测试
│   ├── ui/                  # 共享设计 token 和可复用 UI primitives
│   ├── api-client/          # 跨端共用 typed client
│   └── config/              # 共享 lint/type/build 配置
├── supabase/                # 若使用 Supabase
│   ├── migrations/          # SQL migrations；发布后不可随意改历史 migration
│   ├── seed/                # 开发用种子数据
│   └── policies/            # RLS 策略说明和生成 SQL 参考
├── docs/
│   ├── 00-MILESTONES.md     # 里程碑定义 + Harness 执行流程
│   ├── 01-PRODUCT/
│   │   ├── CHARTER.md       # 项目使命、MVP 范围、非目标
│   │   └── PRD.md           # 产品需求文档
│   ├── 02-DESIGN/
│   │   └── UI-SPEC.md       # 设计规范
│   ├── 03-TEST/
│   │   └── TEST-PLAN.md     # 测试计划
│   ├── 04-DEV/
│   │   ├── ARCHITECTURE.md  # 技术架构
│   │   └── WORKFLOW.md      # 开发工作流
│   └── decisions/           # ADR：一个决策一个文件
└── scripts/                 # 显式运维脚本；不要隐藏业务逻辑
```

目录尚不存在时，只在加入真实内容时创建。除非工具强制要求 `.gitkeep`，不要添加空目录树。

## 文档管理

文档是产品架构的一部分，必须随代码演进同步维护。

文档语言规则：

- 项目文档默认使用 {{PRIMARY_DOC_LANGUAGE}}。
- 代码符号、数据库表名、API 字段、配置项、第三方产品名保持英文。
- 引用外部英文资料时可保留原文标题或短引用，说明和结论用项目文档语言写。

必须维护的事实来源文档：

- `docs/00-MILESTONES.md`：里程碑定义、入口/退出标准、Harness 执行流程、每个里程碑的 Review 要求。
- `docs/01-PRODUCT/CHARTER.md`：项目使命、MVP 范围、非目标。
- `docs/01-PRODUCT/PRD.md`：功能需求、用户流程、计费和商业规则。
- `docs/03-TEST/TEST-PLAN.md`：测试策略、单元/集成/E2E 场景、验收标准、发布门槛。
- `docs/04-DEV/ARCHITECTURE.md`：apps、packages、services、storage、领域引擎、AI 辅助模块、外部集成边界。
- `docs/04-DEV/WORKFLOW.md`：SPEC/TDD 优先的日常开发流程、分支策略、commit 规则、review/push/merge 规则。
- `docs/decisions/YYYY-MM-DD-short-title.md`：长期产品或架构决策记录。

文档更新规则：

- 改变用户可见行为时，更新 `PRD.md` 和相关测试计划。
- 改变数据流、持久化、AI 上下文或外部集成时，更新 `ARCHITECTURE.md`、`WORKFLOW.md` 和相关 ADR。
- 改变计费或权益行为时，更新 `PRD.md`、`ARCHITECTURE.md`、`TEST-PLAN.md` 和对应测试。
- 改变 prompt、AI 输出格式、领域引擎输入输出或上下文拼装时，更新 `ARCHITECTURE.md`、`PRD.md` 和相关测试。
- ADR 必须包含：背景、决策、备选方案、影响、日期、负责人。
- 不要只把产品政策写在代码注释里。长期政策必须进入文档，代码只做必要引用。
- 已有旧路径文档与上述结构不一致时，下一次改动相关内容时必须迁移或同步到新结构；不要创建没有真实内容的空目录。

## 工程 Harness 开发流程

所有产品开发必须按工程 Harness 执行：

1. `spec_intake`：阅读当前里程碑、CHARTER、PRD、TEST-PLAN、ARCHITECTURE、WORKFLOW 和本文件，确认需求范围、非目标和验收标准。
2. `web_research`：涉及业务、市场、竞品、政策、平台能力或外部 provider 的需求，先做 Web Research，并把来源、日期、结论写入对应规格或调研记录。
3. `test_plan`：先写或更新测试计划，明确单元、集成、E2E 或合规验证范围。
4. `tdd_red`：新增或修改最贴近业务逻辑的测试，先看到失败或确认测试能覆盖新行为。
5. `implementation`：按最小可测试切片实现，优先 `packages/core` 共享逻辑，再接 apps、API、adapter 和 UI。
6. `validation`：运行相关测试、类型检查、lint、构建或浏览器验证；不能验证时必须说明原因和风险。
7. `review`：小版本先自检；push 前必须启动审核 agent Review（或人类 Review），修复后重新验证。
8. `versioned_commit`：一个需求或功能点完成且测试通过后立即小版本 commit，并在回复中标注 commit、范围和验证命令。
9. `human_confirm_push`：commit 后通知用户，等待人工确认后才允许 push。
10. `post_merge_sync`：分支合并回 `main` 后，确认文档、测试和里程碑状态同步。

## AI 辅助与领域引擎边界（若项目含 AI/规则引擎）

如果项目包含确定性领域引擎（推荐系统、规划引擎、规则引擎等）并接入 LLM 辅助，必须遵守以下边界：

- 核心决策逻辑（排序、选择、校验、路线）放在 `packages/core` 作为可测试、可解释、可复现的纯函数或确定性模块。
- LLM 只作为辅助模块，用于意图抽取、结构化、文案润色、局部改写建议，**不能直接绕过规则决定最终输出**。
- AI 的输入必须分层管理：先摘要、打标签、记录来源，每层设容量上限；不把原始内容直接拼接进 prompt。
- 任何来自外部平台、可能进入领域引擎或 AI 辅助模块的内容，都必须先经过审核或归一化处理。
- AI 输出必须使用结构化 schema，必须可被服务端校验；校验失败时进入拒绝或异常处理状态。
- 必须有测试断言「AI 改写或 mock 恶意输出时，最终产物中的关键集合与顺序不变」。

## 数据模型指引（通用原则）

- 用户可见的生成产物必须使用稳定 ID 和版本记录，不得无版本原地覆盖。
- 计费、权益、额度类状态应进入 append-only ledger，不能只依赖可变 flag。
- 付费任务失败时必须创建补偿事件。
- 持久实体清单和字段定义属于项目特定内容，写在 `ARCHITECTURE.md` 和 migration 中，不在本模板固化。

## 测试要求

最低测试覆盖原则：

- 领域引擎阶段顺序、候选来源、规则版本、可行性校验、版本化。
- AI 辅助模块不能绕过领域引擎直接决定最终产物。
- 计费、权益、只读访问、失败任务补偿。
- 外部 provider 数据缺失或不可靠时的降级行为。

共享逻辑优先写 package-level unit tests，关键用户流程用少量端到端测试覆盖。具体场景见项目 `TEST-PLAN.md`。

## Git 和 Review 工作流

- 开始任务前必须检查当前分支和工作区状态，识别已有未提交改动的归属；不得覆盖或回滚他人/用户已有改动。
- AI 必须进行分支管理，并判断当前需求是否需要创建分支。涉及新功能、业务规则、数据库、领域引擎、AI 辅助模块、计费、UI 页面、多文件改动或长期文档结构调整时，必须使用独立分支。
- `main` 只保留可发布状态。若当前在 `main` 且任务不是极小的文字修正，应先创建工作分支。建议分支前缀：`claude/<topic>`、`codex/<topic>`、`feat/<topic>`、`fix/<topic>`。
- 如果用户已有当前任务对应的工作分支，继续使用该分支；如果分支目的不匹配，应新建分支，不把无关需求混到同一分支。
- 小版本 Commit：每当一个需求或功能点开发完成，并且相关测试、类型检查或人工验证通过后，立即 commit。
- 每次 commit 必须可追溯。推荐格式为 `<type>(<scope>): <summary> [M0|M1|M2|M3|M4]`，commit body 标注对应 SPEC、测试命令、Review 状态和风险说明。
- commit 后必须通知用户，说明 commit hash、覆盖范围、验证命令和结果；人工确认之后才可以 push。
- push 前必须先启动代码 Review（审核 agent 或人类）。所有未 push 的 commit 必须经过 Review；Review 完成、问题修复并重新验证通过后，才可以 push。
- AI 必须在 push 前主动判断是否到达 push gate，并向用户汇报判断结果；判断必须至少覆盖：当前分支和未 push commits、工作区是否干净、本阶段验收是否完成、已运行的验证命令和结果、Review 状态、是否存在半成品/TODO gate、是否需要先合并或拆分 commit。AI 可以建议"现在适合 push"或"暂不建议 push"，但该判断不等于 push 授权。
- 未经用户明确确认，不允许 push；未经明确授权，不允许 force push、改写已共享历史或删除远端分支。
- 分支开发完成后，必须在 Review 完成、测试通过、文档同步后合并到 `main`。合并后如里程碑状态变化，更新 `docs/00-MILESTONES.md`。

## 开发流程

- 开发流程必须严格按照工程 Harness，不跳过 spec、test、implementation、validation、review 和 commit/push gate。
- 使用 `pnpm`（或项目选定工具）执行 workspace 命令。
- 业务逻辑先沉淀到 shared packages，再在 apps 中消费。
- Next.js server 代码不要在 module scope 初始化 SDK client；使用 lazy getter。
- 环境变量必须写入 `.env.example` 说明。
- 不要提交 secrets、下载的原始平台数据、构建产物或 `node_modules`。
- 声称完成前，必须运行相关测试或检查。
- 新增集成时，先加可 mock 的 adapter interface。
- 新增数据库表时，必须添加 migration SQL，并更新数据文档和 RLS 策略说明。

## 命名约定

- 代码标识符、数据库字段、route、API 字段使用英文。
- 文档说明使用项目文档语言，除非是在写公开英文 UI 文案或引用第三方原文。
- 优先使用明确名称；避免模糊名称，例如 `data`、`helper`、`processor`、`misc`。
- 具体业务实体的命名约定写在 `ARCHITECTURE.md`。

## MVP 非目标

项目特定的非目标写在 `docs/01-PRODUCT/CHARTER.md`。任何 agent 如果要提出改变 MVP 边界的方向，必须先写 ADR 说明为什么要改变。
