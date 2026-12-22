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
- `opponentStrums.length == 0` is guarded in the layout block. The countdown's later Lua default-position loops also iterate by actual group length, so they do not index a fixed four entries.
- Touch controls use separate hit regions; visual receptor spacing alone does not establish that touch hit targets line up.

### Current validation status
- Source-level inspection only. No compiler, APK build, emulator, or physical-device gameplay test has been run.
- Next review step: inspect MobileScaleMode's supported game dimensions and TouchPad/Hitbox geometry, then decide whether the formulas need a minimal guard or whether the remaining risks are test-only.

## 2026-12-22 14:35: T2 — extended static review findings

### MobileScaleMode and viewport bounds
- `source/mobile/backend/MobileScaleMode.hx` does not define an explicit minimum game width or height. With wide-screen mode enabled it delegates sizing to `BaseScaleMode`; with wide-screen mode disabled it preserves the current FlxG aspect ratio while fitting the supplied Width/Height. The inspected class alone does not establish a smallest supported viewport, so the narrow/short-screen formulas cannot be declared safe for every device from source inspection alone.
- No new scale clamp was added: a correct minimum needs to be based on the actual supported game-size policy, not an invented device threshold.

### Touch controls
- `Hitbox` builds four full-height columns, each approximately one quarter of `FlxG.width`; SINGLE/DOUBLE modes reduce the note columns to three quarters of the height and reserve the remaining quarter for extra actions.
- `TouchPad` loads button positions from `MobileData` JSON layouts. The JSON positions are explicit coordinates, and `createButton()` applies a fixed sprite scale of 0.243; these controls are not repositioned from the receptor group.
- TouchPad and Hitbox map their buttons to the same NOTE_LEFT/NOTE_DOWN/NOTE_UP/NOTE_RIGHT input IDs, but that only confirms input mapping, not spatial alignment with the relocated receptors.
- This confirms that actual touch-region alignment remains a separate device-validation item (T10), rather than a reason to change T2's receptor formulas without measurements.

### Empty opponent group and script access
- The mobile layout block checks `opponentStrums.length > 0` before averaging centers, resizing, and positioning. The subsequent default Lua X/Y publication loops over the actual group length, so an empty group is safe in those two paths.
- `strumPlayAnim(isDad, id, time)` accesses `opponentStrums.members[id]` before its null check. An invalid Lua-supplied index is a separate bounds-validation candidate; no source evidence shows that the normal opponent-strums preference empties the group, because generation still creates four receptors and hides them with alpha.
- No code change was justified by this static review. Keep any invalid Lua index handling as a separate targeted fix if script API validation identifies a real failure.

### T2 conclusion
- The supported four-lane layout and empty-opponent layout guards have been statically reviewed. No additional formula change is justified without a defined minimum viewport or runtime evidence.
- T2 can be marked complete as a source-level review. Device touch alignment belongs to T10; sustain behavior checks belong to T11; compile/build and smoke checks remain in the project's later validation phase.
- No compile, APK build, emulator, or physical-device gameplay test was run.


## 2026-12-22 14:38: T2 — Hitbox lane-alignment correction

The earlier 14:35 conclusion that no formula change was justified is superseded by the additional cross-review against `ARCHITECTURE_DECISION.md` from 🟠 Claude.

### Confirmed mismatch
- `MobileControls.initControler()` maps `MobileData.mode == 3` to `Hitbox`; `MobileData.mode` defaults to 3 when no saved mode exists.
- `Hitbox` creates four equal-width input columns using `FlxG.width / 4`.
- The prior `mobileArrowLayout` spacing (`Note.swagWidth * 1.55`) centered receptors near the middle of the screen, not at the centers of those input columns. For a 1280-wide game viewport, the prior centers were approximately 380, 553, 727, 900 while Hitbox column centers are 160, 480, 800, 1120.
- This is a real source-level input/visual alignment mismatch for Hitbox mode, not merely an on-device uncertainty.

### Implemented correction
- In `PlayState.startCountdown()`, detect Hitbox mode using `mobile.backend.MobileData.mode == 3`.
- In Hitbox mode, set player receptor spacing to `FlxG.width / 4`, which places the four receptor centers at the centers of the four touch columns.
- To preserve the existing 92% group-width budget without compressing the lane spacing, cap each enlarged player receptor's width at 17% of `FlxG.width` in Hitbox mode. The four-lane group width is then at most `0.75 * FlxG.width + 0.17 * FlxG.width = 0.92 * FlxG.width`.
- Other mobile control modes (RIGHT_FULL, LEFT_FULL, CUSTOM) retain the previous receptor spacing; their TouchPad coordinates require separate validation.

### Remaining validation
- This is a source-level geometry correction only. It has not been compiled or tested on a device.
- T10 remains necessary to verify touch interaction on the actual Android target and across the TouchPad modes.
- The minimum viewport policy remains unspecified by `MobileScaleMode`; the proportional Hitbox receptor-width cap avoids the identified horizontal overflow within the 92% layout budget, but vertical placement still needs runtime validation on short viewports.
