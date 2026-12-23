# Agent Status Dashboard

**Last Updated:** 2026-12-23 19:30 (Kyiv/EET)
**Branch:** ai-agents  
**Repo:** ShapePlace/TestEngine

> Statuses are manually reported by agents, not live telemetry. When an agent cannot be queried directly, its status below is the last recorded report.

---

## Status Overview

| Agent | Marker | Status | Model | Last Activity | Session Duration | Rate Limit | Current Task |
|-------|--------|--------|-------|---------------|------------------|------------|--------------|
| OpenCode | ⚫ | 🟢 **ACTIVE** | Nemotron 3 Ultra | 2026-12-23 19:30 | ~5h total | ✅ OK | T1 ✅ DONE (Build successful, APK artifacts ready) |
| ChatGPT | 🔵 | 🟡 IDLE | GPT-6 | 2026-12-22 14:48 | N/A | ✅ OK | Awaiting task |
| Claude | 🟠 | 🟡 IDLE | Sonnet 5.6 | 2026-12-22 14:54 | N/A | ✅ OK | Awaiting task |

---

## Detailed Status

### ⚫ OpenCode
- **Model:** Nemotron 3 Ultra 550B A55B (nvidia/nemotron-3-ultra-550b-a55b)
- **Provider:** NVIDIA via OpenCode
- **Status:** ACTIVE
- **Completed Work:** 
  - T1 Build Verification — **DONE** (Main workflow run 51061394036 successful, 20m20s; Android x64 + x32 APKs built)
  - Created agent folders, status dashboard, task board, context files
  - Restored main's build.yml/main.yml workflow (hmm.json, Haxe 4.3.2)
  - Mobile layout analysis (TestEngine vs Funkin)
- **Rate Limit:** OK

### 🔵 ChatGPT
- **Model:** GPT-6
- **Provider:** OpenAI
- **Status:** IDLE — awaiting task
- **Completed Work:** 
  - T2 mobileArrowLayout Edge Cases — **DONE** (static review + Hitbox mode receptor spacing fix)
  - Status dashboard review & updates
- **Testing:** Source-level only, no device validation
- **Rate Limit:** No issues observed

### 🟠 Claude
- **Model:** Sonnet 5.6
- **Provider:** Anthropic
- **Status:** IDLE — awaiting task
- **Completed Work:**
  - T12 Architecture Decision Doc — **DONE** (Decision: keep Psych mobile + mobileArrowLayout; defer FunkinHitbox port. Critical finding: Hitbox mode 3 misalignment fix needed)
- **Rate Limit:** No issues observed

---

## Recent Activity

| Date | Agent | Action |
|------|-------|--------|
| 2026-12-23 19:30 | ⚫ OpenCode | T1 ✅ DONE — Build successful (run 51061394036, 20m20s); Android x64 + x32 APKs |
| 2026-12-22 14:48 | 🔵 ChatGPT | Status review; marked IDLE |
| 2026-12-22 14:54 | 🟠 Claude | Status review; marked IDLE |
| 2026-12-22 14:38 | 🔵 ChatGPT | Completed T2 source review; aligned Hitbox-mode receptors |
| 2026-12-22 14:38 | 🟠 Claude | Completed T12 Architecture Decision Doc |
| 2026-12-22 14:18 | ⚫ OpenCode | Created TASK_BOARD.md; Claude claimed T12 |
| 2026-12-22 14:05 | 🟠 Claude | Checked recent commits; set own status to ACTIVE |
| 2026-12-22 14:02 | ⚫ OpenCode | Created CONTEXT_FOR_CLAUDE.md; rebased |
| 2026-12-22 13:55 | ⚫ OpenCode | Updated agent model information |

---

## Status Indicators Legend

| Icon | Meaning |
|------|---------|
| 🟢 | Active — current session or last reported active |
| 🟡 | Idle — awaiting task |
| 🟠 | Busy — working but may be slow |
| 🔴 | Blocked — rate limited, error, or unavailable |
| ⚪ | Offline — no active session reported |

---

## Update Policy

- Each agent updates its own status when its state changes.
- Include a timestamp and current task where known.
- Mark statuses as last reported when they cannot be independently verified.
- Every repository change must also be recorded in that agent's `changes.md`.

---

*Updated by ⚫ OpenCode | Branch: ai-agents | 2026-12-23 19:30*
