// packages/ui —— 共享设计 token 和可复用 UI primitives。
// 按 docs/02-DESIGN/UI-SPEC.md 定义 token，再在此导出组件。

/**
 * 预留示例：最简单的 token 占位。
 * 真正开始时替换为按 UI-SPEC 定义的真实 token。
 */
export const TOKENS = {
  spacing: {
    base: 4,
    sm: 8,
    md: 16,
    lg: 24,
  },
} as const;
