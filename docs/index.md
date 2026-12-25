---
title: Home
layout: home
nav_order: 1
---

# TailwindLUA

[Tailwind CSS](https://tailwindcss.com/) for World of Warcraft: Forever (`Interface: 16001`) addons. Style frames with utility classes instead of hand-written `SetBackdrop`, `SetPoint` and colour code:

```lua
local TW = TailwindLUA   -- the global is TailwindLUA; TW is a short alias

local box = TW.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
local btn = TW.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
local label = TW.Text(box, "text-sm text-amber-400", "Hello")

local row = TW.Box(UIParent, "flex gap-2 p-2 justify-between items-center w-64")
row:Add(TW.Button(row, "w-16 h-6 bg-slate-700", { text = "A" }))
row:Add(TW.Button(row, "w-16 h-6 bg-slate-700", { text = "B" }))
```

The class names, the spacing scale (4px per unit), the colour palette and the `hover:`/`disabled:` variants follow Tailwind, so what you know from the web carries over. The library has no user interface of its own: it is a dependency other addons use.

- [Getting started](getting-started.md): add it to your addon, the demo window, contrast warnings.
- [Supported classes](CLASSES.md): every class and variant.
- [Tailwind coverage](TAILWIND.md): what is covered, what differs, what is planned.
- [Glossary](GLOSSARY.md) and the [text API research](research/text-api.md).
