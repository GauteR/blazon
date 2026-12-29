---
title: Tailwind coverage
nav_order: 4
---

# Tailwind coverage

Blazon follows [Tailwind CSS](https://tailwindcss.com/) v3 naming and defaults. This page lists what is covered, how WoW differs from the web, and what is planned. Planned items are intentions, not promises.

## How it maps

| Tailwind | Blazon |
| --- | --- |
| Utility classes in a `class` attribute | A class string passed to `Box`, `Text`, `Button`, `Panel` or `Window`, or to `Parser.Parse` |
| `rem`-based spacing scale (1 unit = 0.25rem) | 1 unit = 4px, so `p-4` = 16px, `w-64` = 256px |
| Default colour palette (`slate-800`, `amber-400`) | The same names and hex values, all 22 families in 50-950 |
| `bg-black/50` colour opacity | `bg-black/50` (opacity percentage 0-100) |
| `theme.extend` (`colors`, `spacing`, `borderRadius`, `fontSize`) in `tailwind.config.js` | `Blazon.Theme.Extend({ colors, spacing, borderRadius, fontSize })`, one global theme |
| `hover:`, `disabled:`, `active:` | Same names. Driven by frame events (`OnEnter`/`OnLeave`, `OnMouseDown`/`OnMouseUp`, `Enable`/`Disable`); priority `disabled:` over `active:` over `hover:` |
| Flexbox (`flex`, `flex-col`, `gap-*`, `justify-*`, `items-*`) | A layout pass over the children you give a box with `box:Add(child)`; see [`CLASSES.md`](CLASSES.md) |
| (no equivalent) | `icon-[spell:ID]`, `icon-[item:ID]`, `icon-[atlas:name]`, `icon-[texture:path]`: a client-provided icon on a frame, sized, tinted (`text-*`), faded and placed with the ordinary utilities; see [`CLASSES.md`](CLASSES.md#icons) |
| Components via `@apply` | The `Panel` and `Window` presets; your own helper functions that build a class string |

## Differences from the web

- There is no cascade, no inheritance and no stylesheet. A class string is resolved into a plain style table, per widget.
- Frames are not laid out automatically. Flex layout runs on the children added with `Add`, and runs again on `Add`, `SetClasses`, state changes and `Relayout()`.
- Rounded corners are drawn as stepped strips of plain colour textures, not smooth curves: the radius is capped at 8px (and at half the short side of the frame), so `rounded-lg` is the largest corner and `rounded-xl`, `rounded-2xl` and `rounded-full` draw 8px. Each rounded frame uses a few extra textures.
- Fonts come from WoW font objects. Text classes set size and colour only.
- Tailwind has no icon utility, so `icon-[...]` is a WoW-specific extension. SVG is not an option (the client cannot draw it) and Blazon bundles no icon files: icons are the client's own spell, item, atlas and texture pictures.
- Protected frames are not restyled in combat; the latest style is applied when combat ends.

## Covered today

Visibility and behaviour (`hidden`, `opacity-*`, `pointer-events-*`, `overflow-hidden`), see [`CLASSES.md`](CLASSES.md).

Absolute positioning (`absolute`, `top-*`/`inset-*`, `m-auto` centring, `z-*`), see [`CLASSES.md`](CLASSES.md).

Arbitrary values in `[..]` (px and rem lengths, hex and rgb colours, `font-[file]`), see [`CLASSES.md`](CLASSES.md).

Sizes and insets as a share of the parent (`w-full`, `w-1/2`, `w-[50%]`, `left-1/2`, `inset-full`), `translate-x-*`/`translate-y-*` and `min-w-*`/`max-w-*`/`min-h-*`/`max-h-*`, redrawn when the parent resizes, see [`CLASSES.md`](CLASSES.md).

Margin (`m-*`, negative, arbitrary and auto margins in flex), `space-x-*`/`space-y-*`, padding, width, height, size, background colour with opacity, border width and colour, border radius (parsed), text colour and size, flex direction, gap, justify, items, and the `hover:`, `disabled:` and `active:` variants, also stacked (`hover:disabled:`), `focus:`, `first:`/`last:` and `group-hover:`/`group-focus:`/`group-active:`. Exact class lists: [`CLASSES.md`](CLASSES.md).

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

## Planned (Tailwind features not covered yet)

Blazon ships no external assets: no fonts, no images, no textures. Everything is drawn with the client's own fonts and plain colour textures.


- `flex-1`/`grow`/`shrink`, `flex-wrap`.
- Done: customising the theme (`Theme.Extend`): colours, spacing, radii and font sizes. Not planned yet: other theme keys, per-consumer themes.

### Typography and accessibility

Which of these can work depends on what the WoW client exposes for text; the findings are collected in [the research notes](https://github.com/GauteR/blazon/blob/main/docs/research/text-api.md).

- Done: `text-left/center/right`, `align-top/middle/bottom`, `leading-*`, `truncate`, `whitespace-nowrap`, `line-clamp-N`, `text-shadow-*`, `underline`/`line-through` (a 1px colour texture, single-line text only), `font-sans/serif/mono` (client fonts; mono is the closest available face, not truly monospace), `uppercase`/`lowercase`/`capitalize`, and the "valid Tailwind, not supported on WoW" reporting.
- Not planned: a text outline class (Tailwind has no text-stroke utility).
- Expected not to be possible: `font-bold`/`italic` (WoW has no synthetic styles; they would need bold and italic font files, and Blazon does not bundle fonts), `tracking-*` (letter spacing), vertical writing modes, screen-reader support. These will be reported as "valid Tailwind, not supported on WoW" instead of "unknown class".
- Done: a contrast checker (WCAG ratio, warning in `Config.STRICT`).
- Planned accessibility helpers: a global font scale for all `text-*` sizes, a high-contrast palette switch (`contrast-more:`).
- Done: `focus:` styles, so state is not shown by colour alone (set the state with `SetFocused`).
