# TailwindLUA

A Tailwind-style UI library for World of Warcraft: Forever (`Interface: 16001`) addons. It has no user interface of its own. Other addons depend on it and describe their frames with Tailwind-like class strings:

```lua
local r = TailwindLUA.Parser.Parse("p-4 bg-slate-800 border border-slate-600 rounded hover:bg-slate-700")
-- r.base.padding, r.base.bg, r.base.borderWidth, r.base.radius
-- r.variants.hover.bg
```

Status: early work in progress. Only the pure-Lua core exists (tokens and the class-string parser). Applying styles to frames, the flex layout pass and presets come next; see [`docs/CLASSES.md`](docs/CLASSES.md) for what is supported today.

## Design

- Pure Lua core (no WoW API), tested outside the client.
- A thin WoW adapter applies parsed styles to frames, textures and backdrops (planned).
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
./scripts/publish-local.sh      # runs the tests, copies the addon into Forever's AddOns folder
```

`scripts/publish-local.ps1` is the PowerShell version. Copy `scripts/forever-addons.path.example` to `scripts/forever-addons.path` if your Forever folder is not found automatically.

## Credits

The colour palette and naming follow [Tailwind CSS](https://github.com/tailwindlabs/tailwindcss) (MIT, Copyright (c) Tailwind Labs, Inc.). TailwindLUA is an independent project and is not affiliated with Tailwind Labs.

## License

MIT, see [`LICENSE`](LICENSE).
