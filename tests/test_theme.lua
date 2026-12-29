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

-- spacing: named and numbered steps, px numbers and px/rem strings
do
  local _, Theme, T, P = fresh()
  t.assert_eq(T.Spacing("gutter"), nil, "gutter is unknown before Extend")
  Theme.Extend({ spacing = { gutter = "1.5rem", ["18"] = "4.5rem", tight = 3, thin = "2px", ["4"] = "10px" } })
  t.assert_eq(T.Spacing("gutter"), 24, "rem string")
  t.assert_eq(T.Spacing("18"), 72, "a numbered step that Tailwind does not have")
  t.assert_eq(T.Spacing("tight"), 3, "a bare number is pixels")
  t.assert_eq(T.Spacing("thin"), 2, "px string")
  t.assert_eq(T.Spacing("4"), 10, "a built-in step can be overridden")
  t.assert_eq(T.Spacing("5"), 20, "other built-in steps are untouched")

  local r = P.Parse("p-gutter px-tight mt-18 -ml-gutter")
  t.assert_eq(#r.unknown, 0, "custom spacing works in padding and margin")
  t.assert_eq(r.base.padding.top, 24, "p-gutter")
  t.assert_eq(r.base.padding.left, 3, "px-tight overrides one side")
  t.assert_eq(r.base.margin.top, 72, "mt-18")
  t.assert_eq(r.base.margin.left, -24, "-ml-gutter")
end
do
  local _, Theme, _, P = fresh()
  Theme.Extend({ spacing = { gutter = "1.5rem", tight = 3, thin = "2px" } })
  local function one(cls) return P.Parse(cls).base end
  t.assert_eq(one("w-gutter").width, 24, "w-gutter")
  t.assert_eq(one("h-thin").height, 2, "h-thin")
  local sz = one("size-gutter")
  t.assert_eq(sz.width == 24 and sz.height == 24, true, "size-gutter")
  t.assert_eq(one("min-w-gutter").minWidth, 24, "min-w-gutter")
  t.assert_eq(one("max-h-gutter").maxHeight, 24, "max-h-gutter")
  t.assert_eq(one("gap-gutter").gap, 24, "gap-gutter")
  t.assert_eq(one("gap-x-tight").gapX, 3, "gap-x-tight")
  t.assert_eq(one("gap-y-thin").gapY, 2, "gap-y-thin")
  t.assert_eq(one("space-x-gutter").spaceX, 24, "space-x-gutter")
  t.assert_eq(one("-space-y-tight").spaceY, -3, "-space-y-tight")
  t.assert_eq(one("left-gutter").left, 24, "left-gutter")
  t.assert_eq(one("-top-thin").top, -2, "-top-thin")
  t.assert_eq(one("translate-x-gutter").translateX, 24, "translate-x-gutter")
  t.assert_eq(one("-translate-y-tight").translateY, -3, "-translate-y-tight")
  t.assert_eq(#P.Parse("p-gutter/2 p-nope").unknown, 2, "unknown names stay unknown")
end

-- spacing validation
do
  local _, Theme, T = fresh()
  local function bad(spec) return (fails(function() Theme.Extend(spec) end)) end
  t.assert_eq(bad({ spacing = { auto = 4 } }), true, "auto is reserved")
  t.assert_eq(bad({ spacing = { full = 4 } }), true, "full is reserved")
  t.assert_eq(bad({ spacing = { ["1/2"] = 4 } }), true, "a fraction name is invalid")
  t.assert_eq(bad({ spacing = { x = "3em" } }), true, "em is not supported")
  t.assert_eq(bad({ spacing = { x = -4 } }), true, "negative values are not supported")
  t.assert_eq(bad({ spacing = { x = "abc" } }), true, "a non-length string raises")
  t.assert_eq(bad({ spacing = { x = true } }), true, "a non-length value raises")
  t.assert_eq(bad({ spacing = "4" }), true, "a non-table spacing raises")
  t.assert_eq(bad({ colors = { brand = "#ff0000" }, spacing = { x = "abc" } }), true, "one bad section")
  t.assert_eq(T.Color("brand"), nil, "rejects the whole spec")
end

-- border radius: named steps, DEFAULT for plain "rounded", overrides
do
  local _, Theme, T, P = fresh()
  t.assert_eq(T.Radius("card"), nil, "card is unknown before Extend")
  Theme.Extend({ borderRadius = { card = "6px", pill = "1rem", DEFAULT = 3, lg = "10px" } })
  t.assert_eq(T.Radius("card"), 6, "px string")
  t.assert_eq(T.Radius("pill"), 16, "rem string")
  t.assert_eq(T.Radius(""), 3, "DEFAULT is the plain rounded class")
  t.assert_eq(T.Radius("lg"), 10, "a built-in step can be overridden")
  t.assert_eq(T.Radius("sm"), 2, "other built-in steps are untouched")
  t.assert_eq(P.Parse("rounded-card").base.radius, 6, "rounded-card")
  t.assert_eq(P.Parse("rounded").base.radius, 3, "rounded uses DEFAULT")
  t.assert_eq(#P.Parse("rounded-nope").unknown, 1, "unknown names stay unknown")
  t.assert_eq((fails(function() Theme.Extend({ borderRadius = { x = "abc" } }) end)), true, "an invalid radius raises")
  t.assert_eq((fails(function() Theme.Extend({ borderRadius = { ["a/b"] = 2 } }) end)), true, "an invalid radius name raises")
end

-- font size, and names that would clash with other text- classes
do
  local _, Theme, T, P = fresh()
  t.assert_eq(T.FontSize("hero"), nil, "hero is unknown before Extend")
  Theme.Extend({ fontSize = { hero = "3rem", tiny = 10, base = "15px" } })
  t.assert_eq(T.FontSize("hero"), 48, "rem string")
  t.assert_eq(T.FontSize("tiny"), 10, "bare number is pixels")
  t.assert_eq(T.FontSize("base"), 15, "a built-in size can be overridden")
  t.assert_eq(T.FontSize("lg"), 18, "other built-in sizes are untouched")
  t.assert_eq(P.Parse("text-hero").base.fontSize, 48, "text-hero")
  t.assert_eq(#P.Parse("text-nope").unknown, 1, "unknown names stay unknown")

  local function bad(spec) return (fails(function() Theme.Extend(spec) end)) end
  t.assert_eq(bad({ fontSize = { left = 10 } }), true, "left would shadow text-left")
  t.assert_eq(bad({ fontSize = { center = 10 } }), true, "center would shadow text-center")
  t.assert_eq(bad({ fontSize = { right = 10 } }), true, "right would shadow text-right")
  t.assert_eq(bad({ fontSize = { ["shadow-big"] = 10 } }), true, "shadow-* would shadow text-shadow-*")
  t.assert_eq(bad({ fontSize = { white = 10 } }), true, "a built-in colour name would hide text-white")
  t.assert_eq(bad({ fontSize = { ["slate-800"] = 10 } }), true, "a palette name would hide the colour")
  t.assert_eq(bad({ fontSize = { x = { 10, 12 } } }), true, "Tailwind's [size, options] form is not supported")
  t.assert_eq(bad({ colors = { shiny = "#fff" }, fontSize = { shiny = 10 } }), true, "a colour in the same spec")
end
do
  local _, Theme = fresh()
  local function bad(spec) return (fails(function() Theme.Extend(spec) end)) end
  Theme.Extend({ fontSize = { hero = 48 } })
  t.assert_eq(bad({ colors = { hero = "#fff" } }), true, "a colour cannot reuse a font size name")
end

t.finish()
