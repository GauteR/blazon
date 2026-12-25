<!--
  CurseForge project description for Blazon.

  How to use:
  1. Copy everything below the horizontal rule.
  2. CurseForge -> project -> Description -> Markdown mode -> paste -> Save.
  Set the project license to MIT. Do not ship this file inside the AddOns zip.
-->

---

# Blazon

Utility-class styling, in the style of [Tailwind CSS](https://tailwindcss.com/), for **World of Warcraft: Forever** addons. Style frames with classes such as `w-64 h-32 bg-slate-800 hover:bg-slate-700` instead of hand-written backdrop, anchor and colour code. Class names, the 4px spacing scale, the colour palette and the `hover:` and `disabled:` variants follow Tailwind.

# Status

Early work in progress. Blazon is a library for addon developers and has no user interface of its own: install it only if another addon asks for it. It ships no fonts or images.

# For developers

Add it to your TOC:

```text
## Dependencies: blazon
```

Then use it from Lua:

```lua
local BZ = Blazon
local box = BZ.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600")
local btn = BZ.Button(box, "w-24 h-6 bg-slate-700 hover:bg-slate-600", { text = "OK" })
```

Supported classes, differences from Tailwind and a demo window are documented on the project site and in the GitHub repository.

## Install

1. Install Blazon (usually pulled in as a dependency of another addon).
2. Restart the client or `/reload`.

## Support / source

Issues and source: the GitHub repository for this project.

Blazon is MIT licensed. Its naming and colour palette follow [Tailwind CSS](https://github.com/tailwindlabs/tailwindcss) (MIT, Copyright (c) Tailwind Labs, Inc.). It is an independent project and is not affiliated with Tailwind Labs.
