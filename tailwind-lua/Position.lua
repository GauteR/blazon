-- Absolute positioning maths (Tailwind: absolute, top-*, right-*, bottom-*, left-*, inset-*, m-auto).
-- Pure Lua (no WoW API): a style table in, a list of anchors out.
--
--   Position.Anchors(style) -> { { point = "TOPLEFT", x = 16, y = -8 }, ... } or nil
--
-- Offsets are relative to the same point of the parent; y grows upwards in WoW, so a top inset of
-- 8 becomes y = -8. Only style.position == "absolute" is positioned. As in CSS, an edge you leave out
-- defaults to 0 on that axis, two opposite edges stretch the element, and auto margins centre it
-- only when both opposite edges are set (inset-0 m-auto).
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

TW.Position = TW.Position or {}
local Pos = TW.Position

-- Horizontal and vertical choices as lists of { kind, offset }.
local function horizontal(style)
  local l, r = style.left, style.right
  if style.autoX and l and r then return { { "CENTER", (l - r) / 2 } } end
  if l and r then return { { "LEFT", l }, { "RIGHT", -r } } end
  if r then return { { "RIGHT", -r } } end
  return { { "LEFT", l or 0 } }
end

local function vertical(style)
  local t, b = style.top, style.bottom
  if style.autoY and t and b then return { { "MIDDLE", (b - t) / 2 } } end
  if t and b then return { { "TOP", -t }, { "BOTTOM", b } } end
  if b then return { { "BOTTOM", b } } end
  return { { "TOP", -(t or 0) } }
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
