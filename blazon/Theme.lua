-- Theme customisation, like `theme.extend` in tailwind.config.js. Pure Lua (no WoW API).
--
--   Blazon.Theme.Extend({
--     colors = {
--       brand = { DEFAULT = "#1e293b", light = "#334155" }, -- brand, brand-light
--       ["accent-500"] = "rgb(255,0,0)",
--     },
--   })
--
-- One global theme: the last Extend wins on a name clash. Custom values are looked up before the
-- built-in ones, so a built-in name can be overridden. Call it before creating frames: it clears
-- the parser cache, but frames that are already styled keep their look.
--
-- Invalid input raises an error and changes nothing (everything is checked before anything is applied).
Blazon = Blazon or {}
local BZ = Blazon

BZ.Theme = BZ.Theme or {}
local Theme = BZ.Theme

local SPEC_KEYS = { colors = true, spacing = true, borderRadius = true, fontSize = true }

-- Names already defined by an earlier Extend, to report overrides under Config.STRICT.
local defined = {}

local function fail(path, message)
  error("Blazon.Theme.Extend: " .. path .. ": " .. message, 0)
end

-- A name becomes part of a class ("bg-brand-light"), so it cannot hold characters that have a
-- meaning in a class string: "/" (opacity), "[" "]" (arbitrary values), ":" (variants), spaces.
local function validName(name)
  return type(name) == "string" and name:match("^%w[%w%.%-]*$") ~= nil
end

local function keyName(path, key)
  if type(key) == "number" and key == math.floor(key) then key = tostring(math.floor(key)) end
  if not validName(key) then
    fail(path, "invalid name " .. string.format("%q", tostring(key)) .. " (letters, digits, '.' and '-' only)")
  end
  return key
end

-- Walk a (possibly nested) colour table into flat name -> { r, g, b, a }.
local function flattenColors(node, prefix, path, out)
  for rawKey, value in pairs(node) do
    local segment = keyName(path, rawKey)
    local name
    if type(value) == "table" and segment == "DEFAULT" then
      fail(path, "DEFAULT must be a colour string")
    elseif segment == "DEFAULT" and prefix ~= "" then
      name = prefix
    elseif prefix ~= "" then
      name = prefix .. "-" .. segment
    else
      name = segment
    end
    local where = path .. "." .. segment
    if type(value) == "table" then
      flattenColors(value, name, where, out)
    else
      if type(value) ~= "string" then fail(where, "expected a colour string") end
      local rgba = BZ.Values.Color((value:gsub("%s+", "")))
      if not rgba then fail(where, "invalid colour " .. string.format("%q", value)) end
      if out[name] then fail(where, "defines '" .. name .. "' twice") end
      out[name] = rgba
    end
  end
end

-- A length in pixels: a bare number, or a px / rem string ("18px", "4.5rem").
local function toPixels(where, value)
  local px
  if type(value) == "number" and value >= 0 then
    px = value
  elseif type(value) == "string" then
    px = BZ.Values.Length((value:gsub("%s+", "")))
  end
  if px == nil then
    fail(where, "expected a length such as 12, \"12px\" or \"0.75rem\", got " .. string.format("%q", tostring(value)))
  end
  return px
end

-- A flat table of name -> length. reserved: names the parser handles before a theme lookup.
local function flattenScale(node, path, reserved)
  if type(node) ~= "table" then fail(path, "expected a table") end
  local out = {}
  for rawKey, value in pairs(node) do
    local name = keyName(path, rawKey)
    local where = path .. "." .. name
    if reserved[name] then fail(where, "'" .. name .. "' is reserved") end
    out[name] = toPixels(where, value)
  end
  return out
end

local RESERVED_SPACING = { auto = true, full = true }
-- text-left/center/right and text-shadow-* are read before a font size, and a colour name would
-- hide text-<colour>: such names are rejected instead of being silently ignored.
local RESERVED_FONT_SIZE = { left = true, center = true, right = true }

-- Custom font size names, to keep a later colour from reusing one.
local fontSizeNames = {}

--- Add or override theme values. Raises an error (and changes nothing) on invalid input.
function Theme.Extend(spec)
  if type(spec) ~= "table" then fail("spec", "expected a table") end
  for key in pairs(spec) do
    if not SPEC_KEYS[key] then fail("spec", "unknown key " .. string.format("%q", tostring(key))) end
  end

  local colors = {}
  if spec.colors ~= nil then
    if type(spec.colors) ~= "table" then fail("colors", "expected a table") end
    flattenColors(spec.colors, "", "colors", colors)
  end

  local spacing = spec.spacing ~= nil and flattenScale(spec.spacing, "spacing", RESERVED_SPACING) or {}

  local fontSize = {}
  if spec.fontSize ~= nil then
    fontSize = flattenScale(spec.fontSize, "fontSize", RESERVED_FONT_SIZE)
    for name in pairs(fontSize) do
      local where = "fontSize." .. name
      if name:match("^shadow%-") then fail(where, "'" .. name .. "' would shadow text-shadow-* classes") end
      if colors[name] or BZ.Tokens.Color(name) then
        fail(where, "'" .. name .. "' is also a colour name, so text-" .. name .. " would be ambiguous")
      end
    end
  end
  for name in pairs(colors) do
    if fontSize[name] or fontSizeNames[name] then
      fail("colors." .. name, "'" .. name .. "' is also a font size name, so text-" .. name .. " would be ambiguous")
    end
  end

  local radius = {}
  if spec.borderRadius ~= nil then
    -- DEFAULT is the plain "rounded" class, which T.Radius reads as the empty suffix.
    for name, px in pairs(flattenScale(spec.borderRadius, "borderRadius", {})) do
      radius[name == "DEFAULT" and "" or name] = px
    end
  end

  -- Everything is valid: apply.
  for name in pairs(colors) do
    if defined[name] and BZ.Config and BZ.Config.STRICT and DEFAULT_CHAT_FRAME then
      DEFAULT_CHAT_FRAME:AddMessage("Blazon: theme colour '" .. name .. "' was already defined and is overridden")
    end
    defined[name] = true
  end
  BZ.Tokens.SetCustomColors(colors)
  BZ.Tokens.SetCustomScale("spacing", spacing)
  BZ.Tokens.SetCustomScale("radius", radius)
  BZ.Tokens.SetCustomScale("fontSize", fontSize)
  for name in pairs(fontSize) do fontSizeNames[name] = true end
  BZ.Parser.ClearCache()
end
