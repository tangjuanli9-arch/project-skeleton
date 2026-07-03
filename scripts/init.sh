#!/usr/bin/env bash
# 项目骨架脚手架脚本
#
# 交互式问几个问题，apply 预设，处理 *.template.md 改名，最后统一替换 {{...}} 占位符。
#
# 顺序很重要：先 apply 预设（把预设文件复制到根）、再改名模板、最后做一次全局占位符替换，
# 这样核心层和预设层里的 {{...}} 都能被替换到。
#
# 用法：
#   ./scripts/init.sh                        # 交互模式
#   ./scripts/init.sh --apply-preset <name>  # 跳过预设询问，直接 apply 指定预设
#
# 幂等：重复跑不会破坏已手填的内容（已存在的目标文件不会被覆盖）。

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PRESETS_DIR="$ROOT_DIR/presets"

cd "$ROOT_DIR"

# ── 颜色 ──
if [[ -t 1 ]]; then
  BOLD=$'\033[1m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; CYAN=$'\033[36m'; RESET=$'\033[0m'
else
  BOLD=""; GREEN=""; YELLOW=""; CYAN=""; RESET=""
fi

ask() {
  local prompt="$1" default="${2:-}" var
  if [[ -n "$default" ]]; then
    printf "%s%s%s [%s]: " "$BOLD" "$prompt" "$RESET" "$default" >&2
  else
    printf "%s%s%s: " "$BOLD" "$prompt" "$RESET" >&2
  fi
  read -r var
  echo "${var:-$default}"
}

confirm() {
  local prompt="$1" default="${2:-n}"
  printf "%s%s%s [y/N]: " "$BOLD" "$prompt" "$RESET"
  read -r ans
  ans="${ans:-$default}"
  [[ "$ans" =~ ^[Yy] ]]
}

echo "${CYAN}=== 项目骨架脚手架 ===${RESET}"
echo ""

# ── 1. 收集参数 ──
PROJECT_NAME="$(ask "项目展示名（PROJECT_NAME）")"
DEFAULT_SLUG="$(echo "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | tr -cd '[:alnum:]-')"
PROJECT_SLUG="$(ask "npm scope / repo slug（PROJECT_SLUG，短横线小写）" "$DEFAULT_SLUG")"
PROJECT_MISSION="$(ask "一句话使命（PROJECT_MISSION）")"
PRIMARY_DOC_LANGUAGE="$(ask "文档语言（PRIMARY_DOC_LANGUAGE）" "中文")"
YEAR="$(date +%Y)"
MONTH="$(date +%m)"
DAY="$(date +%d)"

if [[ $# -ge 2 && "$1" == "--apply-preset" ]]; then
  APPLY_PRESET="$2"
else
  echo ""
  echo "可用预设："
  if [[ -d "$PRESETS_DIR" ]]; then
    ls -1 "$PRESETS_DIR" | sed 's/^/  - /'
  fi
  echo ""
  APPLY_PRESET="$(ask "要 apply 哪个预设？（留空跳过）")"
fi

echo ""
echo "${CYAN}=== 确认 ===${RESET}"
echo "  PROJECT_NAME:          $PROJECT_NAME"
echo "  PROJECT_SLUG:          $PROJECT_SLUG"
echo "  PROJECT_MISSION:       $PROJECT_MISSION"
echo "  PRIMARY_DOC_LANGUAGE:  $PRIMARY_DOC_LANGUAGE"
echo "  YEAR:                  $YEAR-$MONTH-$DAY"
echo "  APPLY_PRESET:          ${APPLY_PRESET:-（跳过）}"
echo ""
if ! confirm "确认开始？默认 n（输入 y 继续）" "n"; then
  echo "已取消。"; exit 0
fi

# ── 2. apply 预设（先复制，占位符稍后统一替换）──
apply_preset() {
  local preset="$1"
  local src="$PRESETS_DIR/$preset"
  local manifest="$src/manifest.json"

  if [[ ! -d "$src" ]]; then
    echo "${YELLOW}预设不存在：$preset${RESET}"; return 1
  fi
  if [[ ! -f "$manifest" ]]; then
    echo "${YELLOW}预设缺 manifest.json：$preset${RESET}"; return 1
  fi
  if ! command -v node >/dev/null 2>&1; then
    echo "${YELLOW}未找到 node，无法解析 manifest.json，跳过 apply。${RESET}"; return 1
  fi

  echo ""
  echo "${CYAN}apply 预设 $preset...${RESET}"
  node -e '
    const fs = require("fs");
    const path = require("path");
    const root = process.argv[1];
    const presetDir = process.argv[2];
    const manifest = JSON.parse(fs.readFileSync(path.join(presetDir, "manifest.json"), "utf8"));
    const entries = Array.isArray(manifest.copy) ? manifest.copy : [];
    let applied = 0, skipped = 0;
    const copyIfNew = (src, dst) => {
      if (fs.existsSync(dst)) { skipped++; return false; }
      fs.mkdirSync(path.dirname(dst), { recursive: true });
      fs.copyFileSync(src, dst);
      return true;
    };
    for (const [from, to] of entries) {
      const src = path.join(presetDir, from);
      const dst = path.join(root, to);
      if (!fs.existsSync(src)) { console.log("  WARN missing in preset: " + from); continue; }
      const stat = fs.statSync(src);
      if (stat.isDirectory()) {
        const walk = (s, d) => {
          fs.mkdirSync(d, { recursive: true });
          for (const name of fs.readdirSync(s)) {
            const ss = path.join(s, name), ds = path.join(d, name);
            if (fs.statSync(ss).isDirectory()) walk(ss, ds);
            else if (copyIfNew(ss, ds)) { applied++; console.log("  + " + path.relative(root, ds)); }
          }
        };
        walk(src, dst);
      } else {
        if (copyIfNew(src, dst)) { applied++; console.log("  + " + to); }
      }
    }
    console.log(`\n  applied ${applied}, skipped ${skipped} existing`);
  ' "$ROOT_DIR" "$src"
}

if [[ -n "${APPLY_PRESET:-}" ]]; then
  apply_preset "$APPLY_PRESET" || true
fi

# ── 3. *.template.md 去后缀（不覆盖已存在文件）──
echo ""
echo "${CYAN}处理 *.template.md 改名...${RESET}"
find . -name "*.template.md" \
  -not -path "./.git/*" -not -path "*/node_modules/*" \
  -not -path "./presets/*" 2>/dev/null | \
while IFS= read -r t; do
  target="${t%.template.md}.md"
  if [[ -e "$target" ]]; then
    echo "  跳过 $t（$target 已存在）"
  else
    mv "$t" "$target"
    echo "  $t → $target"
  fi
done

# ── 4. 统一替换占位符（核心层 + 已复制的预设文件；不动 presets/ 源目录）──
echo ""
echo "${CYAN}替换 {{...}} 占位符...${RESET}"
grep -rlE "{{[A-Z_]+}}" \
  --include="*.md" --include="*.json" --include="*.yml" --include="*.yaml" \
  --include="*.mjs" --include="*.js" --include="*.cjs" \
  --include="*.ts" --include="*.tsx" --include="*.sh" \
  --include=".env.example" --include=".gitignore" --include=".nvmrc" \
  --include="*.sql" --include="LICENSE" \
  --exclude="README.md" \
  --exclude-dir=".git" --exclude-dir="node_modules" --exclude-dir=".pnpm-store" \
  --exclude-dir="presets" \
  . 2>/dev/null | \
while IFS= read -r f; do
  sed -i.bak \
    -e "s|{{PROJECT_NAME}}|${PROJECT_NAME}|g" \
    -e "s|{{PROJECT_SLUG}}|${PROJECT_SLUG}|g" \
    -e "s|{{PROJECT_MISSION}}|${PROJECT_MISSION}|g" \
    -e "s|{{PRIMARY_DOC_LANGUAGE}}|${PRIMARY_DOC_LANGUAGE}|g" \
    -e "s|{{YEAR}}|${YEAR}|g" \
    -e "s|{{MONTH}}|${MONTH}|g" \
    -e "s|{{DAY}}|${DAY}|g" \
    "$f"
  rm -f "${f}.bak"
  echo "  替换 $f"
done

# ── 5. 建立 CLAUDE.md 软链 ──
echo ""
echo "${CYAN}建立 CLAUDE.md -> AGENTS.md 软链...${RESET}"
if [[ -e CLAUDE.md || -L CLAUDE.md ]]; then
  echo "  CLAUDE.md 已存在，跳过"
else
  ln -s AGENTS.md CLAUDE.md
  echo "  CLAUDE.md → AGENTS.md"
fi

# ── 6. 可选清理 ──
if [[ -n "${APPLY_PRESET:-}" ]]; then
  echo ""
  if confirm "是否删除 presets/ 和 scripts/init.sh？（保留可作参考）" "n"; then
    rm -rf "$PRESETS_DIR"
    rm -f "$SCRIPT_DIR/init.sh"
    echo "${GREEN}已删除 presets/ 和 scripts/init.sh${RESET}"
  fi
fi

# ── 7. 完成 ──
echo ""
echo "${GREEN}=== 完成 ===${RESET}"
echo ""
echo "下一步："
echo "  1. 检查残留占位符：grep -rnE \"{{[A-Z_]+}}\" . --exclude-dir=.git --exclude-dir=presets"
echo "  2. 编辑 docs/01-PRODUCT/CHARTER.md 填项目使命、MVP 范围、非目标"
echo "  3. 编辑 docs/01-PRODUCT/PRD.md 填功能需求"
if [[ -n "${APPLY_PRESET:-}" ]]; then
  echo "  4. pnpm install && pnpm typecheck && pnpm test && pnpm build"
fi
echo "  5. git init（若尚未）并做首个 commit"
