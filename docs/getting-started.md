---
title: Getting started
nav_order: 2
---

# Getting started

## Add it to your addon

Add the library to your TOC and guard against it being missing:

```text
## Dependencies: blazon
```

```lua
local BZ = Blazon          -- nil when the addon is not installed
if BZ and BZ.Box then
  -- Box, Text, Button, Panel and Window exist when the addon is installed
end
```

The library's global is `Blazon`. It also sets the short global `BZ` as an alias, but only when no other addon has already defined `BZ`, and it never overwrites one. `BZ` is a common name, so in your own code prefer `local BZ = Blazon`: it is short, works whether or not the global alias exists, and cannot collide.

The pure parts work without the client, so you can unit-test your own class strings: `BZ.Parser.Parse("p-4 hover:bg-slate-700")` returns `{ base, variants, unknown }`.

## Widgets

| Function | Creates |
| --- | --- |
| `BZ.Box(parent, classes)` | A styled frame |
| `BZ.Text(parent, classes, text)` | A styled font string |
| `BZ.Button(parent, classes, { text = "OK" })` | A button with hover, pressed, disabled and selected (`LockHighlight`) states |
| `BZ.Panel(parent, classes)` | A flat dark box; extra classes override the defaults |
| `BZ.Window({ name, title, width, height })` | A movable window with a title bar, close button and Escape-to-close |

Every widget has `:SetClasses(newClasses)`. Boxes with a `flex` class lay out the children you give them with `box:Add(child)`.

## Customising the theme

Like `theme.extend` in `tailwind.config.js`, `Blazon.Theme.Extend` adds colours, spacing steps, radii and font sizes to the built-in ones, or overrides them:

```lua
Blazon.Theme.Extend({
  colors = {
    brand = { DEFAULT = "#1e293b", light = "#334155" }, -- brand, brand-light
    ["slate-800"] = "#101820",                          -- overrides a built-in colour
  },
  spacing = { gutter = "1.5rem", ["18"] = "4.5rem" },   -- p-gutter, w-18, gap-gutter ...
  borderRadius = { card = "6px", DEFAULT = 3 },         -- rounded-card; DEFAULT is plain "rounded"
  fontSize = { hero = "3rem" },                         -- text-hero
})
-- then: "bg-brand text-brand-light/50 p-gutter rounded-card"
```

- Call it before you create frames. It clears the parser cache, but frames that are already styled keep their look.
- One global theme: the last call wins on a name clash. With `Config.STRICT = true`, a name that an earlier call already defined is reported in chat.
- Colours are hex (`#rgb`, `#rrggbb`, with alpha too) or `rgb()`/`rgba()`. Spacing, radius and font size take a number (pixels) or a `px`/`rem` string; no negative values and no `em`. Names use letters, digits, `.` and `-` only.
- A spacing step works everywhere a spacing step does: padding, margin, width, height, size, min/max, gap, `space-*`, insets and `translate-*`. `auto` and `full` are reserved.
- A font size name cannot be `left`, `center`, `right`, start with `shadow-`, or be a colour name (`text-<name>` would be ambiguous), and the other way round.
- Nested tables work as in Tailwind: `DEFAULT` gives the bare name, other keys are joined with `-`. A partial family such as `slate = { ["800"] = "..." }` changes only that shade.
- Invalid input raises an error that names the key, and nothing is applied.

## The demo window

Set `DEMO = true` in `Config.lua` and use `/bzdemo` in game. It is a kitchen-sink window with eleven pages (colours, buttons and states, layout, flex, text, position and layers, contrast, sizes, variants, icons, atlases); each sample shows the classes it is built from. `/bzdemo text` opens a page directly. The demo is off by default.

`scripts/publish-local` replaces the installed `Config.lua` with the repository copy, so it resets `DEMO` to `false`. Publish with `--demo` (`-Demo` in PowerShell) to set `DEMO = true` in the installed copy only, then `/reload`; otherwise set it by hand in the installed `AddOns/blazon/Config.lua`. If `/bzdemo` does nothing, this is the cause.

## Contrast warnings

With `Config.STRICT = true`, unknown class names and text/background pairs below WCAG AA (4.5:1, or 3:1 from 24px) are reported once in chat. Translucent colours are not judged.

## What differs from Tailwind

- No cascade, inheritance or stylesheet: a class string resolves to a plain style table per widget.
- Text uses the fonts the client provides and Blazon ships no assets, so `font-bold`, `italic` and `tracking-*` cannot work. They are reported as "valid Tailwind, not supported on WoW" rather than as unknown classes.
- `rounded-*` is drawn as stepped corners (capped at 8px, not smooth).
- WoW additions: `z-[high]` (frame strata), `align-top/middle/bottom`, `font-[file]` for client fonts.

The full list is in [Tailwind coverage](TAILWIND.md).
