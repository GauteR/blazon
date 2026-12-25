-- Text case transforms (Tailwind: uppercase, lowercase, capitalize). Pure Lua (no WoW API).
--
-- Does not rely on string.upper/lower, whose handling of non-ASCII letters on the client is
-- unconfirmed. Covers ASCII and the Latin-1 Supplement letters (Nordic, German, French, Spanish,
-- Portuguese, Italian, ...), read as UTF-8. Other scripts are left unchanged.
-- Colour codes, textures, links and other |-escapes are never transformed; link text is.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

TW.Case = TW.Case or {}
local C = TW.Case

local function upperChar(ch)
  if #ch == 1 then
    local b = ch:byte()
    if b >= 97 and b <= 122 then return string.char(b - 32) end
  elseif #ch == 2 and ch:byte(1) == 195 then
    local b = ch:byte(2)
    if b >= 160 and b <= 190 and b ~= 183 then return string.char(195, b - 32) end -- not the division sign
  end
  return ch
end

local function lowerChar(ch)
  if #ch == 1 then
    local b = ch:byte()
    if b >= 65 and b <= 90 then return string.char(b + 32) end
  elseif #ch == 2 and ch:byte(1) == 195 then
    local b = ch:byte(2)
    if b >= 128 and b <= 158 and b ~= 151 then return string.char(195, b + 32) end -- not the multiplication sign
  end
  return ch
end

local function isWhitespace(ch)
  return ch == " " or ch == "\t" or ch == "\n" or ch == "\r"
end

local function isWordChar(ch)
  local b = ch:byte()
  return #ch > 1 or (b >= 48 and b <= 57) or (b >= 65 and b <= 90) or (b >= 97 and b <= 122)
end

-- Calls fn(ch) for each UTF-8 character of text and joins the results. A lead byte (194-244) takes
-- the continuation bytes (128-191) after it; an ASCII byte is always a character of its own; any
-- other byte (a stray continuation byte, 192, 193, 245+) is a character of one byte, so invalid
-- input passes through untouched.
local function eachChar(text, fn)
  local out, i, n = {}, 1, #text
  while i <= n do
    local b = text:byte(i)
    local j = i
    if b >= 194 and b <= 244 then
      while j < n do
        local nb = text:byte(j + 1)
        if nb < 128 or nb > 191 then break end
        j = j + 1
      end
    end
    out[#out + 1] = fn(text:sub(i, j))
    i = j + 1
  end
  return table.concat(out)
end

local function plain(text, mode, state)
  return eachChar(text, function(ch)
    if mode == "uppercase" then return upperChar(ch) end
    if mode == "lowercase" then return lowerChar(ch) end
    -- capitalize: raise the first letter of each word
    local out = ch
    if state.wordStart then out = upperChar(ch) end
    if isWhitespace(ch) then
      state.wordStart = true
    elseif isWordChar(ch) then
      state.wordStart = false
    end
    return out
  end)
end

-- Length of the |-escape starting at index i (text:byte(i) is "|"), and whether it starts a word.
local function escapeLength(text, i)
  local c = text:sub(i + 1, i + 1)
  if c == "|" then return 2 end
  if c == "c" then
    if text:find("^%x%x%x%x%x%x%x%x", i + 2) then return 10 end -- |cAARRGGBB
    local _, e = text:find("^n[^:|]*:", i + 2)                  -- |cnCOLOR_NAME:
    if e then return e - i + 1 end
    return 2
  end
  if c == "T" or c == "A" or c == "H" then
    local close = c == "H" and "|h" or ("|" .. c:lower())
    local e = text:find(close, i + 2, true)
    if e then return e + 1 - i + 1 end
    return 2
  end
  if c == "" then return 1 end
  return 2
end

--- mode: "uppercase", "lowercase", "capitalize"; anything else (including "none") returns the text
--- unchanged. Non-strings are returned as they are.
function C.Transform(text, mode)
  if type(text) ~= "string" then return text end
  if mode ~= "uppercase" and mode ~= "lowercase" and mode ~= "capitalize" then return text end

  local out, state = {}, { wordStart = true }
  local plainStart, i, n = 1, 1, #text
  while i <= n do
    if text:byte(i) == 124 then -- "|"
      if i > plainStart then out[#out + 1] = plain(text:sub(plainStart, i - 1), mode, state) end
      local len = escapeLength(text, i)
      out[#out + 1] = text:sub(i, i + len - 1)
      if text:sub(i, i + 1) == "|n" then state.wordStart = true end
      i = i + len
      plainStart = i
    else
      i = i + 1
    end
  end
  if n >= plainStart then out[#out + 1] = plain(text:sub(plainStart, n), mode, state) end
  return table.concat(out)
end
