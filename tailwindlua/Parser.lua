-- Class string -> style table. Pure Lua (no WoW API).
--
--   local r = TailwindLUA.Parser.Parse("p-4 bg-slate-800 hover:bg-slate-700")
--   r.base      style applied always
--   r.variants  { hover = style, disabled = style, active = style }
--   r.unknown   class names that were not recognised, in order
--
-- Results are cached per class string and shared: do not mutate them.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA
local T = TW.Tokens

TW.Parser = TW.Parser or {}
local P = TW.Parser

local VARIANTS = { hover = true, disabled = true, active = true }
local JUSTIFY = { start = true, center = true, ["end"] = true, between = true }
local ITEMS = { start = true, center = true, ["end"] = true, stretch = true }
local BORDER_WIDTH = { ["0"] = 0, ["2"] = 2, ["4"] = 4, ["8"] = 8 }

local cache = {}
local unknownHandler = nil

function P.SetUnknownHandler(fn)
  unknownHandler = fn
end

-- "slate-800/50" -> colour table (or nil)
local function parseColor(spec)
  local name, opacity = spec:match("^(.-)/(%d+)$")
  if name then return T.Color(name, tonumber(opacity)) end
  return T.Color(spec)
end

local function setSides(style, which, value)
  local p = style.padding
  if not p then
    p = { top = 0, right = 0, bottom = 0, left = 0 }
    style.padding = p
  end
  if which == "" or which == "x" or which == "l" then p.left = value end
  if which == "" or which == "x" or which == "r" then p.right = value end
  if which == "" or which == "y" or which == "t" then p.top = value end
  if which == "" or which == "y" or which == "b" then p.bottom = value end
end

-- Apply one utility class to a style table. Returns true when recognised.
local function applyUtility(style, cls)
  -- padding: p-4, px-2, pt-0 ...
  local side, rest = cls:match("^p([xytrbl]?)%-(.+)$")
  if side then
    local v = T.Spacing(rest)
    if v == nil then return false end
    setSides(style, side, v)
    return true
  end

  rest = cls:match("^w%-(.+)$")
  if rest then
    local v = T.Spacing(rest)
    if v == nil then return false end
    style.width = v
    return true
  end

  rest = cls:match("^h%-(.+)$")
  if rest then
    local v = T.Spacing(rest)
    if v == nil then return false end
    style.height = v
    return true
  end

  rest = cls:match("^size%-(.+)$")
  if rest then
    local v = T.Spacing(rest)
    if v == nil then return false end
    style.width, style.height = v, v
    return true
  end

  rest = cls:match("^gap%-(.+)$")
  if rest then
    local v = T.Spacing(rest)
    if v == nil then return false end
    style.gap = v
    return true
  end

  rest = cls:match("^bg%-(.+)$")
  if rest then
    local c = parseColor(rest)
    if not c then return false end
    style.bg = c
    return true
  end

  if cls == "border" then
    style.borderWidth = 1
    return true
  end
  rest = cls:match("^border%-(.+)$")
  if rest then
    if BORDER_WIDTH[rest] then
      style.borderWidth = BORDER_WIDTH[rest]
      return true
    end
    local c = parseColor(rest)
    if not c then return false end
    style.borderColor = c
    return true
  end

  if cls == "rounded" then
    style.radius = T.Radius("")
    return true
  end
  rest = cls:match("^rounded%-(.+)$")
  if rest then
    local v = T.Radius(rest)
    if v == nil then return false end
    style.radius = v
    return true
  end

  rest = cls:match("^text%-(.+)$")
  if rest then
    local size = T.FontSize(rest)
    if size then
      style.fontSize = size
      return true
    end
    local c = parseColor(rest)
    if not c then return false end
    style.textColor = c
    return true
  end

  if cls == "flex" then
    style.display = "flex"
    style.direction = style.direction or "row"
    return true
  end
  if cls == "flex-row" then
    style.direction = "row"
    return true
  end
  if cls == "flex-col" then
    style.direction = "column"
    return true
  end

  rest = cls:match("^justify%-(.+)$")
  if rest and JUSTIFY[rest] then
    style.justify = rest
    return true
  end

  rest = cls:match("^items%-(.+)$")
  if rest and ITEMS[rest] then
    style.items = rest
    return true
  end

  return false
end

local function parse(input)
  local result = { base = {}, variants = {}, unknown = {} }
  if type(input) ~= "string" then return result end

  for cls in input:gmatch("%S+") do
    local variant, utility = cls:match("^(%a+):(.+)$")
    local target, ok
    if variant then
      if VARIANTS[variant] then
        target = result.variants[variant]
        if not target then
          target = {}
          result.variants[variant] = target
        end
        ok = applyUtility(target, utility)
      else
        ok = false
      end
    else
      ok = applyUtility(result.base, cls)
    end

    if not ok then
      result.unknown[#result.unknown + 1] = cls
      if unknownHandler then
        unknownHandler(cls)
      elseif TW.Config and TW.Config.STRICT and DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("TailwindLUA: unknown class '" .. cls .. "'")
      end
    end
  end
  return result
end

function P.Parse(input)
  if type(input) ~= "string" then return parse(nil) end
  local hit = cache[input]
  if hit then return hit end
  hit = parse(input)
  cache[input] = hit
  return hit
end
