#!/usr/bin/env node
// 通用 RLS 静态校验脚本（无依赖，Node ESM）。
//
// 用途：在没有真实 Supabase/Postgres 的环境下，对 supabase/migrations/*.sql 做可重复的
// 静态校验：每张声明的表是否 enable row level security，关键 owner-private / append-only
// 表是否有对应 policy 和触发器。真实 runtime 行为仍需本地 `supabase db reset` + smoke test。
//
// 配置：supabase/rls-config.json
//   {
//     "requiredRlsTables": ["profiles", "documents", ...],
//     "ownerPrivateTables": ["documents"],         // 期望有 <table>_owner_all 或类似 policy
//     "appendOnlyTables": ["audit_log"],            // 期望 owner-read policy + append-only trigger
//     "denyByDefaultTables": ["internal_configs", ...]  // 期望 RLS on 且无 client policy
//   }
//
// 运行：node scripts/verify-supabase-rls.mjs
// 退出码：0 全过（或无 migration 时友好跳过）；1 有失败。

import { readFileSync, readdirSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const migDir = join(root, "supabase", "migrations");
const cfgPath = join(root, "supabase", "rls-config.json");

// 无 migration 时友好跳过（骨架状态）
if (!existsSync(migDir)) {
  console.log("SKIP - no supabase/migrations dir (skeleton state)");
  process.exit(0);
}
const files = readdirSync(migDir).filter((f) => f.endsWith(".sql")).sort();
if (files.length === 0) {
  console.log("SKIP - no *.sql migrations yet (skeleton state)");
  process.exit(0);
}

const combined = files.map((f) => readFileSync(join(migDir, f), "utf8")).join("\n");

// 读配置（缺失则用空默认）
let cfg = { requiredRlsTables: [], ownerPrivateTables: [], appendOnlyTables: [], denyByDefaultTables: [] };
if (existsSync(cfgPath)) {
  try {
    const parsed = JSON.parse(readFileSync(cfgPath, "utf8"));
    cfg = { ...cfg, ...parsed };
  } catch (e) {
    console.log(`FAIL - invalid supabase/rls-config.json: ${e.message}`);
    process.exit(1);
  }
}

// ── 解析 ──
const rlsEnabled = new Set(
  [...combined.matchAll(/alter table public\.(\w+)\s+enable row level security/g)].map((m) => m[1])
);

const created = new Map();
for (const m of combined.matchAll(/create policy\s+"([^"]+)"\s+on\s+public\.(\w+)([\s\S]*?);/g)) {
  created.set(`${m[2]}::${m[1]}`, m[3].toLowerCase());
}
const dropped = new Set(
  [...combined.matchAll(/drop policy if exists\s+"([^"]+)"\s+on\s+public\.(\w+)/g)].map(
    (m) => `${m[2]}::${m[1]}`
  )
);
const net = new Map([...created].filter(([k]) => !dropped.has(k)));
const netByTable = (t) => [...net.keys()].filter((k) => k.startsWith(`${t}::`)).map((k) => k.split("::")[1]);

const triggers = new Set([...combined.matchAll(/create trigger\s+(\w+)/g)].map((m) => m[1]));

// ── 断言 ──
let failed = 0;
const ok = (name, cond, detail = "") => {
  console.log((cond ? "PASS" : "FAIL") + " - " + name + (cond ? "" : " :: " + detail));
  if (!cond) failed++;
};

// 1) requiredRlsTables 全部 enable RLS
if (cfg.requiredRlsTables.length > 0) {
  ok("RLS enabled on all required tables",
    cfg.requiredRlsTables.every((t) => rlsEnabled.has(t)),
    "missing " + cfg.requiredRlsTables.filter((t) => !rlsEnabled.has(t)).join(","));
}

// 2) owner-private 表至少有一个 owner policy
for (const t of cfg.ownerPrivateTables) {
  const hasOwner = netByTable(t).some((n) => /owner/.test(n));
  ok(`owner-private: ${t} has owner policy`, hasOwner, "policies=" + JSON.stringify(netByTable(t)));
}

// 3) append-only 表：owner-read policy + 无客户端写 policy + append-only trigger
for (const t of cfg.appendOnlyTables) {
  const hasOwnerRead = netByTable(t).some((n) => /owner.*read|read.*owner/.test(n));
  ok(`append-only: ${t} has owner-read policy`, hasOwnerRead, "policies=" + JSON.stringify(netByTable(t)));
  const noClientWrite = !netByTable(t).some((n) => /insert|update|delete|write|all/.test(n));
  ok(`append-only: ${t} has no client write policy`, noClientWrite, "policies=" + JSON.stringify(netByTable(t)));
  const triggerName = `${t}_append_only`;
  ok(`append-only: ${t} has append-only trigger`, triggers.has(triggerName), `expected trigger ${triggerName}`);
}

// 4) deny-by-default 表：RLS on 且无任何 client policy
for (const t of cfg.denyByDefaultTables) {
  ok(`deny-by-default: ${t} (RLS on, 0 client policy)`,
    rlsEnabled.has(t) && netByTable(t).length === 0,
    "policies=" + JSON.stringify(netByTable(t)));
}

console.log(
  `\n${failed === 0 ? "RLS STATIC VERIFICATION PASSED" : failed + " CHECK(S) FAILED"} ` +
  `(files: ${files.length}, net policies: ${net.size}, rls tables: ${rlsEnabled.size})`
);
process.exit(failed === 0 ? 0 : 1);
