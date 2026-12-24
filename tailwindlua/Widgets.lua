-- Public widget API: TailwindLUA.Box, TailwindLUA.Text, TailwindLUA.Button.
-- Not created when Config.ENABLED is false (consumers keep a fallback).
--
--   local box = TailwindLUA.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
--   box:SetClasses("w-64 h-32 bg-slate-900")
--   local btn = TailwindLUA.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

if not (TW.Config and TW.Config.ENABLED) then return end

local P, S, A = TW.Parser, TW.Style, TW.Apply

local function repaint(frame)
  local tw = frame.tw
  local s = tw.state
  A.Frame(frame, S.Resolve(tw.parsed, {
    hover = s.hover,
    active = s.pressed or s.locked,
    disabled = s.disabled,
  }))
end

local function hasStateVariants(parsed)
  local v = parsed.variants
  return v.hover ~= nil or v.active ~= nil or v.disabled ~= nil
end

-- HookScript keeps these handlers when callers later SetScript their own OnEnter/OnLeave.
local function ensureHooks(frame)
  local tw = frame.tw
  if tw.hooked then return end
  tw.hooked = true
  frame:EnableMouse(true)
  frame:HookScript("OnEnter", function()
    tw.state.hover = true
    repaint(frame)
  end)
  frame:HookScript("OnLeave", function()
    tw.state.hover = false
    tw.state.pressed = false
    repaint(frame)
  end)
  frame:HookScript("OnMouseDown", function()
    if not tw.state.disabled then
      tw.state.pressed = true
      repaint(frame)
    end
  end)
  frame:HookScript("OnMouseUp", function()
    tw.state.pressed = false
    repaint(frame)
  end)
end

local function attach(frame, classes, alwaysHook)
  frame.tw = { parsed = P.Parse(classes), state = {} }
  function frame:SetClasses(newClasses)
    self.tw.parsed = P.Parse(newClasses)
    if alwaysHook or hasStateVariants(self.tw.parsed) then ensureHooks(self) end
    repaint(self)
  end
  if alwaysHook or hasStateVariants(frame.tw.parsed) then ensureHooks(frame) end
  repaint(frame)
end

local function createFrame(kind, name, parent)
  local ok, frame = pcall(CreateFrame, kind, name, parent, "BackdropTemplate")
  if not ok or not frame then
    frame = CreateFrame(kind, name, parent)
  end
  return frame
end

--- Plain styled frame. opts: name.
function TW.Box(parent, classes, opts)
  local frame = createFrame("Frame", opts and opts.name, parent)
  attach(frame, classes, false)
  return frame
end

--- Styled text. opts: font (font object name, default "GameFontHighlight").
function TW.Text(parent, classes, text, opts)
  local fs = parent:CreateFontString(nil, "OVERLAY", (opts and opts.font) or "GameFontHighlight")
  fs:SetText(text or "")
  A.Text(fs, S.Resolve(P.Parse(classes), nil))
  return fs
end

--- Styled button with hover, pressed (active:) and disabled states. opts: name, text.
--- Keeps the usual Button API: SetText/GetText, Enable/Disable/SetEnabled, LockHighlight/
--- UnlockHighlight (marks a selected button through active:) and SetScript("OnClick").
function TW.Button(parent, classes, opts)
  opts = opts or {}
  local btn = createFrame("Button", opts.name, parent)
  btn:RegisterForClicks("LeftButtonUp")

  local label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  label:SetPoint("CENTER", 0, 0)
  label:SetText(opts.text or "")
  btn.label = label

  local nativeEnable, nativeDisable = btn.Enable, btn.Disable
  function btn:Enable()
    nativeEnable(self)
    self.tw.state.disabled = false
    repaint(self)
  end
  function btn:Disable()
    nativeDisable(self)
    self.tw.state.disabled = true
    self.tw.state.pressed = false
    repaint(self)
  end
  function btn:SetEnabled(enabled)
    if enabled then self:Enable() else self:Disable() end
  end
  function btn:LockHighlight()
    self.tw.state.locked = true
    repaint(self)
  end
  function btn:UnlockHighlight()
    self.tw.state.locked = false
    repaint(self)
  end
  function btn:SetText(text) label:SetText(text or "") end
  function btn:GetText() return label:GetText() end

  attach(btn, classes, true)
  return btn
end
