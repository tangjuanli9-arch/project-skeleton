// packages/api-client —— 跨端共用 typed client + repository interface。
// 定义 interface + DTO，提供 mock 与真实 adapter 两类实现（见 ARCHITECTURE「Repository adapter 选择策略」）。

/**
 * Repository adapter 缺失时统一抛出，便于上层降级。
 */
export class AdapterUnavailableError extends Error {
  readonly code = "adapter_unavailable" as const;
  constructor(message = "adapter not configured") {
    super(message);
    this.name = "AdapterUnavailableError";
  }
}

/**
 * 未实现的写能力统一抛出，提示该路径仍走 mock。
 */
export class NotImplementedError extends Error {
  readonly code = "not_implemented" as const;
  constructor(message = "method not implemented yet") {
    super(message);
    this.name = "NotImplementedError";
  }
}
