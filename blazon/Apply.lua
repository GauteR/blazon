-- WoW adapter: applies a resolved style table to frames and font strings.
-- Uses BackdropTemplate when the client has it (fill and border from Interface\Buttons\WHITE8X8),
-- else a background texture (no border in that fallback).
-- Protected frames are not touched in combat: the latest style is kept and applied after combat.
--
-- Supported style fields today: width, height (pixels, or a percentage of the parent: w-1/2, w-full,
-- re-applied when the parent resizes), min/max width and height, bg, borderWidth, borderColor, and for text: textColor,
-- fontFile, fontFamily, underline, lineThrough (1px colour textures, single-line text only; see
-- Decoration.lua), fontSize, textAlign, verticalAlign, wrap, maxLines, leading, shadow, transform.
-- radius: WHITE8X8 has no rounded corners, so a frame with radius > 0 is drawn from stepped strips of
-- colour textures (geometry in Round.lua) instead of a backdrop; the radius is capped (see Round).
-- Padding and flex fields are used by Widgets (layout).
Blazon = Blazon or {}
local BZ = Blazon
local T = BZ.Tokens
local Z = BZ.Size

BZ.Apply = BZ.Apply or {}
local A = BZ.Apply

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

local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"
local DEFAULT_SHADOW_COLOR = { 0, 0, 0, 0.75 }
local DEFAULT_SHADOW_OFFSET = { 1, -1 }

local textInfo = setmetatable({}, { __mode = "k" })

local function textState(fs)
  local st = textInfo[fs]
  if not st then
    st = { defaults = {}, hasDefault = {}, applied = {} }
    textInfo[fs] = st
  end
  return st
end

local function currentFontSize(fs)
  local _, size = fs:GetFont()
  return size or 12
end

-- Parent size for percentage sizes. For a flex container (a box with a flex class) it is the inner
-- size, padding excluded, and only on an axis that has a size class of its own: a container that
-- fits its content has nothing to take a percentage of (as in CSS), so the child is treated as auto.
-- Unsized frames (width 0) and a parent without GetWidth (UIParent in tests) give nil.
function A.ContentSize(frame)
  if not (frame and frame.GetWidth and frame.GetHeight) then return nil, nil end
  local w, h = frame:GetWidth(), frame:GetHeight()
  local st = frame.bz and frame.bz.style
  if st and st.display == "flex" then
    if not (st.width or st.widthPct) then w = nil end
    if not (st.height or st.heightPct) then h = nil end
    local pad = st.padding
    if pad then
      if w then w = w - pad.left - pad.right end
      if h then h = h - pad.top - pad.bottom end
    end
  end
  if w and w <= 0 then w = nil end
  if h and h <= 0 then h = nil end
  return w, h
end

local function parentOf(region)
  return (region.GetParent and region:GetParent()) or UIParent
end

--- ContentSize of the region's parent: what a percentage size of the region is a part of.
function A.ParentSize(region)
  return A.ContentSize(parentOf(region))
end

-- Regions whose size depends on their parent are re-applied when the parent's size changes: one
-- OnSizeChanged hook per parent, a weak set of the children that use it. A flex parent also lays
-- out again, since the children changed size.
local watchers = setmetatable({}, { __mode = "k" })

local function reapply(child)
  local st = info[child]
  if st and st.style then
    A.Frame(child, st.style)
    return
  end
  local ts = textInfo[child]
  if ts and ts.standaloneStyle then A.Text(child, ts.standaloneStyle, true) end
end

local function watch(child, st, parent, on)
  if st.watching and (not on or st.watching ~= parent) then
    local old = watchers[st.watching]
    if old then old.set[child] = nil end
    st.watching = nil
  end
  if not on or st.watching == parent or not (parent and parent.HookScript) then return end
  local w = watchers[parent]
  if not w then
    w = { set = setmetatable({}, { __mode = "k" }) }
    watchers[parent] = w
    parent:HookScript("OnSizeChanged", function()
      local list = {}
      for c in pairs(w.set) do list[#list + 1] = c end
      for _, c in ipairs(list) do reapply(c) end
      local style = parent.bz and parent.bz.style
      if #list > 0 and style and style.display == "flex" and parent.Relayout then parent:Relayout() end
    end)
  end
  w.set[child] = true
  st.watching = parent
end

-- width and height a style asks for, in pixels, for a region inside its parent
local function resolveSize(region, style, current)
  local parent = parentOf(region)
  local pw, ph = A.ContentSize(parent)
  local cw, ch
  if current then cw, ch = region:GetWidth(), region:GetHeight() end
  local w, h = Z.Resolve(style, pw, ph, cw, ch)
  return w, h, parent
end

-- Text fields, applied in this order. For each: has(fs) says whether the client object supports it,
-- value(style, fs) is what the style asks for (nil = not set), read(fs) captures the object's own
-- value the first time we change it, write(fs, v) sets a value. A field that was applied and is no
-- longer asked for goes back to the captured value, so e.g. a hover colour does not stick.
local TEXT_FIELDS = {
  {
    key = "color",
    has = function(fs) return fs.SetTextColor ~= nil end,
    value = function(style) return style.textColor end,
    read = function(fs)
      if fs.GetTextColor then return { fs:GetTextColor() } end
      return { 1, 1, 1, 1 }
    end,
    write = function(fs, v) fs:SetTextColor(v[1], v[2], v[3], v[4]) end,
  },
  {
    -- A font path the client rejects raises in SetFont; the pcall keeps the old font instead.
    key = "fontFile",
    has = function(fs) return fs.SetFont ~= nil and fs.GetFont ~= nil end,
    -- An explicit font file (font-[...]) wins over a family (font-serif).
    value = function(style) return style.fontFile or T.FontFamily(style.fontFamily) end,
    read = function(fs) return (fs:GetFont()) end,
    write = function(fs, v)
      local _, size, flags = fs:GetFont()
      if v then pcall(fs.SetFont, fs, v, size, flags) end
    end,
  },
  {
    key = "fontSize",
    has = function(fs) return fs.SetFont ~= nil and fs.GetFont ~= nil end,
    value = function(style) return style.fontSize end,
    read = function(fs) return select(2, fs:GetFont()) end,
    write = function(fs, size)
      local path, _, flags = fs:GetFont()
      pcall(fs.SetFont, fs, path or STANDARD_TEXT_FONT or FALLBACK_FONT, size, flags)
    end,
  },
  {
    -- Only for standalone text (BZ.Text): a button or box passes its own size, which is not the label's.
    key = "width",
    standalone = true,
    has = function(fs) return fs.SetWidth ~= nil end,
    value = function(style, fs) local w = resolveSize(fs, style, false); return w end,
    read = function(fs) return fs.GetWidth and fs:GetWidth() or 0 end,
    write = function(fs, v) fs:SetWidth(v) end,
  },
  {
    key = "height",
    standalone = true,
    has = function(fs) return fs.SetHeight ~= nil end,
    value = function(style, fs) local _, h = resolveSize(fs, style, false); return h end,
    read = function(fs) return fs.GetHeight and fs:GetHeight() or 0 end,
    write = function(fs, v) fs:SetHeight(v) end,
  },
  {
    key = "justifyH",
    has = function(fs) return fs.SetJustifyH ~= nil end,
    value = function(style) return style.textAlign and style.textAlign:upper() end,
    read = function(fs) return fs.GetJustifyH and fs:GetJustifyH() or "CENTER" end,
    write = function(fs, v) fs:SetJustifyH(v) end,
  },
  {
    key = "justifyV",
    has = function(fs) return fs.SetJustifyV ~= nil end,
    value = function(style) return style.verticalAlign and style.verticalAlign:upper() end,
    read = function(fs) return fs.GetJustifyV and fs:GetJustifyV() or "MIDDLE" end,
    write = function(fs, v) fs:SetJustifyV(v) end,
  },
  {
    key = "wrap",
    has = function(fs) return fs.SetWordWrap ~= nil end,
    value = function(style) return style.wrap end,
    read = function(fs)
      if fs.CanWordWrap then return fs:CanWordWrap() and true or false end
      return true
    end,
    write = function(fs, v) fs:SetWordWrap(v) end,
  },
  {
    key = "maxLines",
    has = function(fs) return fs.SetMaxLines ~= nil end,
    value = function(style) return style.maxLines end,
    read = function(fs) return fs.GetMaxLines and fs:GetMaxLines() or 0 end,
    write = function(fs, v) fs:SetMaxLines(v) end,
  },
  {
    -- Tailwind line height -> WoW extra line spacing (line height minus font size, never negative).
    key = "leading",
    has = function(fs) return fs.SetSpacing ~= nil and fs.GetFont ~= nil end,
    value = function(style, fs)
      local l = style.leading
      if not l then return nil end
      local size = (type(style.fontSize) == "number" and style.fontSize) or currentFontSize(fs)
      local height = l.px or (l.mult * size)
      return math.max(0, height - size)
    end,
    read = function(fs) return fs.GetSpacing and fs:GetSpacing() or 0 end,
    write = function(fs, v) fs:SetSpacing(v) end,
  },
  {
    key = "shadow",
    has = function(fs) return fs.SetShadowColor ~= nil and fs.SetShadowOffset ~= nil end,
    value = function(style)
      if not (style.shadowOffset or style.shadowColor) then return nil end
      local o = style.shadowOffset
      return {
        color = style.shadowColor or DEFAULT_SHADOW_COLOR,
        offset = o and { o.x, o.y } or DEFAULT_SHADOW_OFFSET,
      }
    end,
    read = function(fs)
      local color, offset = { 0, 0, 0, 0 }, { 0, 0 }
      if fs.GetShadowColor then color = { fs:GetShadowColor() } end
      if fs.GetShadowOffset then offset = { fs:GetShadowOffset() } end
      return { color = color, offset = offset }
    end,
    write = function(fs, v)
      fs:SetShadowColor(v.color[1], v.color[2], v.color[3], v.color[4])
      fs:SetShadowOffset(v.offset[1], v.offset[2])
    end,
  },
}

-- Anchors (position classes) and layers (z-*) for a frame or a font string. Anchors are only
-- re-applied when they change; removing the classes later does not un-anchor the region.
local function applyPlacement(region, style, st)
  local parent = (region.GetParent and region:GetParent()) or UIParent
  -- percentage insets are a share of the parent frame itself (padding included)
  local pw, ph
  if parent.GetWidth and parent.GetHeight then pw, ph = parent:GetWidth(), parent:GetHeight() end
  local ow, oh
  if BZ.Position.UsesSelf(style) and region.GetWidth and region.GetHeight then ow, oh = region:GetWidth(), region:GetHeight() end
  local anchors = BZ.Position.Anchors(style, pw, ph, ow, oh)
  if BZ.Position.UsesSelf(style) and not st.selfHooked and region.HookScript then
    st.selfHooked = true
    region:HookScript("OnSizeChanged", function() reapply(region) end)
  end
  if anchors then
    local parts = {}
    for i, a in ipairs(anchors) do parts[i] = a.point .. ":" .. a.x .. ":" .. a.y end
    local key = tostring(parent) .. "|" .. table.concat(parts, "|")
    if st.placementKey ~= key then
      region:ClearAllPoints()
      for _, a in ipairs(anchors) do region:SetPoint(a.point, parent, a.point, a.x, a.y) end
      st.placementKey = key
    end
  end
  if style.zIndex ~= nil and region.SetFrameLevel then
    local parent = region.GetParent and region:GetParent()
    local base = (parent and parent.GetFrameLevel and parent:GetFrameLevel()) or 0
    region:SetFrameLevel(math.max(0, base + 1 + style.zIndex))
  end
  if style.strata and region.SetFrameStrata then region:SetFrameStrata(style.strata) end
end

-- Behaviour fields for frames and standalone text. Same rules as the text fields: the object's own
-- value is captured before the first change and restored when the class goes away.
local BEHAVIOR_FIELDS = {
  {
    key = "opacity",
    has = function(o) return o.SetAlpha ~= nil end,
    value = function(style) return style.opacity end,
    read = function(o) return o.GetAlpha and o:GetAlpha() or 1 end,
    write = function(o, v) o:SetAlpha(v) end,
  },
  {
    -- Only hides or shows frames it hid itself, so an unrelated repaint never undoes a Hide/Show
    -- done by other code.
    key = "hidden",
    has = function(o) return o.Hide ~= nil and o.Show ~= nil end,
    value = function(style) if style.hidden == true then return true end end,
    read = function() return false end,
    write = function(o, v) if v then o:Hide() else o:Show() end end,
  },
  {
    key = "pointerEvents",
    has = function(o) return o.EnableMouse ~= nil end,
    value = function(style)
      if style.pointerEvents == "none" then return false end
      if style.pointerEvents == "auto" then return true end
    end,
    read = function(o) return o.IsMouseEnabled and o:IsMouseEnabled() or false end,
    write = function(o, v) o:EnableMouse(v) end,
  },
  {
    key = "clip",
    has = function(o) return o.SetClipsChildren ~= nil end,
    value = function(style) return style.clip end,
    read = function(o) return o.DoesClipChildren and o:DoesClipChildren() or false end,
    write = function(o, v) o:SetClipsChildren(v) end,
  },
}

local function runFields(obj, style, st, fields, standalone)
  st.defaults, st.hasDefault, st.applied = st.defaults or {}, st.hasDefault or {}, st.applied or {}
  for _, field in ipairs(fields) do
    if (standalone or not field.standalone) and field.has(obj) then
      local v = field.value(style, obj)
      if v ~= nil then
        if not st.hasDefault[field.key] then
          st.defaults[field.key] = field.read(obj)
          st.hasDefault[field.key] = true
        end
        field.write(obj, v)
        st.applied[field.key] = true
      elseif st.applied[field.key] then
        field.write(obj, st.defaults[field.key])
        st.applied[field.key] = nil
      end
    end
  end
end

-- Underline and line-through: one 1px colour texture per line kind, created on the FontString's
-- parent (a FontString cannot own textures) and anchored to it. Single-line text only. Redrawn
-- whenever the style or the text changes; hidden when the class goes away or there is nothing to draw.
local DECORATIONS = { { "underline", "underline" }, { "lineThrough", "line-through" } }

local function refreshDecoration(fs, st)
  local want = st.decoration
  if not want and not st.decoTex then return end
  local size = currentFontSize(fs)
  local width = fs.GetStringWidth and fs:GetStringWidth() or 0
  local single = BZ.Decoration.IsSingleLine(size, fs.GetStringHeight and fs:GetStringHeight() or 0)
  for _, entry in ipairs(DECORATIONS) do
    local key, kind = entry[1], entry[2]
    local tex = st.decoTex and st.decoTex[key]
    local layout
    if want and want[key] and single then
      layout = BZ.Decoration.Layout(kind, {
        size = size, textWidth = width, boxWidth = fs.GetWidth and fs:GetWidth() or 0,
        justifyH = fs.GetJustifyH and fs:GetJustifyH() or "CENTER",
        justifyV = fs.GetJustifyV and fs:GetJustifyV() or "MIDDLE",
      })
    end
    if layout then
      if not tex then
        local parent = fs.GetParent and fs:GetParent()
        if parent and parent.CreateTexture then
          tex = parent:CreateTexture(nil, "OVERLAY", nil, 7)
          st.decoTex = st.decoTex or {}
          st.decoTex[key] = tex
        end
      end
      if tex then
        local r, g, b, a = 1, 1, 1, 1
        if fs.GetTextColor then r, g, b, a = fs:GetTextColor() end
        tex:ClearAllPoints()
        tex:SetPoint(layout.point, fs, layout.point, layout.x, layout.y)
        tex:SetSize(layout.w, layout.h)
        tex:SetColorTexture(r, g, b, a or 1)
        tex:Show()
      end
    elseif tex then
      tex:Hide()
    end
  end
end

local function display(fs, st, text)
  (st.native or fs.SetText)(fs, text)
  refreshDecoration(fs, st)
end

--- Set a FontString's text through its current case transform (uppercase/lowercase/capitalize).
--- The raw text is remembered, so removing the class gives it back.
function A.SetText(fs, text)
  local st = textState(fs)
  st.raw = text or ""
  display(fs, st, BZ.Case.Transform(st.raw, st.transform))
end

--- Route fs:SetText through A.SetText, so later SetText calls respect the case transform.
function A.WrapSetText(fs)
  local st = textState(fs)
  if st.native then return end
  st.native = fs.SetText
  fs.SetText = function(self, text) A.SetText(self, text) end
end

--- Style a FontString from a resolved style table. standalone = true also applies width and height
--- (for text that is its own widget, not the label of a button).
function A.Text(fs, style, standalone)
  local st = textState(fs)
  if standalone then
    applyPlacement(fs, style, st)
    runFields(fs, style, st, BEHAVIOR_FIELDS, true)
  end
  runFields(fs, style, st, TEXT_FIELDS, standalone)
  if standalone then
    st.standaloneStyle = style
    watch(fs, st, parentOf(fs), Z.UsesParent(style) or BZ.Position.UsesParent(style))
  end

  local want = style.transform
  if want == "none" then want = nil end
  if want ~= st.transform then
    st.transform = want
    if want then
      if st.raw == nil then st.raw = fs:GetText() or "" end
      display(fs, st, BZ.Case.Transform(st.raw, want))
    elseif st.raw ~= nil then
      display(fs, st, st.raw)
    end
  end

  if style.underline or style.lineThrough then
    st.decoration = { underline = style.underline, lineThrough = style.lineThrough }
  else
    st.decoration = nil
  end
  refreshDecoration(fs, st)
end

local function paintFlat(frame, style, st)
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
    st.bgTexture:Show()
  end
end

-- Hand a list of rects to a pool of textures (created on demand, extras hidden).
-- Positions are only set when the geometry changed; colours are set every time (hover repaints).
local function layoutRects(frame, pool, rects, color, moved)
  for i, rect in ipairs(rects) do
    local tex = pool[i]
    if not tex then
      tex = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
      pool[i] = tex
      moved = true
    end
    if moved then
      tex:ClearAllPoints()
      tex:SetPoint("TOPLEFT", frame, "TOPLEFT", rect.x, -rect.y)
      tex:SetSize(rect.w, rect.h)
    end
    tex:SetColorTexture(color[1], color[2], color[3], color[4])
    tex:Show()
  end
  for i = #rects + 1, #pool do pool[i]:Hide() end
end

local function hideRounded(st)
  if not st.round then return end
  for _, pool in pairs({ st.round.fill, st.round.border }) do
    for _, tex in ipairs(pool) do tex:Hide() end
  end
  st.round.key = nil
end

local paintBackground

-- Repaint when the frame is resized: the strips depend on the pixel size.
local function watchSize(frame, st)
  if st.sizeHooked or not frame.HookScript then return end
  st.sizeHooked = true
  frame:HookScript("OnSizeChanged", function()
    if st.style then paintBackground(frame, st.style, st) end
  end)
end

local function paintRounded(frame, style, st, radius)
  local w, h = math.floor(frame:GetWidth()), math.floor(frame:GetHeight())
  local bw = style.borderWidth or 0
  local rd = st.round
  if not rd then
    rd = { fill = {}, border = {} }
    st.round = rd
  end
  if frame.SetBackdrop and st.backdropKey ~= "round" then
    frame:SetBackdrop(nil)
    st.backdropKey = "round"
  end
  if st.bgTexture then st.bgTexture:Hide() end

  local moved = false
  local key = w .. ":" .. h .. ":" .. radius .. ":" .. bw
  if rd.key ~= key then
    rd.fillRects = BZ.Round.FillRects(w, h, radius, bw)
    rd.borderRects = BZ.Round.BorderRects(w, h, radius, bw)
    rd.key = key
    moved = true
  end
  local bg = style.bg or TRANSPARENT
  local bc = style.borderColor or T.DEFAULT_BORDER
  layoutRects(frame, rd.fill, rd.fillRects, bg, moved)
  layoutRects(frame, rd.border, rd.borderRects, bc, moved)
end

function paintBackground(frame, style, st)
  st.style = style
  local radius = 0
  if BZ.Round and type(style.radius) == "number" and style.radius > 0 then
    watchSize(frame, st)
    radius = BZ.Round.Radius(style.radius, frame:GetWidth(), frame:GetHeight())
  end
  if radius > 0 then
    paintRounded(frame, style, st, radius)
  else
    hideRounded(st)
    paintFlat(frame, style, st)
  end
end

-- Icons (icon-[spell:ID] and friends): one ARTWORK texture per frame, made when first needed. It
-- fills the frame inside border and padding, is tinted by the text colour and hidden when the style
-- has no icon. Textures come from the client only; Blazon bundles none.
local ICON_FALLBACK = "Interface\\Icons\\INV_Misc_QuestionMark"
local ICON_CROP = { 0.08, 0.92, 0.08, 0.92 } -- hides the 1px edge baked into the client's icon art
local WHITE_TINT = { 1, 1, 1, 1 }
local reportedIcons = {}

local function spellTexture(id)
  if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
  if GetSpellTexture then return GetSpellTexture(id) end
end

local function itemTexture(id)
  if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
  if GetItemIcon then return GetItemIcon(id) end
end

local function reportIcon(icon)
  local key = icon.kind .. ":" .. tostring(icon.value)
  if reportedIcons[key] or not (BZ.Config and BZ.Config.STRICT and DEFAULT_CHAT_FRAME) then return end
  reportedIcons[key] = true
  DEFAULT_CHAT_FRAME:AddMessage("Blazon: icon-[" .. icon.kind .. ":" .. tostring(icon.value) .. "] was not found in the client")
end

-- Put the icon on the texture. A cropped kind sets the crop, an atlas brings its own coordinates.
-- Returns false when the client has no such icon (the question mark is shown instead).
local function setIconTexture(tex, icon)
  local kind, value = icon.kind, icon.value
  if kind == "atlas" then
    if not (C_Texture and C_Texture.GetAtlasInfo and not C_Texture.GetAtlasInfo(value)) then
      tex:SetAtlas(value, false)
      return true
    end
  else
    local file
    if kind == "spell" then file = spellTexture(value)
    elseif kind == "item" then file = itemTexture(value)
    else file = value end
    if file then
      tex:SetTexture(file)
      tex:SetTexCoord(ICON_CROP[1], ICON_CROP[2], ICON_CROP[3], ICON_CROP[4])
      return true
    end
  end
  tex:SetTexture(ICON_FALLBACK)
  tex:SetTexCoord(ICON_CROP[1], ICON_CROP[2], ICON_CROP[3], ICON_CROP[4])
  return false
end

local function paintIcon(frame, style, st)
  local icon = style.icon
  if not icon then
    if st.iconTex then
      st.iconTex:Hide()
      st.iconKey = nil
    end
    return
  end
  if not (frame.CreateTexture and frame.GetWidth) then return end
  local tex = st.iconTex
  if not tex then
    tex = frame:CreateTexture(nil, "ARTWORK")
    st.iconTex = tex
  end
  local bw, pad = style.borderWidth or 0, style.padding
  local l, r = bw + (pad and pad.left or 0), bw + (pad and pad.right or 0)
  local tp, b = bw + (pad and pad.top or 0), bw + (pad and pad.bottom or 0)
  local anchorKey = l .. "," .. r .. "," .. tp .. "," .. b
  if st.iconAnchor ~= anchorKey then
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", frame, "TOPLEFT", l, -tp)
    tex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -r, b)
    st.iconAnchor = anchorKey
  end
  local key = icon.kind .. ":" .. tostring(icon.value)
  if st.iconKey ~= key then
    if setIconTexture(tex, icon) then
      st.iconKey = key
    else
      reportIcon(icon)
      st.iconKey = nil -- not cached: tried again on the next paint, in case the client knows it by then
    end
  end
  local tint = style.textColor or WHITE_TINT
  tex:SetVertexColor(tint[1], tint[2], tint[3], tint[4] or 1)
  tex:Show()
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

  st.style = style
  local w, h, parent = resolveSize(frame, style, true)
  if w then frame:SetWidth(w) end
  if h then frame:SetHeight(h) end
  watch(frame, st, parent, Z.UsesParent(style) or BZ.Position.UsesParent(style))
  applyPlacement(frame, style, st)
  paintBackground(frame, style, st)
  paintIcon(frame, style, st)
  runFields(frame, style, st, BEHAVIOR_FIELDS, true)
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
