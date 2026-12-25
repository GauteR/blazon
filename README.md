# TailwindLUA

[Tailwind CSS](https://tailwindcss.com/) for World of Warcraft: Forever (`Interface: 16001`) addons. Style frames with utility classes instead of hand-written `SetBackdrop`, `SetPoint` and colour code:

```lua
local TW = TailwindLUA   -- the global is TailwindLUA; TW is a short alias (see below)

local box = TW.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
local btn = TW.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
local label = TW.Text(box, "text-sm text-amber-400", "Hello")

local row = TW.Box(UIParent, "flex gap-2 p-2 justify-between items-center w-64")
row:Add(TW.Button(row, "w-16 h-6 bg-slate-700", { text = "A" }))
row:Add(TW.Button(row, "w-16 h-6 bg-slate-700", { text = "B" }))
```

The class names, the spacing scale (4px per unit), the colour palette and the `hover:`/`disabled:` variants follow Tailwind, so what you know from the web carries over. It has no user interface of its own: it is a library other addons depend on.

Status: early work in progress. See [`docs/TAILWIND.md`](docs/TAILWIND.md) for what is covered compared with Tailwind, and [`docs/CLASSES.md`](docs/CLASSES.md) for the supported classes.

## Using it from your addon

Add the library to your TOC and guard against it being missing:

```text
## Dependencies: tailwindlua
```

```lua
local TW = TailwindLUA          -- nil when the addon is not installed
if TW and TW.Box then
  -- Box, Text, Button, Panel and Window exist when Config.ENABLED is true
end
```

The library's global is `TailwindLUA`. It also sets the short global `TW` as an alias, but only when no other addon has already defined `TW`, and it never overwrites one. `TW` is a common name, so in your own code prefer `local TW = TailwindLUA`: it is short, works whether or not the global alias exists, and cannot collide.

The pure parts work without the client, so you can unit-test your own class strings: `TW.Parser.Parse("p-4 hover:bg-slate-700")` returns `{ base, variants, unknown }`.

## Design

- Pure Lua core (no WoW API), tested outside the client.
- A thin WoW adapter (`Apply`) applies resolved styles to frames, textures and backdrops. It uses `BackdropTemplate` when available and a texture fallback otherwise, and defers changes to protected frames until combat ends.
- Standalone dependency addon with the global `TailwindLUA`. No LibStub, no SavedVariables.
- `Config.ENABLED` is the feature flag. When it is false the widget API is not created.

## Docs

| Doc | Content |
| --- | --- |
| [`docs/TAILWIND.md`](docs/TAILWIND.md) | Coverage compared with Tailwind CSS, differences, planned features |
| [`docs/CLASSES.md`](docs/CLASSES.md) | Supported utility classes and variants |
| [`docs/GLOSSARY.md`](docs/GLOSSARY.md) | Terms |
| [`CHANGELOG.md`](CHANGELOG.md) | Changes |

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
./scripts/publish-local.sh      # runs the tests, copies the addon into Forever's AddOns folder
```

`scripts/publish-local.ps1` is the PowerShell version. Copy `scripts/forever-addons.path.example` to `scripts/forever-addons.path` if your Forever folder is not found automatically.

## Credits

The colour palette and naming follow [Tailwind CSS](https://github.com/tailwindlabs/tailwindcss) (MIT, Copyright (c) Tailwind Labs, Inc.). TailwindLUA is an independent project and is not affiliated with Tailwind Labs.

## License

MIT, see [`LICENSE`](LICENSE).
