-- Development aid: /twdemo toggles a window that shows the library in the client.
-- Only registered when Config.DEMO is true (default false). UI text is ASCII only.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

local cfg = TW.Config
if not (cfg and cfg.ENABLED and cfg.DEMO and TW.Window) then return end

local Demo = {}
TW.Demo = Demo

local BUTTON = "w-24 h-8 bg-slate-700 border border-slate-500 text-white "
  .. "hover:bg-slate-600 active:bg-slate-500 disabled:bg-slate-900 disabled:text-slate-500"

local function build()
  -- Window preset: title bar, close button, drag, Escape. Content goes into win.content.
  local win = TW.Window({ name = "TailwindLUADemoFrame", title = "TailwindLUA demo", width = 384, height = 420 })
  local body = win.content

  local hint = TW.Text(body, "absolute top-[10px] left-[12px] text-sm text-slate-400", "Toggle enables or disables Target.")

  -- A flex row positions the four buttons (no manual offsets); the row itself is placed by classes.
  local buttons = TW.Box(body, "flex gap-2 absolute top-[34px] left-[12px]")
  local function addButton(text)
    local b = TW.Button(buttons, BUTTON, { text = text })
    buttons:Add(b)
    return b
  end

  addButton("Default")
  local selected = addButton("Selected")
  selected:LockHighlight()
  local target = addButton("Target")
  local toggle = addButton("Toggle")
  local targetEnabled = true
  toggle:SetScript("OnClick", function()
    targetEnabled = not targetEnabled
    target:SetEnabled(targetEnabled)
  end)

  local hover = TW.Box(body, "absolute top-[82px] left-[12px] w-48 h-12 bg-slate-800 border border-slate-600 hover:bg-slate-700 hover:border-amber-400")
  TW.Text(hover, "absolute inset-0 m-auto text-sm text-white", "Hover this box")

  -- Palette: one row per family, shades 50 to 950.
  local shades = { "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }
  local families = { "slate", "red", "amber", "green", "blue", "violet" }
  for row, family in ipairs(families) do
    local top = 146 + (row - 1) * 32
    local swatches = TW.Box(body, "flex gap-1 absolute left-[12px] top-[" .. top .. "px]")
    for _, shade in ipairs(shades) do
      swatches:Add(TW.Box(swatches, "w-7 h-7 border border-slate-600 bg-" .. family .. "-" .. shade))
    end
  end
  TW.Text(body, "absolute top-[340px] left-[12px] text-xs text-slate-400", "slate, red, amber, green, blue, violet: 50 to 950")

  -- Text styles on a mid-grey bar the width of the window: text-center centres the text in the bar,
  -- text-shadow-lg draws a black shadow (visible on a light background, hardly at all on a dark one).
  local bar = TW.Box(body, "absolute left-[12px] right-[12px] top-[360px] h-8 bg-slate-400")
  TW.Text(bar, "absolute inset-0 text-center align-middle uppercase text-white text-shadow-lg", "centered, shadowed")

  return win
end

function Demo.Toggle()
  if not Demo.frame then Demo.frame = build() end
  if Demo.frame:IsShown() then Demo.frame:Hide() else Demo.frame:Show() end
end

SLASH_TWDEMO1 = "/twdemo"
SlashCmdList.TWDEMO = function() Demo.Toggle() end
