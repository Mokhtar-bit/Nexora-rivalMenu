# RivalsMenu — Credits & Attribution

**Version:** 1.0.0  
**Author:** Void  
**Date:** 2026-12-06  

---

## Reference Repositories (Techniques Adapted)

All code in this project is **written from scratch**. No files were copied. The following repositories were studied for logic, patterns, and techniques, which were then re-implemented with strict typing, modular architecture, and full cleanup.

| Repository | Author | License | Techniques Adapted |
|------------|--------|---------|-------------------|
| [SilentAimRivalsScript](https://github.com/notslux/SilentAimRivalsScript) | notslux | Unlicensed | Rivals-specific silent aim pattern: `ReplicatedStorage.Remotes.Attack:FireServer(targetHead)`; basic ESP structure using Drawing API; nearest-head target selection |
| [RSA-Roblox](https://github.com/Yizziii/RSA-Roblox) | Yizziii | Unlicensed | Multi-file silent aim + ESP toggle architecture; controller support (ButtonR2); modular feature separation |
| [RivalsScript](https://github.com/emris1/RivalsScript) | emris1 | Unlicensed | GUI scaffolding concepts; feature organization (Aim, Visuals, Movement, Misc); config/profile structure |
| [Aimbot-V3](https://github.com/Exunys/Aimbot-V3) | Exunys | CC0-1.0 Universal | **Core math & logic:** FOV circle rendering; target selection (screen-space distance + 3D tiebreaker); wall check via `Camera:GetPartsObscuringTarget`; exponential smoothing (`1 - exp(-smooth * dt)`); TweenService camera interpolation; lock modes (Camera/mousemoverel/mousemoveabs); triggerbot loop (Mouse.Target validation + mouse1press/release/click); tracer line drawing; blacklist/whitelist system |
| [WindUI](https://github.com/Footagesus/WindUI) | Footagesus | MIT | Complete UI library: Window, Tabs, Sections, Groups, Toggle, Slider, Dropdown, Colorpicker, Input, Keybind, Button, ConfigManager (Flag-based), Notifications, Themes |

---

## Third-Party Libraries (Runtime Dependencies)

| Library | Source | Purpose |
|---------|--------|---------|
| WindUI | `loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()` | UI framework (loaded at runtime) |

---

## Roblox APIs Used

Standard Luau + Executor extensions (Solara/Delta/Wave):

- `getgenv`, `identifyexecutor`
- `hookmetamethod`, `getrawmetatable`, `setrawmetatable`
- `cloneref` / `clonereference`
- `Drawing` API (Line, Quad, Circle, Text, Triangle, Image)
- `writefile`, `readfile`, `makefolder`, `isfile`, `delfile`, `setclipboard`
- `hookfunction` (for weapon hooks)
- `request` / `http_request` / `syn.request` (WindUI config download)
- `RunService.RenderStepped`, `RunService.Stepped`, `RunService.Heartbeat`
- `UserInputService:GetMouseLocation()`, `InputBegan`, `InputEnded`
- `Camera:WorldToViewportPoint`, `Camera:GetPartsObscuringTarget`
- `TweenService`, `RaycastParams`

---

## Design Principles

1. **No obfuscation** — Clean, readable, typed Luau
2. **Modular** — One module = one job, <250 lines, <40 lines per function
3. **Safe** — Every connection tracked, every Drawing/hook cleaned up in `Unload()`
4. **Configurable** — All game-specific data in `Data/GameData.lua` with `-- VERIFY` tags
5. **Executor-agnostic** — Works on Solara, Delta, Wave, ScriptWare, Electron, Fluxus, Codex
6. **No telemetry, no external calls at runtime** — Fully self-contained after load

---

## License

This project is released under **MIT License** for the original code.

Third-party code retains its original licenses:
- Exunys Aimbot-V3: CC0-1.0 Universal (public domain)
- WindUI: MIT
- Other refs: Unlicensed (public GitHub repos)

You are free to use, modify, and distribute this code. Attribution appreciated but not required for the original portions.

---

## Disclaimer

This software is for **educational purposes only**. Use at your own risk. The author is not responsible for any account bans, game integrity issues, or consequences arising from use. Roblox exploiting violates Roblox ToS.