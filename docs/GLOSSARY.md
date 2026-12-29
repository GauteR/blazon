# Glossary - Blazon

Forever (`Interface: 16001`) only.

---

## Concepts

| Term | Meaning |
| --- | --- |
| Class string | A space-separated list of utility classes, e.g. `"p-4 bg-slate-800 rounded"` |
| Utility class | One class that sets one style property, e.g. `p-4`, named as in Tailwind CSS |
| Variant | A prefix that makes a utility conditional, e.g. `hover:`. Supported: `first`, `last`, `group-hover`, `group-focus`, `group-active`, `hover`, `focus`, `disabled`, `active`, alone or stacked (`hover:disabled:`) |
| Style table | The parsed result for a set of classes: plain Lua fields such as `padding`, `bg`, `radius` |
| Token | A named design value (colour, spacing step, radius, font size) |
| Text decoration | `underline` and `line-through`: a 1px colour texture drawn over a single line of text (`BZ.Decoration`) |
| Font family | `font-sans`, `font-serif` or `font-mono`: a map to a font file the client already ships (`Tokens.FontFamily`) |
| Icon class | `icon-[spell:ID]`, `icon-[item:ID]`, `icon-[atlas:name]` or `icon-[texture:path]`: a picture the client already has, drawn inside the frame. Not a Tailwind utility |
| Theme | The consumer additions and overrides on top of the built-in tokens, set with `Theme.Extend`. One global theme |

## Modules

The global is `Blazon`; `BZ` below is the short alias (`local BZ = Blazon`).

| Term | Meaning |
| --- | --- |
| `BZ.Tokens` | Design token lookups. Pure Lua |
| `BZ.Position` | Absolute positioning maths: style in, anchors out. Pure Lua |
| `BZ.Values` | Parsing of arbitrary values (`[13px]`, `[#1e293b]`): lengths and colours. Pure Lua |
| `BZ.Theme` | `Theme.Extend`: consumer additions and overrides for the design tokens. Pure Lua |
| `BZ.Parser` | Class string to style table, cached per string. Pure Lua |
| `BZ.Style` | Merges a parsed result with interaction state (hover, active, disabled). Pure Lua |
| `BZ.Layout` | Flex layout maths: child sizes in, positions out. Pure Lua |
| `BZ.Apply` | WoW adapter: applies a style table to frames and font strings, defers protected frames in combat |
| `BZ.Presets` | `Panel` and `Window`, built on the widgets. |
| `BZ.Widgets` | `Box`, `Text`, `Button`. |

## Config flags

| Flag | Meaning |
| --- | --- |
| `STRICT` | `true` = report unknown classes in chat (development aid) |
