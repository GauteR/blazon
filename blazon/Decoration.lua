-- Text decoration geometry (underline, line-through). Pure Lua (no WoW API), so it is testable
-- outside the client.
--
-- WoW has no underline or strikethrough for text, so Apply draws each line as a 1px colour texture
-- (no image assets) anchored to the FontString. This module only works out where that line goes.
-- Single-line text only: the client does not expose per-line geometry for wrapped text.
Blazon = Blazon or {}
local BZ = Blazon

BZ.Decoration = BZ.Decoration or {}
local D = BZ.Decoration

local THICKNESS = 1
-- Offsets as a share of the font size, from the vertical middle of the text.
local UNDERLINE_DROP = 0.45
local LINE_THROUGH_RISE = 0.1
-- A line of text is a little taller than its font size; two lines are not.
local SINGLE_LINE_FACTOR = 1.5

local V_POINT = { TOP = "TOP", MIDDLE = "", BOTTOM = "BOTTOM" }
local H_POINT = { LEFT = "LEFT", CENTER = "", RIGHT = "RIGHT" }

local function round(n)
  return math.floor(n + 0.5)
end

--- True when text of this font size and measured height fits on one line. Unmeasured text (height 0,
--- for example before the first SetText) counts as one line.
function D.IsSingleLine(size, height)
  if not height or height <= 0 then return true end
  return height <= size * SINGLE_LINE_FACTOR
end

--- Where to draw a line: { point, x, y, w, h }, to anchor the texture to the FontString with the
--- same point on both sides (x, y relative to it), or nil when there is nothing to draw.
--- kind: "underline" or "line-through".
--- opts: size (font size), textWidth, boxWidth (the FontString's own width, 0 or nil when unsized),
--- justifyH (LEFT, CENTER, RIGHT) and justifyV (TOP, MIDDLE, BOTTOM).
function D.Layout(kind, opts)
  if kind ~= "underline" and kind ~= "line-through" then return nil end
  local size, width = opts.size, opts.textWidth
  if not size or not width or width <= 0 then return nil end
  if opts.boxWidth and opts.boxWidth > 0 and width > opts.boxWidth then width = opts.boxWidth end

  local justifyV = opts.justifyV or "MIDDLE"
  local justifyH = opts.justifyH or "CENTER"
  local vertical = V_POINT[justifyV] or ""
  local horizontal = H_POINT[justifyH] or ""
  local point = vertical .. horizontal
  if point == "" then point = "CENTER" end

  -- y of the middle of the text, from the anchor
  local middle = 0
  if justifyV == "TOP" then middle = -size / 2 elseif justifyV == "BOTTOM" then middle = size / 2 end

  local y
  if kind == "underline" then
    y = middle - round(size * UNDERLINE_DROP)
  else
    y = middle + round(size * LINE_THROUGH_RISE)
  end
  return { point = point, x = 0, y = y, w = width, h = THICKNESS }
end
