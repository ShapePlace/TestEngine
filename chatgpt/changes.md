# Changes Log - ChatGPT agent

## 2026-12-22
- Updated `source/states/PlayState.hx` mobileArrowLayout positioning: player/opponent receptor spacing now adapts to the available game viewport width, vertical margins adapt to viewport height, and opponent positioning is guarded when no opponent receptors exist.
- Moved BOTPLAY text above the time bar when mobileArrowLayout is active, matching the mobile HUD placement.
- Updated sustain-note orientation and correction offset for mobileArrowLayout so sustain visuals follow the forced downscroll receptor layout.
- No APK build or runtime test was performed; changes require device validation.

## 2026-12-22 (agent status review)
- Reviewed the latest `ai-agents` branch head (`0be95c2`) and the OpenCode, Claude, and ChatGPT agent workspaces.
- Updated `opencode/AGENT_STATUS.md`: marked ChatGPT active for this session, refreshed the last recorded OpenCode activity from the latest commit, and labeled Claude's rate-limit state as last reported rather than live-verified.
- No source code, APK build, or runtime test was involved.
