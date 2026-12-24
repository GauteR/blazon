-- Design tokens. Pure Lua (no WoW API), so it is testable outside the client.
-- Colour values follow the Tailwind CSS v3 default palette (MIT, https://github.com/tailwindlabs/tailwindcss).
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

TW.Tokens = TW.Tokens or {}
local T = TW.Tokens

local PALETTE = {
  slate = {
    ["50"] = "f8fafc", ["100"] = "f1f5f9", ["200"] = "e2e8f0", ["300"] = "cbd5e1", ["400"] = "94a3b8",
    ["500"] = "64748b", ["600"] = "475569", ["700"] = "334155", ["800"] = "1e293b", ["900"] = "0f172a",
    ["950"] = "020617",
  },
  red = { ["400"] = "f87171", ["500"] = "ef4444", ["600"] = "dc2626" },
  amber = { ["400"] = "fbbf24", ["500"] = "f59e0b", ["600"] = "d97706" },
  yellow = { ["400"] = "facc15", ["500"] = "eab308" },
  green = { ["400"] = "4ade80", ["500"] = "22c55e", ["600"] = "16a34a" },
  blue = { ["400"] = "60a5fa", ["500"] = "3b82f6", ["600"] = "2563eb" },
}

local SINGLE = {
  white = "ffffff",
  black = "000000",
}

local RADIUS = { [""] = 4, none = 0, sm = 2, md = 6, lg = 8, xl = 12, ["2xl"] = 16, full = 9999 }

local FONT_SIZE = {
  xs = 12, sm = 14, base = 16, lg = 18, xl = 20, ["2xl"] = 24, ["3xl"] = 30,
}

local function fromHex(hex, alpha)
  return {
    tonumber(hex:sub(1, 2), 16) / 255,
    tonumber(hex:sub(3, 4), 16) / 255,
    tonumber(hex:sub(5, 6), 16) / 255,
    alpha,
  }
end

-- Tailwind's default border colour, used when "border" has no colour class.
T.DEFAULT_BORDER = fromHex("e5e7eb", 1)

-- Spacing token ("4", "0.5", "px") -> pixels. 1 unit = 4px, like Tailwind's default scale.
function T.Spacing(token)
  if token == "px" then return 1 end
  if type(token) ~= "string" or not token:match("^%d+%.?%d*$") then return nil end
  local n = tonumber(token)
  if not n then return nil end
  return n * 4
end

-- Colour name ("slate-800", "white", "transparent") -> {r, g, b, a} in 0..1, or nil.
-- opacity is a percentage 0..100 (the "/50" suffix in "bg-black/50").
function T.Color(name, opacity)
  if type(name) ~= "string" then return nil end
  local alpha = 1
  if opacity then alpha = opacity / 100 end
  if name == "transparent" then return { 0, 0, 0, 0 } end
  if SINGLE[name] then return fromHex(SINGLE[name], alpha) end
  local family, shade = name:match("^(%a+)%-(%d+)$")
  local hex = family and PALETTE[family] and PALETTE[family][shade]
  if not hex then return nil end
  return fromHex(hex, alpha)
end

-- Radius suffix ("", "lg", "full") -> pixels, or nil.
function T.Radius(suffix)
  return RADIUS[suffix]
end

-- Font size suffix ("sm", "base") -> pixels, or nil.
function T.FontSize(suffix)
  return FONT_SIZE[suffix]
end
