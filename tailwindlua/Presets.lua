-- Ready-made compositions built on the widgets: TailwindLUA.Panel and TailwindLUA.Window.
-- Not created when the widgets are not (Config.ENABLED = false). UI text is ASCII only.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

if not TW.Box then return end

local PANEL = "bg-slate-900 border border-slate-600"
local TITLE_HEIGHT = 26

--- Flat dark panel. Extra classes are appended, so they override the defaults.
function TW.Panel(parent, classes)
  return TW.Box(parent, PANEL .. " " .. (classes or ""))
end

local function create(opts)
  opts = opts or {}
  local win = TW.Box(UIParent, opts.classes or PANEL, { name = opts.name })
  win:SetSize(opts.width or 640, opts.height or 460)
  win:SetPoint("CENTER")
  win:SetFrameStrata("HIGH")
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  win:Hide()

  -- The title bar is a child frame, so the title text and close button belong to it (children draw
  -- above the window's own layers).
  local bar = TW.Box(win, "bg-slate-800")
  bar:SetPoint("TOPLEFT", win, "TOPLEFT", 1, -1)
  bar:SetPoint("TOPRIGHT", win, "TOPRIGHT", -1, -1)
  bar:SetHeight(TITLE_HEIGHT - 1)

  local title = TW.Text(bar, "", opts.title or "", { font = "GameFontNormal" })
  title:SetPoint("LEFT", bar, "LEFT", 11, 0)
  win.titleText = title
  function win:SetWindowTitle(text) title:SetText(text or "") end

  local close = TW.Button(bar, "bg-transparent text-white hover:bg-red-600", { text = "x" })
  close:SetSize(TITLE_HEIGHT, TITLE_HEIGHT)
  close:SetPoint("TOPRIGHT", win, "TOPRIGHT", 0, 0)
  close:SetScript("OnClick", function() win:Hide() end)
  win.closeButton = close

  -- Where callers put their content: everything below the title bar.
  local content = TW.Box(win, "")
  content:SetPoint("TOPLEFT", win, "TOPLEFT", 0, -TITLE_HEIGHT)
  content:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", 0, 0)
  win.content = content

  if opts.name and UISpecialFrames then
    table.insert(UISpecialFrames, opts.name)
  end
  return win
end

--- Movable window with a title bar, a close button and Escape-to-close (when named).
--- opts: name (global frame name; required for Escape), title, width, height, classes (replaces the
--- default panel look). Returns a hidden frame with :SetWindowTitle(text), .titleText,
--- .closeButton and .content.
TW.Window = setmetatable({ TITLE_HEIGHT = TITLE_HEIGHT }, {
  __call = function(_, opts) return create(opts) end,
})
