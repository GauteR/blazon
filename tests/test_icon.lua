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

t.finish()
