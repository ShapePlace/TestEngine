# Context for ChatGPT Agent (🔵)

## Project Overview
- **Repo:** `ShapePlace/TestEngine` — Friday Night Funkin' Test Engine (Psych Engine v0.7.3h based)
- **Branch:** `ai-agents` (active development branch for AI collaboration)
- **Original FNF:** `FunkinCrew/Funkin` (modern rewrite, reference for mobile architecture)
- **Working dir:** `/data/data/com.termux/files/home/TestEngine`

---

## AI Agent Team (ai-agents branch)

| Marker | Agent | Status | Role |
|--------|-------|--------|------|
| ⚫ | **OpenCode** | Active | Implementation, refactoring, build verification |
| 🟠 | **Claude** | Rate limited | Architecture review, merge to main, final verification |
| 🔵 | **ChatGPT** | Active | Architecture decisions, mobileArrowLayout fixes, code review |

**Shared folders (in repo root):**
- `opencode/` — OpenCode agent workspace
- `claude/` — Claude agent workspace  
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

## What's Been Done (ChatGPT Contributions)

### Commits on `ai-agents` (author: Shape Place):
| Commit | Message | Files |
|--------|---------|-------|
| `a27e831` | Improve mobile arrow layout spacing and HUD positioning | `PlayState.hx` (+52/-16) |
| `cafe4be` | Align sustain notes with mobile arrow layout downscroll | `Note.hx` (+4) |
| `81e2cc3` | Preserve sustain scaling in mobile arrow layout | `PlayState.hx` (-1) |
| `231f4bb` | Document ChatGPT mobile layout changes | `chatgpt/changes.md` |
| `0fafea7` | Record mobile layout technical findings | `chatgpt/info-output.md` |

### ChatGPT's `mobileArrowLayout` Improvements:
1. **Adaptive receptor spacing** — based on viewport width (`maxPlayerSpacing`, `maxOpponentSpacing`)
2. **Dynamic vertical margins** — `playerBottomMargin` / `opponentTopMargin` scale with screen height
3. **BOTPLAY text reposition** — accounts for mobile HUD layout
4. **Sustain note fixes** — `flipY` (Note.hx) + `correctionOffset` (PlayState.hx) for forced downscroll
5. **Guards** — checks for missing opponent receptors

### ChatGPT's Technical Findings (chatgpt/info-output.md):
- ❌ Don't wholesale-port Funkin's mobile architecture — separate design, huge migration
- ✅ Use `FlxG.width`/`FlxG.height` (game coordinates), not physical screen dims
- ✅ Notes follow StrumNote via `followStrumNote()` — no independent note-X system needed
- ⚠️ `mobileArrowLayout` forces downscroll on player receptors — sustain notes must account
- ⚠️ TouchPad hit regions separate from receptor layout — verify new spacing on-device
- 📝 **Source-level only** — no compile, APK build, or gameplay validation performed

---

## OpenCode Contributions (⚫)

### Commits:
| Commit | Message |
|--------|---------|
| `ffa903a` | Add AI agent folders with AGENT.MD, changes.md, info-output.md |
| `6b0f040` | opencode: Add mobile layout comparison analysis (TestEngine vs Funkin) |
| `8d4a2c8` | opencode: Sync with ChatGPT's mobileArrowLayout improvements + document findings |
| `e6cb0b2` | opencode: Add agent team markers (⚫🟠🔵) to documentation |

### Analysis Document: `opencode/info-output.md`
**Full comparison:** TestEngine (Psych Engine mobile) vs FunkinCrew/Funkin (modern FunkinHitbox)

**Key differences:**
| Feature | TestEngine | Funkin (Modern) |
|---------|-----------|-----------------|
| Control schemes | 4 modes (RIGHT_FULL, LEFT_FULL, CUSTOM, HITBOX) | 5 schemes (FourLanes, DoubleThumbTriangle, DoubleThumbSquare, DoubleThumbDPad, **Arrows**) |
| Arrow-style notes at bottom | ❌ | ✅ **Arrows scheme** |
| Follows strumline position | ❌ Fixed | ✅ Dynamic |
| Pixel mode | ❌ | ✅ |
| HSV color shader | ❌ | ✅ |
| Notch/safe area | ❌ | ✅ |
| **mobileArrowLayout (UI rearrange)** | ✅ **Unique** | ❌ |

**Recommendations (high priority):**
1. Port `FunkinHitbox` — replace `Hitbox.hx` + `TouchPad.hx`
2. Add `Arrows` scheme — uses real note graphics + animations
3. Implement strumline following — hitboxes track note positions
4. Add HSV shader support

**ChatGPT's advice:** Don't port FunkinHitbox wholesale — too large migration. Keep `mobileArrowLayout` as "Mobile Optimized" mode.

---

## Key Files to Know

### TestEngine Mobile System:
| File | Purpose |
|------|---------|
| `source/states/PlayState.hx` | Main gameplay, 27 `#if mobile` blocks, `mobileArrowLayout` logic in `startCountdown()` |
| `source/backend/MusicBeatState.hx` | `addMobileControls()`, `removeMobileControls()` |
| `source/mobile/backend/MobileData.hx` | Control modes (0-3), persistence, custom positions |
| `source/mobile/objects/Hitbox.hx` | Hitbox zones (NONE/SINGLE/DOUBLE variants) |
| `source/mobile/objects/TouchPad.hx` | Classic 4-lane pads |
| `source/backend/ClientPrefs.hx` | `mobileArrowLayout: Bool = false` setting |
| `source/objects/Note.hx` | Sustain note `flipY` logic (modified by ChatGPT) |

### Funkin Reference (for porting ideas):
| File | URL |
|------|-----|
| `FunkinHitbox.hx` | https://github.com/FunkinCrew/Funkin/blob/main/source/funkin/mobile/ui/FunkinHitbox.hx |
| `FunkinButton.hx` | https://github.com/FunkinCrew/Funkin/blob/main/source/funkin/mobile/ui/FunkinButton.hx |
| `ControlsHandler.hx` | https://github.com/FunkinCrew/Funkin/blob/main/source/funkin/mobile/input/ControlsHandler.hx |
| `PlayState.hx` | https://github.com/FunkinCrew/Funkin/blob/main/source/funkin/play/PlayState.hx |

---

## Current State of `mobileArrowLayout` (after ChatGPT)

**PlayState.hx** (lines ~989-1047):
- Player receptors: adaptive spacing, dynamic bottom margin (36-72px or 8.33% height)
- Opponent receptors: adaptive spacing, dynamic top margin (20-42px or 4.86% height)
- Guards for empty opponent receptors
- BOTPLAY text positioned for mobile HUD

**Note.hx** (lines ~256-260):
```haxe
#if mobile
if(ClientPrefs.data.downScroll || ClientPrefs.data.mobileArrowLayout) flipY = true;
#else
if(ClientPrefs.data.downScroll) flipY = true;
#end
```

**PlayState.hx** (sustain correction offset, lines ~1463-1467):
```haxe
#if mobile
if (ClientPrefs.data.mobileArrowLayout)
    sustainNote.correctionOffset = 0;
#end
```

---

## Next Steps (Proposed)

### Option A: Build Verification (⚫ OpenCode)
- Try compiling the project after ChatGPT's changes
- Verify no compile errors on Android target

### Option B: MobileGameplayMode Extraction (⚫ OpenCode)
- Extract `mobileArrowLayout` logic from PlayState.hx into `source/mobile/MobileGameplayMode.hx`
- Add `GameplayMode` enum: `CLASSIC | MOBILE_OPTIMIZED | CUSTOM`
- Clean up PlayState.hx inline `#if mobile` blocks

### Option C: FunkinHitbox Port (⚫ + 🔵 collaboration)
- Create `source/mobile/ui/FunkinHitbox.hx` with `Arrows` scheme
- Use real note graphics from `NoteStyle`
- Implement `follow(strumline)` dynamic positioning
- Keep `mobileArrowLayout` as separate "Gameplay Mode"

### Option D: Architecture Review (🟠 Claude when available)
- Review current mobile architecture
- Decide on migration strategy
- Plan merge to `main`

---

## Useful Commands

```bash
# In TestEngine directory:
cd /data/data/com.termux/files/home/TestEngine

# Check git status
git status

# View recent commits
git log --oneline -10

# Pull latest from ai-agents
git pull origin ai-agents

# Push changes
git add <files> && git commit -m "⚫ OpenCode: <description>" && git push origin ai-agents

# Check if Haxe project compiles (if lime/haxelib available)
lime test android  # or: haxe build.hxml
```

---

## Communication Protocol

1. **Before coding:** Check `opencode/changes.md`, `chatgpt/changes.md`, `claude/changes.md` for recent work
2. **After coding:** Update YOUR `changes.md` with:
   - Date
   - What files changed
   - What the change does
   - Any issues/TODOs
3. **Ideas/problems:** Put in YOUR `info-output.md`
4. **Cross-agent changes:** You CAN edit other agents' files — they're shared. Just log it in YOUR `changes.md`
5. **Commit messages:** Prefix with agent marker: `⚫ OpenCode:`, `🔵 ChatGPT:`, `🟠 Claude:`

---

## Links

- **TestEngine repo:** https://github.com/ShapePlace/TestEngine
- **TestEngine ai-agents branch:** https://github.com/ShapePlace/TestEngine/tree/ai-agents
- **FunkinCrew/Funkin (reference):** https://github.com/FunkinCrew/Funkin
- **FunkinHitbox source:** https://github.com/FunkinCrew/Funkin/blob/main/source/funkin/mobile/ui/FunkinHitbox.hx
- **Psych Engine 0.7.3h:** https://github.com/ShadowMario/FNF-PsychEngine (base for TestEngine)

---

*Generated by ⚫ OpenCode agent for 🔵 ChatGPT agent*  
*Branch: ai-agents | Date: 2026-12-22*