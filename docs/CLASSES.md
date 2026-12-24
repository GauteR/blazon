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

`width`, `height`, `bg`, `border`/`border-<colour>` and `text-*` are applied to frames. `rounded` and `p-*` are parsed into the style table but not rendered yet (the flat WHITE8X8 backdrop has no rounded corners; padding belongs to the layout pass). Without `BackdropTemplate` only the background is drawn, not the border.

## State variants

`hover:` applies while the mouse is over the widget, `active:` while it is pressed or locked with `LockHighlight()`, `disabled:` after `Disable()`. Priority: `disabled:` over `active:` over `hover:`; a variant only overrides the fields it sets.

Not supported yet: arbitrary values (`w-[13px]`), percentage or `full` sizes, margins, stacked variants, responsive prefixes.
