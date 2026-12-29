local here = arg and arg[0] or "tests/test_style.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local BZ = t.load({ "Config.lua", "Tokens.lua", "Values.lua", "Parser.lua", "Style.lua" })
local parsed = BZ.Parser.Parse("w-8 bg-slate-800 border hover:bg-slate-700 active:bg-slate-600 disabled:bg-slate-900 hover:border-2")
local S = BZ.Style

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
local plain = BZ.Parser.Parse("bg-slate-800 hover:bg-slate-700")
t.assert_eq(hex(bgOf(S.Resolve(plain, { hover = true, disabled = true }))), "334155", "disabled without a disabled: class keeps hover look")

-- resolve returns a copy: the cached parse result is never mutated
s = S.Resolve(parsed, { hover = true })
s.width = 999
t.assert_eq(parsed.base.width, 32, "resolve does not mutate the cached base style")
t.assert_eq(parsed.variants.hover.width, nil, "resolve does not mutate variants")

-- nil parsed result is tolerated
t.assert_eq(next(S.Resolve(nil, {})), nil, "nil parsed gives empty style")

-- a variant pixel size replaces a base percentage (and the other way round)
local sized = BZ.Parser.Parse("w-1/2 hover:w-16 h-8 hover:h-full min-w-4 hover:min-w-1/2")
s = S.Resolve(sized, { hover = true })
t.assert_eq(s.width, 64, "hover pixel width")
t.assert_eq(s.widthPct, nil, "hover pixel width drops the base percentage")
t.assert_eq(s.heightPct, 1, "hover percentage height")
t.assert_eq(s.height, nil, "hover percentage height drops the base pixels")
t.assert_eq(s.minWidthPct, 0.5, "hover min-w percentage")
t.assert_eq(s.minWidth, nil, "hover min-w percentage drops the base pixels")
s = S.Resolve(sized, {})
t.assert_eq(s.widthPct, 0.5, "without hover the base percentage stays")
t.assert_eq(sized.base.widthPct, 0.5, "resolve does not mutate the base size")

-- the same for insets
local moved = BZ.Parser.Parse("absolute left-1/2 hover:left-4 top-2 hover:top-full")
s = S.Resolve(moved, { hover = true })
t.assert_eq(s.left .. "/" .. tostring(s.leftPct), "16/nil", "hover pixel inset drops the percentage")
t.assert_eq(s.topPct .. "/" .. tostring(s.top), "1/nil", "hover percentage inset drops the pixels")

s = S.Resolve(BZ.Parser.Parse("translate-x-2 hover:-translate-x-1/2"), { hover = true })
t.assert_eq(s.translateXPct .. "/" .. tostring(s.translateX), "-0.5/nil", "hover translate replaces the base pixels")

-- stacked variants: all states must be active; more states win; a stack beats its parts
local stack = BZ.Parser.Parse("bg-slate-800 hover:bg-slate-700 disabled:bg-slate-900 hover:disabled:bg-slate-500")
t.assert_eq(hex(bgOf(S.Resolve(stack, { hover = true }))), "334155", "stack ignored when only hover holds")
t.assert_eq(hex(bgOf(S.Resolve(stack, { disabled = true }))), "0f172a", "stack ignored when only disabled holds")
t.assert_eq(hex(bgOf(S.Resolve(stack, { hover = true, disabled = true }))), "64748b", "stack beats its single states")
t.assert_eq(hex(bgOf(S.Resolve(stack, { hover = true, active = true }))), "334155", "inactive state leaves the stack off")
local two = BZ.Parser.Parse("hover:active:bg-slate-500 disabled:bg-slate-900")
t.assert_eq(hex(bgOf(S.Resolve(two, { hover = true, active = true, disabled = true }))), "0f172a", "a stack of lower states never beats a higher single state")
local tie = BZ.Parser.Parse("hover:bg-slate-700 hover:active:bg-slate-500 active:bg-slate-600")
t.assert_eq(hex(bgOf(S.Resolve(tie, { hover = true, active = true }))), "64748b", "same top state: the stack beats the single one")

-- focus: sits between hover and active in priority
local fs = BZ.Parser.Parse("bg-slate-800 hover:bg-slate-700 focus:bg-slate-600 active:bg-slate-500")
t.assert_eq(hex(bgOf(S.Resolve(fs, { focus = true }))), "475569", "focus bg")
t.assert_eq(hex(bgOf(S.Resolve(fs, { hover = true, focus = true }))), "475569", "focus beats hover")
t.assert_eq(hex(bgOf(S.Resolve(fs, { focus = true, active = true }))), "64748b", "active beats focus")
local fstack = BZ.Parser.Parse("focus:bg-slate-600 hover:focus:bg-slate-400")
t.assert_eq(hex(bgOf(S.Resolve(fstack, { hover = true, focus = true }))), "94a3b8", "focus stacks with hover")

-- group-hover: is its own state, below hover
local gs = BZ.Parser.Parse("bg-slate-800 group-hover:bg-slate-700 hover:bg-slate-600")
t.assert_eq(hex(bgOf(S.Resolve(gs, { ["group-hover"] = true }))), "334155", "group-hover bg")
t.assert_eq(hex(bgOf(S.Resolve(gs, { ["group-hover"] = true, hover = true }))), "475569", "hover beats group-hover")

-- group-focus / group-active rank between group-hover and hover
local gf = BZ.Parser.Parse("bg-slate-800 group-hover:bg-slate-700 group-focus:bg-slate-600 group-active:bg-slate-500 hover:bg-slate-400")
t.assert_eq(hex(bgOf(S.Resolve(gf, { ["group-focus"] = true, ["group-hover"] = true }))), "475569", "group-focus beats group-hover")
t.assert_eq(hex(bgOf(S.Resolve(gf, { ["group-active"] = true, ["group-focus"] = true }))), "64748b", "group-active beats group-focus")
t.assert_eq(hex(bgOf(S.Resolve(gf, { ["group-active"] = true, hover = true }))), "94a3b8", "hover beats every group state")

t.finish()
