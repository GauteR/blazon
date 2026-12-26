# Rounded corners without image assets

Why Blazon draws `rounded-*` as stepped corners (issue #3).

## Constraint

Blazon ships no fonts or images. The backdrop fill and edge use `Interface\Buttons\WHITE8X8`, which has no rounded corners.

## Chosen approach: stepped strips

- A rounded frame is drawn from plain colour textures: horizontal strips whose inset follows a circle (`blazon/Round.lua`, pure Lua, covered by `tests/test_round.lua`).
- Consecutive rows with the same span are merged, so radius 8 needs a handful of textures.
- Border: a ring (outer shape minus inner shape inset by the border width) in the border colour, and an inner fill. They never overlap, so a translucent fill does not blend with the border colour.
- Recomputed on `OnSizeChanged`. Positions are only set when the size changes; hover repaints only change colours.
- Limits: not anti-aliased, radius capped at 8px and at half the short side, so `rounded-xl` and `rounded-full` draw 8px. 12px was tried first and looked too coarse in game (owner, 2026-12-26).

## Not chosen

- Client circle mask (`MaskTexture`) or tooltip edge textures: fixed art and corner size, and not verifiable from outside the client. Tracked as a follow-up in #42.
- Per-corner variants (`rounded-t-*`): not parsed today, follow-up #41.

## To verify in game

Visual quality at 4px and 8px, with and without a border, and that resizing a styled box keeps the corners. Not yet checked in the client.
