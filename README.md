# cc-tweaked aesthetic scripts

Purely aesthetic monitor animations for CC:Tweaked (Minecraft). Designed for large Advanced Monitors at text scale 0.5.

## Files

| File | Description |
|---|---|
| `rice.lua` | Main launcher — pick any mode from the terminal |
| `matrix-rain.lua` | Proper falling character columns, Matrix-style |
| `binary-rain.lua` | Falling 0s and 1s, cyan/blue cyberpunk theme |
| `pipes.lua` | Colorful growing pipes, pipes.sh style |
| `cava-bars.lua` | Animated audio visualizer bars with gradient |
| `sl-train.lua` | ASCII steam locomotive crossing the screen |
| `starfield.lua` | Stars flying outward from center, warp speed |

## Setup

1. Place an **Advanced Monitor** next to the computer (any size, bigger = better)
2. Download a script with `pastebin get <ID> <filename>`
3. Run it: `rice` or any individual file

## Usage

### All modes in one (recommended)
```
rice
```
Pick modes 1–6 from the terminal. Monitor switches instantly.

### Run a single animation directly
```
matrix-rain
binary-rain
pipes
cava-bars
sl-train
starfield
```

Press **Ctrl+T** to stop any animation.

## Notes

- Requires **Advanced Monitor** (regular monitors don't support colors)
- Larger monitors look better — minimum recommended: 3×2 monitor blocks
- Text scale is set to `0.5` automatically for maximum resolution
