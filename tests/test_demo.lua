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
dofile(dir .. "/../tailwindlua/Config.lua")
TailwindLUA.Config.DEMO = true
for i = 2, #FILES do dofile(dir .. "/../tailwindlua/" .. FILES[i]) end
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

-- ENABLED = false wins over DEMO
fakes.install()
TailwindLUA = nil
dofile(dir .. "/../tailwindlua/Config.lua")
TailwindLUA.Config.DEMO = true
TailwindLUA.Config.ENABLED = false
for i = 2, #FILES do dofile(dir .. "/../tailwindlua/" .. FILES[i]) end
t.assert_eq(SlashCmdList.TWDEMO, nil, "ENABLED = false disables the demo too")

t.finish()
