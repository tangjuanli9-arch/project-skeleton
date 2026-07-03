# project-skeleton

可复用的项目骨架模板。从一套成熟的工程规范（agent 协作规则、工程 Harness、里程碑 gate、SPEC/TDD 优先、Git push gate、ADR、文档结构）抽取而来，与具体业务解耦。

## 这是什么

一个 GitHub 模板仓库，分两层：

- **核心层**（仓库顶层）：与业务无关的工程规范。任何项目都能用。
  - `AGENTS.md` / `CLAUDE.md`（软链）—— agent 协作规则
  - `docs/` —— 文档骨架（里程碑、PRD、设计、测试、架构、工作流、ADR）
  - `scripts/init.sh` —— 脚手架脚本
- **可选预设**（`presets/`）：技术栈配置。当前提供 `pnpm-monorepo-next-supabase-expo`。

## 快速开始

### 方式一：从 GitHub 模板创建（推荐）

1. 在 GitHub 上基于本仓库创建新仓库（`Use this template` → `Create a new repository`）。
2. 克隆新仓库到本地。
3. 运行脚手架：

   ```bash
   ./scripts/init.sh
   ```

   脚本会交互式询问项目名、使命、文档语言、是否套用 monorepo 预设，然后替换占位符、应用预设。

### 方式二：手动复制后改

1. `git clone` 本仓库或 `degit`。
2. 全局替换 `{{PROJECT_NAME}}`、`{{PROJECT_SLUG}}`、`{{PROJECT_MISSION}}`、`{{PRIMARY_DOC_LANGUAGE}}` 占位符。
3. 把 `docs/**/*.template.md` 改名去掉 `.template` 后缀。
4. （可选）把 `presets/pnpm-monorepo-next-supabase-expo/` 下内容按 `manifest.json` 复制到仓库根。

## 占位符说明

| 占位符 | 含义 | 示例 |
|---|---|---|
| `{{PROJECT_NAME}}` | 项目展示名 | `Acme Storefront` |
| `{{PROJECT_SLUG}}` | npm scope / 仓库 slug（短横线小写） | `acme-storefront` |
| `{{PROJECT_MISSION}}` | 一句话使命 | `一句话讲清楚这个项目为谁解决什么问题` |
| `{{PRIMARY_DOC_LANGUAGE}}` | 文档语言 | `中文` 或 `English` |

## 目录约定

详见 `AGENTS.md` 的「目标目录结构」章节。核心：

- 所有 `*.template.md` 是模板，使用前去掉 `.template` 后缀。
- `docs/decisions/_*.md` 是 ADR 格式与示例，文件名以 `_` 开头表示不出现在编号序列里。
- `presets/` 在 apply 后可以删除（保留也行，作为参考）。

## 包含什么 / 不包含什么

**包含**：

- 完整的 agent 协作规则（AGENTS.md）
- 文档骨架（CHARTER / PRD / UI-SPEC / TEST-PLAN / ARCHITECTURE / WORKFLOW / MILESTONES）
- ADR 格式与示范
- 工程 Harness 10 步流程
- Git 工作流与 push gate
- 一个可用的 pnpm monorepo 预设（Next.js + Supabase + Expo 占位 + 共享 packages）

**不包含**（按需自行补）：

- 业务逻辑、领域模型、具体 provider 接线
- CI 的部署/preview 环境
- 多种技术栈预设（当前只有 pnpm-monorepo；未来可加 serverless / expo-only）

## 适配新项目时的检查清单

- [ ] 跑完 `scripts/init.sh`，确认所有 `{{...}}` 已替换
- [ ] `grep -rE "{{[A-Z_]+}}" .` 无残留占位符
- [ ] `docs/**/*.template.md` 已改名
- [ ] `docs/01-PRODUCT/CHARTER.md` 填写项目使命、MVP 范围、非目标
- [ ] `docs/01-PRODUCT/PRD.md` 填写功能需求
- [ ] 若 apply 了 monorepo 预设：`pnpm install && pnpm typecheck && pnpm test && pnpm build` 通过
- [ ] `ln -s AGENTS.md CLAUDE.md` 软链成立
- [ ] 删除（可选）`presets/` 与 `scripts/init.sh`，或保留作为参考

## License

MIT
