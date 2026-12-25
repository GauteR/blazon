-- WCAG 2.x contrast maths (pure Lua). Used by Config.STRICT to warn about unreadable text.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

local C = {}
TW.Contrast = C

local function channel(v)
  if v <= 0.03928 then return v / 12.92 end
  return ((v + 0.055) / 1.055) ^ 2.4
end

-- Relative luminance of {r, g, b} in 0..1 (alpha ignored).
function C.Luminance(color)
  return 0.2126 * channel(color[1]) + 0.7152 * channel(color[2]) + 0.0722 * channel(color[3])
end

-- Contrast ratio between two colours, 1..21.
function C.Ratio(a, b)
  local la, lb = C.Luminance(a), C.Luminance(b)
  if la < lb then la, lb = lb, la end
  return (la + 0.05) / (lb + 0.05)
end

-- Minimum ratio for AA: 3 for large text (24px and up), else 4.5. Bold is unavailable here, so the
-- 18.66px bold rule does not apply.
function C.Required(fontSize)
  if fontSize and fontSize >= 24 then return 3 end
  return 4.5
end

--- Judge a resolved style table. Returns { ok, ratio, required } or nil when no verdict is possible
--- (missing text colour or background, or either is translucent so the backdrop behind is unknown).
function C.Check(style)
  local fg, bg = style.textColor, style.bg
  if not fg or not bg then return nil end
  if (fg[4] or 1) < 1 or (bg[4] or 1) < 1 then return nil end
  local ratio = C.Ratio(fg, bg)
  local required = C.Required(style.fontSize)
  return { ok = ratio >= required, ratio = ratio, required = required }
end

return C
