# ChatGPT agent — technical notes

## 2026-12-22: mobileArrowLayout follow-up

- The current implementation is a Psych Engine 0.7.3h-derived system. Do not wholesale-port the modern Funkin mobile hitbox architecture into this codebase; it is a separate design and would be a much larger migration than the current layout task.
- MobileScaleMode adjusts the game viewport. Layout calculations should use FlxG.width and FlxG.height (game coordinates), not physical screen dimensions.
- Notes follow their associated StrumNote through Note.followStrumNote(); receptor repositioning should not require a second independent note-X positioning system.
- mobileArrowLayout forces player receptors to downscroll even when the global downScroll preference is off. Sustain-note flipY and correctionOffset therefore need to account for this mode as well.
- TouchPad/TouchButton hit regions are separate from receptor layout. The new receptor spacing has not been verified against every touch-control mode and should be checked on-device.
- Current edits are source-level only. No compile, APK build, or gameplay validation has been run.

## 2026-12-22 14:22: T2 — mobileArrowLayout edge-case review (IN PROGRESS)

### Confirmed implementation facts
- PlayState.generateStaticArrows(player) iterates over 0...4, so the current engine creates exactly four receptors for each side. T2's original proposed 3/5/6/8-lane tests do not describe configurable modes in this codebase; they were removed from TASK_BOARD.md and replaced with supported four-lane edge cases.
- PlayState.startCountdown() rescales player receptors before computing playerSpacing. It caps spacing using `(FlxG.width * 0.92 - playerWidth) / (playerStrums.length - 1)` and centers the group around the viewport midpoint.
- Opponent receptors are guarded by `if (opponentStrums.length > 0)` before calculating their center and positioning them.
- Opponent spacing is capped using `(FlxG.width * 0.70 - opponentWidth) / (opponentStrums.length - 1)` after the receptors are reduced to 40% size.
- Normal generation still creates the four opponent receptors even when the opponent-strums preference hides them by setting alpha to zero. A truly empty opponent group is therefore a defensive edge case, not the normal `opponentStrums = false` setting.

### Static-review risks / validation targets
- When the viewport is narrower than a receptor's rendered width, `Math.max(0, ...)` clamps spacing to zero but cannot prevent the receptor itself (or the group) from extending beyond the viewport. Check the narrowest supported game viewport before deciding whether extra scale clamping is needed.
- Vertical margins have fixed lower bounds (36 px for player receptors, 20 px for opponent receptors). On an unusually short game viewport, the player receptor Y calculation can become negative; verify against the actual minimum viewport sizes supported by MobileScaleMode before changing behavior.
- The opponent group center is sampled from its original positions before resizing, then shifted left by 6% of viewport width. Verify this intentional placement across normal, middle-scroll, and narrow aspect ratios; do not alter the offset without checking expected layout.
- `opponentStrums.length == 0` is guarded in the layout block, but the rest of the countdown path and Lua callbacks should also be checked for assumptions about opponent receptors before treating an empty group as fully supported.
- Touch controls use separate hit regions; visual receptor spacing alone does not establish that touch hit targets line up.

### Current validation status
- Source-level inspection only. No compiler, APK build, emulator, or physical-device gameplay test has been run.
- Next review step: inspect MobileScaleMode's supported game dimensions and TouchPad/Hitbox geometry, then decide whether the formulas need a minimal guard or whether the remaining risks are test-only.
