# PlayState.hx Mobile Layout Comparison: TestEngine vs FunkinCrew/Funkin

**Analyzed by:** opencode agent (⚫)  
**Date:** 2026-12-22  
**Branch:** ai-agents  
**TestEngine Path:** `source/states/PlayState.hx` (Psych Engine v0.7.3h based)  
**Funkin Path:** `source/funkin/play/PlayState.hx` (Modern rewrite)

---

## AI Agent Team (ai-agents branch)

| Marker | Agent | Status | Role |
|--------|-------|--------|------|
| ⚫ | **OpenCode** | Active | Implementation, refactoring, build verification |
| 🟠 | **Claude** | Rate limited | Architecture review, merge to main, final verification |
| 🔵 | **ChatGPT** | Active (committed) | Architecture decisions, mobileArrowLayout fixes, code review |

---

## Executive Summary

TestEngine uses **legacy Psych Engine mobile system** (TouchPad/Hitbox from mobile porting team), while Funkin uses a **completely rewritten modern mobile system** (FunkinHitbox with 5 control schemes).

---

## TestEngine Mobile Implementation

### Files Involved:
- `source/states/PlayState.hx` — main gameplay, mobile logic inline
- `source/backend/MusicBeatState.hx` — `addMobileControls()`, `removeMobileControls()`
- `source/mobile/backend/MobileData.hx` — control modes, persistence
- `source/mobile/objects/Hitbox.hx` — hitbox zone implementation
- `source/mobile/objects/TouchPad.hx` — classic 4-lane pads
- `source/backend/ClientPrefs.hx` — `mobileArrowLayout` setting

### Control Modes (MobileData.hx):
| Mode ID | Name | Description |
|---------|------|-------------|
| 0 | RIGHT_FULL | 4 vertical lanes on right side, full screen height |
| 1 | LEFT_FULL | 4 vertical lanes on left side, full screen height |
| 2 | CUSTOM | User-dragged positions (saved to FlxSave) |
| 3 | HITBOX | **Hitbox class** - 4 zones covering screen |

### Hitbox Class (Hitbox.hx):
Three variants based on `extraMode` (ExtraActions enum):

**NONE (default):**
- 4 full-height lanes, each ¼ screen width
- Colors: Pink, Cyan, Green, Red

**SINGLE:**
- 4 lanes at ¾ screen height (top or bottom based on `hitboxPos`)
- 1 extra button spanning full width at remaining ¼

**DOUBLE:**
- 4 lanes at ¾ screen height
- 2 extra buttons (split half-width each) at remaining ¼

### mobileArrowLayout Feature (UNIQUE TO TESTENGINE):
When `ClientPrefs.data.mobileArrowLayout = true`, **completely rearranges gameplay UI** in `startCountdown()` (lines 984-1013):

```haxe
// Player strums (bottom) - ENLARGED
strum.setGraphicSize(Std.int(strum.width * 1.1));
strum.x = FlxG.width * 0.5 + (i - 1.5) * playerSpacing - strum.width * 0.5;
strum.y = FlxG.height - strum.height - 60;
strum.downScroll = true;

// Opponent strums (top) - SHRUNKEN
strum.setGraphicSize(Std.int(strum.width * 0.4));
strum.x = opponentCenterX - FlxG.width * 0.06 + (i - 1.5) * opponentSpacing - strum.width * 0.5;
strum.y = 35;

// Opponent notes HIDDEN
if (ClientPrefs.data.mobileArrowLayout && !gottaHitNote)
    swagNote.visible = false;  // lines 1398, 1421

// HUD repositioned
timeTxt.y = FlxG.height - 44;  // line 491
healthBar at top (0.11) vs bottom (0.89)  // line 541
```

**This is a "mobile gameplay mode" optimization** - only player notes visible, larger hit targets, HUD at top.

### TouchPad (Additional):
- Separate system for "luaTouchPad" (lines 269, 3664-3773)
- Used by Lua scripts for custom touch zones
- Modes: DPadMode + ActionMode combinations

---

## FunkinCrew/Funkin Mobile Implementation (Modern)

### Files Involved:
- `source/funkin/play/PlayState.hx` — references only, delegates to FunkinHitbox
- `source/funkin/mobile/ui/FunkinHitbox.hx` — **main implementation**
- `source/funkin/mobile/ui/FunkinButton.hx` — base button class
- `source/funkin/mobile/input/ControlsHandler.hx` — input mapping
- `source/funkin/Preferences.hx` — `controlsScheme` setting

### Control Schemes (FunkinHitboxControlSchemes enum):
| Scheme | Description |
|--------|-------------|
| `FourLanes` | 4 vertical full-height lanes (like RIGHT_FULL) |
| `DoubleThumbTriangle` | 2 triangular zones per thumb (6 zones) |
| `DoubleThumbSquare` | 2 square zones per thumb (8 zones) |
| `DoubleThumbDPad` | 2 circular D-pads, radial layout (8 zones) |
| `Arrows` | **Transparent note sprites at bottom** - matches actual gameplay! |

### Key Innovations in Funkin:

**1. Arrows Scheme - Uses Real Note Graphics:**
```haxe
function createHintTransparentNote(...):FunkinHint {
    hint.frames = Paths.getSparrowAtlas(noteStyle.getStrumlineAssetPath(), ...);
    FlxAnimationUtil.addAtlasAnimations(hint, noteStyle.getStrumlineAnimationData(noteDirection));
    hint.animation.play('static', true);
    // On press: plays 'press' anim, on release: 'static'
}
```

**2. Follows Strumline Position Dynamically:**
```haxe
// In FunkinHint.update():
if (followTarget != null) {
    setSize(followTarget.width * widthMultiplier, followTarget.height * heightMultiplier);
    setPosition(followTarget.x - ..., followTarget.y - 220 - ...);
}
// Called from PlayState: hitbox.getFirstHintByDirection(dir).follow(strumline.getByDirection(dir))
```

**3. HSV Shader Color Customization:**
```haxe
hsvShader = new HSVShader();
hsvShader.hue = 1.0;
hsvShader.saturation = 1.0;
hsvShader.value = 1.0;
shader = hsvShader;
// Runtime: hint.desaturate(), hint.setHue(hue)
```

**4. Two Alpha Animation Styles:**
```haxe
INVISIBLE_TILL_PRESS => [0.3, 0.00001, 0.01]  // fade in on press
VISIBLE_TILL_PRESS => [0.4, 0.2, 0.08]        // pulse on press
```

**5. Pixel Mode Support:**
```haxe
isPixel property adjusts:
- widthMultiplier: 1.35 (both)
- heightMultiplier: 8
- xOffset: 43.265 (pixel) vs 0
- yOffset: 57.65 (pixel) vs 0
```

**6. Notch/Safe Area Handling:**
```haxe
case DoubleThumbDPad:
    x: (i == 0) ? x + FullScreenScaleMode.gameNotchSize.x : x - FullScreenScaleMode.gameNotchSize.x
```

**7. Gradient/No-Gradient Toggle:**
Per-scheme, per-hint configurable via `showGradient` parameter.

---

## Detailed Comparison Table

| Feature | TestEngine | Funkin (Modern) |
|---------|-----------|-----------------|
| **Control schemes** | 4 modes | 5 schemes |
| **Arrow-style notes at bottom** | ❌ | ✅ **Arrows scheme** |
| **Follows strumline position** | ❌ Fixed positions | ✅ Dynamic follow |
| **Pixel mode support** | ❌ | ✅ Native |
| **HSV color shader** | ❌ | ✅ Runtime hue/sat/val |
| **Alpha animation styles** | Basic tween | ✅ 2 styles (invisible/visible till press) |
| **Gradient toggle** | ❌ | ✅ Per-hint |
| **Notch/safe area** | ❌ | ✅ `FullScreenScaleMode.gameNotchSize` |
| **Custom user positions** | ✅ CUSTOM mode | ❌ (schemes only) |
| **Extra action buttons** | ✅ SINGLE/DOUBLE | ❌ Not in hitbox |
| **mobileArrowLayout (UI rearrange)** | ✅ **Unique feature** | ❌ Different approach |
| **Opponent notes hidden option** | ✅ Via mobileArrowLayout | ❌ |
| **Lua script touch pads** | ✅ Separate system | ❌ |
| **Note graphics for buttons** | ❌ Colored rects | ✅ Real note sprites + animations |
| **Press/confirm animations** | ❌ | ✅ 'press' / 'static' anims |

---

## Code Architecture Differences

### TestEngine (Monolithic):
- Mobile logic **inline in PlayState.hx** (27 `#if mobile` blocks)
- `addMobileControls()` in base `MusicBeatState`
- Tight coupling between gameplay and mobile UI
- Settings in `ClientPrefs.data` (global prefs)

### Funkin (Modular):
- **Separation of concerns**: PlayState only creates FunkinHitbox
- `FunkinHitbox` = self-contained UI component
- `ControlsHandler` = input mapping layer
- `Preferences.controlsScheme` = scheme selection
- Event-driven: `onHintDown`/`onHintUp` signals

---

## Recommendations for TestEngine

### High Priority (Modernize):
1. **Port `FunkinHitbox`** - Replace `Hitbox.hx` + `TouchPad.hx` with single modern component
2. **Add `Arrows` scheme** - Most authentic mobile feel, uses real note graphics
3. **Implement strumline following** - Hitboxes track note positions automatically
4. **Add HSV shader support** - Runtime color customization

### Medium Priority:
5. **Keep `mobileArrowLayout`** - Valuable UX feature, integrate as a "Gameplay Mode" option
6. **Add pixel mode support** - For pixel-art mods
7. **Notch/safe area handling** - Modern devices need this

### Low Priority:
8. **Gradient toggle** - Visual polish
9. **Alpha animation styles** - Feel improvement
10. **Deprecate CUSTOM mode** - Schemes cover most needs; custom positions rarely used

---

## Migration Path

```
TestEngine Current                    Target (Funkin-style)
─────────────────────────             ──────────────────────
MobileData.hx (modes)     ─────────►  Preferences.controlsScheme (enum)
Hitbox.hx (3 variants)    ─────────►  FunkinHitbox (5 schemes)
TouchPad.hx               ─────────►  (merged into FunkinHitbox)
PlayState #if mobile      ─────────►  Clean delegation to FunkinHitbox
mobileArrowLayout         ─────────►  GameplayMode enum (CLASSIC / MOBILE_OPTIMIZED)
ClientPrefs.data          ─────────►  Preferences + Save separation
```

---

## Files to Modify in TestEngine

### New Files:
- `source/mobile/ui/FunkinHitbox.hx` (port from Funkin)
- `source/mobile/ui/FunkinButton.hx` (base class)
- `source/mobile/input/ControlsHandler.hx` (input mapping)

### Modified Files:
- `source/states/PlayState.hx` - Remove inline mobile, delegate to FunkinHitbox
- `source/backend/MusicBeatState.hx` - Remove `addMobileControls()`, use new system
- `source/backend/ClientPrefs.hx` - Migrate mobile settings to Preferences
- `source/mobile/backend/MobileData.hx` - Deprecate or adapt for scheme persistence
- `Project.xml` - Add new mobile files to compilation

### Deprecated (eventually remove):
- `source/mobile/objects/Hitbox.hx`
- `source/mobile/objects/TouchPad.hx`
- `source/mobile/objects/MobileInputManager.hx` (if exists)

---

## Testing Checklist

- [ ] All 5 schemes work on Android
- [ ] All 5 schemes work on iOS
- [ ] `Arrows` scheme uses correct note graphics per NoteStyle
- [ ] Hitboxes follow strumline on scroll speed changes
- [ ] Pixel mode scales correctly
- [ ] Notch handling works on notched devices
- [ ] `mobileArrowLayout` functionality preserved as "Mobile Optimized" mode
- [ ] Lua touch pads still work (or migrated)
- [ ] Custom positions migration path for existing users
- [ ] Performance: no frame drops on low-end devices

---

## ChatGPT Agent Contributions (2026-12-22)

**Pulled from origin/ai-agents commits:** a27e831, cafe4be, 81e2cc3, 231f4bb, 0fafea7

### Improvements to `mobileArrowLayout`:

**1. Adaptive Receptor Spacing (PlayState.hx lines 989-1047):**
- Player receptor spacing now adapts to available viewport width (`maxPlayerSpacing`)
- Dynamic vertical margin: `playerBottomMargin = Math.max(36, Math.min(72, FlxG.height * 0.0833))`
- Opponent receptor spacing similarly capped (`maxOpponentSpacing`)
- Dynamic top margin: `opponentTopMargin = Math.max(20, Math.min(42, FlxG.height * 0.0486))`
- Guards added for when opponent receptors don't exist

**2. BOTPLAY Text Repositioning (PlayState.hx lines 576-581):**
- Now accounts for `mobileArrowLayout` when positioning above time bar
- `#if mobile` guard ensures mobile-specific positioning

**3. Sustain Note Orientation Fix (Note.hx lines 256-260):**
- `flipY = true` now triggered for both `downScroll` AND `mobileArrowLayout`
- Since `mobileArrowLayout` forces player receptors to downscroll

**4. Sustain Note Correction Offset Fix (PlayState.hx lines 1463-1467):**
- `correctionOffset = 0` for sustain notes when `mobileArrowLayout` active
- Removed erroneous `else` branch that broke non-pixel stages

### Technical Findings (chatgpt/info-output.md):

1. **Don't wholesale-port Funkin's mobile architecture** - separate design, much larger migration
2. **Use `FlxG.width`/`FlxG.height` (game coords)**, not physical screen dimensions
3. **Notes follow StrumNote via `followStrumNote()`** - receptor repositioning shouldn't need independent note-X system
4. **`mobileArrowLayout` forces downscroll on player receptors** - sustain `flipY` and `correctionOffset` must account for this
5. **TouchPad/TouchButton hit regions are separate from receptor layout** - new spacing needs on-device verification
6. **Source-level edits only** - no compile, APK build, or gameplay validation performed

### Commits Summary:
| Commit | Message | Files |
|--------|---------|-------|
| a27e831 | Improve mobile arrow layout spacing and HUD positioning | PlayState.hx (+52/-16) |
| cafe4be | Align sustain notes with mobile arrow layout downscroll | Note.hx (+4) |
| 81e2cc3 | Preserve sustain scaling in mobile arrow layout | PlayState.hx (-1) |
| 231f4bb | Document ChatGPT mobile layout changes | chatgpt/changes.md (+7) |
| 0fafea7 | Record mobile layout technical findings | chatgpt/info-output.md (+10) |