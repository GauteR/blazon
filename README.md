# TailwindLUA

A Tailwind-style UI library for World of Warcraft: Forever (`Interface: 16001`) addons. It has no user interface of its own. Other addons depend on it and describe their frames with Tailwind-like class strings:

```lua
local r = TailwindLUA.Parser.Parse("p-4 bg-slate-800 border border-slate-600 rounded hover:bg-slate-700")
-- r.base.padding, r.base.bg, r.base.borderWidth, r.base.radius
-- r.variants.hover.bg
```

```lua
local box = TailwindLUA.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
local btn = TailwindLUA.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
local label = TailwindLUA.Text(box, "text-sm text-amber-400", "Hello")
```

Status: early work in progress. Tokens, the parser, state variants and the `Box`/`Text`/`Button` widgets work (size, background, border, text colour and size). Flex layout (`flex`, `gap`, `justify`, `items`, padding) works through `box:Add(child)`. Not rendered yet: `rounded`. `Panel` and `Window` presets exist. See [`docs/CLASSES.md`](docs/CLASSES.md) for what is supported today.

## Design

- Pure Lua core (no WoW API), tested outside the client.
- A thin WoW adapter (`Apply`) applies resolved styles to frames, textures and backdrops. It uses `BackdropTemplate` when available and a texture fallback otherwise, and defers changes to protected frames until combat ends.
- Standalone dependency addon with the global `TailwindLUA`. No LibStub, no SavedVariables.
- `Config.ENABLED` is the feature flag; consumers keep a fallback for when the library is missing.

## Docs

| Doc | Content |
| --- | --- |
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
