# Supabase RLS Policies

每张业务表的 RLS 策略说明和生成 SQL 参考放这里。

## 推荐组织

每张表一个文件：`<table-name>.md`，包含：

- 访问类别（owner-private / public-read / operator-private / append-only + owner-read）。
- 策略名、SQL 片段、为什么这么定。
- 哪些角色可以读/写。

## 四类访问边界（来自 ARCHITECTURE.template.md「RLS 访问类别约定」）

- **owner-private**：仅行 owner（`auth.uid()`）可读/写。版本表仅 select/insert。
- **public-read**：匿名可读但仅审核/发布态，写入仅 service role。
- **operator-private**：RLS enabled 且无 client policy = deny-by-default，仅 service role / 后端 adapter。
- **append-only + owner-read**：账本类。UPDATE/DELETE 由触发器拒绝。

## 校验

登记到 `supabase/rls-config.json` 后，CI 会静态校验 RLS 启用情况和关键策略。
