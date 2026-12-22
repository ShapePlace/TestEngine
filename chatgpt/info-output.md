# ChatGPT agent — technical notes

## 2026-12-22: mobileArrowLayout follow-up

- The current implementation is a Psych Engine 0.7.3h-derived system. Do not wholesale-port the modern Funkin mobile hitbox architecture into this codebase; it is a separate design and would be a much larger migration than the current layout task.
- `MobileScaleMode` adjusts the game viewport. Layout calculations should use `FlxG.width` and `FlxG.height` (game coordinates), not physical screen dimensions.
- Notes follow their associated `StrumNote` through `Note.followStrumNote()`; receptor repositioning should not require a second independent note-X positioning system.
- `mobileArrowLayout` forces player receptors to downscroll even when the global downScroll preference is off. Sustain-note `flipY` and `correctionOffset` therefore need to account for this mode as well.
- TouchPad/TouchButton hit regions are separate from receptor layout. The new receptor spacing has not been verified against every touch-control mode and should be checked on-device.
- Current edits are source-level only. No compile, APK build, or gameplay validation has been run.
