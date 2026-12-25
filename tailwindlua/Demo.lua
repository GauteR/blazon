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
  local win = TW.Window({ name = "TailwindLUADemoFrame", title = "TailwindLUA demo", width = 384, height = 256 })
  local body = win.content

  local hint = TW.Text(body, "text-sm text-slate-400", "Hover, press, select and disable. Escape closes.")
  hint:SetPoint("TOPLEFT", body, "TOPLEFT", 12, -10)

  -- A flex row positions the four buttons (no manual offsets).
  local buttons = TW.Box(body, "flex gap-2")
  buttons:SetPoint("TOPLEFT", body, "TOPLEFT", 12, -34)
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

  local hover = TW.Box(body, "w-48 h-12 bg-slate-800 border border-slate-600 hover:bg-slate-700 hover:border-amber-400")
  hover:SetPoint("TOPLEFT", body, "TOPLEFT", 12, -82)
  local hoverText = TW.Text(hover, "text-sm text-white", "Hover this box")
  hoverText:SetPoint("CENTER", hover, "CENTER", 0, 0)

  local shades = { "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }
  local swatches = TW.Box(body, "flex gap-1")
  swatches:SetPoint("TOPLEFT", body, "TOPLEFT", 12, -146)
  for _, shade in ipairs(shades) do
    swatches:Add(TW.Box(swatches, "w-7 h-7 bg-slate-" .. shade .. " border border-slate-600"))
  end
  local swatchLabel = TW.Text(body, "text-xs text-slate-400", "slate 50 to 950")
  swatchLabel:SetPoint("TOPLEFT", body, "TOPLEFT", 12, -182)

  local sample = TW.Text(body, "w-48 h-6 text-center align-middle uppercase text-amber-400 text-shadow-md", "centered, shadowed")
  sample:SetPoint("TOPLEFT", body, "TOPLEFT", 12, -200)

  return win
end

function Demo.Toggle()
  if not Demo.frame then Demo.frame = build() end
  if Demo.frame:IsShown() then Demo.frame:Hide() else Demo.frame:Show() end
end

SLASH_TWDEMO1 = "/twdemo"
SlashCmdList.TWDEMO = function() Demo.Toggle() end
