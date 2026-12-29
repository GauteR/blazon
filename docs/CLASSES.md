---
title: Supported classes
nav_order: 3
---

# Supported classes

Names follow [Tailwind CSS](https://tailwindcss.com/docs). Unknown classes are collected in `result.unknown` and never raise errors. Spacing uses Tailwind's scale: 1 unit = 4px (`4` = 16px, `0.5` = 2px, `px` = 1px).

| Group | Classes |
| --- | --- |
| [Padding](https://tailwindcss.com/docs/padding) | `p-N`, `px-N`, `py-N`, `pt-N`, `pr-N`, `pb-N`, `pl-N` |
| [Margin](https://tailwindcss.com/docs/margin) | `m-N`, `mx-N`, `my-N`, `mt-N`, `mr-N`, `mb-N`, `ml-N`, negative (`-mt-2`), arbitrary (`m-[13px]`) and `auto` (`ml-auto`, `mx-auto`) |
| [Space between](https://tailwindcss.com/docs/space) | `space-x-N`, `space-y-N`, negative (`-space-x-2`) and arbitrary (`space-x-[6px]`) |
| [Width](https://tailwindcss.com/docs/width), [height](https://tailwindcss.com/docs/height), [size](https://tailwindcss.com/docs/size) | `w-N`, `h-N`, `size-N`, `w-full`, `w-1/2`, `w-[50%]`, and `min-w-*`, `max-w-*`, `min-h-*`, `max-h-*` |
| [Background colour](https://tailwindcss.com/docs/background-color) | `bg-<colour>`, `bg-<colour>/<opacity>` |
| [Border width](https://tailwindcss.com/docs/border-width), [colour](https://tailwindcss.com/docs/border-color) | `border` (1px), `border-0/2/4/8`, `border-<colour>` |
| [Border radius](https://tailwindcss.com/docs/border-radius) | `rounded`, `rounded-none/sm/md/lg/xl/2xl/full` |
| [Text colour](https://tailwindcss.com/docs/text-color), [font size](https://tailwindcss.com/docs/font-size) | `text-<colour>`, `text-xs/sm/base/lg/xl/2xl/3xl` |
| [Flexbox](https://tailwindcss.com/docs/flex-direction), [gap](https://tailwindcss.com/docs/gap), [justify](https://tailwindcss.com/docs/justify-content), [items](https://tailwindcss.com/docs/align-items) | `flex`, `flex-row`, `flex-col`, `gap-N`, `justify-start/center/end/between`, `items-start/center/end/stretch` |
| [Flex grow, shrink and basis](https://tailwindcss.com/docs/flex), [wrap](https://tailwindcss.com/docs/flex-wrap), [gap](https://tailwindcss.com/docs/gap) per axis | `flex-1`, `flex-auto`, `flex-initial`, `flex-none`, `grow`, `grow-N`, `shrink`, `shrink-N`, `flex-wrap`, `flex-nowrap`, `gap-x-N`, `gap-y-N` |
| Icons (WoW-specific, not Tailwind) | `icon-[spell:ID]`, `icon-[item:ID]`, `icon-[atlas:name]`, `icon-[texture:path]`, see [Icons](#icons) |
| [Hover, focus and other states](https://tailwindcss.com/docs/hover-focus-and-other-states) | `hover:`, `disabled:`, `active:` (one prefix per class) |

Colours: `white`, `black`, `transparent`, and the full Tailwind v3 default palette: `slate`, `gray`, `zinc`, `neutral`, `stone`, `red`, `orange`, `amber`, `yellow`, `lime`, `green`, `emerald`, `teal`, `cyan`, `sky`, `blue`, `indigo`, `violet`, `purple`, `fuchsia`, `pink`, `rose`, each in 50-950.

WoW colours, usable anywhere a colour is (`bg-class-mage`, `text-item-epic`, `border-power-rage/50`):

| Group | Names |
| --- | --- |
| Class (`class-*`) | `druid`, `hunter`, `mage`, `paladin`, `priest`, `rogue`, `shaman`, `warlock`, `warrior` |
| Item quality (`item-*`) | `poor`, `common`, `uncommon`, `rare`, `epic`, `legendary`, `artifact`, `heirloom` |
| Power (`power-*`) | `mana`, `rage`, `focus`, `energy` |
| Coin (`coin-*`) | `gold`, `silver`, `copper` |

Class colours are the Classic `RAID_CLASS_COLORS` values; item colours match `ITEM_QUALITY_COLORS`.

## Sizes

`w-*`, `h-*` and `size-*` take a spacing step (`w-4`), an arbitrary length (`w-[13px]`) or a share of the parent: `full`, a fraction (`w-1/2`, `h-2/3`, any `n/d` up to `d/d`) or a percentage (`w-[50%]`, over 100% is allowed). `min-w-*`, `max-w-*`, `min-h-*` and `max-h-*` take the same values (`min-w-0`, `max-h-[200px]`, `max-w-1/2`).

```lua
-- half of the parent's width, the whole of its height
BZ.Box(parent, "absolute left-0 top-0 w-1/2 h-full bg-slate-800")
-- as wide as the parent, but never wider than 300px or narrower than 100px
BZ.Box(parent, "absolute left-0 top-0 w-full min-w-[100px] max-w-[300px] h-8 bg-slate-700")
```

- A percentage is a share of the parent frame's size (`UIParent` when it has no parent). It is drawn again whenever the parent resizes (one `OnSizeChanged` hook per parent), also for `BZ.Text` with `w-*`/`h-*`.
- Inside a flex container the share is of the container's inner size (padding left out). A flex container without a width (or height) class fits its content, so it has nothing to take a share of: a percentage child is then treated as auto on that axis, as in CSS.
- A parent that has no size yet (0 wide) resolves nothing; the child keeps its size until the parent has one.
- `min-*` wins over `max-*`. Without a `w-*`/`h-*` class they clamp the current size; on a flex container that fits its content they clamp the fitted size.
- A later pixel or percentage class replaces the earlier one (`w-64 w-1/2` is half the parent), also in a `hover:` variant.
- Not supported: `w-screen`, `w-min`, `w-max`, `w-fit`, `max-w-none`, `calc()`.

## Position and layers

Like Tailwind, positioning needs `absolute`; the region is then placed relative to its parent frame (or `UIParent` when it has none).

```lua
-- fills the parent
BZ.Box(parent, "absolute inset-0 bg-black/50")
-- 8px from the top left corner
BZ.Box(parent, "absolute top-2 left-2 w-16 h-16 bg-slate-800")
-- centred in the parent
BZ.Box(parent, "absolute inset-0 m-auto w-32 h-8 bg-slate-800")
-- stretches across the top, 26px down
BZ.Box(parent, "absolute inset-x-0 top-[26px] h-6 bg-slate-700")
```

- `top-N`, `right-N`, `bottom-N`, `left-N`, `inset-N`, `inset-x-N`, `inset-y-N`, with a negative form (`-top-2`), arbitrary values (`top-[3px]`) and fractions (`left-1/2`, see below).
- An edge you leave out defaults to 0 on that axis. Two opposite edges stretch the element (and `w-*`/`h-*` are then not needed).
- Margins (`ml-2`, `-mt-1`, `m-2`) are added to the inset of the edge in use: `left-4 ml-2` sits 24px from the left, `inset-0 m-2` pulls a stretched element in 8px from every edge. A margin on an edge that is not used is ignored (`right-1 ml-2` keeps the right edge). Without any inset, the margin shifts the default top-left position.
- Centring follows CSS: `m-auto`, `mx-auto` or `my-auto` only centre when both opposite edges are set, usually `inset-0`. With different insets the centre shifts by half the difference. A fixed margin on one side replaces auto there (`m-auto ml-2` no longer centres horizontally).
- `relative` and `static` are accepted and do nothing: only `absolute` positions. Removing `absolute` later does not undo the anchors; use `SetClasses` with the new position instead.
- `absolute` children of a flex container are not part of its flow.
- `z-N` sets the frame level to the parent's level + 1 + N (`z-0` is the default stacking, `z-10` above its siblings at `z-0`). `-z-N` goes below, never under level 0. `z-auto` does nothing.
- `z-[background|low|medium|high|dialog|fullscreen|fullscreen_dialog|tooltip]` sets the frame strata. This is a WoW extension: Tailwind's z-index is only a number.
- An inset can be a share of the parent: `left-1/2`, `top-1/4`, `inset-full`, `inset-x-[25%]`, `-left-1/2`. The share is of the parent frame's whole size (padding included, unlike sizes inside a flex container), and the element is anchored again when the parent resizes. A parent with no size yet counts as no inset. Margins are added on top (`left-1/2 ml-2`), and a pixel or percentage class replaces the earlier one.
- `translate-x-N`, `translate-y-N` (also `[3px]`, negative) move an absolute element by pixels, or by a share of its own size: `translate-x-1/2`, `-translate-y-full`. `left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2` centres an element of any size. As in CSS, a positive `translate-y` moves down. The element is anchored again when its own size changes; a `BZ.Text` needs `w-*`/`h-*` for a share of its size to work. Translating needs `absolute` (other elements are not positioned by Blazon).
- Not supported: `translate-z`, `scale-*`, `rotate-*`.

## Visibility and behaviour

| Class | Effect |
| --- | --- |
| `hidden` | hides the frame or text (`Hide`); showing it again when the class goes away. `block` and `flex` count as showing, so `hidden hover:flex` works |
| `invisible` | opacity 0, keeps its place |
| `opacity-N` | `N` is 0-100 (`opacity-50`), or `opacity-[0.3]` |
| `pointer-events-none` / `pointer-events-auto` | turns mouse input off or on (`EnableMouse`) |
| `overflow-hidden` / `overflow-visible` | clips or does not clip children (`SetClipsChildren`) |

- Like the text classes, each of these returns to the client object's own value when the class goes away.
- `hidden` only hides and shows what it hid itself: a frame you hid with `Hide()` yourself is not shown by an unrelated repaint, and a `hidden` frame you `Show()` yourself is hidden again at the next repaint (the class wins).
- A `hidden` child of a flex container takes no space. Call `parent:Relayout()` after changing a child's classes.
- Methods the client lacks (for example `SetClipsChildren`) are skipped without an error.
- Dragging has no Tailwind utility, so there is no class for it. The `Window` preset is draggable; for your own frames use `RegisterForDrag` and `StartMoving`.

## Arbitrary values

Like Tailwind, a value in square brackets replaces a token: `w-[13px]`, `h-[2rem]`, `p-[6px]`, `px-[0.5rem]`, `gap-[6px]`, `size-[10px]`, `border-[3px]`, `rounded-[5px]`, `text-[18px]`, `leading-[1.4]` (a multiplier) or `leading-[20px]`, `line-clamp-[4]`.

- Lengths are `px` or `rem` (1rem = 16px). A bare `0` is allowed. Not supported: `em`, `calc()`, negative values. A percentage (`w-[50%]`) is only valid in sizes, see [Sizes](#sizes).
- Colours work for every colour class (`bg-`, `border-`, `text-`, `text-shadow-`): `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb(30,41,59)`, `rgba(255,0,0,0.5)` (commas, no spaces). `bg-[#1e293b]/50` sets the alpha. `text-[length:18px]` and `text-[color:#fff]` pick the type when needed, as in Tailwind.
- `underline`, `line-through` and `no-underline`: WoW has no text decoration, so each line is a 1px colour texture in the text colour, drawn across the text and following it when the text, colour, size or alignment changes. `underline line-through` draws both; `no-underline` clears both. Single-line text only: wrapped text gets no line. Set text through `BZ.Text` (or `Apply.WrapSetText`) so the line follows `SetText`.
- `font-sans`, `font-serif` and `font-mono` pick a face the client already ships: sans is the client's standard font (`STANDARD_TEXT_FONT`, so it follows the locale), serif is `MORPHEUS.TTF`, and mono is `ARIALN.TTF`. The client ships no fixed-width font, so `font-mono` is the closest available face (a narrow sans), not truly monospace. Size and flags are kept; removing the class restores the original face. An explicit `font-[file]` wins over a family.
- `font-[Fonts/ARIALN.TTF]` sets the font file, from a file the client already has (nothing is bundled). It must end in `.ttf` or `.otf`. Forward slashes are turned into backslashes. Unlike Tailwind, underscores are not turned into spaces, so `FRIZQT__.TTF` works. A path the client rejects leaves the font unchanged.
- An invalid arbitrary value is reported as an unknown class.

## Text

`BZ.Text(parent, classes, text)` takes the text classes plus `w-*`/`h-*`; alignment needs a width (and `align-*` a height) to have an effect. `text:SetClasses(classes)` restyles it. A class that goes away (for example a `hover:` colour) returns the text to the client font object's own value.

- `leading-*` is converted to WoW's extra line spacing (line height minus font size, never negative), so it is approximate.
- `truncate` and `whitespace-nowrap` turn word wrap off; `line-clamp-N` limits the number of lines. Whether the client draws an ellipsis is unverified.
- Case transforms cover ASCII and Latin-1 letters (Nordic, German, French, Spanish and similar) and never touch colour codes, textures or links. Other scripts are left unchanged. Text set through `SetText` on a `BZ.Text` or a `BZ.Button` is transformed; the original text is kept and returns when the class is removed.
- Valid Tailwind that WoW cannot do (`font-bold` and the other weights, `italic`, `tracking-*`) is reported in `result.unsupported` with a reason (`BZ.Parser.UnsupportedReason(class)`), and in chat when `Config.STRICT` is on. `font-normal` and `not-italic` are accepted as no-ops.

Details on what the client supports: [the text API research notes](https://github.com/GauteR/blazon/blob/main/docs/research/text-api.md).

## Icons

`icon-[kind:value]` shows a picture the game client already has. Tailwind CSS has no icon utility, so this is a WoW-specific class that reuses the ordinary utilities on the picture. Blazon ships no icon files: the picture is looked up in the client when the style is applied.

| Class | Picture | Client call |
| --- | --- | --- |
| `icon-[spell:ID]` | The icon of a spell | `C_Spell.GetSpellTexture` |
| `icon-[item:ID]` | The icon of an item | `C_Item.GetItemIconByID` |
| `icon-[atlas:name]` | A named atlas, for example `icon-[atlas:common-icon-checkmark]` or `icon-[atlas:common-icon-redx]` | `SetAtlas` (checked with `C_Texture.GetAtlasInfo`) |
| `icon-[texture:path]` | A texture file path, `/` or `\` as separator (`icon-[texture:Interface/Icons/INV_Misc_QuestionMark]`) | `SetTexture` |

```lua
-- a 24px icon of a spell you look up at run time, tinted and half see-through
local id = 133 -- any spell ID
BZ.Box(parent, string.format("size-6 icon-[spell:%d] text-amber-400 opacity-50", id))
-- a hover: variant swaps the picture while the mouse is over it
BZ.Box(parent, string.format("size-6 icon-[item:%d] hover:icon-[item:%d]", itemId, otherItemId))
```

- The frame is the icon: it takes `size-N`, `w-N`, `h-N`, margin, `absolute` and all the other classes of any Box, and it can be a child in a [flex](#flex-layout) row next to text. A frame without a size class has no size to draw in.
- The picture fills the frame inside the border and padding (`border-2 p-1` leaves 3px on each side).
- `text-<colour>` tints the picture (`SetVertexColor`); without a text colour it is shown as it is. `text-white/50` also makes it half see-through. `opacity-N` fades the whole frame.
- Spell, item and texture icons are cropped by 8% on every side (`SetTexCoord(0.08, 0.92, 0.08, 0.92)`) to hide the edge that is part of the client's icon art. Atlases are not cropped.
- A later icon class replaces an earlier one, also behind a variant, so `hover:icon-[...]` swaps the picture and leaving the frame brings the first one back. A frame whose style has no icon any more hides it.
- A spell or item ID or an atlas the client does not know shows the question mark icon. With `Config.STRICT = true` the class is reported once in chat. It is looked up again each time the frame is restyled, so it turns into the real icon once the client knows it.
- The picture is a plain rectangle: on a `rounded-*` frame it is not cut to the corners.
- `Blazon.Icon` is still there for a frame with a picture you set from code (`SetTexture`). The class works on any Box, Button, Panel or Window.
- A short list of icon classes to copy is on the [Icons](icons.md) page.
- Not supported: SVG, a bundled icon set, rotating the picture. An atlas name or texture path is not checked until the style is applied in game: use only names that exist in your client.

## What is rendered

`width`, `height`, `bg`, `border`/`border-<colour>` and `text-*` are applied to frames. `rounded-*` is drawn as stepped corners built from plain colour textures (no image assets): the radius is capped at 8px (`rounded-lg`) and at half the frame's short side, so `rounded-xl`, `rounded-2xl` and `rounded-full` all draw 8px corners. A rounded frame draws its border from textures too, so the border also works without `BackdropTemplate`. Radius changes follow the frame size. `p-*` only has an effect inside a flex container (see below). Without `BackdropTemplate` and without `rounded-*`, only the background is drawn, not the border.

## Flex layout

A box with `flex` positions the children you give it with `box:Add(child)` (they must already be children of that box). Children are anchored `TOPLEFT` inside the box.

```lua
local row = BZ.Box(parent, "flex gap-2 p-2 justify-between items-center w-64")
row:Add(BZ.Button(row, "w-16 h-6 bg-slate-700", { text = "A" }))
row:Add(BZ.Button(row, "w-16 h-6 bg-slate-700", { text = "B" }))
```

- A box without `w-*`/`h-*` fits its content plus padding, and re-fits when the layout runs again.
- `justify-*` spaces children along the main axis: `start` (default), `center`, `end`, `between`. With overflow, `center` goes negative like CSS and `between` falls back to `gap`.
- `items-*` aligns on the cross axis: `start` (default), `center`, `end`, `stretch` (resizes the children to fill it).
- The layout runs again on `Add`, `SetClasses`, state changes (so `hover:gap-4` works) and `box:Relayout()`. Call `Relayout()` yourself after a child changes size or text.
- Margins (`m-*`, `mx-*`, `mt-*` and so on, also negative) count towards a child's outer size: they grow an auto-sized box, take part in `justify-*` and `items-*`, and a negative margin pulls a child back over its neighbour. Margins do not collapse.
- Auto margins (`ml-auto`, `mr-auto`, `mt-auto`, `mb-auto`, `mx-auto`, `my-auto`) take the free space and win over `justify-*` and `items-*`: `ml-auto` pushes a child to the end, `mx-auto` centres it. With no free space they are 0.
- `space-x-*` and `space-y-*` add space before every child except the first, as in Tailwind (a left or top margin on all but the first). They add to `gap` and to margins, apply on their own axis whatever the flex direction (`space-x` in a column offsets each child but the first to the right), and skip hidden and absolute children. `space-x-reverse` and `space-y-reverse` are not supported.
- Margins have no effect on a child of a box that is not `flex`.
- `flex-1` (grow 1, shrink 1, basis 0), `flex-auto` (1, 1, auto), `flex-initial` (0, 1, auto), `flex-none` (0, 0, auto), `grow`, `grow-N`, `shrink` and `shrink-N` go on the **children**. Free space is shared by grow factor after margins, `gap`, `space-*` and padding are taken out; overflow is taken from the children that shrink, in proportion to their size.
- Grow and shrink need an explicit size on the container (`w-*` for a row, `h-*` for a column). A box without one fits its content, so there is nothing to share. Free space used by a growing child leaves nothing for `justify-*` or auto margins.
- Unlike CSS, children do **not** shrink by default (`shrink` is 0): overflowing children keep their size unless they have `shrink`, `flex-1`, `flex-auto` or `flex-initial`.
- A child that has no size class on the main axis (text, or a box that fits its content) is never squeezed below its content size, like `min-width: auto` in CSS. A child with a `w-*` / `h-*` class can shrink below it.
- `flex-wrap` breaks the children into lines when the box has an explicit main size (`w-*` for a row, `h-*` for a column). Each line is laid out on its own (grow, shrink, `justify-*`, `items-*`), and the lines are stacked from the start of the cross axis. A box without an explicit size does not wrap: it fits its content on one line. A child counts with its basis (not less than its content size) when deciding where a line ends, and a child wider than the box gets a line of its own.
- `gap-x-*` is the space between items in a row (between columns in a column), `gap-y-*` the space between lines (between items in a column). Both fall back to `gap-*`, and `space-x/y` still add on top. In a box that does not wrap, only the gap on the main axis has an effect.
- Wrapped lines are not stretched to fill a fixed box height, and `space-x-*` / `space-y-*` are also added at the start of a new line (as with Tailwind's own `space-*` and `flex-wrap`); use `gap-*` for wrapping boxes.
- Percentage sizes (`w-1/2`, `w-full`) of children use the container's inner size, see [Sizes](#sizes).
- Not supported: `flex-wrap-reverse`, `content-*`, `basis-*`, removing a child.

## Presets

- `BZ.Panel(parent, classes)`: a flat dark box (`bg-slate-900 border border-slate-600`); extra classes override the defaults.
- `BZ.Window({ name, title, width, height, classes })`: a hidden, movable window with a title bar, a close button and Escape-to-close (needs `name`). Put content in `window.content` (everything below the title bar). `window:SetWindowTitle(text)` changes the title. `classes` replaces the default panel look.

## State variants

`hover:` applies while the mouse is over the widget, `active:` while it is pressed or locked with `LockHighlight()`, `disabled:` after `Disable()`, `focus:` while `box:SetFocused(true)` is in effect. Priority: `disabled:` over `active:` over `focus:` over `hover:` over `group-active:` over `group-focus:` over `group-hover:` over `last:` over `first:`; a variant only overrides the fields it sets.

`focus:` gives a look that is not colour alone (for example `focus:border-2`). Blazon makes plain frames and buttons, which never get keyboard focus themselves, so the code that owns the focus (an edit box, a list row) calls `SetFocused(true/false)`; `IsFocused()` reads it. Pair every `SetFocused(true)` with a `SetFocused(false)`: the state is kept until you clear it. An automatic edit box is tracked in #82.

`first:` and `last:` style the first and the last child of a flex container (the children you gave it with `Add`; as with `:first-child` in CSS a hidden or absolute child still counts, and a lone child is both). They are decided when the container lays out, so adding a child or calling `Relayout()` updates them. They have the lowest priority, below `hover:`. Outside a flex container they never apply.

`group` marks a box, and `group-hover:` (also `group-focus:`, `group-active:`) on a descendant applies while that box is hovered (the nearest `group` ancestor counts; there are no named groups). The ancestor must already have the `group` class when the child is created or gets its `group-hover:` class. A `group` box enables the mouse; a child that only has `group-hover:` does not. The group stays hovered while the pointer is over a mouse-enabled child such as a button. `group-focus:` follows the group's `SetFocused`, and `group-active:` follows it being pressed (or locked). The three rank in that order, all below `hover:`. Membership is decided when the child is created or restyled with `SetClasses`, not when an ancestor gains `group` later or a frame is re-parented. The hover test uses the group's rectangle, so a frame drawn over the group (a popup) does not end it until the pointer leaves the whole rectangle.

Variants stack: `hover:disabled:bg-slate-500` applies only while the widget is hovered and disabled at once. A stacked class beats the single-state classes it is made of, whatever order you write the prefixes in. A stack never beats a single state above its highest one: `hover:active:bg-x` loses to `disabled:bg-y`, and `first:hover:bg-x` loses to `active:bg-y`.

Not supported yet: responsive prefixes.

## Contrast check

With `Config.STRICT = true`, widgets whose resolved style has an opaque `text-*` colour and an opaque `bg-*` colour are checked against WCAG AA (4.5:1; 3:1 for text of 24px and up). A failing pair is reported once in chat with its ratio and class string. Hover/active/disabled states are checked when they are reached. Translucent colours give no verdict. A frame with an `icon-[...]` class and no label is skipped: its `text-*` colour is a tint, not text.
