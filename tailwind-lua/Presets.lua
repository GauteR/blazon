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
  -- Placement, size and layer all come from classes: centred in the screen, on the HIGH strata.
  local classes = string.format("%s absolute inset-0 m-auto z-[high] w-[%gpx] h-[%gpx]",
    opts.classes or PANEL, opts.width or 640, opts.height or 460)
  local win = TW.Box(UIParent, classes, { name = opts.name })
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  win:Hide()

  -- The title bar is a child frame, so the title text and close button belong to it (children draw
  -- above the window's own layers).
  local bar = TW.Box(win, string.format("bg-slate-800 absolute inset-x-[1px] top-[1px] h-[%dpx]", TITLE_HEIGHT - 1))

  local title = TW.Text(bar, "absolute left-[11px] inset-y-0 my-auto", opts.title or "", { font = "GameFontNormal" })
  win.titleText = title
  function win:SetWindowTitle(text) title:SetText(text or "") end

  local close = TW.Button(bar, string.format(
    "bg-transparent text-white hover:bg-red-600 absolute -top-[1px] -right-[1px] w-[%dpx] h-[%dpx]",
    TITLE_HEIGHT, TITLE_HEIGHT), { text = "x" })
  close:SetScript("OnClick", function() win:Hide() end)
  win.closeButton = close

  -- Where callers put their content: everything below the title bar.
  win.content = TW.Box(win, string.format("absolute inset-x-0 top-[%dpx] bottom-0", TITLE_HEIGHT))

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
