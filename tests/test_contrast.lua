local here = arg and arg[0] or "tests/test_contrast.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local BZ = t.load({ "Config.lua", "Tokens.lua", "Values.lua", "Parser.lua", "Style.lua", "Contrast.lua" })
local C = BZ.Contrast
local function near(a, b, tol) return math.abs(a - b) <= (tol or 0.01) end
local function ratio(a, b) return C.Ratio(BZ.Values.Color(a), BZ.Values.Color(b)) end

-- reference values from the WCAG 2.x definition
t.assert_eq(near(ratio("#000000", "#ffffff"), 21), true, "black on white is 21:1")
t.assert_eq(near(ratio("#ffffff", "#ffffff"), 1), true, "identical colours are 1:1")
t.assert_eq(near(ratio("#ffffff", "#000000"), ratio("#000000", "#ffffff"), 1e-9), true, "the ratio is symmetric")
t.assert_eq(near(ratio("#767676", "#ffffff"), 4.54), true, "#767676 on white is the lightest grey that passes AA (4.54)")
t.assert_eq(near(ratio("#777777", "#ffffff"), 4.48), true, "#777777 on white just fails (4.48)")
t.assert_eq(near(C.Luminance(BZ.Values.Color("#ffffff")), 1, 1e-9), true, "white luminance is 1")
t.assert_eq(C.Luminance(BZ.Values.Color("#000000")), 0, "black luminance is 0")

-- required ratio: 4.5 normally, 3 for large text (24px and up; there is no bold to use the 18.66px rule)
t.assert_eq(C.Required(nil), 4.5, "default size needs 4.5")
t.assert_eq(C.Required(14), 4.5, "14px needs 4.5")
t.assert_eq(C.Required(24), 3, "24px needs 3")
t.assert_eq(C.Required(30), 3, "30px needs 3")

local function check(classes)
  return C.Check(BZ.Parser.Parse(classes).base)
end

local r = check("bg-white text-black")
t.assert_eq(r.ok, true, "black on white passes")
t.assert_eq(near(r.ratio, 21), true, "and reports its ratio")
r = check("bg-white text-[#777777]")
t.assert_eq(r.ok, false, "#777 on white fails")
t.assert_eq(r.required, 4.5, "against 4.5")
r = check("bg-white text-[#777777] text-3xl")
t.assert_eq(r.ok, true, "the same colours pass as large text")

-- the library's own palette: light grey text on dark panels
t.assert_eq(check("bg-slate-900 text-slate-400").ok, true, "slate-400 on slate-900 passes")
t.assert_eq(check("bg-slate-900 text-slate-600").ok, false, "slate-600 on slate-900 fails")

-- cannot judge without both colours, or with transparency (the backdrop behind is unknown)
t.assert_eq(check("text-white"), nil, "no background: no verdict")
t.assert_eq(check("bg-white"), nil, "no text colour: no verdict")
t.assert_eq(check("bg-black/50 text-white"), nil, "translucent background: no verdict")
t.assert_eq(check("bg-white text-[#ffffff80]"), nil, "translucent text: no verdict")

t.finish()
