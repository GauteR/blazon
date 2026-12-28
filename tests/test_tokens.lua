local here = arg and arg[0] or "tests/test_tokens.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local BZ = t.load({ "Config.lua", "Tokens.lua" })
local T = BZ.Tokens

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
local FAMILIES = { "slate", "gray", "zinc", "neutral", "stone", "red", "orange", "amber", "yellow", "lime", "green",
  "emerald", "teal", "cyan", "sky", "blue", "indigo", "violet", "purple", "fuchsia", "pink", "rose" }
for _, f in ipairs(FAMILIES) do
  for _, shade in ipairs({ "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }) do
    t.assert_eq(type(T.Color(f .. "-" .. shade)), "table", f .. "-" .. shade .. " exists")
  end
end
local function hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end
t.assert_eq(hex(T.Color("rose-500")), "f43f5e", "rose-500 matches Tailwind")
t.assert_eq(hex(T.Color("indigo-950")), "1e1b4b", "indigo-950 matches Tailwind")
t.assert_eq(hex(T.Color("amber-400")), "fbbf24", "amber-400 is unchanged")
t.assert_eq(hex(T.Color("blue-600")), "2563eb", "blue-600 is unchanged")
t.assert_eq(T.Color("slate-123"), nil, "unknown shade is nil")
t.assert_eq(T.Color("nope-500"), nil, "unknown colour family is nil")

-- WoW palette
t.assert_eq(hex(T.Color("class-warrior")), "c79c6e", "class-warrior")
t.assert_eq(hex(T.Color("class-priest")), "ffffff", "class-priest")
t.assert_eq(hex(T.Color("item-epic")), "a335ee", "item-epic")
t.assert_eq(hex(T.Color("item-poor")), "9d9d9d", "item-poor")
t.assert_color(T.Color("item-rare", 50), { 0, 0x70 / 255, 0xdd / 255, 0.5 }, "item-rare at 50% opacity")
t.assert_eq(T.Color("class-death-knight"), nil, "no death knight in Forever")
t.assert_eq(T.Color("item-mythic"), nil, "unknown item quality is nil")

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

-- font families: client fonts only
t.assert_eq(T.FontFamily("sans"), "Fonts\\FRIZQT__.TTF", "font-sans falls back to FRIZQT__")
STANDARD_TEXT_FONT = "Fonts\\FRIZQT___CYR.TTF"
t.assert_eq(T.FontFamily("sans"), "Fonts\\FRIZQT___CYR.TTF", "font-sans follows the locale's STANDARD_TEXT_FONT")
STANDARD_TEXT_FONT = nil
t.assert_eq(T.FontFamily("serif"), "Fonts\\MORPHEUS.TTF", "font-serif = MORPHEUS")
t.assert_eq(T.FontFamily("mono"), "Fonts\\ARIALN.TTF", "font-mono = ARIALN (closest available)")
t.assert_eq(T.FontFamily("slab"), nil, "unknown family is nil")

t.finish()
