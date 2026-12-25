local here = arg and arg[0] or "tests/test_demo.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Values.lua", "Parser.lua", "Style.lua", "Layout.lua", "Position.lua", "Case.lua", "Contrast.lua", "Apply.lua", "Widgets.lua", "Presets.lua", "Demo.lua" }

-- DEMO = false (default): nothing registered
fakes.install()
local TW = t.load(FILES)
t.assert_eq(TW.Config.DEMO, false, "DEMO is off by default")
t.assert_eq(SlashCmdList.TWDEMO, nil, "no slash command when DEMO is off")

-- DEMO = true: slash command toggles a window that Escape can close
fakes.install()
TailwindLUA = nil
dofile(dir .. "/../tailwind-lua/Config.lua")
TailwindLUA.Config.DEMO = true
for i = 2, #FILES do dofile(dir .. "/../tailwind-lua/" .. FILES[i]) end
t.assert_eq(type(SlashCmdList.TWDEMO), "function", "slash handler registered when DEMO is on")
t.assert_eq(SLASH_TWDEMO1, "/twdemo", "slash command is /twdemo")

local before = #UISpecialFrames
SlashCmdList.TWDEMO("")
t.assert_eq(#UISpecialFrames, before + 1, "demo window registered for Escape")
local win = TailwindLUA.Demo.frame
t.assert_eq(win ~= nil and win:IsShown(), true, "first call shows the window")
SlashCmdList.TWDEMO("")
t.assert_eq(win:IsShown(), false, "second call hides it")
SlashCmdList.TWDEMO("")
t.assert_eq(#UISpecialFrames, before + 1, "window is built only once")

-- Kitchen sink: tabs switch pages, /twdemo <page> opens a page
local Demo = TailwindLUA.Demo
t.assert_eq(Demo.current, 1, "the first page is selected")
t.assert_eq(Demo.frame.content ~= nil, true, "window has content")
local pagesCount = 0
for i = 1, 20 do
  local ok = Demo.Select(i)
  if ok then pagesCount = pagesCount + 1 end
end
t.assert_eq(pagesCount, 6, "six pages")
t.assert_eq(Demo.Select(99), false, "an unknown page index is refused")
t.assert_eq(Demo.Select("text"), true, "pages can be selected by name")
t.assert_eq(Demo.current, 4, "text is page 4")
SlashCmdList.TWDEMO("position")
t.assert_eq(Demo.current, 5, "/twdemo position opens that page")
t.assert_eq(Demo.frame:IsShown(), true, "and shows the window")
SlashCmdList.TWDEMO("")
t.assert_eq(Demo.frame:IsShown(), false, "no argument toggles")
SlashCmdList.TWDEMO("")

-- Complementary colour (hue + 180 degrees)
local function hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end
t.assert_eq(hex(Demo.Complement({ 1, 0, 0 })), "00ffff", "red <-> cyan")
t.assert_eq(hex(Demo.Complement({ 0, 0, 1 })), "ffff00", "blue <-> yellow")
t.assert_eq(hex(Demo.Complement({ 1, 1, 1 })), "ffffff", "white is its own complement")
t.assert_eq(hex(Demo.Complement({ 0.5, 0.5, 0.5 })), "808080", "grey is its own complement")
t.assert_eq(hex(Demo.Complement(Demo.Complement({ 59 / 255, 130 / 255, 246 / 255 }))), "3b82f6", "the complement of the complement is the colour")

-- ENABLED = false wins over DEMO
fakes.install()
TailwindLUA = nil
dofile(dir .. "/../tailwind-lua/Config.lua")
TailwindLUA.Config.DEMO = true
TailwindLUA.Config.ENABLED = false
for i = 2, #FILES do dofile(dir .. "/../tailwind-lua/" .. FILES[i]) end
t.assert_eq(SlashCmdList.TWDEMO, nil, "ENABLED = false disables the demo too")

t.finish()
