-- Design tokens. Pure Lua (no WoW API), so it is testable outside the client.
-- Colour values follow the Tailwind CSS v3 default palette (MIT, https://github.com/tailwindlabs/tailwindcss).
Blazon = Blazon or {}
local BZ = Blazon

BZ.Tokens = BZ.Tokens or {}
local T = BZ.Tokens

local PALETTE = {
  slate = {
    ["50"] = "f8fafc", ["100"] = "f1f5f9", ["200"] = "e2e8f0", ["300"] = "cbd5e1", ["400"] = "94a3b8",
    ["500"] = "64748b", ["600"] = "475569", ["700"] = "334155", ["800"] = "1e293b", ["900"] = "0f172a",
    ["950"] = "020617",
  },
}

-- The other families: eleven hex values each, in shade order.
local SHADES = { "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }
local FAMILIES = {
  gray = "f9fafb f3f4f6 e5e7eb d1d5db 9ca3af 6b7280 4b5563 374151 1f2937 111827 030712",
  zinc = "fafafa f4f4f5 e4e4e7 d4d4d8 a1a1aa 71717a 52525b 3f3f46 27272a 18181b 09090b",
  neutral = "fafafa f5f5f5 e5e5e5 d4d4d4 a3a3a3 737373 525252 404040 262626 171717 0a0a0a",
  stone = "fafaf9 f5f5f4 e7e5e4 d6d3d1 a8a29e 78716c 57534e 44403c 292524 1c1917 0c0a09",
  red = "fef2f2 fee2e2 fecaca fca5a5 f87171 ef4444 dc2626 b91c1c 991b1b 7f1d1d 450a0a",
  orange = "fff7ed ffedd5 fed7aa fdba74 fb923c f97316 ea580c c2410c 9a3412 7c2d12 431407",
  amber = "fffbeb fef3c7 fde68a fcd34d fbbf24 f59e0b d97706 b45309 92400e 78350f 451a03",
  yellow = "fefce8 fef9c3 fef08a fde047 facc15 eab308 ca8a04 a16207 854d0e 713f12 422006",
  lime = "f7fee7 ecfccb d9f99d bef264 a3e635 84cc16 65a30d 4d7c0f 3f6212 365314 1a2e05",
  green = "f0fdf4 dcfce7 bbf7d0 86efac 4ade80 22c55e 16a34a 15803d 166534 14532d 052e16",
  emerald = "ecfdf5 d1fae5 a7f3d0 6ee7b7 34d399 10b981 059669 047857 065f46 064e3b 022c22",
  teal = "f0fdfa ccfbf1 99f6e4 5eead4 2dd4bf 14b8a6 0d9488 0f766e 115e59 134e4a 042f2e",
  cyan = "ecfeff cffafe a5f3fc 67e8f9 22d3ee 06b6d4 0891b2 0e7490 155e75 164e63 083344",
  sky = "f0f9ff e0f2fe bae6fd 7dd3fc 38bdf8 0ea5e9 0284c7 0369a1 075985 0c4a6e 082f49",
  blue = "eff6ff dbeafe bfdbfe 93c5fd 60a5fa 3b82f6 2563eb 1d4ed8 1e40af 1e3a8a 172554",
  indigo = "eef2ff e0e7ff c7d2fe a5b4fc 818cf8 6366f1 4f46e5 4338ca 3730a3 312e81 1e1b4b",
  violet = "f5f3ff ede9fe ddd6fe c4b5fd a78bfa 8b5cf6 7c3aed 6d28d9 5b21b6 4c1d95 2e1065",
  purple = "faf5ff f3e8ff e9d5ff d8b4fe c084fc a855f7 9333ea 7e22ce 6b21a8 581c87 3b0764",
  fuchsia = "fdf4ff fae8ff f5d0fe f0abfc e879f9 d946ef c026d3 a21caf 86198f 701a75 4a044e",
  pink = "fdf2f8 fce7f3 fbcfe8 f9a8d4 f472b6 ec4899 db2777 be185d 9d174d 831843 500724",
  rose = "fff1f2 ffe4e6 fecdd3 fda4af fb7185 f43f5e e11d48 be123c 9f1239 881337 4c0519",
}
for family, list in pairs(FAMILIES) do
  local shades, i = {}, 0
  for hex in list:gmatch("%x+") do
    i = i + 1
    shades[SHADES[i]] = hex
  end
  PALETTE[family] = shades
end

local SINGLE = {
  white = "ffffff",
  black = "000000",
}

-- WoW palette: the client's own colours, under Tailwind-style names (bg-class-warrior, text-item-epic).
-- Class colours are the Classic RAID_CLASS_COLORS; item colours are the ITEM_QUALITY_COLORS.
local WOW = {
  ["class-druid"] = "ff7d0a", ["class-hunter"] = "abd473", ["class-mage"] = "69ccf0",
  ["class-paladin"] = "f58cb1", ["class-priest"] = "ffffff", ["class-rogue"] = "fff569",
  ["class-shaman"] = "0070de", ["class-warlock"] = "9482c9", ["class-warrior"] = "c79c6e",
  ["item-poor"] = "9d9d9d", ["item-common"] = "ffffff", ["item-uncommon"] = "1eff00",
  ["item-rare"] = "0070dd", ["item-epic"] = "a335ee", ["item-legendary"] = "ff8000",
  ["item-artifact"] = "e6cc80", ["item-heirloom"] = "00ccff",
  ["power-mana"] = "0000ff", ["power-rage"] = "ff0000", ["power-focus"] = "ff8040",
  ["power-energy"] = "ffff00",
  ["coin-gold"] = "ffd100", ["coin-silver"] = "c0c0c0", ["coin-copper"] = "b87333",
}

local RADIUS = { [""] = 4, none = 0, sm = 2, md = 6, lg = 8, xl = 12, ["2xl"] = 16, full = 9999 }

local FONT_SIZE = {
  xs = 12, sm = 14, base = 16, lg = 18, xl = 20, ["2xl"] = 24, ["3xl"] = 30,
}

-- Font families (font-sans, font-serif, font-mono): faces the client already ships, no bundled
-- fonts. Sans follows the locale (STANDARD_TEXT_FONT). Serif is MORPHEUS, a calligraphic face.
-- The client ships no fixed-width face, so mono is ARIALN, a narrow sans: the closest available,
-- not truly monospace.
local FONT_FAMILY = {
  serif = "Fonts\\MORPHEUS.TTF",
  mono = "Fonts\\ARIALN.TTF",
}
local FALLBACK_SANS = "Fonts\\FRIZQT__.TTF"

local function fromHex(hex, alpha)
  return {
    tonumber(hex:sub(1, 2), 16) / 255,
    tonumber(hex:sub(3, 4), 16) / 255,
    tonumber(hex:sub(5, 6), 16) / 255,
    alpha,
  }
end

-- Consumer additions and overrides (see Theme.lua). Looked up before the built-in tables.
local custom = { colors = {}, spacing = {}, radius = {}, fontSize = {} }

--- Internal, used by Theme.Extend: replace or add custom colours. map: name -> { r, g, b, a }.
function T.SetCustomColors(map)
  for name, rgba in pairs(map) do custom.colors[name] = rgba end
end

--- Internal, used by Theme.Extend: replace or add custom steps of a scale.
--- kind: "spacing" | "radius" | "fontSize". map: name -> pixels.
function T.SetCustomScale(kind, map)
  for name, px in pairs(map) do custom[kind][name] = px end
end

-- Tailwind's default border colour, used when "border" has no colour class.
T.DEFAULT_BORDER = fromHex("e5e7eb", 1)

-- Spacing token ("4", "0.5", "px") -> pixels. 1 unit = 4px, like Tailwind's default scale.
function T.Spacing(token)
  local own = custom.spacing[token]
  if own then return own end
  if token == "px" then return 1 end
  if type(token) ~= "string" or not token:match("^%d+%.?%d*$") then return nil end
  local n = tonumber(token)
  if not n then return nil end
  return n * 4
end

-- Colour name ("slate-800", "class-mage", "item-epic", "white", "transparent") -> {r, g, b, a} in 0..1, or nil.
-- opacity is a percentage 0..100 (the "/50" suffix in "bg-black/50").
function T.Color(name, opacity)
  if type(name) ~= "string" then return nil end
  local alpha = 1
  if opacity then alpha = opacity / 100 end
  local own = custom.colors[name]
  if own then return { own[1], own[2], own[3], opacity and alpha or own[4] } end
  if name == "transparent" then return { 0, 0, 0, 0 } end
  if SINGLE[name] then return fromHex(SINGLE[name], alpha) end
  if WOW[name] then return fromHex(WOW[name], alpha) end
  local family, shade = name:match("^(%a+)%-(%d+)$")
  local hex = family and PALETTE[family] and PALETTE[family][shade]
  if not hex then return nil end
  return fromHex(hex, alpha)
end

-- Radius suffix ("", "lg", "full") -> pixels, or nil.
function T.Radius(suffix)
  return custom.radius[suffix] or RADIUS[suffix]
end

-- Family name ("sans", "serif", "mono") -> font file path, or nil.
function T.FontFamily(name)
  if name == "sans" then return STANDARD_TEXT_FONT or FALLBACK_SANS end
  return FONT_FAMILY[name]
end

-- Font size suffix ("sm", "base") -> pixels, or nil.
function T.FontSize(suffix)
  return custom.fontSize[suffix] or FONT_SIZE[suffix]
end
