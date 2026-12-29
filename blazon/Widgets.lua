-- Public widget API: Blazon.Box, Blazon.Text, Blazon.Button.
-- Always created. Addons that treat Blazon as optional check for Blazon.Box (nil when not installed).
--
--   local box = Blazon.Box(UIParent, "w-64 h-32 bg-slate-800 border border-slate-600 hover:bg-slate-700")
--   box:SetClasses("w-64 h-32 bg-slate-900")
--   local btn = Blazon.Button(box, "w-24 h-6 bg-slate-700 text-white hover:bg-slate-600 disabled:bg-slate-900", { text = "OK" })
Blazon = Blazon or {}
local BZ = Blazon

local P, S, A, L, K, Z = BZ.Parser, BZ.Style, BZ.Apply, BZ.Layout, BZ.Contrast, BZ.Size

-- Sizes Blazon gave a child (flex grow/shrink/stretch), with the natural size it had before. They
-- are not read back as the child's content size on the next layout.
local assigned = setmetatable({}, { __mode = "k" })

-- Size of a child for layout. FontStrings report their text size through GetStringWidth/Height
-- until they get an explicit size.
local function measure(child)
  local w, h = child:GetWidth(), child:GetHeight()
  local given = assigned[child]
  if given then
    -- the client stores single-precision floats, so GetWidth is not exactly what SetWidth got
    if given.w and w and math.abs(w - given.w) < 0.01 then w = given.natW end
    if given.h and h and math.abs(h - given.h) < 0.01 then h = given.natH end
  end
  if (not w or w == 0) and child.GetStringWidth then w = child:GetStringWidth() end
  if (not h or h == 0) and child.GetStringHeight then h = child:GetStringHeight() end
  return { w or 0, h or 0 }
end

-- What a group shows its members: its own hover, focus and pressed (or locked) state.
local function groupStates(s)
  return {
    ["group-hover"] = s.hover == true,
    ["group-focus"] = s.focus == true,
    ["group-active"] = (s.pressed or s.locked) == true,
  }
end

local repaint -- defined below; relayout repaints children whose first/last state changed

-- Position the children of a flex container, and fit the container to its content when it has no
-- width/height class.
-- Children that take part in the flow: absolute ones position themselves and hidden ones take no
-- space.
local function flowChildren(bz)
  local flow = {}
  for _, child in ipairs(bz.children) do
    local cs = child.bz and child.bz.style
    if not (cs and (cs.position == "absolute" or cs.hidden == true)) then flow[#flow + 1] = child end
  end
  return flow
end

-- first: / last: follow the position among all the children given to Add, as :first-child and
-- :last-child do in CSS: a hidden or absolute child still counts, so first:hidden cannot undo
-- itself. Nobody is first or last when the container is not flex. Only a child that has a
-- first:/last: class is repainted.
local function updatePositions(bz, isFlex)
  local n = #bz.children
  for i, child in ipairs(bz.children) do
    local cb = child.bz
    if cb and cb.state then
      local isFirst, isLast = isFlex and i == 1, isFlex and i == n
      if (cb.state.first or false) ~= isFirst or (cb.state.last or false) ~= isLast then
        cb.state.first, cb.state.last = isFirst, isLast
        if cb.parsed.structural then repaint(child) end
      end
    end
  end
end

local function relayout(frame)
  local bz = frame.bz
  local style = bz.style
  local isFlex = style ~= nil and style.display == "flex"
  updatePositions(bz, isFlex)
  if not isFlex then return end

  local flow = flowChildren(bz)

  -- percentage and min/max sizes in pixels: the container's own against its parent, the children's
  -- against the container's inner size
  local pw, ph = A.ParentSize(frame)
  local px = Z.Px(style, pw, ph)
  local eff = {}
  for key, value in pairs(style) do eff[key] = value end
  for _, key in ipairs({ "width", "height", "minWidth", "maxWidth", "minHeight", "maxHeight" }) do
    eff[key] = px[key]
  end
  local innerW, innerH = A.ContentSize(frame)

  local sizes, measured = {}, {}
  for i, child in ipairs(flow) do
    sizes[i] = measure(child)
    measured[i] = { sizes[i][1], sizes[i][2] }
    local cs = child.bz and child.bz.style
    if cs then
      sizes[i].margin = cs.margin
      sizes[i].auto = cs.marginAuto
      sizes[i].grow, sizes[i].shrink, sizes[i].basis = cs.grow, cs.shrink, cs.basis
      if Z.UsesParent(cs) or cs.minWidth or cs.maxWidth or cs.minHeight or cs.maxHeight then
        local w, h = Z.Resolve(cs, innerW, innerH, sizes[i][1], sizes[i][2])
        if w then sizes[i][1] = w end
        if h then sizes[i][2] = h end
      end
    end
    -- a child without a size class is never squeezed below its content
    if not (cs and cs.width) then sizes[i].minW = sizes[i][1] end
    if not (cs and cs.height) then sizes[i].minH = sizes[i][2] end
  end
  local result = L.Compute(eff, sizes)

  for i, child in ipairs(flow) do
    local item = result.items[i]
    child:ClearAllPoints()
    child:SetPoint("TOPLEFT", frame, "TOPLEFT", item.x, -item.y)
    local given = assigned[child] or {}
    if item.w ~= measured[i][1] then
      child:SetWidth(item.w)
      given.w, given.natW = item.w, measured[i][1]
    else
      given.w = nil
    end
    if item.h ~= measured[i][2] then
      child:SetHeight(item.h)
      given.h, given.natH = item.h, measured[i][2]
    else
      given.h = nil
    end
    assigned[child] = given
  end
  if not eff.width then frame:SetWidth(result.width) end
  if not eff.height then frame:SetHeight(result.height) end
end

-- Config.STRICT: report text/background pairs below WCAG AA, once per classes + colours.
local reported = {}
local function colourKey(c) return c and (c[1] .. "," .. c[2] .. "," .. c[3] .. "," .. (c[4] or 1)) or "-" end
local function checkContrast(frame)
  if not (BZ.Config.STRICT and K and DEFAULT_CHAT_FRAME) then return end
  local style = frame.bz.style
  if style.icon and not frame.label then return end -- text-* only tints an icon without a label
  local verdict = K.Check(style)
  if not verdict or verdict.ok then return end
  local key = (frame.bz.classes or "") .. "|" .. colourKey(style.textColor) .. "|" .. colourKey(style.bg)
  if reported[key] then return end
  reported[key] = true
  DEFAULT_CHAT_FRAME:AddMessage(string.format(
    "Blazon: low contrast %.2f:1 (needs %.1f:1) in '%s'", verdict.ratio, verdict.required, frame.bz.classes or ""))
end

function repaint(frame)
  local bz = frame.bz
  local s = bz.state
  bz.style = S.Resolve(bz.parsed, {
    first = s.first,
    last = s.last,
    hover = s.hover,
    ["group-hover"] = s["group-hover"],
    ["group-focus"] = s["group-focus"],
    ["group-active"] = s["group-active"],
    focus = s.focus,
    active = s.pressed or s.locked,
    disabled = s.disabled,
  })
  if A.Frame(frame, bz.style) then relayout(frame) end
  checkContrast(frame)
  if bz.members then
    local mirrored = groupStates(s)
    for member in pairs(bz.members) do
      local ms = member.bz.state
      local changed = false
      for name, value in pairs(mirrored) do
        if (ms[name] or false) ~= value then
          ms[name] = value
          changed = true
        end
      end
      if changed then repaint(member) end
    end
  end
end

-- States that are not driven by this frame's own mouse events.
local NO_MOUSE = {
  focus = true, first = true, last = true,
  ["group-hover"] = true, ["group-focus"] = true, ["group-active"] = true,
}

local function hasStateVariants(parsed)
  -- single states and stacks alike, and a group (its hover drives its members)
  for key in pairs(parsed.variants) do
    for name in key:gmatch("[^:]+") do
      if not NO_MOUSE[name] then return true end
    end
  end
  return parsed.base.group == true
end

-- A mouse-enabled child takes the mouse from its group frame, which then gets OnLeave although the
-- pointer is still inside it. While that is the case, poll until the pointer really is outside.
local function watchGroupHover(frame)
  local bz = frame.bz
  if bz.polling or not CreateFrame then return end
  bz.polling = true
  -- one helper frame per group, reused (frames are never freed)
  local poll = bz.pollFrame
  if not poll then
    poll = CreateFrame("Frame")
    bz.pollFrame = poll
  end
  local elapsed = 0
  poll:SetScript("OnUpdate", function(self, dt)
    elapsed = elapsed + (dt or 0)
    if elapsed < 0.1 then return end
    elapsed = 0
    if frame:IsMouseOver() and frame:IsShown() then return end
    bz.state.hover = false
    bz.state.pressed = false
    self:SetScript("OnUpdate", nil)
    bz.polling = false
    if frame:IsShown() then repaint(frame) end
  end)
end

-- HookScript keeps these handlers when callers later SetScript their own OnEnter/OnLeave.
local function ensureHooks(frame)
  local bz = frame.bz
  if bz.hooked then return end
  bz.hooked = true
  frame:EnableMouse(true)
  frame:HookScript("OnEnter", function()
    bz.state.hover = true
    repaint(frame)
  end)
  frame:HookScript("OnLeave", function()
    if bz.parsed.base.group and not bz.state.disabled and frame.IsMouseOver and frame:IsMouseOver() then
      watchGroupHover(frame) -- the pointer moved onto a child: still inside the group, still pressed
    else
      bz.state.hover = false
      bz.state.pressed = false
    end
    repaint(frame)
  end)
  frame:HookScript("OnHide", function()
    -- OnLeave may not fire for a hidden frame: do not come back hovered
    if bz.state.hover and bz.parsed.base.group then
      bz.state.hover = false
      repaint(frame)
    end
  end)
  frame:HookScript("OnMouseDown", function()
    if not bz.state.disabled then
      bz.state.pressed = true
      repaint(frame)
    end
  end)
  frame:HookScript("OnMouseUp", function()
    bz.state.pressed = false
    repaint(frame)
  end)
end

-- Join the nearest ancestor that has the group class, so its hover reaches this frame. The
-- ancestor must already carry the class when the frame is created or gets its group-hover: class
-- (membership is not re-evaluated when an ancestor gains the class later, or on SetParent).
local function joinGroup(frame)
  local bz = frame.bz
  -- leave the previous group first: the classes (or the ancestor) may have changed
  if bz.group and bz.group.bz.members then bz.group.bz.members[frame] = nil end
  bz.group = nil
  for name in pairs(groupStates({})) do bz.state[name] = nil end
  if not bz.parsed.usesGroup then return end
  local p = frame.GetParent and frame:GetParent()
  while p do
    if p.bz and p.bz.parsed.base.group then
      p.bz.members = p.bz.members or setmetatable({}, { __mode = "k" })
      p.bz.members[frame] = true
      bz.group = p
      for name, value in pairs(groupStates(p.bz.state)) do bz.state[name] = value end
      return
    end
    p = p.GetParent and p:GetParent()
  end
end

-- A frame stops being a group: its members forget the group states and are repainted.
local function dropGroup(frame)
  local members = frame.bz.members
  frame.bz.members = nil
  for member in pairs(members or {}) do
    member.bz.group = nil
    for name in pairs(groupStates({})) do member.bz.state[name] = nil end
    repaint(member)
  end
end

local function attach(frame, classes, alwaysHook)
  frame.bz = { parsed = P.Parse(classes), classes = classes, state = {}, children = {} }
  -- Flex containers position the children added with Add (they must already be children of this
  -- frame). Without a flex class nothing is positioned.
  function frame:Add(child)
    table.insert(self.bz.children, child)
    relayout(self)
    return self
  end
  function frame:Relayout() relayout(self) end
  --- Drive the focus: state. Blazon only creates plain frames and buttons, which never get
  --- keyboard focus on their own, so whoever owns the focus (an edit box, a list) calls this.
  function frame:SetFocused(focused)
    self.bz.state.focus = focused and true or false
    repaint(self)
  end
  function frame:IsFocused() return self.bz.state.focus == true end
  function frame:SetClasses(newClasses)
    local wasGroup = self.bz.parsed.base.group
    self.bz.parsed = P.Parse(newClasses)
    if wasGroup and not self.bz.parsed.base.group then dropGroup(self) end
    self.bz.classes = newClasses
    if alwaysHook or hasStateVariants(self.bz.parsed) then ensureHooks(self) end
    joinGroup(self)
    repaint(self)
  end
  if alwaysHook or hasStateVariants(frame.bz.parsed) then ensureHooks(frame) end
  joinGroup(frame)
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
function BZ.Box(parent, classes, opts)
  local frame = createFrame("Frame", opts and opts.name, parent)
  attach(frame, classes, false)
  return frame
end

--- Styled text. Takes the text classes plus w-* and h-* (needed for alignment). fs:SetClasses(classes)
--- restyles it. opts: font (font object name, default "GameFontHighlight").
function BZ.Text(parent, classes, text, opts)
  local fs = parent:CreateFontString(nil, "OVERLAY", (opts and opts.font) or "GameFontHighlight")
  A.WrapSetText(fs)
  fs:SetText(text or "")
  local function style(c)
    local resolved = S.Resolve(P.Parse(c), nil)
    fs.bz = { style = resolved } -- lets a flex parent see that this text is absolutely positioned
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
function BZ.Button(parent, classes, opts)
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
    self.bz.state.disabled = false
    repaint(self)
  end
  function btn:Disable()
    nativeDisable(self)
    self.bz.state.disabled = true
    self.bz.state.pressed = false
    repaint(self)
  end
  function btn:SetEnabled(enabled)
    if enabled then self:Enable() else self:Disable() end
  end
  function btn:LockHighlight()
    self.bz.state.locked = true
    repaint(self)
  end
  function btn:UnlockHighlight()
    self.bz.state.locked = false
    repaint(self)
  end
  function btn:SetText(text) label:SetText(text or "") end
  function btn:GetText() return label:GetText() end

  attach(btn, classes, true)
  return btn
end

--- Picture in a styled frame: a Box with a texture that fills it inside the border. The classes
--- style the frame (size, bg, border, hover: ...); SetClasses re-fits the picture to the border.
--- opts: name, texture (path or file id), texCoord ({l, r, t, b}).
--- Methods: SetTexture(t), GetTexture(), SetTexCoord(...), SetDesaturated(on). Frame at .icon.
function BZ.Icon(parent, classes, opts)
  opts = opts or {}
  local box = BZ.Box(parent, classes, { name = opts.name })
  local tex = box:CreateTexture(nil, "ARTWORK")
  box.icon = tex
  local function fit()
    local bw = (S.Resolve(P.Parse(box.bz.classes), nil).borderWidth) or 0
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", box, "TOPLEFT", bw, -bw)
    tex:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -bw, bw)
  end
  local setClasses = box.SetClasses
  function box:SetClasses(newClasses)
    setClasses(self, newClasses)
    fit()
  end
  function box:SetTexture(texture) tex:SetTexture(texture) end
  function box:GetTexture() return tex:GetTexture() end
  function box:SetTexCoord(...) tex:SetTexCoord(...) end
  function box:SetDesaturated(on) tex:SetDesaturated(on) end
  fit()
  if opts.texture then tex:SetTexture(opts.texture) end
  if opts.texCoord then tex:SetTexCoord((unpack or table.unpack)(opts.texCoord)) end
  return box
end

--- Vertical scroll area: a styled frame (the classes give size, bg and border) with a clipped
--- view, a content Box taller than the view, mouse-wheel scrolling and a thin scroll bar that
--- hides itself while everything fits. Put rows in box.content and tell the area how tall they
--- are with box:SetContentHeight(h).
--- opts: name, step (pixels per wheel notch, default 20), barWidth (default 6).
--- Methods: SetContentHeight(h), GetScroll(), SetScroll(y), ScrollBy(dy), GetScrollRange().
--- Fields: .scroll (the ScrollFrame), .content. The scroll bar cannot be dragged.
function BZ.Scroll(parent, classes, opts)
  opts = opts or {}
  local step, barW = opts.step or 20, opts.barWidth or 6
  local box = BZ.Box(parent, classes, { name = opts.name })
  local scroll = CreateFrame("ScrollFrame", nil, box)
  local content = BZ.Box(scroll, "")
  scroll:SetScrollChild(content)
  local track = BZ.Box(box, string.format("absolute right-[1px] top-[1px] bottom-[1px] w-[%dpx] bg-slate-800 hidden", barW))
  local thumb = BZ.Box(track, string.format("absolute top-0 left-0 w-[%dpx] h-[16px] bg-slate-500", barW))
  box.scroll, box.content = scroll, content
  local offset, shownThumb = 0, nil

  local function borderWidth()
    return (S.Resolve(P.Parse(box.bz.classes), nil).borderWidth) or 0
  end
  local function viewHeight() return scroll:GetHeight() end
  local function range() return math.max(0, content:GetHeight() - viewHeight()) end

  local function refresh()
    local r = range()
    offset = math.max(0, math.min(offset, r))
    scroll:SetVerticalScroll(offset)
    local trackH = math.max(1, box:GetHeight() - 2 * borderWidth() - 2)
    local barClass = string.format("absolute right-[1px] top-[1px] bottom-[1px] w-[%dpx] bg-slate-800%s", barW, r > 0 and "" or " hidden")
    if track.bz.classes ~= barClass then track:SetClasses(barClass) end
    if r > 0 then
      local thumbH = math.max(16, math.floor(trackH * viewHeight() / content:GetHeight() + 0.5))
      local y = math.floor((trackH - thumbH) * offset / r + 0.5)
      local key = thumbH .. ":" .. y
      if key ~= shownThumb then
        shownThumb = key
        thumb:SetClasses(string.format("absolute left-0 top-[%dpx] w-[%dpx] h-[%dpx] bg-slate-500", y, barW, thumbH))
      end
    end
  end

  local function fit()
    local bw = borderWidth()
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", box, "TOPLEFT", bw, -bw)
    scroll:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -(bw + barW + 2), bw)
    content:SetWidth(math.max(1, box:GetWidth() - 2 * bw - barW - 2))
    -- the view takes its size from the anchors in the client; size it directly too so that
    -- the range is right before the first layout pass
    scroll:SetSize(math.max(1, box:GetWidth() - 2 * bw - barW - 2), math.max(1, box:GetHeight() - 2 * bw))
    refresh()
  end

  local setClasses = box.SetClasses
  function box:SetClasses(newClasses)
    setClasses(self, newClasses)
    fit()
  end
  box:HookScript("OnSizeChanged", fit)
  scroll:EnableMouseWheel(true)
  scroll:SetScript("OnMouseWheel", function(_, delta)
    offset = offset - delta * step
    refresh()
  end)

  function box:SetContentHeight(h)
    content:SetHeight(math.max(1, h))
    refresh()
  end
  function box:GetScroll() return offset end
  function box:SetScroll(y) offset = y; refresh() end
  function box:ScrollBy(dy) offset = offset + dy; refresh() end
  function box:GetScrollRange() return range() end

  content:SetHeight(1)
  fit()
  return box
end

