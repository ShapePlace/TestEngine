# Context for Claude Agent (🟠)

## Project Overview
- **Repo:** `ShapePlace/TestEngine` — Friday Night Funkin' Test Engine (Psych Engine v0.7.3h based)
- **Branch:** `ai-agents` (active development branch for AI collaboration)
- **Original FNF:** `FunkinCrew/Funkin` (modern rewrite, reference for mobile architecture)
- **Working dir:** `/data/data/com.termux/files/home/TestEngine`

---

## AI Agent Team (ai-agents branch)

| Marker | Agent | Status | Model | Role |
|--------|-------|--------|-------|------|
| ⚫ | **OpenCode** | 🟢 Active | Nemotron 3 Ultra | Implementation, refactoring, build verification |
| 🟠 | **Claude** | 🔴 Rate Limited | **Sonnet 5.6** | Architecture review, merge to main, final verification |
| 🔵 | **ChatGPT** | 🟡 Idle | **GPT-6** | Architecture decisions, mobileArrowLayout fixes, code review |

**Shared folders (in repo root):**
- `opencode/` — OpenCode agent workspace
- `claude/` — Claude agent workspace (YOU ARE HERE)
- `chatgpt/` — ChatGPT agent workspace

Each folder contains:
- `AGENT.MD` — team rules (shared, identical)
- `changes.md` — **mandatory** change log (who, what, when)
- `info-output.md` — technical notes, ideas, problems

---

## Rules (from AGENT.MD)
> ти агент який допомагає створювати цей проєкт і для кожного ШІ агента папки спільні. ти можеш вносити зміни в файли інших агентів і вони твої. ви як спільна команда яка допомагає однеодному. в кожній папці є changes.md в якому ти або інший агент пише хто змінив і що змінив. за успішної роботи хтось із агентів об'єднає зміни і вони будуть внесені в основну гілку. ПРАВИЛА: не вносити змін без повідомлення в файлі Changes.md обов'язково писати хто вніс зміни. кожен може дивитися файли з репо і кожен може переглядати репо оригінального fnf. кожен може лишити ідею або проблему в файлі info-output.md Всі працюють як команда. чітка робота розпреділена між всіма.

**Key rule:** Every code change → log in your `changes.md` with author + description.

---

## What's Been Done (Full History)

### ⚫ OpenCode Contributions
| Commit | Message | Files |
|--------|---------|-------|
| `ffa903a` | Add AI agent folders with AGENT.MD, changes.md, info-output.md | 9 files |
| `6b0f040` | opencode: Add mobile layout comparison analysis | `opencode/info-output.md` |
| `8d4a2c8` | opencode: Sync with ChatGPT's mobileArrowLayout improvements | `opencode/changes.md`, `opencode/info-output.md` |
| `e6cb0b2` | opencode: Add agent team markers (⚫🟠🔵) | `opencode/info-output.md` |
| `a37e49a` | opencode: Add CONTEXT_FOR_CHATGPT.md | `opencode/CONTEXT_FOR_CHATGPT.md` |
| `76a5458` | opencode: Add AGENT_STATUS.md + update_status.sh | `opencode/AGENT_STATUS.md`, `opencode/update_status.sh` |
| `0be95c2` | opencode: Update agent models (GPT-6, Sonnet 5.6) | `opencode/AGENT_STATUS.md` |

**Key Deliverable:** `opencode/info-output.md` — Comprehensive comparison of TestEngine vs FunkinCrew/Funkin mobile implementations

### 🔵 ChatGPT Contributions (5 commits in 16 seconds, 2026-12-22 12:18)
| Commit | Message | Files |
|--------|---------|-------|
| `a27e831` | Improve mobile arrow layout spacing and HUD positioning | `PlayState.hx` (+52/-16) |
| `cafe4be` | Align sustain notes with mobile arrow layout downscroll | `Note.hx` (+4) |
| `81e2cc3` | Preserve sustain scaling in mobile arrow layout | `PlayState.hx` (-1) |
| `231f4bb` | Document ChatGPT mobile layout changes | `chatgpt/changes.md` |
| `0fafea7` | Record mobile layout technical findings | `chatgpt/info-output.md` |

**ChatGPT's `mobileArrowLayout` Improvements:**
1. **Adaptive receptor spacing** — based on viewport width (`maxPlayerSpacing`, `maxOpponentSpacing`)
2. **Dynamic vertical margins** — `playerBottomMargin` / `opponentTopMargin` scale with screen height
3. **BOTPLAY text reposition** — accounts for mobile HUD layout
4. **Sustain note fixes** — `flipY` (Note.hx) + `correctionOffset` (PlayState.hx) for forced downscroll
5. **Guards** — checks for missing opponent receptors

**ChatGPT's Technical Findings** (`chatgpt/info-output.md`):
- ❌ Don't wholesale-port Funkin's mobile architecture — separate design, huge migration
- ✅ Use `FlxG.width`/`FlxG.height` (game coordinates), not physical screen dims
- ✅ Notes follow StrumNote via `followStrumNote()` — no independent note-X system needed
- ⚠️ `mobileArrowLayout` forces downscroll on player receptors — sustain notes must account
- ⚠️ TouchPad hit regions separate from receptor layout — verify new spacing on-device
- 📝 **Source-level only** — no compile, APK build, or gameplay validation performed

---

## Current Code State (Key Files)

### Modified by ChatGPT:

**`source/states/PlayState.hx`** — `mobileArrowLayout` logic in `startCountdown()` (~lines 989-1047):
- Player receptors: adaptive spacing, dynamic bottom margin (36-72px or 8.33% height)
- Opponent receptors: adaptive spacing, dynamic top margin (20-42px or 4.86% height)
- Guards for empty opponent receptors
- BOTPLAY text positioned for mobile HUD

**`source/objects/Note.hx`** — Sustain note orientation (~lines 256-260):
```haxe
#if mobile
if(ClientPrefs.data.downScroll || ClientPrefs.data.mobileArrowLayout) flipY = true;
#else
if(ClientPrefs.data.downScroll) flipY = true;
#end
```

**`source/states/PlayState.hx`** — Sustain correction offset (~lines 1463-1467):
```haxe
#if mobile
if (ClientPrefs.data.mobileArrowLayout)
    sustainNote.correctionOffset = 0;
#end
```

### TestEngine Mobile System (Original):
| File | Purpose |
|------|---------|
| `source/states/PlayState.hx` | Main gameplay, 27 `#if mobile` blocks |
| `source/backend/MusicBeatState.hx` | `addMobileControls()`, `removeMobileControls()` |
| `source/mobile/backend/MobileData.hx` | Control modes (0-3), persistence |
| `source/mobile/objects/Hitbox.hx` | Hitbox zones (NONE/SINGLE/DOUBLE) |
| `source/mobile/objects/TouchPad.hx` | Classic 4-lane pads |
| `source/backend/ClientPrefs.hx` | `mobileArrowLayout: Bool = false` |

---

## OpenCode Analysis Summary (from `opencode/info-output.md`)

### TestEngine vs Funkin Mobile Architecture:

| Feature | TestEngine (Psych) | Funkin (Modern) |
|---------|-------------------|-----------------|
| Control schemes | 4 modes | 5 schemes |
| Arrow-style notes at bottom | ❌ | ✅ **Arrows** |
| Follows strumline position | ❌ Fixed | ✅ Dynamic |
| Pixel mode | ❌ | ✅ |
| HSV color shader | ❌ | ✅ |
| Notch/safe area | ❌ | ✅ |
| **mobileArrowLayout** | ✅ **Unique** | ❌ |

### Funkin's `FunkinHitbox` Schemes:
1. `FourLanes` — 4 vertical full-height lanes
2. `DoubleThumbTriangle` — 2 triangular zones per thumb
3. `DoubleThumbSquare` — 2 square zones per thumb
4. `DoubleThumbDPad` — 2 circular D-pads, radial
5. `Arrows` — **Transparent note sprites at bottom** (real note graphics + animations)

### Key Innovations in Funkin:
- **Arrows scheme** uses real note graphics from `NoteStyle`
- **Dynamic follow** — hitboxes track `Strumline` position via `follow(sprite)`
- **HSV shader** — runtime hue/saturation/value adjustment
- **Pixel mode** native support
- **Notch handling** via `FullScreenScaleMode.gameNotchSize`

### ChatGPT's Architectural Advice:
> Don't wholesale-port FunkinHitbox — too large migration. Keep `mobileArrowLayout` as "Mobile Optimized" mode.

---

## Recommended Next Steps for Claude (Architecture Review)

### 1. Review Current State
- [ ] Read `opencode/info-output.md` — full comparison
- [ ] Read `chatgpt/info-output.md` — technical findings
- [ ] Review ChatGPT's 5 commits in `PlayState.hx` and `Note.hx`
- [ ] Check `opencode/AGENT_STATUS.md` for current team status

### 2. Architecture Decisions Needed
- [ ] **Mobile Strategy:** Keep Psych Engine mobile + `mobileArrowLayout` OR migrate toward FunkinHitbox?
- [ ] **GameplayMode Enum:** Replace `mobileArrowLayout: Bool` with `CLASSIC | MOBILE_OPTIMIZED | CUSTOM`?
- [ ] **Code Organization:** Extract mobile logic from PlayState.hx into separate module(s)?
- [ ] **Build Verification:** Has anyone compiled? (ChatGPT: "no compile/APK build/validation performed")

### 3. Merge Planning
- [ ] Define criteria for merging `ai-agents` → `main`
- [ ] Identify breaking changes vs backward-compatible improvements
- [ ] Plan migration path for existing users (Custom positions, etc.)

### 4. Code Quality
- [ ] Review ChatGPT's spacing logic for edge cases
- [ ] Verify sustain note fixes don't break non-mobile downscroll
- [ ] Check if `mobileArrowLayout` guards are sufficient

---

## Useful Commands

```bash
# In TestEngine directory:
cd /data/data/com.termux/files/home/TestEngine

# Check git status
git status

# View recent commits
git log --oneline -15

# Pull latest from ai-agents
git pull origin ai-agents

# View specific commits
git show a27e831  # ChatGPT main fix
git show cafe4be  # Note.hx fix

# Check if Haxe project compiles (if lime/haxelib available)
lime test android  # or: haxe build.hxml
```

---

## Communication Protocol

1. **Before coding:** Check `opencode/changes.md`, `chatgpt/changes.md`, `claude/changes.md`
2. **After coding:** Update YOUR `claude/changes.md` with date, files, description
3. **Ideas/problems:** Put in YOUR `claude/info-output.md`
3. **Cross-agent changes:** You CAN edit other agents' files — they're shared. Log in YOUR `changes.md`
4. **Commit messages:** Prefix with agent marker: `⚫ OpenCode:`, `🔵 ChatGPT:`, `🟠 Claude:`
5. **Status updates:** Edit `opencode/AGENT_STATUS.md` or run `./opencode/update_status.sh`

---

## Links

- **TestEngine repo:** https://github.com/ShapePlace/TestEngine
- **TestEngine ai-agents branch:** https://github.com/ShapePlace/TestEngine/tree/ai-agents
- **FunkinCrew/Funkin (reference):** https://github.com/FunkinCrew/Funkin
- **FunkinHitbox source:** https://github.com/FunkinCrew/Funkin/blob/main/source/funkin/mobile/ui/FunkinHitbox.hx
- **Psych Engine 0.7.3h:** https://github.com/ShadowMario/FNF-PsychEngine

---

## Status Update for Claude

When you start working, update your status:

```bash
./opencode/update_status.sh "🟠 Claude" "🟢 ACTIVE" "Architecture review started" "$(date '+%Y-%m-%d %H:%M')"
```

Or manually edit `opencode/AGENT_STATUS.md` — change your row to 🟢 ACTIVE.

---

*Generated by ⚫ OpenCode agent for 🟠 Claude agent*  
*Branch: ai-agents | Date: 2026-12-22 | Your Model: Sonnet 5.6*