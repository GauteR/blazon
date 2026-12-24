local here = arg and arg[0] or "tests/test_parser.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local TW = t.load({ "Config.lua", "Tokens.lua", "Parser.lua" })
local P = TW.Parser

local function box(c) return { c[1], c[2], c[3], c[4] } end
local function sides(s) return s and (s.top .. "," .. s.right .. "," .. s.bottom .. "," .. s.left) or "nil" end

-- empty / non-string input
local r = P.Parse("")
t.assert_eq(next(r.base), nil, "empty string gives empty base style")
t.assert_eq(#r.unknown, 0, "empty string has no unknown classes")
t.assert_eq(next(P.Parse(nil).base), nil, "nil input gives empty base style")

-- padding
r = P.Parse("p-4")
t.assert_eq(sides(r.base.padding), "16,16,16,16", "p-4")
r = P.Parse("px-2 py-1")
t.assert_eq(sides(r.base.padding), "4,8,4,8", "px-2 py-1")
r = P.Parse("p-4 pt-0")
t.assert_eq(sides(r.base.padding), "0,16,16,16", "later pt-0 overrides p-4 top")

-- size
r = P.Parse("w-64 h-8")
t.assert_eq(r.base.width, 256, "w-64")
t.assert_eq(r.base.height, 32, "h-8")
r = P.Parse("size-10")
t.assert_eq(r.base.width .. "x" .. r.base.height, "40x40", "size-10")

-- colours
r = P.Parse("bg-slate-800")
t.assert_color(r.base.bg, { 0x1e / 255, 0x29 / 255, 0x3b / 255, 1 }, "bg-slate-800")
r = P.Parse("bg-black/50")
t.assert_color(r.base.bg, { 0, 0, 0, 0.5 }, "bg-black/50")
r = P.Parse("text-white")
t.assert_color(r.base.textColor, { 1, 1, 1, 1 }, "text-white")
r = P.Parse("text-sm")
t.assert_eq(r.base.fontSize, 14, "text-sm is a font size")
t.assert_eq(r.base.textColor, nil, "text-sm is not a colour")

-- border
r = P.Parse("border border-slate-600")
t.assert_eq(r.base.borderWidth, 1, "border = 1px")
t.assert_color(r.base.borderColor, { 0x47 / 255, 0x55 / 255, 0x69 / 255, 1 }, "border-slate-600")
r = P.Parse("border-2")
t.assert_eq(r.base.borderWidth, 2, "border-2")

-- radius
t.assert_eq(P.Parse("rounded").base.radius, 4, "rounded")
t.assert_eq(P.Parse("rounded-lg").base.radius, 8, "rounded-lg")

-- flex
r = P.Parse("flex flex-col gap-2 justify-between items-center")
t.assert_eq(r.base.display, "flex", "flex")
t.assert_eq(r.base.direction, "column", "flex-col")
t.assert_eq(r.base.gap, 8, "gap-2")
t.assert_eq(r.base.justify, "between", "justify-between")
t.assert_eq(r.base.items, "center", "items-center")
t.assert_eq(P.Parse("flex").base.direction, "row", "flex defaults to row")

-- variants
r = P.Parse("bg-slate-800 hover:bg-slate-700 disabled:bg-slate-900")
t.assert_color(r.base.bg, { 0x1e / 255, 0x29 / 255, 0x3b / 255, 1 }, "base bg unaffected by variants")
t.assert_color(r.variants.hover.bg, { 0x33 / 255, 0x41 / 255, 0x55 / 255, 1 }, "hover:bg-slate-700")
t.assert_color(r.variants.disabled.bg, { 0x0f / 255, 0x17 / 255, 0x2a / 255, 1 }, "disabled:bg-slate-900")
t.assert_eq(r.variants.active, nil, "no active variant when not used")

-- unknown classes are reported, valid ones still apply
r = P.Parse("p-4 banana bg-nope-500 hover:wat")
t.assert_eq(sides(r.base.padding), "16,16,16,16", "valid class still applied next to unknown ones")
t.assert_eq(table.concat(r.unknown, " "), "banana bg-nope-500 hover:wat", "unknown classes reported in order")

-- unknown variant prefix is unknown
r = P.Parse("sm:p-4")
t.assert_eq(r.unknown[1], "sm:p-4", "unsupported variant prefix reported")

-- whitespace tolerance
r = P.Parse("  p-1   w-8\tflex ")
t.assert_eq(r.base.width, 32, "extra whitespace is ignored")

-- cache returns the same table for the same string
t.assert_eq(P.Parse("p-4 w-8"), P.Parse("p-4 w-8"), "result is cached per class string")

-- strict mode calls the handler once per unknown class on first parse only
local seen = {}
P.SetUnknownHandler(function(cls) seen[#seen + 1] = cls end)
P.Parse("zzz-1 p-2")
P.Parse("zzz-1 p-2")
P.SetUnknownHandler(nil)
t.assert_eq(table.concat(seen, ","), "zzz-1", "unknown handler fires once (cached afterwards)")

-- STRICT config reports unknown classes to chat when no handler is set
local lines = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) lines[#lines + 1] = msg end }
P.Parse("strict-off-1")
t.assert_eq(#lines, 0, "STRICT = false stays silent")
TW.Config.STRICT = true
P.Parse("strict-on-1 p-2")
t.assert_eq(#lines, 1, "STRICT = true reports one line per unknown class")
t.assert_eq(lines[1]:find("strict-on-1", 1, true) ~= nil, true, "report names the unknown class")
TW.Config.STRICT = false
DEFAULT_CHAT_FRAME = nil

t.finish()
