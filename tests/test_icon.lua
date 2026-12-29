local here = arg and arg[0] or "tests/test_icon.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Values.lua", "Size.lua", "Parser.lua", "Style.lua", "Layout.lua", "Position.lua", "Case.lua", "Contrast.lua", "Round.lua", "Decoration.lua", "Apply.lua", "Widgets.lua" }
local CROP = "0.08,0.92,0.08,0.92"
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

local env = fakes.install()
-- Client API stubs: unknown IDs and atlases return nil, like the client.
C_Spell = { GetSpellTexture = function(id) return ({ [1234] = 136243, [2] = 136244 })[id] end }
C_Item = { GetItemIconByID = function(id) return ({ [19019] = 135349 })[id] end }
C_Texture = { GetAtlasInfo = function(name) return name == "good-atlas" and { width = 16, height = 16 } or nil end }

local BZ = t.load(FILES)

local function icon(frame) return frame.textures[1] end
local function crop(tex) return tex.texCoord and table.concat(tex.texCoord, ",") end
local function rgb(tex) return tex.vertex and (tex.vertex[1] .. "," .. tex.vertex[2] .. "," .. tex.vertex[3] .. "," .. tex.vertex[4]) end

-- spell
local box = BZ.Box(UIParent, "size-6 icon-[spell:1234]")
t.assert_eq(icon(box).texture, 136243, "spell icon uses C_Spell.GetSpellTexture")
t.assert_eq(crop(icon(box)), CROP, "spell icons are cropped")
-- item
box = BZ.Box(UIParent, "size-6 icon-[item:19019]")
t.assert_eq(icon(box).texture, 135349, "item icon uses C_Item.GetItemIconByID")
t.assert_eq(crop(icon(box)), CROP, "item icons are cropped")
-- atlas
box = BZ.Box(UIParent, "size-6 icon-[atlas:good-atlas]")
t.assert_eq(icon(box).atlas, "good-atlas", "atlas icon uses SetAtlas")
t.assert_eq(icon(box).atlasUseSize, false, "the atlas does not resize the texture")
t.assert_eq(icon(box).texCoord, nil, "atlases are not cropped")
-- texture path
box = BZ.Box(UIParent, "size-6 icon-[texture:Interface/Icons/Spell_Nature_Heal]")
t.assert_eq(icon(box).texture, "Interface\\Icons\\Spell_Nature_Heal", "texture icon uses the path")
t.assert_eq(crop(icon(box)), CROP, "texture path icons are cropped")

-- the picture sits inside border and padding, and fills the rest
box = BZ.Box(UIParent, "size-6 border-2 p-1 icon-[spell:1234]")
local p = icon(box).points
t.assert_eq(p[1][1] .. ":" .. p[1][4] .. "," .. p[1][5], "TOPLEFT:6,-6", "top left corner follows border and padding")
t.assert_eq(p[2][1] .. ":" .. p[2][4] .. "," .. p[2][5], "BOTTOMRIGHT:-6,6", "bottom right corner follows border and padding")

-- text colour tints, none leaves it white
box = BZ.Box(UIParent, "size-6 icon-[spell:1234] text-red-400")
t.assert_eq(math.floor(icon(box).vertex[1] * 255 + 0.5), 0xf8, "text-red-400 tints the icon red")
box = BZ.Box(UIParent, "size-6 icon-[spell:1234]")
t.assert_eq(rgb(icon(box)), "1,1,1,1", "no text colour leaves the icon white")
box = BZ.Box(UIParent, "size-6 icon-[spell:1234] text-white/50")
t.assert_eq(icon(box).vertex[4], 0.5, "text colour opacity becomes the icon alpha")

-- hover swaps the icon and back; the same texture is reused
box = BZ.Box(UIParent, "size-6 icon-[spell:1234] hover:icon-[spell:2] hover:text-red-400")
local tex = icon(box)
box:Fire("OnEnter")
t.assert_eq(tex.texture, 136244, "hover: swaps the icon")
t.assert_eq(math.floor(tex.vertex[1] * 255 + 0.5), 0xf8, "hover: tints it")
box:Fire("OnLeave")
t.assert_eq(tex.texture, 136243, "leaving restores the icon")
t.assert_eq(rgb(tex), "1,1,1,1", "and the tint")
t.assert_eq(#box.textures, 1, "one texture for all of it")

-- a variant can add an icon, SetClasses can remove it
box = BZ.Box(UIParent, "size-6 hover:icon-[spell:1234]")
t.assert_eq(#box.textures, 0, "no icon class, no texture")
box:Fire("OnEnter")
t.assert_eq(icon(box).shown, true, "hover: adds an icon")
box:Fire("OnLeave")
t.assert_eq(icon(box).shown, false, "and takes it away again")
box = BZ.Box(UIParent, "size-6 icon-[spell:1234]")
box:SetClasses("size-6 bg-slate-800")
t.assert_eq(icon(box).shown, false, "SetClasses without an icon hides the texture")
box:SetClasses("size-6 icon-[item:19019]")
t.assert_eq(tostring(icon(box).shown) .. "/" .. icon(box).texture, "true/135349", "and a new icon shows it again")

-- an icon the client does not have shows the question mark
box = BZ.Box(UIParent, "size-6 icon-[spell:999999]")
t.assert_eq(icon(box).texture, QUESTION, "unknown spell ID shows the question mark")
box = BZ.Box(UIParent, "size-6 icon-[item:999999]")
t.assert_eq(icon(box).texture, QUESTION, "unknown item ID shows the question mark")
box = BZ.Box(UIParent, "size-6 icon-[atlas:no-such-atlas]")
t.assert_eq(icon(box).texture, QUESTION, "unknown atlas shows the question mark")
t.assert_eq(icon(box).atlas, nil, "and no atlas is set")
-- an older client without C_Texture just tries the atlas
local savedTexture = C_Texture
C_Texture = nil
box = BZ.Box(UIParent, "size-6 icon-[atlas:no-such-atlas]")
t.assert_eq(icon(box).atlas, "no-such-atlas", "without C_Texture the atlas is set as given")
C_Texture = savedTexture
-- Config.STRICT reports it once
local lines = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) lines[#lines + 1] = msg end }
BZ.Config.STRICT = true
BZ.Box(UIParent, "size-6 icon-[spell:888888]")
BZ.Box(UIParent, "size-6 icon-[spell:888888]")
t.assert_eq(#lines, 1, "STRICT reports a missing icon once")
t.assert_eq(lines[1], "Blazon: icon-[spell:888888] was not found in the client", "and names it")
BZ.Config.STRICT = false
BZ.Box(UIParent, "size-6 icon-[spell:777777]")
t.assert_eq(#lines, 1, "nothing is reported without STRICT")
DEFAULT_CHAT_FRAME = nil

-- opacity is the frame alpha, which covers the texture
box = BZ.Box(UIParent, "size-6 opacity-50 icon-[spell:1234]")
t.assert_eq(box.alpha, 0.5, "opacity-50 sets the frame alpha")

-- an icon Box is an ordinary flex child
local row = BZ.Box(UIParent, "flex items-center gap-2 h-10")
local ic = BZ.Box(row, "size-6 icon-[spell:1234]")
local label = BZ.Box(row, "w-8 h-4")
row:Add(ic)
row:Add(label)
local function at(frame) local q = frame.points[#frame.points]; return string.format("%g,%g", q[4], q[5]) end
t.assert_eq(at(ic), "0,-8", "the icon is centred on the cross axis")
t.assert_eq(at(label), "32,-12", "the next child follows after icon width and gap")
local spaced = BZ.Box(UIParent, "flex gap-0")
local mic = BZ.Box(spaced, "size-6 ml-2 icon-[spell:1234]")
spaced:Add(mic)
t.assert_eq(at(mic), "8,0", "margin moves the icon")

-- a protected frame keeps its old icon in combat and gets the new one afterwards
box = BZ.Box(UIParent, "size-6 icon-[spell:1234]")
box.protected = true
env.inCombat = true
box:SetClasses("size-6 icon-[spell:2]")
t.assert_eq(icon(box).texture, 136243, "no icon change on a protected frame in combat")
env.inCombat = false
BZ.Apply.FlushPending()
t.assert_eq(icon(box).texture, 136244, "applied when combat ends")

-- the contrast check treats text-* as a tint on an icon without a label
local lines2 = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) lines2[#lines2 + 1] = msg end }
BZ.Config.STRICT = true
BZ.Box(UIParent, "size-6 bg-slate-800 text-slate-700 icon-[spell:1234]")
t.assert_eq(#lines2, 0, "no contrast warning for a tinted icon")
BZ.Box(UIParent, "size-6 bg-slate-800 text-slate-700")
t.assert_eq(#lines2, 1, "still a warning for a box without an icon")
BZ.Config.STRICT = false
DEFAULT_CHAT_FRAME = nil

-- a lookup that failed is tried again on the next paint
local known = false
C_Spell.GetSpellTexture = function(id) if id == 4242 and known then return 555 end return ({ [1234] = 136243, [2] = 136244 })[id] end
box = BZ.Box(UIParent, "size-6 icon-[spell:4242] hover:text-red-400")
t.assert_eq(icon(box).texture, QUESTION, "an unknown spell shows the question mark first")
known = true
box:Fire("OnEnter")
t.assert_eq(icon(box).texture, 555, "and the real icon once the client knows it")

-- docs/icons.md: every icon class on the page parses as an icon, so the list cannot rot
do
  local f = assert(io.open(dir .. "/../docs/icons.md", "r"))
  local text = f:read("*a")
  f:close()
  local count = 0
  for cls in text:gmatch("`(icon%-%[[^`]+%])`") do
    count = count + 1
    local r = BZ.Parser.Parse(cls)
    t.assert_eq(r.base.icon ~= nil and #r.unknown == 0, true, "docs/icons.md: " .. cls .. " parses")
  end
  t.assert_eq(count >= 6, true, "docs/icons.md lists icon classes")
end

t.finish()
