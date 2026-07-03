# 技术架构

最后更新：{{YEAR}}-{{MONTH}}-{{DAY}}

> 本文件定义 apps / packages / services 边界、领域引擎契约、数据流、外部 provider 边界。
> 关联：`AGENTS.md`、`docs/decisions/*`、`docs/01-PRODUCT/PRD.md`、`docs/03-TEST/TEST-PLAN.md`、`docs/04-DEV/WORKFLOW.md`。

当前版本：v0.1
最后更新：{{YEAR}}-{{MONTH}}-{{DAY}}

## 1. 总体边界

- `apps/web`：<!-- TODO: Web app 职责，例如"公开页面、后台、API routes" -->。核心业务逻辑只在 server 侧调用领域引擎，不在浏览器侧决定。
- `apps/mobile`（若适用）：与 Web 共享 `packages/core` 类型与核心逻辑。
- `packages/core`：确定性领域逻辑——状态机、校验、领域引擎、AI 辅助合约。所有可测试业务规则优先沉淀于此。
- `packages/ui`：共享设计 token 和 UI primitives。
- `packages/api-client`：跨端共用 typed client + repository interface。
- `packages/config`：共享 lint / type / build 配置。
- 外部 provider（地图、LLM、支付、邮件等）一律通过可 mock 的 adapter interface 接入，核心逻辑不直接依赖具体 SDK。

## 2. 领域引擎（若项目含确定性引擎）

> 推荐做法：核心决策由确定性、可测试、可解释的模块承担，LLM 只在首尾 seam 介入（意图抽取 + 文案润色），不直接决定最终输出。

引擎阶段示例（按项目需要裁剪）：

```
request_normalization      ← 可选 LLM 辅助：意图抽取（schema 校验，失败回退规则）
coverage_resolution        判断输入是否落在已支持范围内
candidate_retrieval        从已审核数据池取候选
scoring                    按权重/规则打分
construction               组装最终结构化产物
feasibility_validation     校验约束
content_rendering          ← 可选 LLM 辅助：文案润色，不得改核心结构
version_persistence        落版本化产物：输入、候选来源、规则版本、校验结果
```

要点：

- 每个阶段是纯函数或确定性模块，可单测。
- LLM 不越权：仅在首尾介入；修改建议须回流引擎重新校验。
- 版本化：每次产出带稳定 id 和版本号，不原地覆盖。

## 3. 上下文分层（若项目含 AI）

AI 上下文分层管理，每层先摘要、打标签、记来源，并设容量上限。**不把外部原文直接拼进 prompt。**

| 层 | 内容 | 来源约束 |
| --- | --- | --- |
| `user_input` | 用户输入的结构化字段 | 用户输入，意图抽取后结构化 |
| `knowledge` | 已审核事实/规则 | 仅已审核数据 |
| `trend_signals` | 归一化信号 | 外部数据经合规处理后可进入；不直接决定输出 |
| `curated_content` | 通过审核的精选内容 | 仅已发布状态 |
| `semi_realtime` | 易变信息（天气、汇率、开放时间等） | adapter 拉取，带时效标记 |

每次拼装落 context snapshot，记录各层摘要、来源、token 用量，用于审计与复现。

## 4. 类型契约（packages/core）

<!-- TODO: 实际类型以 packages/core/src/*.ts 为准。本节只写架构约束。 -->

### 4.1 版本化模式

```ts
interface VersionedArtifact {
  id: string;
  versionId: string;
  previousVersionId?: string;
  version: number;
  // ...
}
```

- 用户可见产物必须实现版本化。
- 不得在无 `previousVersionId` 的情况下原地覆盖。

### 4.2 Adapter interface 模式

```ts
interface SomeProviderAdapter {
  // 方法签名只返回结构化结果，不返回可直接覆盖 core 决策的对象
}
```

- 测试默认注入 mock/noop adapter。
- 真实 provider 接线是独立切片，不进核心契约。

## 5. 持久化与版本

- 用户可见产物必须带稳定 id 与版本，不原地覆盖。
- 计费/权益写入 append-only ledger；失败任务必须能补偿。
- 即使失去付费权益，已保存的用户产物仍可只读访问（若产品规则如此）。

## 6. RLS 访问类别约定（若使用 Supabase）

行级安全按访问边界统一约定：

- **owner-private**：仅行 owner（`auth.uid()`）可读/写。版本表通常仅 select/insert，不可改写。
- **public-read**：匿名可读但仅暴露审核/发布态，写入仅 service role。
- **operator-private**：RLS enabled 且无 client policy = deny-by-default，仅 service role / 后端 adapter。
- **append-only + owner-read**：账本类。UPDATE/DELETE 由触发器拒绝；insert 仅 service role。

长期约定：

- **service role key 绝不下发前端**；deny-by-default 表的访问一律经服务端 adapter。
- 列级权限（如禁止用户自改 role）必要时走 RPC，不靠纯 RLS。

## 7. Repository adapter 选择策略

`packages/api-client` 定义 repository interface + DTO，提供两类实现：

- **mock repository**：内存实现，无外部依赖，本地/测试默认。
- **真实 adapter**（如 Supabase）：实现同一 interface；只依赖内部抽象，**lazy** 创建（import 不建连接、不读 env），env 缺失时调用抛 `adapter_unavailable`。

选择逻辑集中在 server 侧工厂：默认 mock；只有显式配置才进入真实 adapter override。**route handlers 不感知 adapter 细节**，只依赖 interface；client component 不得 import repository runtime。

## 8. 外部 provider adapter

每类 provider（map / LLM / billing / weather / email …）：

- interface 定义在 `packages/api-client/src/providers/`（或对应位置）。
- noop/mock 实现优先，安全默认（失败降级用返回值状态表达，不抛未分类异常）。
- 真实 provider 接线属后续切片，不接真实 key 直到该切片明确完成。
- **adapter 结果不得包含可直接覆盖 core 决策的字段**（最终产物结构、顺序、关键集合）。
