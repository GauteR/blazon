local here = arg and arg[0] or "tests/test_scroll.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Values.lua", "Size.lua", "Parser.lua", "Style.lua", "Layout.lua", "Position.lua", "Case.lua", "Contrast.lua", "Round.lua", "Decoration.lua", "Apply.lua", "Widgets.lua" }
fakes.install()
local BZ = t.load(FILES)

local area = BZ.Scroll(UIParent, "w-64 h-32 bg-slate-900 border border-slate-600")
t.assert_eq(area.width .. "x" .. area.height, "256x128", "Scroll sizes the frame")
t.assert_eq(area.scroll:GetScrollChild(), area.content, "the content Box is the scroll child")
t.assert_eq(area.scroll.wheel, true, "the mouse wheel is enabled")
t.assert_eq(area.scroll:GetHeight(), 126, "the view is the frame minus the border")
t.assert_eq(area.content:GetWidth(), 256 - 2 - 6 - 2, "the content is as wide as the view minus the scroll bar")

-- everything fits: no range, bar hidden
area:SetContentHeight(100)
t.assert_eq(area:GetScrollRange(), 0, "no range while the content fits")
t.assert_eq(area.scroll.wheel, true, "wheel stays enabled")
t.assert_eq(area.scroll.verticalScroll, 0, "nothing scrolled")
area.scroll.scripts.OnMouseWheel(area.scroll, -1)
t.assert_eq(area:GetScroll(), 0, "the wheel cannot scroll content that fits")

-- taller content
area:SetContentHeight(426)
t.assert_eq(area:GetScrollRange(), 300, "range = content height - view height")
area.scroll.scripts.OnMouseWheel(area.scroll, -1)
t.assert_eq(area:GetScroll(), 20, "one wheel notch down scrolls one step")
t.assert_eq(area.scroll.verticalScroll, 20, "the ScrollFrame follows")
area.scroll.scripts.OnMouseWheel(area.scroll, 1)
t.assert_eq(area:GetScroll(), 0, "wheel up scrolls back")
area.scroll.scripts.OnMouseWheel(area.scroll, 1)
t.assert_eq(area:GetScroll(), 0, "and stops at the top")
area:SetScroll(9999)
t.assert_eq(area:GetScroll(), 300, "SetScroll stops at the end")
area:ScrollBy(-50)
t.assert_eq(area:GetScroll(), 250, "ScrollBy moves relative")

-- shrinking content pulls the offset back
area:SetContentHeight(176)
t.assert_eq(area:GetScroll(), 50, "the offset is clamped when the content shrinks")

-- step option
local fine = BZ.Scroll(UIParent, "w-32 h-16 bg-slate-900", { step = 5 })
fine:SetContentHeight(116)
fine.scroll.scripts.OnMouseWheel(fine.scroll, -2)
t.assert_eq(fine:GetScroll(), 10, "step sets the wheel notch size")

-- resize: the content follows the width, the range the height
area:SetSize(100, 60)
area:Fire("OnSizeChanged", 100, 60)
t.assert_eq(area.content:GetWidth(), 100 - 2 - 6 - 2, "OnSizeChanged refits the content width")
t.assert_eq(area:GetScrollRange(), 176 - 58, "and the range follows the new height")

t.finish()
