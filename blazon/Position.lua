-- Absolute positioning maths (Tailwind: absolute, top-*, right-*, bottom-*, left-*, inset-*, m-auto).
-- Pure Lua (no WoW API): a style table in, a list of anchors out.
--
--   Position.Anchors(style) -> { { point = "TOPLEFT", x = 16, y = -8 }, ... } or nil
--
-- Offsets are relative to the same point of the parent; y grows upwards in WoW, so a top inset of
-- 8 becomes y = -8. Only style.position == "absolute" is positioned. As in CSS, an edge you leave out
-- defaults to 0 on that axis, two opposite edges stretch the element, and auto margins centre it
-- only when both opposite edges are set (inset-0 m-auto). Margins (m-*, mt-* ...) are added to the
-- inset of the edge in use; a margin on an edge that is not used is ignored.
Blazon = Blazon or {}
local BZ = Blazon

BZ.Position = BZ.Position or {}
local Pos = BZ.Position

local NO_MARGIN = { top = 0, right = 0, bottom = 0, left = 0 }

-- Auto margins on both sides of an axis. A fixed margin on one side replaces auto there (the
-- parser clears that side), so m-auto ml-2 no longer centres. Hand-built styles without
-- marginAuto fall back to autoX / autoY.
local function centred(style, flag, a, b)
  local auto = style.marginAuto
  if auto then return auto[a] and auto[b] end
  return style[flag]
end

-- Horizontal and vertical choices as lists of { kind, offset }. A margin is added to the inset of
-- the edge that is used, so an edge you leave out defaults to 0 plus its margin.
local function horizontal(style)
  local m = style.margin or NO_MARGIN
  local l, r = style.left, style.right
  if l and r then
    if centred(style, "autoX", "left", "right") then return { { "CENTER", (l + m.left - (r + m.right)) / 2 } } end
    return { { "LEFT", l + m.left }, { "RIGHT", -(r + m.right) } }
  end
  if r then return { { "RIGHT", -(r + m.right) } } end
  return { { "LEFT", (l or 0) + m.left } }
end

local function vertical(style)
  local m = style.margin or NO_MARGIN
  local t, b = style.top, style.bottom
  if t and b then
    if centred(style, "autoY", "top", "bottom") then return { { "MIDDLE", (b + m.bottom - (t + m.top)) / 2 } } end
    return { { "TOP", -(t + m.top) }, { "BOTTOM", b + m.bottom } }
  end
  if b then return { { "BOTTOM", b + m.bottom } } end
  return { { "TOP", -((t or 0) + m.top) } }
end

-- WoW point name for a vertical and a horizontal kind: TOP + LEFT = TOPLEFT, MIDDLE + CENTER = CENTER.
local function pointName(v, h)
  if v == "MIDDLE" and h == "CENTER" then return "CENTER" end
  if v == "MIDDLE" then return h end
  if h == "CENTER" then return v end
  return v .. h
end

function Pos.Anchors(style)
  if not style or style.position ~= "absolute" then return nil end
  local hs, vs = horizontal(style), vertical(style)

  -- both axes stretch: two opposite corners define the whole box
  if #hs == 2 and #vs == 2 then
    return {
      { point = "TOPLEFT", x = hs[1][2], y = vs[1][2] },
      { point = "BOTTOMRIGHT", x = hs[2][2], y = vs[2][2] },
    }
  end

  local out = {}
  for _, v in ipairs(vs) do
    for _, h in ipairs(hs) do
      out[#out + 1] = { point = pointName(v[1], h[1]), x = h[2], y = v[2] }
    end
  end
  return out
end
