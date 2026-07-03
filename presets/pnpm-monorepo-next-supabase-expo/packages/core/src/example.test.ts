import { describe, expect, it } from "vitest";
import type { VersionedArtifact } from "./types";

// 这个测试只是证明 vitest 链路通。真正开始开发时删掉它，换成领域规则的测试。
describe("skeleton sanity check", () => {
  it("versioned artifact keeps previousVersionId when revising", () => {
    const v1: VersionedArtifact = {
      id: "a1",
      versionId: "v1",
      version: 1,
      createdAt: "2026-01-01T00:00:00.000Z",
    };
    const v2: VersionedArtifact = {
      id: v1.id,
      versionId: "v2",
      previousVersionId: v1.versionId,
      version: v1.version + 1,
      createdAt: "2026-01-02T00:00:00.000Z",
    };

    expect(v2.previousVersionId).toBe(v1.versionId);
    expect(v2.version).toBe(2);
  });
});
