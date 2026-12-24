local here = arg and arg[0] or "tests/test_apply.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Parser.lua", "Style.lua", "Apply.lua" }

local function resolved(TW, classes, state)
  return TW.Style.Resolve(TW.Parser.Parse(classes), state)
end

---------------------------------------------------------------------------
-- With BackdropTemplate
---------------------------------------------------------------------------
local env = fakes.install()
local TW = t.load(FILES)
local A = TW.Apply

local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
t.assert_eq(A.Frame(f, resolved(TW, "w-16 h-8 bg-slate-800 border border-slate-600")), true, "Frame returns true when applied")
t.assert_eq(f.width .. "x" .. f.height, "64x32", "size applied")
t.assert_eq(f.backdrop.bgFile, "Interface\\Buttons\\WHITE8X8", "backdrop fill uses WHITE8X8")
t.assert_eq(f.backdrop.edgeSize, 1, "border width becomes edgeSize")
t.assert_eq(f.backdrop.insets.left, 1, "insets follow border width")
t.assert_eq(math.floor(f.backdropColor[1] * 255 + 0.5), 0x1e, "backdrop colour from bg-slate-800")
t.assert_eq(math.floor(f.backdropBorderColor[1] * 255 + 0.5), 0x47, "border colour from border-slate-600")

-- re-applying with the same border width does not reset the backdrop (no flicker on hover)
A.Frame(f, resolved(TW, "w-16 h-8 bg-slate-700 border border-slate-600"))
t.assert_eq(f.backdropSets, 1, "SetBackdrop only called when the border geometry changes")
t.assert_eq(math.floor(f.backdropColor[1] * 255 + 0.5), 0x33, "colour still updates")

-- no border: no edge file
f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
A.Frame(f, resolved(TW, "bg-black"))
t.assert_eq(f.backdrop.edgeFile, nil, "no border means no edgeFile")
t.assert_eq(f.backdrop.edgeSize, nil, "no border means no edgeSize")

-- border without a colour falls back to the default border colour
f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
A.Frame(f, resolved(TW, "border"))
t.assert_eq(f.backdropBorderColor ~= nil, true, "default border colour is set")

-- no bg class: transparent fill
f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
A.Frame(f, resolved(TW, "border"))
t.assert_eq(f.backdropColor[4], 0, "missing bg is fully transparent")

-- text styling on frame.label
f = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
f.label = f:CreateFontString()
A.Frame(f, resolved(TW, "text-sm text-amber-400"))
t.assert_eq(f.label.font[2], 14, "text-sm sets the font size")
t.assert_eq(f.label.font[1], "Fonts\\FRIZQT__.TTF", "font path is kept")
t.assert_eq(math.floor(f.label.textColor[1] * 255 + 0.5), 0xfb, "text-amber-400 sets the text colour")

-- Text helper for bare font strings
local fs = CreateFrame("Frame"):CreateFontString()
A.Text(fs, resolved(TW, "text-lg text-white"))
t.assert_eq(fs.font[2], 18, "Text applies the font size")
t.assert_eq(fs.textColor[1], 1, "Text applies the colour")

---------------------------------------------------------------------------
-- Without BackdropTemplate: texture fallback
---------------------------------------------------------------------------
env = fakes.install({ noBackdrop = true })
TW = t.load(FILES)
A = TW.Apply
f = CreateFrame("Frame", nil, UIParent)
A.Frame(f, resolved(TW, "bg-slate-800/50"))
t.assert_eq(#f.textures, 1, "fallback creates one background texture")
t.assert_eq(f.textures[1].allPoints, true, "fallback texture fills the frame")
t.assert_eq(f.textures[1].color[4], 0.5, "fallback texture keeps the opacity")
A.Frame(f, resolved(TW, "bg-slate-700"))
t.assert_eq(#f.textures, 1, "fallback texture is reused")

---------------------------------------------------------------------------
-- Combat guard: protected frames are deferred until combat ends
---------------------------------------------------------------------------
env = fakes.install()
TW = t.load(FILES)
A = TW.Apply
f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
f.protected = true
env.inCombat = true
t.assert_eq(A.Frame(f, resolved(TW, "w-8")), false, "protected frame in combat is deferred")
t.assert_eq(f.width, nil, "nothing applied during combat")
A.Frame(f, resolved(TW, "w-16"))
env.inCombat = false
A.FlushPending()
t.assert_eq(f.width, 64, "latest deferred style applied after combat")

-- unprotected frames are never deferred
f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
env.inCombat = true
t.assert_eq(A.Frame(f, resolved(TW, "w-8")), true, "unprotected frame is applied in combat")
t.assert_eq(f.width, 32, "unprotected frame width applied in combat")

-- the flush runs on PLAYER_REGEN_ENABLED
f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
f.protected = true
A.Frame(f, resolved(TW, "w-4"))
local watcher
for i = 1, #env.frames do
  if env.frames[i].events.PLAYER_REGEN_ENABLED then watcher = env.frames[i] end
end
t.assert_eq(watcher ~= nil, true, "an event frame listens for PLAYER_REGEN_ENABLED")
env.inCombat = false
if watcher then watcher:Fire("OnEvent", "PLAYER_REGEN_ENABLED") end
t.assert_eq(f.width, 16, "event flushes deferred styles")

t.finish()
