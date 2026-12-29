-- Merge a parsed class string with the active interaction states. Pure Lua (no WoW API).
--
--   Style.Resolve(parsed, { hover = true, focus = false, active = false, disabled = false })
--     -> style table
--
-- Variant priority, lowest to highest: first, last, group-hover, group-focus, group-active,
-- hover, focus, active, disabled. A variant only overrides the fields it sets. A stacked variant
-- ("hover:disabled:") applies only when all its states are active; the highest state it names
-- decides its rank, then the number of states (so a stack beats the single states it contains,
-- but never a higher single state). The result is a fresh table (the cached parse result is never
-- mutated); nested tables such as padding and colours are shared and must be treated as read-only.
Blazon = Blazon or {}
local BZ = Blazon

BZ.Style = BZ.Style or {}
local S = BZ.Style

assert(BZ.Parser, "Blazon: Parser.lua must load before Style.lua")
local ORDER = BZ.Parser.STATE_ORDER
local RANK = {}
for rank, name in ipairs(ORDER) do RANK[name] = rank end

-- Entry key ("hover" or "hover:disabled") -> its states and a sort score. The highest-priority
-- state decides first (so a stack of low states never beats a disabled: class), then the number
-- of states (a stack beats the single state it contains), then the combination.
local infoCache = {}
local function entryInfo(key)
  local hit = infoCache[key]
  if hit then return hit.states, hit.score end
  local states, sum, top = {}, 0, 0
  for name in key:gmatch("[^:]+") do
    states[#states + 1] = name
    local rank = RANK[name] or 0
    sum = sum + 2 ^ rank
    if rank > top then top = rank end
  end
  local score = top * 100000 + #states * 1000 + sum
  infoCache[key] = { states = states, score = score }
  return states, score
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
