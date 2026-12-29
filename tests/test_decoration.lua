local here = arg and arg[0] or "tests/test_decoration.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local BZ = t.load({ "Config.lua", "Decoration.lua" })
local D = BZ.Decoration

local function fmt(r)
  if not r then return "nil" end
  return string.format("%s %g,%g %gx%g", r.point, r.x, r.y, r.w, r.h)
end

-- underline sits below the text, line-through through its middle; both are 1px thick
t.assert_eq(fmt(D.Layout("underline", { size = 12, textWidth = 80, justifyH = "LEFT", justifyV = "MIDDLE" })),
  "LEFT 0,-7 80x1", "underline, left, middle")
t.assert_eq(fmt(D.Layout("line-through", { size = 12, textWidth = 80, justifyH = "LEFT", justifyV = "MIDDLE" })),
  "LEFT 0,0 80x1", "line-through, left, middle")

-- anchors follow the justification
t.assert_eq(D.Layout("underline", { size = 12, textWidth = 40, justifyH = "CENTER", justifyV = "MIDDLE" }).point, "CENTER", "centre, middle")
t.assert_eq(D.Layout("underline", { size = 12, textWidth = 40, justifyH = "RIGHT", justifyV = "MIDDLE" }).point, "RIGHT", "right, middle")
t.assert_eq(fmt(D.Layout("underline", { size = 12, textWidth = 40, justifyH = "LEFT", justifyV = "TOP" })),
  "TOPLEFT 0,-13 40x1", "top: the text starts at the top edge")
t.assert_eq(fmt(D.Layout("underline", { size = 12, textWidth = 40, justifyH = "RIGHT", justifyV = "BOTTOM" })),
  "BOTTOMRIGHT 0,-1 40x1", "bottom: the text ends at the bottom edge")

-- scales with the font size
t.assert_eq(D.Layout("underline", { size = 24, textWidth = 40, justifyH = "LEFT", justifyV = "MIDDLE" }).y, -14, "underline offset grows with the size")

-- the line never runs past a box that clips the text
t.assert_eq(D.Layout("underline", { size = 12, textWidth = 200, boxWidth = 100, justifyH = "LEFT", justifyV = "MIDDLE" }).w, 100, "width is capped at the box")
t.assert_eq(D.Layout("underline", { size = 12, textWidth = 50, boxWidth = 100, justifyH = "LEFT", justifyV = "MIDDLE" }).w, 50, "a box wider than the text does not stretch the line")

-- nothing to draw
t.assert_eq(D.Layout("underline", { size = 12, textWidth = 0, justifyH = "LEFT", justifyV = "MIDDLE" }), nil, "empty text has no line")
t.assert_eq(D.Layout("wavy", { size = 12, textWidth = 10, justifyH = "LEFT", justifyV = "MIDDLE" }), nil, "unknown kind has no line")

-- single line detection: wrapped text is not decorated
t.assert_eq(D.IsSingleLine(12, 12), true, "one line of 12px text")
t.assert_eq(D.IsSingleLine(12, 0), true, "unmeasured text counts as one line")
t.assert_eq(D.IsSingleLine(12, 14), true, "a line is a little taller than the font size")
t.assert_eq(D.IsSingleLine(12, 26), false, "two lines")

t.finish()
