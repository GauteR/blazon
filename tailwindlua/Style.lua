-- Merge a parsed class string with the active interaction states. Pure Lua (no WoW API).
--
--   Style.Resolve(parsed, { hover = true, active = false, disabled = false }) -> style table
--
-- Variant priority, lowest to highest: hover, active, disabled. A variant only overrides the
-- fields it sets. The result is a fresh table (the cached parse result is never mutated); nested
-- tables such as padding and colours are shared and must be treated as read-only.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

TW.Style = TW.Style or {}
local S = TW.Style

local ORDER = { "hover", "active", "disabled" }

function S.Resolve(parsed, state)
  local out = {}
  if not parsed then return out end
  for key, value in pairs(parsed.base) do out[key] = value end
  if not state then return out end
  for _, name in ipairs(ORDER) do
    local variant = parsed.variants[name]
    if state[name] and variant then
      for key, value in pairs(variant) do out[key] = value end
    end
  end
  return out
end
