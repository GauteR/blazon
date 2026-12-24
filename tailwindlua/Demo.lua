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

  local normal = TW.Button(win, BUTTON, { text = "Default" })
  normal:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -60)

  local selected = TW.Button(win, BUTTON, { text = "Selected" })
  selected:SetPoint("TOPLEFT", win, "TOPLEFT", 108, -60)
  selected:LockHighlight()

  local target = TW.Button(win, BUTTON, { text = "Target" })
  target:SetPoint("TOPLEFT", win, "TOPLEFT", 204, -60)

  local toggle = TW.Button(win, BUTTON, { text = "Toggle" })
  toggle:SetPoint("TOPLEFT", win, "TOPLEFT", 300, -60)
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
  for i, shade in ipairs(shades) do
    local swatch = TW.Box(win, "w-7 h-7 bg-slate-" .. shade .. " border border-slate-600")
    swatch:SetPoint("TOPLEFT", win, "TOPLEFT", 12 + (i - 1) * 32, -172)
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
