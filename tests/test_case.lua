local here = arg and arg[0] or "tests/test_case.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local TW = t.load({ "Config.lua", "Case.lua" })
local C = TW.Case

-- UTF-8 escapes so this file stays ASCII: ae = C3 A6, oe = C3 B8, aa = C3 A5 (upper: C3 86, C3 98, C3 85)
local ae, oe, aa = "\195\166", "\195\184", "\195\165"
local AE, OE, AA = "\195\134", "\195\152", "\195\133"

-- ASCII
t.assert_eq(C.Transform("Hello World 1", "uppercase"), "HELLO WORLD 1", "uppercase ASCII")
t.assert_eq(C.Transform("Hello World 1", "lowercase"), "hello world 1", "lowercase ASCII")
t.assert_eq(C.Transform("hello big world", "capitalize"), "Hello Big World", "capitalize each word")
t.assert_eq(C.Transform("hELLO", "capitalize"), "HELLO", "capitalize only raises the first letter")
t.assert_eq(C.Transform("one\ntwo", "capitalize"), "One\nTwo", "newline starts a word")

-- Latin-1 letters: Norwegian and other Western European
t.assert_eq(C.Transform(ae .. oe .. aa, "uppercase"), AE .. OE .. AA, "uppercase ae oe aa")
t.assert_eq(C.Transform(AE .. OE .. AA, "lowercase"), ae .. oe .. aa, "lowercase AE OE AA")
t.assert_eq(C.Transform(oe .. "l", "capitalize"), OE .. "l", "capitalize a Latin-1 first letter")
t.assert_eq(C.Transform("\195\159", "uppercase"), "\195\159", "sharp s has no single-letter uppercase and is kept")
t.assert_eq(C.Transform("\195\183\195\151", "uppercase"), "\195\183\195\151", "division and multiplication signs are not letters")
t.assert_eq(C.Transform("\195\183\195\151", "lowercase"), "\195\183\195\151", "signs are kept when lowercasing too")

-- invalid or truncated UTF-8 is left alone, not mangled
t.assert_eq(C.Transform("a\195", "uppercase"), "A\195", "truncated sequence is kept")
t.assert_eq(C.Transform("a\128b", "uppercase"), "A\128B", "stray continuation byte is kept")

-- escape sequences are never transformed
t.assert_eq(C.Transform("|cff00ff00green|r text", "uppercase"), "|cff00ff00GREEN|r TEXT", "colour code survives")
t.assert_eq(C.Transform("|cFF00FF00Green|r", "lowercase"), "|cFF00FF00green|r", "colour code case is kept")
t.assert_eq(C.Transform("|TInterface\\Icons\\Inv_Misc_Bag:16|t bag", "uppercase"), "|TInterface\\Icons\\Inv_Misc_Bag:16|t BAG", "texture escape survives")
t.assert_eq(C.Transform("|Hitem:123:0|h[Sword]|h", "uppercase"), "|Hitem:123:0|h[SWORD]|h", "link target kept, link text transformed")
t.assert_eq(C.Transform("|cnRED_FONT_COLOR:bad|r", "uppercase"), "|cnRED_FONT_COLOR:BAD|r", "named colour code survives")
t.assert_eq(C.Transform("a||b", "uppercase"), "A||B", "escaped pipe is kept")
t.assert_eq(C.Transform("a|nb", "uppercase"), "A|nB", "newline escape is kept")
t.assert_eq(C.Transform("|cff00ff00green|r apple", "capitalize"), "|cff00ff00Green|r Apple", "capitalize works across colour codes")
t.assert_eq(C.Transform("a|nb", "capitalize"), "A|nB", "newline escape starts a word")

-- no-ops
t.assert_eq(C.Transform("Abc", "none"), "Abc", "none leaves text alone")
t.assert_eq(C.Transform("Abc", nil), "Abc", "no mode leaves text alone")
t.assert_eq(C.Transform("Abc", "sparkle"), "Abc", "unknown mode leaves text alone")
t.assert_eq(C.Transform(nil, "uppercase"), nil, "nil text stays nil")
t.assert_eq(C.Transform(12, "uppercase"), 12, "non-string is returned unchanged")
t.assert_eq(C.Transform("", "uppercase"), "", "empty string")

t.finish()
