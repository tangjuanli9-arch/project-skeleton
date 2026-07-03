// 共享类型契约。
// 下面是推荐遵循的版本化产物模式（见 ARCHITECTURE.template.md「版本化模式」）。
// 按项目需要替换 / 扩展。

/**
 * 用户可见的生成产物必须实现版本化。
 * 不得在无 previousVersionId 的情况下原地覆盖。
 */
export interface VersionedArtifact {
  id: string;
  versionId: string;
  previousVersionId?: string;
  version: number;
  /** 创建时间（ISO 字符串） */
  createdAt: string;
}

/**
 * AI 输出校验结果（若项目含 AI seam）。
 * 服务端必须拒绝 status !== "ok" 的 AI 输出。
 */
export type AiGuardrailStatus = "ok" | "rejected_structure_changed" | "rejected_unknown_field";

export interface AiGuardrailResult {
  status: AiGuardrailStatus;
  reason?: string;
}
