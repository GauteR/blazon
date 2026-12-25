-- Loads the addon exactly as the TOC lists it, in order, so a file missing from the TOC (or listed
-- in the wrong order) fails here even though the other tests use their own file lists.
local here = arg and arg[0] or "tests/test_toc.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local base = dir .. "/../tailwind-lua/"
local files = {}
for line in io.lines(base .. "tailwind-lua.toc") do
  line = line:gsub("\r", "")
  if line ~= "" and not line:match("^##") and not line:match("^#") then
    files[#files + 1] = line
  end
end
t.assert_eq(#files > 0, true, "TOC lists files")

fakes.install()
TailwindLUA = nil
_G.TW = nil
local ok, err = pcall(function()
  for _, file in ipairs(files) do dofile(base .. file) end
end)
t.assert_eq(ok, true, "all TOC files load in order" .. (ok and "" or (": " .. tostring(err))))

local TW = TailwindLUA
for _, name in ipairs({ "Tokens", "Parser", "Style", "Layout", "Apply" }) do
  t.assert_eq(type(TW[name]), "table", "module " .. name .. " is loaded")
end
for _, name in ipairs({ "Box", "Text", "Button", "Panel" }) do
  t.assert_eq(type(TW[name]), "function", "widget " .. name .. " is created")
end
t.assert_eq(getmetatable(TW.Window).__call ~= nil, true, "Window is callable")
t.assert_eq(TW.Config.DEMO, false, "the shipped Config has DEMO off")
t.assert_eq(TW.Config.ENABLED, true, "the shipped Config has ENABLED on")
t.assert_eq(TW.Demo, nil, "no demo module is created with the shipped Config")

-- Short alias: the global TW points at the library when it is free ...
t.assert_eq(_G.TW, _G.TailwindLUA, "global TW is an alias of TailwindLUA")
t.assert_eq(_G.TW and _G.TW.Parser, _G.TailwindLUA.Parser, "the alias exposes the same modules")

-- ... and an existing global TW from another addon is never overwritten
local foreign = { owner = "someone else" }
TailwindLUA = nil
_G.TW = foreign
dofile(base .. "Config.lua")
t.assert_eq(_G.TW, foreign, "an existing global TW is left alone")
t.assert_eq(type(TailwindLUA.Config), "table", "the library itself still loads")

t.finish()
