-- WoW adapter: applies a resolved style table to frames and font strings.
-- Uses BackdropTemplate when the client has it (fill and border from Interface\Buttons\WHITE8X8),
-- else a background texture (no border in that fallback).
-- Protected frames are not touched in combat: the latest style is kept and applied after combat.
--
-- Supported style fields today: width, height, bg, borderWidth, borderColor, textColor, fontSize.
-- Parsed but not rendered here: radius (WHITE8X8 has no rounded corners); padding and flex fields
-- are used by Widgets (layout).
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA
local T = TW.Tokens

TW.Apply = TW.Apply or {}
local A = TW.Apply

local WHITE = "Interface\\Buttons\\WHITE8X8"
local TRANSPARENT = { 0, 0, 0, 0 }

-- Per-frame bookkeeping, kept out of the frame table so we do not add fields to Blizzard objects.
local info = setmetatable({}, { __mode = "k" })
local pending = {}
local eventFrame

local function protectedInCombat(frame)
  if not (InCombatLockdown and InCombatLockdown()) then return false end
  return frame.IsProtected ~= nil and frame:IsProtected() and true or false
end

local function ensureEventFrame()
  if eventFrame or type(CreateFrame) ~= "function" then return end
  eventFrame = CreateFrame("Frame")
  eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
  eventFrame:SetScript("OnEvent", function() A.FlushPending() end)
end

--- Style a FontString: size and colour.
function A.Text(fontString, style)
  if style.fontSize then
    local path, _, flags = fontString:GetFont()
    fontString:SetFont(path or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", style.fontSize, flags)
  end
  local c = style.textColor
  if c then fontString:SetTextColor(c[1], c[2], c[3], c[4]) end
end

local function paintBackground(frame, style, st)
  local bg = style.bg or TRANSPARENT
  local bw = style.borderWidth or 0

  if frame.SetBackdrop then
    if st.backdropKey ~= bw then
      local backdrop = {
        bgFile = WHITE,
        insets = { left = bw, right = bw, top = bw, bottom = bw },
      }
      if bw > 0 then
        backdrop.edgeFile = WHITE
        backdrop.edgeSize = bw
      end
      frame:SetBackdrop(backdrop)
      st.backdropKey = bw
    end
    frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4])
    if bw > 0 then
      local bc = style.borderColor or T.DEFAULT_BORDER
      frame:SetBackdropBorderColor(bc[1], bc[2], bc[3], bc[4])
    end
  else
    if not st.bgTexture then
      st.bgTexture = frame:CreateTexture(nil, "BACKGROUND")
      st.bgTexture:SetAllPoints()
    end
    st.bgTexture:SetColorTexture(bg[1], bg[2], bg[3], bg[4])
  end
end

--- Apply a resolved style to a frame. Returns true when applied, false when deferred (protected
--- frame in combat).
function A.Frame(frame, style)
  if protectedInCombat(frame) then
    pending[frame] = style
    ensureEventFrame()
    return false
  end
  pending[frame] = nil

  local st = info[frame]
  if not st then
    st = {}
    info[frame] = st
  end

  if style.width then frame:SetWidth(style.width) end
  if style.height then frame:SetHeight(style.height) end
  paintBackground(frame, style, st)
  if frame.label then A.Text(frame.label, style) end
  return true
end

--- Apply styles that were deferred during combat. Runs on PLAYER_REGEN_ENABLED.
function A.FlushPending()
  local list = {}
  for frame, style in pairs(pending) do list[#list + 1] = { frame, style } end
  for _, entry in ipairs(list) do
    if not protectedInCombat(entry[1]) then
      A.Frame(entry[1], entry[2])
    end
  end
end
