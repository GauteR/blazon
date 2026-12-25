local here = arg and arg[0] or "tests/test_style.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local TW = t.load({ "Config.lua", "Tokens.lua", "Values.lua", "Parser.lua", "Style.lua" })
local parsed = TW.Parser.Parse("w-8 bg-slate-800 border hover:bg-slate-700 active:bg-slate-600 disabled:bg-slate-900 hover:border-2")
local S = TW.Style

local function bgOf(style) return style.bg end
local function hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end

-- no state: base only
local s = S.Resolve(parsed, {})
t.assert_eq(hex(bgOf(s)), "1e293b", "base bg with no state")
t.assert_eq(s.width, 32, "base width kept")
t.assert_eq(s.borderWidth, 1, "base border kept")

-- nil state behaves like empty state
t.assert_eq(hex(bgOf(S.Resolve(parsed, nil))), "1e293b", "nil state = base")

-- hover overrides only the fields it sets
s = S.Resolve(parsed, { hover = true })
t.assert_eq(hex(bgOf(s)), "334155", "hover bg")
t.assert_eq(s.borderWidth, 2, "hover can override another field (border-2)")
t.assert_eq(s.width, 32, "hover keeps base width")

-- priority: disabled > active > hover
t.assert_eq(hex(bgOf(S.Resolve(parsed, { hover = true, active = true }))), "475569", "active beats hover")
t.assert_eq(hex(bgOf(S.Resolve(parsed, { hover = true, active = true, disabled = true }))), "0f172a", "disabled beats active and hover")

-- variants missing from the class string fall through to the lower state
local plain = TW.Parser.Parse("bg-slate-800 hover:bg-slate-700")
t.assert_eq(hex(bgOf(S.Resolve(plain, { hover = true, disabled = true }))), "334155", "disabled without a disabled: class keeps hover look")

-- resolve returns a copy: the cached parse result is never mutated
s = S.Resolve(parsed, { hover = true })
s.width = 999
t.assert_eq(parsed.base.width, 32, "resolve does not mutate the cached base style")
t.assert_eq(parsed.variants.hover.width, nil, "resolve does not mutate variants")

-- nil parsed result is tolerated
t.assert_eq(next(S.Resolve(nil, {})), nil, "nil parsed gives empty style")

t.finish()
