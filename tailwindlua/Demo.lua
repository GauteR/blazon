-- Development aid: /twdemo toggles a window that shows the library in the client.
-- Only registered when Config.DEMO is true (default false). UI text is ASCII only.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

local cfg = TW.Config
if not (cfg and cfg.ENABLED and cfg.DEMO) then return end

local Demo = {}
TW.Demo = Demo

local BUTTON = "w-24 h-8 bg-slate-700 border border-slate-500 text-white "
  .. "hover:bg-slate-600 active:bg-slate-500 disabled:bg-slate-900 disabled:text-slate-500"

local function build()
  local win = TW.Box(UIParent, "w-96 h-64 bg-slate-900 border border-slate-600", { name = "TailwindLUADemoFrame" })
  win:SetPoint("CENTER")
  win:SetFrameStrata("HIGH")
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  win:Hide()

  local title = TW.Text(win, "text-lg text-amber-400", "TailwindLUA demo")
  title:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -10)

  local hint = TW.Text(win, "text-sm text-slate-400", "Hover, press, select and disable. Escape closes.")
  hint:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -34)

  -- A flex row positions the four buttons (no manual offsets).
  local buttons = TW.Box(win, "flex gap-2")
  buttons:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -60)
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

  local hover = TW.Box(win, "w-48 h-12 bg-slate-800 border border-slate-600 hover:bg-slate-700 hover:border-amber-400")
  hover:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -108)
  local hoverText = TW.Text(hover, "text-sm text-white", "Hover this box")
  hoverText:SetPoint("CENTER", hover, "CENTER", 0, 0)

  local shades = { "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }
  local swatches = TW.Box(win, "flex gap-1")
  swatches:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -172)
  for _, shade in ipairs(shades) do
    swatches:Add(TW.Box(swatches, "w-7 h-7 bg-slate-" .. shade .. " border border-slate-600"))
  end
  local swatchLabel = TW.Text(win, "text-xs text-slate-400", "slate 50 to 950")
  swatchLabel:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -208)

  local close = TW.Button(win, BUTTON, { text = "Close" })
  close:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 12)
  close:SetScript("OnClick", function() win:Hide() end)

  table.insert(UISpecialFrames, "TailwindLUADemoFrame")
  return win
end

function Demo.Toggle()
  if not Demo.frame then Demo.frame = build() end
  if Demo.frame:IsShown() then Demo.frame:Hide() else Demo.frame:Show() end
end

SLASH_TWDEMO1 = "/twdemo"
SlashCmdList.TWDEMO = function() Demo.Toggle() end
