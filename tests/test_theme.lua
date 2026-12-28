local here = arg and arg[0] or "tests/test_theme.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local FILES = { "Config.lua", "Tokens.lua", "Values.lua", "Size.lua", "Parser.lua", "Theme.lua" }
local function fresh()
  local BZ = t.load(FILES)
  return BZ, BZ.Theme, BZ.Tokens, BZ.Parser
end

local function fails(fn)
  local ok, err = pcall(fn)
  return not ok, tostring(err)
end

-- flat colours, hex and rgb()
do
  local BZ, Theme, T = fresh()
  t.assert_eq(T.Color("brand"), nil, "brand is unknown before Extend")
  Theme.Extend({ colors = { brand = "#1e293b", accent = "rgb(255, 0, 0)" } })
  t.assert_color(T.Color("brand"), { 0x1e / 255, 0x29 / 255, 0x3b / 255, 1 }, "flat hex colour")
  t.assert_color(T.Color("accent"), { 1, 0, 0, 1 }, "flat rgb() colour")
  t.assert_color(T.Color("brand", 50), { 0x1e / 255, 0x29 / 255, 0x3b / 255, 0.5 }, "custom colour with opacity")
  t.assert_color(T.Color("white"), { 1, 1, 1, 1 }, "built-in colours still work")
end

-- override of a built-in name
do
  local _, Theme, T = fresh()
  Theme.Extend({ colors = { ["slate-800"] = "#ff0000" } })
  t.assert_color(T.Color("slate-800"), { 1, 0, 0, 1 }, "a built-in colour can be overridden")
  t.assert_color(T.Color("slate-700"), { 0x33 / 255, 0x41 / 255, 0x55 / 255, 1 }, "its neighbours are untouched")
end

-- the result is a fresh table each time (callers may change the alpha)
do
  local _, Theme, T = fresh()
  Theme.Extend({ colors = { brand = "#102030" } })
  local a = T.Color("brand")
  a[4] = 0.1
  t.assert_eq(T.Color("brand")[4], 1, "mutating a result does not change the theme")
end

-- classes use custom colours, with the /opacity suffix
do
  local _, Theme, _, P = fresh()
  Theme.Extend({ colors = { brand = "#ff0000" } })
  local r = P.Parse("bg-brand text-brand border-brand bg-brand/50")
  t.assert_eq(#r.unknown, 0, "custom colour classes are recognised")
  t.assert_color(r.base.bg, { 1, 0, 0, 0.5 }, "bg-brand/50 sets the opacity")
  t.assert_color(r.base.textColor, { 1, 0, 0, 1 }, "text-brand")
  t.assert_color(r.base.borderColor, { 1, 0, 0, 1 }, "border-brand")
end

-- the parser cache is dropped by Extend
do
  local _, Theme, _, P = fresh()
  local before = P.Parse("bg-brand")
  t.assert_eq(#before.unknown, 1, "bg-brand is unknown before Extend")
  Theme.Extend({ colors = { brand = "#00ff00" } })
  local after = P.Parse("bg-brand")
  t.assert_eq(#after.unknown, 0, "bg-brand is known after Extend (cache cleared)")
  t.assert_color(after.base.bg, { 0, 1, 0, 1 }, "and has the new colour")
end

-- a later Extend wins
do
  local _, Theme, T = fresh()
  Theme.Extend({ colors = { brand = "#ff0000" } })
  Theme.Extend({ colors = { brand = "#0000ff" } })
  t.assert_color(T.Color("brand"), { 0, 0, 1, 1 }, "the last Extend wins")
end

t.finish()
