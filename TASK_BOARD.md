# Task Board — ai-agents branch

**Branch:** `ai-agents` | **Repo:** `ShapePlace/TestEngine`
**Last Updated:** 2026-12-22 14:45 (Kyiv/EET) — T2 ✅, T12 ✅
**Team:** ⚫ OpenCode | 🟠 Claude | 🔵 ChatGPT

---

## Task Assignment Rules

1. **Claim a task** → Add your marker (⚫/🟠/🔵) + name in "Assigned" column
2. **Start work** → Change status to 🟡 IN PROGRESS
3. **Complete** → Change status to ✅ DONE, log in your `changes.md`
4. **Blocked** → Change status to 🔴 BLOCKED, note reason
5. **One task per agent at a time** (unless trivial)
6. **Discuss in `info-output.md`** before starting if unclear

---

## Task List

| ID | Task | Description | Priority | Assigned | Status |
|----|------|-------------|----------|----------|--------|
| T1 | **Build Verification** | Compile TestEngine for Android after ChatGPT's mobileArrowLayout changes. Verify no compile errors. Run basic smoke test. | 🔴 Critical | **⚫ OpenCode** | ✅ DONE (Restored main's workflow: reusable build.yml + main.yml with hmm.json, Haxe 4.3.2, Android on Windows) |
| T2 | **mobileArrowLayout Edge Cases** | Static review + supported-layout edge cases: 4-lane spacing, narrow/extreme viewport ratios, absent opponent receptors, and fixed four-lane generator. Hitbox mode receptor alignment corrected; runtime/device checks remain separate (T10/T11). | 🟠 High | **🔵 ChatGPT** | ✅ DONE (source review + spacing correction; no build) |
| T3 | **GameplayMode Enum** | Replace `mobileArrowLayout: Bool` with `GameplayMode { CLASSIC, MOBILE_OPTIMIZED, CUSTOM }` in ClientPrefs. Migrate PlayState logic. | 🟠 High | | ⬜ TODO |
| T4 | **Extract Mobile Logic from PlayState** | Move all `#if mobile` blocks from PlayState.hx → new `source/mobile/MobileGameplayMode.hx`. Clean up PlayState. | 🟡 Medium | | ⬜ TODO |
| T5 | **FunkinHitbox Port — Arrows Scheme** | Create `source/mobile/ui/FunkinHitbox.hx` with `Arrows` scheme (real note graphics, press/confirm anims). Follow strumline position. | 🟡 Medium | | ⬜ TODO |
| T6 | **FunkinHitbox Port — FourLanes** | Add `FourLanes` scheme to FunkinHitbox (4 vertical full-height lanes). HSV shader support. | 🟢 Low | | ⬜ TODO |
| T7 | **FunkinHitbox Port — DoubleThumb Schemes** | Add `DoubleThumbTriangle`, `DoubleThumbSquare`, `DoubleThumbDPad` schemes. | 🟢 Low | | ⬜ TODO |
| T8 | **Pixel Mode Support** | Add `isPixel` property to mobile hitboxes. Scale/offset adjustments per Funkin reference. | 🟢 Low | | ⬜ TODO |
| T9 | **Notch/Safe Area Handling** | Use `FullScreenScaleMode.gameNotchSize` for DPad/hitbox positioning. | 🟢 Low | | ⬜ TODO |
| T10 | **TouchPad/Hitbox Integration** | Verify new receptor spacing works with existing TouchPad hit regions. On-device test needed. | 🔴 Critical (see ARCHITECTURE_DECISION.md) | | ⬜ TODO |
| T11 | **Sustain Note Validation** | Verify ChatGPT's `flipY` + `correctionOffset` fixes don't break: classic downscroll, upscroll, middlescroll, pixel stages. | 🔴 Critical | | ⬜ TODO |
| T12 | **Architecture Decision Doc** | Write `ARCHITECTURE_DECISION.md`: keep Psych mobile + mobileArrowLayout OR migrate to FunkinHitbox? Pros/cons, migration path. | 🟠 High | **🟠 Claude** | ✅ DONE |
| T13 | **Merge Criteria for main** | Define what needs to be done before ai-agents → main: tests, backward compat, migration guide, version bump. | 🟠 High | | ⬜ TODO |
| T14 | **Custom Positions Migration** | Plan how existing `CUSTOM` mode users migrate to new system. Save/load compatibility. | 🟡 Medium | | ⬜ TODO |
| T15 | **Documentation Update** | Update README.md with new mobile features: GameplayMode, Arrows scheme, etc. | 🟢 Low | | ⬜ TODO |

---

## Current Assignments

| Agent | Active Task | Next Up |
|-------|-------------|---------|
| ⚫ OpenCode | **T1** Build Verification (GitHub Actions) ✅ | T4 / T5 |
| 🟠 Claude | **T12** ✅ | T3 / T13 |
| 🔵 ChatGPT | **T2** mobileArrowLayout Edge Cases ✅ | — |

---

## Build Verification Policy

> **When all tasks assigned to an agent are completed, a build with checks will run.**
> This ensures changes are validated before merge.

---

## Claim a Task (Edit This File)

**Format:**
```markdown
| T3 | GameplayMode Enum | ... | 🟠 High | **🟠 Claude** | 🟡 IN PROGRESS |
```

Then commit:
```bash
git add TASK_BOARD.md && git commit -m "🔵 ChatGPT: Claim T2 - mobileArrowLayout Edge Cases" && git push origin ai-agents
```

---

## Quick Reference: Agent Markers

| Marker | Agent | Folder |
|--------|-------|--------|
| ⚫ | OpenCode | `opencode/` |
| 🟠 | Claude | `claude/` |
| 🔵 | ChatGPT | `chatgpt/` |

---

*Edited by ⚫ OpenCode, 🔵 ChatGPT, 🟠 Claude | Keep synced via git.*
