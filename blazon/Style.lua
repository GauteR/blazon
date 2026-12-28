-- Merge a parsed class string with the active interaction states. Pure Lua (no WoW API).
--
--   Style.Resolve(parsed, { hover = true, focus = false, active = false, disabled = false }) -> style table
--
-- Variant priority, lowest to highest: first, last, hover, focus, active, disabled. A variant only overrides the
-- fields it sets. A stacked variant ("hover:disabled:") applies only when all its states are
-- active, and beats any entry with fewer states. The result is a fresh table (the cached parse
-- result is never mutated); nested tables such as padding and colours are shared and must be
-- treated as read-only.
Blazon = Blazon or {}
local BZ = Blazon

BZ.Style = BZ.Style or {}
local S = BZ.Style

assert(BZ.Parser, "Blazon: Parser.lua must load before Style.lua")
local ORDER = BZ.Parser.STATE_ORDER
local RANK = {}
for rank, name in ipairs(ORDER) do RANK[name] = rank end

-- Entry key ("hover" or "hover:disabled") -> its states and a sort score: more states first,
-- then higher-priority states.
local function entryInfo(key)
  local states, score = {}, 0
  for name in key:gmatch("[^:]+") do
    states[#states + 1] = name
    score = score + 2 ^ (RANK[name] or 0)
  end
  return states, #states * 1000 + score
end

-- A size or an inset is either pixels or a percentage of the parent: a variant that sets one drops the other.
local TWINS = {
  { "width", "widthPct" }, { "height", "heightPct" },
  { "minWidth", "minWidthPct" }, { "maxWidth", "maxWidthPct" },
  { "minHeight", "minHeightPct" }, { "maxHeight", "maxHeightPct" },
  { "left", "leftPct" }, { "right", "rightPct" }, { "top", "topPct" }, { "bottom", "bottomPct" },
  { "translateX", "translateXPct" }, { "translateY", "translateYPct" },
}

function S.Resolve(parsed, state)
  local out = {}
  if not parsed then return out end
  for key, value in pairs(parsed.base) do out[key] = value end
  if not state then return out end
  local active = {}
  for key, variant in pairs(parsed.variants) do
    local states, score = entryInfo(key)
    local all = #states > 0
    for _, name in ipairs(states) do
      if not state[name] then all = false end
    end
    if all then active[#active + 1] = { variant = variant, score = score } end
  end
  table.sort(active, function(a, b) return a.score < b.score end)
  for _, entry in ipairs(active) do
    local variant = entry.variant
    for key, value in pairs(variant) do out[key] = value end
    for _, twin in ipairs(TWINS) do
      if variant[twin[1]] ~= nil then out[twin[2]] = nil end
      if variant[twin[2]] ~= nil then out[twin[1]] = nil end
    end
  end
  return out
end
