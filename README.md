<p align="center"><img src="docs/assets/images/logo.png" alt="Blazon logo" width="200"></p>

# Blazon

Utility-class styling, in the style of [Tailwind CSS](https://tailwindcss.com/), for World of Warcraft: Forever (`Interface: 16001`) addons. Style frames with utility classes instead of hand-written `SetBackdrop`, `SetPoint` and colour code:

```lua
local BZ = Blazon   -- the global is Blazon; BZ is a short alias (see below)

local box = BZ.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
local btn = BZ.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
local label = BZ.Text(box, "text-sm text-amber-400", "Hello")
local list = BZ.Scroll(box, "w-64 h-32 bg-slate-900 border border-slate-600")  -- rows go in list.content
list:SetContentHeight(300)
local icon = BZ.Icon(box, "w-9 h-9 bg-slate-900 border-2 border-item-epic", { texture = "Interface\\Icons\\INV_Misc_QuestionMark" })

local row = BZ.Box(UIParent, "flex gap-2 p-2 justify-between items-center w-64")
row:Add(BZ.Button(row, "w-16 h-6 bg-slate-700", { text = "A" }))
row:Add(BZ.Button(row, "w-16 h-6 bg-slate-700", { text = "B" }))
```

The class names, the spacing scale (4px per unit), the colour palette and the `hover:`, `focus:`, `active:` and `disabled:` variants (also stacked) follow Tailwind, so what you know from the web carries over. It has no user interface of its own: it is a library other addons depend on.

Status: early work in progress, checked in the Forever client with the demo window. See [`docs/TAILWIND.md`](docs/TAILWIND.md) for what is covered compared with Tailwind, and [`docs/CLASSES.md`](docs/CLASSES.md) for the supported classes.

## Using it from your addon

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

## Demo

Set `DEMO = true` in `Config.lua` and use `/bzdemo` in game: a kitchen-sink window with eleven pages (colours, buttons and states, layout, flex, text, position and layers, contrast, sizes, variants, icons, atlases). Each sample shows the classes it is built from. `/bzdemo text` opens a page directly. The demo is off by default and is not registered otherwise.

`scripts/publish-local` replaces the installed `Config.lua` with the repository copy, so it resets `DEMO` to `false`. Publish with `--demo` (`-Demo` in PowerShell) to set `DEMO = true` in the installed copy only, then `/reload`; otherwise set it by hand in the installed `AddOns/blazon/Config.lua`. If `/bzdemo` does nothing, this is the cause.

## Contrast warnings

With `Config.STRICT = true`, unknown class names and text/background pairs below WCAG AA (4.5:1, or 3:1 from 24px) are reported once in chat. Translucent colours are not judged.

## What differs from Tailwind

- No cascade, inheritance or stylesheet: a class string resolves to a plain style table per widget.
- Text uses the fonts the client provides and Blazon ships no assets, so `font-bold`, `italic` and `tracking-*` cannot work. They are reported as "valid Tailwind, not supported on WoW" rather than as unknown classes.
- `rounded-*` is drawn as stepped corners (capped at 8px, not smooth).
- WoW additions: `z-[high]` (frame strata), `align-top/middle/bottom`, `font-[file]` for client fonts.

The full coverage list is in [`docs/TAILWIND.md`](docs/TAILWIND.md).

## Design

- Pure Lua core (no WoW API), tested outside the client.
- A thin WoW adapter (`Apply`) applies resolved styles to frames, textures and backdrops. It uses `BackdropTemplate` when available and a texture fallback otherwise, and defers changes to protected frames until combat ends.
- Standalone dependency addon with the global `Blazon`. No LibStub, no SavedVariables.
- No feature flags: a library that can be switched off only limits its consumers. `Config` holds constants and development aids (`DEMO`, `STRICT`) only.

## Docs

| Doc | Content |
| --- | --- |
| [`docs/TAILWIND.md`](docs/TAILWIND.md) | Coverage compared with Tailwind CSS, differences, planned features |
| [`docs/CLASSES.md`](docs/CLASSES.md) | Supported utility classes and variants |
| [`docs/GLOSSARY.md`](docs/GLOSSARY.md) | Terms |
| [`docs/RELEASE.md`](docs/RELEASE.md) | How to release (dry-run, tag, GitHub Release, CurseForge webhook) |
| [`CHANGELOG.md`](CHANGELOG.md) | Changes |

The `docs/` folder is also a Jekyll site (just-the-docs theme) for GitHub Pages. Preview it locally with `cd docs && bundle install && bundle exec jekyll serve`.

## Development

```bash
lua tests/test_tokens.lua
lua tests/test_parser.lua
lua tests/test_style.lua
lua tests/test_apply.lua      # uses a fake frame API (tests/fakes.lua)
lua tests/test_layout.lua
lua tests/test_widgets.lua
lua tests/test_presets.lua
lua tests/test_toc.lua        # loads the addon as the TOC lists it
# ...and the other tests/test_*.lua files (values, position, case, contrast, demo)
./scripts/publish-local.sh      # runs the tests, copies the addon into Forever's AddOns folder
```

`scripts/publish-local.ps1` is the PowerShell version. Copy `scripts/forever-addons.path.example` to `scripts/forever-addons.path` if your Forever folder is not found automatically.

## Credits

The colour palette and naming follow [Tailwind CSS](https://github.com/tailwindlabs/tailwindcss) (MIT, Copyright (c) Tailwind Labs, Inc.). Blazon is an independent project and is not affiliated with Tailwind Labs.

## License

MIT, see [`LICENSE`](LICENSE).
