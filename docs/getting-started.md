---
title: Getting started
nav_order: 2
---

# Getting started

## Add it to your addon

Add the library to your TOC and guard against it being missing:

```text
## Dependencies: tailwind-lua
```

```lua
local TW = TailwindLUA          -- nil when the addon is not installed
if TW and TW.Box then
  -- Box, Text, Button, Panel and Window exist when Config.ENABLED is true
end
```

The library's global is `TailwindLUA`. It also sets the short global `TW` as an alias, but only when no other addon has already defined `TW`, and it never overwrites one. `TW` is a common name, so in your own code prefer `local TW = TailwindLUA`: it is short, works whether or not the global alias exists, and cannot collide.

The pure parts work without the client, so you can unit-test your own class strings: `TW.Parser.Parse("p-4 hover:bg-slate-700")` returns `{ base, variants, unknown }`.

## Widgets

| Function | Creates |
| --- | --- |
| `TW.Box(parent, classes)` | A styled frame |
| `TW.Text(parent, classes, text)` | A styled font string |
| `TW.Button(parent, classes, { text = "OK" })` | A button with hover, pressed, disabled and selected (`LockHighlight`) states |
| `TW.Panel(parent, classes)` | A flat dark box; extra classes override the defaults |
| `TW.Window({ name, title, width, height })` | A movable window with a title bar, close button and Escape-to-close |

Every widget has `:SetClasses(newClasses)`. Boxes with a `flex` class lay out the children you give them with `box:Add(child)`.

## The demo window

Set `DEMO = true` in `Config.lua` and use `/twdemo` in game. It is a kitchen-sink window with six pages (colours, buttons and states, layout, text, position and layers, contrast); each sample shows the classes it is built from. `/twdemo text` opens a page directly. The demo is off by default.

## Contrast warnings

With `Config.STRICT = true`, unknown class names and text/background pairs below WCAG AA (4.5:1, or 3:1 from 24px) are reported once in chat. Translucent colours are not judged.

## What differs from Tailwind

- No cascade, inheritance or stylesheet: a class string resolves to a plain style table per widget.
- Text uses the fonts the client provides and TailwindLUA ships no assets, so `font-bold`, `italic` and `tracking-*` cannot work. They are reported as "valid Tailwind, not supported on WoW" rather than as unknown classes.
- `rounded-*` is parsed but not drawn yet; margins, `flex-1` and fractional sizes are not implemented.
- WoW additions: `z-[high]` (frame strata), `align-top/middle/bottom`, `font-[file]` for client fonts.

The full list is in [Tailwind coverage](TAILWIND.md).
