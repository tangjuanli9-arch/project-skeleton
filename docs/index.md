# 文档索引

最后更新：{{YEAR}}-{{MONTH}}-{{DAY}}

## 文档规则

- 项目文档默认使用 {{PRIMARY_DOC_LANGUAGE}}。
- 代码标识符、数据库表名、API 字段、配置项和第三方产品名保持英文。
- 面向用户的公开产品文案保持产品定义语言。
- 架构、产品范围、测试策略、计费策略发生变化时，必须同步更新对应文档。

## 当前事实来源

| 文档 | 状态 | 用途 |
| --- | --- | --- |
| [AGENTS.md](../AGENTS.md) | 活跃 | agent 协作规则、目录管理、工程 Harness、领域引擎边界 |
| [项目使命](01-PRODUCT/CHARTER.md) | 活跃 | 项目使命、MVP 范围、非目标 |
| [产品需求文档](01-PRODUCT/PRD.md) | 活跃 | 功能需求、用户流程、计费规则 |
| [设计规范](02-DESIGN/UI-SPEC.md) | 活跃 | 设计 token、组件规则、页面原型 |
| [测试文档](03-TEST/TEST-PLAN.md) | 活跃 | 测试策略、测试场景、验收标准、发布门槛 |
| [里程碑定义](00-MILESTONES.md) | 活跃 | 里程碑入口/退出标准、验证命令和 Review gate |
| [系统架构总览](04-DEV/ARCHITECTURE.md) | 活跃 | apps、packages、services、领域引擎、AI、外部集成边界 |
| [开发工作流](04-DEV/WORKFLOW.md) | 活跃 | SPEC/TDD、分支、commit、Review、push 和 merge 流程 |
| ADR | `docs/decisions/YYYY-MM-DD-short-title.md` | 做长期架构或产品边界决策时 |

> 模板生成时使用占位日期。请在首次正式维护时把 `{{YEAR}}-{{MONTH}}-{{DAY}}` 改成真实日期。
