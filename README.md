# galaxybss

Minimal dark server hop UI for Roblox.

## Features

- Dark minimal panel (no bright colors)
- Draggable window
- Toggle open/close with **RightShift**
- Mode switch: **same** server or **random** server
- One-click hop button
- Clean close button

## How to use

### Loadstring (recommended)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/muksicode/galaxybss/main/main.lua"))()
```

Paste into your executor and run.

### Manual

1. Open your preferred Roblox executor
2. Load / paste `main.lua`
3. Execute
4. Panel appears in the center of the screen

### Controls

| Key / Action     | What it does                  |
|------------------|-------------------------------|
| **RightShift**   | Toggle panel open / close     |
| **same**         | Hop mode → rejoin current server |
| **random**       | Hop mode → random public server  |
| **hop** button   | Execute hop with selected mode |
| **×**            | Close panel                   |
| Drag title bar   | Move the panel                |

### Notes

- Random mode needs an executor with `HttpGet`
- Same mode uses `TeleportToPlaceInstance` with current `JobId`
- Random mode prefers lower-population servers

## File

```
main.lua
```
