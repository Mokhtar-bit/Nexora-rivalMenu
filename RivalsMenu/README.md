# RivalsMenu

A complete, from-scratch Rivals (Roblox FPS) cheat menu built with clean, modular, typed Luau.

## Features

### Aim
- **Aimbot** — Camera-based aim assist with smoothing (exponential), FOV, target selection (closest to crosshair / distance / lowest HP / threat), wall check, team/alive checks
- **Silent Aim** — Two modes: Remote (fires `ReplicatedStorage.Remotes.Attack` with target) or MouseHook (hooks `Mouse.__index` for Hit/Target/UnitRay). Separate FOV, hit chance, wall check
- **Triggerbot** — Crosshair-proximity or FOV-gated, configurable hold/release delay, burst count, wall check

### Visuals
- **ESP** — Drawing API only (no BillboardGuis). Box, name, distance, health bar, health text, skeleton, head dot, held weapon. Team check, alive check, distance cap, throttled ~60Hz, pooled drawings
- **Chams** — Highlight-based (Fill + Outline), team check, visible-only toggle
- **Hitbox Expander** — Scales Head/HumanoidRootPart/Body parts, CanCollide = false, restores on toggle-off/unload

### Movement
- **WalkSpeed** — Custom speed with original value restore
- **JumpPower** — Custom jump power with restore
- **Fly** — CFrame-based, WASD + Space/Ctrl, configurable speed
- **Noclip** — Walk through walls

### Weapon
- **No Recoil / No Spread / Rapid Fire / Infinite Ammo / Auto Reload** — Placeholders (require game-specific verification)
- **Auto Parry** — Katana timing-based (WIP, requires verified parry window/remote)
- **Skin Changer / Unlock All** — Placeholders

### Misc
- **FPS Boost** — Disables shadows, particles, reduces quality
- **Case Farm** — Placeholder
- **Anti-AFK** — Prevents idle kick

### Config System
- JSON persistence with schema validation
- Named profiles (save/load/delete)
- Auto-save on UI changes
- WindUI Flag-based config for UI elements

## Installation

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_REPO/RivalsMenu/main/main.lua"))()
```

## Usage

1. Execute the loadstring in your executor (Solara, Delta, Wave, etc.)
2. Press **RightShift** to toggle the menu
3. Navigate tabs: **Aim**, **Visuals**, **Movement**, **Misc**, **Config**
4. Toggle features — changes apply immediately and persist to config
5. Use **Config** tab to manage profiles, save/load, or unload

## Verification Required

**Before use, verify these in-game (private server):**

| Item | Status | Location |
|------|--------|----------|
| `ReplicatedStorage.Remotes.Attack` path & args | ❌ UNVERIFIED | `Data/GameData.lua` |
| Ballistics type (hitscan vs projectile) | ❌ UNVERIFIED | `Data/GameData.lua` |
| Bullet velocity per weapon | ❌ UNVERIFIED | `Data/GameData.lua` |
| Mouse aim source (Camera.CFrame vs Mouse.Hit) | ❌ UNVERIFIED | `Features/SilentAim.lua` |
| Katana parry window & remote | ❌ UNVERIFIED | `Data/GameData.lua` |
| Anti-cheat checks | ❌ UNVERIFIED | `Data/GameData.lua` |
| Hitbox part names | ❌ UNVERIFIED | `Data/GameData.lua` |

All unverified values are marked with `-- VERIFY` comments in `Data/GameData.lua`. Update them after testing.

## Architecture

```
RivalsMenu/
├── main.lua              # Entry point, loads all modules, exposes Unload()
├── Core/
│   ├── Bootstrap.lua     # Executor capability detection
│   ├── State.lua         # Single source of truth (Flags + Runtime)
│   ├── Services.lua      # cloneref'd services, LocalPlayer with retry
│   ├── Connections.lua   # Tracked connection registry
│   ├── Config.lua        # JSON persistence, profiles, schema validation
│   ├── Keybind.lua       # InputBegan/Ended handler, per-feature binds
│   └── Theme.lua         # Colors, fonts, sizes
├── Features/
│   ├── Aimbot.lua        # Camera aim assist (Exunys math)
│   ├── SilentAim.lua     # Remote/MouseHook silent aim
│   ├── Triggerbot.lua    # Crosshair-proximity auto-fire
│   ├── ESP.lua           # Drawing API ESP (pooled, throttled)
│   ├── Chams.lua         # Highlight-based chams
│   ├── Hitbox.lua        # Hitbox expander with restore
│   ├── Movement.lua      # WalkSpeed, JumpPower, Fly, Noclip
│   ├── Misc.lua          # FPS Boost, Case Farm, Anti-AFK
│   └── Weapon.lua        # Weapon mods (placeholders)
├── UI/
│   ├── Window.lua        # WindUI window creation
│   ├── Pages.lua         # Main tabs (Aim, Visuals, Movement, Misc, Config)
│   └── Tabs.lua          # All controls bound to State.Flags
├── Util/
│   ├── Log.lua           # [RV] prefixed logging
│   ├── Math.lua          # Exunys math (smoothing, prediction, FOV, wall check)
│   ├── Draw.lua          # Drawing pool/acquire/release
│   ├── Table.lua         # Table utilities
│   └── Cleanup.lua       # Centralized cleanup tracker
├── Data/
│   ├── GameData.lua      # Rivals-specific data (ALL -- VERIFY)
│   └── Defaults.lua      # Default config values
└── CREDITS.md            # Full attribution
```

## Credits

| Repository | Author | Adapted |
|------------|--------|---------|
| [SilentAimRivalsScript](https://github.com/notslux/SilentAimRivalsScript) | notslux | Attack remote pattern, ESP structure |
| [RSA-Roblox](https://github.com/Yizziii/RSA-Roblox) | Yizziii | Multi-file architecture, controller support |
| [RivalsScript](https://github.com/emris1/RivalsScript) | emris1 | GUI scaffolding concepts |
| [Aimbot-V3](https://github.com/Exunys/Aimbot-V3) | Exunys | **Core math**: FOV, target selection, wall check, smoothing, triggerbot, tracer |
| [WindUI](https://github.com/Footagesus/WindUI) | Footagesus | Complete UI library |

See [CREDITS.md](CREDITS.md) for full details.

## License

MIT License for original code. Third-party code retains original licenses (CC0-1.0 for Exunys, MIT for WindUI).

## Disclaimer

For educational purposes only. Use at your own risk. Roblox exploiting violates Roblox ToS.