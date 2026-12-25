# Supported classes

Unknown classes are collected in `result.unknown` and never raise errors. Spacing uses Tailwind's scale: 1 unit = 4px (`4` = 16px, `0.5` = 2px, `px` = 1px).

| Group | Classes |
| --- | --- |
| Padding | `p-N`, `px-N`, `py-N`, `pt-N`, `pr-N`, `pb-N`, `pl-N` |
| Size | `w-N`, `h-N`, `size-N` |
| Background | `bg-<colour>`, `bg-<colour>/<opacity>` |
| Border | `border` (1px), `border-0/2/4/8`, `border-<colour>` |
| Radius | `rounded`, `rounded-none/sm/md/lg/xl/2xl/full` |
| Text | `text-<colour>`, `text-xs/sm/base/lg/xl/2xl/3xl` |
| Flex | `flex`, `flex-row`, `flex-col`, `gap-N`, `justify-start/center/end/between`, `items-start/center/end/stretch` |
| Variants | `hover:`, `disabled:`, `active:` (one prefix per class) |

Colours: `white`, `black`, `transparent`, and a subset of the Tailwind v3 palette: `slate` (50-950), plus `red`, `amber`, `yellow`, `green`, `blue` (selected shades). More shades are added when a consumer needs them.

## What is rendered

`width`, `height`, `bg`, `border`/`border-<colour>` and `text-*` are applied to frames. `rounded` is parsed into the style table but not rendered yet (the flat WHITE8X8 backdrop has no rounded corners). `p-*` only has an effect inside a flex container (see below). Without `BackdropTemplate` only the background is drawn, not the border.

## Flex layout

A box with `flex` positions the children you give it with `box:Add(child)` (they must already be children of that box). Children are anchored `TOPLEFT` inside the box.

```lua
local row = TailwindLUA.Box(parent, "flex gap-2 p-2 justify-between items-center w-64")
row:Add(TailwindLUA.Button(row, "w-16 h-6 bg-slate-700", { text = "A" }))
row:Add(TailwindLUA.Button(row, "w-16 h-6 bg-slate-700", { text = "B" }))
```

- A box without `w-*`/`h-*` fits its content plus padding, and re-fits when the layout runs again.
- `justify-*` spaces children along the main axis: `start` (default), `center`, `end`, `between`. With overflow, `center` goes negative like CSS and `between` falls back to `gap`.
- `items-*` aligns on the cross axis: `start` (default), `center`, `end`, `stretch` (resizes the children to fill it).
- The layout runs again on `Add`, `SetClasses`, state changes (so `hover:gap-4` works) and `box:Relayout()`. Call `Relayout()` yourself after a child changes size or text.
- Not supported: wrapping, `grow`/`shrink`, margins, percentage sizes, removing a child.

## Presets

- `TailwindLUA.Panel(parent, classes)`: a flat dark box (`bg-slate-900 border border-slate-600`); extra classes override the defaults.
- `TailwindLUA.Window({ name, title, width, height, classes })`: a hidden, movable window with a title bar, a close button and Escape-to-close (needs `name`). Put content in `window.content` (everything below the title bar). `window:SetWindowTitle(text)` changes the title. `classes` replaces the default panel look.

## State variants

`hover:` applies while the mouse is over the widget, `active:` while it is pressed or locked with `LockHighlight()`, `disabled:` after `Disable()`. Priority: `disabled:` over `active:` over `hover:`; a variant only overrides the fields it sets.

Not supported yet: arbitrary values (`w-[13px]`), percentage or `full` sizes, margins, stacked variants, responsive prefixes.
