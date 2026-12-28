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

-- nested colours flatten like Tailwind: DEFAULT, named and numbered shades
do
  local _, Theme, T, P = fresh()
  Theme.Extend({ colors = {
    brand = { DEFAULT = "#ff0000", light = "#00ff00", ["500"] = "#0000ff", deep = { dark = "#010203" } },
    slate = { ["800"] = "#123456" },
  } })
  t.assert_color(T.Color("brand"), { 1, 0, 0, 1 }, "DEFAULT gives the bare name")
  t.assert_color(T.Color("brand-light"), { 0, 1, 0, 1 }, "named shade")
  t.assert_color(T.Color("brand-500"), { 0, 0, 1, 1 }, "numbered shade")
  t.assert_color(T.Color("brand-deep-dark"), { 1 / 255, 2 / 255, 3 / 255, 1 }, "deeper nesting joins with dashes")
  t.assert_color(T.Color("slate-800"), { 0x12 / 255, 0x34 / 255, 0x56 / 255, 1 }, "a partial family override changes one shade")
  t.assert_color(T.Color("slate-700"), { 0x33 / 255, 0x41 / 255, 0x55 / 255, 1 }, "and keeps the others")
  t.assert_eq(#P.Parse("bg-brand-light/50").unknown, 0, "nested names work in classes")
end

-- invalid input raises an error naming the key, and applies nothing
do
  local _, Theme, T = fresh()
  local bad, msg = fails(function()
    Theme.Extend({ colors = { good = "#ff0000", broken = "#12" } })
  end)
  t.assert_eq(bad, true, "an invalid colour value raises an error")
  t.assert_eq(msg:find("broken", 1, true) ~= nil, true, "the error names the key")
  t.assert_eq(T.Color("good"), nil, "nothing is applied when one entry is invalid")

  for _, name in ipairs({ "", "a/b", "a[b", "a]b", "a:b", "a b", "-a", "a_b" }) do
    t.assert_eq((fails(function() Theme.Extend({ colors = { [name] = "#ffffff" } }) end)), true,
      "invalid colour name '" .. name .. "' raises")
  end
  t.assert_eq((fails(function() Theme.Extend({ colors = { brand = 5 } }) end)), true, "a non-string colour raises")
  t.assert_eq((fails(function() Theme.Extend("nope") end)), true, "a non-table spec raises")
  t.assert_eq((fails(function() Theme.Extend({ colors = "red" }) end)), true, "a non-table colors raises")
  t.assert_eq((fails(function() Theme.Extend({ colour = {} }) end)), true, "an unknown spec key raises (typo guard)")
  t.assert_eq((fails(function() Theme.Extend({}) end)), false, "an empty spec is fine")
end

-- Config.STRICT reports a name that an earlier Extend already defined
do
  local BZ, Theme = fresh()
  local messages = {}
  DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) messages[#messages + 1] = m end }
  BZ.Config.STRICT = true
  Theme.Extend({ colors = { brand = "#ff0000" } })
  t.assert_eq(#messages, 0, "a first definition is not reported")
  Theme.Extend({ colors = { brand = "#0000ff" } })
  t.assert_eq(#messages, 1, "a second definition is reported under STRICT")
  t.assert_eq(messages[1]:find("brand", 1, true) ~= nil, true, "the report names the colour")
  DEFAULT_CHAT_FRAME = nil
end

t.finish()
