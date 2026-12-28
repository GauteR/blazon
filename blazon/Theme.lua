-- Theme customisation, like `theme.extend` in tailwind.config.js. Pure Lua (no WoW API).
--
--   Blazon.Theme.Extend({ colors = { brand = "#1e293b" } })
--
-- One global theme: the last Extend wins on a name clash. Custom values are looked up before the
-- built-in ones, so a built-in name can be overridden. Call it before creating frames: it clears
-- the parser cache, but frames that are already styled keep their look.
Blazon = Blazon or {}
local BZ = Blazon
local T = BZ.Tokens

BZ.Theme = BZ.Theme or {}
local Theme = BZ.Theme

--- Add or override theme values. Raises an error (and changes nothing) on invalid input.
function Theme.Extend(spec)
  local colors = {}
  for name, value in pairs((spec and spec.colors) or {}) do
    colors[name] = BZ.Values.Color((value:gsub("%s+", "")))
  end
  T.SetCustomColors(colors)
  BZ.Parser.ClearCache()
end
