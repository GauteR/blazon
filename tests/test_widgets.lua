local here = arg and arg[0] or "tests/test_widgets.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Values.lua", "Size.lua", "Parser.lua", "Style.lua", "Layout.lua", "Position.lua", "Case.lua", "Contrast.lua", "Round.lua", "Decoration.lua", "Apply.lua", "Widgets.lua" }
local function r(c) return math.floor(c * 255 + 0.5) end

---------------------------------------------------------------------------
-- Box
---------------------------------------------------------------------------
local env = fakes.install()
local BZ = t.load(FILES)

local box = BZ.Box(UIParent, "w-16 h-8 bg-slate-800 border border-slate-600")
t.assert_eq(box.width .. "x" .. box.height, "64x32", "Box applies size")
t.assert_eq(r(box.backdropColor[1]), 0x1e, "Box applies bg")
t.assert_eq(box.mouse, nil, "Box without state variants does not capture the mouse")

local named = BZ.Box(UIParent, "p-1", { name = "BZTestBox" })
t.assert_eq(named.name, "BZTestBox", "Box passes the frame name")

-- hover variant
local hbox = BZ.Box(UIParent, "bg-slate-800 hover:bg-slate-700")
t.assert_eq(hbox.mouse, true, "Box with hover: enables the mouse")
hbox:Fire("OnEnter")
t.assert_eq(r(hbox.backdropColor[1]), 0x33, "hover colour on enter")
hbox:Fire("OnLeave")
t.assert_eq(r(hbox.backdropColor[1]), 0x1e, "base colour on leave")

-- a class string with only a stacked variant still hooks the mouse
local sbox = BZ.Box(UIParent, "bg-slate-800 hover:active:bg-slate-500")
t.assert_eq(sbox.mouse, true, "Box with only a stacked variant enables the mouse")
sbox:Fire("OnEnter")
sbox:Fire("OnMouseDown")
t.assert_eq(r(sbox.backdropColor[1]), 0x64, "stacked variant applies when hovered and pressed")
sbox:Fire("OnMouseUp")
t.assert_eq(r(sbox.backdropColor[1]), 0x1e, "stacked variant off once released")
local lbox = BZ.Box(UIParent, "bg-slate-800")
lbox:SetClasses("bg-slate-800 hover:active:bg-slate-500")
t.assert_eq(lbox.mouse, true, "SetClasses with only a stacked variant enables the mouse")

-- focus: is driven by SetFocused and does not capture the mouse on its own
local fbox = BZ.Box(UIParent, "bg-slate-800 focus:bg-slate-700")
t.assert_eq(fbox.mouse, nil, "a focus-only Box does not capture the mouse")
fbox:SetFocused(true)
t.assert_eq(r(fbox.backdropColor[1]), 0x33, "focus colour after SetFocused(true)")
t.assert_eq(fbox:IsFocused(), true, "IsFocused reports the state")
fbox:SetFocused(false)
t.assert_eq(r(fbox.backdropColor[1]), 0x1e, "base colour after SetFocused(false)")
local fbtn = BZ.Button(UIParent, "bg-slate-800 focus:bg-slate-700 disabled:bg-slate-900", { text = "x" })
fbtn:SetFocused(true)
t.assert_eq(r(fbtn.backdropColor[1]), 0x33, "Button focus colour")
fbtn:Disable()
t.assert_eq(r(fbtn.backdropColor[1]), 0x0f, "disabled beats focus")

-- group / group-hover: a child follows the nearest ancestor marked group
local grp = BZ.Box(UIParent, "group w-32 h-8 bg-slate-800")
local gk = BZ.Box(grp, "w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
t.assert_eq(grp.mouse, true, "a group box enables the mouse")
t.assert_eq(gk.mouse, nil, "a group-hover child does not capture the mouse itself")
t.assert_eq(r(gk.backdropColor[1]), 0x1e, "child is plain at rest")
grp:Fire("OnEnter")
t.assert_eq(r(gk.backdropColor[1]), 0x33, "child restyles while the group is hovered")
grp:Fire("OnLeave")
t.assert_eq(r(gk.backdropColor[1]), 0x1e, "and goes back when the group is left")
-- nearest group wins
local outer = BZ.Box(UIParent, "group w-32 h-8")
local inner = BZ.Box(outer, "group w-16 h-8")
local deep = BZ.Box(inner, "w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
outer:Fire("OnEnter")
t.assert_eq(r(deep.backdropColor[1]), 0x1e, "the outer group does not drive a child of the inner group")
inner:Fire("OnEnter")
t.assert_eq(r(deep.backdropColor[1]), 0x33, "the nearest group does")
-- SetClasses on the child registers it too
local late = BZ.Box(grp, "w-4 h-4 bg-slate-800")
late:SetClasses("w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
grp:Fire("OnEnter")
t.assert_eq(r(late.backdropColor[1]), 0x33, "SetClasses with group-hover: joins the group")
t.assert_eq(r(gk.backdropColor[1]), 0x33, "and the first child follows as well")
grp:Fire("OnLeave")
-- a child joining while the group is already hovered starts in the right state
grp:Fire("OnEnter")
local joined = BZ.Box(grp, "w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
t.assert_eq(r(joined.backdropColor[1]), 0x33, "a child created while the group is hovered starts hovered")
grp:Fire("OnLeave")
-- a mouse-enabled child takes the mouse from the group: the group stays hovered while the mouse is inside it
local gpar = BZ.Box(UIParent, "group w-32 h-8")
local gkid = BZ.Box(gpar, "w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
gpar:Show()
gpar:Fire("OnEnter")
gpar.mouseOver = true
gpar:Fire("OnLeave")
t.assert_eq(r(gkid.backdropColor[1]), 0x33, "leaving onto a child keeps the group hovered")
gpar.mouseOver = false
for _, f in ipairs(env.frames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 1) end end
t.assert_eq(r(gkid.backdropColor[1]), 0x1e, "and the group is left once the mouse is outside it")

-- group-focus: and group-active: mirror the group's focus and pressed state
local gg = BZ.Box(UIParent, "group w-32 h-8")
local gc = BZ.Box(gg, "w-4 h-4 bg-slate-800 group-focus:bg-slate-700 group-active:bg-slate-600")
t.assert_eq(gc.mouse, nil, "group-focus/group-active children do not capture the mouse")
gg:SetFocused(true)
t.assert_eq(r(gc.backdropColor[1]), 0x33, "child follows the group's focus")
gg:SetFocused(false)
t.assert_eq(r(gc.backdropColor[1]), 0x1e, "and its loss")
gg:Fire("OnEnter")
gg:Fire("OnMouseDown")
t.assert_eq(r(gc.backdropColor[1]), 0x47, "child follows the group being pressed")
gg:Fire("OnMouseUp")
t.assert_eq(r(gc.backdropColor[1]), 0x1e, "and released")
gg:Fire("OnLeave")
local gb = BZ.Button(gg, "w-8 h-4 bg-slate-800", { text = "b" })
local ga = BZ.Box(gb, "w-4 h-4 bg-slate-800 group-active:bg-slate-600")
t.assert_eq(ga.mouse, nil, "a group-active child of a button does not capture the mouse")
-- a stack of group states needs all of them
local gst = BZ.Box(gg, "w-4 h-4 bg-slate-800 group-hover:group-focus:bg-slate-500")
gg:SetFocused(true)
t.assert_eq(r(gst.backdropColor[1]), 0x1e, "a group stack needs every state")
gg:Fire("OnEnter")
t.assert_eq(r(gst.backdropColor[1]), 0x64, "and applies once all hold")
gg:Fire("OnLeave")
gg:SetFocused(false)

-- pressing a group and moving onto a child keeps it pressed; removing the group class frees members
local pg = BZ.Box(UIParent, "group w-32 h-8")
local pk = BZ.Box(pg, "w-4 h-4 bg-slate-800 group-active:bg-slate-600")
pg:Show()
pg:Fire("OnEnter")
pg:Fire("OnMouseDown")
pg.mouseOver = true
pg:Fire("OnLeave")
t.assert_eq(r(pk.backdropColor[1]), 0x47, "moving onto a child keeps group-active")
pg.mouseOver = false
pg:SetClasses("w-32 h-8")
t.assert_eq(r(pk.backdropColor[1]), 0x1e, "a member goes plain when its group loses the group class")
pg:Fire("OnEnter")
t.assert_eq(r(pk.backdropColor[1]), 0x1e, "and is no longer driven by it")

-- dropping group-hover: leaves the group, and a hidden group is not hovered when shown again
local stale = BZ.Box(grp, "w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
grp:Fire("OnEnter")
stale:SetClasses("w-4 h-4 bg-slate-800")
grp:Fire("OnLeave")
stale:SetClasses("w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
t.assert_eq(r(stale.backdropColor[1]), 0x1e, "state from an earlier hover does not stick after SetClasses")
local hg = BZ.Box(UIParent, "group w-32 h-8")
local hk = BZ.Box(hg, "w-4 h-4 bg-slate-800 group-hover:bg-slate-700")
hg:Fire("OnEnter")
hg:Fire("OnHide")
t.assert_eq(r(hk.backdropColor[1]), 0x1e, "hiding the group ends the hover")

-- A border colour can be swapped at runtime (item quality borders)
local qbox = BZ.Box(UIParent, "w-9 h-9 bg-slate-900 border-2 border-item-poor")
t.assert_eq(r(qbox.backdropBorderColor[1]), 0x9d, "border-item-poor sets the border colour")
qbox:SetClasses("w-9 h-9 bg-slate-900 border-2 border-item-epic")
t.assert_eq(r(qbox.backdropBorderColor[1]), 0xa3, "SetClasses swaps the border colour (epic)")
t.assert_eq(r(qbox.backdropBorderColor[3]), 0xee, "and its blue channel")
qbox:SetClasses("w-9 h-9 bg-slate-900 border-2 border-item-uncommon hover:border-white")
t.assert_eq(r(qbox.backdropBorderColor[2]), 0xff, "swapping again keeps a hover: border variant working")
qbox:Fire("OnEnter")
t.assert_eq(r(qbox.backdropBorderColor[1]), 0xff, "hover: border applies after the swap")
qbox:Fire("OnLeave")
t.assert_eq(r(qbox.backdropBorderColor[1]), 0x1e, "and returns to the swapped colour on leave")

-- Icon: a texture inside a styled frame
local icon = BZ.Icon(UIParent, "w-9 h-9 bg-slate-900 border-2 border-item-rare", { texture = "Interface\\Icons\\INV_Misc_QuestionMark", texCoord = { 0.08, 0.92, 0.08, 0.92 } })
t.assert_eq(icon.width .. "x" .. icon.height, "36x36", "Icon sizes the frame")
t.assert_eq(icon:GetTexture(), "Interface\\Icons\\INV_Misc_QuestionMark", "Icon sets the texture from opts")
t.assert_eq(icon.icon.texCoord[1], 0.08, "Icon sets texCoord from opts")
t.assert_eq(icon.icon.points[1][4], 2, "the picture sits inside the 2px border")
icon:SetTexture("Interface\\Icons\\Spell_Nature_Heal")
t.assert_eq(icon:GetTexture(), "Interface\\Icons\\Spell_Nature_Heal", "SetTexture changes the picture")
icon:SetDesaturated(true)
t.assert_eq(icon.icon.desaturated, true, "SetDesaturated reaches the texture")
icon:SetClasses("w-9 h-9 bg-slate-900 border border-item-epic")
t.assert_eq(icon.icon.points[1][4], 1, "SetClasses re-fits the picture to the new border width")
t.assert_eq(r(icon.backdropBorderColor[1]), 0xa3, "and swaps the border colour")

-- SetClasses swaps styles, and hooks are not duplicated
box = BZ.Box(UIParent, "bg-slate-800")
box:SetClasses("bg-slate-700 hover:bg-slate-600")
t.assert_eq(r(box.backdropColor[1]), 0x33, "SetClasses re-applies")
box:SetClasses("bg-slate-700 hover:bg-slate-500")
t.assert_eq(#box.hooks.OnEnter, 1, "hover hooks are installed once")
box:Fire("OnEnter")
t.assert_eq(r(box.backdropColor[1]), 0x64, "latest hover class wins after SetClasses")

---------------------------------------------------------------------------
-- Text
---------------------------------------------------------------------------
local parentFrame = CreateFrame("Frame")
local fs = BZ.Text(parentFrame, "text-lg text-amber-400", "Hello")
t.assert_eq(fs:GetText(), "Hello", "Text sets the string")
t.assert_eq(fs.font[2], 18, "Text applies size")
t.assert_eq(r(fs.textColor[1]), 0xfb, "Text applies colour")

---------------------------------------------------------------------------
-- Button
---------------------------------------------------------------------------
local clicks = 0
local btn = BZ.Button(UIParent, "w-24 h-6 bg-slate-800 text-white hover:bg-slate-700 active:bg-slate-600 disabled:bg-slate-900 disabled:text-slate-500", { text = "OK" })
btn:SetScript("OnClick", function() clicks = clicks + 1 end)
t.assert_eq(btn:GetText(), "OK", "Button shows its text")
t.assert_eq(r(btn.backdropColor[1]), 0x1e, "Button base colour")

btn:Fire("OnEnter")
t.assert_eq(r(btn.backdropColor[1]), 0x33, "Button hover colour")
btn:Fire("OnMouseDown")
t.assert_eq(r(btn.backdropColor[1]), 0x47, "Button pressed uses active:")
btn:Fire("OnMouseUp")
t.assert_eq(r(btn.backdropColor[1]), 0x33, "Button back to hover after release")
btn:Fire("OnLeave")
t.assert_eq(r(btn.backdropColor[1]), 0x1e, "Button back to base after leave")

btn:Disable()
t.assert_eq(btn.enabled, false, "Disable still disables the real button")
t.assert_eq(r(btn.backdropColor[1]), 0x0f, "Disabled colour")
t.assert_eq(r(btn.label.textColor[1]), 0x64, "Disabled text colour")
btn:Fire("OnEnter")
t.assert_eq(r(btn.backdropColor[1]), 0x0f, "Disabled beats hover")
btn:Enable()
t.assert_eq(btn.enabled, true, "Enable re-enables the real button")
t.assert_eq(r(btn.backdropColor[1]), 0x33, "Enabled and hovered again")

btn:SetEnabled(false)
t.assert_eq(btn.enabled, false, "SetEnabled(false) disables")
btn:SetEnabled(true)
t.assert_eq(btn.enabled, true, "SetEnabled(true) enables")

-- LockHighlight marks a current/selected state through active:
btn:Fire("OnLeave")
btn:LockHighlight()
t.assert_eq(r(btn.backdropColor[1]), 0x47, "LockHighlight applies active:")
btn:Fire("OnMouseDown")
btn:Fire("OnMouseUp")
t.assert_eq(r(btn.backdropColor[1]), 0x47, "release does not clear a locked highlight")
btn:UnlockHighlight()
t.assert_eq(r(btn.backdropColor[1]), 0x1e, "UnlockHighlight clears active:")

btn:SetText("Cancel")
t.assert_eq(btn:GetText(), "Cancel", "SetText updates the label")

-- unknown classes do not break widgets
local ok = pcall(BZ.Box, UIParent, "banana p-2")
t.assert_eq(ok, true, "unknown classes do not raise")


---------------------------------------------------------------------------
-- Flex containers: Add, auto-fit, relayout
---------------------------------------------------------------------------
local function pt(frame)
  local p = frame.points[#frame.points]
  return p and (p[1] .. ":" .. tostring(p[4]) .. "," .. tostring(p[5])) or "none"
end

local row = BZ.Box(UIParent, "flex gap-2 p-1")
local c1 = BZ.Box(row, "w-8 h-4")
local c2 = BZ.Box(row, "w-4 h-6")
row:Add(c1)
row:Add(c2)
t.assert_eq(pt(c1), "TOPLEFT:4,-4", "first child sits at the padding offset")
t.assert_eq(pt(c2), "TOPLEFT:44,-4", "second child follows after width and gap")
t.assert_eq(#c1.points, 1, "child is re-anchored, not anchored twice")
t.assert_eq(row.width .. "x" .. row.height, "64x32", "container fits its content when it has no size classes")

-- explicit size is kept
local fixed = BZ.Box(UIParent, "flex w-32 h-16 justify-end")
local f1 = BZ.Box(fixed, "w-8 h-4")
fixed:Add(f1)
t.assert_eq(fixed.width .. "x" .. fixed.height, "128x64", "explicit size is not overwritten")
t.assert_eq(pt(f1), "TOPLEFT:96,0", "justify-end places the child at the right edge")

-- percentage and min/max sizes
local pbox = BZ.Box(UIParent, "flex w-[200px] h-[100px] p-[10px]")
local pc = BZ.Box(pbox, "w-1/2 h-full")
local fixedKid = BZ.Box(pbox, "w-4 h-4")
pbox:Add(pc)
pbox:Add(fixedKid)
t.assert_eq(pc.width .. "x" .. pc.height, "90.0x80", "flex child percentages use the inner size")
t.assert_eq(pt(pc), "TOPLEFT:10,-10", "percentage child is positioned")
t.assert_eq(pt(fixedKid), "TOPLEFT:100.0,-10", "the next child follows the resolved width")
pbox.width = 100
pbox:Fire("OnSizeChanged", 100, 100)
t.assert_eq(pc.width, 40, "flex child follows when the container resizes")
t.assert_eq(pt(fixedKid), "TOPLEFT:50.0,-10", "and the layout runs again")

local abox = BZ.Box(UIParent, "flex")
local ac = BZ.Box(abox, "w-full h-4")
abox:Add(ac)
t.assert_eq(abox.width, 0, "a container that fits its content ignores a percentage child")

local mbox = BZ.Box(UIParent, "flex min-w-[100px] max-h-[10px]")
local mc = BZ.Box(mbox, "w-4 h-8")
mbox:Add(mc)
t.assert_eq(mbox.width .. "x" .. mbox.height, "100x10", "min/max clamp a container that fits its content")

-- stretch sizes the children on the cross axis
local stretch = BZ.Box(UIParent, "flex items-stretch h-10")
local s1 = BZ.Box(stretch, "w-8 h-4")
stretch:Add(s1)
t.assert_eq(s1.height, 40, "items-stretch sets the child height")
t.assert_eq(s1.width, 32, "items-stretch keeps the child width")

-- non-flex boxes do not position children
local plain = BZ.Box(UIParent, "w-32 h-16 p-2")
local p1 = BZ.Box(plain, "w-8 h-4")
plain:Add(p1)
t.assert_eq(#p1.points, 0, "a box without flex does not anchor its children")

-- relayout follows SetClasses and state variants
local dyn = BZ.Box(UIParent, "flex gap-1 hover:gap-4")
local d1 = BZ.Box(dyn, "w-8 h-4")
local d2 = BZ.Box(dyn, "w-8 h-4")
dyn:Add(d1)
dyn:Add(d2)
t.assert_eq(pt(d2), "TOPLEFT:36,0", "base gap-1")
dyn:Fire("OnEnter")
t.assert_eq(pt(d2), "TOPLEFT:48,0", "hover:gap-4 re-lays out")
dyn:Fire("OnLeave")
t.assert_eq(pt(d2), "TOPLEFT:36,0", "back to the base gap on leave")
dyn:SetClasses("flex flex-col gap-2")
t.assert_eq(pt(d2), "TOPLEFT:0,-24", "SetClasses re-lays out (column, gap-2)")

-- text children are measured through their string size
local label = BZ.Box(UIParent, "flex gap-2")
local fsA = label:CreateFontString()
fsA.stringWidth, fsA.stringHeight = 30, 10
local boxB = BZ.Box(label, "w-4 h-4")
label:Add(fsA)
label:Add(boxB)
t.assert_eq(pt(boxB), "TOPLEFT:38,0", "a font string child is measured with GetStringWidth")

-- Relayout can be called after children change size
boxB:SetWidth(100)
label:Relayout()
t.assert_eq(label.width, 138, "Relayout re-measures: 30 + 8 gap + 100")

---------------------------------------------------------------------------
-- Case transform through Text and Button
---------------------------------------------------------------------------
local up = BZ.Text(CreateFrame("Frame"), "uppercase", "hello")
t.assert_eq(up:GetText(), "HELLO", "Text applies uppercase to its initial string")
up:SetText("abc")
t.assert_eq(up:GetText(), "ABC", "Text applies uppercase to later strings")

local cb = BZ.Button(UIParent, "uppercase hover:lowercase", { text = "ok" })
t.assert_eq(cb:GetText(), "OK", "Button label is uppercased")
cb:SetText("cancel")
t.assert_eq(cb:GetText(), "CANCEL", "SetText is transformed")
cb:Fire("OnEnter")
t.assert_eq(cb:GetText(), "cancel", "hover:lowercase changes the label on hover")
cb:Fire("OnLeave")
t.assert_eq(cb:GetText(), "CANCEL", "and back on leave")

-- a hover text colour does not stick after the mouse leaves
local hc = BZ.Button(UIParent, "hover:text-amber-400", { text = "x" })
local before = hc.label.textColor[1] .. "," .. hc.label.textColor[2]
hc:Fire("OnEnter")
t.assert_eq(r(hc.label.textColor[1]), 0xfb, "hover text colour applies")
hc:Fire("OnLeave")
t.assert_eq(hc.label.textColor[1] .. "," .. hc.label.textColor[2], before, "text colour returns to the font object's colour on leave")

-- Text can be sized and restyled with classes only
local sized = BZ.Text(CreateFrame("Frame"), "w-24 h-8 text-center align-middle text-sm", "x")
t.assert_eq(sized.width .. "x" .. sized.height, "96x32", "Text takes w-* and h-* classes")
t.assert_eq(sized.justifyH .. "/" .. sized.justifyV, "CENTER/MIDDLE", "alignment classes apply to Text")
sized:SetClasses("w-12 text-right")
t.assert_eq(sized.width .. "x" .. sized.height, "48x0", "SetClasses re-styles Text; a dropped size class returns to auto (0)")
t.assert_eq(sized.justifyH, "RIGHT", "SetClasses changes alignment")

-- a button's own size classes do not resize its label
local sb = BZ.Button(UIParent, "w-24 h-6", { text = "x" })
t.assert_eq(sb.label.width, nil, "Button size classes are not copied to the label")


-- margins on children of a flex container
local mrow = BZ.Box(UIParent, "flex")
local m1 = BZ.Box(mrow, "w-8 h-4 mr-2")
local m2 = BZ.Box(mrow, "w-4 h-6 ml-1 mt-2")
mrow:Add(m1)
mrow:Add(m2)
t.assert_eq(pt(m1), "TOPLEFT:0,0", "first child without a left margin stays at the edge")
t.assert_eq(pt(m2), "TOPLEFT:44,-8", "second child follows width, right margin, left margin and its top margin")
t.assert_eq(mrow.width .. "x" .. mrow.height, "60x32", "the container fits the outer sizes")
local arow = BZ.Box(UIParent, "flex w-32")
local a1 = BZ.Box(arow, "w-8 h-4 ml-auto")
arow:Add(a1)
t.assert_eq(a1.points[#a1.points][4] == 96, true, "ml-auto pushes the child to the end of the container") -- numeric: 96 may be a float
-- margins on text
local mtext = BZ.Box(UIParent, "flex")
local mt1 = BZ.Text(mtext, "w-8 h-4 ml-2", "x")
mtext:Add(mt1)
t.assert_eq(pt(mt1), "TOPLEFT:8,0", "text children respect margins too")

-- space-x skips hidden and absolute children
local sp = BZ.Box(UIParent, "flex space-x-2")
local sp1 = BZ.Box(sp, "w-8 h-4")
local sp2 = BZ.Box(sp, "w-8 h-4 hidden")
local sp3 = BZ.Box(sp, "absolute w-8 h-4")
local sp4 = BZ.Box(sp, "w-4 h-4")
for _, c in ipairs({ sp1, sp2, sp3, sp4 }) do sp:Add(c) end
t.assert_eq(pt(sp4), "TOPLEFT:40,0", "the space is added once: hidden and absolute children are not in the flow")
t.assert_eq(sp.width, 56, "and the container fits only the children in the flow")

-- first: and last: follow the position among the flow children of a flex container
local fl = BZ.Box(UIParent, "flex gap-1")
local fl1 = BZ.Box(fl, "w-8 h-4 bg-slate-800 first:bg-slate-700 last:bg-slate-600")
local fl2 = BZ.Box(fl, "w-8 h-4 bg-slate-800 first:bg-slate-700 last:bg-slate-600")
local fl3 = BZ.Box(fl, "w-8 h-4 bg-slate-800 first:bg-slate-700 last:bg-slate-600")
fl:Add(fl1)
t.assert_eq(r(fl1.backdropColor[1]), 0x47, "a lone child is first and last; last: is the later state and wins")
fl:Add(fl2)
t.assert_eq(r(fl1.backdropColor[1]), 0x33, "first child gets first:")
t.assert_eq(r(fl2.backdropColor[1]), 0x47, "second child gets last: while it is the last one")
fl:Add(fl3)
t.assert_eq(r(fl2.backdropColor[1]), 0x1e, "a middle child is plain again when a third is added")
t.assert_eq(r(fl3.backdropColor[1]), 0x47, "the new last child gets last:")
t.assert_eq(fl1.mouse, nil, "first:/last: do not capture the mouse")
-- hidden and absolute children still count, as :first-child does in CSS
local fh = BZ.Box(UIParent, "flex")
local fh1 = BZ.Box(fh, "w-8 h-4 hidden")
local fh2 = BZ.Box(fh, "w-8 h-4 bg-slate-800 first:bg-slate-700")
local fh3 = BZ.Box(fh, "absolute w-8 h-4 bg-slate-800 last:bg-slate-700")
for _, c in ipairs({ fh1, fh2, fh3 }) do fh:Add(c) end
t.assert_eq(r(fh2.backdropColor[1]), 0x1e, "a hidden first child still counts, so the next one is not first")
t.assert_eq(r(fh3.backdropColor[1]), 0x33, "an absolute last child is still last")
-- a plain (non-flex) parent never sets them
local pl = BZ.Box(UIParent, "")
local pl1 = BZ.Box(pl, "w-8 h-4 bg-slate-800 first:bg-slate-700")
pl:Add(pl1)
t.assert_eq(r(pl1.backdropColor[1]), 0x1e, "no first: without a flex parent")
-- stacks with hover
local only = BZ.Box(UIParent, "flex")
local o1 = BZ.Box(only, "w-8 h-4 bg-slate-800 first:hover:bg-slate-500")
only:Add(o1)
o1:Fire("OnEnter")
t.assert_eq(r(o1.backdropColor[1]), 0x64, "first:hover: applies to the first child while hovered")

-- first:hidden hides the first child and stays hidden (no feedback loop)
local fx = BZ.Box(UIParent, "flex")
local fx1 = BZ.Box(fx, "w-8 h-4 first:hidden")
local fx2 = BZ.Box(fx, "w-8 h-4 bg-slate-800 first:bg-slate-700")
fx:Add(fx1)
fx:Add(fx2)
t.assert_eq(fx1:IsShown(), false, "first:hidden hides the first child")
t.assert_eq(fx.width, 32, "and the hidden child takes no space")
-- children without first/last classes are not repainted when their position changes
local paints = 0
local fp = BZ.Box(UIParent, "flex")
local plainKid = BZ.Box(fp, "w-8 h-4 bg-slate-800 hover:bg-slate-700")
local nativePaint = plainKid.SetBackdropColor
plainKid.SetBackdropColor = function(self, ...) paints = paints + 1; return nativePaint(self, ...) end
fp:Add(plainKid)
local before = paints
fp:Add(BZ.Box(fp, "w-8 h-4"))
t.assert_eq(paints, before, "a child with no first:/last: class is not repainted")
-- when the container stops being flex, first:/last: stop applying
local fc = BZ.Box(UIParent, "flex")
local fc1 = BZ.Box(fc, "w-8 h-4 bg-slate-800 first:bg-slate-700")
fc:Add(fc1)
t.assert_eq(r(fc1.backdropColor[1]), 0x33, "first: applies in a flex container")
fc:SetClasses("p-2")
t.assert_eq(r(fc1.backdropColor[1]), 0x1e, "first: stops applying when the container is no longer flex")

-- absolute children are out of the flex flow
local flow = BZ.Box(UIParent, "flex gap-2")
local inFlow = BZ.Box(flow, "w-8 h-4")
local floating = BZ.Box(flow, "absolute top-1 left-1 w-20 h-20")
flow:Add(inFlow)
flow:Add(floating)
t.assert_eq(flow.width .. "x" .. flow.height, "32x16", "the container fits only the children that are in the flow")
t.assert_eq(floating.points[1][1] .. ":" .. floating.points[1][4] .. "," .. floating.points[1][5], "TOPLEFT:4,-4", "the absolute child positions itself")
t.assert_eq(#floating.points, 1, "and is not re-anchored by the flex layout")

-- hidden children are out of the flex flow (display: none)
local hflow = BZ.Box(UIParent, "flex gap-2")
local shown = BZ.Box(hflow, "w-8 h-4")
local gone = BZ.Box(hflow, "hidden w-8 h-4")
hflow:Add(shown)
hflow:Add(gone)
t.assert_eq(hflow.width, 32, "a hidden child takes no space")
t.assert_eq(gone:IsShown(), false, "and is hidden")

-- flex-1 / grow / shrink on children of a flex container
local grow = BZ.Box(UIParent, "flex w-32 gap-2")
local gText = grow:CreateFontString()
gText.stringWidth, gText.stringHeight = 30, 10
local gFill = BZ.Box(grow, "flex-1 h-4")
grow:Add(gText)
grow:Add(gFill)
t.assert_eq(gFill.width, 90, "flex-1 takes what the fixed child and the gap leave (128 - 30 - 8)")
t.assert_eq(pt(gFill), "TOPLEFT:38,0", "and sits after the text and the gap")
grow:SetClasses("flex w-16 gap-2")
t.assert_eq(gFill.width, 26, "a smaller container shrinks it again: the size it was given is not read back as its content")
grow:SetClasses("flex w-32 gap-2")
t.assert_eq(gFill.width, 90, "and a larger one grows it again")

-- a child with no width class is never squeezed below its content
local floorRow = BZ.Box(UIParent, "flex w-8")
local fText = BZ.Text(floorRow, "flex-1", "abcdef")
fText.stringWidth, fText.stringHeight = 50, 10
floorRow:Add(fText)
t.assert_eq(fText.width, nil, "flex-1 text keeps its string width when the container is too small")

-- a child with a width class may shrink
local shrinkRow = BZ.Box(UIParent, "flex w-5")
local sk1 = BZ.Box(shrinkRow, "w-8 h-4 shrink")
local sk2 = BZ.Box(shrinkRow, "w-8 h-4 shrink")
shrinkRow:Add(sk1)
shrinkRow:Add(sk2)
t.assert_eq(string.format("%g,%g", sk1.width, sk2.width), "10,10", "two w-8 children with shrink share a w-5 container")

-- the client keeps sizes as single-precision floats: GetWidth is not exactly what SetWidth got
local fl = BZ.Box(UIParent, "flex w-[420px] gap-2")
local fl1 = BZ.Box(fl, "w-8 h-5")
local fl2 = BZ.Box(fl, "flex-1 h-5")
local fl3 = BZ.Box(fl, "w-8 h-5")
for _, c in ipairs({ fl1, fl2, fl3 }) do
  local setWidth = c.SetWidth
  c.SetWidth = function(self, w) setWidth(self, w + 0.00003) end -- stored slightly off
end
fl:Add(fl1)
fl:Add(fl2)
fl:Add(fl3)
t.assert_eq(math.floor(fl2.width + 0.5), 340, "flex-1 leaves room for the siblings added after it (420 - 64 - 16)")
fl:Relayout()
t.assert_eq(math.floor(fl2.width + 0.5), 340, "and again after a relayout")
fl:SetClasses("flex w-[220px] gap-2")
t.assert_eq(math.floor(fl2.width + 0.5), 140, "a smaller container shrinks it: the stored size is not its content size")

-- flex-wrap on a Box: lines break at the container width, and SetClasses re-wraps
local wrap = BZ.Box(UIParent, "flex flex-wrap w-10 gap-1")
local w1, w2, w3 = BZ.Box(wrap, "w-4 h-4"), BZ.Box(wrap, "w-4 h-4"), BZ.Box(wrap, "w-4 h-4")
wrap:Add(w1)
wrap:Add(w2)
wrap:Add(w3)
t.assert_eq(pt(w2), "TOPLEFT:20,0", "the second child fits next to the first (16 + 4 + 16 of 40)")
t.assert_eq(pt(w3), "TOPLEFT:0,-20", "the third wraps onto a new line, 4px gap-y below")
t.assert_eq(wrap.width .. "x" .. wrap.height, "40x36", "the box keeps its width and fits the two lines")
wrap:SetClasses("flex flex-wrap w-20 gap-1")
t.assert_eq(pt(w3), "TOPLEFT:40,0", "a wider box (80) puts all three on one line")
t.assert_eq(wrap.width .. "x" .. wrap.height, "80x16", "and the height follows")

---------------------------------------------------------------------------
-- Contrast warnings (Config.STRICT only)
---------------------------------------------------------------------------
local cLines = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) cLines[#cLines + 1] = msg end }

BZ.Button(UIParent, "bg-white text-[#777777]", { text = "x" })
t.assert_eq(#cLines, 0, "STRICT off: no contrast report")
BZ.Config.STRICT = true
BZ.Button(UIParent, "bg-white text-[#777777]", { text = "x" })
t.assert_eq(#cLines, 1, "STRICT on: low contrast is reported")
t.assert_eq(cLines[1]:find("contrast", 1, true) ~= nil and cLines[1]:find("bg-white text-[#777777]", 1, true) ~= nil, true, "the report names the ratio and the classes")
BZ.Button(UIParent, "bg-white text-[#777777]", { text = "y" })
t.assert_eq(#cLines, 1, "the same classes are reported once")
BZ.Button(UIParent, "bg-white text-black", { text = "z" })
t.assert_eq(#cLines, 1, "good contrast is not reported")
local cb2 = BZ.Button(UIParent, "bg-white text-black hover:bg-black", { text = "z" })
t.assert_eq(#cLines, 1, "the base state is fine")
cb2:Fire("OnEnter")
t.assert_eq(#cLines, 2, "a state that ends in low contrast is reported when it is reached")
cb2:Fire("OnLeave")
cb2:Fire("OnEnter")
t.assert_eq(#cLines, 2, "and only once")
BZ.Config.STRICT = false
DEFAULT_CHAT_FRAME = nil

t.finish()
