local here = arg and arg[0] or "tests/test_widgets.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Parser.lua", "Style.lua", "Apply.lua", "Widgets.lua" }
local function r(c) return math.floor(c * 255 + 0.5) end

---------------------------------------------------------------------------
-- ENABLED = false: no widget API
---------------------------------------------------------------------------
fakes.install()
TailwindLUA = nil
dofile(dir .. "/../tailwindlua/Config.lua")
TailwindLUA.Config.ENABLED = false
for i = 2, #FILES do dofile(dir .. "/../tailwindlua/" .. FILES[i]) end
t.assert_eq(TailwindLUA.Box, nil, "ENABLED = false creates no Box")
t.assert_eq(TailwindLUA.Button, nil, "ENABLED = false creates no Button")
t.assert_eq(type(TailwindLUA.Parser.Parse), "function", "parser stays available when disabled")

---------------------------------------------------------------------------
-- Box
---------------------------------------------------------------------------
local env = fakes.install()
local TW = t.load(FILES)

local box = TW.Box(UIParent, "w-16 h-8 bg-slate-800 border border-slate-600")
t.assert_eq(box.width .. "x" .. box.height, "64x32", "Box applies size")
t.assert_eq(r(box.backdropColor[1]), 0x1e, "Box applies bg")
t.assert_eq(box.mouse, nil, "Box without state variants does not capture the mouse")

local named = TW.Box(UIParent, "p-1", { name = "TWTestBox" })
t.assert_eq(named.name, "TWTestBox", "Box passes the frame name")

-- hover variant
local hbox = TW.Box(UIParent, "bg-slate-800 hover:bg-slate-700")
t.assert_eq(hbox.mouse, true, "Box with hover: enables the mouse")
hbox:Fire("OnEnter")
t.assert_eq(r(hbox.backdropColor[1]), 0x33, "hover colour on enter")
hbox:Fire("OnLeave")
t.assert_eq(r(hbox.backdropColor[1]), 0x1e, "base colour on leave")

-- SetClasses swaps styles, and hooks are not duplicated
box = TW.Box(UIParent, "bg-slate-800")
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
local fs = TW.Text(parentFrame, "text-lg text-amber-400", "Hello")
t.assert_eq(fs:GetText(), "Hello", "Text sets the string")
t.assert_eq(fs.font[2], 18, "Text applies size")
t.assert_eq(r(fs.textColor[1]), 0xfb, "Text applies colour")

---------------------------------------------------------------------------
-- Button
---------------------------------------------------------------------------
local clicks = 0
local btn = TW.Button(UIParent, "w-24 h-6 bg-slate-800 text-white hover:bg-slate-700 active:bg-slate-600 disabled:bg-slate-900 disabled:text-slate-500", { text = "OK" })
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
local ok = pcall(TW.Box, UIParent, "banana p-2")
t.assert_eq(ok, true, "unknown classes do not raise")

t.finish()
