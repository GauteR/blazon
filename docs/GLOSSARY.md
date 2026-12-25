---
title: Glossary
nav_order: 5
---

# Glossary - TailwindLUA

Forever (`Interface: 16001`) only.

---

## Concepts

| Term | Meaning |
| --- | --- |
| Class string | A space-separated list of utility classes, e.g. `"p-4 bg-slate-800 rounded"` |
| Utility class | One class that sets one style property, e.g. `p-4`, named as in Tailwind CSS |
| Variant | A prefix that makes a utility conditional, e.g. `hover:`. Supported: `hover`, `disabled`, `active` |
| Style table | The parsed result for a set of classes: plain Lua fields such as `padding`, `bg`, `radius` |
| Token | A named design value (colour, spacing step, radius, font size) |

## Modules

The global is `TailwindLUA`; `TW` below is the short alias (`local TW = TailwindLUA`).

| Term | Meaning |
| --- | --- |
| `TW.Tokens` | Design token lookups. Pure Lua |
| `TW.Position` | Absolute positioning maths: style in, anchors out. Pure Lua |
| `TW.Values` | Parsing of arbitrary values (`[13px]`, `[#1e293b]`): lengths and colours. Pure Lua |
| `TW.Parser` | Class string to style table, cached per string. Pure Lua |
| `TW.Style` | Merges a parsed result with interaction state (hover, active, disabled). Pure Lua |
| `TW.Layout` | Flex layout maths: child sizes in, positions out. Pure Lua |
| `TW.Apply` | WoW adapter: applies a style table to frames and font strings, defers protected frames in combat |
| `TW.Presets` | `Panel` and `Window`, built on the widgets. Not created when `ENABLED` is false |
| `TW.Widgets` | `Box`, `Text`, `Button`. Not created when `ENABLED` is false |

## Config flags

| Flag | Meaning |
| --- | --- |
| `ENABLED` | `false` = the library does not create its API; addons using it must check for it |
| `STRICT` | `true` = report unknown classes in chat (development aid) |
