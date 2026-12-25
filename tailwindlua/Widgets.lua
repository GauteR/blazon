-- Public widget API: TailwindLUA.Box, TailwindLUA.Text, TailwindLUA.Button.
-- Not created when Config.ENABLED is false (addons using it should check for TailwindLUA.Box).
--
--   local box = TailwindLUA.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
--   box:SetClasses("w-64 h-32 bg-slate-900")
--   local btn = TailwindLUA.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

if not (TW.Config and TW.Config.ENABLED) then return end

local P, S, A, L, K = TW.Parser, TW.Style, TW.Apply, TW.Layout, TW.Contrast

-- Size of a child for layout. FontStrings report their text size through GetStringWidth/Height
-- until they get an explicit size.
local function measure(child)
  local w, h = child:GetWidth(), child:GetHeight()
  if (not w or w == 0) and child.GetStringWidth then w = child:GetStringWidth() end
  if (not h or h == 0) and child.GetStringHeight then h = child:GetStringHeight() end
  return { w or 0, h or 0 }
end

-- Position the children of a flex container, and fit the container to its content when it has no
-- width/height class.
local function relayout(frame)
  local tw = frame.tw
  local style = tw.style
  if not style or style.display ~= "flex" then return end

  -- absolute children position themselves and hidden ones take no space: neither is in the flow
  local flow = {}
  for _, child in ipairs(tw.children) do
    local cs = child.tw and child.tw.style
    if not (cs and (cs.position == "absolute" or cs.hidden == true)) then flow[#flow + 1] = child end
  end

  local sizes = {}
  for i, child in ipairs(flow) do sizes[i] = measure(child) end
  local result = L.Compute(style, sizes)

  for i, child in ipairs(flow) do
    local item = result.items[i]
    child:ClearAllPoints()
    child:SetPoint("TOPLEFT", frame, "TOPLEFT", item.x, -item.y)
    if item.w ~= sizes[i][1] then child:SetWidth(item.w) end
    if item.h ~= sizes[i][2] then child:SetHeight(item.h) end
  end
  if not style.width then frame:SetWidth(result.width) end
  if not style.height then frame:SetHeight(result.height) end
end

-- Config.STRICT: report text/background pairs below WCAG AA, once per classes + colours.
local reported = {}
local function colourKey(c) return c and (c[1] .. "," .. c[2] .. "," .. c[3] .. "," .. (c[4] or 1)) or "-" end
local function checkContrast(frame)
  if not (TW.Config.STRICT and K and DEFAULT_CHAT_FRAME) then return end
  local style = frame.tw.style
  local verdict = K.Check(style)
  if not verdict or verdict.ok then return end
  local key = (frame.tw.classes or "") .. "|" .. colourKey(style.textColor) .. "|" .. colourKey(style.bg)
  if reported[key] then return end
  reported[key] = true
  DEFAULT_CHAT_FRAME:AddMessage(string.format(
    "TailwindLUA: low contrast %.2f:1 (needs %.1f:1) in '%s'", verdict.ratio, verdict.required, frame.tw.classes or ""))
end

local function repaint(frame)
  local tw = frame.tw
  local s = tw.state
  tw.style = S.Resolve(tw.parsed, {
    hover = s.hover,
    active = s.pressed or s.locked,
    disabled = s.disabled,
  })
  if A.Frame(frame, tw.style) then relayout(frame) end
  checkContrast(frame)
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
  frame.tw = { parsed = P.Parse(classes), classes = classes, state = {}, children = {} }
  -- Flex containers position the children added with Add (they must already be children of this
  -- frame). Without a flex class nothing is positioned.
  function frame:Add(child)
    table.insert(self.tw.children, child)
    relayout(self)
    return self
  end
  function frame:Relayout() relayout(self) end
  function frame:SetClasses(newClasses)
    self.tw.parsed = P.Parse(newClasses)
    self.tw.classes = newClasses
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

--- Styled text. Takes the text classes plus w-* and h-* (needed for alignment). fs:SetClasses(classes)
--- restyles it. opts: font (font object name, default "GameFontHighlight").
function TW.Text(parent, classes, text, opts)
  local fs = parent:CreateFontString(nil, "OVERLAY", (opts and opts.font) or "GameFontHighlight")
  A.WrapSetText(fs)
  fs:SetText(text or "")
  local function style(c)
    local resolved = S.Resolve(P.Parse(c), nil)
    fs.tw = { style = resolved } -- lets a flex parent see that this text is absolutely positioned
    return resolved
  end
  A.Text(fs, style(classes), true)
  function fs:SetClasses(newClasses)
    A.Text(self, style(newClasses), true)
  end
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
  A.WrapSetText(label)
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
