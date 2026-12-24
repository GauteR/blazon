local here = arg and arg[0] or "tests/test_tokens.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local TW = t.load({ "Config.lua", "Tokens.lua" })
local T = TW.Tokens

-- spacing: Tailwind uses a 4px base unit
t.assert_eq(T.Spacing("0"), 0, "spacing 0")
t.assert_eq(T.Spacing("1"), 4, "spacing 1 = 4px")
t.assert_eq(T.Spacing("4"), 16, "spacing 4 = 16px")
t.assert_eq(T.Spacing("0.5"), 2, "spacing 0.5 = 2px")
t.assert_eq(T.Spacing("2.5"), 10, "spacing 2.5 = 10px")
t.assert_eq(T.Spacing("px"), 1, "spacing px = 1px")
t.assert_eq(T.Spacing("abc"), nil, "spacing unknown token is nil")
t.assert_eq(T.Spacing(""), nil, "spacing empty token is nil")

-- colours
t.assert_color(T.Color("white"), { 1, 1, 1, 1 }, "white")
t.assert_color(T.Color("black"), { 0, 0, 0, 1 }, "black")
t.assert_color(T.Color("transparent"), { 0, 0, 0, 0 }, "transparent")
t.assert_color(T.Color("slate-800"), { 0x1e / 255, 0x29 / 255, 0x3b / 255, 1 }, "slate-800")
t.assert_color(T.Color("slate-800", 50), { 0x1e / 255, 0x29 / 255, 0x3b / 255, 0.5 }, "slate-800 at 50% opacity")
t.assert_eq(T.Color("slate-123"), nil, "unknown shade is nil")
t.assert_eq(T.Color("nope-500"), nil, "unknown colour family is nil")

-- radius
t.assert_eq(T.Radius(""), 4, "rounded default = 4px")
t.assert_eq(T.Radius("none"), 0, "rounded-none")
t.assert_eq(T.Radius("lg"), 8, "rounded-lg")
t.assert_eq(T.Radius("full"), 9999, "rounded-full")
t.assert_eq(T.Radius("huge"), nil, "unknown radius is nil")

-- font size
t.assert_eq(T.FontSize("sm"), 14, "text-sm = 14")
t.assert_eq(T.FontSize("base"), 16, "text-base = 16")
t.assert_eq(T.FontSize("slate-800"), nil, "colour is not a font size")

t.finish()
