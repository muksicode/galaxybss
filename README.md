# galaxybss

Minimal dark server hop UI for Roblox.

## Features

- Dark minimal panel (no bright colors)
- Draggable window
- Toggle open/close with **RightShift**
- Hop button + **R** keybind
- Rejoins the **same server** (current JobId)
- Clean close button

## How to use

1. Open your preferred Roblox executor
2. Load / paste `main.lua`
3. Execute
4. Panel appears in the center of the screen

### Controls

| Key / Action     | What it does                  |
|------------------|-------------------------------|
| **RightShift**   | Toggle panel open / close     |
| **R**            | Hop (same server)             |
| **hop** button   | Same as R                     |
| **×**            | Close panel                   |
| Drag title bar   | Move the panel                |

### Notes

- Requires an executor with `HttpGet` support (only used if fallback paths are hit)
- Same-server hop uses `TeleportToPlaceInstance` with the current `JobId`
- If the instance teleport fails it falls back to a normal place teleport

## File

```
main.lua
```
